#!/usr/bin/env python3

import argparse
import csv
import re


def main():
    parser = argparse.ArgumentParser(
        description="Extract gene IDs and gene names from a GTF."
    )
    parser.add_argument(
        "--gtf", required=True, help="Input uncompressed GTF file"
    )
    parser.add_argument(
        "--output", required=True, help="Output gene mapping TSV"
    )
    args = parser.parse_args()

    gene_names = {}

    with open(args.gtf, encoding="utf-8") as gtf:
        for line_number, line in enumerate(gtf, start=1):
            if line.startswith("#") or not line.strip():
                continue

            fields = line.rstrip("\n").split("\t")

            if len(fields) != 9:
                raise ValueError(
                    f"Line {line_number}: expected 9 GTF columns"
                )

            if fields[2] != "gene":
                continue

            attributes = dict(
                re.findall(r'(\S+)\s+"([^"]*)"\s*;', fields[8])
            )

            gene_id = attributes.get("gene_id")
            gene_name = attributes.get("gene_name")

            if not gene_id or not gene_name:
                raise ValueError(
                    f"Line {line_number}: missing gene_id or gene_name"
                )

            if gene_id in gene_names and gene_names[gene_id] != gene_name:
                raise ValueError(
                    f"Conflicting gene names for {gene_id}"
                )

            gene_names[gene_id] = gene_name

    if not gene_names:
        raise ValueError("No gene mappings were found in the GTF")

    with open(args.output, "w", newline="", encoding="utf-8") as output:
        writer = csv.writer(output, delimiter="\t")
        writer.writerow(["gene_id", "gene_name"])
        writer.writerows(gene_names.items())

    print(f"Wrote {len(gene_names)} gene mappings to {args.output}")


if __name__ == "__main__":
    main()
