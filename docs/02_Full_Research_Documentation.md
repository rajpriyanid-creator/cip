# XAI-Sentinel - Full Research Documentation

**Project title:** XAI-Sentinel: An Explainable, Adaptive Zero-Day Intrusion Detection and Incident Intelligence System  
**Project structure:** Level 1 - Core Hybrid IDS; Level 2 - Advanced Incident Intelligence Extension  
**Primary research inspiration:** Sendil Vadivu et al., *Hybrid Zero-Day Malware Detection using XGBoost, Isolation Forest, and K-Means with Explainable AI*, IEEE ICNDIA 2026, DOI: 10.1109/ICNDIA68971.2026.11794246.

> **Source distinction:** The supplied IEEE paper is the source for the original three-stage hybrid approach and SHAP-based explanation. It uses CIC-MalMem-2022 memory-forensic features. XAI-Sentinel's target implementation uses network-flow datasets. This is an adaptation of the methodology, not an exact reproduction of the paper's data domain or experiment.

## 1. Executive summary

XAI-Sentinel is a two-level machine-learning IDS and incident-intelligence prototype. The core layer combines XGBoost, Isolation Forest, K-Means, SHAP and decision fusion. The advanced layer adds a benign-trained Autoencoder as complementary evidence, a Shared Evidence Vector, HDBSCAN suspicious-family discovery, an explanation-grounded temporal incident graph, transparent incident-risk scoring, drift monitoring and controlled analyst feedback.

The core layer is the primary implementation target. The advanced layer is an extension built only after the core has been tested and measured. Collaboration across organisations is a future direction, not the core project.

## 2. Problem definition

Traditional signature and rule-based IDSs depend on known patterns. Supervised ML improves known-attack classification but can fail to generalise to attack families absent from training. Unsupervised anomaly detection can identify deviations but may generate false positives. Black-box predictions are difficult to investigate. Independent alerts can obscure multi-stage incidents. Changes in network behaviour can cause data/model drift. Feedback-based learning can also become unsafe without verification and model governance.

**Research question:** Can a network-flow-based hybrid IDS combine supervised classification and benign-trained anomaly detection, while using explainable evidence to discover and correlate suspicious events into interpretable incidents, without increasing false alarms beyond an acceptable level?

## 3. Goals and non-goals

### Goals
- Identify known attack categories.
- Detect candidate anomalous behaviours, including selected attack families excluded from supervised training.
- Explain XGBoost decisions with local and global SHAP analyses.
- Group recurring suspicious behaviours.
- Correlate related events with documented reasons.
- Provide transparent incident-priority factors.
- Monitor drift and support controlled model improvement.

### Non-goals for the first release
- Claiming guaranteed detection of all zero-day exploits.
- Automatically blocking traffic or performing remediation.
- Mandatory federated learning or organisation-to-organisation data sharing.
- Mandatory graph neural networks.
- Production-grade real-time sensor deployment before offline evidence is established.

## 4. Research foundation and paper analysis

### 4.1 Supplied IEEE paper

**Title:** Hybrid Zero-Day Malware Detection using XGBoost, Isolation Forest, and K-Means with Explainable AI.  
**Conference:** 2026 International Conference on Nexus of Digitalization, Intelligence and Applications (ICNDIA).  
**DOI:** 10.1109/ICNDIA68971.2026.11794246.

The paper proposes a hybrid approach with:
1. XGBoost for supervised malware classification.
2. Isolation Forest for anomaly detection.
3. K-Means for behavioural grouping and distance-based anomaly analysis.
4. SHAP for feature-contribution explanations.
5. Hierarchical decision fusion to combine known-class and anomaly evidence.

The paper reports CIC-MalMem-2022, with 58,596 balanced samples (29,298 benign and 29,298 harmful) and memory forensic features such as process, handle and service statistics. Its figures and text describe memory artefacts; it is not a conventional network-flow dataset.

The performance comparison table reports XGBoost precision/recall/F1 of 0.9998/0.9998/0.9998; Isolation Forest 0.9049/0.9997/0.9499; K-Means 0.4036/0.0807/0.1345; and hybrid 0.9999/0.9207/0.9569. The paper also contains reporting inconsistencies: the abstract describes 0.9999 as accuracy whereas the table shows hybrid precision 0.9999; the discussion mentions hybrid recall 0.927 in one location while the table says 0.9207; feature counts differ in the prose; contamination is described inconsistently. Treat these as reported paper values, not XAI-Sentinel results, and reproduce all results independently.

