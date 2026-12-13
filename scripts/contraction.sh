#!/bin/bash
# Approach 1: Contraction (removing vowels)
# Usage: ./scripts/contracao.sh [train_file] [output_file]

TRAIN_FILE="${1:-data/train.txt}"
OUTPUT_FILE="${2:-results/abreviaturas_contracao.txt}"

if [ ! -f "$TRAIN_FILE" ]; then
    echo "Error: Training file '$TRAIN_FILE' not found."
    exit 1
fi

mkdir -p "$(dirname "$OUTPUT_FILE")"

# 1. Extract words, lowercase, count frequency (most frequent first)
# 2. Keep words with at least 4 characters
# 3. Generate contraction (remove Portuguese vowels) -> format: abbr<TAB>word
# 4. Keep unique abbreviations (most frequent word wins collisions) and ensure abbr is shorter than word
grep -oE '[[:alpha:]]+' "$TRAIN_FILE" \
    | sed 's/.*/\L&/' \
    | sort | uniq -c | sort -nr \
    | awk '{ print $2 }' \
    | sed -E 'h; s/[aeiouáàâãéêíóôõú]//g; G; s/\n/\t/' \
    | awk -F'\t' 'length($2) >= 4 && length($1) >= 2 && length($1) < length($2) && !seen[$1]++ { print $1 "\t" $2 }' \
    > "$OUTPUT_FILE"

COUNT=$(wc -l < "$OUTPUT_FILE")
echo "Approach 1 (Contração) completed: $COUNT abbreviations generated -> $OUTPUT_FILE"
