# Do two reserved terms deliver a larger effect?

[Bose and Das (2018), pp. 205, 212 and 216, Table 4](https://doi.org/10.1111/rode.12336) · Inference · [Issue 10](https://github.com/in-rolls/quota_public_works/issues/10)

**The two Phase I subgroup effects differ by .033 log points for cards and .023 for demand. Neither difference is precise.**

Page 212 emphasizes the large and significant estimates in previously reserved councils. Comparing the two columns directly asks whether previous reservation changes the 2010 contrast.

| Phase I | Unreserved in 2005 | Reserved in 2005 | Difference (95% interval) |
|---|---:|---:|---:|
| Log job cards | .025 (.018) | .058 (.021) | .033 (−.021 to .087) |
| Log demand | .020 (.018) | .043 (.021) | .023 (−.031 to .077) |

Within each phase, the two prior-reservation groups have disjoint council clusters. Under the paper's independence assumption across councils, add the two variances and take the square root. The normal p-values for the differences are .233 and .406. Even the endpoint rounding choices most favorable to a difference leave both below a two-sided 10% critical value in absolute z units. Shared block shocks or a different covariance model could change these intervals.

The point estimates are larger for previously reserved councils. The study has limited power to distinguish those gaps from chance. Institutional learning is possible even with turnover. A preplanned interaction and assignment-aware uncertainty would sharpen the comparison.

## Evidence

[Differences](results/differences.csv) · [Winner names and assignments in PR 23](https://github.com/in-rolls/quota_public_works/pull/23)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f005_experience/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
