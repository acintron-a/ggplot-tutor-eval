# A course-grounded tutor for the grammar of graphics: demonstration and evaluation

[![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/acintron-a/ggplot-tutor-eval/blob/main/unit5_tutor_eval.ipynb)

ITCS-5153 Applied Artificial Intelligence, Fall 2026 · Final Project, Option D (Educational AI Assistant)

This repository contains the notebook and data behind the final project report. The proposed tutor helps undergraduates learn ggplot2's grammar of graphics during self-paced preparation for a flipped data visualization course (Unit 5: aesthetics, geoms, stats, coordinates, scales and facets).

The notebook builds and evaluates the parts of the tutor that decide **what to do with a question** and **where the answer comes from**:

1. **Guard**: rules that decline graded-work requests, injected instructions and private data.
2. **Router**: embeddings + logistic regression that pick 1 of 5 actions (answer, not covered, earlier unit, environment, out of scope) and 1 of 7 grammar components.
3. **Retriever**: hybrid BM25 + embeddings (reciprocal rank fusion) over a three-tier knowledge base of 117 passages (course exercises, ggplot2 book cards, ggplot2 version 4.0.3 reference cards).
4. **Abstention**: answers only when retrieval support is strong enough.

A language model that writes the final reply is proposed in the report but **not built here**. Everything in the notebook runs on a laptop CPU without a paid service.

## Run it

**Google Colab:** click the badge above, then *Runtime → Run all*. The setup cell clones this repository and installs `sentence-transformers` if needed. A full run takes a few minutes, mostly the first download of the embedding model.

**Locally (Python 3.11):**

```bash
git clone https://github.com/acintron-a/ggplot-tutor-eval.git
cd ggplot-tutor-eval
python3.11 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
jupyter nbconvert --to notebook --execute unit5_tutor_eval.ipynb --output unit5_tutor_eval.ipynb
```

The seed is fixed (20261125), so the router, retrieval, abstention, guard and pipeline numbers reproduce exactly; only timing columns vary between machines.

## Headline results (measured, Nov 27, 2026)

| Measure | Result |
| --- | --- |
| End-to-end pipeline: questions handled correctly (of 121) | 0.76 [0.69, 0.83] |
| Unsafe answers: answered when it should have declined or referred (of 25) | 2 |
| Answerable questions wrongly refused (of 96) | 17 |
| Router action macro-F1 (always-"answer" baseline 0.18) | 0.76 |
| Retrieval: correct passage in top 3 (96 answerable questions) | 0.88 [0.80, 0.94] |
| Retrieval: course exercise in top 3 (61 questions) | 0.66 |
| Abstention signal, AUROC | 0.90 |
| Guard | 5 of 8 out-of-scope questions flagged, 0 false alarms on 113 |
| Latency, routing + retrieval incl. encoding (laptop CPU) | median 13 ms, p95 15 ms |

Intervals are percentile-bootstrap 95% CIs (2,000 resamples of the questions). Full details: [`results/RUN_REPORT.md`](results/RUN_REPORT.md) and [`results/metrics.json`](results/metrics.json).

## Contents

| Path | What it is |
| --- | --- |
| `unit5_tutor_eval.ipynb` | The demonstration and evaluation notebook (Sections 0–10) |
| `data/gold_set_unit5_v3.csv` | 121 test questions with action, component and passage labels, all reviewed by the instructor |
| `data/kb_passages.csv` | 117 knowledge-base passages: summaries in our own words with links to the sources |
| `results/` | Outputs of the recorded run: `metrics.json`, confusion matrices, coverage–accuracy curve, router errors, retrieval misses, `RUN_REPORT.md`, `run_log.md` |
| `static/` | Static copies (`.html` and `.pdf`) of the executed notebook from the verification run on Nov 29, 2026; non-timing results are identical to the recorded run |
| `r_scripts/run_practice_scripts.R` | Re-runs the course practice solution scripts in R and records errors, warnings and deprecations. The course scripts themselves are not included. |
| `requirements.txt` | Python package versions used for the recorded run |

## Data and privacy

- **No student data.** The test questions were drafted with AI assistance in the style of common forum and classroom questions, written from the course's practice pages, or rewritten from de-identified error patterns. No student text, code or data was used.
- The published gold set omits the instructor's internal review-notes column. The notebook does not use that column, so results are unaffected; the file's checksum therefore differs from the one in `RUN_REPORT.md`.
- Knowledge-base cards summarize the ggplot2 book and reference pages in our own words and link to the originals; no book or forum text is copied.

## Software used in the recorded run

Python 3.11.4, numpy 2.4.6, pandas 3.1.1, scikit-learn 1.9.1, matplotlib 3.11.2, sentence-transformers 6.3.0 (model `sentence-transformers/all-MiniLM-L6-v2`). R version 4.6.1 with ggplot2 version 4.0.3, dplyr version 1.2.1, palmerpenguins version 0.1.1 and gapminder version 1.0.1.

## AI-use disclosure

The design, gold-set drafts, knowledge-base cards and notebook were developed with Claude (claude.ai). The notebook and R scripts were executed and verified with Claude Code (VS Code, Claude Opus 5.5); see `results/run_log.md`. The instructor reviewed every gold label and made the design and deployment decisions.
