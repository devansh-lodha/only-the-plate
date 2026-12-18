"""Data contract validation for the normalized 28-column Michelin dataset.

Enforces schema equality, row/column dimensions, primary key uniqueness,
null constraints, coordinate/price domain bounds, and facility tag conservation.
"""

import polars as pl
import polars.selectors as cs

from src.data.config import (
    EXPECTED_COLUMN_COUNT,
    EXPECTED_FACILITY_TAG_TOTAL,
    EXPECTED_ROW_COUNT,
)
from src.data.schema import EXPECTED_SCHEMA, NULLABLE_COLUMNS

MAX_LATITUDE: float = 90.0
MAX_LONGITUDE: float = 180.0
MIN_PRICE_TIER: int = 1
MAX_PRICE_TIER: int = 4


def validate_clean_dataframe(df: pl.DataFrame) -> None:
    """Validate structural, schema, uniqueness, range, and conservation invariants.

    Args:
        df: Collected 28-column Polars DataFrame.

    Raises:
        ValueError: If any schema, dimension, null, range, or conservation check fails.
    """
    if df.height != EXPECTED_ROW_COUNT or df.width != EXPECTED_COLUMN_COUNT:
        msg = (
            f"Expected shape ({EXPECTED_ROW_COUNT}, {EXPECTED_COLUMN_COUNT}), "
            f"got ({df.height}, {df.width})"
        )
        raise ValueError(msg)

    if df.schema != EXPECTED_SCHEMA:
        msg = f"Schema mismatch.\nExpected: {EXPECTED_SCHEMA}\nActual: {df.schema}"
        raise ValueError(msg)

    if df["id"].n_unique() != EXPECTED_ROW_COUNT:
        msg = f"Primary key 'id' is not unique: {df['id'].n_unique()} unique values"
        raise ValueError(msg)

    for col_name in df.columns:
        null_cnt = df[col_name].null_count()
        if col_name not in NULLABLE_COLUMNS and null_cnt > 0:
            msg = f"Non-nullable column '{col_name}' contains {null_cnt} nulls"
            raise ValueError(msg)

    # Check geographic coordinate and price_tier bounds in a single select pass
    bounds = (
        df.lazy()
        .select(
            invalid_lat=(~pl.col("latitude").is_between(-MAX_LATITUDE, MAX_LATITUDE)).sum(),
            invalid_lon=(~pl.col("longitude").is_between(-MAX_LONGITUDE, MAX_LONGITUDE)).sum(),
            invalid_price=(
                pl.col("price_tier").is_not_null()
                & ~pl.col("price_tier").is_between(MIN_PRICE_TIER, MAX_PRICE_TIER)
            ).sum(),
            total_tags=(
                pl.col("pet_policy").is_not_null().cast(pl.UInt32)
                + pl.col("payment_restriction").is_not_null().cast(pl.UInt32)
                + pl.sum_horizontal(cs.starts_with("facility_"))
            ).sum(),
        )
        .collect()
        .row(0, named=True)
    )

    if int(bounds["invalid_lat"]) > 0 or int(bounds["invalid_lon"]) > 0:
        msg = f"Coordinate out of bounds: {bounds}"
        raise ValueError(msg)

    if int(bounds["invalid_price"]) > 0:
        msg = f"Invalid price_tier values found: {bounds['invalid_price']}"
        raise ValueError(msg)

    if int(bounds["total_tags"]) != EXPECTED_FACILITY_TAG_TOTAL:
        msg = (
            f"Facility tag conservation failed: expected {EXPECTED_FACILITY_TAG_TOTAL}, "
            f"got {bounds['total_tags']}"
        )
        raise ValueError(msg)

    _validate_unicode_hygiene(df)


def _validate_unicode_hygiene(df: pl.DataFrame) -> None:
    """Verify zero non-NFC or invisible format/control characters in text columns.

    Args:
        df: Collected 28-column Polars DataFrame.

    Raises:
        ValueError: If any text column contains non-NFC or format/control characters.
    """
    text_cols = ("id", "name", "city", "country", "cuisine")
    counts = (
        df.lazy()
        .select(
            (
                (pl.col(c).cast(pl.String) != pl.col(c).cast(pl.String).str.normalize("NFC"))
                | pl.col(c).cast(pl.String).str.contains(r"[\p{Cf}\p{Cc}]")
            )
            .sum()
            .alias(c)
            for c in text_cols
        )
        .collect()
        .row(0, named=True)
    )
    for text_col, bad_unicode in counts.items():
        if int(bad_unicode) > 0:
            msg = f"Column '{text_col}' contains {bad_unicode} non-NFC or format-char strings"
            raise ValueError(msg)
