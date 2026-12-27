# failing-banks · Second Kaizen review

Reviewed `35e7d481433e60b909fb31e620d75c82b3ea4a6d` on `kaizen/2026-12-26`. The first review logged **STATIC** for its selected check. This review records **PASS** for the scope below.

## Evidence

Added optional holdout_bank_ids to RunModelGD. All 28 synthetic comparisons across seven specifications, fixed and expanding windows, and two gap policies passed. Independently filtered fits matched 168 annual prediction sets. Rank AUC and mean calibration errors agreed. No scored bank was in OOS training.

## Discriminating controls

The old function rejected the argument. Perturbing all held-out labels now leaves grouped expanding scores unchanged while altering the time-only scores. Five invalid split requests were rejected.

## Reproduction

Run from a clean temporary checkout with the stated dependencies. Preserve the original inputs and earlier review records.

```sh
Rscript --vanilla .kaizen/20261227/test_holdout.R
```

## Open scope

Synthetic panel only. Provide dplyr, pROC and sandwich. The in-sample fit still describes all test years. Split selection, mature labels and empirical performance require separate evaluation.

This is a scoped engineering check. The original data, application, device and release gates still apply. No metric limit was relaxed.
