# XAI-Sentinel: Agent Master Plan (start to end)

> **How this file is organised**
> - **Part A:** status, rules, milestones M0 to M15 and tests. The agent works from this.
> - **Part B:** full analysis and design detail. Read the matching section before each milestone.
> - **Part C:** dataset reference from the context pack (paths, columns, labels, traps).
>
> If parts disagree: Part A, then Part B, then Part C. Section numbers restart in each part.

# Part A: Execution plan

Status as of 2026-12-31, based only on the context pack. Repo root: `D:\projects\xai-sentinel\`

### 0. How the agent must use this file

**Status marks**

| Mark | Meaning |
|---|---|
| `[x]` | Done (present in the context pack) |
| `[~]` | Partly done |
| `[ ]` | To do |
| `[!]` | Problem to fix before depending on it |

**Working rules**

1. First inspect the real repository. The pack held no source code, but your disk may differ. Correct the marks to match what exists.
2. Do milestones in order. Do not pass a failing gate.
3. Change `[ ]` to `[x]` only after the code exists and its test passes. Note the commit, command and result in `PROJECT_STATUS.md`.
4. Never invent metrics, labels or dataset access. Never copy the base paper's numbers as project results.
5. Say "suspicious candidate", not "zero-day". A graph edge is not causation. SHAP is not a causal explanation.
6. No automatic blocking, no offensive traffic, no scanning of external networks.
7. **Ask the owner first** before deleting or moving any file, downloading large data, or changing scope.
8. Never open or run any `.exe` under `data/raw/04_CTU-13/`. It contains live malware.
9. Where this file disagrees with older docs in `docs/`, follow this file for the items in section 3 and tell the owner.

**After each milestone report:** files changed, commands run, test results, real metrics, limitations, next step.

### 1. Project in brief

Explainable intrusion detection on network flows, in two levels.

- **Level 1 (priority):** preprocessing, XGBoost, benign-trained Isolation Forest, K-Means distance, decision fusion, SHAP.
- **Level 2 (only after Level 1 is measured):** Autoencoder, Shared Evidence Vector, HDBSCAN families, temporal incident graph, risk score, drift monitoring, analyst feedback.
- **Future, not required:** federated learning, graph neural networks, production real-time use.

Base paper: Sendil Vadivu et al., ICNDIA 2026, DOI 10.1109/ICNDIA68971.2026.11794246. It uses CIC-MalMem-2022 memory features. This project adapts the method to network flows. The paper's hybrid row (P 0.9999, R 0.9207) implies F1 0.9587, not the reported 0.9569.

**Main claim to test:** explanation-derived evidence groups and correlates suspicious flows better than raw features.

### 2. Already done

- [x] Project description (`docs/01_Project_Description.txt`)
- [x] Research documentation (`docs/02_Full_Research_Documentation.md`)
- [x] Agent brief (`docs/03_AI_Agent_Instructions/`)
- [x] Base paper reading notes and retrieval note
- [x] Architecture diagram (Mermaid) and explanation
- [x] Dataset catalog and `DATASET_CARD.md`
- [x] `configs/datasets.yaml`
- [x] Download scripts (`scripts/dataset_download/`)
- [x] Dataset profiles (`reports/dataset_profiles.json`)
- [x] `README.md`, `.gitignore`
- [~] Dataset download: the log lists 23 folders, about 109.6 GB. Files were not checked for integrity.
- [~] Milestone 0: audit documents exist. Environment, checksums and a test preprocessing run do not.
- [ ] Source code, tests, lockfile, trained models, results, `PROJECT_STATUS.md` (none in the pack)

### 3. Problems to fix

- [!] **P1 Fusion routing.** The diagram sends only unknown or uncertain flows to anomaly detectors. Send every flow that is not a confirmed known attack, including confident BENIGN.
- [!] **P2 No IPs or time** in CICIDS2017 `MachineLearningCVE`. Level 2 needs another source: full CICFlowMeter files with IPs and time, or a second core model trained on CIDDS.
- [!] **P3 CIDDS `attackID`** identifies one executed attack, not a multi-stage incident. Build scenario labels from the attack logs.
- [!] **P4 CICIDS2017 errors.** Published flow-construction and labelling faults. Use a corrected release (see https://www.github.com/GintsEngelen/CNS2022_Code). Its columns and labels may differ, so inspect before reusing the adapter.
- [!] **P5 `GeneratedLabelledFlows.zip`** is logged as 5.83 MB, which looks too small. Verify.
- [!] **P6 CIDDS-001 split.** Internal weeks 3 and 4 have no attacks. Do not use them as the attack test set.
- [!] **P7 UNSW-NB15** `train.csv` and `test.csv` are swapped. Parquets hold 2,280,090 rows but the config says 2.54M; check overlap before combining.
- [!] **P8 Download scripts** write to `D:\projects\cyber-datasets`, not the repo. One URL uses `huggingface.org` instead of `huggingface.co`.
- [!] **P9 Evidence vector** mixes unlike scales and high dimensions. Use grouped, standardised features (M8).
- [!] **P10 Minor:** CIC-DDoS2019 has 12 classes, not 15. CIDDS `class` is a role, not an attack type. BoT-IoT has only 477 normal rows.

### 4. Data to use

| Purpose | Dataset | Status |
|---|---|---|
| Unit tests | synthetic fixture, then `18_NSL-KDD` | [ ] fixture |
| Core models | `01_CICIDS2017` (2,830,743 rows, 15 labels) | [~] original only |
| Transfer test | `03_CSE-CIC-IDS2018` | [x] downloaded |
| Incident graph | `09_CIDDS-001` | [x] downloaded |
| Drift | `11_HIKARI-2021` (2021 and 2022) | [x] downloaded |

Ignore the other datasets until Level 1 is finished.

### 5. Flow

```text
flows -> adapter -> clean -> split -> train-only preprocessing -> XGBoost
  attack and p >= tau ------------------------> KNOWN_ATTACK
  otherwise -> IF + KMeans (+AE) -> fusion -> LIKELY_BENIGN | SUSPICIOUS_CANDIDATE | REVIEW_REQUIRED
non-benign -> SHAP -> evidence vector -> HDBSCAN + incident graph -> risk -> dashboard
analyst label -> validate -> queue -> candidate model -> human approval -> registry
drift monitor -> features, scores, class mix, cluster sizes
```

### 6. Repository layout

```text
configs/  datasets.yaml model.yaml thresholds.yaml risk.yaml
src/xai_sentinel/
  data/       adapters/{base,cicids2017,cse2018,cidds}.py clean.py split.py
  features/   schema.py pipeline.py
  core/       xgb.py iforest.py kmeans.py fusion.py shap_explain.py
  advanced/   autoencoder.py evidence.py discovery.py graph.py progression.py risk.py drift.py feedback.py
  evaluation/ metrics.py lofo.py ablation.py report.py
  api/        main.py schemas.py
  dashboard/  app.py
  utils/      config.py seeds.py registry.py logging.py
tests/        unit/ integration/ fixtures/
artifacts/  reports/  data/{raw,processed}/
PROJECT_STATUS.md
```

### 7. Milestones, start to end

#### M0 Setup and audit `[~]`
- [x] Dataset card and catalog
- [ ] `git init`, Python 3.11 venv
- [ ] Install: pandas pyarrow numpy scikit-learn xgboost shap hdbscan networkx torch fastapi uvicorn streamlit pydantic pyyaml joblib pytest ruff mypy
- [ ] `requirements.lock`, package skeleton, `PROJECT_STATUS.md`
- [ ] `data/CHECKSUMS.sha256`; check P4, P5, P8
- [ ] Ask owner about quarantining CTU-13 executables

**Gate:** `pytest` runs; owner can say what one row represents.

#### M1 Preprocessing `[ ]`
- [ ] Adapter base class: load, validate schema, canonical names, label map
- [ ] CICIDS2017 adapter: strip header spaces, drop `Fwd Header Length.1`, fix `Web Attack` characters, inf to NaN, drop duplicates, report same-feature/different-label rows
- [ ] Split 60% train, 10% calibration, 10% threshold, 20% test (stratified, after dedupe); save ids
- [ ] Median imputer and robust scaler fitted on train only; `log1p` on heavy-tailed columns for K-Means and AE
- [ ] Every experiment runs with and without `Destination Port`
- [ ] Synthetic fixture

```python
def load_cicids(path):
    frames = []
    for f in sorted(glob.glob(f"{path}/*.csv")):
        d = pd.read_csv(f, encoding="utf-8", encoding_errors="replace", low_memory=False)
        d.columns = d.columns.str.strip()
        d["source_file"] = f
        frames.append(d)
    df = pd.concat(frames, ignore_index=True)
    df = df.drop(columns=["Fwd Header Length.1"], errors="ignore")
    df["Label"] = df["Label"].str.replace("\ufffd", "-", regex=False).str.strip()
    num = df.columns.difference(["Label", "source_file"])
    df[num] = df[num].replace([np.inf, -np.inf], np.nan)
    return df.drop_duplicates(subset=[*num, "Label"]).reset_index(drop=True)
