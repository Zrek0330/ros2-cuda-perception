#!/usr/bin/env python3
"""Turn preprocess_bench CSV output into a Markdown table for the README.
Usage: ./preprocess_bench > results/bench.csv && python3 scripts/csv_to_markdown.py results/bench.csv"""
import csv, sys
rows = list(csv.DictReader(open(sys.argv[1])))
print("| Stage | ms/frame | FPS |")
print("|---|---:|---:|")
for r in rows:
    print(f"| {r['stage']} | {float(r['ms_per_frame']):.3f} | {float(r['fps']):.1f} |")
