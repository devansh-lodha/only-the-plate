"""Polars schema contract, ordered Enum definitions, and closed-vocabulary mappings.

Defines the 28-column target schema and the closed 21-tag facility mappings
used during preprocessing and post-transformation validation.
"""

import polars as pl

# Ordered Polars Enum definitions for ordinal categorical columns
AWARD_ENUM: pl.Enum = pl.Enum(
    ["Selected Restaurants", "Bib Gourmand", "1 Star", "2 Stars", "3 Stars"]
)
PET_POLICY_ENUM: pl.Enum = pl.Enum(["Not Allowed", "Outdoor Only", "Allowed Everywhere"])

# Casing normalization for the 5 lowercase second-word Cuisine labels in the raw CSV
CUISINE_CASING_MAP: dict[str, str] = {
    "Thai contemporary": "Thai Contemporary",
    "Taiwanese contemporary": "Taiwanese Contemporary",
    "Farm to table": "Farm to Table",
    "Country cooking": "Country Cooking",
    "Small eats": "Small Eats",
}

# Mapping of the 14 independent multi-label amenity tags to snake_case boolean column names
INDEPENDENT_FACILITY_COLUMNS: tuple[tuple[str, str], ...] = (
    ("Air conditioning", "facility_air_conditioning"),
    ("Terrace", "facility_terrace"),
    ("Car park", "facility_car_park"),
    ("Wheelchair access", "facility_wheelchair_access"),
    ("Interesting wine list", "facility_interesting_wine_list"),
    ("Counter dining", "facility_counter_dining"),
    ("Great view", "facility_great_view"),
    ("Garden or park", "facility_garden_or_park"),
    ("Valet parking", "facility_valet_parking"),
    ("Brunch", "facility_brunch"),
    ("Notable sake list", "facility_notable_sake_list"),
    ("No alcohol served", "facility_no_alcohol_served"),
    ("Shoes must be removed", "facility_shoes_must_be_removed"),
    ("Bring your own bottle", "facility_bring_your_own_bottle"),
)

# Columns permitted to contain null values in the normalized schema
NULLABLE_COLUMNS: frozenset[str] = frozenset({"price_tier", "pet_policy", "payment_restriction"})

# Exact 28-column Polars Schema contract in canonical column order
EXPECTED_SCHEMA: pl.Schema = pl.Schema(
    {
        "id": pl.String(),
        "name": pl.String(),
        "city": pl.Categorical(),
        "country": pl.Categorical(),
        "latitude": pl.Float64(),
        "longitude": pl.Float64(),
        "price_tier": pl.UInt8(),
        "award": AWARD_ENUM,
        "green_star": pl.Boolean(),
        "cuisine": pl.Categorical(),
        "has_phone": pl.Boolean(),
        "has_website": pl.Boolean(),
        "pet_policy": PET_POLICY_ENUM,
        "payment_restriction": pl.Categorical(),
        **{col_name: pl.Boolean() for _, col_name in INDEPENDENT_FACILITY_COLUMNS},
    }
)
