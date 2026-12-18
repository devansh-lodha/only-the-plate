"""Raw dataset downloading, SHA-256 verification, and raw CSV scanning.

Provides deterministic retrieval of the pinned upstream CSV snapshot and
unmodified LazyFrame scanning for inspecting the raw file.
"""

import hashlib
import urllib.request
from typing import TYPE_CHECKING

import polars as pl

from src.data.config import CSV_PATH, DATA_URL, EXPECTED_SHA256

if TYPE_CHECKING:
    from pathlib import Path


def compute_sha256(file_path: Path) -> str:
    """Compute the hexadecimal SHA-256 digest of a local file.

    Args:
        file_path: Path to the file to hash.

    Returns:
        Hexadecimal SHA-256 digest string.
    """
    return hashlib.sha256(file_path.read_bytes()).hexdigest()


def fetch_dataset(dest_path: Path = CSV_PATH, *, force: bool = False) -> Path:
    """Ensure the pinned dataset exists locally and matches the expected SHA-256 hash.

    Args:
        dest_path: Target path for storing the local CSV file.
        force: If True, bypass local cache and re-download the pinned snapshot.

    Returns:
        Path to the verified local CSV file.

    Raises:
        ValueError: If the downloaded file does not match EXPECTED_SHA256 or URL scheme is invalid.
    """
    dest_path.parent.mkdir(parents=True, exist_ok=True)

    # Return immediately without network requests if cached file matches pinned SHA-256
    if dest_path.exists() and not force and compute_sha256(dest_path) == EXPECTED_SHA256:
        return dest_path

    if not DATA_URL.startswith("https://"):
        msg = f"Expected HTTPS URL, got {DATA_URL}"
        raise ValueError(msg)

    req = urllib.request.Request(DATA_URL)  # noqa: S310
    with urllib.request.urlopen(req) as response:  # noqa: S310
        dest_path.write_bytes(response.read())

    actual_sha256 = compute_sha256(dest_path)
    if actual_sha256 != EXPECTED_SHA256:
        msg = f"SHA-256 mismatch for {dest_path}: expected {EXPECTED_SHA256}, got {actual_sha256}"
        raise ValueError(msg)

    return dest_path


def get_raw_data(dest_path: Path = CSV_PATH, *, force: bool = False) -> pl.LazyFrame:
    """Load the raw, uncleaned Michelin dataset as a Polars LazyFrame.

    Useful for inspecting the raw CSV formatting before cleaning.

    Args:
        dest_path: Path to the local CSV dataset.
        force: Force re-download of the pinned snapshot if True.

    Returns:
        Uncollected Polars LazyFrame scanning the raw CSV without transformations.
    """
    path = fetch_dataset(dest_path=dest_path, force=force)
    return pl.scan_csv(path)
