"""Filesystem paths and immutable upstream snapshot configuration constants.

Defines canonical local paths for the raw CSV and processed Parquet artifacts,
along with the pinned GitHub commit SHA and SHA-256 cryptographic digest.
"""

from pathlib import Path

# Project root directory resolved from src/data/config.py
PROJECT_ROOT: Path = Path(__file__).resolve().parent.parent.parent

# Local storage paths for raw CSV and processed Parquet artifacts
DATA_DIR: Path = PROJECT_ROOT / "data"
CSV_PATH: Path = DATA_DIR / "michelin_my_maps.csv"
PARQUET_PATH: Path = DATA_DIR / "michelin_clean.parquet"

# Pinned upstream commit metadata (2026-10-03 monthly release)
UPSTREAM_COMMIT_SHA: str = "eb73b9b13ebef3bbf071d6e0832c71c4ef6794ca"
UPSTREAM_COMMIT_DATE: str = "2026-10-03"
EXPECTED_SHA256: str = "49fb6861e40a008ae36d9f59a87e9f0672b92d831e3e4c77d9f4ceb856d56648"

# Expected dataset invariants for the pinned snapshot
EXPECTED_ROW_COUNT: int = 19_721
EXPECTED_COLUMN_COUNT: int = 28
EXPECTED_FACILITY_TAG_TOTAL: int = 54_252
MULTI_PART_LOCATION_THRESHOLD: int = 2

# Immutable raw GitHub URL pinned to the exact commit SHA
DATA_URL: str = (
    f"https://raw.githubusercontent.com/ngshiheng/michelin-my-maps/"
    f"{UPSTREAM_COMMIT_SHA}/data/michelin_my_maps.csv"
)