### 4.2 How the paper is adapted

XAI-Sentinel retains the algorithmic roles but changes the input domain to network-flow telemetry. Dataset-specific columns, labels, preprocessing, scaling, thresholding and evaluation must therefore be re-established. Memory features such as process lists or handle counts must not be mixed with network features such as packet rates or ports unless a separate host-telemetry source is deliberately added.

### 4.3 Related research directions

The supplied paper's references include work on zero-day detection using XGBoost/Random Forest/Autoencoder, Isolation Forest for IoT, Autoencoder plus Random Forest, SHAP/LIME explainability and XAI surveys. These support the selection of complementary methods but do not establish the novelty of the overall XAI-Sentinel pipeline.

For the advanced layer, review current literature in four distinct topics before finalising claims: (a) density-based anomaly-family clustering, (b) graph-based alert correlation and attack-scenario reconstruction, (c) incident-risk prioritisation, and (d) concept drift in network intrusion detection. Record exact DOI, publication venue, year, datasets, methods, limitations and reproducibility. Do not cite titles/metrics that have not been verified against the publisher or paper itself.

## 5. Proposed architecture

### Level 1 - Core Hybrid IDS

**Input:** Structured network flow.  
**A. Preprocessing:** schema adapter, label mapping, missing-value policy, duplicate checks, categorical encoding, train-only preprocessing fit, feature scaling where needed.  
**B. XGBoost:** multi-class known attack prediction; retain probabilities and model version.  
**C. Isolation Forest:** benign-trained anomaly detector; output score and calibrated threshold result.  
**D. K-Means:** cluster and centroid-distance evidence; thresholds calibrated on validation data.  
**E. Decision fusion:** transparent rule or calibrated fusion; outputs known attack, suspicious/unknown candidate, likely benign, or review/uncertain.  
**F. SHAP:** local explanation for prediction and global feature contribution summary.

### Level 2 - Advanced XAI-Sentinel

**G. Autoencoder:** benign-trained reconstruction model; additional score and per-feature errors. Include only if ablation demonstrates useful added value.  
**H. Shared Evidence Vector:** common structured schema over model outputs and explanations.  
**I. HDBSCAN:** cluster suspicious vectors into candidate unknown families; mark noise and avoid unsupported attack naming.  
**J. Temporal incident graph:** nodes are events/entities; edges store reason, relation type, score and time context.  
**K. Progression analysis:** interpretable rules and graph traversal first; show hypotheses, not certainty.  
**L. Incident risk:** factorised, explainable score with documented weights.  
**M. Drift monitoring:** track feature/model/evidence distributions.  
**N. Feedback governance:** analyst label -> validation -> retraining queue -> candidate evaluation -> human approval -> versioned promotion/rollback.

## 6. Core algorithm details

### XGBoost
A gradient-boosted tree classifier trained on labelled samples. Use a consistent feature schema and class mapping. Assess class imbalance; do not rely on accuracy alone. Calibrate probabilities if decision fusion depends on confidence. Tune using validation data only.

### Isolation Forest
Fit using benign training flows. Use raw anomaly score and threshold; define the score direction clearly because library conventions differ. Select threshold using validation data and the desired false-positive/recall trade-off. Do not choose contamination blindly.

### K-Means
Scale features appropriately because Euclidean distances are scale-sensitive. Choose K through validation/silhouette or domain reasoning. Use centroid distance as auxiliary anomaly evidence, not as a standalone attack classifier. The base paper's K=5 and 90th-percentile threshold are starting references only.

### SHAP
Use a suitable tree explainer for XGBoost. Keep class-specific output and feature-order metadata. Explain the model prediction, not the causal truth of the network event. Test explanation stability and avoid displaying feature values that are not available or meaningful to analysts.

### Autoencoder
Train primarily on benign training examples. Define reconstruction loss (e.g., mean squared error after appropriate scaling). Evaluate total and per-feature errors. Calibrate thresholds on validation. Compare to the core without AE using a controlled ablation.

