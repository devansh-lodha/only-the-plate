"""Public API for dataset configuration, ingestion, schema contracts, and loading."""

from src.data.config import (
    CSV_PATH,
    DATA_DIR,
    DATA_URL,
    EXPECTED_COLUMN_COUNT,
    EXPECTED_FACILITY_TAG_TOTAL,
    EXPECTED_ROW_COUNT,
    EXPECTED_SHA256,
    MULTI_PART_LOCATION_THRESHOLD,
    PARQUET_PATH,
    PROJECT_ROOT,
    UPSTREAM_COMMIT_DATE,
    UPSTREAM_COMMIT_SHA,
)
from src.data.ingest import compute_sha256, fetch_dataset, get_raw_data
from src.data.pipeline import build_clean_dataset, get_data
from src.data.schema import (
    AWARD_ENUM,
    CUISINE_CASING_MAP,
    EXPECTED_SCHEMA,
    INDEPENDENT_FACILITY_COLUMNS,
    NULLABLE_COLUMNS,
    PET_POLICY_ENUM,
)
from src.data.transforms import build_clean_lazyframe
from src.data.validation import validate_clean_dataframe

__all__ = [
    "AWARD_ENUM",
    "CSV_PATH",
    "CUISINE_CASING_MAP",
    "DATA_DIR",
    "DATA_URL",
    "EXPECTED_COLUMN_COUNT",
    "EXPECTED_FACILITY_TAG_TOTAL",
    "EXPECTED_ROW_COUNT",
    "EXPECTED_SCHEMA",
    "EXPECTED_SHA256",
    "INDEPENDENT_FACILITY_COLUMNS",
    "MULTI_PART_LOCATION_THRESHOLD",
    "NULLABLE_COLUMNS",
    "PARQUET_PATH",
    "PET_POLICY_ENUM",
    "PROJECT_ROOT",
    "UPSTREAM_COMMIT_DATE",
    "UPSTREAM_COMMIT_SHA",
    "build_clean_dataset",
    "build_clean_lazyframe",
    "compute_sha256",
    "fetch_dataset",
    "get_data",
    "get_raw_data",
    "validate_clean_dataframe",
]
