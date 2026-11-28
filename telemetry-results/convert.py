import json
import csv

with open("telemetry-results/r1-telemetry.json") as f:
    decoder = json.JSONDecoder()
    content = f.read()

records = []

while content.strip():
    content = content.lstrip()
    try:
        obj, index = decoder.raw_decode(content)
    except json.JSONDecodeError as e:
        print("JSON parsing stopped:", e)
        break

    content = content[index:]

    for update in obj.get("updates", []):
        for stats in update.get("values", {}).values():
            records.append({
                "time": obj.get("time"),
                "in_packets": stats.get("in-packets"),
                "out_packets": stats.get("out-packets"),
                "in_octets": stats.get("in-octets"),
                "out_octets": stats.get("out-octets")
            })

with open("telemetry-results/r1-telemetry.csv", "w", newline="") as f:
    writer = csv.DictWriter(
        f,
        fieldnames=[
            "time",
            "in_packets",
            "out_packets",
            "in_octets",
            "out_octets"
        ]
    )
    writer.writeheader()
    writer.writerows(records)

print(f"Successfully exported {len(records)} telemetry records.")
