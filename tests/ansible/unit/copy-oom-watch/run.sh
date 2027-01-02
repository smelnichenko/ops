#!/bin/bash
# scripts/copy-oom-watch.sh - every OOM kill in the copy's VMs named as it happens, its kernel report kept on the host:
#   - the report line of a real global kill (masi's java on kubeadm): the pod resolved by crictl through the cgroup's pod
#     uid, the kill's anon and shmem, the node's Mem-Info, the task dump's biggest names; the .log holds the whole block;
#   - a cgroup kill (CONSTRAINT_MEMCG) said as the container's own limit, its time in UTC, its oom_reaper line kept;
#     a static pod and a pod crictl does not list said as such;
#   - each kill recorded once: a reconnect and a restarted watcher read the journal from the boot again; a reboot
#     followed again (ssh-config read once), its kill recorded; a kill the kernel printed no report for recorded too;
#   - listeners: a regular file told, a pipe never registered (its reader not held), a dead caller's output not told;
#   - report: none, one, since a time, since the copy's VMs were created; settings that are no number refused;
#   - one watcher, detached, none of the caller's environment, its end after a grace with no VM.
# Against stubs for virsh, vagrant and ssh (named by path: a watcher outliving its stub never reaches a real one); the
# stub ssh serves each VM's journal file with tail -f and crictl's answer from a file. Not driven: a terminal listener.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
REPO=$PWD
W=$(mktemp -d)
cleanup() {
  local e p
  for e in /proc/[0-9]*/environ; do
    p=$(basename "${e%/environ}")
    { tr '\0' '\n' < "$e"; } 2> /dev/null | grep -q "^COPY_OOM_DIR=$W/" && grep -q '_loop' "${e%environ}cmdline" 2> /dev/null \
      && kill -TERM -- "-$p" 2> /dev/null
  done
  rm -rf "$W"
}
trap cleanup EXIT
fails=0
check() {  # check <name> <got> <want>
  if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1"; echo "    got:  $2"; echo "    want: $3"; fails=$((fails + 1)); fi
}
mkdir -p "$W/bin" "$W/ops/scripts"
cp Vagrantfile "$W/ops/Vagrantfile"
cp scripts/copy-oom-watch.sh "$W/ops/scripts/copy-oom-watch.sh"
S=$W/ops/scripts/copy-oom-watch.sh
cat > "$W/bin/virsh" << 'STUB'
#!/bin/bash
STUB=$COPY_OOM_DIR/stub
case "$*" in
  *" list --name") cat "$STUB/active" ;;
  *) echo "virsh stub: $*" >&2; exit 9 ;;
esac
STUB
cat > "$W/bin/vagrant" << 'STUB'
#!/bin/bash
STUB=$COPY_OOM_DIR/stub
echo "$* in $PWD" >> "$STUB/vagrant-calls"
[ "$1" = ssh-config ] || exit 9
printf 'Host %s\n  HostName 192.0.2.10\n  User vagrant\n' "$2"
STUB
cat > "$W/bin/ssh" << 'STUB'
#!/bin/bash
STUB=$COPY_OOM_DIR/stub
echo "$*" >> "$STUB/ssh-calls"
vm=${*: -2:1} cmd=${*: -1}
case $cmd in
  *journalctl*)
    [ -s "$STUB/boot.$vm" ] || exit 255
    echo $$ > "$STUB/ssh.$vm.pid"
    cat "$STUB/boot.$vm"
    exec tail -n +1 -f "$STUB/journal.$vm" ;;
  *crictl*) cat "$STUB/pods.$vm.json" ;;
  *) exit 9 ;;
esac
STUB
chmod +x "$W/bin/virsh" "$W/bin/vagrant" "$W/bin/ssh"
export COPY_OOM_VIRSH=$W/bin/virsh COPY_OOM_VAGRANT=$W/bin/vagrant COPY_OOM_SSH=$W/bin/ssh COPY_OOM_POLL=0.05 COPY_OOM_GRACE=600
unset COPY_VAGRANTFILE

