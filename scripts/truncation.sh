#!/bin/bash
# Approach 2: Truncation (shortest unique prefix)
# Usage: ./scripts/truncation.sh [train_file] [output_file]

TRAIN_FILE="${1:-data/train.txt}"
OUTPUT_FILE="${2:-results/abreviaturas_truncagem.txt}"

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
            for (k = 2; k < n; k++) {
                p = substr(base, 1, k)
                if (!(p in used)) {
                    used[p] = 1
                    print p "\t" orig
                    break
                }
            }
        }
    ' > "$OUTPUT_FILE"

COUNT=$(wc -l < "$OUTPUT_FILE")
echo "Approach 2 (Truncation) completed: $COUNT abbreviations generated -> $OUTPUT_FILE"