### HDBSCAN
Input must be a consistent feature/evidence representation. Scale/normalize evidence, evaluate distance metric and `min_cluster_size`/`min_samples`, measure noise rate and cluster stability. Do not assume that every cluster is an attack family.

### Incident graph
Store event IDs, timestamps, entity identifiers, model evidence and edges with typed rationale. Keep graph construction deterministic and test duplicate alerts, out-of-order events, missing IDs and high-volume entities. Similarity alone must not establish causality. Record edge score and why threshold was met.

## 7. Decision-fusion design

Suggested high-level policy (calibrate, do not hard-code without evidence):
- If XGBoost predicts a known class with sufficiently validated confidence: `KNOWN_ATTACK`.
- Otherwise, if Isolation Forest or K-Means evidence exceeds calibrated suspicious thresholds, or Autoencoder evidence (advanced) exceeds its validated threshold: `SUSPICIOUS_CANDIDATE`.
- If evidence conflicts or is near a threshold: `REVIEW_REQUIRED`.
- Only classify as `LIKELY_BENIGN` when evidence supports that state under the evaluated policy.

Persist all raw component scores so that a reviewer can understand the fused result. Never label an anomaly as a confirmed zero-day without corroboration.

## 8. Data and experimental design

### Candidate datasets
- CICIDS2017: primary initial network-flow benchmark.
- CSE-CIC-IDS2018: additional traffic evaluation.
- UNSW-NB15: independent dataset for generalisation study.

Select one primary dataset first. Create adapters with canonical feature names and documented mappings. Handle label differences explicitly. Some datasets may contain duplicate flows or session-level dependencies; use group/time-aware splitting when possible. Fit transformations only on training data. Preserve a final untouched test set.

### Unseen-family protocol
For each selected attack family:
1. Remove that family from supervised training and all threshold-tuning data.
2. Train supervised classifier on the remaining labelled families and benign examples.
3. Train unsupervised models using benign training data only.
4. Test on benign, known attack classes and the held-out family.
5. Report detection recall and false-positive rate for the held-out family.
6. Repeat for multiple families and document limitations.

This evaluates generalisation to chosen unseen families, not universal zero-day detection.

### Prevent leakage
- Split before fitting encoders/scalers/feature selection.
- Avoid duplicate or near-duplicate flows across splits.
- Avoid using labels or derived label information in evidence features.
- Ensure threshold calibration uses validation, not test.
- Record random seeds, package versions, dataset checksums and split IDs.

## 9. Evaluation plan

| Component | Metrics / tests |
|---|---|
| XGBoost | precision, recall, macro-F1, per-class F1, PR-AUC, MCC, confusion matrix |
| Anomaly detection | ROC-AUC/PR-AUC where appropriate, recall at fixed FPR, false-positive rate |
| Held-out family | per-family recall, benign false-positive rate, confusion/abstention behaviour |
| Fusion | comparison with each individual model; threshold sensitivity; calibration |
| HDBSCAN | ARI/NMI where labels are valid, noise ratio, cluster stability, analyst review |
| Incident graph | pairwise precision/recall, false edge rate, incident grouping quality with true incident labels |
| SHAP | stability, local fidelity/perturbation checks, consistency |
| Drift | detection delay, false drift alerts, missed shifts, before/after model performance |
| System | throughput, latency, memory, explanation and graph overhead |

Run ablations: XGBoost only; XGBoost+IF; XGBoost+IF+K-Means; core+SHAP; core+AE; core+AE+HDBSCAN; full incident-intelligence system. Attribute improvements to the relevant component.

## 10. Shared Evidence Vector schema (initial proposal)

```json
{
  "event_id": "string",
  "timestamp": "ISO-8601",
  "model_version": "string",
  "predicted_class": "string",
  "class_probabilities": {},
  "shap_contributions": {},
  "isolation_forest_score": 0.0,
  "kmeans_cluster_id": 0,
  "kmeans_centroid_distance": 0.0,
  "autoencoder_reconstruction_error": 0.0,
  "per_feature_reconstruction_error": {},
  "evidence_schema_version": "1.0"
}
```

This is a starting contract. Store source/entity context separately, minimise sensitive identifiers and document normalisation. Evidence vector versions must be recorded because model feature spaces can change.

## 11. Incident graph data model (initial proposal)

