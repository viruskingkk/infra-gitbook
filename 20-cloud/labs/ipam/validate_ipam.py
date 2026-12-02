"""Validate the illustrative IPv4 network allocation; no network calls."""
from ipaddress import ip_network
from itertools import combinations

clouds = {
    "aws": "10.10.0.0/16",
    "gcp": "10.20.0.0/16",
    "azure": "10.30.0.0/16",
    "alibaba": "10.40.0.0/16",
    "tencent": "10.50.0.0/16",
    "huawei": "10.60.0.0/16",
    "onprem": "10.90.0.0/16",
}
subnets = {"ingress_a": 0, "ingress_b": 1,
           "app_a": 10, "app_b": 11,
           "data_a": 20, "data_b": 21}
parents = {name: ip_network(cidr) for name, cidr in clouds.items()}

for (a, anet), (b, bnet) in combinations(parents.items(), 2):
    if anet.overlaps(bnet):
        raise SystemExit(f"FAIL: {a} overlaps {b}")

for cloud, parent in parents.items():
    if cloud == "onprem":
        continue
    candidates = list(parent.subnets(new_prefix=24))
    selected = {name: candidates[index] for name, index in subnets.items()}
    for name, net in selected.items():
        if not net.subnet_of(parent):
            raise SystemExit(f"FAIL: {cloud}/{name} outside parent")
    for (a, anet), (b, bnet) in combinations(selected.items(), 2):
        if anet.overlaps(bnet):
            raise SystemExit(f"FAIL: {cloud}/{a} overlaps {b}")
    print(f"{cloud}: {parent}")
    for name, net in selected.items():
        print(f"  {name:12} {net}")
print("PASS: no overlaps in this example")
