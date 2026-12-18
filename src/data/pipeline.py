"""Pipeline orchestration for building and scanning the normalized Parquet dataset.

Connects raw CSV ingestion, lazy expression transformations, contract
validation, and Zstandard Parquet persistence.
"""

from typing import TYPE_CHECKING

import polars as pl

from src.data.config import CSV_PATH, PARQUET_PATH
from src.data.ingest import fetch_dataset
from src.data.transforms import build_clean_lazyframe
from src.data.validation import validate_clean_dataframe

if TYPE_CHECKING:
    from pathlib import Path


def build_clean_dataset(
    csv_path: Path = CSV_PATH,
    parquet_path: Path = PARQUET_PATH,
    *,
    force: bool = False,
) -> Path:
    """Build and cache the normalized 28-column Parquet dataset if missing or forced.

    Args:
        csv_path: Path to the local raw CSV file.
        parquet_path: Destination path for the typed Parquet file.
        force: Re-run preprocessing and overwrite the Parquet file if True.

    Returns:
        Path to the verified local Parquet file.
    """
    verified_csv = fetch_dataset(dest_path=csv_path, force=force)
    if parquet_path.exists() and not force:
        return parquet_path

    clean_df = build_clean_lazyframe(verified_csv).collect()
    validate_clean_dataframe(clean_df)
    parquet_path.parent.mkdir(parents=True, exist_ok=True)
    clean_df.write_parquet(parquet_path, compression="zstd")
    return parquet_path


def get_data(
    parquet_path: Path = PARQUET_PATH,
    *,
    force: bool = False,
) -> pl.LazyFrame:
    """Load the normalized 28-column Michelin dataset as a Polars LazyFrame from Parquet.

    Args:
        parquet_path: Path to the local cleaned Parquet dataset.
        force: Force re-building of the Parquet dataset from the pinned CSV if True.

    Returns:
        Uncollected Polars LazyFrame scanning the typed 28-column Parquet file.
    """
    path = build_clean_dataset(parquet_path=parquet_path, force=force)
    return pl.scan_parquet(path)
