# Do the published subgroups recover the full sample?

[Bose and Das (2018), p. 214, Table 5](https://doi.org/10.1111/rode.12336) · Reporting · [Issue 18](https://github.com/in-rolls/quota_public_works/issues/18)

**For Phase I drought-proofing the two groups sum to 7,241 observations. The full column prints 7,214.**

The prior reservation groups are mutually exclusive. Adding 3,967 and 3,274 gives 27 more observations than the full column. The other 35 outcome-by-phase partitions in Tables 4–6 add up. Table 4 prints one N for four outcomes, so those checks share the same counts.

A digit transposition is plausible. A different estimation sample could also explain the discrepancy. Without the original logs we cannot identify which number should change. This arithmetic check implies no demonstrated change in a policy estimate.

## Evidence

[Partitions](results/partitions.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f009_table_counts/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
