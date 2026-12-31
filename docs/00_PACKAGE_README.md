# XAI-Sentinel Complete Project Package

This package contains the project definition, research methodology, AI-coding-agent brief, architecture diagram and base-paper reading notes.

## Package contents

- `01_Project_Description.txt` - full copy-ready project description.
- `02_Full_Research_Documentation.md` - detailed background, architecture, methods, datasets, evaluation, novelty positioning, risks and implementation plan.
- `03_AI_Agent_Instructions/XAI_Sentinel_AI_Agent_Project_Brief.md` - standalone implementation instructions for an AI coding agent.
- `04_Research_Papers/BASE_PAPER_RETRIEVAL_NOTE.md` - bibliographic details and an explicit note about source-PDF availability.
- `04_Research_Papers/Base_Paper_Reading_Notes.pdf` - structured reading notes about the supplied IEEE paper. **This is not the original publisher PDF.**
- `05_Architecture/XAI_Sentinel_Architecture.mmd` - editable Mermaid architecture source.
- `05_Architecture/Architecture_Explanation.md` - stage-by-stage explanation.

## Important source-file note

The original IEEE paper was available earlier in this conversation and its content was reviewed. While rebuilding this ZIP, the file service did not provide a downloadable copy of the original PDF bytes. To avoid misrepresenting a recreated document as the original publication, the package includes reading notes and the DOI instead of claiming to contain the publisher PDF. Add your original uploaded PDF to `04_Research_Papers/` when available.

**Base paper:** D. Sendil Vadivu et al., "Hybrid Zero-Day Malware Detection using XGBoost, Isolation Forest, and K-Means with Explainable AI," 2026 International Conference on Nexus of Digitalization, Intelligence and Applications (ICNDIA), DOI: [10.1109/ICNDIA68971.2026.11794246](https://doi.org/10.1109/ICNDIA68971.2026.11794246).

## How to use

1. Read `01_Project_Description.txt` for the formal description.
2. Read `02_Full_Research_Documentation.md` for technical understanding and research planning.
3. Open the project repository in your coding environment.
4. Give `03_AI_Agent_Instructions/XAI_Sentinel_AI_Agent_Project_Brief.md` to the AI coding agent as its primary project brief.
5. Ask the agent to inspect the existing repository and complete milestones in order, with tests and verification gates.
6. Keep the core IDS as the priority. Add advanced XAI-Sentinel components only after the core system has measured results.

## Project hierarchy

- **Level 1 - Core Hybrid IDS:** XGBoost + Isolation Forest + K-Means + SHAP + decision fusion.
- **Level 2 - Advanced XAI-Sentinel:** Autoencoder evidence + Shared Evidence Vector + HDBSCAN + temporal incident graph + risk scoring + drift monitoring + controlled analyst feedback.
- **Future:** federated/collaborative learning, graph neural networks and production deployment.

## Claim discipline

Do not claim that anomalous activity is a confirmed zero-day attack. Do not claim that graph correlation proves causation. Do not claim that SHAP establishes causal reasons. Do not copy performance metrics from the base paper as XAI-Sentinel results. Clearly distinguish planned, implemented and experimentally verified features.
