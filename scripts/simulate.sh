#!/bin/bash
# Simulates typing test.txt with all three abbreviation dictionaries
# Usage: ./scripts/simulate.sh [test_file]

TEST_FILE="${1:-data/test.txt}"
SUMMARY_FILE="results/simulation_summary.txt"

if [ ! -f "$TEST_FILE" ]; then
    echo "Error: Test file '$TEST_FILE' not found."
    exit 1
fi

ORIG_CHARS=$(wc -m < "$TEST_FILE")
TOTAL_WORDS=$(grep -oE '[[:alpha:]]+' "$TEST_FILE" | wc -l)

evaluate_dict() {
    local NAME="$1"
    local DICT_FILE="$2"
    local ORIG_TMP="results/.orig_matched.tmp"
    local ABBR_TMP="results/.abbr_matched.tmp"

    if [ ! -f "$DICT_FILE" ]; then
        echo "Error: Dictionary '$DICT_FILE' not found."
        return 1
    fi

    # Extract test words, match against dictionary, and save matched pairs
    grep -oE '[[:alpha:]]+' "$TEST_FILE" \
        | sed 's/.*/\L&/' \
        | awk -F'\t' -v orig_out="$ORIG_TMP" -v abbr_out="$ABBR_TMP" '
            NR == FNR { dict[$2] = $1; next }
            ($1 in dict) {
                print $1 > orig_out
                print dict[$1] > abbr_out
            }
        ' "$DICT_FILE" -

    local SUBSTITUTED=$(wc -l < "$ORIG_TMP")
    local ORIG_MATCH_CHARS=$(wc -m < "$ORIG_TMP")
    local ABBR_MATCH_CHARS=$(wc -m < "$ABBR_TMP")
    local CHARS_SAVED=$(( ORIG_MATCH_CHARS - ABBR_MATCH_CHARS ))
    local ABBR_CHARS=$(( ORIG_CHARS - CHARS_SAVED ))
    local SAVINGS_PCT=$(awk -v o="$ORIG_CHARS" -v a="$ABBR_CHARS" 'BEGIN { printf "%.2f", ((o - a) / o) * 100 }')
    local DICT_SIZE=$(wc -l < "$DICT_FILE")

    rm -f "$ORIG_TMP" "$ABBR_TMP"

    printf "%-25s | %8d | %11d | %10d | %10d | %7s%%\n" \
        "$NAME" "$DICT_SIZE" "$SUBSTITUTED" "$ORIG_CHARS" "$ABBR_CHARS" "$SAVINGS_PCT"
}

{
    echo "=== Simulation Results on $TEST_FILE ==="
    echo "Total words in test set : $TOTAL_WORDS"
    echo "Original characters     : $ORIG_CHARS"
    echo ""
    printf "%-25s | %8s | %11s | %10s | %10s | %8s\n" \
        "Approach" "DictSize" "Substituted" "OrigChars" "AbbrChars" "Savings"
    echo "--------------------------+----------+-------------+------------+------------+---------"
    evaluate_dict "1. Contraction" "results/abreviaturas_contracao.txt"
    evaluate_dict "2. Truncation" "results/abreviaturas_truncagem.txt"
    evaluate_dict "3. Hybrid (Method 3)" "results/abreviaturas_metodo3.txt"
} | tee "$SUMMARY_FILE"
