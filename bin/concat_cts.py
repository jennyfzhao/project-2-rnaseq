#!/usr/bin/env python3

import argparse
from pathlib import Path

import pandas as pd


def read_counts(path):
    suffix = ".exon.txt"

    if not path.name.endswith(suffix):
        raise ValueError(f"{path}: expected filename ending in {suffix}")

    sample_name = path.name[:-len(suffix)]

    table = pd.read_csv(
        path,
        sep="\t",
        comment="#",
        header=None,
        dtype=str,
        keep_default_na=False,
    )

    if table.shape[1] != 2:
        raise ValueError(
            f"{path}: expected 2 columns, found {table.shape[1]}. "
            "Inspect the VERSE output format before proceeding."
        )

    table.columns = ["gene_id", "count"]

    # Remove a recognizable header, if present
    if table.iloc[0]["gene_id"].strip().lower() in {
        "gene", "gene_id", "geneid"
    }:
        table = table.iloc[1:].copy()

    if table.empty:
        raise ValueError(f"{path}: no gene-count rows")

    table["gene_id"] = table["gene_id"].str.strip()
    table["count"] = table["count"].str.strip()

    if table["gene_id"].eq("").any():
        raise ValueError(f"{path}: empty gene ID")

    if table["gene_id"].duplicated().any():
        raise ValueError(f"{path}: duplicate gene IDs")

    if not table["count"].str.fullmatch(r"[0-9]+").all():
        raise ValueError(f"{path}: counts must be nonnegative integers")

    counts = table.set_index("gene_id")["count"].astype("int64")
    counts.name = sample_name

    return counts


def main():
    parser = argparse.ArgumentParser(
        description="Combine VERSE gene counts into one CSV matrix."
    )
    parser.add_argument(
        "--inputs",
        nargs="+",
        required=True,
        type=Path,
        help="VERSE .exon.txt count files",
    )
    parser.add_argument(
        "--output",
        required=True,
        type=Path,
        help="Output CSV matrix",
    )
    args = parser.parse_args()

    sample_counts = []
    sample_names = set()
    reference_genes = None

    for path in sorted(args.inputs):
        counts = read_counts(path)

        if counts.name in sample_names:
            raise ValueError(f"Duplicate sample name: {counts.name}")

        sample_names.add(counts.name)
        genes = set(counts.index)

        if reference_genes is None:
            reference_genes = genes
        elif genes != reference_genes:
            raise ValueError(
                f"{path}: gene IDs differ from the first input file"
            )

        sample_counts.append(counts)

    # Pandas matches rows by gene ID, regardless of input row order
    matrix = pd.concat(sample_counts, axis=1).sort_index()
    matrix.index.name = "gene_id"

    if matrix.isna().any().any():
        raise ValueError("Unexpected missing counts in combined matrix")

    matrix.to_csv(args.output)

    print(
        f"Wrote {matrix.shape[0]} genes x "
        f"{matrix.shape[1]} samples to {args.output}"
    )


if __name__ == "__main__":
    main()
