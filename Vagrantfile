# -*- mode: ruby -*-
# vi: set ft=ruby :
#
# Three-VM test environment for Schnappy platform
#
#   pi1      192.168.56.20  — Pi services (full HA stack)
#   pi2      192.168.56.21  — Pi services mirror (full HA stack)
#   kubeadm  192.168.56.10  — kubeadm cluster node
#
# Host requirements (Intel Core Ultra 125H, 32GB RAM - the radar station runs on it too):
#   pi1: 2 CPUs, 2GB — pi2: 2 CPUs, 2GB — kubeadm: 14 CPUs, 20GB; started only with that much available and 2 GB more
#
# VIP: 192.168.56.50 (Keepalived, floats between pi1/pi2)
#
# Provisioning: Vagrant only creates VMs with basic packages.
# Use `task test:dual-pi` or `task test:full` to deploy services via Ansible.
#
# Usage:
#   vagrant up                    # Start all 3 VMs
#   vagrant up pi1 pi2            # Start Pi pair only
#   vagrant destroy -f            # Destroy all

VAGRANTFILE_API_VERSION = "2"

# The workstation these VMs run on runs the radar station too, which they starved once (the host swapped, the radar
# died - 2026-11-13). Every vagrant command's arguments go to the host guard: up, reload and resume start only with the
# host's memory for the VMs they start and a reserve, and a watcher powers the biggest VM off if the host runs short
# while they run (scripts/copy-host-guard.sh). Once per vagrant process - Vagrant may load this file more than once.
# One start at a time (.copy/vagrant-start.lock, held to the process's end): two sessions' starts sized against the same
# free memory would both pass. A start the guard refuses, or that it cannot judge (missing, not runnable), is refused;
# any other command goes on whatever the guard says - halt and destroy free the memory the station needs.
unless $copy_host_guard_ran
  $copy_host_guard_ran = true
  command = ARGV.find { |a| !a.start_with?("-") }
  starting = %w[up reload resume].include?(command)
  if starting
    Dir.mkdir(File.join(__dir__, ".copy")) unless Dir.exist?(File.join(__dir__, ".copy"))
    $copy_start_lock = File.open(File.join(__dir__, ".copy", "vagrant-start.lock"), File::RDWR | File::CREAT, 0o644)
    $copy_start_lock.flock(File::LOCK_EX | File::LOCK_NB) or
      abort("vagrant #{ARGV.join(" ")}: another vagrant up, reload or resume runs here (#{$copy_start_lock.path}) - one start at a time")
  end
  guard = File.join(__dir__, "scripts", "copy-host-guard.sh")
  allowed = system(guard, "vagrant", *ARGV)
  abort("vagrant #{ARGV.join(" ")}: refused by #{guard}") if starting && !allowed
end

# Shared base provisioning for all VMs
BASE_SCRIPT = <<-'BASESCRIPT'
  export DEBIAN_FRONTEND=noninteractive
  apt-get -o DPkg::Lock::Timeout=600 update -qq
  apt-get -o DPkg::Lock::Timeout=600 install -y -qq curl unzip zip jq openssl python3 git > /dev/null 2>&1
BASESCRIPT

