"""Synthetic batch stop demo, no real hosts contacted."""
hosts = list(range(1, 21))
for i in range(0, len(hosts), 5):
    batch = hosts[i:i+5]
    print("precheck", batch)
    if 3 in batch:
        print("STOP; remaining hosts not verified")
        raise SystemExit(1)
    print("verified", batch)
