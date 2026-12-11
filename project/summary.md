# SPORTSSTATS: AI‑Assisted Basketball Statistics Platform
**Author:** Sydel Ugwu
**Supervisor:** Gregor von Laszewski
**Keywords:** AI‑Assisted Sports Analytics, Cloud Computing, DevOps, FastAPI, SQLite, Logistic Regression, NBA Data, LLM‑Assisted Documentation

## Project Overview
The project provides a reproducible platform for exploring NBA basketball statistics and forecasting team performance using a simple logistic regression model.  It offers a command‑line interface, a FastAPI + Pydantic JSON API, and an interactive web dashboard.  Users can select a team and a points target, then see how often the team exceeds that target and compare a data‑driven model against historical and constant‑baseline forecasts.  The prototype demonstrates end‑to‑end data ingestion, model training, evaluation (Brier score), and visualisation, serving as a case study in cloud‑native data science and AI‑assisted analytics.

## Cloud Computing
Three cloud categories required by the assignment are exercised:
* **Multipass** – local VM used for primary development and CI testing.
* **Jetstream2** – OpenStack instance (Ubuntu 24.04) for remote deployment and validation.
* **Amazon EC2** – public‑cloud VM (t3.micro) used for additional verification and performance benchmarking.
The repository includes `cloudmesh‑ai` integration (`cmx vm` commands) that plans and runs VMs on each cloud, enabling reproducible provisioning and smoke‑test verification across environments.

## DevOps
Automation is driven by a comprehensive **Makefile** that groups commands for installation, testing, demo generation, deployment, and documentation.  The CI pipeline (`.github/workflows/publish.yml`) builds the MkDocs site on each push to `main`.  Automated tests (34 unit and HTTP integration tests) are executed via `make test`, and a pre‑commit secret scan (`make precommit`) enforces code hygiene.  Docker is not required for the core application, but the CI‑enabled workflows guarantee that the code base builds, tests, and publishes documentation reproducibly.

## AI
AI assistance was employed during development for code review, documentation polishing, and prompt‑engineering.  The disclosed LLMs include **Google Gemini**, the **Jetstream2 LLM (Gemma‑4‑31b‑it)** accessed through VS Code Cline, and earlier **OpenAI** usage for dataset formatting.  All AI‑generated artefacts are tracked in the repository’s `ai-usage.md` and were validated against the test suite, ensuring that AI contributions do not introduce functional regressions.

## Cross‑Domain Integration
The project tightly couples cloud provisioning, DevOps automation, and AI‑assisted development:
* **Cloud:** `cmx vm` abstracts Multipass, Jetstream2, and AWS EC2, enabling one‑command deployment of the FastAPI service and its SQLite backend.
* **DevOps:** Makefile targets automate end‑to‑end workflows (install → test → demo → start → doc), while GitHub Actions publish the MkDocs site on every commit.
* **AI:** LLMs were used to review code, generate documentation, and assist in model‑parameter selection, illustrating how AI can accelerate cloud‑native data‑science projects without altering runtime behaviour.

## References
- Repository URL: [https://github.com/cloudmesh-ai-luc/sugwu123](https://github.com/cloudmesh-ai-luc/sugwu123)  
- Report URL: [https://github.com/cloudmesh-ai-luc/sugwu123/blob/main/docs/project/project.md](https://github.com/cloudmesh-ai-luc/sugwu123/blob/main/docs/project/project.md)  
- Documentation/Manual URL: [https://cloudmesh-ai-luc.github.io/sugwu123/](https://cloudmesh-ai-luc.github.io/sugwu123/)