# Pi-specific packages (both pi1 and pi2)
PI_SCRIPT = <<-'PISCRIPT'
  export DEBIAN_FRONTEND=noninteractive
  PI_IP=$1
  PI_NAME=$2

  grep -q '^13\.' /etc/debian_version || { echo "$PI_NAME VM is not Debian 13 (trixie): $(cat /etc/debian_version)"; exit 1; }
  echo "$PI_NAME VM OS: Debian $(cat /etc/debian_version), kernel $(uname -r)"

  # Additional Pi packages (apt waits for the dpkg lock, which unattended-upgrades can hold right after boot; a failed install prints its log)
  PI_PACKAGES="postgresql postgresql-client default-jre-headless glusterfs-server keepalived golang"
  apt-get -o DPkg::Lock::Timeout=600 install -y -qq $PI_PACKAGES > /tmp/pi-packages.log 2>&1 \
    || { echo "$PI_NAME: package install failed:"; tail -30 /tmp/pi-packages.log; exit 1; }
  for p in $PI_PACKAGES; do
    dpkg -s "$p" > /dev/null 2>&1 || { echo "$PI_NAME: package $p is not installed"; exit 1; }
  done

  # Static IP on private network
  if ! ip addr show eth1 | grep -q "$PI_IP"; then
    ip addr add $PI_IP/24 dev eth1 2>/dev/null || true
  fi

  # UFW for Pi services - the Pis run UFW in production (setup-vault-pi.yml manages rules); ten does not
  apt-get -o DPkg::Lock::Timeout=600 install -y -qq ufw > /dev/null 2>&1
  ufw allow 22/tcp comment "SSH"
  ufw --force enable
  ufw allow 3000/tcp comment "Forgejo"
  ufw allow 8080/tcp comment "Keycloak"
  ufw allow 8200/tcp comment "Vault"
  ufw allow 8201/tcp comment "Vault cluster"
  ufw allow 9000/tcp comment "MinIO"
  ufw allow 5432/tcp comment "Postgres"
  ufw allow 8008/tcp comment "Patroni"
  ufw allow 8081/tcp comment "Nexus"
  ufw allow 8082/tcp comment "Nexus Docker"
  ufw allow 8300/tcp comment "Consul RPC"
  ufw allow 8301/tcp comment "Consul Serf LAN"
  ufw allow 8301/udp comment "Consul Serf LAN UDP"
  ufw allow 8500/tcp comment "Consul HTTP"
  ufw allow 7789/tcp comment "DRBD"
  ufw allow 24007/tcp comment "GlusterFS daemon"
  ufw allow 24008/tcp comment "GlusterFS management"
  ufw allow 49152:49155/tcp comment "GlusterFS bricks"
  ufw allow 80/tcp comment "Caddy HTTP"
  ufw allow 443/tcp comment "Caddy HTTPS"
  ufw allow proto vrrp from 192.168.56.0/24 comment "VRRP"

  echo "$PI_NAME provisioned with IP $PI_IP"
PISCRIPT

# Same OS as production: the trixie box brought to the current point release and kernel (ten and the Pis run 13.x).
# Its own provisioner so Vagrant reboots into the upgraded kernel before anything else runs.
OS_UPGRADE_SCRIPT = <<-'OSSCRIPT'
  export DEBIAN_FRONTEND=noninteractive
  # The VMs boot BIOS with grub-pc; production boots UEFI with grub-efi, so grub-pc is not under test. Its upgrade
  # failed in grub-install on first boot (2026-10-02, 2 of 3 VMs, error hidden by its postinst) and aborted
  # provisioning: keep it at the box's version. The kernel still upgrades and its hook still adds the boot entry.
  apt-mark hold grub-pc grub-pc-bin > /dev/null
  # the box's unattended-upgrades gone: the Pis run none (it would undo their pinned versions), and ten's comes from
  # setup-host-hardening.yml with production's configuration (2026-11-22; on the copy without its reboot)
  apt-get -o DPkg::Lock::Timeout=600 purge -y -qq unattended-upgrades > /dev/null
  apt-get -o DPkg::Lock::Timeout=600 update -qq
  apt-get -o DPkg::Lock::Timeout=600 full-upgrade -y -qq > /tmp/os-upgrade.log 2>&1 \
    || { echo "OS upgrade failed:"; tail -30 /tmp/os-upgrade.log; exit 1; }
OSSCRIPT