Node types: `SuspiciousEvent`, `Host`, `Service`, `Flow` (use only entities supported by the data).  
Edge types: `SAME_ENTITY`, `TEMPORAL_NEAR`, `EVIDENCE_SIMILAR`, `RULE_SEQUENCE`.  
Edge attributes: `score`, `reason`, `time_delta`, `rule_id`, `created_at`, `evidence_refs`.  
All graph edges must be explainable and reproducible. An edge is an investigative relationship, not proof of causality.

## 12. Risk score

Use a normalised factor model or calibrated model. Candidate factors: classifier confidence, anomaly severity, novelty, number of related events, graph edge strength, explanation stability, asset criticality (if available), and external threat-intelligence corroboration (optional). Show factor contributions. Do not fabricate asset criticality or threat intelligence where not available. Validate risk ordering against labelled incidents or expert review.

## 13. Drift and controlled learning

Monitor feature and output distributions. Separate broad data drift from localised event/cluster changes only where statistical and contextual evidence supports it. Drift should raise a review task. Analyst labels must be versioned, auditable and quality-controlled. Candidate models should be compared with the current champion using fixed datasets, metrics, safety thresholds and human approval. Preserve rollback.

## 14. Suggested repository layout

```text
xai-sentinel/
  README.md
  pyproject.toml or requirements.txt
  configs/
    datasets.yaml
    model.yaml
    thresholds.yaml
  data/                 # ignored by git; instructions only
  artifacts/            # ignored or tracked via artifact registry
  notebooks/
  src/xai_sentinel/
    data/                # adapters, validation, preprocessing
    features/            # schema and feature pipeline
    core/
      xgboost_model.py
      isolation_forest.py
      kmeans_model.py
      fusion.py
      shap_explainer.py
    advanced/
      autoencoder.py
      evidence.py
      hdbscan_discovery.py
      incident_graph.py
      progression.py
      risk.py
      drift.py
      feedback.py
    api/
    dashboard/
    evaluation/
    utils/
  tests/
  reports/
  docs/
```

Do not commit benchmark datasets, private packet captures, model secrets or real credentials. Provide dataset acquisition instructions and small synthetic fixtures for tests.

## 15. Risk register

| Risk | Mitigation |
|---|---|
| Dataset mismatch between base paper and network project | Explicitly document memory-forensic vs network-flow adaptation |
| Data leakage | Train-only transforms, time/group split, duplicate checks |
| False positives | Validation-calibrated thresholds, review state, ablation |
| Weak unseen-family claims | Leave-one-family-out protocol and clear claim language |
| HDBSCAN clusters not semantically meaningful | Analyst review, stability metrics, no automatic naming |
| Incorrect graph edges | Typed reasons, edge thresholds, ground-truth evaluation |
| SHAP misunderstood as causality | Explain model contribution, not causal truth |
| Feedback poisoning | Verified queue, role controls, champion/challenger, rollback |
| Excessive scope | Core-first milestones; graph neural/federated/real-time optional |

## 16. Final research positioning

**Core contribution:** a hybrid network-flow IDS that combines supervised known-attack classification with benign-trained anomaly detection and behavioural analysis, with explainability and measured decision fusion.

**Advanced proposed contribution:** explanation-grounded incident correlation, where local model explanations and anomaly evidence are structured into shared event representations and used to support suspicious-family discovery and interpretable incident graphs.

The research must establish the usefulness of the combination through baseline comparisons, ablation tests, suitable incident-level ground truth and reproducible evaluation. Do not state that the combination is definitively novel until a systematic literature review has been completed.

## 17. Primary reference

Sendil Vadivu, D.; Niranjani, S.; Chitteti, Sai Bhargav; Kausalya, K.; Narendran Rajagopalan. "Hybrid Zero-Day Malware Detection using XGBoost, Isolation Forest, and K-Means with Explainable AI." 2026 International Conference on Nexus of Digitalization, Intelligence and Applications (ICNDIA), Pune, India, 18-19 September 2026. DOI: [10.1109/ICNDIA68971.2026.11794246](https://doi.org/10.1109/ICNDIA68971.2026.11794246).

The original paper was supplied by the project owner. The exact binary PDF could not be re-exported from the current file workspace while rebuilding this package. `04_Research_Papers/BASE_PAPER_RETRIEVAL_NOTE.md` records this limitation. Do not mistake the included reading notes for the original publisher PDF.
