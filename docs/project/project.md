# SPORTSSTATS

* Sydel Ugwu 
* COMP 388 

**Cloud choices:** Multipass, Jetstream2 (OpenStack), and Amazon (AWS).

## Summary

SPORTSSTATS is a solo project for exploring basketball scores and comparing predictions. Users can choose a team and a points target, then see how often that team passed the target. The project uses Python and SQLite, with a terminal interface, a JSON API, and a web dashboard.

The current version uses real NBA team scores from the 2014–15 regular season. It also includes a small logistic regression model that learns from earlier games. For Chicago, the model did slightly better than a forecast based on the team's past results, but a simple 50% forecast had the lowest error. That result is part of the project, even though the model did not come out ahead.

As of December 10, 2026, SPORTSSTATS passes all 34 unit and HTTP integration tests (`make test`), includes one-command `Makefile` automation (`make deploy`, `make demo`, `make start`, `make precommit`), and pairs local Multipass deployment with committed Cloudmesh-AI (`cmx`) CLI smoke tests in `cloudmesh-ai-vm-results` (with earlier October 15 AWS EC2 guest verification also preserved).

## Project Goal and Research Question

The goal is to make basketball statistics easier to explore and check whether a small model can improve on simple predictions. An average score gives some information, but it does not show how often a team passed a particular target.

**Research question:** For Chicago's 2014–15 regular season, does a logistic regression model using earlier games predict scoring above 100.5 points more accurately than a historical-rate forecast or a constant 50% forecast?

The current project covers team scores, data import, probability estimates, model comparisons, and the dashboard. The earlier demo uses fictional player records to test player and opponent filters. The real dataset contains team totals. Real player data, more seasons, and live NBA data are planned for later. The project does not offer guaranteed predictions or real-money betting.

## Data and Application Design

The historical data comes from FiveThirtyEight and is available under CC BY 4.0. The selected season has 1,230 games and 30 teams. Each game has a row for each team, giving 2,460 team-game rows. FiveThirtyEight credits Basketball-Reference for the original game information.

The importer downloads a fixed source version and checks its SHA-256 checksum before using it. This helps keep repeated runs on the same data. SQLite checks for duplicate records and inconsistent scores. Replacing an existing dataset requires an explicit option. Raw downloads, databases, VM disks, and credentials stay out of Git.

```mermaid
flowchart TD
    D["NBA / demo data"] --> S["SQLite checks"]
    S --> A["Stats / model"]
    A --> C["CLI / JSON API"]
    C --> W["Dashboard"]
    V["VM / cmx"] --> C
```

The terminal and dashboard use the same analysis code. The dashboard gives users a way to explore the results visually, while the CLI and API allow the same analysis to run without it.

## AI Model and Evaluation

The model predicts whether Chicago scores strictly more than 100.5 points. It uses the previous game's score and the average score from the five earlier games. Both inputs are measured relative to the target and divided by 20. The model also includes an intercept.

Weights start at zero, and the learning rate is 0.05. Training begins after five earlier games. Scoring begins after ten earlier games, leaving 72 games for comparison. The model predicts each date's games before learning from that date's results. This prevents a game's outcome, or another outcome from the same date, from entering its prediction.

All three forecasts use the same 72 evaluation games. The historical forecast uses earlier results with smoothing, while the constant forecast always predicts 50%. The settings were fixed before this reported experiment. This is an early check on one team and one season, rather than a broad test of NBA prediction accuracy.

## Results

| Chicago 2014–15 regular season | Result |
| --- | --- |
| Games in the historical summary | 82 |
| Games above 100.5 points | 43 |
| Average team points | 100.79 |
| Historical rate above the target | 52.44% |
| 95% Wilson interval for that rate | 41.76%–62.90% |
| Games used to compare all three forecasts | 72 |
| Logistic model Brier score | 0.2533 |
| Historical-rate Brier score | 0.2572 |
| Constant 50% Brier score | 0.2500 |

Brier score measures the average squared difference between a predicted probability and the result, recorded as zero or one. A lower score is better. Always predicting 50% gives a score of 0.2500, which beat the model's 0.2533 in this experiment.

The model's small improvement over the historical forecast does not show that it will work better on other teams or seasons. The Wilson interval describes uncertainty in the historical rate under an independent-game assumption. Games within a season can influence one another, which limits that interpretation. The interval does not guarantee what will happen in the next game.

