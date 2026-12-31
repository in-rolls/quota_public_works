# Where the seven percent water result comes from

[Bose and Das (2018), pp. 205, 213–214 and 219, Table 5](https://doi.org/10.1111/rode.12336) · Inference · [Issue 6](https://github.com/in-rolls/quota_public_works/issues/6)

**One of six water comparisons carries a 10% star. The project category includes trenches, terracing and dams as well as ponds.**

The introduction generalizes the increase to women leaders. Page 213 identifies the relevant subgroup, Phase I councils unreserved in 2005. The full-phase coefficients are .027 (.028) and .031 (.032). The subgroup coefficient .069 (.039) corresponds to 7.14% on the multiplicative scale. A two-sided normal approximation gives p = .077, with a 95% interval from −.7% to +15.7%. Holm adjustment across the six water comparisons gives .461. This family is illustrative. An advance plan specifying that single contrast would justify treating it separately.

On independently linked councils, the positive-count log estimate is .053 (.038) using 2,151 observations. Counting completed work alone gives −.017 (.036) on 1,340 records. Including approvals not yet started gives .072 (.039) on 2,306. The latter resembles the printed result but includes planned work. Changing status changes the sample as well. Using all 3,897 observations, the probability of any completed or ongoing work changes by .97 percentage points (SE 1.89).

Appendix A lists several activities together. Ponds may improve access, but these project counts do not measure access to drinking water, time spent fetching it or who benefited. Project-level classifications and household access measures would adjudicate the proposed benefit.

[Original review discussion](https://github.com/in-rolls/quota_spending_review/pull/29)

## Evidence

[Definitions](results/definitions.csv) · [Published water](results/published_water.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f003_water/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