```

**Gate:** deterministic output; T01 to T06 pass.

#### M2 XGBoost `[ ]`
- [ ] Start: `tree_method=hist`, depth 8, learning rate 0.1, up to 600 rounds, early stopping, subsample and column sample 0.8
- [ ] Capped class weights; calibrate on the calibration split
- [ ] Baselines: logistic regression, Random Forest
- [ ] Save model, class map, feature order, version
- [ ] Report macro-F1, per-class with row counts, PR-AUC, MCC, confusion matrix, false-positive rate

**Gate:** same seed gives same metrics; T07 passes.

#### M3 Isolation Forest and K-Means `[ ]`
- [ ] Fit on benign train only
- [ ] Turn scores into benign percentiles (higher = more anomalous)
- [ ] K sweep 3, 5, 10, 20, 50; per-cluster distance thresholds
- [ ] K=5 and 90th percentile are paper references only (90th percentile alone flags about 10% of benign)

**Gate:** false-positive rate and recall reported; T08 passes.

#### M4 Fusion `[ ]`

```python
def fuse(p, classes, a_if, a_km, t, a_ae=None):
    i = p.argmax(); label, conf = classes[i], p[i]
    if label != "BENIGN" and conf >= t.tau_attack[label]:
        return "KNOWN_ATTACK", ["XGB_CONFIDENT"]
    fired = [n for n, s in (("IF", a_if), ("KM", a_km), ("AE", a_ae))
             if s is not None and s >= t.anomaly[n]]
    if len(fired) >= 2 or a_if >= t.extreme:
        return "SUSPICIOUS_CANDIDATE", fired
    if fired or label != "BENIGN" or conf < t.tau_benign:
        return "REVIEW_REQUIRED", fired
    return "LIKELY_BENIGN", []
```

- [ ] Set thresholds on benign validation data for the combined decision (at 1% FPR, 2.27M benign flows give about 22,700 alerts)
- [ ] Compare with a logistic-regression stacker

**Gate:** truth-table tests T09, T10; comparison with each single model.

#### M5 SHAP `[ ]`
- [ ] TreeExplainer, correct class index, local and global views
- [ ] State that it explains the uncalibrated model output
- [ ] For flows predicted BENIGN but anomalous, also show top deviating features

**Gate:** T11, T12.

#### M6 Unseen-family evaluation and ablation `[ ]`
- [ ] Remove one family (and separately one whole group, such as all DoS) from training and thresholds
- [ ] Refit all supervised parts each run; anomaly models see benign train only
- [ ] Report recall, benign false-positive rate and row counts; rare classes as counts
- [ ] Ablation: XGB, +IF, +IF+KM
- [ ] Transfer: train 2017, test 2018 with a column rename map

**Gate:** one command writes JSON results; T13. **Level 1 complete here.**

#### M7 Autoencoder `[ ]`
- [ ] Benign-only, for example input-48-24-12-24-48-input, early stopping
- [ ] Total and per-group error

**Gate:** keep only if held-out recall improves at the same false-alarm rate over 3 seeds. Record the decision.

#### M8 Shared Evidence Vector `[ ]`
- [ ] About 25 dimensions: benign probability, top attack probability, entropy, margin; SHAP sums by group (size, timing, rate, flags, window, port); IF, KM, AE percentiles; agreement; AE error by group
- [ ] Standardise on benign, weight blocks equally, version the schema
- [ ] Keep IPs, ports and timestamps outside the vector

```json
{"event_id":"uuid","ts":null,"model_version":"core-1.0.0","state":"SUSPICIOUS_CANDIDATE",
 "reasons":["IF","KM"],"probs":{},"anomaly":{"if":0.99,"km":0.97,"ae":null},
 "shap_top":[["Flow IAT Mean",0.41]],"evidence_v":"1.0"}
```

**Gate:** schema validation tests.

#### M9 HDBSCAN families `[ ]`
- [ ] Suspicious and review events only; `min_cluster_size` 15/30/100, `min_samples` 5/15
- [ ] Compare four inputs: raw features, AE latent, SHAP only, full evidence
- [ ] No automatic attack names; analyst labels clusters

**Gate:** ARI, NMI, noise share, stability; T14.

#### M10 Incident graph `[ ]`
- [ ] Resolve P2 and P3 first
- [ ] Aggregate flows into alerts (same source, destination, state, 60 s)
- [ ] Edges: `SAME_ENTITY` (10 min, cap hubs), `TEMPORAL_NEAR` (60 s, never alone), `EVIDENCE_SIMILAR` (cosine 0.9, 1 h, top-k), `RULE_SEQUENCE` (scan then brute force, 30 min)
- [ ] Every edge: type, score, rule id, reason, time difference
- [ ] CIDDS rows: parse `Bytes` values like `2.1 M`; exclude `suspicious` and `unknown` from benign; do not give IPs to the classifier
- [ ] Baseline: group by source IP and time window

**Gate:** T15 to T17; report honestly whether the graph beats the baseline.

#### M11 Progression and risk `[ ]`
- [ ] Rule-based sequences with supporting events
- [ ] Risk 0-100: confidence .25, anomaly .20, novelty .15, graph .20, related alerts .10, explanation stability .10; skip missing factors and renormalise
- [ ] Sensitivity check on weights

**Gate:** T18.

#### M12 Drift `[ ]`
- [ ] PSI and KS on features and scores (PSI above 0.2 opens a review), cluster noise share, state mix
- [ ] Synthetic shift, then HIKARI 2021 to 2022

**Gate:** T19; delay and false alarms reported.

#### M13 Feedback and registry `[ ]`
- [ ] Labels: malicious, benign, unresolved, with analyst, reason, model version
- [ ] Second check, queue, candidate training, comparison, human approval, rollback

**Gate:** T20.

#### M14 API and dashboard `[ ]`
- [ ] `GET /health`, `POST /predict`, `GET /events/{id}/explanation`, `GET /families`, `GET /incidents/{id}`, `GET /drift`, `POST /feedback` (authenticated)
- [ ] Streamlit: overview, investigation, families, graph, drift, models and feedback
- [ ] SQLite event store; load only hash-checked models you produced

**Gate:** T21 to T24; demo runs on real inference, not mock data.

#### M15 Final report `[ ]`
- [ ] Results from measured runs only, with seeds and spread
- [ ] Updated architecture diagram and limitations
- [ ] Literature review before any novelty claim
- [ ] Add the original IEEE PDF if the owner supplies it
- [ ] Setup guide, demo script, slides

### 8. Tests

| ID | Test | Expected | Done |
|---|---|---|---|
| T01 | spaced headers, duplicate column | canonical names | [ ] |
| T02 | inf and NaN | imputed from train only | [ ] |
| T03 | unknown label or missing feature | clear error | [ ] |
| T04 | same row hash across splits | fails | [ ] |
| T05 | preprocessor fitted on non-train | fails | [ ] |
| T06 | shuffled columns | same predictions | [ ] |
| T07 | save and load | class order unchanged | [ ] |
| T08 | planted outlier | higher anomaly score | [ ] |
| T09 | confident BENIGN, two detectors fire | suspicious | [ ] |
| T10 | exact threshold, AE missing | as documented | [ ] |
| T11 | SHAP sum plus base | equals model margin | [ ] |
| T12 | tiny noise | top-5 mostly stable | [ ] |
| T13 | held-out family leaks | fails | [ ] |
| T14 | blobs plus noise | found, noise = -1 | [ ] |
| T15 | duplicate, out-of-order events | same graph | [ ] |
| T16 | hub with 10,000 links | cap holds | [ ] |
| T17 | every edge | has type, score, rule, reason | [ ] |
| T18 | missing risk factors | stays 0-100 | [ ] |
| T19 | no shift, then shift | quiet, then review | [ ] |
| T20 | feedback submitted | champion unchanged | [ ] |
| T21 | bad or huge request | rejected | [ ] |
| T22 | unauthenticated feedback | refused | [ ] |
| T23 | end to end on fixture | flow to dashboard | [ ] |
| T24 | 100,000 flows | speed and memory recorded | [ ] |

### 9. Scope cut if time is short

Finish M0 to M6, add a small Streamlit page, write the report, and list Level 2 as future work.

### 10. First prompt to give the agent

```text
Read XAI_Sentinel_AGENT_PLAN.md and docs/. Inspect the repository and correct the status marks.
Then do M0 only. Ask before deleting, moving or downloading anything. Show the gate result and stop.
```


# Part B: Analysis and design detail

### 1. Verdict

The idea is sound and unusually careful about its claims. The pack holds documentation, a dataset config, download scripts and dataset profiles. It holds no source code and no tests, so the project is at Milestone 0 with data collected.

Seven things need fixing before coding. They are listed by impact.

| # | Problem | Why it matters | Fix |
| --- | --- | --- | --- |
| 1 | The architecture sends only *unknown or uncertain* flows to Isolation Forest and K-Means | A classifier trained on known classes can call a new attack BENIGN with high confidence. It would skip the anomaly checks | Every flow not confirmed as a known attack goes to the detectors, including confident BENIGN |
| 2 | The primary dataset (CICIDS2017 MachineLearningCVE) has no IPs or timestamps | Level 2 cannot run on Level 1 output. CIDDS has a different schema, so the same models cannot score it | Get the full CICFlowMeter files with IPs and time, or train a second core model on CIDDS |
| 3 | The catalog calls CIDDS `attackID` multi-stage incident truth | The dataset authors define it as one id per executed attack, not a chain of stages | Build and document your own scenario labels |
| 4 | Original CICIDS2017 has published flow-construction and labelling errors | Very high scores may measure artefacts | Use the corrected release, and report the original only for comparison |
| 5 | Shared Evidence Vector mixes SHAP, scores and errors of unlike scales | HDBSCAN distances become meaningless in high dimensions | Group, standardise and compress (section 8) |
| 6 | `GeneratedLabelledFlows.zip` is logged as 5.83 MB | That looks far too small for this archive, so it may be a failed or partial download | Open it, compare the checksum, re-download |
| 7 | 23 datasets, about 110 GB | Scope risk. Most are never needed | Use 4 to 5 (section 4) |

### 2. What the project is

**Goal:** an explainable, adaptive intrusion detection system for network flows that names known attacks, flags possibly unknown ones, explains why, groups them into families, links them into incidents and supports analyst-approved retraining.

**Research question (from your docs):** can a flow-based hybrid IDS combine supervised and benign-trained detection, and use explainable evidence to correlate events, without raising false alarms too far?

**Base paper:** Sendil Vadivu et al., ICNDIA 2026, DOI 10.1109/ICNDIA68971.2026.11794246. It uses CIC-MalMem-2022 memory-forensic features, so you adapt its method, not its experiment. I read your reading notes, not the publisher PDF.

**Extra inconsistency in the paper’s table:** hybrid precision 0.9999 and recall 0.9207 give F1 = 0.9587, not the reported 0.9569. The table also shows hybrid recall well below XGBoost alone (0.9998). Do not assume fusion helps. Measure it.

**Contribution, honestly stated:** XGBoost, Isolation Forest, K-Means, SHAP, HDBSCAN and alert-correlation graphs all have prior work. Your defensible claim is narrower: *does explanation-derived evidence cluster and correlate suspicious flows better than raw features?* That is testable. A negative result is still a valid result.

### 3. Architecture and workflow

```text
flows -> adapter -> schema check -> split -> train-only preprocessing
                                        |
                                   XGBoost (calibrated)
                        attack & p >= tau_k --------> KNOWN_ATTACK
                        everything else
                                        |
                     IsolationForest + KMeans distance (+ AE)
                                        |
                  fusion -> LIKELY_BENIGN / SUSPICIOUS / REVIEW
                                        |
        KNOWN + SUSPICIOUS + REVIEW -> SHAP -> Evidence Vector
                                        |
                 HDBSCAN families   +   temporal incident graph
                                        |
                  progression rules -> incident risk -> dashboard
                                        |
        analyst label -> validation -> queue -> candidate -> approval -> registry

