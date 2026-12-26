# failing-banks · paired briefs

## Research · ADR-001

```text
HARVESTED_AT: 2026-12-26T22:48:53.531Z
REPO_DIR: .
CHECKPOINT: git=yes | commit=a40f16a | branch=kaizen/2026-12-26 | tag=v11.1.1-bug-fix | dirty=0
RUNTIME: Node v24.22.3 | Python 3.12.14 | linux x64
NEXT_IDS: ADR-001 | RAIL-01 | CIR-001
RATCHET: none detected
```

**Dispatch** — Work on failing-banks from `a40f16a16e787d29a09d28872a328f33ca6bff2b` and compare the current branch. Measure classifier quality on unseen bank observations. AUC can look excellent when the score or split includes training information.

Identify the authoritative specification or primary source for the disputed behavior. Compare its date, scope, units and exceptions with the pinned implementation. Cite stable URLs, versions and exact sections. State what the evidence cannot establish. Use public concepts only in searches. Never submit repository material to an external service.

**DO NOT REWRITE** — Keep original microdata external. A parse or synthetic comparison does not validate an empirical model. Use disposable inputs and keep generated evidence external to the product tree.

**Experiment** — Add a group by institution split and compare ROC and calibration on an independent holdout. Start with `code/51_auc.R`. Require the following gate. 28 split comparisons reproducible with zero training IDs in holdout rows.

**Reject** a conclusion that omits a control, changes the reference, weakens a limit or skips a prerequisite. Report any contradiction separately.

**Return** one raw Markdown file with evidence, uncertainty, rejected alternatives and a recommendation mapped to CIR-001–CIR-009. Attach raw test output only after removing secrets, machine paths and protected records. Keep it with this project. Do not paste the response into a product file.

## Experiments · ADR-001

```text
HARVESTED_AT: 2026-12-26T22:48:53.531Z
REPO_DIR: .
CHECKPOINT: git=yes | commit=a40f16a | branch=kaizen/2026-12-26 | tag=v11.1.1-bug-fix | dirty=0
RUNTIME: Node v24.22.3 | Python 3.12.14 | linux x64
NEXT_IDS: ADR-001 | RAIL-01 | CIR-001
RATCHET: none detected
```

**Dispatch** — Work on failing-banks from `a40f16a16e787d29a09d28872a328f33ca6bff2b` and compare the current branch. Measure classifier quality on unseen bank observations. AUC can look excellent when the score or split includes training information.

Design a minimal failure and a positive control, then compare against an independent implementation or hand calculation. Repeat cold and warm. Supply commands, fixture hashes, expected and actual results, counts and resource measurements. Do not claim a speedup without comparable outputs.

**DO NOT REWRITE** — Keep original microdata external. A parse or synthetic comparison does not validate an empirical model. Use disposable inputs and keep generated evidence external to the product tree.

**Experiment** — Add a group by institution split and compare ROC and calibration on an independent holdout. Start with `code/51_auc.R`. Require the following gate. 28 split comparisons reproducible with zero training IDs in holdout rows.

**Reject** a conclusion that omits a control, changes the reference, weakens a limit or skips a prerequisite. Report any contradiction separately.

**Return** one raw Markdown file with evidence, uncertainty, rejected alternatives and a recommendation mapped to CIR-001–CIR-009. Attach raw test output only after removing secrets, machine paths and protected records. Keep it with this project. Do not paste the response into a product file.