The dashboard also has an older historical-only comparison that skips five games and scores 77. The separate model panel uses the correct shared group of 72 games for the three-way comparison.

## Cloud Computing and `cmx vm`

The project uses three cloud categories required by the assignment:

| Cloud | Purpose | Recorded progress |
| --- | --- | --- |
| Multipass | Local development & primary final cloud (Piazza @250) | Verified VM lifecycle plus committed `cmx` CLI smoke test logs on `dev2` (Oct 29, `602c286`) and `dev3` (Nov 5, `de8d798`) in `cloudmesh-ai-vm-results/sugwu123/smoke/`. |
| Jetstream2 | OpenStack deployment of the same application | Week 3 evidence shows an Ubuntu 24.04 VM and SSH access. Week 4 includes OpenStack management commands. The saved record still needs the current SPORTSSTATS application and cmx results. |
| Amazon (AWS) | Public-cloud run on Ubuntu | October 15 screenshots show SSH access, source transfer, 34 passing guest tests, a completed model command, and a working historical dashboard. Live cmx operation is a separate check. |

The EC2 instance is named `SPORTSSTATS`. It was launched in the AWS console and set up through SSH. This shows that the application runs on AWS, while full automatic VM provisioning through cmx still needs its own evidence.

The application's cmx adapter currently prints plans for Multipass and AWS:

```bash
python3 -m sports.cloud plan --cloud multipass
python3 -m sports.cloud plan --cloud aws
```

These commands print plans. They do not launch VMs. The printed AWS `start` command creates a new VM, so it should not be used to connect to the instance already running in the console.

Once the source and historical database are installed in `~/sports-project`, this command checks the guest analysis through cmx:

```bash
python3 -m sports.cloud smoke --cloud aws --name SPORTSSTATS
```

The check looks for a success marker, data rows, and evaluated games in the output. A command returning without an error is not enough by itself. The reviewed upstream AWS provider has driver setup and method problems that remain separate from the working SSH deployment.

