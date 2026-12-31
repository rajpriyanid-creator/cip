# AI Agent Project Brief - XAI-Sentinel

You are the senior ML engineer and full-stack implementation agent responsible for building **XAI-Sentinel: An Explainable, Adaptive Zero-Day Intrusion Detection and Incident Intelligence System**.

## 0. Non-negotiable project understanding

Build this project in TWO LEVELS:

- **Level 1 - Core Hybrid IDS (priority):** network-flow preprocessing, XGBoost known-attack classification, benign-trained Isolation Forest, K-Means behavioural clustering/distance evidence, calibrated decision fusion and SHAP explanations.
- **Level 2 - Advanced XAI-Sentinel intelligence extension:** benign-trained Autoencoder as optional complementary evidence, Shared Evidence Vector, HDBSCAN suspicious-family discovery, temporal incident graph with edge rationales, explainable incident-risk scoring, drift monitoring and analyst-verified controlled learning.

The core system must work and be evaluated before the advanced layer is added. Do not replace the core algorithms. Do not make federated/collaborative learning, graph neural networks, production real-time deployment or automated blocking mandatory.

## 1. Source-paper and data-domain rule

The project owner supplied the IEEE paper:

"Hybrid Zero-Day Malware Detection using XGBoost, Isolation Forest, and K-Means with Explainable AI" (ICNDIA 2026), DOI 10.1109/ICNDIA68971.2026.11794246.

It uses CIC-MalMem-2022 memory-forensic records (process/handle/service-style features). The project implementation is intended for network-flow datasets such as CICIDS2017, CSE-CIC-IDS2018 and UNSW-NB15. Treat the source paper as a methodological foundation, not an identical experimental setup. Never mix memory-forensic columns with network-flow fields without a deliberate host-telemetry integration.

Do not copy the paper's metrics as project results. The paper reports strong XGBoost/hybrid metrics but also contains inconsistencies in abstract/table/discussion values and feature counts. Independently reproduce and report all project experiments.

## 2. How to work

1. Inspect the existing repository, installed tooling, available compute and current files before changing anything.
2. Write a short implementation plan and identify risks. Do not overwrite existing user code without inspecting it.
3. Establish a reproducible environment and project configuration.
4. Implement small, testable modules with type hints, docstrings and explicit error handling.
5. Add unit tests for every major component and integration tests for the pipeline.
6. Run tests and experiments after each milestone. Fix failures before continuing.
7. Record commands, dataset locations, configuration, package versions, random seeds and experiment outputs.
8. Keep a `PROJECT_STATUS.md` with completed work, evidence, known limitations and next steps.
9. Never claim a feature or metric works unless it has been implemented and tested.
10. Ask the owner only for genuinely missing essentials (such as dataset access or required credentials). Use safe defaults for reversible choices.

## 3. Technical stack

Preferred stack:
- Python 3.11+ (adapt to available environment)
- Pandas, NumPy, Scikit-learn
- XGBoost
- PyTorch for the advanced Autoencoder
- SHAP
- HDBSCAN
- NetworkX
- FastAPI backend (after service logic is stable)
- Streamlit dashboard
- Pytest

Use a lockfile or pinned requirements for reproducibility. Use configuration files for dataset paths, feature mappings, model parameters and thresholds. Do not hard-code local absolute paths.

## 4. Suggested repository structure

```text
xai-sentinel/
  README.md
  PROJECT_STATUS.md
  pyproject.toml or requirements.txt
  configs/
  data/                  # never commit datasets
  artifacts/             # model outputs; document storage policy
  reports/
  docs/
  src/xai_sentinel/
    data/
    features/
    core/
    advanced/
    api/
    dashboard/
    evaluation/
    utils/
  tests/
```

Keep data and large model artifacts out of Git unless repository policy explicitly says otherwise. Provide clear dataset download/acquisition instructions. Never include real sensitive traffic captures or credentials.

## 5. Milestone 0 - Repository and data audit

- Inspect the repository and report existing code, dependencies and tests.
- Identify which datasets are available locally; do not download large data without checking storage and network constraints.
- Read dataset documentation and identify labels, features, class imbalance, duplicate/session risks and licensing.
- Choose one primary dataset for the initial prototype. CICIDS2017 is the proposed default; confirm availability before coding the adapter.
- Create a canonical feature schema and explicit dataset label mapping.
- Create `docs/DATASET_CARD.md` covering source, version, license, feature domain, label mapping and known limitations.

**Verification gate:** the owner can reproduce a small preprocessing run and understands what each row represents (flow/session/record).

## 6. Milestone 1 - Reproducible preprocessing

Implement:
- Dataset adapter interface.
- Schema validation and canonical column names.
- Label mapping with documented unknown/ignored labels.
- Missing-value and infinity handling.
- Duplicate checks.
- Train/validation/test splitting; use time/group/session-aware strategy where supported.
- Fit imputers, encoders, scalers and feature selectors on training data only.
- Persist preprocessing pipeline and feature order.
- Data leakage checks and a small synthetic fixture.