# kubeadm node packages
KUBEADM_SCRIPT = <<-'KUBESCRIPT'
  export DEBIAN_FRONTEND=noninteractive
  KUBEADM_IP=$1

  grep -q '^13\.' /etc/debian_version || { echo "kubeadm VM is not Debian 13 (trixie): $(cat /etc/debian_version)"; exit 1; }
  echo "kubeadm VM OS: Debian $(cat /etc/debian_version), kernel $(uname -r)"

  # Static IP
  if ! ip addr show eth1 | grep -q "$KUBEADM_IP"; then
    ip addr add $KUBEADM_IP/24 dev eth1 2>/dev/null || true
  fi

  # No host firewall here: ten has no UFW (its firewall is the base-filter nftables table from
  # setup-host-hardening.yml). A UFW here blocked Cilium's Hubble port 4244 (2026-10-02).

  # Rsync target + build deps for tests that build monitor/gateway/site JARs
  # (test:dr, test:microservices). Skipped cleanly if repos not mounted.
  # Debian's apt nodejs is 18 — too old for the site's Vite. Pull Node 22
  # from NodeSource so `npm run build` succeeds.
  apt-get -o DPkg::Lock::Timeout=600 install -y -qq rsync ca-certificates curl gnupg > /dev/null 2>&1 || true
  if ! command -v node >/dev/null || [ "$(node -v 2>/dev/null | cut -d. -f1)" != "v22" ]; then
    mkdir -p /etc/apt/keyrings
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
      | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg --yes
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" \
      > /etc/apt/sources.list.d/nodesource.list
    apt-get -o DPkg::Lock::Timeout=600 update -qq
    apt-get -o DPkg::Lock::Timeout=600 install -y -qq nodejs > /dev/null 2>&1 || true
  fi

  # SDKMAN + Java 25 + Gradle (for source builds)
  if [ ! -d /home/vagrant/.sdkman ]; then
    sudo -iu vagrant bash <<'VSDK'
set -e
export HOME=/home/vagrant
curl -fsSL "https://get.sdkman.io?rcupdate=false" | bash
set +e
source "$HOME/.sdkman/bin/sdkman-init.sh"
yes | sdk install java 25.0.2-tem
yes | sdk install gradle
VSDK
    [ -f /home/vagrant/.sdkman/bin/sdkman-init.sh ] && echo "SDKMAN ready" || echo "SDKMAN install FAILED"
  fi

  echo "kubeadm node provisioned with IP $KUBEADM_IP"
KUBESCRIPT

