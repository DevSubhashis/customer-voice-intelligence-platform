# AI-Powered Customer Voice Intelligence and Business Decision Platform

MSDS-MAJOR-CVI-001 | InsightRetail India | Final project evidence for student review

## Quick start (macOS, Linux or Windows)
1. Extract the ZIP and open a terminal in the extracted project directory.
2. Use Python 3.12 (tested on 3.12.16). Create an isolated environment:
   - macOS/Linux: `python3 -m venv .venv` then `source .venv/bin/activate`
   - Windows PowerShell: `py -3.12 -m venv .venv` then `.venv\Scripts\Activate.ps1`
3. Run `python -m pip install -r requirements.txt`.
4. Run `python run_pipeline.py`; this reconstructs all Activities 1–11 from the two original Excel workbooks in `data/raw/` and executes notebook code cells in isolated namespaces. It regenerates staging, processed data, SQLite, reports, charts and the dashboard. Back up your work before rerunning.
5. Run `python run_validation.py` to execute Activity 12. See `outputs/12_validation_checks.csv` and `validation/activity12_validation.log`.
6. Open `outputs/11_management_dashboard.html` in Chrome or Safari. Test channel/region selectors and Reset. Optionally run `node validate_dashboard.js` with Node installed to test rendering logic using a simulated DOM.
7. To study interactively, install JupyterLab with `python -m pip install jupyterlab`; run `jupyter lab` and execute notebooks in numerical order. The notebook assumes the project root or notebooks directory as its working directory.

## Structure
- `data/raw/`: supplied unmodified client and competitor Excel files; keep private.
- `data/staging/`, `data/processed/`: outputs of ingestion and preparation.
- `database/customer_intelligence.db`, `sql/`: SQLite warehouse and queries.
- `notebooks/`: 12 activity notebooks, including executed Activity 2.
- `outputs/`: activity-specific evidence (CSV, JSON, figures, HTML, trained model).
- `validation/`: fresh-run logs, archived original-versus-fresh comparison (84 CSVs), dashboard logic check.
- `requirements.txt`: versions of main dependencies used for this run. Platform-specific numerical differences may occur.
- `run_pipeline.py`, `run_validation.py`, `validate_dashboard.js`: reproducible entry points.
- `Student_Project_Workbook_Final.pdf`: consolidated workbook; complete identity and declaration truthfully before uploading.

## Model and KPI interpretation
Data: 2,400 feedback records, 1,114 customers. Segment model: K-means, k=2, silhouette 0.244 (weak separation); not a churn model. Sentiment: TF-IDF Logistic Regression, group-separated held-out test 478 records; F1 and negative recall 1.0 on supplied template data, but 4/8 on illustrative challenge. Template-focused NMF recovers eight explicit issue phrases; not independently validated semantic topics. Risk exposure INR 18.69 lakh is the sum of customer-level mean recorded revenue, not actual lost revenue. 305 risk candidates, 71 high-value subset, 44 repeat-purchase opportunities. No competitor observations, no dates or actual future churn; no causal evidence. Dashboard filter metrics are feedback level and customer risk remains fixed overall.

## Review before submission
The automated checks do not certify real-world generalisation, actual business improvements or independent student authorship. Read and understand each notebook, verify the dashboard appearance locally and check university rules on AI assistance. Fill student details only with verified information, complete declaration only if truthful, upload the required workbook on LMS, and complete the LMS MCQ assessment. Do not publish the client data or model artefacts publicly without permission. Load the joblib model only from this trusted package; it is not a production service.
