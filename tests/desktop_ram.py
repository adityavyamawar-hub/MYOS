"""Measure whole-system Linux RAM with a desktop open, without clearing caches."""
from pathlib import Path
from statistics import median
from time import sleep

def read_usage():
    fields = {}
    for line in Path("/proc/meminfo").read_text().splitlines():
        name, value, *_ = line.split()
        fields[name.rstrip(":")] = int(value)
    return (fields["MemTotal"] - fields["MemAvailable"],
            fields["SwapTotal"] - fields["SwapFree"])

def main():
    samples = []
    for i in range(10):
        if i:
            sleep(1)
        samples.append(read_usage())
    usage, swap = zip(*samples)
    print("System RAM used (MiB, one sample per second)")
    print(" ".join(f"{n/1024:.1f}" for n in usage))
    print(f"Median {median(usage)/1024:.1f}   Min {min(usage)/1024:.1f}   Max {max(usage)/1024:.1f}")
    print(f"Peak swap used {max(swap)/1024:.1f} MiB")
    return int(max(usage) * 1024 >= 2_000_000_000)

if __name__ == "__main__":
    raise SystemExit(main())
