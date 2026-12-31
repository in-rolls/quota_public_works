# Can monthly demand recover annual households?

[Bose and Das (2018), pp. 208–212, Tables 2 and 4](https://doi.org/10.1111/rode.12336) · Reproducibility · [Issue 20](https://github.com/in-rolls/quota_public_works/issues/20)

**In Phase I unreserved councils, monthly household demand sums to 453 per year against 179 in print. The independent demand outcome counts repeat requests.**

This limits our reproduction. The [R3 transformation](https://github.com/in-rolls/quota_spending/blob/a75ec79c35e063bf65736eb44f02a9d083dd7443/scripts/01_data/02_mnrega_r3.R#L46-L54) adds household counts across months. A household appearing in three months contributes three household-months. The sum exceeds the card count in 2,858 of 4,785 Phase I unreserved council-years. The mean card count is 390.45 and mean households employed is 167.97. In the reserved group the corresponding demand comparison is 468 versus 186.

The published level could reflect distinct households or another version of the reporting system. Employment measures people who received work and would omit unmet demand. Neither series is an adequate substitute for distinct annual applicants. The .0258 reconstructed Phase I log coefficient and .028 in print are superficially similar. We cannot certify the same measure. We need the exact annual demand field or deduplicated household-year applications.

## Evidence

[Units](results/units.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f010_demand/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
