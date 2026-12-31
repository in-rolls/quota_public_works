# More recorded applications or fewer refusals?

[Bose and Das (2018), p. 211 and Table 4, p. 212, columns 1 and 3](https://doi.org/10.1111/rode.12336) suggest that “the concern about job card refusals is lower under female leadership.”

**The recorded application gap accounts for nearly all the card gap.** The Phase I association with issued cards reproduces approximately. Council totals do not reveal how many people tried to apply and were turned away before being recorded.

## Evidence

In each council-year, log cards issued equals log applications plus log of the issued-to-applied ratio. Fit each term with the same observations and controls. A higher recorded issuance share would contribute a positive third term. Coefficients below compare 2010 reserved and open councils in log units. Parentheses give standard errors clustered by council.

| Phase I, fiscal years starting 2010–12 | Council-years | Cards issued | Applications | Issued / applied |
|---|---:|---:|---:|---:|
| Published, all | 9,797 | .039 (.013) | — | — |
| Reconstruction, all | 6,945 | .03448 (.01658) | .03493 (.01657) | −.00045 (.00037) |
| Published, reserved in 2005 | 4,203 | .058 (.021) | — | — |
| Reconstruction, reserved in 2005 | 3,051 | .04986 (.02481) | .04944 (.02481) | +.00043 (.00026) |

[Full comparison](results/full.csv) uses the baseline random-effects models and repeats them with common pooled weights. The decomposition is exact with common weights. Random effects can reweight the three outcomes differently. Here the slopes agree to five decimals. The comparison is about reservation, which does not determine the winner’s sex in open seats.

## What was already true before the election?

On 2,184 councils with positive counts in all four years, the adjusted application gap was .03398 in 2009 and .03427 in 2010–12. The change is .00029 (SE .00599). For the 958 councils already reserved in 2005, the application gap was .05990 before and .05183 afterward.

[Counts by year](results/counts.csv) show equal numbers of applications and cards in 5,875 of 6,552 council-years. Averaging each council-year’s ratio gives 99.83% in reserved councils and 99.87% in open councils. These are administrative counts that may carry forward across years. They cannot be summed as distinct applicants.

[Timing and alternative links](results/decomposition.csv) show a log ratio gap of −.00050 on those 2,184 councils, −.00034 with wider spelling matches (3,149), and −.00048 using [printed 2010 categories](../f017_returns/README.md) on 583 councils. Omitting 2010, which straddles the election, gives −.00037 on the 2,184. The printed comparison changes the 2010 flag alone and holds the other controls fixed.

## Implications

The administrative series provides little support for a higher share of recorded applications resulting in cards. Leaders could still encourage applications, assist households before registration, or affect how officials record demand. The authors’ linked sample and report vintage are unavailable. A dated register of attempted applications, refusals and subsequent issuance would distinguish those explanations. This is a test of a proposed mechanism, not a correction to Table 4.

## Reproduce

Start with the [baseline](../../reproduction/README.md) at commit 9c76d7a. Run the following from the repository root with the same QUOTA_SPENDING setting.

```sh
Rscript --vanilla findings/f015_jaro/links.R
Rscript --vanilla findings/f019_applications/check.R
```

The [script](check.R) verifies the [R1 file hash](../../upstream/rde_2018/manifest.csv), joins the issued and applied fields by state_key and year, and checks the issued values against the employment panel. It checks the pooled identity, reproduces the baseline card slopes, and separately fits one mean log ratio per council with ordinary least squares. The 2010 seat check uses the committed [row evidence](../f017_returns/results/verified.csv).
