# XAI-Sentinel Architecture Explanation

## Level 1 - Core Hybrid IDS

Network traffic is converted into structured flow records. XGBoost predicts known attack classes and SHAP explains its predictions. Samples not confidently recognised as known attacks are evaluated using a benign-trained Isolation Forest and K-Means behavioural/centroid-distance analysis. Decision fusion generates a known-attack, suspicious-candidate, likely-benign or review-required outcome.

## Level 2 - Advanced Incident Intelligence

The core evidence and optional Autoencoder reconstruction errors are normalised into a versioned Shared Evidence Vector. HDBSCAN groups shortlisted suspicious events into candidate behavioural families. A temporal graph connects events only when documented entity, temporal, evidence-similarity or rule-sequence criteria are met. Progression rules and a factorised incident-risk score help analysts investigate connected events.

## Cross-cutting controls

Drift monitoring tracks changes in features, scores and cluster populations. Analyst feedback is verified and queued. A candidate model must pass evaluation and receive approval before promotion; model versions and rollback are retained.

## Interpretation cautions

An anomaly is a candidate, not proof of attack. A graph edge is a relationship hypothesis, not proof of causality. SHAP describes model feature contributions, not causal truth. An unseen-family benchmark does not guarantee detection of all real-world zero-days.