**Verification gate:** deterministic preprocessing, no test leakage, saved split metadata, passing unit tests.

## 7. Milestone 2 - Core XGBoost classifier

- Train multi-class XGBoost for benign plus available attack labels.
- Address imbalance using training-only methods or class weights; document choice.
- Tune on validation only.
- Save class mapping, feature schema, model version and configuration.
- Generate classification report, confusion matrix, macro-F1, per-class F1, precision, recall, PR-AUC where appropriate, MCC and false-positive rate.
- Add predict API that validates feature schema.

**Verification gate:** reproducible baseline metrics and tests for unknown columns, missing features and class-order correctness.

## 8. Milestone 3 - Isolation Forest and K-Means

Isolation Forest:
- Fit primarily on benign training flows.
- Persist score direction and threshold semantics.
- Calibrate threshold on validation data; do not assume contamination=0.1% or any fixed value.
- Report false-positive rate and anomaly recall under documented conditions.

K-Means:
- Scale features appropriately.
- Select K through validation or documented reasoning. K=5 is a source-paper reference, not a fixed requirement.
- Store centroids, cluster ID and distance.
- Calibrate distance thresholds using validation data. A 90th-percentile distance may be investigated as an initial baseline.
- Do not claim K-Means alone is a reliable attack classifier.

**Verification gate:** saved scores, calibrated thresholds, ablation reports and unit tests.

## 9. Milestone 4 - Decision fusion

Implement a transparent fusion component with outcomes such as:
- `KNOWN_ATTACK`
- `SUSPICIOUS_CANDIDATE`
- `LIKELY_BENIGN`
- `REVIEW_REQUIRED`

A high-confidence known class can be labelled known attack. For non-known or uncertain cases, anomaly scores and cluster-distance evidence are evaluated. Conflicting evidence should be preserved as review-required. Retain every individual model score and fusion rationale. Do not call an anomaly a confirmed zero-day.

**Verification gate:** table-driven tests for all combinations and evaluation against individual models.

## 10. Milestone 5 - SHAP explanation

- Implement a SHAP TreeExplainer or suitable supported explainer for the trained XGBoost model.
- Provide local explanation for an event and global summary for a dataset/sample.
- Ensure correct class index, feature order and model version.
- Include explanation stability or perturbation checks.
- Clearly label these as model-feature contributions, not causal proof.
- Do not claim SHAP explains Isolation Forest or K-Means unless a separate method is implemented.

**Verification gate:** repeatable local explanation, known feature mapping, tests for output shape and dashboard rendering.

## 11. Milestone 6 - Unseen-family evaluation

Implement leave-one-attack-family-out evaluation:
1. Select an attack family.
2. Exclude that family from supervised training and threshold selection.
3. Fit anomaly models on benign training flows only.
4. Test against the held-out family and benign/known traffic.
5. Repeat with multiple attack families.
6. Report held-out family recall, benign false-positive rate, confusion and uncertainty.

Protect against duplicate/session leakage. A random stratified split alone is insufficient to support a strong unseen-family claim.

**Verification gate:** automated evaluation script and machine-readable results. State clearly that this evaluates selected unseen attack families, not all real-world zero-days.

## 12. Milestone 7 - Autoencoder extension

- Implement a PyTorch Autoencoder trained primarily on benign training data.
- Persist architecture, state dict, preprocessing version and threshold.
- Produce total and per-feature reconstruction errors.
- Calibrate threshold on validation data.
- Integrate score as an additional signal without removing Isolation Forest.
- Run ablation: core vs core+Autoencoder. Keep the extension only if it adds measurable value.

**Verification gate:** reproducible training/inference, no leakage, ablation report and resource measurement.

## 13. Milestone 8 - Shared Evidence Vector

Define a versioned schema containing, where available:
- event ID and timestamp
- model version and predicted class/probabilities
- SHAP contributions
- Isolation Forest score
- K-Means cluster and centroid distance
- Autoencoder total/per-feature reconstruction error
- model agreement and explanation-stability metadata

Keep source IPs/host identifiers and other contextual metadata separate and privacy-conscious. Normalise evidence features consistently before similarity analysis. Record schema version and feature order. Add serialization and validation tests.

**Verification gate:** schema validation and reproducible evidence generation for sample events.

## 14. Milestone 9 - HDBSCAN discovery

- Apply HDBSCAN to shortlisted suspicious-event vectors.
- Evaluate `min_cluster_size`, `min_samples`, metric and scaling on validation data.
- Report cluster sizes, noise proportion, stability and ARI/NMI only where labels are valid.
- Generate cautious cluster summaries based on measured feature/evidence patterns.
- Do not automatically assign definitive attack-family names.
- Provide analyst labelling and unresolved status.

