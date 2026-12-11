"""reserved-ports-check.py <wanted, as sysctl takes it: 2379-2381,4244,...> [the live list]: exit 1, saying which, when a
wanted port is not in the live net.ipv4.ip_local_reserved_ports (read from /proc unless given)."""
import sys


def ports(text):
    out = set()
    for part in filter(None, (p.strip() for p in text.split(","))):
        low, _, high = part.partition("-")
        out.update(range(int(low), int(high or low) + 1))
    return out


def main():
    wanted = ports(sys.argv[1])
    if len(sys.argv) > 2:
        live_text = sys.argv[2]
    else:
        with open("/proc/sys/net/ipv4/ip_local_reserved_ports") as f:
            live_text = f.read()
    missing = sorted(wanted - ports(live_text))
    if not wanted:
        print("no port wanted: the list did not render")
        sys.exit(1)
    if missing:
        print(f"not reserved: {missing[:20]}{' ...' if len(missing) > 20 else ''} (live: {live_text.strip()})")
        sys.exit(1)
    print(f"all {len(wanted)} ports reserved")


main()
