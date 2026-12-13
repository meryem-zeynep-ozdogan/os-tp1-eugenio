# Operating Systems TP1 — Eugénio Abbreviation Generator

Automatic generation and evaluation of Portuguese abbreviation dictionaries for the **Eugénio** AAC system (IPBeja), implemented using standard Linux/Unix command-line tools (`bash`, `grep`, `sed`, `awk`, `sort`, `uniq`).

**Author:** Meryem Zeynep Özdoğan (Student No. 29021)
**Course:** Operating Systems (*Sistemas Operativos*), Instituto Politécnico de Beja — ESTIG

## Repository Structure
- `data/` — Original corpus (`frasesPublico10000.txt`, 8,657 non-empty sentences) and reproducible 80/20 split (`train.txt`, `test.txt`).
- `scripts/` — Executable Bash scripts for splitting, dictionary generation, and typing simulation.
- `results/` — Generated tab-separated dictionaries (`abbreviation<TAB>word`) and `simulation_summary.txt`.
- `report/` — Final English PDF report and defense presentation slides.

## How to Run
Run the pipeline from the repository root in a UTF-8 locale:

    ./scripts/split_data.sh data/frasesPublico10000.txt
    ./scripts/contraction.sh
    ./scripts/truncation.sh
    ./scripts/method3.sh
    ./scripts/simulate.sh

## Summary of Results (`data/test.txt` — 18,285 words / 114,195 chars)

| Approach | Dictionary Size | Substituted Words | Original Chars | Abbreviated Chars | Character Savings |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **1. Contraction** | 8,360 | 6,951 | 114,195 | 91,661 | **19.73%** |
| **2. Truncation** | 10,610 | 8,389 | 114,195 | 87,302 | **23.55%** |
| **3. Boundary-Preserving Hybrid** | 10,144 | 8,208 | 114,195 | 84,114 | **26.34%** |