n=0
fresh() {  # fresh <active domains...>: a .copy of its own under the scratch ops tree, the clock at 100 s
  n=$((n + 1))
  export COPY_OOM_DIR="$W/ops/c$n" STUB="$W/ops/c$n/stub"
  export COPY_OOM_UPTIME="$STUB/uptime" COPY_OOM_MACHINES="$STUB/machines"
  mkdir -p "$STUB"
  echo "100.00 200.00" > "$STUB/uptime"
  printf '%s\n' "$@" | sed '/^$/d' > "$STUB/active"
}
clock() { echo "$1.00 0.00" > "$STUB/uptime"; }
watcher() { cat "$COPY_OOM_DIR/oom-watch.pid" 2> /dev/null; }
pid_on() {
  local st
  read -r st 2> /dev/null < "/proc/$1/stat" || return 1
  st=${st##*) }
  [ "${st%% *}" != Z ]
}
pid_off() { ! pid_on "$1"; }
wait_for() {  # wait_for <seconds> <command...>
  local end=$((SECONDS + $1)); shift
  until "$@"; do [ $SECONDS -lt $end ] || return 1; sleep 0.05; done
}
count() { local c; c=$(grep -cF -- "$1" "$2" 2> /dev/null); echo "${c:-0}"; }
count_ge() { [ "$(count "$1" "$2")" -ge "$3" ]; }
kills() { local c; c=$({ wc -l < "$COPY_OOM_DIR/oom/kills.log"; } 2> /dev/null); echo "${c:-0}"; }
kills_ge() { [ "$(kills)" -ge "$1" ]; }
stop() { timeout 30 bash "$S" stop > /dev/null 2>&1; }

# the real report: the kill at 11:33:31, masi's java in a global OOM
cat > "$W/fixture.log" << 'FIXTURE'
2027-01-02T11:33:31+00:00 ten kernel: kube-apiserver invoked oom-killer: gfp_mask=0x140cca(GFP_HIGHUSER_MOVABLE|__GFP_COMP), order=0, oom_score_adj=-997
2027-01-02T11:33:31+00:00 ten kernel: CPU: 1 UID: 0 PID: 1759 Comm: kube-apiserver Not tainted 6.12.124+deb13-amd64 #1  Debian 6.12.124-1
2027-01-02T11:33:31+00:00 ten kernel: Hardware name: QEMU Standard PC (i440FX + PIIX, 1996), BIOS 1.16.3-debian-1.16.3-2 04/01/2014
2027-01-02T11:33:31+00:00 ten kernel: Call Trace:
2027-01-02T11:33:31+00:00 ten kernel:  <TASK>
2027-01-02T11:33:31+00:00 ten kernel:  dump_stack_lvl+0x5d/0x80
2027-01-02T11:33:31+00:00 ten kernel:  dump_header+0x43/0x1aa
2027-01-02T11:33:31+00:00 ten kernel:  oom_kill_process.cold+0x8/0x8d
2027-01-02T11:33:31+00:00 ten kernel:  out_of_memory+0x219/0x4b0
2027-01-02T11:33:31+00:00 ten kernel:  __alloc_pages_slowpath.constprop.0+0xb21/0xea0
2027-01-02T11:33:31+00:00 ten kernel:  __alloc_pages_noprof+0x301/0x380
2027-01-02T11:33:31+00:00 ten kernel:  alloc_pages_mpol_noprof+0xd7/0x1c0
2027-01-02T11:33:31+00:00 ten kernel:  folio_alloc_noprof+0x5b/0xb0
2027-01-02T11:33:31+00:00 ten kernel:  __filemap_get_folio+0x1aa/0x300
2027-01-02T11:33:31+00:00 ten kernel:  filemap_fault+0x356/0xe50
2027-01-02T11:33:31+00:00 ten kernel:  __do_fault+0x30/0x170
2027-01-02T11:33:31+00:00 ten kernel:  do_fault+0x341/0x550
2027-01-02T11:33:31+00:00 ten kernel:  __handle_mm_fault+0x70d/0xfd0
2027-01-02T11:33:31+00:00 ten kernel:  handle_mm_fault+0xe2/0x2c0
2027-01-02T11:33:31+00:00 ten kernel:  do_user_addr_fault+0x217/0x650
2027-01-02T11:33:31+00:00 ten kernel:  exc_page_fault+0x7e/0x180
2027-01-02T11:33:31+00:00 ten kernel:  asm_exc_page_fault+0x26/0x30
2027-01-02T11:33:31+00:00 ten kernel: RIP: 0033:0x470ad2
2027-01-02T11:33:31+00:00 ten kernel: Code: cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc cc 55 48 89 e5 48 89 44 24 10 48 85 db 0f 86 38 01 00 00 <0f> b6 10 85 d2 75 0f 45 84 c0 75 0a 31 c0 31 db 89 d9 31 ff 5d c3
2027-01-02T11:33:31+00:00 ten kernel: RSP: 002b:00000b66a7f19be0 EFLAGS: 00010206
2027-01-02T11:33:31+00:00 ten kernel: RAX: 0000000004462e67 RBX: 0000000000226cc9 RCX: 0000000000226cc9
2027-01-02T11:33:31+00:00 ten kernel: RDX: 0000000000401000 RSI: 00000b66a7f19c24 RDI: 00000b66a7f19c48
2027-01-02T11:33:31+00:00 ten kernel: RBP: 00000b66a7f19be0 R08: 0000000000226c01 R09: 00000000005242cf
2027-01-02T11:33:31+00:00 ten kernel: R10: 0000000000000008 R11: 0000000000000015 R12: 00000b66a7f08460
2027-01-02T11:33:31+00:00 ten kernel: R13: 00000000000000c0 R14: 00000b66a7e7af00 R15: 00000b66a7f08510
2027-01-02T11:33:31+00:00 ten kernel:  </TASK>
2027-01-02T11:33:31+00:00 ten kernel: Mem-Info:
2027-01-02T11:33:31+00:00 ten kernel: active_anon:2395805 inactive_anon:1827685 isolated_anon:0
                                       active_file:42003 inactive_file:36847 isolated_file:0
                                       unevictable:7346 dirty:77 writeback:0
                                       slab_reclaimable:52236 slab_unreclaimable:85649
                                       mapped:933589 shmem:919463 pagetables:30196
                                       sec_pagetables:0 bounce:0
                                       kernel_misc_reclaimable:0
                                       free:33825 free_pcp:3373 free_cma:0
2027-01-02T11:33:31+00:00 ten kernel: Node 0 active_anon:9583220kB inactive_anon:7310740kB active_file:168272kB inactive_file:145828kB unevictable:29384kB isolated(anon):0kB isolated(file):0kB mapped:3733836kB dirty:308kB writeback:0kB shmem:3677852kB shmem_thp:0kB shmem_pmdmapped:0kB anon_thp:4608000kB writeback_tmp:0kB kernel_stack:66320kB pagetables:120784kB sec_pagetables:0kB all_unreclaimable? no
2027-01-02T11:33:31+00:00 ten kernel: Node 0 DMA free:11264kB boost:0kB min:56kB low:68kB high:80kB reserved_highatomic:0KB active_anon:0kB inactive_anon:0kB active_file:0kB inactive_file:0kB unevictable:0kB writepending:0kB present:15992kB managed:15360kB mlocked:0kB bounce:0kB free_pcp:0kB local_pcp:0kB free_cma:0kB
2027-01-02T11:33:31+00:00 ten kernel: lowmem_reserve[]: 0 2954 17930 17930 17930
2027-01-02T11:33:31+00:00 ten kernel: Node 0 DMA32 free:73280kB boost:0kB min:11128kB low:14152kB high:17176kB reserved_highatomic:0KB active_anon:1543668kB inactive_anon:1291444kB active_file:30436kB inactive_file:32364kB unevictable:1228kB writepending:52kB present:3129196kB managed:3063660kB mlocked:0kB bounce:0kB free_pcp:1104kB local_pcp:0kB free_cma:0kB
2027-01-02T11:33:31+00:00 ten kernel: lowmem_reserve[]: 0 0 14975 14975 14975
2027-01-02T11:33:31+00:00 ten kernel: Node 0 Normal free:56136kB boost:0kB min:56396kB low:71728kB high:87060kB reserved_highatomic:0KB active_anon:7872700kB inactive_anon:6186144kB active_file:128772kB inactive_file:123716kB unevictable:28156kB writepending:256kB present:15728640kB managed:15341328kB mlocked:21504kB bounce:0kB free_pcp:7380kB local_pcp:0kB free_cma:0kB
2027-01-02T11:33:31+00:00 ten kernel: lowmem_reserve[]: 0 0 0 0 0
2027-01-02T11:33:31+00:00 ten kernel: Node 0 DMA: 0*4kB 0*8kB 0*16kB 0*32kB 0*64kB 0*128kB 0*256kB 0*512kB 1*1024kB (U) 1*2048kB (M) 2*4096kB (M) = 11264kB
2027-01-02T11:33:31+00:00 ten kernel: Node 0 DMA32: 1221*4kB (UME) 738*8kB (UME) 603*16kB (UME) 388*32kB (UME) 188*64kB (UME) 88*128kB (UME) 18*256kB (UME) 10*512kB (UM) 7*1024kB (UM) 0*2048kB 0*4096kB = 73044kB
2027-01-02T11:33:31+00:00 ten kernel: Node 0 Normal: 1361*4kB (UME) 1142*8kB (UME) 489*16kB (UME) 295*32kB (UME) 109*64kB (UME) 47*128kB (UME) 22*256kB (UME) 7*512kB (UME) 1*1024kB (M) 0*2048kB 0*4096kB = 55076kB
2027-01-02T11:33:31+00:00 ten kernel: Node 0 hugepages_total=0 hugepages_free=0 hugepages_surp=0 hugepages_size=1048576kB
2027-01-02T11:33:31+00:00 ten kernel: Node 0 hugepages_total=0 hugepages_free=0 hugepages_surp=0 hugepages_size=2048kB
2027-01-02T11:33:31+00:00 ten kernel: 999760 total pagecache pages
2027-01-02T11:33:31+00:00 ten kernel: 0 pages in swap cache
2027-01-02T11:33:31+00:00 ten kernel: Free swap  = 0kB
2027-01-02T11:33:31+00:00 ten kernel: Total swap = 0kB
2027-01-02T11:33:31+00:00 ten kernel: 4718457 pages RAM
2027-01-02T11:33:31+00:00 ten kernel: 0 pages HighMem/MovableOnly
2027-01-02T11:33:31+00:00 ten kernel: 113370 pages reserved
2027-01-02T11:33:31+00:00 ten kernel: 0 pages hwpoisoned
2027-01-02T11:33:31+00:00 ten kernel: Tasks state (memory values in pages):
2027-01-02T11:33:31+00:00 ten kernel: [  pid  ]   uid  tgid total_vm      rss rss_anon rss_file rss_shmem pgtables_bytes swapents oom_score_adj name
2027-01-02T11:33:31+00:00 ten kernel: [    457]     0   457    21118      398      388        8         2   176128        0          -250 systemd-journal
2027-01-02T11:33:31+00:00 ten kernel: [    501]     0   501     8949      565      560        5         0    90112        0         -1000 systemd-udevd
2027-01-02T11:33:31+00:00 ten kernel: [    697]     0   697     1462      211      210        1         0    49152        0             0 dhclient
2027-01-02T11:33:31+00:00 ten kernel: [    702]   102   702     1639      106      102        4         0    57344        0             0 rpcbind
2027-01-02T11:33:31+00:00 ten kernel: [    789]   995   789     2217      312      306        6         0    61440        0          -900 dbus-daemon
2027-01-02T11:33:31+00:00 ten kernel: [    795]     0   795    54921      408      402        6         0    77824        0             0 rsyslogd
2027-01-02T11:33:31+00:00 ten kernel: [    797]     0   797     4806      366      360        6         0    81920        0             0 systemd-logind
2027-01-02T11:33:31+00:00 ten kernel: [    816]     0   816     1072       70       65        5         0    45056        0             0 cron
2027-01-02T11:33:31+00:00 ten kernel: [    817]     0   817     1312       55       54        1         0    49152        0             0 blkmapd
2027-01-02T11:33:31+00:00 ten kernel: [    820]   101   820     4981      196      190        6         0    69632        0             0 chronyd
2027-01-02T11:33:31+00:00 ten kernel: [    823]   101   823     2899      159      158        1         0    69632        0             0 chronyd
2027-01-02T11:33:31+00:00 ten kernel: [    903]   999   903   366606    11623    10106     1517         0   425984        0             0 consul
2027-01-02T11:33:31+00:00 ten kernel: [    906]     0   906    11473     3966     3962        4         0   118784        0             0 haproxy
2027-01-02T11:33:31+00:00 ten kernel: [    908] 63633   908   319434     2545     2543        2         0   163840        0             0 node_exporter
2027-01-02T11:33:31+00:00 ten kernel: [    911]     0   911   108158     2017     2010        7         0   151552        0             0 glusterd
2027-01-02T11:33:31+00:00 ten kernel: [    919]     0   919    65670     4538     4194      344         0   139264        0             0 tuned
2027-01-02T11:33:31+00:00 ten kernel: [    922]     0   922    29516     3380     3377        3         0   139264        0             0 unattended-upgr
2027-01-02T11:33:31+00:00 ten kernel: [    923]     0   923   984839    41267    39249     2013         5   876544        0          -999 containerd
2027-01-02T11:33:31+00:00 ten kernel: [    934]     0   934     1292       61       58        3         0    49152        0             0 agetty
2027-01-02T11:33:31+00:00 ten kernel: [    945]     0   945     2946      313      307        6         0    69632        0         -1000 sshd
2027-01-02T11:33:31+00:00 ten kernel: [    963]   105   963    85725    28028    28024        4         0   389120        0             0 haproxy
2027-01-02T11:33:31+00:00 ten kernel: [   1003]   988  1003    76638      251      243        8         0   102400        0             0 polkitd
2027-01-02T11:33:31+00:00 ten kernel: [   1076]     0  1076   251052     3038     3015       23         0   208896        0             0 glusterfsd
2027-01-02T11:33:31+00:00 ten kernel: [   1092]     0  1092   349746     4166     4142       24         0   253952        0             0 glusterfsd
2027-01-02T11:33:31+00:00 ten kernel: [   1108]     0  1108   267501     3087     3064       23         0   221184        0             0 glusterfsd
2027-01-02T11:33:31+00:00 ten kernel: [   1124]     0  1124   283950     3238     3206       32         0   229376        0             0 glusterfsd
2027-01-02T11:33:31+00:00 ten kernel: [   1140]     0  1140   251052     3240     3016      224         0   217088        0             0 glusterfsd
2027-01-02T11:33:31+00:00 ten kernel: [   1157]     0  1157   336415     4975     4968        7         0   278528        0             0 glusterfs
2027-01-02T11:33:31+00:00 ten kernel: [   1272]     0  1272   364091    42329    39493     2836         0   589824        0          -999 kubelet
2027-01-02T11:33:31+00:00 ten kernel: [   1406]     0  1406   317215     2182     1372      810         0   135168        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   1436]     0  1436   317215     2433     1623      810         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   1449] 65535  1449      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   1475]     0  1475   317215     1897     1438      459         0   118784        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   1481] 65535  1481      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   1508]     0  1508   317215     3020     1971     1049         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   1551] 65535  1551      255       12       11        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   1568] 65535  1568      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   1644]     0  1644   816930   443010   440018     2992         0  4018176        0          -997 kube-apiserver
2027-01-02T11:33:31+00:00 ten kernel: [   1674]     0  1674  2976650    32070    30331     1739         0   536576        0          -997 etcd
2027-01-02T11:33:31+00:00 ten kernel: [   1980]     0  1980   317151     2907     2058      849         0   135168        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   2015]     0  2015   317215     2305     1525      780         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   2042] 65535  2042      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   2048] 65535  2048      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   2062]     0  2062   317231     2795     1731     1064         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   2086] 65535  2086      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   2205]     0  2205     1061       37       36        1         0    49152        0          -997 cilium-envoy-st
2027-01-02T11:33:31+00:00 ten kernel: [   2248]     0  2248   876897     5680     5487      192         1   385024        0          -997 cilium-envoy
2027-01-02T11:33:31+00:00 ten kernel: [   2641]     0  2641   422356    66950    64828     2122         0   950272        0          -997 cilium-agent
2027-01-02T11:33:31+00:00 ten kernel: [   2890]     0  2890   316117     1132     1130        2         0    94208        0          -997 cilium-health-r
2027-01-02T11:33:31+00:00 ten kernel: [   3821]     0  3821   317215     2424     1640      784         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   3850] 65535  3850      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   3901]     0  3901   317151     2197     1714      483         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   3935]     0  3935   317215     2711     1915      796         0   139264        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   3966]  1001  3966      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   4015] 65535  4015      255       12       11        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   4076]  1001  4076     2613      396      394        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4142]  1001  4142     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4143]  1001  4143     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4144]  1001  4144     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4145]  1001  4145     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4146]  1001  4146     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4147]  1001  4147     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4148]  1001  4148     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4149]  1001  4149     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4150]  1001  4150     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4151]  1001  4151     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4152]  1001  4152     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4153]  1001  4153     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4154]  1001  4154     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4155]  1001  4155     2735      514      512        1         1    61440        0          1000 nginx
2027-01-02T11:33:31+00:00 ten kernel: [   4199] 65532  4199   332854     4390     4388        2         0   262144        0          1000 hubble-relay
2027-01-02T11:33:31+00:00 ten kernel: [   4207]     0  4207   328488     5986     4532     1454         0   241664        0          1000 local-path-prov
2027-01-02T11:33:31+00:00 ten kernel: [   4256]  1001  4256   333106     4404     4402        2         0   266240        0          1000 backend
2027-01-02T11:33:31+00:00 ten kernel: [   5397]     0  5397   317151     2265     1466      799         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   5424] 65535  5424      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   5446]     0  5446   317215     2495     1695      800         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   5482] 65532  5482   334995     5576     5076      500         0   294912        0           997 coredns
2027-01-02T11:33:31+00:00 ten kernel: [   5484] 65535  5484      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   5531] 65532  5531   334865     5464     4962      502         0   290816        0           997 coredns
2027-01-02T11:33:31+00:00 ten kernel: [   6084]     0  6084   317215     1817     1359      458         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   6108] 65535  6108      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   6247]     0  6247      409       14       13        1         0    45056        0          1000 sleep
2027-01-02T11:33:31+00:00 ten kernel: [   7377]     0  7377   317215     3138     2095     1043         0   135168        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   7414]   999  7414      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   7431]     0  7431   317215     2648     1849      799         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   7461] 65535  7461      255       12       11        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   7488]     0  7488   317215     2442     1627      815         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   7519]     0  7519   317215     2757     1833      924         0   139264        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   7542] 65535  7542      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   7544] 65535  7544      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   7563]     0  7563   317215     2579     1500     1079         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   7599] 65535  7599      255       12       11        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   7618]   999  7618      693       91       25       66         0    49152        0          1000 tini
2027-01-02T11:33:31+00:00 ten kernel: [   7638]   999  7638   380959    10306    10161      145         0   491520        0          1000 argocd-applicat
2027-01-02T11:33:31+00:00 ten kernel: [   7681]   999  7681      693       90       24       66         0    45056        0           944 tini
2027-01-02T11:33:31+00:00 ten kernel: [   7688]   999  7688      693       91       25       66         0    49152        0           993 tini
2027-01-02T11:33:31+00:00 ten kernel: [   7725]   999  7725   380327    10173    10104       69         0   483328        0           993 argocd-server
2027-01-02T11:33:31+00:00 ten kernel: [   7726]   999  7726   754145   138235   138035      200         0  3399680        0           944 argocd-applicat
2027-01-02T11:33:31+00:00 ten kernel: [   7776]   999  7776      693       27       25        2         0    40960        0           986 tini
2027-01-02T11:33:31+00:00 ten kernel: [   7788]   999  7788   381175    17510    17507        3         0   630784        0           986 argocd-repo-ser
2027-01-02T11:33:31+00:00 ten kernel: [   7798]   999  7798    19852       86       85        1         0    49152        0           986 gpg-agent
2027-01-02T11:33:31+00:00 ten kernel: [   7821]   999  7821    23416     7748     7551      197         0   217088        0           997 redis-server
2027-01-02T11:33:31+00:00 ten kernel: [   8325]     0  8325   317215     2279     1355      924         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   8349] 65535  8349      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   8387]     0  8387   317215     2424     1409     1015         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   8394]     0  8394   317215     2758     1744     1014         0   135168        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [   8435] 65535  8435      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   8437] 65535  8437      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [   8496] 65532  8496   341113    19173    19132       41         0   323584        0           993 cainjector
2027-01-02T11:33:31+00:00 ten kernel: [   8559] 65532  8559   338662     7477     7260      217         0   348160        0           993 controller
2027-01-02T11:33:31+00:00 ten kernel: [   8590] 65532  8590   332937     3444     3442        2         0   258048        0           997 webhook
2027-01-02T11:33:31+00:00 ten kernel: [  17409]     0 17409   317215     2316     1749      567         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  17435] 65535 17435      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  18073]     0 18073   317215     2871     2106      765         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  18097]    26 18097      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  18478]    26 18478   332035     5736     5592      144         0   258048        0           986 manager
2027-01-02T11:33:31+00:00 ten kernel: [  18505]    26 18505    56989     5481      664       13      4804   176128        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18507]    26 18507    17356      651      650        1         0   118784        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18508]    26 18508    57020     1813      676        1      1136   167936        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18509]    26 18509    57020      900      675        1       224   159744        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18510]    26 18510    57062     5033      722        1      4310   180224        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18511]    26 18511    57018     1349      675        1       673   159744        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18513]    26 18513    57020     1816      674        1      1141   139264        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18514]    26 18514    57384     1103      738        1       364   163840        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18515]    26 18515    57014      769      677        1        91   131072        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18516]    26 18516    57386     1004      736        1       267   147456        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  18934]     0 18934   317215     2153     1718      435         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  18958] 65535 18958      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  19395]     0 19395   317215     2411     1631      780         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  19424] 65535 19424      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  19449]     0 19449   317151     1239     1237        2         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  19473] 65535 19473      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  19530]     0 19530   317215     2276     1462      814         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  19580] 65535 19580      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  19742]     0 19742   317279     1997     1560      437         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  19765] 65535 19765      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  20096]     0 20096   317215     2109     1666      443         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  20121] 65535 20121      255       12       11        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  20263]     0 20263   317279     2784     2038      746         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  20306] 10001 20306      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  20321]     0 20321   317215     2729     2294      435         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  20355]     0 20355   317215     2212     1431      781         0   139264        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  20404]     0 20404   317279     3039     2274      765         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  20411] 65535 20411      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  20430] 65535 20430      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  20452] 65535 20452      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  20492]     0 20492   333681     2243     1806      437         0   139264        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  20515] 65535 20515      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  20542]     0 20542   344518     3635     3633        2         0   225280        0           997 caddy
2027-01-02T11:33:31+00:00 ten kernel: [  20599]     0 20599   327985     3778     3776        2         0   221184        0           997 caddy
2027-01-02T11:33:31+00:00 ten kernel: [  20647]     0 20647   317215     2232     1467      765         0   135168        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  20672] 65534 20672      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  21314]     0 21314   365240    13260    12371      889         0   393216        0           986 scylla-operator
2027-01-02T11:33:31+00:00 ten kernel: [  21474]     0 21474   348486     4327     3630      697         0   282624        0           999 scylla-operator
2027-01-02T11:33:31+00:00 ten kernel: [  21548] 65534 21548   351755     7861     6696     1165         0   315392        0           993 operator
2027-01-02T11:33:31+00:00 ten kernel: [  21947]     0 21947   317215     2466     1686      780         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  21980]  1000 21980      255       12       11        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  22165]  1000 22165   425597    69484    68617      867         0  1007616        0           986 prometheus
2027-01-02T11:33:31+00:00 ten kernel: [  22197]  1000 22197   325970     4808     4806        2         0   221184        0           999 prometheus-conf
2027-01-02T11:33:31+00:00 ten kernel: [  29903]     0 29903     9723     1941     1717      224         0   102400        0           993 valkey-server
2027-01-02T11:33:31+00:00 ten kernel: [  29933]  1000 29933  1630986     8527     8526        1         0   622592        0           997 bun
2027-01-02T11:33:31+00:00 ten kernel: [  30264] 10001 30264   353100     8769     8431      338         0   860160        0           986 rustfs
2027-01-02T11:33:31+00:00 ten kernel: [  30489]   100 30489   344930     4268     4266        2         0   229376        0           993 api
2027-01-02T11:33:31+00:00 ten kernel: [  32882]     0 32882   317151     1812     1810        2         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  32906]  1000 32906      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  45324]     0 45324   317215     1832     1121      711         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  45367] 65535 45367      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  45401]     0 45401   317215     1556     1132      424         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  45434]     0 45434   333609     5313     5311        2         0   278528        0          -997 install-cni
2027-01-02T11:33:31+00:00 ten kernel: [  45441] 65535 45441      255       12       11        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  45483]  1000 45483   333261     7102     6874      228         0   294912        0           997 metrics-server
2027-01-02T11:33:31+00:00 ten kernel: [  45592]     0 45592   317215     2490     1593      897         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  45639] 65535 45639      255       12       11        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  45703]     0 45703   317279     2117     1204      913         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  45726] 65535 45726      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  46062]     0 46062   321494     4423     3989      434         0   233472        0          1000 webhook
2027-01-02T11:33:31+00:00 ten kernel: [  46195]     0 46195   317215     2388     1705      683         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  46239] 65535 46239      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  46264]     0 46264   317215     1715     1292      423         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  46295] 65535 46295      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  46329]     0 46329   317151     2319     1636      683         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  46355] 65535 46355      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  46432]     0 46432   317215     1715     1292      423         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  46455] 65535 46455      255       12       11        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  46494]  1337 46494   380511    21424    19928     1496         0   618496        0           986 pilot-discovery
2027-01-02T11:33:31+00:00 ten kernel: [  46582]     0 46582   317215     1938     1479      459         0   139264        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  46606]     0 46606      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  46705]     0 46705   317215     1708     1285      423         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  46728] 65535 46728      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  46753]  1337 46753   322801     2727     2725        2         0   180224        0           995 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  46858]  1337 46858   834306     7848     7589      259         0   315392        0           995 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  46905]   998 46905   315445     3012     3010        2         0   188416        0           993 scylla-manager
2027-01-02T11:33:31+00:00 ten kernel: [  47113]     0 47113   317279     2859     1930      929         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  47140]     0 47140   317279     2094     1411      683         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  47169] 65534 47169      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  47175] 65534 47175      255       12       11        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  47325]  1337 47325   339267     5560     4293     1267         0   200704        0           993 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  47327]  1337 47327   322801     5617     4319     1298         0   192512        0           993 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  47379]  1337 47379   834306    10374     9889      485         0   331776        0           993 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  47386]  1337 47386   834306    10489    10073      416         0   339968        0           993 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  47598]     0 47598   317215     1694     1271      423         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  47621] 65535 47621      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  47664]  1337 47664   322801     2807     2805        2         0   184320        0           995 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  47702]  1000 47702   387385    14549    14392      157         0   606208        0          1000 external-secret
2027-01-02T11:33:31+00:00 ten kernel: [  47731]  1337 47731   834306     8415     8094      321         0   315392        0           995 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  47813]  1000 47813   387207    14340    12873     1467         0   581632        0          1000 external-secret
2027-01-02T11:33:31+00:00 ten kernel: [  47857]  1000 47857   387205     8477     8475        2         0   540672        0          1000 external-secret
2027-01-02T11:33:31+00:00 ten kernel: [  48114]     0 48114   348488     3644     3367      277         0   303104        0           986 scylla-operator
2027-01-02T11:33:31+00:00 ten kernel: [  48140]     0 48140   348360     3337     3333        4         0   290816        0           998 scylla-operator
2027-01-02T11:33:31+00:00 ten kernel: [  48170]     0 48170   348360     3145     2941      204         0   294912        0           998 scylla-operator
2027-01-02T11:33:31+00:00 ten kernel: [  48410]     0 48410   333493     2614     2612        2         0   196608        0           999 scylla-manager-
2027-01-02T11:33:31+00:00 ten kernel: [  48541]     0 48541   310804     1285     1283        2         0   122880        0           998 node_exporter
2027-01-02T11:33:31+00:00 ten kernel: [  48577]     0 48577     7352     4063     4061        2         0    94208        0           986 ld.so
2027-01-02T11:33:31+00:00 ten kernel: [  48637]     0 48637     7450     3251     3250        1         0    98304        0           986 supervisord
2027-01-02T11:33:31+00:00 ten kernel: [  48643]     0 48643 4295014125    19731    19071      660         0   479232        0           986 scylla
2027-01-02T11:33:31+00:00 ten kernel: [  48644]     0 48644     1185       86       85        1         0    49152        0           986 scylla-housekee
2027-01-02T11:33:31+00:00 ten kernel: [  48881]     0 48881     1339       53       52        1         0    45056        0           986 sleep
2027-01-02T11:33:31+00:00 ten kernel: [  49515]     0 49515   333553     2326     1743      583         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  49542]   100 49542      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  49620]     0 49620   317151     1860     1442      418         0   139264        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  49646]  1000 49646      255       12       11        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  49670]   100 49670    23284      567      565        2         0    90112        0           999 apt-cacher-ng
2027-01-02T11:33:31+00:00 ten kernel: [  49872]  1337 49872   322866     4161     4159        2         0   204800        0           986 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  49987]     0 49987   317215     1989     1410      579         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  50036]  1000 50036      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  50049]     0 50049   317279     2012     1393      619         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  50052]  1337 50052   834307    10755    10502      253         0   348160        0           986 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  50083]  1000 50083      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  50298]     0 50298   317151     1977     1411      566         0   135168        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  50405]  1000 50405      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  50712]     0 50712   317215     1788     1376      412         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  50749]  1000 50749      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  50783]     0 50783   317215     1778     1376      402         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  50815]     0 50815   317215     2158     1363      795         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  50831]     0 50831   317215     2282     1848      434         0   135168        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  50862]   101 50862      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  50879] 65535 50879      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  50880]   101 50880      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  50899]     0 50899   317215     2086     1433      653         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  50935]   999 50935      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  50964]     0 50964   317215     1962     1420      542         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  50990]  1000 50990      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  51065]  1337 51065   322802     5797     4485     1312         0   192512        0           979 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  51076]  1337 51076   339204     4853     4308      545         0   196608        0           979 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  51147]  1337 51147   322802     5066     4521      545         0   200704        0           986 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  51223]  1337 51223   834307    10231     9813      418         0   344064        0           979 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  51237]  1337 51237   834307    10090     9710      380         0   331776        0           979 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  51360]  1337 51360   834307    10222     9747      475         0   335872        0           986 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  51432]  1337 51432   322802     4352     4350        2         0   196608        0           995 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  51468]  1337 51468   339204     4521     4358      163         0   200704        0           995 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  51479]  1337 51479   339204     4240     4238        2         0   200704        0           979 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  51524]  1337 51524   834307     9345     9103      242         0   323584        0           995 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  51562]  1337 51562   834307     9641     9377      264         0   335872        0           995 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  51573]  1337 51573   834307     9674     9248      426         0   348160        0           979 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  51615]  1337 51615   339268     3963     3961        2         0   200704        0           979 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  51645]  1337 51645   322802     4480     4063      417         0   192512        0           995 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  51669]  1337 51669   322802     3818     3771       47         0   188416        0           986 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  51679]   101 51679     2662      439      437        1         1    61440        0           997 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  51714]   101 51714     2785      557      555        1         1    61440        0           997 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  51715]   101 51715     2785      557      555        1         1    61440        0           997 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  51720]  1337 51720   834307    11425    10441      984         0   335872        0           979 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  51733]  1337 51733   832258     9998     9117      881         0   327680        0           995 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  51744]  1337 51744   834307    10479     9644      835         0   331776        0           986 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  51826]   101 51826     2662      440      438        1         1    61440        0           997 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  51839]   101 51839     2785      558      556        1         1    57344        0           997 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  51840]   101 51840     2785      558      556        1         1    57344        0           997 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  51857]   101 51857     2618      393      391        1         1    61440        0           999 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  51893]   101 51893     2637      412      410        1         1    57344        0           999 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  52287]     0 52287   333617     2210     1467      743         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  52310]   999 52310      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  52458]  1337 52458   339204     3755     3753        2         0   196608        0           995 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  52511]  1337 52511   834307     9593     9222      371         0   323584        0           995 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  52860]     0 52860   317279     1776     1380      396         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  52884]  1000 52884      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  53238]  1337 53238   339271     4330     4328        2         0   200704        0           972 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  53324]  1337 53324   834310    10414    10223      191         0   331776        0           972 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  53941]     0 53941   317215     2024     1420      604         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  53991]     0 53991      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  54025]     0 54025   317215     1744     1379      365         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  54062]    26 54062      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  54296]     0 54296   317215     2437     1802      635         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  54321] 65535 54321      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  54460]  1337 54460   322805     3921     3919        2         0   188416        0           979 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  54505]  1337 54505   834310    10547    10073      474         0   335872        0           979 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  56263]   999 56263     1271      105      103        2         0    53248        0           986 start.sh
2027-01-02T11:33:31+00:00 ten kernel: [  56276]   999 56276     4981     1240     1238        2         0    77824        0           986 Xvfb
2027-01-02T11:33:31+00:00 ten kernel: [  56277]   999 56277      661       30       28        2         0    40960        0           986 dumb-init
2027-01-02T11:33:31+00:00 ten kernel: [  56278]   999 56278   479818    54834    53843      991         0  4870144        0           986 node-MainThread
2027-01-02T11:33:31+00:00 ten kernel: [  56401]  1000 56401   328468     3995     3653      342         0   233472        0           986 versitygw
2027-01-02T11:33:31+00:00 ten kernel: [  56435]   999 56435      220       24       14       10         0    45056        0           997 tini
2027-01-02T11:33:31+00:00 ten kernel: [  56451]   999 56451    12756     2221     2154       67         0   122880        0           997 valkey-server
2027-01-02T11:33:31+00:00 ten kernel: [  56790]     0 56790   317215     1765     1315      450         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  56813] 65535 56813      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  56990]     0 56990   317151     1649     1279      370         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  57013]     0 57013      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  58526]  1000 58526  1631937   232218   231577      641         0  2641920        0           972 java
2027-01-02T11:33:31+00:00 ten kernel: [  58999]    26 58999    58960     4932     2019        1      2912   200704        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  59000]    26 59000    59270     5226     2305        1      2920   204800        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  59001]    26 59001    58938     4962     1994       32      2936   200704        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  59200]     0 59200   348428     3930     3928        2         0   303104        0           944 scylla-operator
2027-01-02T11:33:31+00:00 ten kernel: [  59228]     0 59228   348362     2918     2914        4         0   294912        0           998 scylla-operator
2027-01-02T11:33:31+00:00 ten kernel: [  59278]     0 59278   348362     2830     2640      190         0   286720        0           998 scylla-operator
2027-01-02T11:33:31+00:00 ten kernel: [  59560]    26 59560   330064     4567     4565        2         0   258048        0           972 manager
2027-01-02T11:33:31+00:00 ten kernel: [  60670]     0 60670   317215     1932     1376      556         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  60724]     0 60724      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  60931]     0 60931   317215     1798     1302      496         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  61033] 65534 61033      255       12       11        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  61074]     0 61074   317151     1658     1275      383         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  61115] 65535 61115      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  61155]     0 61155   317215     1736     1355      381         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  61200]   101 61200      255       12       11        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  61238]     0 61238   317215     2284     1916      368         0   135168        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  61272]   101 61272      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  61481]  1337 61481   339269     4063     3637      426         0   204800        0           993 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  61603]  1337 61603   834308    11943    11571      372         0   352256        0           993 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  61646]  1337 61646   339269     3545     3543        2         0   200704        0           995 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  61654]  1337 61654   322867     4190     4188        2         0   204800        0           995 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  61689]  1337 61689   832259    10573    10295      278         0   339968        0           995 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  61695]  1337 61695   832259    10626    10344      282         0   335872        0           995 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  62017]     0 62017   317279     1847     1476      371         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  62048]    26 62048      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  62279]   101 62279     2623      391      389        1         1    57344        0           999 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  62286]   101 62286     2623      399      397        1         1    57344        0           999 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  62400]   101 62400     2634      410      408        1         1    57344        0           999 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  62401]   101 62401     2634      405      403        1         1    53248        0           999 nginx
2027-01-02T11:33:31+00:00 ten kernel: [  62612]     0 62612   317279     1954     1398      556         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  62635] 10001 62635      255       12       11        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  62683]    26 62683   329996     5362     5360        2         0   253952        0           972 manager
2027-01-02T11:33:31+00:00 ten kernel: [  62788]  1001 62788      669       31       29        2         0    45056        0           979 tini
2027-01-02T11:33:31+00:00 ten kernel: [  63629]     0 63629   333617     2061     1323      738         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  63673] 65534 63673      255       11       10        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  64044]     0 64044   317215     1958     1478      480         0   126976        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  64085] 10001 64085      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  64588]     0 64588   317215     1796     1418      378         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  64622] 65534 64622      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  64859]  1337 64859   339269     4280     4230       50         0   188416        0           993 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  64868]  1337 64868   322869     6061     6059        2         0   208896        0           972 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  64948]  1337 64948   834310    11628    11135      493         0   348160        0           972 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  64962]  1337 64962   834308     9958     9723      235         0   339968        0           993 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  64999]  1001 64999  2974192   142343   141780      555         8  2060288        0           979 java
2027-01-02T11:33:31+00:00 ten kernel: [  65784]     0 65784   317215     1879     1384      495         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  65812]   101 65812      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  66055]     0 66055   317215     1833     1430      403         0   135168        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  66086]   472 66086      255       11       10        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  66144]  1337 66144   339205     4280     3814      466         0   200704        0           986 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  66197]  1337 66197   834308    12004    11103      901         0   339968        0           986 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  66210]    26 66210    58925     4965     1985       31      2949   200704        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  66267]  1337 66267   339269     6327     5418      909         0   204800        0           993 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  66317]  1337 66317   834308    11230    10971      259         0   339968        0           993 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  66335]     0 66335   333553     2468     1972      496         0   139264        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  66373]    26 66373      255       10        9        1         0    36864        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  66585]     0 66585  1406789     7808     7800        8         0   360448        0          1000 velero
2027-01-02T11:33:31+00:00 ten kernel: [  66727]     0 66727   316709     2615     2613        2         0   192512        0           997 scylla-manager-
2027-01-02T11:33:31+00:00 ten kernel: [  66778]    26 66778   346260     3944     3942        2         0   233472        0           993 manager
2027-01-02T11:33:31+00:00 ten kernel: [  66825]     0 66825   310806     1292     1290        2         0   118784        0           998 node_exporter
2027-01-02T11:33:31+00:00 ten kernel: [  66953]     0 66953     7446     4069     4067        2         0    98304        0           944 ld.so
2027-01-02T11:33:31+00:00 ten kernel: [  67038] 65534 67038   347540    19935    19214      721         0   380928        0           993 kube-state-metr
2027-01-02T11:33:31+00:00 ten kernel: [  67121]     0 67121     7442     3256     3255        1         0   102400        0           944 supervisord
2027-01-02T11:33:31+00:00 ten kernel: [  67195]     0 67195 4295038776    28496    27654      842         0   602112        0           944 scylla
2027-01-02T11:33:31+00:00 ten kernel: [  67273]    26 67273   332037     6304     6041      263         0   278528        0           993 manager
2027-01-02T11:33:31+00:00 ten kernel: [  67332] 65534 67332   321583     4321     4319        2         0   184320        0           997 blackbox_export
2027-01-02T11:33:31+00:00 ten kernel: [  67364] 65534 67364   325446     1934     1932        2         0   196608        0           999 prometheus-conf
2027-01-02T11:33:31+00:00 ten kernel: [  67375]    26 67375    56995     5487      671       12      4804   176128        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  67380]    26 67380    17361      659      658        1         0   118784        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  67381]    26 67381    57026     1831      684        1      1146   176128        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  67382]    26 67382    57026      938      683        1       254   155648        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  67383]    26 67383    57092     5082      741        1      4340   184320        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  67384]    26 67384    57034     1383      683        1       699   155648        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  67404]    26 67404    57026     1847      683        1      1163   139264        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  67405]    26 67405    57388     1131      746        1       384   163840        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  67406]    26 67406    57028      794      686        1       107   131072        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  67407]    26 67407    57388     1011      744        1       266   151552        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  68138]     0 68138   333553     1755     1293      462         0   131072        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  68163] 65535 68163      255       10        9        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  68220]  1001 68220      671       34       32        2         0    45056        0           986 tini
2027-01-02T11:33:31+00:00 ten kernel: [  68243]  1001 68243   438796    39406    39330       68         8   585728        0           986 java
2027-01-02T11:33:31+00:00 ten kernel: [  68311]     0 68311    48240     7384     7049      335         0   339968        0           993 fluent-bit
2027-01-02T11:33:31+00:00 ten kernel: [  68931] 65534 68931   318911     2960     2281      679         0   151552        0           999 pushgateway
2027-01-02T11:33:31+00:00 ten kernel: [  69549]  1002 69549  1389787     7451     6817      634         0   356352        0           993 velero
2027-01-02T11:33:31+00:00 ten kernel: [  69791] 65534 69791   324583     3708     3520      188         0   196608        0           993 alertmanager
2027-01-02T11:33:31+00:00 ten kernel: [  70075] 65534 70075   331530    11327     9664     1663         0   294912        0           993 centrifugo
2027-01-02T11:33:31+00:00 ten kernel: [  70415] 65534 70415   331530    11301     9639     1662         0   290816        0           993 centrifugo
2027-01-02T11:33:31+00:00 ten kernel: [  70950]   472 70950   454994    43080    41480     1600         0  1069056        0           993 grafana
2027-01-02T11:33:31+00:00 ten kernel: [  71147]   472 71147   334155     2067     2065        2         0   225280        0           993 gpx_grafana_clo
2027-01-02T11:33:31+00:00 ten kernel: [  71154]   472 71154   339759     2102     2100        2         0   167936        0           993 gpx_grafana_ela
2027-01-02T11:33:31+00:00 ten kernel: [  71161]   472 71161   321906     1073     1071        2         0   159744        0           993 gpx_grafana-azu
2027-01-02T11:33:31+00:00 ten kernel: [  71168]   472 71168   339951     1749     1747        2         0   167936        0           993 gpx_grafana_pos
2027-01-02T11:33:31+00:00 ten kernel: [  71175]   472 71175   323446     1159     1157        2         0   159744        0           993 gpx_grafana-pyr
2027-01-02T11:33:31+00:00 ten kernel: [  71182]   472 71182   322947     1004     1002        2         0   159744        0           993 gpx_grafana_inf
2027-01-02T11:33:31+00:00 ten kernel: [  71189]   472 71189   322569      949      947        2         0   151552        0           993 gpx_grafana-jae
2027-01-02T11:33:31+00:00 ten kernel: [  71196]   472 71196   325355     1674     1672        2         0   184320        0           993 gpx_grafana-lok
2027-01-02T11:33:31+00:00 ten kernel: [  71203]   472 71203   323434     1008     1006        2         0   163840        0           993 gpx_grafana-mss
2027-01-02T11:33:31+00:00 ten kernel: [  71210]   472 71210   322254      963      961        2         0   155648        0           993 gpx_grafana-mys
2027-01-02T11:33:31+00:00 ten kernel: [  71217]   472 71217   322412      940      938        2         0   151552        0           993 gpx_grafana-ope
2027-01-02T11:33:31+00:00 ten kernel: [  71224]   472 71224   323961     2544     2542        2         0   184320        0           993 gpx_grafana-pro
2027-01-02T11:33:31+00:00 ten kernel: [  71231]   472 71231   323414     1881     1879        2         0   172032        0           993 gpx_grafana_clo
2027-01-02T11:33:31+00:00 ten kernel: [  71238]   472 71238   322339      964      962        2         0   159744        0           993 gpx_grafana-tem
2027-01-02T11:33:31+00:00 ten kernel: [  71245]   472 71245   322097      933      931        2         0   155648        0           993 gpx_grafana-zip
2027-01-02T11:33:31+00:00 ten kernel: [  71296]    26 71296    57832     3843     1139        1      2703   208896        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  71336]    26 71336    58925     4926     1985       31      2910   200704        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  71415]   472 71415   324878     1963     1961        2         0   176128        0           993 gpx_clickhouse_
2027-01-02T11:33:31+00:00 ten kernel: [  71664]   101 71664  1433448    81652    79047     2605         0  6332416        0           986 clickhouse-serv
2027-01-02T11:33:31+00:00 ten kernel: [  73160] 10001 73160   443016    75002    72375     2627         0  1028096        0           986 mimir
2027-01-02T11:33:31+00:00 ten kernel: [  76359] 10001 76359   393148    28747    27933      814         0   626688        0           986 tempo
2027-01-02T11:33:31+00:00 ten kernel: [  78488]  1000 78488  3339810   181266    83921      625     96720  1978368        0           979 java
2027-01-02T11:33:31+00:00 ten kernel: [  78612]  1000 78612  3672973   212548    96912     2313    113323  2351104        0           979 java
2027-01-02T11:33:31+00:00 ten kernel: [  79250]  1000 79250  3439464   204484    93338      761    110385  2207744        0           986 java
2027-01-02T11:33:31+00:00 ten kernel: [  79472]  1000 79472  3875438   326397   195065      260    131072  3391488        0           979 java
2027-01-02T11:33:31+00:00 ten kernel: [  80025]  1000 80025  5852566   269715   116320      363    153032  2891776        0           979 java
2027-01-02T11:33:31+00:00 ten kernel: [  83186]    26 83186    57827     4597     1095     1457      2045   200704        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  85664]    26 85664    58942     4984     2007        1      2976   200704        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  85665]    26 85665    58978     4967     2002       32      2933   200704        0           986 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  88094]     0 88094   317215     1618     1148      470         0   122880        0          -998 containerd-shim
2027-01-02T11:33:31+00:00 ten kernel: [  88118] 65535 88118      255       12       11        1         0    40960        0          -998 pause
2027-01-02T11:33:31+00:00 ten kernel: [  88143]  1337 88143   363589    13871    11279     2592         0   450560        0           986 pilot-discovery
2027-01-02T11:33:31+00:00 ten kernel: [  90275]  1337 90275   339271     4673     4671        2         0   200704        0           972 pilot-agent
2027-01-02T11:33:31+00:00 ten kernel: [  90303]    26 90303   348509     8081     7422      659         0   286720        0           972 manager
2027-01-02T11:33:31+00:00 ten kernel: [  90323]  1337 90323   834310    10525    10283      242         0   339968        0           972 envoy
2027-01-02T11:33:31+00:00 ten kernel: [  90854]    26 90854   161483    10395      672        2      9721   229376        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  90869]    26 90869    17380      666      665        1         0   114688        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  90871]    26 90871   161481     1947      682        1      1264   192512        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  90872]    26 90872   161481     1023      680        1       342   180224        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  90873]    26 90873   161521   116746      710      225    115811  1105920        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  90874]    26 90874   161481     1797      677        1      1119   151552        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  90875]    26 90875   161946   117857      886        1    116970  1126400        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  94000]  1001 94000      668       35       29        6         0    49152        0           972 tini
2027-01-02T11:33:31+00:00 ten kernel: [  94019]  1001 94019   496043    68330    68199      104        27   835584        0           972 java
2027-01-02T11:33:31+00:00 ten kernel: [  97536]    26 97536    57801     5237     1118     1223      2896   200704        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97537]    26 97537    57734     3476     1004        1      2471   200704        0           993 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97659]    26 97659   332107     6692     5965      727         0   282624        0           972 manager
2027-01-02T11:33:31+00:00 ten kernel: [  97688]    26 97688   161483    10745      672      352      9721   229376        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97690]    26 97690    17380      666      665        1         0   118784        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97693]    26 97693   161481     5528      682        1      4845   471040        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97694]    26 97694   161481     1431      680        1       750   274432        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97695]    26 97695   161509    39668      692        1     38975   466944        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97696]    26 97696   161481     1988      678        1      1309   163840        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97745]    26 97745   161481     4996      679      116      4201   172032        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97746]    26 97746   161875     1793      758      699       336   184320        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97747]    26 97747   161507      773      681        1        91   139264        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97748]    26 97748   161873      997      751        1       245   159744        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97781]    26 97781   163117    35776     1823        1     33952   679936        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97786]    26 97786   162983    91788     1649        1     90138  1097728        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97787]    26 97787   162188     4868     1010     1422      2436   225280        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97789]    26 97789   162006     2337      890        1      1446   188416        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97791]    26 97791   162006     2337      890        1      1446   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97798]    26 97798   162006     2322      890        1      1431   188416        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97804]    26 97804   162006     2323      890        1      1432   188416        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97818]    26 97818   162006     2358      890        1      1467   188416        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97826]    26 97826   162006     2358      890        1      1467   188416        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97828]    26 97828   162006     2343      890        1      1452   188416        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97833]    26 97833   162006     2345      890        1      1454   188416        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97837]    26 97837   162006     2360      890        1      1469   188416        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97872]    26 97872   162460     1238     1081       17       140   155648        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  97873]    26 97873   162044     1779      890       12       877   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  98262] 10001 98262   332323    11241     9964     1277         0   315392        0           986 manager
2027-01-02T11:33:31+00:00 ten kernel: [  98355] 10001 98355   329856     3903     3901        2         0   241664        0           997 manager
2027-01-02T11:33:31+00:00 ten kernel: [  98469]     0 98469   328487     8499     7296     1203         0   270336        0          -997 kube-scheduler
2027-01-02T11:33:31+00:00 ten kernel: [  98659]     0 98659   368246    13166    12744      422         0   495616        0          1000 cilium-operator
2027-01-02T11:33:31+00:00 ten kernel: [  98711]    26 98711   162275     3662     1079        1      2582   241664        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  98716]    26 98716   162006     2411      890        1      1520   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  98718]    26 98718   162006     2407      890        1      1516   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  98720]    26 98720   162006     2423      890        1      1532   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  98722]    26 98722   162006     2407      890        1      1516   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [  98738]     0 98738   369063    29553    27278     2275         0   491520        0          -997 kube-controller
2027-01-02T11:33:31+00:00 ten kernel: [ 100124]    26 100124   162006     2347      890        1      1456   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100127]    26 100127   162006     2343      890        1      1452   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100130]    26 100130   162006     2322      890        1      1431   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100343]    26 100343   162006     2321      890        1      1430   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100349]    26 100349   162006     2353      890        1      1462   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100431]    26 100431   162006     2354      890        1      1463   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100560]    26 100560   162006     2338      890        1      1447   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100564]    26 100564   162006     2388      890        1      1497   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100566]    26 100566   162006     2371      890        1      1480   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100607]    26 100607   162006     2372      890        1      1481   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100611]    26 100611   162006     2363      890        1      1472   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100635]    26 100635   162006     2326      890        1      1435   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100679]    26 100679   162006     2316      890        1      1425   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100803]    26 100803   162006     2318      890        1      1427   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100826]    26 100826   162006     2300      890        1      1409   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100869]    26 100869   162006     2351      890        1      1460   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100878]    26 100878   162006     2319      890        1      1428   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100882]    26 100882   162006     2353      890        1      1462   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 100942]    26 100942   162006     2321      890        1      1430   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 101119]    26 101119   162006     2350      890        1      1459   196608        0           972 postgres
2027-01-02T11:33:31+00:00 ten kernel: [ 102103]  1000 102103     6740     1740     1734        6         0    98304        0           100 systemd
2027-01-02T11:33:31+00:00 ten kernel: [ 102128]  1000 102128     6170      454      451        3         0    73728        0           100 (sd-pam)
2027-01-02T11:33:31+00:00 ten kernel: oom-kill:constraint=CONSTRAINT_NONE,nodemask=(null),cpuset=cri-containerd-4ff4ad5c4c9545e5ac21b77240a77f8c268b3ce0fa2b354effa72de4c99ac88a.scope,mems_allowed=0,global_oom,task_memcg=/kubepods.slice/kubepods-burstable.slice/kubepods-burstable-pod38c1513e_e63e_4a97_b427_23050cc7048f.slice/cri-containerd-08d757968b776ea00aab90a765bc97abe187feec356aeb268d9fc21c9073f467.scope,task=java,pid=79472,uid=1000
2027-01-02T11:33:31+00:00 ten kernel: Out of memory: Killed process 79472 (java) total-vm:15501752kB, anon-rss:780260kB, file-rss:1036kB, shmem-rss:524288kB, UID:1000 pgtables:3312kB oom_score_adj:979
2027-01-02T11:33:31+00:00 ten kernel: Tasks in /kubepods.slice/kubepods-burstable.slice/kubepods-burstable-pod38c1513e_e63e_4a97_b427_23050cc7048f.slice/cri-containerd-08d757968b776ea00aab90a765bc97abe187feec356aeb268d9fc21c9073f467.scope are going to be killed due to memory.oom.group set
2027-01-02T11:33:31+00:00 ten kernel: Out of memory: Killed process 79490 (ZDriverMajor) total-vm:15501752kB, anon-rss:780260kB, file-rss:1036kB, shmem-rss:524288kB, UID:1000 pgtables:3312kB oom_score_adj:979
FIXTURE
# a cgroup kill: mk_memcg <local time> <pid> <the pod's slice>
mk_memcg() {
  local t=$1 p=$2 slice=$3 cg
  cg=/kubepods.slice/kubepods-burstable.slice/$slice/cri-containerd-aa11.scope
  cat << EOF
$t ten kernel: java invoked oom-killer: gfp_mask=0xcc0(GFP_KERNEL), order=0, oom_score_adj=979
$t ten kernel: CPU: 3 UID: 1000 PID: $p Comm: java Not tainted 6.12.124+deb13-amd64 #1  Debian 6.12.124-1
$t ten kernel: memory: usage 524288kB, limit 524288kB, failcnt 412
$t ten kernel: swap: usage 0kB, limit 0kB, failcnt 0
$t ten kernel: Memory cgroup stats for $cg:
$t ten kernel: anon 512000000
                                       file 4096
                                       shmem 0
$t ten kernel: Tasks state (memory values in pages):
$t ten kernel: [  pid  ]   uid  tgid total_vm      rss rss_anon rss_file rss_shmem pgtables_bytes swapents oom_score_adj name
$t ten kernel: [  $p]  1000 $p  3875438   128512   128000      512         0  1310720        0           979 java
$t ten kernel: [  81300]  1000 81300     1200      300      256       44         0    49152        0           979 sh
$t ten kernel: oom-kill:constraint=CONSTRAINT_MEMCG,nodemask=(null),cpuset=cri-containerd-aa11.scope,mems_allowed=0,oom_memcg=$cg,task_memcg=$cg,task=java,pid=$p,uid=1000
$t ten kernel: Memory cgroup out of memory: Killed process $p (java) total-vm:15501752kB, anon-rss:512000kB, file-rss:2048kB, shmem-rss:0kB, UID:1000 pgtables:1280kB oom_score_adj:979
$t ten kernel: oom_reaper: reaped process $p (java), now anon-rss:0kB, file-rss:0kB, shmem-rss:0kB
EOF
}
pods='{"items": [
 {"id": "s0", "metadata": {"name": "schnappy-production-masi-6777c84fc-zzzzz", "uid": "11111111-2222-4333-8444-555555555555", "namespace": "schnappy-production", "attempt": 0}, "state": "SANDBOX_NOTREADY", "annotations": {"kubernetes.io/config.source": "api"}},
 {"id": "s1", "metadata": {"name": "schnappy-production-masi-6777c84fc-6ngtl", "uid": "38c1513e-e63e-4a97-b427-23050cc7048f", "namespace": "schnappy-production", "attempt": 0}, "state": "SANDBOX_READY", "annotations": {"kubernetes.io/config.source": "api"}},
 {"id": "s2", "metadata": {"name": "schnappy-production-chat-5d8f7c9b4-x2k9q", "uid": "5b1d2c3e-4f50-4a6b-8c7d-9e0f1a2b3c4d", "namespace": "schnappy-production", "attempt": 0}, "state": "SANDBOX_READY", "annotations": {"kubernetes.io/config.source": "api"}},
 {"id": "s3", "metadata": {"name": "kube-apiserver-ten", "uid": "6d2a1f0e9c8b7a6958473625140392ab", "namespace": "kube-system", "attempt": 0}, "state": "SANDBOX_READY", "annotations": {"kubernetes.io/config.source": "file"}}]}'
