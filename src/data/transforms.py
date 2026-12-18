"""Composable Polars expression builders for the 28-column normalization pipeline.

Decomposes dataset preprocessing into isolated, rule-based expression
functions for identity, geography, pricing/awards, cuisine, contact presence,
and facility tags.
"""

from typing import TYPE_CHECKING

import polars as pl

from src.data.config import MULTI_PART_LOCATION_THRESHOLD
from src.data.schema import (
    AWARD_ENUM,
    CUISINE_CASING_MAP,
    INDEPENDENT_FACILITY_COLUMNS,
    PET_POLICY_ENUM,
)

if TYPE_CHECKING:
    from pathlib import Path


def _sanitize_unicode(expr: pl.Expr) -> pl.Expr:
    """Normalize a string expression to canonical NFC and strip invisible format/control chars.

    Args:
        expr: Polars string expression to sanitize.

    Returns:
        Sanitized Polars string expression.
    """
    return expr.str.normalize("NFC").str.replace_all(r"[\p{Cf}\p{Cc}]", "").str.strip_chars()


def identity_exprs() -> tuple[pl.Expr, pl.Expr]:
    """Build expressions for primary key id and venue trade name.

    Returns:
        Tuple of Polars expressions for (id, name).
    """
    return (
        pl.col("Url").str.split("/").list.last().alias("id"),
        _sanitize_unicode(pl.col("Name")).alias("name"),
    )


def geography_exprs() -> tuple[pl.Expr, pl.Expr, pl.Expr, pl.Expr]:
    """Build expressions for city, country, latitude, and longitude.

    Decomposes Location losslessly into country (last comma-separated token)
    and city (all preceding tokens joined by ', ', preserving 'City, State'
    on 3-token US records, or the single token on 1-token city-states).

    Returns:
        Tuple of Polars expressions for (city, country, latitude, longitude).
    """
    raw_city = _sanitize_unicode(
        pl.col("loc_parts").list.slice(0, pl.col("loc_parts").list.len() - 1).list.join(", ")
    )
    single_city = _sanitize_unicode(pl.col("loc_parts").list.first())
    country_str = _sanitize_unicode(pl.col("loc_parts").list.last())
    city_expr = (
        pl.when(pl.col("loc_parts").list.len() >= MULTI_PART_LOCATION_THRESHOLD)
        .then(raw_city)
        .otherwise(single_city)
        .cast(pl.Categorical)
        .alias("city")
    )
    return (
        city_expr,
        country_str.cast(pl.Categorical).alias("country"),
        pl.col("Latitude").alias("latitude"),
        pl.col("Longitude").alias("longitude"),
    )


def award_and_price_exprs() -> tuple[pl.Expr, pl.Expr, pl.Expr]:
    """Build expressions for ordinal price_tier, ordered award Enum, and green_star Boolean.

    Returns:
        Tuple of Polars expressions for (price_tier, award, green_star).
    """
    return (
        pl.col("Price").str.len_chars().cast(pl.UInt8).alias("price_tier"),
        pl.col("Award").alias("award"),
        pl.col("GreenStar").cast(pl.Boolean).alias("green_star"),
    )


def cuisine_expr() -> pl.Expr:
    """Build expression for casing-standardized culinary category.

    Returns:
        Polars expression producing the normalized cuisine Categorical column.
    """
    return (
        _sanitize_unicode(pl.col("Cuisine"))
        .replace(CUISINE_CASING_MAP)
        .cast(pl.Categorical)
        .alias("cuisine")
    )


def contact_presence_exprs() -> tuple[pl.Expr, pl.Expr]:
    """Build boolean expressions indicating presence of phone number and website URL.

    Returns:
        Tuple of Polars boolean expressions for (has_phone, has_website).
    """
    return (
        pl.col("PhoneNumber").is_not_null().alias("has_phone"),
        pl.col("WebsiteUrl").is_not_null().alias("has_website"),
    )


def facility_policy_exprs() -> tuple[pl.Expr, pl.Expr]:
    """Build expressions for mutually exclusive pet_policy and payment_restriction columns.

    Returns:
        Tuple of Polars expressions for (pet_policy, payment_restriction).
    """
    pet_expr = (
        pl.when(pl.col("tag_list").list.contains("Pets not allowed"))
        .then(pl.lit("Not Allowed"))
        .when(
            pl.col("tag_list").list.contains(
                "Pets allowed only in outdoor dining areas (patio/terrace)"
            )
        )
        .then(pl.lit("Outdoor Only"))
        .when(pl.col("tag_list").list.contains("Pets allowed everywhere"))
        .then(pl.lit("Allowed Everywhere"))
        .otherwise(pl.lit(None, dtype=pl.String))
        .cast(PET_POLICY_ENUM)
        .alias("pet_policy")
    )

    payment_expr = (
        pl.when(pl.col("tag_list").list.contains("Cash only"))
        .then(pl.lit("Cash Only"))
        .when(pl.col("tag_list").list.contains("Credit cards not accepted"))
        .then(pl.lit("No Credit Cards"))
        .when(pl.col("tag_list").list.contains("Foreign credit cards not accepted"))
        .then(pl.lit("No Foreign Credit Cards"))
        .when(pl.col("tag_list").list.contains("Cash only - lunch"))
        .then(pl.lit("Cash Only (Lunch)"))
        .otherwise(pl.lit(None, dtype=pl.String))
        .cast(pl.Categorical)
        .alias("payment_restriction")
    )
    return pet_expr, payment_expr


def facility_boolean_exprs() -> list[pl.Expr]:
    """Build boolean indicator expressions for the 14 independent multi-label amenities.

    Returns:
        List of 14 Polars boolean expressions prefixed with 'facility_'.
    """
    return [
        pl.col("tag_list").list.contains(raw_tag).alias(col_name)
        for raw_tag, col_name in INDEPENDENT_FACILITY_COLUMNS
    ]


def build_clean_lazyframe(csv_path: Path) -> pl.LazyFrame:
    """Construct the lazy transformation plan from the raw CSV to the 28-column schema.

    Args:
        csv_path: Verified path to the raw Michelin CSV file.

    Returns:
        Polars LazyFrame producing the normalized 28-column schema.
    """
    raw_lf = pl.scan_csv(
        csv_path,
        null_values=["", "none"],
        schema_overrides={
            "Award": AWARD_ENUM,
            "GreenStar": pl.UInt8,
            "Latitude": pl.Float64,
            "Longitude": pl.Float64,
        },
    )

    return raw_lf.with_columns(
        loc_parts=pl.col("Location").str.split(", "),
        tag_list=pl.when(pl.col("FacilitiesAndServices").is_null())
        .then(pl.lit([], dtype=pl.List(pl.String)))
        .otherwise(pl.col("FacilitiesAndServices").str.split(",")),
    ).select(
        *identity_exprs(),
        *geography_exprs(),
        *award_and_price_exprs(),
        cuisine_expr(),
        *contact_presence_exprs(),
        *facility_policy_exprs(),
        *facility_boolean_exprs(),
    )