Drift monitor watches: features, scores, class mix, cluster sizes, AE error
```

**Offline flow (training):** ingest, clean, deduplicate, split, fit transforms, train, calibrate, evaluate, register.

**Online flow (inference):** validate schema, transform, score, fuse, explain only non-benign (SHAP is the costly part), store, correlate, show.

### 4. Data plan

Row counts come from your `dataset_profiles.json`. I did not have the raw data.

| Use | Dataset | Note |
| --- | --- | --- |
| Unit tests | Small synthetic fixture, then NSL-KDD | A synthetic fixture runs in CI without any data |
| Core models | CICIDS2017 (2,830,743 rows, 15 labels) | Corrected version preferred |
| Cross-dataset test | CSE-CIC-IDS2018 (16,233,002 rows) | Same extractor family, needs a column rename map |
| Incident graph | CIDDS-001 | IPs, time, attackID |
| Drift | HIKARI 2021 to 2022 | Real year shift. Check identifier-like columns first |
| Optional | UNSW-NB15 full parquet | Has IPs and time |

**Traps confirmed in the profiles**

- CICIDS2017: headers have leading spaces. Heartbleed has 11 rows, SQL Injection 21, Infiltration 36. Report raw counts for these, not percentages alone.
- CICIDS2017: each attack family sits in particular day files, and the CSVs have no time column. A time-based multiclass split is not possible, and day or port can act as a shortcut.
- CIDDS-001: internal weeks 3 and 4 contain **no attacks**. Splitting weeks 1-2 train and 3-4 test leaves no internal attacks to detect. Split by attack instance and time inside weeks 1-2, and use weeks 3-4 for the false-alarm rate.
- CIDDS-001: 21 attackID values recur across files. Do not treat the number alone as unique until you check the attack logs.
- CIDDS: only dos, portScan, pingScan and bruteForce (CIDDS-002 only scan). There is little multi-stage variety.
- CIDDS: `class` is a role (attacker, victim), not an attack type. `suspicious` and `unknown` are not benign; exclude them from benign training.
- UNSW-NB15: the HF `train.csv` and `test.csv` are swapped. The parquets hold 2,280,090 rows while the config says 2.54M, so check overlap with the CSVs before combining.
- CIC-DDoS2019: the download log says 15 classes; the files have 12.
- BoT-IoT: only 477 normal rows. Never fit benign-only models on it.

**Repository and safety issues**

- CTU-13 contains live malware `.exe` files. You do not need them. Delete or quarantine them and never open them.
- Download scripts write to `D:\projects\cyber-datasets`, while the config expects `D:\projects\xai-sentinel`. One SIMARGL URL uses `huggingface.org` instead of `huggingface.co`.
- No checksums are recorded. Add `data/CHECKSUMS.sha256`.
- The download log names an older title (Privacy-Preserving Collaborative AI Cybersecurity Protection System). Update it so reviewers are not confused.
- Several sources are community mirrors. Record the original publisher and licence for each dataset you report.

### 5. Procedure: environment and repository

```powershell
cd D:\projects\xai-sentinel
git init
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install pandas pyarrow numpy scikit-learn xgboost shap hdbscan networkx torch fastapi uvicorn streamlit pydantic pyyaml joblib pytest ruff mypy
pip freeze > requirements.lock
```

```text
configs/   datasets.yaml  model.yaml  thresholds.yaml  risk.yaml
src/xai_sentinel/
  data/        adapters/{base,cicids2017,cse2018,cidds}.py  clean.py  split.py
  features/    schema.py  pipeline.py
  core/        xgb.py  iforest.py  kmeans.py  fusion.py  shap_explain.py
  advanced/    autoencoder.py  evidence.py  discovery.py  graph.py
               progression.py  risk.py  drift.py  feedback.py
  evaluation/  metrics.py  lofo.py  ablation.py  report.py
  api/         main.py  schemas.py
  dashboard/   app.py
  utils/       config.py  seeds.py  registry.py  logging.py
