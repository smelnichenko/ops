#!/bin/bash
# scripts/renovate-checksums.py - every pinned build hash read from what its vendor signs - against a local mirror of
# the vendors (--mirror) signed by throwaway keys, on copies of the real files that hold the pins: each pin rewritten
# from its vendor's signed list or signed artifact (TLS alone where nothing is signed) and nothing else in the file;
# every way a signature, a key, a list or a vendor's own checksum file can fail refused, the file left as it was;
# --check, --changed/--base/--ref, --only, key expiry and --refresh-keys; every build hash under deploy/ansible covered,
# each playbook downloading the artifact the script hashes; the real keys; Renovate's wiring; ci-build-hashes.sh.
set -u
cd "$(dirname "$0")/../../../.." || exit 1
PY=python3
"$PY" -c 'import ansible, yaml' 2> /dev/null || PY=deploy/ansible/venv/bin/python3
W=$(mktemp -d)
trap 'gpgconf --homedir "$W/gnupg" --kill all 2> /dev/null; rm -rf "$W"' EXIT
command -v gpg > /dev/null || { echo "renovate-checksums: gpg missing - 1 FAILED"; exit 1; }
W=$W PYTHONDONTWRITEBYTECODE=1 "$PY" -I - <<'PYRC'
import fnmatch, hashlib, importlib.util, json, lzma, os, re, shutil, subprocess, sys, urllib.parse
import yaml
sys.path.insert(0, "tests/ansible/unit")
from plays import files  # noqa: E402
W = os.environ["W"]
OPS = os.getcwd()
fails = 0
def check(name, got, want):
    global fails
    fails += got != want
    print(("PASS " if got == want else "FAIL ") + name + ("" if got == want else f": got {got!r}, want {want!r}"))
spec = importlib.util.spec_from_file_location("rc", "scripts/renovate-checksums.py")
rc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rc)
PIN = {p["name"]: p for p in rc.PINS}
SIGNING = sorted(v for v, d in rc.VENDORS.items() if "sig" in d or "xz" in d)

# ── throwaway keys: the vendor's (a certify-only primary signing through its subkey, as HashiCorp's and Forgejo's do),
# a rogue one, one expired since it signed, one expiring in 30 days ──
G = os.path.join(W, "gnupg")
os.makedirs(G, mode=0o700)
def gpg(*a, **kw):
    return subprocess.run(["gpg", "--homedir", G, "--batch", "--no-tty", "--quiet", *a], capture_output=True, check=True, **kw)
def fprs(uid):
    return [l.split(":")[9] for l in gpg("--with-colons", "--list-keys", uid, text=True).stdout.splitlines() if l.startswith("fpr:")]
def make_key(uid, usage="sign", expire="never", *extra):
    gpg(*extra, "--passphrase", "", "--quick-gen-key", uid, "ed25519", usage, expire)
    return fprs(uid)[0]
VENDOR = make_key("Vendor <vendor@test>", "cert")
gpg("--passphrase", "", "--quick-add-key", VENDOR, "ed25519", "sign", "never")
VENDOR_SUB = fprs("Vendor <vendor@test>")[1]
ROGUE = make_key("Rogue <rogue@test>")
OLD = make_key("Old <old@test>", "sign", "1d", "--faked-system-time", "20200101T000000")
SOON = make_key("Soon <soon@test>", "sign", "30d")
def keys_dir(name, in_file, pinned):
    d = os.path.join(W, name)
    os.makedirs(d)
    armored = gpg("--armor", "--export", *in_file).stdout
    for v in SIGNING:
        open(os.path.join(d, f"{v}.asc"), "wb").write(armored)
    json.dump({v: {"file": f"{v}.asc", "fingerprints": pinned, "source": "test", "url": f"https://keys.test/{v}.asc"}
               for v in SIGNING}, open(os.path.join(d, "keys.json"), "w"))
    return d
good_keys = keys_dir("keys", [VENDOR], [VENDOR])
rogue_in_file = keys_dir("keys-rogue", [VENDOR, ROGUE], [VENDOR])  # a valid signature, not a pinned key
sub_pinned = keys_dir("keys-sub", [VENDOR], [VENDOR_SUB])           # the subkey pinned, not its primary
old_keys = keys_dir("keys-old", [VENDOR, OLD], [VENDOR, OLD])       # a key expired since it signed, pinned

# ── the mirror: each vendor's files where the script reads them ─────────────
# a version no vendor publishes (its last part in the 900s): a real one is the next update's - Forgejo's 15.0.12 here was
# the wave's own (2026-11-23), the harness's bump of the file a no-op, its assert a crash and the unit's CI red
V = {"vault": "1.22.900", "forgejo": "15.0.900", "helm": "v3.21.900", "node_exporter": "1.13.900", "nexus": "3.91.900-02",
     "smartctl_exporter": "0.14.900",
     "versitygw": "1.9.900", "consul": "1.21.900", "keycloak": "26.6.900", "gateway_api": "v1.6.900",
     "insightface_buffalo_l": "0.908", "toll": "0.2.900", "paca_skills": "0.24.900", "agentmemory_hooks": "9" * 40}
