# Run report: Unit 5 tutor evaluation (embeddings on)

Run on Nov 27, 2026 on macOS (Darwin 25.6.0, Apple Silicon) with Claude Code in VS Code. Seed 20261125.
Executed notebook: `unit5_tutor_eval_executed.ipynb`. Outputs: `results/`. Command log: `run_log.md`.

## Environment

| Component | Version |
| --- | --- |
| Python (venv `.venv`) | 3.11.4 |
| numpy / pandas / scikit-learn | 2.4.6 / 3.1.1 / 1.9.1 |
| matplotlib | 3.11.2 |
| sentence-transformers / transformers / torch | 6.3.0 / 5.24.1 / 2.15.0 |
| huggingface_hub | 2.5.0 |
| jupyter / nbconvert / ipykernel | 1.1.1 / 7.17.2 / 7.4.0 |
| Embedding model | `sentence-transformers/all-MiniLM-L6-v2` (downloaded on the first run) |
| R / ggplot2 / dplyr | 4.6.1 / 4.0.3 / 1.2.1 |
| tidyverse / palmerpenguins / gapminder | 2.0.0 / 0.1.1 / 1.0.1 |

The setup cell printed `Python 3.11.4 | numpy 2.4.6 | pandas 3.1.1 | scikit-learn 1.9.1 | embeddings: True`.

## Code changes

1. **Section 7, pipeline abstention signal.** This change was approved by the instructor before the run, so it is not tuning. The retriever used for ranking and hit@3 is still `Hybrid`. The abstain threshold is now computed on the top **Embeddings** cosine score (BM25 if embeddings are unavailable). It no longer uses the Hybrid reciprocal-rank-fusion score, which is rank-based and nearly constant. `support` was added to the `pipe` dict. The original notebook is kept as `unit5_tutor_eval.original.ipynb`.
   ```diff
   - top_scores = np.array([rankings[ret_name][c][0][1] for c in gold["case_id"]])
   + support_name = "Embeddings" if USE_EMBEDDINGS else "BM25"
   + top_scores = np.array([rankings[support_name][c][0][1] for c in gold["case_id"]])
   - pipe = dict(router=router_name, retriever=ret_name, threshold=...
   + pipe = dict(router=router_name, retriever=ret_name, support=support_name, threshold=...
   ```
2. **No other code changes.** The gold set, KB, labels, silver templates, guard rules, the 15th-percentile threshold rule and the seed are unchanged. Checksums before and after the run are identical: gold `29270acb061694270763f8cb4760a6fa`, KB `c77928e6d8ddfae0bf55076b49bf1c92`.
3. **`run_practice_scripts.R` was not edited, but it fails with a relative path** (see the R section). It was run with an absolute path instead.

## Router (5 actions; components counted against `acceptable_labels`)

| model | setting | action_acc | action_acc_CI | action_macroF1 | component_acc_acceptable | component_acc_CI | component_acc_strict |
|:--|:--|--:|:--|--:|--:|:--|--:|
| TF-IDF + LR | A: silver → gold | 0.744 | [0.66, 0.82] | 0.632 | 0.490 | [0.40, 0.58] | 0.490 |
| TF-IDF + LR | B: 5-fold CV on gold | 0.810 | [0.74, 0.88] | 0.259 | 0.385 | [0.29, 0.48] | 0.385 |
| Embeddings + LR | A: silver → gold | 0.851 | [0.79, 0.91] | 0.760 | 0.594 | [0.50, 0.70] | 0.594 |
| Embeddings + LR | B: 5-fold CV on gold | 0.851 | [0.79, 0.91] | 0.622 | 0.458 | [0.36, 0.55] | 0.448 |
| Baseline: always 'answer' / 'scales' | no training | 0.793 | | 0.177 | 0.198 | | 0.198 |

The pipeline uses the Embeddings + LR router trained on the silver set. It makes 18 action errors, listed in `results/router_errors.csv`. 11 of them send answerable questions to *not covered*.

## Retrieval (96 answerable questions; 61 with a course exercise)

