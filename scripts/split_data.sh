#!/bin/bash
INPUT_FILE="${1:-data/frasesPublico10000.txt}"
TRAIN_FILE="data/train.txt"
TEST_FILE="data/test.txt"
SHUFFLED_FILE="data/.shuffled_tmp.txt"
SEED=42

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' not found."
    exit 1
fi

awk -v seed="$SEED" 'BEGIN { srand(seed) } NF > 0 { printf "%.10f\t%s\n", rand(), $0 }' "$INPUT_FILE" \
    | sort -n \
    | cut -f2- > "$SHUFFLED_FILE"

TOTAL_LINES=$(wc -l < "$SHUFFLED_FILE")
TRAIN_LINES=$(( TOTAL_LINES * 80 / 100 ))
TEST_LINES=$(( TOTAL_LINES - TRAIN_LINES ))

head -n "$TRAIN_LINES" "$SHUFFLED_FILE" > "$TRAIN_FILE"
tail -n "$TEST_LINES" "$SHUFFLED_FILE" > "$TEST_FILE"
rm -f "$SHUFFLED_FILE"

echo "Total: $TOTAL_LINES | Train (80%): $TRAIN_LINES | Test (20%): $TEST_LINES"