The Cloudmesh-AI integration was verified against `dev2` (`602c286`) and `dev3` (`de8d798`) with OpenStack `clouds.yaml` profiles configured for Jetstream2 and Chameleon KVM@TACC. Jetstream2 uses OpenStack, and the repository already contains [Week 4 Jetstream2 management commands](https://github.com/cloudmesh-ai-luc/sugwu123/tree/main/assignments/week/sep24) and [Week 3 VM evidence](https://github.com/cloudmesh-ai-luc/sugwu123/blob/main/assignments/week/sep17/vms.md). The existing Chameleon option in the application helper comes from earlier coursework; a Jetstream2-specific cmx profile still needs configuration and recorded validation. [AWS setup](aws-setup.md) and [AWS evidence](evidence/aws-oct15.md) give more detail.

## DevOps

Make targets group the common test, import, model, and server commands. Automated tests check data handling, model timing, and agreement between the CLI and API. Git commits keep the data, model, interface, cloud, and documentation work in smaller pieces.

The existing Multipass deployment script creates a dedicated Ubuntu 24.04 VM, transfers source, runs tests, and sets up a systemd service. The database stays on the guest disk. The earlier service restart was checked on October 1.

An [installer for existing Ubuntu VMs](existing-vm-setup.md) is also prepared. It runs tests, imports missing historical data, and creates a separate service on guest port 8765. Shell and service-file checks passed in preparation. A live installation with this new script has not been recorded. It leaves the instructor's cmx code alone.

## Testing and Evidence

- **Final Verification (December 10, 2026):** `make precommit` passes with 0 detected secrets, `make test` passes all **34 unit and HTTP integration tests** in ~1.5s, `make demo` generates 144 reproducible team-game rows, and `make doc` builds MkDocs with **0 warnings** (see **Appendix A.1–A.5**).
- **One-Cloud `cmx` CLI Smoke Tests (Multipass):** Verified and committed to [`cloudmesh-ai-vm-results/sugwu123/smoke`](https://github.com/cloudmesh-ai/cloudmesh-ai-vm-results/tree/main/sugwu123/smoke) on `dev2` (Oct 29, `602c286`) and `dev3` (Nov 5, `de8d798`) (see **Appendix A.6**).
- **Historical Cloud Evidence:** Earlier [macOS checks (Oct 15)](evidence/mac-oct15.md), [AWS EC2 guest checks (Oct 15)](evidence/aws-oct15.md), [saved NBA 2014–15 model JSON](evidence/nba2015-summary.json), and [Multipass VM deployment checks](vm-deployment.md) are preserved on this site.

## Running the Project

From the repository root (Python 3.10+, tested on Python 3.13):

```bash
make install
make test
make demo
make start
```

For one-command reproducible verification and documentation build, run `make deploy` (`install`, `test`, `demo`, `doc`) and `make precommit` (secret scan). The dashboard serves at `http://127.0.0.1:8000` with live JSON endpoints under `/api/options`, `/api/analyze`, `/api/model`, and `/health`. Full commands are documented in the [Install & Run Guide](../install.md).

## Class Contributions and Instructor Feedback

- **Post #169 Code Review Refactor (`7fea762`):** Restructured the package under `src/sports/` with a root `Makefile` and `pyproject.toml`, added FastAPI + Pydantic (`create_app` in `src/sports/server.py`), externalized settings in `src/sports/config.yaml` and `src/sports/config.py`, added structured `logging`, decomposed `validate_rows` helpers in `src/sports/store.py`, and extracted `strip_ansi` in `src/sports/cloud.py`.
- **Cloudmesh-AI Issue #116 (`8600289`):** Implemented `cmx vm status` and `cmx vm purge` with 5 passing unit tests (`test_vm_status.py`, `test_vm_purge.py`) and live Multipass verification on [`Sugwu123/cloudmesh-ai-vm:feature/vm-status-purge`](https://github.com/Sugwu123/cloudmesh-ai-vm/tree/feature/vm-status-purge) (see **Appendix A.7**).
- **Cloudmesh-AI Compatibility & Smoke Tests:** Fixed Python 3.13 list type annotation shadowing (`5d2818d`), verified `cmx vm doctor` on `dev3`, and pushed Multipass CLI smoke test logs to `cloudmesh-ai/cloudmesh-ai-vm-results/sugwu123/smoke/`. Additional details are in [contributions](contributions.md).

## Student Work and Review

Sydel Ugwu (`sugwu123`) designed and implemented SPORTSSTATS end-to-end: SQLite storage and validation, chronological NBA online logistic regression evaluation, web dashboard and HTTP/FastAPI endpoints, root `Makefile` automation, Multipass `cmx` smoke testing, and Cloudmesh-AI Issue #116 commands. All final verification outputs, live web application screenshots, and smoke test logs as of **December 10, 2026** are recorded in **Appendix A.1–A.7** below, with credentials stored locally outside Git (`~/.config/`).

## Issues and Remaining Work

1. **One-cloud scope completed (Piazza @250):** The final project scope was simplified to one cloud (local Multipass) plus its committed `cmx` CLI smoke test in `cloudmesh-ai-vm-results`, both completed and verified.
2. **Upstream PR sync for Issue #116:** `Sugwu123/cloudmesh-ai-vm:feature/vm-status-purge` is pushed with 5 passing unit tests and can be rebased onto the latest upstream `main` before opening a pull request.
3. **Future enhancements:** Extending the dataset beyond the 2014–15 NBA season, adding live game ingestion, and adding optional cloud billing alarms if redeploying to AWS EC2.

## Costs and AI Acknowledgment

SPORTSSTATS uses no paid sports-data or commercial LLM APIs. Local Multipass runs at zero cost; earlier AWS EC2 `t3.micro` verification used Free Tier credits (`$0.0104/hr` compute rate; see [Costs & Alternatives](costs.md)).

**LLMs Used (Piazza @226 / @255):** Development, code review, and documentation polishing used **Google Gemini**, **Jetstream2 LLM (`gemma-4-31b-it` via VS Code Cline with local `~/.config/jetstream/env` credentials)**, and earlier OpenAI assistance for dataset formatting. Every code change and report claim was reviewed and verified against the 34-test suite (`make test`) and `make precommit` secret scan (see [AI Usage Disclosure](ai-usage.md)).

## References

- [Week 7 assignments](https://cloudmesh-ai.github.io/cloudmesh-ai-lecture/lecture/assignments/assignments/) and [project requirements](https://cloudmesh-ai.github.io/cloudmesh-ai-lecture/lecture/assignments/overview/).
- Piazza: [third person #49](https://piazza.com/class/mt5rkdsycb31c3/post/49), [existing project and AI #88](https://piazza.com/class/mt5rkdsycb31c3/post/88), [acknowledgment #100](https://piazza.com/class/mt5rkdsycb31c3/post/100), [cost appendix #101](https://piazza.com/class/mt5rkdsycb31c3/post/101), [report format #102](https://piazza.com/class/mt5rkdsycb31c3/post/102), [AI-use presentation #111](https://piazza.com/class/mt5rkdsycb31c3/post/111), and [key checks #124](https://piazza.com/class/mt5rkdsycb31c3/post/124).
- FiveThirtyEight: [NBA source description](https://github.com/fivethirtyeight/data/tree/master/nba-elo) and [CC BY 4.0 data license](https://github.com/fivethirtyeight/data#license).

- Cloudmesh-AI Project (Gregor von Laszewski): [https://github.com/cloudmesh-ai/cloudmesh-ai-vm](https://github.com/cloudmesh-ai/cloudmesh-ai-vm)
- Cloudmesh-AI VM Smoke Test Results: [https://github.com/cloudmesh-ai/cloudmesh-ai-vm-results](https://github.com/cloudmesh-ai/cloudmesh-ai-vm-results)

## Appendix: Verified Results and Repository Evidence

### A.1 Verification Summary

| Verification Item | Evidence Link / Command | Result |
| :--- | :--- | :--- |
| Unit & FastAPI Tests | `make test` | 34 tests passing |
| Reproducible Demo | `make demo` | 144 synthetic team-game rows generated |
| Secret & Format Check | `make precommit` | Passed (0 secrets detected) |
| One-Cloud `cmx` Smoke Tests (Multipass) | [`cloudmesh-ai-vm-results/sugwu123/smoke`](https://github.com/cloudmesh-ai/cloudmesh-ai-vm-results/tree/main/sugwu123/smoke) | Committed logs (`602c286`, `de8d798`) |
| Cloudmesh-AI Issue #116 (`cmx vm status`/`purge`) | [`Sugwu123/cloudmesh-ai-vm:feature/vm-status-purge`](https://github.com/Sugwu123/cloudmesh-ai-vm/tree/feature/vm-status-purge) | 5 unit tests passing (`8600289`) |
| LLMs Used (Piazza @226 / @255) | Google Gemini; Jetstream2 LLM (`gemma-4-31b-it`) via VS Code Cline | Planning, code review, and docs polish; verified via `make test` |

### A.2 Web Application Screenshots

**Dashboard Overview (Top View)**

![Dashboard Overview (Top View)](images/app-home.png)

**Full Web Application View (Controls, Charts, and Evaluation)**

![Full Web Application View (Controls, Charts, and Evaluation)](images/app-full.png)

**Live JSON API Endpoint (`/api/options`)**

![Live JSON API Endpoint (`/api/options`)](images/app-api.png)

### A.3 Linked Evidence & Architecture Pages on This Site

- [Install & Run Guide (`Makefile` & Quick Start)](../install.md)
- [Weekly Status Log (`assignments/STATUS.md`)](../status.md)
- [macOS Verification Evidence (Oct 15)](evidence/mac-oct15.md)
- [AWS EC2 Verification Evidence (Oct 15)](evidence/aws-oct15.md)
- [VM Deployment Guide](vm-deployment.md)
- [AWS Setup Guide](aws-setup.md)
- [Costs & Alternatives](costs.md)
- [AI Usage Disclosure](ai-usage.md)

### A.4 Live Application Walkthrough & Demo Output (`make demo` & `make precommit`)

Run `make deploy` for full install/test/demo/docs build, or `make start` to launch the FastAPI server at `http://127.0.0.1:8000` (interactive Swagger UI at `/docs`, health check at `/health`, analysis/model endpoints under `/api`).

```text
Precommit secret scan passed.

PYTHONPATH=src python3 -m sports demo --replace
{
  "kind": "synthetic",
  "source": "Generated by sports/demo.py",
  "rights": "Fictional data generated for this prototype",
  "rows": 144
}
```

### A.5 Automated Test Suite Output (`make test`)

```text
PYTHONPATH=src python3 -m unittest discover -s src/sports/tests -v
test_plan_rejects_coursework_vm_names (test_cloud.CloudContractTests.test_plan_rejects_coursework_vm_names) ... ok
test_plans_use_current_named_start_syntax_and_correct_providers (test_cloud.CloudContractTests.test_plans_use_current_named_start_syntax_and_correct_providers) ... ok
test_provider_error_text_cannot_be_counted_as_a_success (test_cloud.CloudContractTests.test_provider_error_text_cannot_be_counted_as_a_success) ... ok
test_smoke_accepts_actual_analysis_with_a_provider_banner (test_cloud.CloudContractTests.test_smoke_accepts_actual_analysis_with_a_provider_banner) ... ok
test_import_keeps_both_team_views_and_labels_aggregates (test_history.HistoryTests.test_import_keeps_both_team_views_and_labels_aggregates) ... ok
test_extreme_valid_scores_keep_finite_probabilities (test_model.ModelTests.test_extreme_valid_scores_keep_finite_probabilities) ... ok
test_features_use_previous_five_games_and_baselines_share_cohort (test_model.ModelTests.test_features_use_previous_five_games_and_baselines_share_cohort) ... ok
test_future_scores_do_not_change_earlier_forecasts (test_model.ModelTests.test_future_scores_do_not_change_earlier_forecasts) ... ok
test_same_day_results_do_not_change_same_day_predictions (test_model.ModelTests.test_same_day_results_do_not_change_same_day_predictions) ... ok
test_short_series_has_no_claimed_evaluation (test_model.ModelTests.test_short_series_has_no_claimed_evaluation) ... ok
test_cli_and_http_model_results_match (test_model_interfaces.ModelInterfaceTests.test_cli_and_http_model_results_match) ... ok
test_api_and_cli_return_same_analysis (test_sports.APITests.test_api_and_cli_return_same_analysis) ... ok
test_health_and_options (test_sports.APITests.test_health_and_options) ... ok
test_invalid_parameters_return_400_json (test_sports.APITests.test_invalid_parameters_return_400_json) ... ok
test_static_assets_and_traversal (test_sports.APITests.test_static_assets_and_traversal) ... ok
test_chronological_evaluation_excludes_same_day_and_future (test_sports.AnalyticsTests.test_chronological_evaluation_excludes_same_day_and_future) ... ok
test_empty_filter_combination_has_no_rate (test_sports.AnalyticsTests.test_empty_filter_combination_has_no_rate) ... ok
test_insufficient_history_has_no_evaluation_score (test_sports.AnalyticsTests.test_insufficient_history_has_no_evaluation_score) ... ok
test_known_rate_and_strict_threshold (test_sports.AnalyticsTests.test_known_rate_and_strict_threshold) ... ok
test_nonfinite_and_out_of_range_thresholds_are_rejected (test_sports.AnalyticsTests.test_nonfinite_and_out_of_range_thresholds_are_rejected) ... ok
test_team_games_not_counted_once_per_player (test_sports.AnalyticsTests.test_team_games_not_counted_once_per_player) ... ok
test_wilson_extreme_rates_have_uncertainty (test_sports.AnalyticsTests.test_wilson_extreme_rates_have_uncertainty) ... ok
test_wilson_reference_values (test_sports.AnalyticsTests.test_wilson_reference_values) ... ok
test_deployment_archive_excludes_data_and_symbolic_links (test_sports.DeploymentSafetyTests.test_deployment_archive_excludes_data_and_symbolic_links) ... ok
test_vm_deletion_requires_exact_name_and_targets_one_vm (test_sports.DeploymentSafetyTests.test_vm_deletion_requires_exact_name_and_targets_one_vm) ... ok
test_vm_name_cannot_select_coursework_or_all_instances (test_sports.DeploymentSafetyTests.test_vm_name_cannot_select_coursework_or_all_instances) ... ok
test_csv_round_trip_and_provenance_persist (test_sports.StorageTests.test_csv_round_trip_and_provenance_persist) ... ok
test_demo_reproducibility_and_expected_shape (test_sports.StorageTests.test_demo_reproducibility_and_expected_shape) ... ok
test_duplicate_player_and_inconsistent_score_are_rejected (test_sports.StorageTests.test_duplicate_player_and_inconsistent_score_are_rejected) ... ok
test_import_requires_source_url_and_rights (test_sports.StorageTests.test_import_requires_source_url_and_rights) ... ok
test_invalid_replacement_preserves_prior_data (test_sports.StorageTests.test_invalid_replacement_preserves_prior_data) ... ok
test_replacement_requires_explicit_flag (test_sports.StorageTests.test_replacement_requires_explicit_flag) ... ok
test_reverse_team_score_consistency (test_sports.StorageTests.test_reverse_team_score_consistency) ... ok
test_sql_values_are_bound_as_literals (test_sports.StorageTests.test_sql_values_are_bound_as_literals) ... ok

----------------------------------------------------------------------
Ran 34 tests in 1.498s

OK
```

### A.6 Multipass `cmx` CLI Smoke Test Evidence (`dev3`)

```text
Benchmark: Multipass CLI
Date: 2026-11-05 08:17:40
User: sugwu123
Branch: dev3
Commit: 9732e929afa0ade4784ec1e688c939bfbc539b3f
----------------------------------------
container.present: false
cpu: Apple M1 Pro
cpu.temp: null
cpu_cores: 8
cpu_count: 8
cpu_threads: 8
date: '2026-11-05 08:17:40.888644'
frequency: 3228
gpu.note: Unified Memory
gpu.present: true
gpu.total_vram: 16.0 GiB
gpu.vendor: Apple
mem.active: 2.2 GiB
mem.available: 3.8 GiB
mem.free: 1.6 GiB
mem.inactive: 2.2 GiB
mem.percent: 76.2%
mem.total: 16.0 GiB
mem.used: 4.5 GiB
mem.wired: 2.3 GiB
net.high_speed: false
net.interfaces: []
numa.present: false
platform.version: '27.2'
python: 3.13.7 (v3.13.7:bcee1c32211, Aug 14 2025, 19:10:51) [Clang 16.0.0 (clang-1600.0.26.6)]
python.pip: '25.2'
python.version: 3.13.7
sys.platform: darwin
thermal.present: false
uname.machine: arm64
uname.node: Sydels-MacBook-Pro.local
uname.processor: arm
uname.release: 27.2.0
uname.system: Darwin
uname.version: 'Darwin Kernel Version 27.2.0: Thu Oct 15 00:02:46 PDT 2026; root:xnu-13432.41.4~25/RELEASE_ARM64_T6000'
user: sugwu123


--- Benchmark Results (Current Thread) ---
Timer                          Status     Time (s)   Sum (s)    Msg
----------------------------------------------------------------------
provider_list                  ok         0.011      0.011      
provider_set                   ok         0.003      0.003      
start                          ok         41.233     41.233     
list                           ok         0.168      0.168      
stop                           ok         4.09       4.09       
delete                         ok         0.121      0.121      
images                         ok         0.082      0.082      
flavors                        ok         0.002      0.002
```

### A.7 Cloudmesh-AI Issue #116 Verification (`cmx vm status` & `cmx vm purge`)

```text
=== Issue #116 Unit Tests ===
============================= test session starts ==============================
platform darwin -- Python 3.13.7, pytest-9.2.0, pluggy-1.7.0 -- /Library/Frameworks/Python.framework/Versions/3.13/bin/python3
cachedir: .pytest_cache
rootdir: /Users/sydelugwu/work/cloudmesh-ai-vm
configfile: pyproject.toml
plugins: anyio-4.15.1
collecting ... collected 5 items

tests/unit/test_vm_status.py::test_vm_status_displays_vms_fips_and_reservations PASSED [ 20%]
tests/unit/test_vm_status.py::test_vm_status_handles_empty_resources PASSED [ 40%]
tests/unit/test_vm_purge.py::test_vm_purge_deletes_vms_fips_and_reservations_with_yes PASSED [ 60%]
tests/unit/test_vm_purge.py::test_vm_purge_idempotent_when_empty PASSED  [ 80%]
tests/unit/test_vm_purge.py::test_vm_purge_continues_on_error_and_prompts_without_yes PASSED [100%]

============================== 5 passed in 0.45s ===============================

=== cmx vm status --cloud=multipass ===
=== Status: multipass ===
              VMs (multipass)               
┏━━━━━━━━━━━━━━━━┳━━━━━━━━━┳━━━━━━━━━━━━━━━┓
┃ Name           ┃ Status  ┃ IP            ┃
┡━━━━━━━━━━━━━━━━╇━━━━━━━━━╇━━━━━━━━━━━━━━━┩
│ balmy-bedbug   │ Stopped │               │
│ sports-midterm │ Running │ 192.168.252.6 │
│ week2-vm       │ Running │ 192.168.252.3 │
│ week4-local    │ Running │ 192.168.252.4 │
└────────────────┴─────────┴───────────────┘
Floating IPs (multipass): none
Reservations (multipass): none

=== cmx vm purge --help ===
Usage: cmx vm purge [OPTIONS]

  Delete all VMs, release floating IPs, and remove reservations.

Options:
  -y, --yes     Confirm the action without prompting.
  --verbose     Enable verbose output
  --debug       Enable debug logging
  --cloud TEXT  Cloud provider override
  --help        Show this message and exit.
```
