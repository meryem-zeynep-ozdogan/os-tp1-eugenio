#!/bin/bash
# Approach 3: Boundary-Preserving Hybrid Contraction (First + internal consonants + Last)
# Usage: ./scripts/method3.sh [train_file] [output_file]

TRAIN_FILE="${1:-data/train.txt}"
OUTPUT_FILE="${2:-results/abreviaturas_metodo3.txt}"

if [ ! -f "$TRAIN_FILE" ]; then
    echo "Error: Training file '$TRAIN_FILE' not found."
    exit 1
fi

mkdir -p "$(dirname "$OUTPUT_FILE")"

grep -oE '[[:alpha:]]+' "$TRAIN_FILE" \
    | sed 's/.*/\L&/' \
    | sort | uniq -c | sort -nr \
    | awk '{ print $2 }' \
    | sed 'h; y/áàâãéêíóôõúç/aaaaeeiooouc/; G; s/\n/\t/' \
    | awk -F'\t' '
        length($1) >= 4 {
            base = $1
            orig = $2
            n = length(base)
            first = substr(base, 1, 1)
            last = substr(base, n, 1)
            mid = substr(base, 2, n - 2)
            gsub(/[aeiou]/, "", mid)

            found = 0
            # Try first + k consonants from middle + last (k = 0, 1, 2...)
            for (k = 0; k <= length(mid); k++) {
                cand = first substr(mid, 1, k) last
                if (length(cand) < n && !(cand in used)) {
                    used[cand] = 1
                    print cand "\t" orig
                    found = 1
                    break
                }
            }
        }
    ' > "$OUTPUT_FILE"

COUNT=$(wc -l < "$OUTPUT_FILE")
echo "Approach 3 (Boundary-Preserving Hybrid) completed: $COUNT abbreviations generated -> $OUTPUT_FILE"
