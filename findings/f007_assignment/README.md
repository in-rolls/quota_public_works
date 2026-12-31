# Can a past reservation test establish random assignment?

[Bose and Das (2018), pp. 206–208 and 211, Table 3](https://doi.org/10.1111/rode.12336) · Identification · [Issue 14](https://github.com/in-rolls/quota_public_works/issues/14)

**The earlier reservation weakly predicts 2010 status. Predetermined demographics jointly predict it in Phase I even after block and caste controls.**

The paper describes systematic selection along a roster and treats an insignificant relationship between the two elections as evidence for random assignment. With one row per council, the Phase I coefficient on 2005 reservation is .0133 (SE .0145) and Phase II is −.0101 (.0181). The printed estimates are .020 (.016) and −.015 (.020). These estimates test one historical association.

Among 4,168 eligible Phase I councils before name matching, add log population, female share, SC share and the share of women who are SC. Test their coefficients jointly controlling for block, caste reservation in each election and 2005 female reservation. The approximate Wald p-value is .00052 with council errors and .0025 with block errors. Dropping the nearly collinear SC-among-women share gives .0047 with block errors. The council-level test in the 2,316 primary matched councils gives .0154. Phase II is more sensitive to the sample and inference convention. These exploratory tests overlap and do not supply a randomization distribution.

Sorting can arise from the assignment rules themselves. The main models already adjust for several of these characteristics. The balance result neither establishes manipulation nor quantifies bias in the outcome estimates. The actual ordered lists, strata, exceptions and random starting rule would permit a design-based check. The original null alone cannot rule out unobserved differences.

## Evidence

[Balance](results/balance.csv) · [Block inference](results/block_inference.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f007_assignment/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
