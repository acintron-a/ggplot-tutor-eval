# Run log: Claude Code (VS Code, Claude Opus 5.5), Nov 27, 2026

All commands were run from `unit5_tutor_evaluation/`.

1. **Read-only inspection.** Read `HANDOFF_FOR_CLAUDE_CODE.md`, the notebook source, `run_practice_scripts.R` and `preliminary_results_no_embeddings.md`. Found the course scripts in `./course/`. Checked the installed Python and R versions.
2. **Checksums before the run.** `md5 gold_set_unit5_v3.csv kb_passages.csv` gave `29270acb…` and `c77928e6…`.
3. **Environment.**
   - `/opt/homebrew/bin/python3.11 -m venv .venv`
   - `.venv/bin/pip install pandas numpy scikit-learn matplotlib sentence-transformers jupyter nbconvert ipykernel`
   - `.venv/bin/pip freeze` to record the versions.
4. **Notebook edit (instructor-approved before the run).** Copied the original to `unit5_tutor_eval.original.ipynb`. A small Python script edited the Section 7 cell so that `support_name` and its `top_scores` drive the abstain threshold and `support` is recorded in `pipe`. The change was checked with `diff`.
5. **Execution.** `.venv/bin/jupyter nbconvert --to notebook --execute unit5_tutor_eval.ipynb --output unit5_tutor_eval_executed.ipynb --ExecutePreprocessor.timeout=1800 --ExecutePreprocessor.kernel_name=python3` took about 2 minutes 15 seconds, including the model download. The kernel was the venv's Python 3.11.4, and the setup cell printed `embeddings: True`.
6. **Verification.**
   - Scanned the executed notebook for error outputs and found none.
   - Re-ran notebook Sections 0–3 in a separate script to check why Embeddings A and B have the same accuracy: A and B agree on 81.8% of predictions, and each has 103 of 121 correct.
   - Read `results/router_errors.csv`.
7. **R re-run.**
   - `Rscript run_practice_scripts.R course` failed with "cannot open the connection" because of the runner's relative-path bug, and wrote empty outputs. It also created `course/module-1{1,2,3}/files/data/penguins.csv`.
   - `Rscript run_practice_scripts.R "$PWD/course"` succeeded and overwrote both CSVs.
   - Inspected the code around the one error and the 3-row `geom_bar` warning.
8. **Checksums after the run.** Identical to step 2.
9. **Reports.** Wrote `RUN_REPORT.md` and this log.

Nothing was uploaded or shared. The only network access was the Hugging Face model download, `pip` and the KB link check (HEAD requests to the passage URLs).

## Follow-up (same day)

10. **Saved copies** of `results/metrics.json`, the notebook and the R runner to the session scratch folder for comparison.
11. **R runner:** applied the `normalizePath()` fix to line 12 with `sed`. Re-ran `Rscript run_practice_scripts.R course` (relative path); `cmp` showed both CSVs identical to the absolute-path run.
12. **Notebook edits** with a Python script: in Section 9, replaced `pd.concat(...)` with separate `display()` calls and added `latency_with_encoding` to `metrics.json`; inserted Section 4b (one markdown cell and one code cell) after Section 4. Later added ids to the two new cells and validated the notebook with `nbformat.validate`.
13. **Re-executed** with the same nbconvert command. There were no error outputs. A key-by-key diff of `metrics.json` showed only latency changes and the added key.
14. **Re-ran Sections 0–4b** in a standalone script (not saved) to check the Embeddings p95 outlier: the slowest query took 16 ms, and none were above 50 ms.
15. **Appended** the "Follow-up" section to `RUN_REPORT.md`.
