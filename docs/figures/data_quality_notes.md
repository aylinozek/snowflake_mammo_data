# Data quality notes

| Check | Result |
|---|---|
| Rows in raw / clean | 961 / 961 |
| Missing: BI-RADS, age, shape, margin, density, severity | 2, 5, 31, 48, 76, 0 |
| Raw "?" counts match clean NULL counts | yes |
| Complete rows (age, shape, margin, density) | 831 |
| Out-of-range rows | 17 in BI-RADS (15 if counted after dropping nulls) |


## Decisions
- Missing values stay NULL in the clean table (no imputation).
- Models use complete cases only. Rows with out-of-range BI-RADS are dropped only in experiments that use BI-RADS.
- Exclusions are per experiment: model A ignores BI-RADS; model B requiresBI-RADS in 1-5. Rules are defined in views clean.mammo_model_a / _b.