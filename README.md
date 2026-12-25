[README.txt](https://github.com/user-attachments/files/36850005/README.txt)
CENG 419 Natural Language Processing - Term Project
Title: Automated Extraction of Hydrogen Embrittlement Parameters in Natural Gas Pipelines Using a Rule-Based NLP Approach
Authors: Dilara Celik (230414027), Fatma Nehir Gokdemir (230419051)
Date: December 25, 2026

FOLDER STRUCTURE
- Development_150.csv      : 150-abstract development corpus
- Test_Set_50_Merged.xlsx  : 50-abstract blind test set (ground truth)
- Metallurgy_Dictionary.csv / PNGE_Dictionary.csv : Domain dictionaries
- *.m scripts              : Rule-based NER, unit tests, evaluation, and plotting scripts
- Results_Metallurgy/      : Generated CSV outputs for the Metallurgy module
- Results_PNGE/            : Generated CSV outputs for the PNGE module
- Evaluation_Metrics_50.csv: Overall and per-label evaluation metrics on the blind test set
- Report_Graphs/           : Analysis charts generated via graphs.m

HOW TO RUN (MATLAB R2025a + Text Analytics Toolbox)
1. Open this folder as the Current Folder in MATLAB.
2. Unit tests (optional): Run `demo_metallurgy.m` and `demo_pnge.m`.
3. Development set (150 abstracts): Run `run150_metallurgy.m` and `run150_pnge.m`.
4. Blind test evaluation (50 abstracts): Run `evaluate50.m`.
5. Generate figures: Run `graphs.m`.
