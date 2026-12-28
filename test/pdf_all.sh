#!/bin/bash
set -eu

cd "$(dirname "${BASH_SOURCE[0]}")/.."
project=$(mktemp -d)
trap 'rm -rf "$project"' EXIT
mkdir -p "$project/lib" "$project/tasks" "$project/src" "$project/my docs"
cp lib/pdf_all.sh "$project/lib/"
cp tasks/config.js "$project/tasks/"
cp config.example.json "$project/config.json"

printf '%s\n' '\documentclass{article}\begin{document}CV\end{document}' > "$project/src/cv.tex"
cp "$project/src/cv.tex" "$project/my docs/my cv.tex"

# Run from outside the project, as well as from the project root.
bash "$project/lib/pdf_all.sh" > /dev/null
test -s "$project/src/cv.pdf"
test ! -e "$project/my docs/my cv.pdf"

cd "$project"
sed 's/"src"/"my docs"/' config.json > custom.json
mv custom.json config.json
printf '%s\n' '\invalid' > src/decoy.tex
bash lib/pdf_all.sh > /dev/null
test -s "my docs/my cv.pdf"
test ! -e src/decoy.log

# A missing source directory must not fall back to the current directory.
mv "my docs" elsewhere
if bash lib/pdf_all.sh > /dev/null 2>&1; then
    echo "Expected compilation to fail without the configured source directory" >&2
    exit 1
fi