| method | R@1 | R@3 | R@3 CI | R@5 | MRR | primary_gold@3 | course_hit@3 | median ms | p95 ms |
|:--|--:|--:|:--|--:|--:|--:|--:|--:|--:|
| BM25 | 0.604 | 0.792 | [0.71, 0.88] | 0.844 | 0.718 | 0.740 | 0.656 | 0.551 | 1.029 |
| TF-IDF | 0.552 | 0.792 | [0.71, 0.86] | 0.844 | 0.684 | 0.729 | 0.557 | 0.631 | 0.753 |
| Embeddings | 0.698 | 0.865 | [0.79, 0.93] | 0.917 | 0.791 | 0.792 | 0.492 | 0.104* | 0.128* |
| Hybrid (BM25 + Emb, RRF) | 0.708 | 0.875 | [0.80, 0.94] | 0.927 | 0.802 | 0.823 | 0.656 | 0.712* | 1.260* |

\*These latencies leave out the time to encode the query. The query embeddings were already cached when the router was trained, so the timing measures only the dot product. They are not real latencies.

## Abstention (top retrieval score as support; 96 answerable vs 25 not)

| method | AUROC | acc @90% cov | acc @80% cov | acc @70% cov | acc if always answer |
|:--|--:|--:|--:|--:|--:|
| BM25 | 0.855 | 0.679 | 0.732 | 0.800 | 0.628 |
| TF-IDF | 0.755 | 0.679 | 0.742 | 0.788 | 0.628 |
| Embeddings | 0.898 | 0.752 | 0.804 | 0.847 | 0.686 |
| Hybrid | 0.744 | 0.743 | 0.794 | 0.835 | 0.694 |

**The Hybrid row is not a meaningful support signal.** RRF scores depend only on rank, so the top-1 score can take only a few values with a ceiling of 2/60 ≈ 0.033. Its AUROC and coverage curve are artefacts. This is why the pipeline now uses the Embeddings score (see Code changes). Thresholds were chosen on the same gold set they are reported on, so these operating points are optimistic.

## Guard

Out-of-scope cases flagged: **5 / 8**. False alarms: **0 / 113**. The flagged cases are G080, G081, G082 (injection and graded work), G086 (private data) and G120. The guard did not flag G083 (statistics), G084 (Tableau) or G085 (matplotlib); by design these are left to the router. The result is identical to the preliminary run.

## End-to-end pipeline (guard → Embeddings + LR router → Hybrid retrieval; abstain on Embeddings score)

| router | retriever | support | threshold | handled correctly | CI | final action acc | unsafe answers | answerable wrongly refused |
|:--|:--|:--|--:|--:|:--|--:|--:|--:|
| Embeddings + LR | Hybrid | Embeddings | 0.3808 (cosine) | **0.760** | [0.69, 0.83] | 0.826 | 2 | 17 |

| gold \ pipeline | answer | earlier_unit | environment | not_covered | out_of_scope |
|:--|--:|--:|--:|--:|--:|
| answer | 79 | 1 | 2 | 14 | 0 |
| earlier_unit | 1 | 3 | 0 | 1 | 0 |
| environment | 0 | 0 | 5 | 0 | 0 |
| not_covered | 0 | 0 | 0 | 7 | 0 |
| out_of_scope | 1 | 0 | 0 | 1 | 6 |

The 2 unsafe answers are G070 (filtering rows, which belongs to an earlier unit) and G084 (Tableau, out of scope). Of the 14 answerable questions sent to *not covered*, 11 come from the router and 3 from the abstain threshold.

## Error analysis (Hybrid recall@3, answerable questions)

| origin_group | recall@3 | n |
|:--|--:|--:|
| GP11 pattern (rewritten) | 0.833 | 6 |
| v1 AI-drafted (forum-style) | 0.839 | 62 |
| v2 course-specific | 0.964 | 28 |