Vagrant.configure(VAGRANTFILE_API_VERSION) do |config|
  # production runs Debian 13 (trixie) on ten and on both Pis
  config.vm.box = "debian/trixie64"
  config.vm.synced_folder ".", "/vagrant", disabled: true
  # a halt waits for each VM's own shutdown up to 5 min (Vagrant's default 60 s then powered it off - the node's kubelet
  # takes up to 180 s to drain, the Pis' Patroni and Gluster their own): the build's cold boot starts from a clean
  # shutdown, and the base snapshot taken at it is one (scripts/copy-snapshot.sh refuses a forced power-off)
  config.vm.graceful_halt_timeout = 300

  # ── Pi 1 ─────────────────────────────────────────────────────────────
  config.vm.define "pi1" do |pi1|
    pi1.vm.hostname = "pi1"
    pi1.vm.network "private_network", ip: "192.168.56.20"
    pi1.vm.provider "libvirt" do |v|
      # the Pi stack uses ~1.3 GB (measured 2026-10-06); 4 GB left qemu holding idle guest memory the host swapped -
      # three VMs at 28 GB on the 30 GB workstation kept it in swap through every step. 2 GB since 2026-11-13: the
      # workstation runs the radar station too, which the copy's 25 GB starved (it died 22:17) - the three VMs 22 GB,
      # started only with the host's room for them and a reserve, watched while they run (scripts/copy-host-guard.sh).
      # VAGRANT_PI_MEMORY for a test that runs more on the Pis than the copy does (test:nexus: Nexus beside the stack);
      # the host guard reads the same variable
      v.memory = Integer(ENV.fetch("VAGRANT_PI_MEMORY", "2048"))
      v.cpus = 2
    end
    pi1.vm.provision "shell", inline: OS_UPGRADE_SCRIPT, reboot: true
    pi1.vm.provision "shell", inline: BASE_SCRIPT
    pi1.vm.provision "shell", inline: PI_SCRIPT, args: ["192.168.56.20", "pi1"]
  end

  # ── Pi 2 ─────────────────────────────────────────────────────────────
  config.vm.define "pi2" do |pi2|
    pi2.vm.hostname = "pi2"
    pi2.vm.network "private_network", ip: "192.168.56.21"
    pi2.vm.provider "libvirt" do |v|
      # the Pi stack uses ~1.3 GB (measured 2026-10-06); 4 GB left qemu holding idle guest memory the host swapped -
      # three VMs at 28 GB on the 30 GB workstation kept it in swap through every step. 2 GB since 2026-11-13: the
      # workstation runs the radar station too, which the copy's 25 GB starved (it died 22:17) - the three VMs 22 GB,
      # started only with the host's room for them and a reserve, watched while they run (scripts/copy-host-guard.sh).
      # VAGRANT_PI_MEMORY for a test that runs more on the Pis than the copy does (test:nexus: Nexus beside the stack);
      # the host guard reads the same variable
      v.memory = Integer(ENV.fetch("VAGRANT_PI_MEMORY", "2048"))
      v.cpus = 2
    end
    pi2.vm.provision "shell", inline: OS_UPGRADE_SCRIPT, reboot: true
    pi2.vm.provision "shell", inline: BASE_SCRIPT
    pi2.vm.provision "shell", inline: PI_SCRIPT, args: ["192.168.56.21", "pi2"]
  end

  # ── kubeadm ──────────────────────────────────────────────────────────
  config.vm.define "kubeadm" do |k|
    k.vm.hostname = "ten"
    k.vm.network "private_network", ip: "192.168.56.10"
    k.vm.provider "libvirt" do |v|
      # 20 GB (the owner, 2026-12-26; 18 from 2026-11-13 for the workstation's radar station - pi1's comment): since
      # Kubernetes 1.37 the copy at rest held 16.4 - 17.4 of the 18 GB (the API server alone 2 GB) and the kernel killed
      # masi for the NODE's memory (global_oom) in three of that day's runs - twice in the readiness smoke, each after an
      # hour's build. The copy's requests and the JVMs' heaps stay as sized for 18 (tests/ansible/copy/vagrant-overlay,
      # ~14.8 GiB): the 2 GB are room, not load
      # VAGRANT_TEN_MEMORY for a test that runs no cluster on it (test:nexus: Gluster's arbiter alone); the guard reads it
      v.memory = Integer(ENV.fetch("VAGRANT_TEN_MEMORY", "20480"))
      # production's pods request ~8 CPUs (ten: 20, 44% requested). With 8 the copy sat at 98% and a new pod - the
      # k6 smoke, a rollout's surge pod - could not be scheduled (2026-10-03). vCPUs cost the host no memory.
      v.cpus = 14
      # the data disk, as ten's second NVMe (plan 132: setup-volumes.yml makes it the LVM thin pool the volumes live
      # on); thin-allocated, so it costs the host only what is written
      v.storage :file, size: "40G"
    end
    # Source repos mounted for in-cluster image builds (test:dr, test:microservices).
    # rsync (not NFS) to avoid cross-host mount races and keep the guest fs fast.
    k.vm.synced_folder "../monitor",     "/vagrant-monitor",  type: "rsync",
      rsync__exclude: [".git/", "build/", ".gradle/", "node_modules/"], create: true
    k.vm.synced_folder "../api-gateway", "/vagrant-gateway",  type: "rsync",
      rsync__exclude: [".git/", "build/", ".gradle/"], create: true
    k.vm.synced_folder "../site",        "/vagrant-site",     type: "rsync",
      rsync__exclude: [".git/", "node_modules/", "dist/"], create: true
    k.vm.synced_folder "../admin",       "/vagrant-admin",    type: "rsync",
      rsync__exclude: [".git/", "build/", ".gradle/"], create: true
    k.vm.synced_folder "../chat",        "/vagrant-chat",     type: "rsync",
      rsync__exclude: [".git/", "build/", ".gradle/"], create: true
    k.vm.synced_folder "../platform",    "/vagrant-platform", type: "rsync",
      rsync__exclude: [".git/"], create: true
    k.vm.provision "shell", inline: OS_UPGRADE_SCRIPT, reboot: true
    k.vm.provision "shell", inline: BASE_SCRIPT
    k.vm.provision "shell", inline: KUBEADM_SCRIPT, args: ["192.168.56.10"]
  end
end
