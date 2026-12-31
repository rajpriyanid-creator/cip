# Base IEEE Paper - Retrieval Note

**Paper title:** Hybrid Zero-Day Malware Detection using XGBoost, Isolation Forest, and K-Means with Explainable AI  
**Authors:** D. Sendil Vadivu; S. Niranjani; Chitteti Sai Bhargav; K. Kausalya; Narendran Rajagopalan  
**Conference:** 2026 International Conference on Nexus of Digitalization, Intelligence and Applications (ICNDIA)  
**Location/date:** Pune, India, 18-19 September 2026  
**DOI:** https://doi.org/10.1109/ICNDIA68971.2026.11794246

## Availability note

The project owner supplied the full six-page IEEE PDF earlier in the conversation. The document was reviewed and its main architecture, dataset description, reported comparison table, conclusion and references were extracted. During a later package rebuild, the file service did not make the original PDF bytes available for download/materialisation. This package therefore does not contain the original publisher PDF. `Base_Paper_Reading_Notes.pdf` is a newly created summary/reading aid, not a replacement or reproduction of the IEEE publication. Add the original PDF here when it is available locally.

## Key points extracted from the supplied paper

- Hybrid supervised/unsupervised design: XGBoost, Isolation Forest and K-Means.
- SHAP is used for feature-level explanation of the supervised model.
- The dataset is CIC-MalMem-2022, a memory-forensic malware dataset, not network-flow telemetry.
- Paper describes 58,596 samples, including 29,298 benign and 29,298 harmful samples, and memory artefacts such as process, handle and service statistics.
- The paper describes hierarchical decision fusion: known malware is identified by XGBoost; otherwise unsupervised checks evaluate suspicious behaviour.
- K-Means configuration described in the paper: five clusters and a 90th-percentile distance threshold.
- The paper's comparison table reports hybrid precision 0.9999, recall 0.9207 and F1-score 0.9569. These are paper-reported figures, not XAI-Sentinel results.
- The paper contains some inconsistencies across abstract, discussion and table values. Reproduce all metrics independently.

## Adaptation rule for XAI-Sentinel

Retain the algorithmic roles, but adapt the feature pipeline and experiments to network-flow datasets such as CICIDS2017, CSE-CIC-IDS2018 and UNSW-NB15. Do not mix memory-forensic features with network-flow features without a deliberate multimodal design.