BOOT1=4b3e1f2a-9c8d-4e7f-a6b5-c4d3e2f1a0b9 BOOT2=7c6b5a49-3827-4615-8f0e-d1c2b3a4f5e6

# --- a global kill, the listeners ---------------------------------------------------------------------------------
fresh ops_kubeadm
echo "$BOOT1" > "$STUB/boot.kubeadm"
echo "2027-01-02T11:33:00+00:00 ten kernel: eth0: renamed from tmpb0faf" > "$STUB/journal.kubeadm"
echo "$pods" > "$STUB/pods.kubeadm.json"
SECRET_FROM_DOTENV=x bash "$S" watch > "$W/live.out" 2>&1; rc=$?
first=$(watcher)
check "watch: a watcher started; the caller's regular file registered, said" \
  "$rc $(grep -c "the OOM watcher watches (pid $first).*each kill written here too (while pid $$ lives)" "$W/live.out")" "0 1"
check "  its environment its settings only (the caller's variable absent)" \
  "$(tr '\0' '\n' < "/proc/$first/environ" | grep -c '^COPY_OOM_POLL=0.05$') $(tr '\0' '\n' < "/proc/$first/environ" | grep -c '^SECRET_FROM_DOTENV=')" "1 0"
p=$first; read -r st < "/proc/$p/stat"; st=${st##*) }; set -- $st; w_sid=$4
read -r st < "/proc/$$/stat"; st=${st##*) }; set -- $st; my_sid=$4
check "  in a session of its own" "$([ "$w_sid" = "$p" ] && [ "$w_sid" != "$my_sid" ] && echo yes)" yes
bash -c 'bash "$0" watch > "$1" 2>&1; true' "$S" "$W/dead.out"
check "a second watch (its caller then gone): one watcher, said" "$(grep -c "watches already (pid $first)" "$W/dead.out") $(watcher)" "1 $first"
bash "$S" watch 2>&1 | cat > "$W/pipe.out" & piped=$!
wait_for 10 pid_off "$piped"; gone=$?
check "a caller piping its output: returns (the pipe not held), not registered, said" \
  "$gone $(grep -c 'no terminal nor file (pipe:' "$W/pipe.out") $(wc -l < "$COPY_OOM_DIR/oom-watch/listeners") $(grep -c pipe: "$COPY_OOM_DIR/oom-watch/listeners")" "0 1 2 0"
wait_for 10 count_ge 'kubeadm: its kernel log followed (boot '"$BOOT1"')' "$COPY_OOM_DIR/oom-watch.log" 1
cat "$W/fixture.log" >> "$STUB/journal.kubeadm"
echo "2027-01-02T11:40:00+00:00 ten kernel: eth0: renamed from tmp1234" >> "$STUB/journal.kubeadm"
wait_for 20 kills_ge 1
LINE1="OOM KILL on kubeadm at 2027-01-02T11:33:31Z: java (pid 79472) in schnappy-production/schnappy-production-masi-6777c84fc-6ngtl, anon 762 MB, shmem 512 MB; global (the node out of memory) - the node held 12906 MB anon, 3592 MB shmem; most: java x9 4166 MB, kube-apiserver 1719 MB, envoy x25 966 MB, argocd-applicat x2 579 MB, containerd-shim x83 504 MB; report c$n/oom/kubeadm-20270102T113331Z-79472.log"
check "the global kill's report line: the pod by crictl, the kill's anon and shmem, the node's Mem-Info, the biggest names" \
  "$(cat "$COPY_OOM_DIR/oom/kills.log")" "$LINE1"
check "  its .log: the whole block, the invoked line through the last Killed line, nothing around it" \
  "$(cmp -s "$W/fixture.log" "$COPY_OOM_DIR/oom/kubeadm-20270102T113331Z-79472.log" && echo same)" same
wait_for 10 count_ge "$LINE1" "$W/live.out" 1
check "  the live caller's file told; the dead caller's output not, its entry dropped; the pipe not" \
  "$(count "$LINE1" "$W/live.out") $(count "OOM KILL" "$W/dead.out") $(count "OOM KILL" "$W/pipe.out") $(wc -l < "$COPY_OOM_DIR/oom-watch/listeners")" "1 0 0 1"
check "  ssh direct with the VM's ssh-config, BatchMode, ConnectTimeout, ServerAlive; the kernel log from the boot" \
  "$(grep -c -- "-F $COPY_OOM_DIR/oom-watch/ssh-config.kubeadm -o BatchMode=yes -o ConnectTimeout=10 -o ServerAliveInterval=5 -o ServerAliveCountMax=3 kubeadm cat /proc/sys/kernel/random/boot_id && exec sudo -n journalctl -k -b -f -o short-iso --no-pager" "$STUB/ssh-calls") $(head -1 "$COPY_OOM_DIR/oom-watch/ssh-config.kubeadm")" "1 Host kubeadm"
out=$(bash "$S" report); rc=$?
check "report: the one kill" "$rc $out" "0 $LINE1"
out=$(bash "$S" report "2027-01-02 11:34 UTC"); rc=$?
check "  since after it: none, said" "$rc $out" "0 no OOM kill in the copy since 2027-01-02T11:34:00Z"

# --- once each: a reconnect, a restarted watcher, a reboot --------------------------------------------------------
kill "$(cat "$STUB/ssh.kubeadm.pid")"
wait_for 10 count_ge 'kubeadm: its kernel log followed' "$COPY_OOM_DIR/oom-watch.log" 2
mk_memcg 2027-01-02T14:10:05+02:00 81234 kubepods-burstable-pod5b1d2c3e_4f50_4a6b_8c7d_9e0f1a2b3c4d.slice > "$W/memcg.log"
cat "$W/memcg.log" >> "$STUB/journal.kubeadm"
echo "2027-01-02T14:10:09+02:00 ten kernel: eth0: renamed from tmp77aa1" >> "$STUB/journal.kubeadm"
wait_for 20 kills_ge 2
LINE2="OOM KILL on kubeadm at 2027-01-02T12:10:05Z: java (pid 81234) in schnappy-production/schnappy-production-chat-5d8f7c9b4-x2k9q, anon 500 MB, shmem 0 MB; cgroup (CONSTRAINT_MEMCG: the container's own memory limit was hit, /kubepods.slice/kubepods-burstable.slice/kubepods-burstable-pod5b1d2c3e_4f50_4a6b_8c7d_9e0f1a2b3c4d.slice/cri-containerd-aa11.scope) - usage 512 MB, limit 512 MB; most: java 500 MB, sh 1 MB; report c$n/oom/kubeadm-20270102T121005Z-81234.log"
check "a reconnect (the journal read from the boot again): the global kill still once; a cgroup kill after it recorded" \
  "$(count "$LINE1" "$COPY_OOM_DIR/oom/kills.log") $(kills)" "1 2"
check "  the cgroup kill said as the container's own limit, its time in UTC" "$(tail -1 "$COPY_OOM_DIR/oom/kills.log")" "$LINE2"
check "  its .log: through the oom_reaper line, not the line after" \
  "$(cmp -s "$W/memcg.log" "$COPY_OOM_DIR/oom/kubeadm-20270102T121005Z-81234.log" && echo same)" same
stop
check "stop: the watcher and its followers ended" "$(pid_on "$first" && echo on || echo off) $(pid_on "$(cat "$STUB/ssh.kubeadm.pid")" && echo on || echo off)" "off off"
bash "$S" watch > /dev/null 2>&1
second=$(watcher)
mk_memcg 2027-01-02T12:20:00+00:00 81500 kubepods-burstable-pod6d2a1f0e9c8b7a6958473625140392ab.slice >> "$STUB/journal.kubeadm"
echo "2027-01-02T12:20:01+00:00 ten kernel: eth0: renamed from tmp88bb2" >> "$STUB/journal.kubeadm"
wait_for 20 kills_ge 3
check "a restarted watcher (the journal from the boot again): the two kills still once each, the next recorded" \
  "$([ "$second" != "$first" ] && echo new) $(count "$LINE1" "$COPY_OOM_DIR/oom/kills.log") $(count "$LINE2" "$COPY_OOM_DIR/oom/kills.log") $(kills)" "new 1 1 3"
check "  a static pod said as such" "$(tail -1 "$COPY_OOM_DIR/oom/kills.log" | grep -o 'java (pid 81500) in [^,]*')" "java (pid 81500) in static pod kube-system/kube-apiserver-ten"
echo "$BOOT2" > "$STUB/boot.kubeadm"
mk_memcg 2027-01-02T13:05:00+00:00 81234 kubepods-burstable-pod0f0e0d0c_0b0a_4909_8807_060504030201.slice > "$STUB/journal.kubeadm.new"
echo "2027-01-02T13:05:02+00:00 ten kernel: Out of memory: Killed process 81999 (envoy) total-vm:2000000kB, anon-rss:204800kB, file-rss:1024kB, shmem-rss:0kB, UID:1337 pgtables:800kB oom_score_adj:999" > "$W/bare.log"
cat "$W/bare.log" >> "$STUB/journal.kubeadm.new"
echo "2027-01-02T13:05:03+00:00 ten kernel: eth0: renamed from tmp99cc3" >> "$STUB/journal.kubeadm.new"
mv "$STUB/journal.kubeadm.new" "$STUB/journal.kubeadm"
kill "$(cat "$STUB/ssh.kubeadm.pid")"
wait_for 20 kills_ge 5
check "a reboot (a new boot id): followed again, its kills recorded; vagrant ssh-config read once for the VM" \
  "$(count "kubeadm: its kernel log followed (boot $BOOT2)" "$COPY_OOM_DIR/oom-watch.log") $(kills) $(count 'ssh-config kubeadm' "$STUB/vagrant-calls")" "1 5 1"
check "  a pod crictl does not list: said as such, never guessed" "$(sed -n 4p "$COPY_OOM_DIR/oom/kills.log" | grep -o 'java (pid 81234) in [^,]*')" \
  "java (pid 81234) in pod uid 0f0e0d0c-0b0a-4909-8807-060504030201 - not named: crictl on kubeadm lists no such pod"
check "  a kill with no report before it (the kernel's rate limit), right after the last: a kill of its own, said" \
  "$(sed -n 5p "$COPY_OOM_DIR/oom/kills.log")" \
  "OOM KILL on kubeadm at 2027-01-02T13:05:02Z: envoy (pid 81999) in a cgroup the kernel did not print, anon 200 MB, shmem 0 MB; no report printed for it (the kernel rate-limits its OOM reports); most: no task dump; report c$n/oom/kubeadm-20270102T130502Z-81999.log"
check "    its .log the one line; the kill before it kept its own" \
  "$(cmp -s "$W/bare.log" "$COPY_OOM_DIR/oom/kubeadm-20270102T130502Z-81999.log" && echo same) $(grep -c 'Killed process' "$COPY_OOM_DIR/oom/kubeadm-20270102T130500Z-81234.log")" "same 1"
mkdir -p "$STUB/machines/kubeadm/libvirt" "$STUB/machines/pi1/libvirt"
touch -d "2027-01-02 13:00:00 UTC" "$STUB/machines/kubeadm/libvirt/id"
touch -d "2027-01-02 12:15:00 UTC" "$STUB/machines/pi1/libvirt/id"
out=$(bash "$S" report); rc=$?
check "report with no time: the kills since the copy's first VM was created" "$rc $(wc -l <<< "$out") $(grep -c 'pid 81500\|at 2027-01-02T13:05:0[02]Z' <<< "$out")" "0 3 3"
out=$(bash "$S" report "two days ago-ish"); rc=$?
check "  a time date cannot read: refused" "$rc $(grep -c REFUSED <<< "$out")" "2 1"
stop

# --- report with none, settings, the ssh not reached, the grace ---------------------------------------------------
fresh
out=$(bash "$S" report); rc=$?
check "report, nothing recorded: said, exit 0" "$rc $out" "0 no OOM kill in the copy since 1970-01-01T00:00:00Z"
for set in COPY_OOM_POLL=fast COPY_OOM_GRACE=-1 COPY_OOM_CONNECT=10s COPY_OOM_ALIVE=1.5; do
  out=$(env "$set" timeout 30 bash "$S" watch 2>&1); rc=$?
  check "a setting that is no number ($set): refused (exit 2), no watcher" "$rc $(grep -c "REFUSED: copy-oom-watch's" <<< "$out") $(watcher)" "2 1 "
done
fresh ops_pi1
echo "2027-01-02T10:00:00+00:00 pi1 kernel: Linux version" > "$STUB/journal.pi1"
COPY_OOM_GRACE=10 bash "$S" watch > /dev/null 2>&1; p=$(watcher)
wait_for 10 count_ge 'pi1: its kernel log not reached (ssh rc 255' "$COPY_OOM_DIR/oom-watch.log" 1
c=$(count ' pi1 cat ' "$STUB/ssh-calls"); wait_for 10 count_ge ' pi1 cat ' "$STUB/ssh-calls" $((c + 3))
check "a VM whose ssh is not up yet: tried each poll, said once" "$(count 'pi1: its kernel log not reached' "$COPY_OOM_DIR/oom-watch.log")" 1
echo "$BOOT1" > "$STUB/boot.pi1"
wait_for 10 count_ge 'pi1: its kernel log followed' "$COPY_OOM_DIR/oom-watch.log" 1; reached=$?
check "  its ssh up: followed" "$reached" 0
: > "$STUB/active"
sleep 0.3; clock 109; sleep 0.3
check "its VMs stopped: still watching within the grace" "$(pid_on "$p" && echo on)" on
clock 111
wait_for 10 pid_off "$p"; gone=$?
wait_for 10 pid_off "$(cat "$STUB/ssh.pi1.pid")"; followers=$?
check "  a whole grace with no VM: ends, its followers with it" "$gone $followers" "0 0"
cd "$REPO" || exit 1
echo "copy-oom-watch: $([ "$fails" -eq 0 ] && echo ALL-PASS || echo "$fails FAILED")"
[ "$fails" -eq 0 ]
