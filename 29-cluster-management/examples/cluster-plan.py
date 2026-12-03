"""Offline training only: fixed majority voting and homogeneous host capacity."""
from argparse import ArgumentParser
from math import floor


def quorum(voters, lost):
    if voters < 1 or not 0 <= lost <= voters:
        raise ValueError("invalid voter count or loss")
    required = voters // 2 + 1
    return required, voters - lost >= required


def capacity(hosts, lost_hosts, cores, ram_gib, utilization):
    if hosts < 1 or not 0 <= lost_hosts <= hosts:
        raise ValueError("invalid host count or loss")
    if cores <= 0 or ram_gib <= 0 or not 0 < utilization <= 1:
        raise ValueError("invalid capacity")
    remaining = hosts - lost_hosts
    return floor(remaining * cores * utilization), remaining * ram_gib * utilization


def main():
    p = ArgumentParser(description=__doc__)
    p.add_argument("--voters", type=int, default=3)
    p.add_argument("--lost-voters", type=int, default=1)
    p.add_argument("--hosts", type=int, default=6)
    p.add_argument("--lost-hosts", type=int, default=2)
    p.add_argument("--cores", type=int, default=32)
    p.add_argument("--ram-gib", type=int, default=128)
    p.add_argument("--utilization", type=float, default=0.8)
    p.add_argument("--cpu-demand", type=int, default=100)
    p.add_argument("--ram-demand", type=float, default=380)
    a = p.parse_args()
    try:
        required, has_quorum = quorum(a.voters, a.lost_voters)
        cpu, ram = capacity(a.hosts, a.lost_hosts, a.cores, a.ram_gib, a.utilization)
        if a.cpu_demand < 0 or a.ram_demand < 0:
            raise ValueError("negative demand")
    except ValueError as exc:
        p.error(str(exc))
    enough = cpu >= a.cpu_demand and ram >= a.ram_demand
    print(f"quorum_required={required} available_votes={a.voters-a.lost_voters}")
    print(f"capacity_cpu={cpu} capacity_ram_gib={ram:.1f}")
    print("QUORUM_MODEL=" + ("PASS" if has_quorum else "FAIL"))
    print("CAPACITY_MODEL=" + ("PASS" if enough else "FAIL"))
    print("Not a production health or scheduling test.")
    return 0 if has_quorum and enough else 1


if __name__ == "__main__":
    raise SystemExit(main())