M = os.path.join(W, "mirror")
def put(url, data):
    p = os.path.join(M, url.split("://", 1)[1] + ("index.html" if url.endswith("/") else ""))
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "wb").write(data if isinstance(data, bytes) else data.encode())
    return p
def sign(path, key=VENDOR_SUB, armor=False, faked=None, out=None):
    out = out or path + (".asc" if armor else ".sig")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    gpg(*(["--faked-system-time", faked] if faked else []), "--yes", "--local-user", key + "!",
        *(["--armor"] if armor else []), "--detach-sign", "-o", out, path)
    return out
def mirror_path(url):
    return os.path.join(M, url.split("://", 1)[1])
def h(data):
    return hashlib.sha256(data if isinstance(data, bytes) else data.encode()).hexdigest()
def listing(names_data):
    return "".join(f"{h(x)}  {n}\n" for n, x in names_data)
expect = {}
v = V["vault"]
zips = {a: f"vault {v} {a} zip".encode() for a in ("arm64", "amd64", "386")}
sums_url = f"https://releases.hashicorp.com/vault/{v}/vault_{v}_SHA256SUMS"
sign(put(sums_url, listing((f"vault_{v}_linux_{a}.zip", z) for a, z in zips.items())))
expect["vault"] = {a: h(zips[a]) for a in ("arm64", "amd64")}
v = V["consul"]
czips = {a: f"consul {v} {a} zip".encode() for a in ("arm64", "amd64")}
sign(put(f"https://releases.hashicorp.com/consul/{v}/consul_{v}_SHA256SUMS",
         listing((f"consul_{v}_linux_{a}.zip", z) for a, z in czips.items())))
expect["consul"] = {a: h(z) for a, z in czips.items()}
v = V["keycloak"]
kurl = f"https://github.com/keycloak/keycloak/releases/download/{v}/keycloak-{v}.tar.gz"
sign(put(kurl, f"keycloak {v} tarball"), armor=True)
expect["keycloak"] = {"noarch": h(f"keycloak {v} tarball")}
v = V["gateway_api"]
put(f"https://github.com/kubernetes-sigs/gateway-api/releases/download/{v}/standard-install.yaml", f"gateway api {v} crds")
expect["gateway_api"] = {"noarch": h(f"gateway api {v} crds")}
v = V["insightface_buffalo_l"]
put(f"https://github.com/deepinsight/insightface/releases/download/v{v}/buffalo_l.zip", f"buffalo_l {v} zip")
expect["insightface_buffalo_l"] = {"noarch": h(f"buffalo_l {v} zip")}
v = V["toll"]
put(f"https://nexus.pmon.dev/repository/maven-releases/io/schnappy/toll/{v}/toll-{v}-linux-amd64.bin", f"toll {v} binary")
expect["toll"] = {"noarch": h(f"toll {v} binary")}
v = V["paca_skills"]
put(f"https://raw.githubusercontent.com/Paca-AI/paca/v{v}/scripts/install-paca-skills.sh", f"paca {v} installer")
expect["paca_skills"] = {"noarch": h(f"paca {v} installer")}
# agentmemory's hooks: each file at the commit, the hash of them all one after the other in the script's order
v = V["agentmemory_hooks"]
for f in rc.VENDORS["agentmemory-hooks"]["files"]:
    put(f"https://raw.githubusercontent.com/rohitg00/agentmemory/{v}/plugin/{f}", f"hook {v} {f}\n")
expect["agentmemory_hooks"] = {"noarch": h("".join(f"hook {v} {f}\n" for f in rc.VENDORS["agentmemory-hooks"]["files"]))}
v = V["forgejo"]
fj = {a: f"https://code.forgejo.org/forgejo/forgejo/releases/download/v{v}/forgejo-{v}-linux-{a}" for a in ("arm64", "amd64")}
binaries = {a: f"forgejo {v} {a} binary".encode() for a in fj}
for a, base in fj.items():
    put(base + ".sha256", listing([(f"forgejo-{v}-linux-{a}", binaries[a])]))
    sign(put(base + ".xz", lzma.compress(binaries[a])), armor=True)
expect["forgejo"] = {a: h(b) for a, b in binaries.items()}
v = V["helm"]
name = f"helm-{v}-linux-amd64.tar.gz"
hl = put(f"https://get.helm.sh/{name}.sha256sum", listing([(name, f"helm {v} tarball")]))
sign(hl, armor=True, out=mirror_path(f"https://github.com/helm/helm/releases/download/{v}/{name}.sha256sum.asc"))
expect["helm"] = {"amd64": h(f"helm {v} tarball")}
v = V["node_exporter"]
put(f"https://github.com/prometheus/node_exporter/releases/download/v{v}/sha256sums.txt",
    listing((f"node_exporter-{v}.linux-{a}.tar.gz", f"ne {v} {a}") for a in ("amd64", "arm64")))
expect["node_exporter"] = {"amd64": h(f"ne {v} amd64")}
v = V["smartctl_exporter"]
put(f"https://github.com/prometheus-community/smartctl_exporter/releases/download/v{v}/sha256sums.txt",
    listing((f"smartctl_exporter-{v}.linux-{a}.tar.gz", f"se {v} {a}") for a in ("amd64", "arm64")))
