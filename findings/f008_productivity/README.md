# How much do small spending denominators matter?

[Bose and Das (2018), pp. 214–215, Table 6](https://doi.org/10.1111/rode.12336) · Sensitivity · [Issue 16](https://github.com/in-rolls/quota_public_works/issues/16)

**Excluding nine low-spending council-years moves the reconstructed Phase II water productivity estimate from +12.07 to +2.09 projects per lakh.**

The printed coefficient for water works in previously reserved Phase II councils is +27.33 (SE 11.56). The following estimates concern only the reconstructed data. Keep each council-year with positive expenditure and compare progressively higher spending floors. One lakh is ₹100,000.

| Water spending retained | Observations | Works per lakh coefficient (SE) |
|---|---:|---:|
| Positive | 765 | 12.07 (6.47) |
| Above ₹5,000 | 756 | 2.09 (1.20) |
| Above ₹10,000 | 745 | 1.12 (.71) |

The maximum ratio is 1,200. Averaging the row-level ratios yields 8.75 works per lakh whereas dividing aggregate works by aggregate spending yields 3.41. The latter weights expensive projects more. Neither measures quality. For targeted irrigation in Phase II, moving the floor to ₹5,000 changes −17.94 to −5.84 but removes 277 of 1,178 observations. That is a larger change in sample.

Small expenditures can be real, reflect payments made in other years or reflect rounding. Spending is itself a potential outcome, so a spending floor is a sensitivity test and cannot be read as a correction. Project-level costs and payment dates would distinguish these possibilities.

## Evidence

[Denominators](results/denominators.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f008_productivity/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
