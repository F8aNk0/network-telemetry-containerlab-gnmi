import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from datetime import datetime

times = []
incoming = []
outgoing = []

with open("telemetry-results/r1-telemetry.csv") as f:
    reader = csv.DictReader(f)

    for row in reader:
        t = datetime.fromisoformat(
            row["time"].replace("Z", "+00:00")
        )
        times.append(t.strftime("%H:%M:%S"))
        incoming.append(int(row["in_packets"]))
        outgoing.append(int(row["out_packets"]))

plt.figure(figsize=(11, 6))

plt.plot(times, incoming, marker="o", label="Incoming Packets")
plt.plot(times, outgoing, marker="s", label="Outgoing Packets")

plt.title("Nokia SR Linux - Live Network Telemetry")
plt.xlabel("Time (UTC)")
plt.ylabel("Cumulative Packets")
plt.legend()
plt.grid(True, alpha=0.3)
plt.xticks(rotation=45)
plt.tight_layout()

plt.savefig("telemetry-results/r1-telemetry-graph.png", dpi=200)

print("Graph successfully generated!")
