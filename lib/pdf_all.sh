#!/bin/bash
# From https://github.com/rreusser/gulp-latex/issues/2
set -eo pipefail

# Resolve src_dir exactly as Gulp does, even when invoked from another directory.
cd "$(dirname "${BASH_SOURCE[0]}")/.."
src_dir=$(node -p "require('./tasks/config').srcPath")
cd "$src_dir"

find -L . -type d -name node_modules -prune -o \
    -type f -iname '*.tex' ! -iname 'structure.tex' -print0 | {
    found=false
    while IFS= read -r -d '' tex_file; do
        found=true
        echo "pdflatex -interaction=nonstopmode $tex_file"
        (
            cd "${tex_file%/*}"
            pdflatex -interaction=nonstopmode "./${tex_file##*/}" </dev/null
        )
    done

    if ! "$found"; then
        echo "No tex files found!" >&2
        exit 1
    fi
}
