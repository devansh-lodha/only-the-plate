# Rebuilds everything from the pinned raw data. Run from the repository root.
#   make          the report, the slides, and the README images
#   make data     download the pinned CSV, check its SHA-256, and write the cleaned Parquet file
#   make report   render report/report.pdf
#   make slides   export the report's numbers and figures, then compile slides/slides.pdf
#   make images   render the slides shown in the README into assets/
#   make clean    remove the downloaded data and scratch files

# Slides shown in the README, by page number.
README_SLIDES := 1,5,17,20,24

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
	typst compile --format png --ppi 144 --pages $(README_SLIDES) slides/main.typ 'assets/slide-{0p}.png'
	typst compile --root . --ppi 200 assets/figure.typ assets/differences.png

clean:
	rm -rf data temp
