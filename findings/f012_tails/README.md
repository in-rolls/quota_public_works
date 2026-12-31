# How much do unusually large observations matter?

Eight of 42 spending ratios move by over one baseline standard error after capping the highest 1%. None of the 66 logged counts do.

![Concentration and sensitivity across all 108 estimates](results/concentration.png)

Among previously reserved Phase II councils the median water productivity observation is 2.38 projects per lakh rupees and the maximum is 1,200. Eight council-years account for 36% of the sum of 765 ratios. This is a share of the ratios, not a share of projects or money. Skewness is 21.

| Phase II projects per lakh | Baseline | Cap top 1% | Drop top 1% | Drop lowest 1% spending |
|---|---:|---:|---:|---:|
| Water, previously reserved | 12.07 (6.47) | 2.65 (.93) | .85 (.79) | 2.08 (1.20) |
| Targeted irrigation, all | −17.94 (7.96) | −9.71 (4.82) | −5.88 (3.95) | −16.69 (7.95) |

Small denominators matter especially for water. Capping also reduces the uncertainty, so a smaller coefficient can look more statistically convincing. In contrast, the Phase I log job-card coefficient is .03448 both before and after capping. Dropping those 70 observations gives .03223.

## Interpretation and replication

[Distribution diagnostics](results/tails.csv) describe all finite observations, the included sample in original units, and positive spending for ratios. The top share uses the largest ceiling of n/100 values. [All 648 fits](results/sensitivity.csv) retain the baseline random-effects specification and council-clustered errors. Thresholds use the modeled scale, except the low-spending rule uses lakhs. Strict inequalities retain ties. A cap changes the quantity being averaged. Deleting observations changes the sample. Neither establishes a recording error.

For counts, log(1 + count) changes the scale and includes observed zeros. Nine of 66 estimates move by more than one baseline standard error under this change. These movements are descriptive comparisons across different outcomes. The fits overlap and the counts of large changes are not independent tests.

After the baseline run `Rscript --vanilla findings/f012_tails/check.R` and `Rscript --vanilla findings/f012_tails/plot.R`. The check also uses e1071 (tested with 1.7.17) for type 1 skewness and excess kurtosis. It checks all 108 initial slopes and errors against the reproduction before saving.

[Issue 24](https://github.com/in-rolls/quota_public_works/issues/24)