tests/       unit/  integration/  fixtures/
reports/     artifacts/  notebooks/
PROJECT_STATUS.md
```

### 6. Modules

| ID | Module | Input → output | Done when |
| --- | --- | --- | --- |
| M01 | Adapters | raw files → canonical frame + label map | Unknown columns or labels raise clear errors |
| M02 | Cleaning | frame → deduplicated, finite frame + report | Counts of removed rows are saved |
| M03 | Splitter | frame → train, val-cal, val-thr, test ids | No duplicate hash crosses splits |
| M04 | Preprocessor | train → fitted pipeline + feature order | Same input gives same output |
| M05 | XGBoost | features → class probabilities | Calibrated, class order stored |
| M06 | Isolation Forest | benign fit → anomaly percentile | Higher always means more anomalous |
| M07 | K-Means | benign fit → cluster id, distance percentile | Per-cluster thresholds |
| M08 | Fusion | scores → state + reason codes | Truth-table tests pass |
| M09 | SHAP | model + row → contributions | Additivity check passes |
| M10 | LOFO and ablation | config → JSON and tables | One command reproduces all |
| M11 | Autoencoder | benign → total and per-group error | Kept only if ablation says so |
| M12 | Evidence | model outputs → versioned vector | Schema validated |
| M13 | Discovery | vectors → cluster or noise + summary | Stable across seeds and samples |
| M14 | Incident graph | events → typed edges | Every edge has a rule id and reason |
| M15 | Progression and risk | subgraph → sequence, 0-100 score | Factor breakdown sums to score |
| M16 | Drift | reference vs window → review item | Detects injected shift |
| M17 | Feedback and registry | label → queue → candidate | No path promotes without approval |
| M18 | API and dashboard | services → HTTP and UI | Smoke test passes |

### 7. Implementation details: core

#### Loading and cleaning CICIDS2017

(Code: see Part A, milestones M1 and M4.)

Also count rows whose features are identical but labels differ, and report them. Leave NaN in place until the train-only imputer.

#### Splitting and preprocessing

- Split 60% train, 10% probability calibration, 10% threshold selection, 20% test, stratified, after deduplication. Freeze the test ids.
- Run every experiment twice: with and without `Destination Port`.
- Fit median imputer and robust scaler on training rows. Add `log1p` for heavy-tailed counts and rates used by K-Means and the Autoencoder. Trees need no scaling.

#### XGBoost

Start: `tree_method=hist`, `max_depth 8`, `learning_rate 0.1`, up to 600 rounds, early stopping on a slice of train, `subsample 0.8`, `colsample_bytree 0.8`. Use class weights capped (for example at 50) so 11 Heartbleed rows do not dominate. Calibrate with isotonic or temperature scaling on the calibration split.

#### Isolation Forest and K-Means

Both fit on benign training rows only. Convert each raw score to a benign percentile so they share one meaning.

```python
ref = np.sort(-iso.score_samples(X_benign_thr))  # higher = more anomalous
def pct(s): return np.searchsorted(ref, s) / len(ref)
```

Sweep K over 3, 5, 10, 20, 50. Compare silhouette on a sample with held-out detection. Use one distance threshold per cluster, because cluster spreads differ. K=5 and the 90th percentile are the paper's settings; a 90th percentile threshold flags about 10% of benign traffic on its own.

#### Fusion policy

(Code: see Part A, milestones M1 and M4.)

Set thresholds from a false-alarm budget on benign validation data, and set it for the **combined** decision, since OR-ing detectors adds false alarms. At 1% false positives, 2.27 million benign flows give about 22,700 alerts. Report alerts per million flows beside every rate. Compare this rule with a logistic-regression stacker.

#### SHAP

Use `TreeExplainer` and keep the class index with every explanation. It works on the uncalibrated model output, so say so in the UI. For a new attack predicted as BENIGN, SHAP explains *why it looked benign*, not why it is anomalous. Show the anomaly detectors' top deviating features next to it.

### 8. Implementation details: intelligence layer

**Autoencoder:** for example 70-48-24-12-24-48-70 (input width follows your schema), SmoothL1 or MSE loss, early stopping on benign validation. Keep it only if it adds held-out recall at the same false-alarm rate across 3 seeds.

**Evidence vector v1:** about 25 dimensions instead of hundreds.

| Block | Content |
| --- | --- |
| Classifier | benign probability, top attack probability, entropy, margin |
| SHAP | absolute and signed sums over groups: size, timing, rate, flags, window, port |
| Anomaly | IF, K-Means and AE percentiles, agreement count |
| Reconstruction | error per feature group |

Standardise on benign data and weight blocks equally. Keep IPs, ports and timestamps outside the vector.

**HDBSCAN:** run on suspicious and review events only. Sweep `min_cluster_size` 15, 30, 100 and `min_samples` 5, 15. Use `approximate_predict` for new events and re-cluster on a schedule.

**The key experiment:** cluster the same events four ways (raw features, AE latent, SHAP only, full evidence). Compare ARI, NMI, noise share and stability. This decides whether your main claim holds.

**Incident graph edges**

| Edge | Rule to start with | Guard |
| --- | --- | --- |
| SAME_ENTITY | shared source or destination within 10 min | cap links per hub host |
| TEMPORAL_NEAR | within 60 s and related hosts | never alone creates an incident |
| EVIDENCE_SIMILAR | cosine at or above 0.9 within 1 h | top-k neighbours only |
| RULE_SEQUENCE | scan, then brute force, same pair, within 30 min | rule id stored |

Aggregate flows into alerts first (same source, destination, state, 60 s window), or a flood creates millions of nodes. An incident is a connected component after weak edges are removed.

**Ground truth:** read the CIDDS `attack logs` folder and label scenarios (attacks by one actor inside a window). Compare against a plain baseline: group by source IP and time window. If the graph does not beat it, say so. CIDDS labels were assigned with knowledge of attacker hosts, so never give IPs to the classifier.

**Risk score (0-100):** weights live in `risk.yaml`.

| Factor | Start weight |
| --- | --: |
| Detection confidence | 0.25 |
| Anomaly severity | 0.20 |
| Novelty (distance from known families) | 0.15 |
| Graph strength | 0.20 |
| Number of related alerts, log scaled | 0.10 |
| Explanation stability | 0.10 |

When asset value or threat intelligence is missing, leave it out and renormalise. The weights are a starting guess to be checked by sensitivity analysis.

**Drift:** PSI per feature and score on rolling windows (review above 0.2, a common rule of thumb), KS on samples with effect size, since large samples make every p-value small. Watch cluster noise share and state mix too.

**Feedback:** label (malicious, benign, unresolved) with analyst, reason and model version, then a second-person check, then queue, then candidate training, then comparison on the frozen test plus a recent window, then human approval, then promotion with rollback.

**Contracts**

```json
{"event_id":"uuid","ts":"ISO-8601|null","model_version":"core-1.0.0",
 "state":"SUSPICIOUS_CANDIDATE","reasons":["IF","KM"],
 "probs":{},"anomaly":{"if":0.99,"km":0.97,"ae":null},
 "shap_top":[["Flow IAT Mean",0.41]],"evidence_v":"1.0"}
