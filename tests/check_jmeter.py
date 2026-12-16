#!/usr/bin/env python3
"""Fail CI when the bounded JMeter run exceeds evaluation-safe thresholds."""
import csv
import os
import statistics
import sys

with open(sys.argv[1], newline="", encoding="utf-8") as stream:
    rows = list(csv.DictReader(stream))
if not rows:
    raise SystemExit("JMeter produced no samples")

failed = sum(row.get("success", "true").lower() != "true" for row in rows)
durations = [int(row["elapsed"]) for row in rows]
errors = failed / len(rows) * 100
average = statistics.mean(durations)
maximum = max(durations)
starts = [int(row["timeStamp"]) for row in rows]
ends = [start + duration for start, duration in zip(starts, durations)]
elapsed_window = (max(ends) - min(starts)) / 1000 or 1
throughput = len(rows) / elapsed_window

print(f"JMeter samples: {len(rows)}")
print(f"JMeter failed: {failed} ({errors:.2f}%)")
print(f"Average response time: {average:.0f} ms")
print(f"Maximum response time: {maximum} ms")
print(f"Throughput: {throughput:.2f} requests/second")
summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
if summary_path:
    with open(summary_path, "a", encoding="utf-8") as summary:
        summary.write(f"- Samples: {len(rows)}\n- Average response: {average:.0f} ms\n- Maximum response: {maximum} ms\n- Throughput: {throughput:.2f} req/s\n- Error rate: {errors:.2f}%\n")

if errors > 5 or average > 3000:
    raise SystemExit("JMeter threshold failed: error rate must be <= 5% and average <= 3000 ms")