expect["smartctl_exporter"] = {"amd64": h(f"se {v} amd64")}
v = V["nexus"]
expect["nexus"] = {}
for a in ("aarch_64", "x86_64"):
    put(f"https://download.sonatype.com/nexus/3/nexus-{v}-linux-{a}.tar.gz.sha256", f"{h(f'nexus {v} {a}')}\n")
    expect["nexus"][a] = h(f"nexus {v} {a}")
# versitygw: the new version's list, and those of the versions the real file holds (their real hashes)
vg_real = open(PIN["versitygw"]["file"]).read().splitlines(keepends=True)
for older in rc.versions_held(vg_real, PIN["versitygw"]):
    at = rc.pin_lines(vg_real, PIN["versitygw"], older)
    put(f"https://github.com/versity/versitygw/releases/download/v{older}/checksums.txt",
        "".join(f"{rc.VALUE.match(vg_real[i]).group('hash')}  versitygw_{older}_linux_{a}.deb\n" for a, i in at.items()))
v = V["versitygw"]
put(f"https://github.com/versity/versitygw/releases/download/v{v}/checksums.txt",
    listing((f"versitygw_{v}_linux_{a}.deb", f"vgw {v} {a}") for a in ("amd64", "arm64")))
expect["versitygw"] = {a: h(f"vgw {v} {a}") for a in ("amd64", "arm64")}
# PyTorch's index pages: each wheel the real file lists, a new hash for it
wl = open(PIN["pytorch_cpu_wheels"]["file"]).read().splitlines(keepends=True)
wheels = list(rc.pin_lines(wl, PIN["pytorch_cpu_wheels"]))
expect["pytorch_cpu_wheels"] = {f: h(f"wheel {f}") for f in wheels}
def index_page(project, files_):
    return "<html>" + "".join(f'<a href="https://download-r2.pytorch.org/whl/cpu/{urllib.parse.quote(f)}#sha256='
                              f'{expect["pytorch_cpu_wheels"][f]}">{f}</a>' for f in files_) + "</html>"
for project in sorted({f.split("-", 1)[0] for f in wheels}):
    put(f"https://download.pytorch.org/whl/cpu/{project}/", index_page(project, [f for f in wheels if f.startswith(project + "-")]))
pristine = os.path.join(W, "mirror-pristine")
shutil.copytree(M, pristine)

# ── a repository: the real files that hold the pins, moved as Renovate moves them ──
R = os.path.join(W, "repo")
def sh(*a):
    return subprocess.run(["git", "-C", R, "-c", "user.name=t", "-c", "user.email=t@t", *a], capture_output=True,
                          text=True, check=True).stdout
def fresh_repo():
    shutil.rmtree(R, ignore_errors=True)
    for pin in rc.PINS:
        os.makedirs(os.path.join(R, os.path.dirname(pin["file"])), exist_ok=True)
        shutil.copyfile(pin["file"], os.path.join(R, pin["file"]))
    subprocess.run(["git", "init", "-q", "-b", "main", R], check=True)
    sh("add", "-A")
    sh("commit", "-qm", "base")
def bump(*names):
    for pin in rc.PINS:
        if pin["name"] not in names:
            continue
        p = os.path.join(R, pin["file"])
        s = open(p).read()
        if pin["shape"] == "wheels":  # a wheel's hash moved by hand: the pin must be read again
            s2 = s.replace(rc.VALUE.match(wl[rc.pin_lines(wl, pin)[wheels[0]]]).group("hash"), "0" * 64, 1)
        else:
            rx = (rf"^(\s*{pin['version']}:.*?default\(')[^']+" if "version_re" in pin
                  else rf"^(\s*{pin['version']}:\s*\"?)[^\"\s#]+")
            s2 = re.sub(rx, lambda m: m.group(1) + V[pin["name"]], s, count=1, flags=re.M)
        assert s2 != s, pin["name"]
        open(p, "w").write(s2)
