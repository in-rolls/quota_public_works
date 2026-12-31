# Project counts and spending on targeted irrigation

[Bose and Das (2018), pp. 205 and 214–216, Tables 5–6](https://doi.org/10.1111/rode.12336) · Interpretation · [Issue 8](https://github.com/in-rolls/quota_public_works/issues/8)

**Page 205 describes significantly fewer projects for SC/ST households. The significant estimates concern projects per rupee. Page 216 distinguishes the two.**

For irrigation projects targeting Scheduled Caste and Scheduled Tribe households, the two full-phase log count coefficients are −.055 (.039) and −.011 (.045). None of the six count estimates is starred. The corresponding ratios in Table 6 are −41.79 (15.55) and −34.91 (17.86) works per lakh, marked at 1% and 10%. The Phase I sample shrinks from 7,401 to 3,848 observations and Phase II from 4,650 to 1,989.

The same ten projects can generate half as many projects per lakh if spending doubles. Even a real ratio decline need not imply fewer projects or worse targeting. The introduction may be shorthand for the efficiency result. The qualification on p. 216 is consistent with the count table. The intervals still allow declines.

This conclusion follows from the printed results alone. Our R6 comparison uses a broader beneficiary category and cannot isolate benefits to SC/ST households.

[Original review discussion](https://github.com/in-rolls/quota_spending_review/pull/30)

## Evidence

[Targeting](results/targeting.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f004_targeting/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
