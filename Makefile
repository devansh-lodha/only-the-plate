# Rebuilds everything from the pinned raw data. Run from the repository root.
#   make          the report, the slides, and the README images
#   make data     download the pinned CSV, check its SHA-256, and write the cleaned Parquet file
#   make report   render report/report.pdf
#   make slides   export the report's numbers and figures, then compile slides/slides.pdf
#   make images   draw the README's images and the social preview into assets/
#   make clean    remove the downloaded data and scratch files

# The README's images, each drawn by assets/readme.typ under this name.
IMAGES := banner raw-gaps price-tiers differences price-bias model clustering pipeline

.PHONY: all data report slides images clean

all: report slides images

data:
	uv run python -c "from src.data import build_clean_dataset; build_clean_dataset()"

report: data
	Rscript -e 'rmarkdown::render("report/report.Rmd", quiet = TRUE)'

slides: data
	Rscript slides/export.R
	rm -rf temp
	typst compile slides/main.typ slides/slides.pdf

images: slides
	for name in $(IMAGES); do \
		typst compile --root . --ppi 144 --input name=$$name assets/readme.typ assets/$$name.png || exit 1; \
	done
	typst compile --root . --ppi 72 --input name=social-preview assets/readme.typ assets/social-preview.png

clean:
	rm -rf data temp