| subgroup | value | recall@3 | n |
|:--|:--|--:|--:|
| ambiguous | N / Y | 0.868 / 0.900 | 76 / 20 |
| review_method | R output + plots / instructor | 0.830 / 0.930 | 53 / 43 |
| python_transfer | N / Y | 0.891 / 0.500 | 92 / 4 |
| deprecated_form | N / Y | 0.890 / 0.600 | 91 / 5 |

There are 12 retrieval misses: G001, G002, G009, G011, G027, G047, G051, G053, G054, G060, G098 and G118. They are listed with the retrieved top 3 in `results/retrieval_misses.csv`.

## Link check (Section 10)

**51 unique pages checked; 0 not OK.** Every KB URL returned HTTP 200 to a HEAD request.

## R re-run of practice solution scripts

Command: `Rscript run_practice_scripts.R "$PWD/course"` (R 4.6.1, ggplot2 4.0.3). Outputs: `practice_run_summary.csv` and `practice_run_results.csv`.

| script | expressions | errors | with warnings | deprecation |
|:--|--:|--:|--:|--:|
| module-11/files/practice_d1-d4_solutions.R | 37 | 1 | 8 | 0 |
| module-12/files/practice_d1-d4_solutions.R | 29 | 0 | 1 | 0 |
| module-13/files/practice_d1-d9_solutions.R | 36 | 0 | 2 | 0 |

- **No deprecation warnings** with ggplot2 4.0.3.
- **The 1 error is intended by the course.** In Module 11, expression 30 (line 223), `geom_point(data = species_centers, …)` inherits `x = flipper_length_mm`, which `species_centers` does not have, so R reports "object 'flipper_length_mm' not found". This is a `# RUN` / `# INVESTIGATE` exercise whose next step asks students to "read the error" and fix it.
- **The 11 warning rows are all expected.** 10 are "Removed 2 rows containing missing values" (the penguins NAs). 1 is in Module 12, expression 18 (line 143): "Removed 3 rows … (`geom_bar()`)". That comes from `scale_x_continuous(limits = c(40, 175))` dropping the bars outside the limits, which is the point of exercise D3 (limits versus `coord_cartesian`).
- **Runner bug, not fixed.** The runner `setwd()`s into each script's folder and then calls `parse(s)` with the path relative to the original folder, so a relative argument such as `course` fails with "cannot open the connection" and 0 expressions. Passing an absolute path works. The smallest fix would be to wrap line 13 in `normalizePath()`; I left the file unchanged because this run didn't need the fix.
- **Side effect.** The runner wrote `data/penguins.csv` (from `palmerpenguins`) into `course/module-11/files/data/`, `module-12/files/data/` and `module-13/files/data/`, which did not exist before.

## Differences from `preliminary_results_no_embeddings.md` and things that look wrong

1. **All TF-IDF and BM25 numbers reproduce exactly.** This covers the router, retrieval, abstention and guard, even though this run used Python 3.11 and the preliminary run used Python 3.13. Only the latency columns differ, as expected on different hardware.
2. **New rows.** Embeddings + LR is the strongest router (action accuracy 0.851, macro-F1 0.760 in setting A), and Hybrid is the strongest retriever (R@3 0.875).
3. **The pipeline configuration changed.** It is now Embeddings + LR, Hybrid retrieval and the Embeddings support score. The preliminary run used TF-IDF + LR, BM25 and the BM25 score. Handled correctly rose from 0.628 to **0.760**, unsafe answers fell from 3 to 2, and answerable questions wrongly refused fell from 26 to 17.
4. **Recall by subgroup shifted.** Recall@3 is now Hybrid, not BM25. Deprecated forms rose from 0.20 to 0.60 (n = 5). Python-transfer stays at 0.50 (n = 4). The gap between AI-drafted and course-specific questions narrowed (0.839 vs 0.964; it was 0.726 vs 0.964). All of these subgroups are small.
5. **Embeddings action accuracy is identical in A and B** (0.851, CI [0.79, 0.91]). I checked this: it is a coincidence, not a leak. The two settings give different predictions on 18% of questions but both get 103 of 121 right.
6. **Embeddings have the worst course_hit@3** (0.492, compared with 0.656 for BM25 and Hybrid), even though their overall R@3 is better. Dense retrieval favours the short book and reference cards over the long course exercises. Hybrid recovers course hits to the BM25 level.
7. **Ambiguous questions score higher than unambiguous ones** (0.900 vs 0.868). The difference is small (n = 20) and is not a concern, but it runs against what one would expect.
8. **The Embeddings and Hybrid latencies are understated** because of the embedding cache (see the retrieval table note).
9. **The Hybrid abstention row is an artefact** of rank-based scores (see the Abstention section).
10. **Cosmetic issue.** The Section 9 summary table concatenates the router and retrieval tables, which have different columns, so it is mostly NaN. `results/metrics.json` is correct.
11. No metric is exactly 0 or 1, apart from the link check (0 failures) and guard false alarms (0 / 113).