```

| API | Purpose |
| --- | --- |
| `GET /health` | versions and readiness |
| `POST /predict` | score a batch of flows |
| `GET /events/{id}/explanation` | SHAP and anomaly evidence |
| `GET /families`, `GET /incidents/{id}` | clusters, graph, risk factors |
| `GET /drift` | current review items |
| `POST /feedback` | authenticated analyst label |

Dashboard pages: overview, event investigation, families, incident graph, drift, models and feedback. Store events in SQLite first. Load only model files you produced yourself, with a hash check, because joblib can execute code.

### 9. Phases and verification gates

Durations are rough estimates for one developer working part-time. A second person can take the dashboard and Level 2 after Phase 3.

| Phase | Milestones | Weeks | Gate to pass |
| --- | --- | --: | --- |
| P0 Audit and setup | M0 | 1 | Checksums, corrected data, repo and CI green |
| P1 Data pipeline | M1 | 2 | Deterministic run, no leakage |
| P2 Core detectors | M2-M4 | 3 | Per-class report, fusion truth table |
| P3 Explain and evaluate | M5-M6 | 2 | LOFO and ablation from one command |
| P4 AE and evidence | M7-M8 | 2 | Ablation decision recorded |
| P5 Families | M9 | 1 | Four-way clustering comparison |
| P6 Graph and risk | M10-M11 | 3 | Beats or honestly loses to baseline |
| P7 Drift and feedback | M12-M13 | 2 | Label cannot auto-replace model |
| P8 API, UI, report | M14 | 2 | Demo runs on real inference |

Total is about 18 weeks. If your deadline is shorter, stop after P3, add a small Streamlit page, and present Level 2 as future work. That is still a complete project.

**Weekly loop:** pick one gate, write its tests, implement, run, record metrics with commit hash and seed, update `PROJECT_STATUS.md`.

### 11. Experiments and reporting

| ID | Question | Compare |
| --- | --- | --- |
| E1 | How good on known attacks? | Random Forest, logistic regression, XGBoost |
| E2 | Does fusion help? | XGB, +IF, +IF+KM, +AE |
| E3 | Unseen families? | LOFO per family and per whole group (all DoS) |
| E4 | Does port leak? | with and without Destination Port |
| E5 | Does it transfer? | train 2017, test 2018 |
| E6 | Does evidence cluster better? | four representations |
| E7 | Does the graph help? | against IP-plus-time grouping |
| E8 | Is drift caught? | HIKARI 2021 to 2022, synthetic shifts |

Hold out whole groups in E3, because a sibling variant left in training makes a held-out DoS look easy. Report macro-F1, per-class recall with row counts, PR-AUC, MCC, recall at 0.1% and 1% false positives, and mean with spread over at least 3 seeds. Your success targets should be set after the first baseline, not copied from the paper.

### 12. Ideas to strengthen it, in priority order

1. **Evidence-versus-raw-features study** (E6) as the headline result.
2. **Analyst alert budget slider:** choose alerts per day and derive thresholds. Cheap and very practical.
3. **Anomaly explanations:** top deviating features against the benign profile, filling the gap SHAP leaves.
4. **Conformal prediction** for a principled REVIEW state.
5. **Family cards:** size, first and last seen, typical features, nearest known class, analyst name.
6. **Replay demo** that streams a CIDDS day so incidents form live.
7. Later only: graph neural networks, federated learning with the OCPP set, live capture on a network you are authorised to monitor.

### 13. Risks and claim rules

| Risk | Mitigation |
| --- | --- |
| Scores near 100% from leakage or artefacts | dedupe, corrected data, port ablation, cross-dataset test |
| False alarm flood | alert budget, aggregation |
| Large data on a laptop | Parquet, float32, chunked reads, sample benign for fitting |
| Scope too large | stop-after-P3 plan |
| Feedback poisoning | second review, champion/challenger |

Say **suspicious candidate**, not zero-day. A graph edge is a hypothesis, not causation. SHAP shows model contribution, not cause. Show no result you did not measure.

### 14. Your first week

1. Delete or quarantine the CTU-13 executables.
2. Verify or re-download the CICIDS2017 archives, and get the corrected release.
3. Create the repo layout, lockfile and `.gitignore`.
4. Write the synthetic fixture and tests T01 to T05.
5. Implement the adapter, then run it on one day file.
6. Update `DATASET_CARD.md` with the corrections in section 4.

### 15. Sources checked outside the pack

- [Engelen et al., Troubleshooting an Intrusion Detection Dataset: CICIDS2017](https://lirias.kuleuven.be/retrieve/713070) and [their corrected pipeline code](https://www.github.com/GintsEngelen/CNS2022_Code)
- [Lanvin et al., Errors in the CICIDS2017 Dataset](https://link.springer.com/chapter/10.1007/978-3-031-31108-6_2)
- [CIDDS-001 technical report](https://hs-coburg.de/wp-content/uploads/2024/11/WISENT_cidds_Technical_Report.pdf)

This was a quick check, not a literature review. Do a proper one before claiming novelty.


# Part C: Dataset reference

Copied from `docs/DATASET_CATALOG_FOR_AI.md`, with the incident-id claim corrected.

### 1. Master Dataset Inventory (All 23 Folders)

| # | Folder (`data/raw/...`) | Size | Format | Domain | Verified Rows (Tabular) | Cols | Time? | IPs? | Incident ID? | Recommended XAI-Sentinel Role |
|---|---|---|---|---|---:|---:|:---:|:---:|:---:|---|
| 01 | `01_CICIDS2017` | 1.05 GB | CSV (8) | Enterprise flow (CICFlowMeter) | 2,830,743 | 79 | No* | No* | No | **Level 1 Primary** (XGBoost, IF, K-Means, Fusion, SHAP, LOFO) |
| 02 | `02_UNSW-NB15` | 0.36 GB | CSV / Parquet | Enterprise flow (Argus/Bro) + mispackaged NF-BoT-IoT | 2,537,763 + 600,100 | 45 / 49 / 14 | Full parquet | Full parquet | No | **Level 1 Secondary** / cross-dataset generalization |
| 03 | `03_CSE-CIC-IDS2018` | 6.41 GB | CSV (10) | Enterprise/AWS flow (CICFlowMeter) | 16,233,002 | 80 (9) / 84 (1) | Yes | Tue only | No | **Temporal / cross-year generalization** & drift vs CICIDS2017 |
| 04 | `04_CTU-13` | 76.13 GB | `.binetflow` (13) + PCAP + `.exe` | Botnet NetFlow (Argus) | 19,976,700 | 15 | Yes | Yes | Scenario | **Botnet validation** (use `.binetflow` only; 67.4 GB PCAP in #10) |
| 05 | `05_UGR16` | 7.18 GB | `tar.gz` + CSV | Real ISP NetFlow v9 | 6,382 ts rows (+52.1 GB csv inside `.tar.gz`) | 10 (ts) | Yes | Inside gz | No | **Long-term real ISP drift** (keep compressed; stream chunks) |
| 06 | `06_ToN-IoT` | 2.56 GB | CSV (15) | Zeek flow + NF-v2 + IoT/OS telemetry | 17,700,078 total | 44 / 45 / var | Varies | Yes (net/NF) | No | **IoT/IIoT multi-attack** + standardized 43-feat NetFlow v2 |
| 07 | `07_CICIoT2023` | 0.06 GB | Parquet (3) | IoT network flow | 1,342,314 | 42 | No | No | No | **Modern IoT 33+ attack** & unseen-family testing |
| 08 | `08_BoT-IoT` | 0.96 GB | CSV (1) | IoT botnet flow (5% sample) | 3,668,522 | 46 | Yes | Yes | No | **Large-scale botnet/DoS** (only 477 Normal rows!) |
| 09 | `09_CIDDS-001` | 4.43 GB | CSV (8) | Enterprise OpenStack + Ext NetFlow | 31,959,174 | 16 | Yes | Yes | **`attackID`** | **Level 2 Primary Temporal Incident Graph** & multi-org sim |
| 10 | `10_CIDDS-002` | 2.21 GB | CSV (2) | Enterprise OpenStack NetFlow | 16,161,183 | 16 | Yes | Yes | **`attackID`** | **Level 2 Incident Graph** & scan detection validation |
| 11 | `11_HIKARI-2021` | 0.46 GB | CSV (2) | Encrypted HTTPS flow (CICFlowMeter) | 783,531 | 88 | No (`uid`) | Yes | No | **Encrypted traffic** + 2021→2022 temporal drift |
| 12 | `12_WUSTL-IIoT-2021` | 0.48 GB | CSV (1) | Industrial IoT / SCADA flow | 1,194,464 | 49 | Yes | Yes | No | **IIoT/SCADA attack** evaluation (CommInj, Backdoor, DoS) |
| 13 | `13_IoT-23` | 0.26 GB | Parquet (3) | IoT Zeek conn.log | 6,046,623 | 21 | Yes | Yes | No | **IoT malware / C&C** (Okiru, Mirai, Torii, PortScan) |
| 14 | `14_DoHBrw_and_Tunnel` | 0.97 GB | CSV (3) | Encrypted DoH / DNS tunnel (DoHlyzer) | 2,002,095 | 35 | Yes | Yes | No | **3-level encrypted DNS tunneling** detection |
| 15 | `15_DoH-Tunnel-HKD` | 1.25 GB | CSV (296) | DoH tunnel tools (DoHlyzer) | 110,418 (2 merged) | 35 | Yes | Yes | No | **Tunnel-tool fingerprinting** (`dnstt`, `tcp-over-dns`, `tuns`) |
| 16 | `16_MQTTset` | 0.23 GB | CSV (1) | IoT MQTT flow (CICFlowMeter) | 541,071 | 85 | Yes | Yes | No | **MQTT protocol attacks** (Flood, Slowite, MalariaDoS) |
| 17 | `17_Edge-IIoTset` | 0.08 GB | CSV (1) | IoT/IIoT packet+protocol features | 157,800 | 63 | Yes | Yes | No | **15-class IIoT attacks** (Ransomware, SQLi, XSS, MITM) |
| 18 | `18_NSL-KDD` | 0.06 GB | CSV (2) / TXT (4) | Legacy KDD connection records | 185,559 (CSV) | 42 | No | No | No | **Fast unit/smoke tests** & classic IDS baseline |
| 19 | `19_CIC-DDoS2019` | 0.04 GB | CSV (2) | DDoS flow subset (14 features) | 600,000 | 15 | No | No | No | **Balanced 12-class DrDoS/DDoS** (50k/class) |
| 20 | `20_Phishing-URLs` | 0.04 GB | CSV (1) | Text — URLs | 886,188 | 2 | No | No | No | **Separate modality** (app-layer phishing URL classifier) |
| 21 | `21_SQL-Injection` | 0.002 GB | CSV (1) | Text — SQL queries | 30,919 | 2 | No | No | No | **Separate modality** (app-layer SQLi payload classifier) |
| 22 | `22_SIMARGL2021` | 4.38 GB | CSV (3) | Enterprise NetFlow extended | 13,538,565 | 50 | Yes | Yes | No | **Large-scale enterprise NetFlow** (SYN/NULL/XMAS, RUDY, Slowloris) |
| 23 | `23_Federated-OCPP1.6-IDS` | 0.01 GB | CSV (16) | EV charging OCPP1.6 + TCP/IP | 17,460 | 55 / 94 | Yes | Yes | No | **Future Extension:** pre-split 3-client federated IDS |

\*`01_CICIDS2017/MachineLearningCVE/` has no timestamps/IPs; use `03_CSE-CIC-IDS2018`, `09_CIDDS-001`, `10_CIDDS-002`, `02_UNSW-NB15` full parquets, or `22_SIMARGL2021` for temporal splitting and entity graphs.

---

### 2. Which Dataset to Use for Each XAI-Sentinel Milestone

| Milestone / Component | Recommended Dataset(s) | Why |
|---|---|---|
| **M0–M1: Adapter, Preprocessing, Baseline** | `01_CICIDS2017` (primary) + `18_NSL-KDD` (fast pytest fixtures) | Standard CICFlowMeter benchmark with 15 classes; NSL-KDD is tiny for CI/unit tests |
| **M2–M5: Core Hybrid IDS (XGBoost, IF, K-Means, Fusion, SHAP)** | `01_CICIDS2017` | 2.27M benign rows (plenty for benign-only IF/K-Means) + 557k diverse attack rows |
| **M6: Leave-One-Attack-Family-Out (LOFO)** | `01_CICIDS2017`, `02_UNSW-NB15`, `07_CICIoT2023`, `17_Edge-IIoTset` | Rich, distinct attack families; exclude 1 family completely from supervised train & threshold tuning |
| **Cross-Dataset / Temporal Generalization** | Train `01_CICIDS2017` → Eval `03_CSE-CIC-IDS2018` (schema-mapped CICFlowMeter) | Same extractor family across years (note column rename mapping required) |
| **M7–M9: Autoencoder + Shared Evidence + HDBSCAN** | `01_CICIDS2017` / `02_UNSW-NB15` / `03_CSE-CIC-IDS2018` / `11_HIKARI-2021` | Abundant benign data for AE training; diverse attack families for HDBSCAN coherence |
| **M10–M11: Temporal Incident Graph & Risk Scoring** | **`09_CIDDS-001`**, **`10_CIDDS-002`**, `12_WUSTL-IIoT-2021`, `22_SIMARGL2021` | Have **timestamps + Src/Dst IPs + ports**; **CIDDS-001/002 include `attackID`** (one id per executed attack, not incident ground truth) |
| **M12: Drift Monitoring** | `11_HIKARI-2021` (2021→2022), `01_CICIDS2017`→`03_CSE-CIC-IDS2018`, `05_UGR16` (ISP stream) | Real year-over-year and continuous ISP distribution shifts |
| **Encrypted / Specialized Threat Modules** | `11_HIKARI-2021`, `14_DoHBrw_and_Tunnel`, `15_DoH-Tunnel-HKD`, `16_MQTTset` | Encrypted HTTPS, DNS-over-HTTPS tunneling, and MQTT IoT protocol anomalies |
| **IoT / IIoT Generalization** | `06_ToN-IoT` (`NF-ToN-IoT-v2` + `train_test_network.csv`), `07_CICIoT2023`, `12_WUSTL-IIoT-2021`, `13_IoT-23`, `17_Edge-IIoTset` | Broad IoT/SCADA attack surface including ransomware, Mirai/Okiru, CommInj |
| **Future: Federated / Multi-Org Collaboration** | `23_Federated-OCPP1.6-IDS` (`Client_1..3`), `09_CIDDS-001` (`OpenStack` vs `ExternalServer`) | Pre-partitioned multi-client / dual-environment splits |
| **Separate App-Layer Modality (Optional)** | `20_Phishing-URLs`, `21_SQL-Injection` | Standalone text classifiers; never merge into flow feature matrix |

---

### 3. Detailed Per-Dataset Specifications (Verified)

#### 01_CICIDS2017 — Primary Core IDS Benchmark
- **Local path:** `data/raw/01_CICIDS2017/MachineLearningCVE/*.csv` (8 files, 843.66 MB CSV; plus `csvs/MachineLearningCSV.zip` 224.21 MB & `csvs/GeneratedLabelledFlows.zip` 5.83 MB)
- **Source:** UNB CIC (via Hugging Face mirror `bencorn/CICIDS2017`; UNB `cicresearch.ca` form returned server error).
- **Rows:** **2,830,743** | **Columns:** **79** (78 features + `Label`).
- **Key columns (stripped):** `Destination Port`, `Flow Duration`, `Total Fwd Packets`, `Total Backward Packets`, `Total Length of Fwd Packets`, `Total Length of Bwd Packets`, `Fwd/Bwd Packet Length {Max,Min,Mean,Std}`, `Flow Bytes/s`, `Flow Packets/s`, `Flow/Fwd/Bwd IAT {Total,Mean,Std,Max,Min}`, TCP flag counts (`FIN`, `SYN`, `RST`, `PSH`, `ACK`, `URG`, `CWE`, `ECE`), `Fwd/Bwd Header Length`, `Down/Up Ratio`, `Average Packet Size`, `Subflow *`, `Init_Win_bytes_{forward,backward}`, `act_data_pkt_fwd`, `min_seg_size_forward`, `Active/Idle {Mean,Std,Max,Min}`, `Label`.
- **Label distribution (`Label` — 15 classes):**
  `BENIGN`: 2,273,097 | `DoS Hulk`: 231,073 | `PortScan`: 158,930 | `DDoS`: 128,027 | `DoS GoldenEye`: 10,293 | `FTP-Patator`: 7,938 | `SSH-Patator`: 5,897 | `DoS slowloris`: 5,796 | `DoS Slowhttptest`: 5,499 | `Bot`: 1,966 | `Web Attack  Brute Force`: 1,507 | `Web Attack  XSS`: 652 | `Infiltration`: 36 | `Web Attack  Sql Injection`: 21 | `Heartbleed`: 11
- **Critical preprocessing gotchas:**
  1. **Leading/trailing whitespace** on ALL 8 CSV headers (must run `df.columns = df.columns.str.strip()`).
  2. **Duplicate column:** `Fwd Header Length.1` duplicates `Fwd Header Length` — drop it.
  3. **Infinity / NaN values:** Known to exist in `Flow Bytes/s` and `Flow Packets/s` — convert `±inf` to `NaN` and handle using train-only imputer.
  4. **Encoding mojibake:** `Web Attack  *` contains U+FFFD replacement char (originally en-dash `–`). Normalize to ASCII hyphens.
  5. **Extreme minority classes:** `Heartbleed` (11), `Web Attack - Sql Injection` (21), `Infiltration` (36) — handle carefully in CV/LOFO.
  6. **No timestamps/IPs** in `MachineLearningCVE` CSVs (so check for duplicate flow rows before splitting!).

---

#### 02_UNSW-NB15 — Secondary Enterprise Benchmark (plus mispackaged `NF-BoT-IoT.csv`)
- **Local paths:**
  - `data/raw/02_UNSW-NB15/train.csv` — **82,332 rows**, 45 cols (30.80 MB? **Actually 14.67 MB — SWAPPED!**)
  - `data/raw/02_UNSW-NB15/test.csv` — **175,341 rows**, 45 cols (30.80 MB — **SWAPPED!**)
  - `data/raw/02_UNSW-NB15/UNSW-NB15_extracted/UNSW-NB15/UNSW_NB15_{training,testing}-set.csv` (matches above)
  - `data/raw/02_UNSW-NB15/full_train-00000-of-00002.parquet` (1,140,045 rows, 49 cols, 118.66 MB) & `full_train-00001-of-00002.parquet` (1,140,045 rows, 49 cols, 100.71 MB) — **2,280,090 full raw flows**
  - `data/raw/02_UNSW-NB15/NUSW-NB15_features.csv` — official feature dictionary (49 features)
  - `data/raw/02_UNSW-NB15/NF-UNSW-NB15_extracted/NF-UNSW-NB15/data/NF-BoT-IoT.csv` — **600,100 rows**, 14 cols (**MISPACKAGED — see warning!**)
- **Source:** UNSW Canberra (via HF mirrors `Mireu-Lab/UNSW-NB15`, `Mouwiya/UNSW-NB15`; `research.unsw.edu.au` returned HTTP 503).
- **Schema (45-col official split):** `id`, `dur`, `proto`, `service`, `state`, `spkts`, `dpkts`, `sbytes`, `dbytes`, `rate`, `sttl`, `dttl`, `sload`, `dload`, `sloss`, `dloss`, `sinpkt`, `dinpkt`, `sjit`, `djit`, `swin`, `stcpb`, `dtcpb`, `dwin`, `tcprtt`, `synack`, `ackdat`, `smean`, `dmean`, `trans_depth`, `response_body_len`, `ct_srv_src`, `ct_state_ttl`, `ct_dst_ltm`, `ct_src_dport_ltm`, `ct_dst_sport_ltm`, `ct_dst_src_ltm`, `is_ftp_login`, `ct_ftp_cmd`, `ct_flw_http_mthd`, `ct_src_ltm`, `ct_srv_dst`, `is_sm_ips_ports`, `attack_cat`, `label`.
- **Schema (49-col full parquet):** Adds `srcip`, `sport`, `dstip`, `dsport`, `Stime`, `Ltime` (great for temporal splitting & incident graphs!); drops `id`, `rate`. Uses `Sload/Dload`, `Spkts/Dpkts`, `smeansz/dmeansz`, `res_bdy_len`, `Sjit/Djit`, `Sintpkt/Dintpkt`.
- **Verified label counts (`train.csv`, 82,332 rows / `test.csv`, 175,341 rows):**
  - `train.csv` (official testing-set size!): `Normal`: 37,000 | `Generic`: 18,871 | `Exploits`: 11,132 | `Fuzzers`: 6,062 | `DoS`: 4,089 | `Reconnaissance`: 3,496 | `Analysis`: 677 | `Backdoor`: 583 | `Shellcode`: 378 | `Worms`: 44
  - `test.csv` (official training-set size!): `Normal`: 56,000 | `Generic`: 40,000 | `Exploits`: 33,393 | `Fuzzers`: 18,184 | `DoS`: 12,264 | `Reconnaissance`: 10,491 | `Analysis`: 2,000 | `Backdoor`: 1,746 | `Shellcode`: 1,133 | `Worms`: 130
  - `NF-BoT-IoT.csv` (600,100 rows, 14 cols NetFlow v1): `Reconnaissance`: 470,655 | `DDoS`: 56,844 | `DoS`: 56,833 | `Benign`: 13,859 | `Theft`: 1,909
- **Critical gotchas:**
  1. **Swapped splits!** `Mireu-Lab/UNSW-NB15` `train.csv` (82,332) and `test.csv` (175,341) are reversed relative to the standard UNSW split (175,341 train / 82,332 test). Use `test.csv` (175,341) as train and `train.csv` (82,332) as test, or re-split explicitly.
  2. **Mispackaged NetFlow zip:** `NF-UNSW-NB15.zip` actually contains **`NF-BoT-IoT.csv`** (BoT-IoT attacks, NOT UNSW-NB15!). Label/load it as NF-BoT-IoT v1.
  3. **Benign label inconsistency:** Full parquet encodes benign `attack_cat` as `'None'` (NaN) instead of `'Normal'`, and mixes `'Backdoor'` vs `'Backdoors'`. Strip whitespace and canonicalize.

---

#### 03_CSE-CIC-IDS2018 — Large-Scale Temporal & Cross-Year Benchmark
- **Local path:** `data/raw/03_CSE-CIC-IDS2018/*.csv` (10 daily CSVs, 6.41 GB)
- **Source:** Official AWS Open Data (`s3://cse-cic-ids2018/Processed Traffic Data for ML Algorithms/`).
- **Rows:** **16,233,002** | **Columns:** **80** on 9 files; **84** on `Thuesday-20-02-2018_TrafficForML_CICFlowMeter.csv` (adds `Flow ID`, `Src IP`, `Src Port`, `Dst IP`).
- **Label distribution (`Label` — 15 classes + 59 stray header rows!):**
  `Benign`: 13,484,708 | `DDOS attack-HOIC`: 686,012 | `DDoS attacks-LOIC-HTTP`: 576,191 | `DoS attacks-Hulk`: 461,912 | `Bot`: 286,191 | `FTP-BruteForce`: 193,360 | `SSH-Bruteforce`: 187,589 | `Infilteration`: 161,934 | `DoS attacks-SlowHTTPTest`: 139,890 | `DoS attacks-GoldenEye`: 41,508 | `DoS attacks-Slowloris`: 10,990 | `DDOS attack-LOIC-UDP`: 1,730 | `Brute Force -Web`: 611 | `Brute Force -XSS`: 230 | `SQL Injection`: 87 | **`Label` (repeated header rows!): 59**
- **Critical gotchas:**
  1. **Filter out `df['Label'] == 'Label'`** (59 embedded header rows across the CSVs will break numeric casting!).
  2. **Schema difference:** `Thuesday-20-02-2018` (note spelling `Thuesday`) is 3.87 GB and has 84 columns (includes IPs & `Flow ID`); drop those 4 columns when aligning with the other 9 files (80 cols).
  3. **Column name mapping vs CICIDS2017:** CICIDS2018 abbreviates names (`Tot Fwd Pkts` vs `Total Fwd Packets`, `Flow Byts/s` vs `Flow Bytes/s`, `Dst Port` vs `Destination Port`) and adds `Protocol` & `Timestamp`. Build an explicit rename map for cross-dataset experiments.
  4. **Spelling:** `Infilteration` (not `Infiltration`).

---

#### 04_CTU-13 — Botnet Multi-Scenario Dataset
- **Local path:** `data/raw/04_CTU-13/extracted/CTU-13-Dataset/{1..13}/*.binetflow` (plus `CTU-13-Dataset.tar.bz2`, raw PCAPs, and `.exe` malware samples)
- **Source:** Stratosphere Laboratory (`mcfp.felk.cvut.cz`).
- **Rows (13 `.binetflow` files):** **19,976,700** | **Columns:** **15**: `StartTime`, `Dur`, `Proto`, `SrcAddr`, `Sport`, `Dir`, `DstAddr`, `Dport`, `State`, `sTos`, `dTos`, `TotPkts`, `TotBytes`, `SrcBytes`, `Label`.
- **Coarse label breakdown (`Label` substring match):** `Background`: 19,175,568 | `Botnet`: 444,699 | `Normal`: 356,433.
- **Gotchas & SAFETY:**
  1. **CONTAINS LIVE MALWARE `.exe` BINARIES** inside scenarios 1–13 (`Neris.exe`, `rbot.exe`, `svchosta.exe`, etc.). **NEVER execute them.**
  2. Scenario 10 includes a **67.4 GB PCAP** (`botnet-capture-20110818-bot.pcap`). Ignore PCAPs unless doing raw packet extraction.
  3. Distinguish `Background` (unlabeled/ambiguous background) from verified `Normal` flows when fitting benign-only anomaly detectors.

---

#### 05_UGR16 — Real ISP NetFlow v9 (Drift / Long-Term Traffic)
- **Local paths:**
  - `data/raw/05_UGR16/july_week5_csv.tar.gz` (7.18 GB compressed — contains `uniq/july.week5.csv.uniqblacklistremoved`, **52.10 GB uncompressed**)
  - `data/raw/05_UGR16/attack_ts_july_week5.csv` (6,382 minute-level timestamp rows, 10 cols: `counter(mins)`, `Dos`, `scan44`, `scan11`, `nerisbotnet`, `blacklist`, `anomaly-udpscan`, `anomaly-sshscan`, `anomaly-spam`)
- **Source:** University of Granada (`nesg.ugr.es`).
- **Gotcha:** Keep `july_week5_csv.tar.gz` **compressed** to preserve disk space; stream chunks via Python `tarfile` + `pandas.read_csv(chunksize=...)`.

---

#### 06_ToN-IoT — Network + Standardized NetFlow v2 + IoT/OS Telemetry
- **Local paths:**
  - `data/raw/06_ToN-IoT/train_test_network.csv` — **211,043 rows**, 44 cols (Zeek network flow, 28.52 MB)
    - `type`: `normal`: 50,000 | `backdoor`: 20,000 | `ddos`: 20,000 | `dos`: 20,000 | `injection`: 20,000 | `password`: 20,000 | `ransomware`: 20,000 | `scanning`: 20,000 | `xss`: 20,000 | `mitm`: 1,043
  - `data/raw/06_ToN-IoT/NF-ToN-IoT-v2-train.csv` — **13,552,396 rows**, 45 cols (2.03 GB, NetFlow v2!)
    - `Attack`: `Benign`: 4,880,476 | `scanning`: 3,024,550 | `xss`: 1,963,578 | `ddos`: 1,621,220 | `password`: 922,329 | `dos`: 570,077 | `injection`: 547,856 | `backdoor`: 13,445 | `mitm`: 6,128 | `ransomware`: 2,737
  - `data/raw/06_ToN-IoT/NF-ToN-IoT-v2-test.csv` — **3,388,100 rows**, 45 cols (507.28 MB, NetFlow v2!)
    - `Attack`: `Benign`: 1,218,993 | `scanning`: 756,869 | `xss`: 491,442 | `ddos`: 405,014 | `password`: 230,994 | `dos`: 142,532 | `injection`: 136,609 | `backdoor`: 3,364 | `mitm`: 1,595 | `ransomware`: 688
  - `data/raw/06_ToN-IoT/telemetry_os/*.csv` — 12 IoT sensor & Host OS telemetry CSVs (57.24 MB total): `IoT_Fridge`, `IoT_GPS_Tracker`, `IoT_Garage_Door`, `IoT_Modbus`, `IoT_Motion_Light`, `IoT_Thermostat`, `IoT_Weather`, `Linux_process`, `linux_disk`, `linux_memory`, `Windows_7`, `Windows_10`.
- **Gotcha:** Do **NOT** mix `telemetry_os/` host/sensor columns directly with network-flow columns (`train_test_network.csv` or `NF-ToN-IoT-v2`).

---

#### 07_CICIoT2023 — Modern IoT 33+ Attack Scenarios
- **Local paths:** `data/raw/07_CICIoT2023/{train,validation,test}.parquet` (64.03 MB total)
- **Source:** HF mirror `lacg030175/CIC-IoT-2023` (clean pre-split 3-way parquet).
- **Rows:** **1,342,314** | **Columns:** **42** (39 flow features + `Label` + `attack_class` + binary `label`).
- **Coarse `attack_class` (8 classes):** `DDoS`: 452,195 | `Recon`: 202,257 | `DoS`: 199,992 | `Benign`: 199,988 | `Mirai`: 149,991 | `Spoofing`: 99,999 | `Web-based`: 24,828 | `BruteForce`: 13,064.
- **Fine `Label`:** 33+ specific scenarios (`DDoS-*`, `DoS-*`, `Mirai-*`, `Recon-*`, `MITM-ArpSpoofing`, `DNS_Spoofing`, `VulnerabilityScan`, `BenignTraffic`, etc.).

---

#### 08_BoT-IoT (5% Sample) — IoT Botnet Flows
- **Local path:** `data/raw/08_BoT-IoT/bot_final.csv` (985.21 MB)
- **Rows:** **3,668,522** | **Columns:** **46** (includes `stime`, `ltime`, `saddr`, `daddr`, `sport`, `dport`, rolling stats `TnBP*`, `AR_P_*`, `attack`, `category`, `subcategory`).
- **Labels (`category`):** `DDoS`: 1,926,624 | `DoS`: 1,650,260 | `Reconnaissance`: 91,082 | **`Normal`: 477** | `Theft`: 79.
- **Subcategories:** `UDP` (1.98M), `TCP` (1.59M), `Service_Scan` (73k), `OS_Fingerprint` (17.9k), `HTTP` (2,474), `Normal` (477), `Keylogging` (73), `Data_Exfiltration` (6).
- **CRITICAL gotcha:** Only **477 benign rows**! Never fit a benign-only Isolation Forest / Autoencoder / K-Means on `BoT-IoT` alone.

---

#### 09_CIDDS-001 — **PRIMARY Level 2 Temporal Incident Graph Benchmark**
- **Local paths:** `data/raw/09_CIDDS-001/extracted/CIDDS-001/traffic/{OpenStack,ExternalServer}/*.csv` (8 weekly CSVs, 4.43 GB total incl. client/attack logs & `Technical Report.pdf`).
- **Rows:** **31,959,174** | **Columns:** **16**: `Date first seen`, `Duration`, `Proto`, `Src IP Addr`, `Src Pt`, `Dst IP Addr`, `Dst Pt`, `Packets`, `Bytes`, `Flows`, `Flags`, `Tos`, `class`, `attackType`, **`attackID`**, `attackDescription`.
- **Labels:**
  - `class`: `normal`: 28,186,146 | `attacker`: 1,668,865 | `victim`: 1,588,329 | `suspicious`: 437,911 | `unknown`: 77,923
  - `attackType`: `---`: 28,701,980 | `dos`: 2,959,027 | `portScan`: 284,637 | `bruteForce`: 7,440 | `pingScan`: 6,090
- **Why it is uniquely valuable for XAI-Sentinel:** Has a per-attack **`attackID`** (not a multi-stage incident id), exact **timestamps**, **anonymized entity IPs/ports**, AND **`OpenStack` (internal) vs `ExternalServer` (external)** views for realistic incident-graph & multi-org experiments!
- **Gotcha:** `Bytes` column may contain string suffixes like `'M'` (e.g., `"2.1 M"`). Parse cleanly before scaling!

---

#### 10_CIDDS-002 — Secondary Incident Graph & Scan Dataset
- **Local paths:** `data/raw/10_CIDDS-002/extracted/CIDDS-002/traffic/week{1,2}.csv` (2.21 GB)
- **Rows:** **16,161,183** | **Columns:** **16** (same as CIDDS-001, **except label column is named `label`, NOT `class`**!).
- **Labels:** `label`: `normal`: 15,598,543 | `attacker`: 351,753 | `victim`: 210,887. `attackType`: `---`: 15,598,543 | `scan`: 562,640. Also has **`attackID`**.

---

#### 11_HIKARI-2021 & HIKARI-2022 — Encrypted Traffic & Year-over-Year Drift
- **Local paths:**
  - `data/raw/11_HIKARI-2021/extracted/ALLFLOWMETER_HIKARI2021.csv` (288.42 MB, 88 cols, uses `traffic_category`, has `Unnamed: 0.1` + `Unnamed: 0`)
  - `data/raw/11_HIKARI-2021/ALLFLOWMETER_HIKARI2022.csv` (119.11 MB, 88 cols, uses `attack_category`, has `bwd_last_window_size`)
- **Combined rows:** **783,531** (`Label` `0`: 732,486 | `1`: 51,045)
- **2021 `traffic_category`:** `Benign`: 347,431 | `Background`: 170,151 | `Probing`: 23,388 | `Bruteforce`: 5,884 | `Bruteforce-XML`: 5,145 | `XMRIGCC CryptoMiner`: 3,279.
- **2022 `attack_category`:** `Benign`: 214,904 | `XMRIGCC CryptoMiner`: 7,595 | `Bruteforce-XML`: 3,650 | `Bruteforce`: 2,104.
- **Note:** Ideal for real 2021 → 2022 drift monitoring (note `Probing` absent in 2022; CryptoMiner volume increases).

---

#### 12_WUSTL-IIoT-2021 — Industrial IoT / SCADA Attacks
- **Local path:** `data/raw/12_WUSTL-IIoT-2021/extracted/wustl_iiot_2021.csv` (390.82 MB)
- **Rows:** **1,194,464** | **Columns:** **49** (includes `StartTime`, `LastTime`, `SrcAddr`, `DstAddr`, `Sport`, `Dport`, Argus/QoS stats, `Traffic`, `Target`).
- **Labels (`Traffic`):** `normal`: 1,107,448 | `DoS`: 78,305 | `Reconn`: 8,240 | `CommInj`: 259 | `Backdoor`: 212.

---

#### 13_IoT-23 — IoT Malware & Botnet C&C (Zeek `conn.log`)
- **Local path:** `data/raw/13_IoT-23/train-0000{0,1,2}-of-00003.parquet` (261.51 MB total)
- **Rows:** **6,046,623** | **Columns:** **21** (`ts`, `uid`, `id.orig_h`, `id.orig_p`, `id.resp_h`, `id.resp_p`, `proto`, `service`, `duration`, `orig_bytes`, `resp_bytes`, `conn_state`, `local_orig`, `local_resp`, `missed_bytes`, `history`, `orig_pkts`, `orig_ip_bytes`, `resp_pkts`, `resp_ip_bytes`, `label`).
- **Labels (`label`):** `PartOfAHorizontalPortScan`: 3,389,036 | `Okiru`: 1,313,012 | `Benign`: 688,812 | `DDoS`: 638,506 | `C&C`: 15,286 | `C&C-HeartBeat`: 1,332 | `Attack`: 538 | `C&C-FileDownload`: 46 | `C&C-Torii`: 30 | `FileDownload`: 13 | `C&C-HeartBeat-FileDownload`: 8 | `Okiru-Attack`: 3 | `C&C-Mirai`: 1.

---

#### 14_DoHBrw_and_Tunnel — 3-Level Encrypted DNS-over-HTTPS
- **Local path:** `data/raw/14_DoHBrw_and_Tunnel/extracted/l{1,2,3}-total-add.csv` (786.50 MB CSVs; Hokkaido Univ. combined dataset)
- **Rows:** **2,002,095** | **Columns:** **35** (DoHlyzer statistical features + `SourceIP`, `DestinationIP`, `SourcePort`, `DestinationPort`, `TimeStamp`, `Label`).
- **Levels:**
  - `l1-total-add.csv`: `NonDoH` (897,493) vs `DoH` (374,803)
  - `l2-total-add.csv`: `Benign` DoH (19,807) vs `Malicious` DoH (354,996)
  - `l3-total-add.csv`: `dns2tcp` (167,486), `iodine` (46,580), `dnstt` (46,080), `dnscat2` (35,770), `tcp-over-dns` (30,040), `tuns` (29,040).

---

#### 15_DoH-Tunnel-HKD — DNS Tunnel Tool Fingerprinting
- **Local path:** `data/raw/15_DoH-Tunnel-HKD/extracted/Total-48h-Augmentation.csv` (35.71 MB) + `DoH-CSVs/` (hourly + 48h CSVs)
- **Merged rows profiled:** **110,418** | **Columns:** **35** (same DoHlyzer schema as #14).
- **Labels:** `dnstt`: 48,384 | `tcp-over-dns`: 31,542 | `tuns`: 30,492 (**no benign class**; pair with #14 `l2` Benign DoH if doing anomaly detection).

---

#### 16_MQTTset — IoT MQTT Protocol Attacks
- **Local path:** `data/raw/16_MQTTset/MQTTset.csv` (232.61 MB, official Google Drive folder)
- **Rows:** **541,071** | **Columns:** **85** (CICFlowMeter snake_case + `label`, `Cat`).
- **Labels (`Cat`):** `Normal`: 440,699 | `Flood`: 77,793 | `MalariaDoS`: 11,408 | `Bruteforce`: 4,547 | `Malformed`: 3,580 | `Slowite`: 3,044.

---

#### 17_Edge-IIoTset — 15-Class IoT/IIoT Attacks
- **Local path:** `data/raw/17_Edge-IIoTset/ML-EdgeIIoT-dataset.csv` (78.38 MB; **community HF mirror — cite original Edge-IIoTset paper**)
- **Rows:** **157,800** | **Columns:** **63** (multi-protocol packet/header fields: ARP, ICMP, HTTP, TCP, UDP, DNS, MQTT, Modbus + `Attack_label`, `Attack_type`).
- **Labels (`Attack_type`):** `Normal`: 24,301 | `DDoS_UDP`: 14,498 | `DDoS_ICMP`: 14,090 | `Ransomware`: 10,925 | `DDoS_HTTP`: 10,561 | `SQL_injection`: 10,311 | `Uploading`: 10,269 | `DDoS_TCP`: 10,247 | `Backdoor`: 10,195 | `Vulnerability_scanner`: 10,076 | `Port_Scanning`: 10,071 | `XSS`: 10,052 | `Password`: 9,989 | `MITM`: 1,214 | `Fingerprinting`: 1,001.

---

#### 18_NSL-KDD — Legacy Classic IDS Baseline (Great for Fast Unit Tests)
- **Local paths:**
  - `data/raw/18_NSL-KDD/{train,test}.csv` (185,559 total rows, 42 cols, binary `class`: `anomaly`: 92,904 | `normal`: 92,655)
  - `data/raw/18_NSL-KDD/extracted/KDD/KDDTrain+.txt` (**125,973 rows**, 23 fine-grained attack labels: `normal`, `neptune`, `satan`, `ipsweep`, `portsweep`, `smurf`, `nmap`, `back`, `teardrop`, `warezclient`, `pod`, etc.) + `KDDTest+.txt`, `KDDTest-21.txt`, `KDDTrain+_20Percent.txt`.

---

#### 19_CIC-DDoS2019 — Balanced 12-Class DrDoS / DDoS Subset
- **Local paths:** `data/raw/19_CIC-DDoS2019/{train,test}.csv` (45.25 MB total)
- **Rows:** **600,000** (perfectly balanced **50,000 rows per class** across 12 classes!) | **Columns:** **15** (14 top CICFlowMeter features + `Label`).
- **Classes:** `BENIGN`, `DrDoS_DNS`, `DrDoS_LDAP`, `DrDoS_MSSQL`, `DrDoS_NTP`, `DrDoS_NetBIOS`, `DrDoS_SNMP`, `DrDoS_SSDP`, `DrDoS_UDP`, `Syn`, `TFTP`, `UDP-lag`.

---

#### 20_Phishing-URLs & 21_SQL-Injection — Supplemental App-Layer Text Modalities
- **`20_Phishing-URLs/PhishBenignDataset.csv`** (40.94 MB): **886,188 lines** (`label` `0`: 610,832 benign URLs | `1`: 275,349 phishing URLs; 7 malformed/blank rows). Columns: `['url', 'label']`.
- **`21_SQL-Injection/Modified_SQL_Dataset.csv`** (2.18 MB): **30,919 rows** (`Label` `0`: 19,537 normal | `1`: 11,382 SQLi). Columns: `['Query', 'Label']`.
- **Rule:** Keep as **separate NLP/character-feature models**; never mix into network-flow matrices.

---

#### 22_SIMARGL2021 — Large-Scale Enterprise NetFlow IDS
- **Local path:** `data/raw/22_SIMARGL2021/extracted/dataset-part{1,2,3}.csv` (3.95 GB CSVs)
- **Rows:** **13,538,565** | **Columns:** **50** (rich NetFlow v9/IPFIX fields including `FIRST_SWITCHED`, `LAST_SWITCHED`, `IPV4_SRC_ADDR`, `IPV4_DST_ADDR`, TCP window/retrans/MSS/TOS, `L7_PROTO_NAME`, `LABEL`).
- **Labels (`LABEL`):** `Normal flow`: 7,885,095 | `SYN Scan - aggressive`: 2,496,814 | `Denial of Service R-U-Dead-Yet`: 2,276,947 | `Denial of Service Slowloris`: 864,054 | `NULL Scan`: 8,497 | `XMAS Scan`: 7,158.

---

#### 23_Federated-OCPP1.6-IDS — Pre-Partitioned Multi-Org EV-Charging IDS (Future)
- **Local path:** `data/raw/23_Federated-OCPP1.6-IDS/Balanced_OCPP16_{APP_Layer,TCP-IP_Layer}/{Client_1,Client_2,Client_3,Combined}/{Train,Test}.csv` (16 CSVs, 9.59 MB)
- **Rows:** **17,460** total | **Cols:** **55** (APP Layer, `label`) / **94** (TCP-IP Layer, `Label`).
- **Balanced 5 classes:** `normal`, `cyberattack_ocpp16_doc_idtag`, `cyberattack_ocpp16_unauthorized_access`, `cyberattack_ocpp16_fdi_chargingprofile`, `cyberattack_ocpp16_dos_flooding_heartbeat`.

---