**Verification gate:** tests on synthetic clusters/noise, repeatability and documented cluster interpretation limitations.

## 15. Milestone 10 - Temporal incident graph

Use NetworkX for the first implementation.

Node types can include suspicious event, host and service when the dataset supports these entities. Edge types may include:
- shared entity
- temporal proximity
- evidence similarity
- rule-based possible stage sequence

Every edge must store type, score, reason/rule ID, timestamp context and evidence references. Do not infer causality from correlation. Handle duplicate events, missing entities, out-of-order events and dense hubs.

**Verification gate:** graph unit tests, deterministic edge creation, readable explanation of why an edge exists and evaluation only where suitable incident-level ground truth is available.

## 16. Milestone 11 - Progression and incident risk

- Implement interpretable temporal rules first.
- Present possible sequence and observed supporting events.
- Do not claim certainty or predict attacker actions as fact.
- Implement factorised incident risk using detection confidence, novelty, anomaly severity, graph relationships, explanation reliability and optional asset criticality/threat intelligence.
- Show each factor's contribution.
- Do not invent unavailable asset or intelligence context.

**Verification gate:** unit tests for score bounds, missing factors, explainability and edge-case event sequences.

## 17. Milestone 12 - Drift monitoring

- Monitor input-feature distributions and model/evidence-score distributions.
- Compare PSI, KS or other appropriate drift methods.
- Distinguish population-wide changes from localised suspicious changes only when supported.
- Drift creates an investigation/review item, not a confirmed attack label.
- Test on controlled synthetic shifts and document detection delay and false alarms.

**Verification gate:** controlled drift experiment and dashboard display.

## 18. Milestone 13 - Analyst feedback and governed retraining

- Add event/incident status: confirmed malicious, benign/false positive, unresolved.
- Store analyst, timestamp, reason, evidence references and model version as appropriate.
- Validate feedback before adding to replay buffer.
- Train candidate model separately.
- Compare champion and candidate using fixed validation/test rules.
- Require human approval before promotion.
- Keep model registry, changelog and rollback.
- Protect feedback/retraining endpoints with authentication/role checks if exposed.

**Verification gate:** end-to-end test proving that a feedback label does not instantly replace the current model.

## 19. Milestone 14 - API and dashboard

Only after core service functions are stable:
- FastAPI endpoints for health, inference, explanation, suspicious families, incidents, drift status and feedback submission.
- Streamlit UI with overview, event investigation, SHAP explanation, anomaly evidence, cluster discovery, incident graph, risk factors, drift status and model versions.
- Use clear labels: candidate/suspicious vs confirmed malicious.
- Show thresholds and model versions.
- Include sample/demo mode and explicit limitations.

**Verification gate:** API tests, dashboard smoke test and demo workflow using public/synthetic data.

## 20. Final validation and deliverables

Required deliverables:
1. Source code and documented repository.
2. Dataset setup instructions and dataset card.
3. Reproducible preprocessing pipeline.
4. Core model training and inference scripts.
5. SHAP explanations.
6. Leave-one-family-out evaluation.
7. Ablation studies.
8. Advanced evidence/cluster/graph modules if implemented.
9. Drift and feedback governance tests if implemented.
10. Streamlit dashboard and FastAPI service if implemented.
11. Architecture diagrams and methodology document.
12. Results report with actual measured metrics only.
13. `PROJECT_STATUS.md` listing implemented, partially implemented and not implemented features.

## 21. Quality and safety rules

- Use only datasets and traffic the project owner is authorised to process.
- Do not scan external networks or generate offensive traffic.
- Do not implement automatic blocking or remediation in the first version.
- Do not store secrets in source code.
- Avoid unsafe deserialisation of untrusted model artifacts; document artifact trust.
- Validate all API input and file paths.
- Do not fabricate metrics, citations, attack labels or dataset access.
- Do not conflate anomaly with confirmed attack, correlation with causation, or SHAP contribution with causality.
- Do not claim novelty without a documented literature review.

## 22. Required working style

Work milestone by milestone. At the start, inspect the repository and give a concise plan. After each milestone, provide:
- files created/changed
- commands run
- tests and results
- actual metrics, if applicable
- known limitations
- next milestone recommendation

Do not proceed past a failing verification gate without reporting and resolving it. Maintain working code rather than producing only notebooks or mock UI. Do not generate fake dashboard data and present it as real inference.

## 23. Final success definition

The project is successful when the core hybrid IDS is reproducible and independently evaluated, the unseen-family experiment is methodologically sound, the system produces understandable SHAP and anomaly evidence, and the advanced layer (where implemented) can discover suspicious behaviour groups and create explainable incident relationships with measurable quality. The system should clearly communicate uncertainty and support analyst investigation rather than claiming autonomous certainty.