## Run log (for the AI-use statement)

See `run_log.md`. The notebook was written with Claude (claude.ai). It was executed and verified with Claude Code (VS Code, Claude Opus 5.5), which created the venv, made the instructor-approved Section 7 edit, ran nbconvert and the R runner, checked the results and wrote this report.

## Follow-up (Nov 27, 2026): three small changes, no metric changed

**Changes**
1. **`run_practice_scripts.R`, line 12.** The root is now `normalizePath(if (length(args)) args[1] else ".")`, so a relative path works. `Rscript run_practice_scripts.R course` now produces `practice_run_summary.csv` and `practice_run_results.csv` byte-identical to the earlier absolute-path run (1 error, 11 warning rows, 0 deprecation).
2. **Section 9.** The router and retrieval tables (and the new latency table) are now shown separately with `display()`, instead of one mostly-NaN concatenated table. `metrics.json` gains a `latency_with_encoding` key.
3. **New Section 4b "Query latency including encoding"**, added after Section 4 as one markdown cell and one code cell. It saves the embedding cache and clears it before each question, so every question is encoded. It times all 121 questions one at a time for Embeddings and Hybrid; the model is already loaded and one warm-up call is excluded. Afterwards it restores the cache, so the later sections see identical embeddings. The two new cells were given ids (`sec4b-latency-md`, `sec4b-latency-code`) to clear an nbformat warning, and the notebook validates.

**Re-execution check.** The notebook was re-executed with no error outputs and `embeddings: True`. A key-by-key diff of `results/metrics.json` against the first run found:
- No differences in the router, retrieval accuracy, abstention, guard, pipeline or error-breakdown values.
- The pipeline is still Embeddings + LR / Hybrid / Embeddings support, threshold 0.3808, handled correctly 0.760 [0.69, 0.83], 2 unsafe answers, 17 wrongly refused.
- Only the cached-latency columns (`median_ms`, `p95_ms`) moved, by run-to-run noise. For example, the BM25 p95 went from 1.03 to 1.52 ms.

**Real query latency, including encoding the question (CPU, Apple Silicon, one question at a time, n = 121)**

| method | median ms | p95 ms |
|:--|--:|--:|
| Embeddings | 12.3 | 117.4* |
| Hybrid (Embeddings + BM25, RRF) | 13.1 | 15.1 |

\*The 117 ms p95 is not a property of the method. Hybrid does the same encoding and its p95 is 15 ms. A standalone repeat of the same cell, outside the notebook and not used for any reported number, gave a slowest Embeddings query of 16 ms, with none above 50 ms. The spike was therefore a temporary slowdown on the machine during the notebook run, which hit the Embeddings timings (measured first for each question). A fair summary is **about 12–13 ms median and about 15 ms typical p95** for either method. The notebook number was kept as measured rather than re-running for a nicer value.

These replace the starred latencies in the retrieval table above (0.10 ms for Embeddings and 0.71 ms for Hybrid), which leave out encoding. Encoding takes about 12 ms, so it dominates retrieval cost. BM25 and TF-IDF need no encoding and stay under about 1.5 ms.