def run(*a, keys=None, root=None):
    r = subprocess.run([sys.executable, "-I", "scripts/renovate-checksums.py", "--root", root or R, "--keys",
                        keys or good_keys, "--mirror", M, *a], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr
def pins_now(only=None):
    out = {}
    for pin in rc.PINS:
        if only and pin["name"] != only:
            continue
        lines = open(os.path.join(R, pin["file"])).read().splitlines(keepends=True)
        version = None if pin["shape"] == "wheels" else rc.read_version(lines, pin)
        out[pin["name"]] = {a: rc.VALUE.match(lines[i]).group("hash") for a, i in rc.pin_lines(lines, pin, version).items()}
    return out
def diff_lines():
    d = subprocess.run(["git", "-C", R, "diff", "--unified=0"], capture_output=True, text=True).stdout
    return [l for l in d.splitlines() if l[:1] in "+-" and not l.startswith(("+++", "---"))]
def reset_mirror():
    shutil.rmtree(M)
    shutil.copytree(pristine, M)

fresh_repo()
bump(*PIN)
code, out = run("--changed")
check("every pin moved: each rewritten from its vendor's signed material (or TLS, said); 0",
      (code, pins_now() == expect, out.count("rewritten"), "signed: HashiCorp" in out, "signed: Forgejo" in out,
       "signed: Helm" in out, "signed: Keycloak" in out, "TLS alone" in out), (0, True, 15, True, True, True, True, True))
changed = diff_lines()
check("  nothing else in the files changed: each moved version and each pin's hash, the rest as it was (the nexus "
      "map's sha256: prefix and quotes kept); versitygw's new version an entry of its own, as the ones before it; "
      "buffalo_l's version and hash, top-level keys of their vars file",
      (all(re.search(r"_version:|^\+\s+\"" + re.escape(V["versitygw"]) + r"\":$|^[-+]\s*(-\s+)?\S+:\s*\"?(sha256:)?[0-9a-f]{64}", l)
           for l in changed),
       len([l for l in changed if l.startswith("+")]), any('"sha256:' + expect["nexus"]["x86_64"] + '"' in l for l in changed),
       len([l for l in changed if l.startswith("-") and "_version:" not in l])),
      (True, 9 + 8 + 4 + 3 + 2 + 2 + 2 + 2 * 3, True, 8 + 4 + 2 + 1 + 1 + 3))
vg_text = open(os.path.join(R, PIN["versitygw"]["file"])).read()
check("  versitygw's new entry after the ones before it", re.findall(r'^\s+"(\d+\.\d+\.\d+)":$', vg_text, re.M)[-1:], [V["versitygw"]])
code, out = run("--check")
check("  --check after it: every pin ok; 0", (code, out.count("STALE"), out.count(" ok")), (0, 0, 21))

# --check: a stale pin, a missing versitygw entry - said, nothing written
p = os.path.join(R, PIN["vault"]["file"])
stale = open(p).read().replace(expect["vault"]["arm64"], "0" * 64)
open(p, "w").write(stale)
code, out = run("--check")
check("--check with a stale pin: said (STALE: vault), exit 1, nothing written", (code, "STALE: vault" in out, open(p).read() == stale), (1, True, True))
fresh_repo()
bump("versitygw")
code, out = run("--check", "--only", "versitygw")
check("--check with versitygw's new version not yet an entry: MISSING, STALE: versitygw, exit 1, nothing written",
      (code, "amd64 MISSING" in out, "STALE: versitygw" in out, [l for l in diff_lines() if "vgw_version:" not in l]),
      (1, True, True, []))

# --changed: nothing moved - nothing read, said
fresh_repo()
shutil.rmtree(M)
os.makedirs(M)
code, out = run("--changed")
check("--changed with nothing moved: no pin read (nothing fetched), said; 0", (code, "nothing read" in out, "FAILED" in out), (0, True, False))
reset_mirror()

# --base: a bump already committed (the fix step on renovate/<unit>, CI): HEAD sees nothing, the base sees it
fresh_repo()
sh("switch", "-qc", "renovate/vault")
bump("vault")
sh("commit", "-qam", "vault")
code, out = run("--changed")
check("a committed bump with --changed alone (against HEAD): nothing read, said - never a silent pass",
      (code, "no pin's version or hash moved since HEAD" in out), (0, True))
code, out = run("--changed", "--base", "main")
check("  with --base main: vault read and rewritten, its stale pins the vendor's now", (code, f"vault {V['vault']}" in out,
      "rewritten" in out, pins_now("vault")["vault"] == expect["vault"]), (0, True, True, True))
# --ref: the branch's pins read from git, the working tree on main untouched
sh("checkout", "-q", "--", ".")
sh("switch", "-q", "main")
code, out = run("--check", "--changed", "--base", "main", "--ref", "renovate/vault")
check("--check --changed --base main --ref renovate/vault: the branch's moved pin read from the branch (STALE: its "
      "old hashes), the working tree on main untouched; exit 1",
      (code, "STALE: vault" in out, "forgejo" in out, diff_lines()), (1, True, False, []))
code, out = run("--ref", "renovate/vault")
check("--ref without --check: refused (nothing is written to a ref), exit 2", (code, "REFUSED" in out), (2, True))
code, out = run("--check", "--changed", "--base", "no-such-ref")
check("--changed against a base git does not know: refused, said, exit 1", (code, "not read" in out), (1, True))

# --only: those pins alone (a mirror holding vault's files alone: any other read would fail)
fresh_repo()
bump("vault", "forgejo")
shutil.rmtree(M)
shutil.copytree(os.path.join(pristine, "releases.hashicorp.com"), os.path.join(M, "releases.hashicorp.com"))
code, out = run("--changed", "--only", "vault")
check("--only vault: vault alone read and rewritten (forgejo's bump left), 0",
      (code, f"vault {V['vault']}" in out, "forgejo" in out, pins_now("vault")["vault"] == expect["vault"]), (0, True, False, True))
reset_mirror()

def refused(case, setup, keys=None, pin="vault", other="node_exporter"):
    fresh_repo()
    bump(pin, other)
    reset_mirror()
    setup()
    f = os.path.join(R, PIN[pin]["file"])
    before = open(f).read()  # as it was before the run: left so
    code, out = run("--changed", keys=keys)
    check(f"{case}: {pin} refused (FAILED, its file as it was), {other} still done; exit 1",
          (code, f"FAILED: {pin}" in out, open(f).read() == before, pins_now(other)[other] == expect[other]),
          (1, True, True, True))
    return out
sums_path = mirror_path(sums_url)
def swapped():
    text = open(sums_path).read()
    open(sums_path, "w").write(text.replace(expect["vault"]["arm64"], h(b"evil")))
refused("the signed list changed after signing (a mirror's swap)", swapped)
out = refused("signed by a key the vendor's key file lacks", lambda: sign(sums_path, key=ROGUE))
check("  said: the signature does not check", "does not check" in out, True)
out = refused("a valid signature by a key in the vendor's file but not pinned", lambda: sign(sums_path, key=ROGUE), keys=rogue_in_file)
check("  said: not the pinned keys", "not hashicorp's pinned keys alone" in out, True)
refused("the signing subkey's own fingerprint pinned, not its primary's (VALIDSIG's primary is what counts)",
        lambda: None, keys=sub_pinned)
out = refused("a signature by a key expired since (EXPKEYSIG)", lambda: sign(sums_path, key=OLD, faked="20200101T060000"),
              keys=old_keys)
check("  said: does not check (EXPKEYSIG)", "does not check" in out and "EXPKEYSIG" in out, True)
def good_and_bad():
    sig = sign(sums_path)
    open(sig, "ab").write(open(sign(put("https://elsewhere.test/other", "other data")), "rb").read())
out = refused("a pinned key's good signature beside a bad one in the same file", good_and_bad)
check("  said: does not check", "does not check" in out, True)
def no_arm64():
    kept_lines = [l for l in open(sums_path) if "linux_arm64" not in l]
    open(sums_path, "w").write("".join(kept_lines))
    sign(sums_path)
out = refused("an artifact missing from the signed list", no_arm64)
check("  said: not in the signed SHA256SUMS", f"vault_{V['vault']}_linux_arm64.zip: not in" in out, True)
fa = fj["amd64"]
fname = fa.rsplit("/", 1)[1]
out = refused("Forgejo's own .sha256 disagreeing with its signed .xz", lambda: put(fa + ".sha256", f"{h(b'other')}  {fname}\n"),
              pin="forgejo")
check("  said: the checksum file and the signed artifact disagree", "the signed artifact is" in out, True)
out = refused("Forgejo's .sha256 naming another file (an older signed binary served under the new name)",
              lambda: put(fa + ".sha256", f"{h(binaries['amd64'])}  forgejo-15.0.1-linux-amd64\n"), pin="forgejo")
check("  said: the artifact not in its checksum file", f"{fname}: not in" in out, True)
refused("Forgejo's .xz swapped with its .sha256 (its signature then fails)",
        lambda: (put(fa + ".xz", lzma.compress(b"swapped")), put(fa + ".sha256", f"{h(b'swapped')}  {fname}\n")), pin="forgejo")
out = refused("Forgejo's .xz signed but cut short", lambda: sign(put(fa + ".xz", lzma.compress(binaries["amd64"])[:-8]), armor=True),
              pin="forgejo")
check("  said: truncated, or not xz", "truncated" in out or "xz" in out, True)
def older_versitygw_lies():
    held = rc.versions_held(vg_real, PIN["versitygw"])
    put(f"https://github.com/versity/versitygw/releases/download/v{held[0]}/checksums.txt",
        f"{h(b'x')}  versitygw_{held[0]}_linux_amd64.deb\n{h(b'y')}  versitygw_{held[0]}_linux_arm64.deb\n")
out = refused("an older versitygw entry the vendor's list does not vouch for", older_versitygw_lies, pin="versitygw")
check("  said: never rewritten", "never rewritten" in out, True)
out = refused("two lines setting vault_version",
              lambda: open(os.path.join(R, PIN["vault"]["file"]), "a").write('vault_version: "1.0.0"\n'))
check("  said: 2 lines set it", "2 lines set vault_version" in out, True)
out = refused("a pinned wheel missing from PyTorch's index",
              lambda: put(f"https://download.pytorch.org/whl/cpu/{wheels[0].split('-', 1)[0]}/", "<html></html>"),
              pin="pytorch_cpu_wheels")
check("  said: not in PyTorch's cpu index", "not in PyTorch's cpu index" in out, True)

code, out = run("--only", "nope")
check("--only a name no pin has: refused, exit 2", (code, "no pin named" in out), (2, True))

# signing keys expiring: warned of for each vendor a run reads (its newest signing key under 60 days), not otherwise
soon_keys = keys_dir("keys-soon", [SOON], [SOON])
fresh_repo()
bump("vault")
code, out = run("--changed", keys=soon_keys)
check("a vendor read whose newest signing key expires within 60 days: WARNING naming --refresh-keys; none for one "
      "that does not, none for a vendor not read",
      ("WARNING: hashicorp's newest signing key" in out and "--refresh-keys" in out, "WARNING: forgejo" in out,
       "WARNING" in run("--changed")[1]), (True, False, False))

# --refresh-keys: taken while every pinned primary is in the url's file; refused (the file kept) otherwise
rk = keys_dir("keys-refresh", [VENDOR], [VENDOR])
gpg("--passphrase", "", "--quick-add-key", VENDOR, "ed25519", "sign", "2y")  # the vendor's new signing subkey
for v in SIGNING:
    put(f"https://keys.test/{v}.asc", gpg("--armor", "--export", VENDOR).stdout)
before_rk = open(os.path.join(rk, "forgejo.asc"), "rb").read()
code, out = run("--refresh-keys", keys=rk)
check("--refresh-keys: each vendor's file taken from its url (a new subkey in it), its pinned primary kept; 0",
      (code, out.count(" taken from "), open(os.path.join(rk, "forgejo.asc"), "rb").read() != before_rk), (0, len(SIGNING), True))
put("https://keys.test/forgejo.asc", gpg("--armor", "--export", ROGUE).stdout)
kept = open(os.path.join(rk, "forgejo.asc"), "rb").read()
code, out = run("--refresh-keys", keys=rk)
check("  a url serving another key: refused, the file kept, exit 1",
      (code, "FAILED: forgejo" in out, open(os.path.join(rk, "forgejo.asc"), "rb").read() == kept), (1, True, True))
reset_mirror()

# every build hash under deploy/ansible verified: each 64-hex literal (no image digest) a line the script locates
covered = set()
for pin in rc.PINS:
    lines = open(pin["file"]).read().splitlines(keepends=True)
    versions = (rc.versions_held(lines, pin) if pin["shape"] == "versioned"
                else [None if pin["shape"] == "wheels" else rc.read_version(lines, pin)])
    covered |= {(pin["file"], i) for ver in versions for i in rc.pin_lines(lines, pin, ver).values()}
literals = {(path, i) for path in files("deploy/ansible")
            for i, l in enumerate(open(path, encoding="utf-8"))
            if "@sha256:" not in l and re.search(r"(?<![0-9a-f])[0-9a-f]{64}(?![0-9a-f])", l)}
check("every build hash under deploy/ansible is a line the script verifies (none left out), and there are hashes to "
      "verify (the scan reads the tree)", (sorted(literals - covered), len(literals) >= 18), ([], True))

# each playbook downloads the artifact the script hashes: its URL, rendered with a version and an arch, names it
DOWNLOADS = {  # pin -> the playbooks' download lines (their file, a marker on the line)
    "vault": [("upgrade-vault.yml", "url: \"https://releases.hashicorp.com/vault/"), ("setup-vault-pi.yml", "url: \"https://releases.hashicorp.com/vault/")],
    "consul": [("setup-consul.yml", "url: \"https://releases.hashicorp.com/consul/")],
    "keycloak": [("setup-pi-services.yml", "url: \"https://github.com/keycloak/")],
    "gateway_api": [("setup-kubeadm.yml", "url: \"https://github.com/kubernetes-sigs/gateway-api/")],
    "forgejo": [("setup-pi-services.yml", "url: \"https://code.forgejo.org/"), ("upgrade-forgejo.yml", "url: \"https://code.forgejo.org/")],
    "helm": [("setup-kubeadm.yml", "https://get.helm.sh/helm-")],
    "node_exporter": [("setup-host-hardening.yml", "node_exporter_archive_name:")],
    "smartctl_exporter": [("setup-host-hardening.yml", "smartctl_exporter_archive_name:")],
    "nexus": [("setup-nexus.yml", "url: \"https://download.sonatype.com/")],
    "versitygw": [("tasks/versitygw.yml", "url: \"https://github.com/versity/")],
    "insightface_buffalo_l": [("../vars/nexus-models.yml", "url: \"https://github.com/deepinsight/")],
}
def artifact(pin, v, a):
    vd = rc.VENDORS[pin["vendor"]]
    fill = lambda t: t.format(v=v, a=a, p=pin.get("product", ""))  # noqa: E731
    if "name" in vd:
        return fill(vd["name"])
    return fill(vd.get("xz") or vd.get("artifact") or vd["each"].removesuffix(".sha256")).rsplit("/", 1)[1]
bad = []
for n, places in DOWNLOADS.items():
    pin = PIN[n]
    for f, marker in places:
        hits = [l for l in open(f"deploy/ansible/playbooks/{f}") if marker in l]
        if len(hits) != 1:
            bad.append(f"{f}: {len(hits)} lines with {marker!r}")
            continue
        url = re.findall(r'"([^"]*\{\{[^"]*)"', hits[0])[-1]
        for a in pin["arches"]:
            got = re.sub(r"\{\{\s*([a-z_]+)\s*\}\}", lambda m: "1.2.3" if m.group(1) == pin["version"]
                         else a if m.group(1).endswith("arch") else m.group(0), url).rsplit("/", 1)[-1]
            if got != artifact(pin, "1.2.3", a):
                bad.append(f"{f} ({a}): downloads {got}, the script hashes {artifact(pin, '1.2.3', a)}")
check("each pin's playbooks download the artifact the script hashes (their URL's name, a version and arch put in)", bad, [])

# the real keys: each pinned fingerprint a primary of its vendor's file; each vendor an https url to refresh from
real = json.load(open("renovate/keys/keys.json"))
vendors = sorted(v for v, k in real.items() if isinstance(k, dict))
bad = {}
for v in vendors:
    prim, _ = rc.key_primaries_and_signers(os.path.join("renovate/keys", real[v]["file"]))
    bad[v] = [f for f in real[v]["fingerprints"] if f not in prim] + ([] if real[v].get("url", "").startswith("https://") else ["no url"])
check("the real keys: every pinned fingerprint a primary key in its vendor's file, every vendor an https url - and a "
      "key for every vendor the script checks a signature of", (bad, vendors), ({v: [] for v in vendors}, SIGNING))

# Renovate runs it: the preset's post-upgrade task once a branch on every ops update; the one allowed command, read
# from renovate/allowed-commands.json by the pipeline
CMD = "python3 -I scripts/renovate-checksums.py --changed"
preset = json.load(open("renovate/upgrade-cycle.json"))
tasks = [r for r in preset["packageRules"] if "postUpgradeTasks" in r]
check("the preset: one post-upgrade task, the script's --changed, once a branch, on every ops update, its files every "
      "pin's", (len(tasks), tasks[0].get("matchRepositories"), tasks[0]["postUpgradeTasks"]["commands"],
                tasks[0]["postUpgradeTasks"].get("executionMode"),
                [p["file"] for p in rc.PINS if not any(fnmatch.fnmatch(p["file"], g.replace("**", "*"))
                                                       for g in tasks[0]["postUpgradeTasks"]["fileFilters"])]),
      (1, ["schnappy/ops"], [CMD], "branch", []))
allowed = json.load(open("renovate/allowed-commands.json"))
launcher = open("scripts/upgrade-renovate.sh").read()
check("the allowed commands: this one matched by exactly one (the app repos' gradle-wrapper checksum has its own, tested in "
      "upgrade-renovate), nothing chained to it allowed by any; task upgrade:run's Renovate (scripts/upgrade-renovate.sh) "
      "reads them from renovate/allowed-commands.json",
      (sum(bool(re.match(rx, CMD)) for rx in allowed), any(re.match(rx, CMD + "; rm -rf /") for rx in allowed),
       'RENOVATE_ALLOWED_COMMANDS=$(cat "$ops/renovate/allowed-commands.json")' in launcher),
      (1, False, True))
annotated = {p["name"]: bool(re.search(rf"#\s*renovate:.*\n\s*{p['version']}:", open(p["file"]).read()))
             for p in rc.PINS if "version" in p}
check("each pin Renovate moves is annotated where its version is; each it does not move is not, and says why",
      ({n: a for n, a in annotated.items() if PIN[n].get("renovate", True) != a},
       [p["name"] for p in rc.PINS if p.get("renovate", True) is False and not p.get("why")]), ({}, []))

# ci-build-hashes.sh: a pull request's moved pins against its target as the clone step fetched it (fetch_target_branch: a
# step's own git holds no credentials - its fetch failed every pull request, 2026-11-16); a push's against the branch's
# last push pipeline; a push after a pull request's pipeline (Woodpecker's previous pipeline on main then - the commit
# before the push not known, and not in the clone: every main push after one failed) - every pin when the push touched a
# pin's file, the checker or the keys (or its files not given), else nothing read; every pin when the keys change
clone = yaml.safe_load(open(".woodpecker/ci.yaml"))["clone"]
check("ops CI's clone fetches a pull request's target branch (the pins' base, with the clone's credentials)",
      [c.get("settings", {}).get("fetch_target_branch") for c in clone], [True])
fresh_repo()
os.makedirs(os.path.join(R, "scripts"))
shutil.copyfile("scripts/ci-build-hashes.sh", os.path.join(R, "scripts/ci-build-hashes.sh"))
shutil.copyfile("scripts/renovate-checksums.py", os.path.join(R, "scripts/renovate-checksums.py"))
shutil.copytree(good_keys, os.path.join(R, "renovate/keys"))
sh("add", "-A")
sh("commit", "-qm", "the checker")
prev = sh("rev-parse", "HEAD").strip()
sh("remote", "add", "origin", os.path.join(W, "no-such-remote.git"))  # a fetch fails, as a step's own does in CI
bump("vault")
sh("commit", "-qam", "vault, its old pins")
NOT_HERE = "8d7527c2" + "0" * 32  # a pull request's commit: Woodpecker's previous one on main, in no clone of main
def ci(prev_sha="", prev_event="push", event="push", target="", files=None):
    env = {k: v for k, v in os.environ.items() if k != "CI_PIPELINE_FILES"}
    env.update(CI_PIPELINE_EVENT=event, CI_PREV_COMMIT_SHA=prev_sha, CI_PREV_PIPELINE_EVENT=prev_event, GIT_TERMINAL_PROMPT="0")
    if target:
        env["CI_COMMIT_TARGET_BRANCH"] = target
    if files is not None:
        env["CI_PIPELINE_FILES"] = json.dumps(files)
    r = subprocess.run(["bash", os.path.join(R, "scripts/ci-build-hashes.sh"), "--mirror", M], capture_output=True,
                       text=True, env=env)
    return r.returncode, r.stdout + r.stderr
code, out = ci(prev)
check("ci-build-hashes.sh on a push after a push: the pin it moved checked (STALE: vault - a bump without its hashes), "
      "the others not read; exit 1", (code, "STALE: vault" in out, "forgejo" in out), (1, True, False))
code, out = ci(event="pull_request", target="main")
check("  a pull request, its target not in the clone (the clone step did not fetch it): refused - never a fetch of its own",
      (code, "origin/main is not in this clone" in out), (1, True))
sh("update-ref", "refs/remotes/origin/main", prev)
code, out = ci(event="pull_request", target="main")
check("  a pull request: against its target as the clone fetched it (origin/main) - the pin it moved checked, the others "
      "not read", (code, "STALE: vault" in out, "forgejo" in out), (1, True, False))
code, out = ci(NOT_HERE, prev_event="pull_request", files=["docs/x.md", PIN["vault"]["file"]])
check("  a push after a pull request's pipeline (the commit before it not known), a pin's file among its files: every pin "
      "checked", (code, "every pin checked" in out, "forgejo" in out), (1, True, True))
code, out = ci(NOT_HERE, prev_event="pull_request", files=["renovate/keys/keys.json"])
check("    a key among them: every pin checked", (code, "every pin checked" in out), (1, True))
code, out = ci(NOT_HERE, prev_event="pull_request", files=["docs/x.md", "scripts/upgrade-cycle.sh"])
check("    no pin's file, checker or key among them: nothing read, it passes", (code, "nothing read" in out, "forgejo" in out),
      (0, True, False))
code, out = ci(NOT_HERE, prev_event="pull_request")
check("    its files not given (Woodpecker leaves them out past its limit): every pin checked", (code, "every pin checked" in out),
      (1, True))
code, out = ci("0" * 40, files=["docs/x.md"])
check("  a push whose last push pipeline is not its ancestor (history rewritten, or past the clone's depth): judged by its "
      "files as after a pull request's", (code, "nothing read" in out), (0, True))
open(os.path.join(R, "renovate/keys/keys.json"), "a").write("\n")
sh("commit", "-qam", "the keys touched")
code, out = ci(prev)
check("  the keys changed too: every pin checked (forgejo's too, its version not moved)",
      (code, "every pin checked" in out, "forgejo" in out), (1, True, True))
# ── the fetch from a vendor: a transient answer asked again, a final one never ──────────────────────────────────
# urlopen played by a script of answers (HTTPError, URLError, or a body served from its URL), sleep recorded
import io, urllib.error  # noqa: E402
class _Body(io.BytesIO):
    def __init__(self, data, url):
        super().__init__(data); self._url = url
    def geturl(self): return self._url
def fetch_with(answers):
    calls, slept = [], []
    def urlopen(req, timeout=None):
        calls.append(req.full_url)
        a = answers.pop(0)
        if isinstance(a, Exception): raise a
        return _Body(a[1], a[0])
    real_open, real_sleep = rc.urllib.request.urlopen, rc.time.sleep
    rc.urllib.request.urlopen, rc.time.sleep = urlopen, slept.append
    try:
        f = rc.Fetcher(None, os.path.join(W, "fetch"))
        os.makedirs(f.work, exist_ok=True)
        try:
            out = open(f.path(U), "rb").read(); err = None
        except rc.Refused as e:
            out, err = None, str(e)
    finally:
        rc.urllib.request.urlopen, rc.time.sleep = real_open, real_sleep
    return out, err, len(calls), slept
U = "https://github.com/prometheus-community/smartctl_exporter/releases/download/v0.14.0/sha256sums.txt"
H = lambda code: urllib.error.HTTPError(U, code, "x", {}, None)  # noqa: E731
OK = ("https://release-assets.githubusercontent.com/x", b"abc  file\n")
check("a fetch answered 618 twice (GitHub's expired signed link), then served: asked again, each time later - the file",
      fetch_with([H(618), H(618), OK]), (b"abc  file\n", None, 3, [5, 10]))
check("  a 503, then served: asked again", fetch_with([H(503), OK])[:3], (b"abc  file\n", None, 2))
check("  no answer (URLError) twice, then served: asked again", fetch_with([urllib.error.URLError("timed out"), urllib.error.URLError("timed out"), OK])[:3],
      (b"abc  file\n", None, 3))
out, err, n, slept = fetch_with([H(404)])
check("  a 404: refused at once, never asked again", (out, "404" in (err or ""), n, slept), (None, True, 1, []))
out, err, n, slept = fetch_with([H(618)] * 4)
check("  618 every time: refused after its 4 tries, said", (out, "618" in (err or ""), n, slept), (None, True, 4, [5, 10, 15]))
out, err, n, slept = fetch_with([("http://plain.example/x", b"abc")])
check("  a redirect off https: refused at once, never asked again", (out, "not https" in (err or ""), n), (None, True, 1))
print("renovate-checksums: " + ("ALL-PASS" if not fails else f"{fails} FAILED"))
sys.exit(1 if fails else 0)
PYRC
