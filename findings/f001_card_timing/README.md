# The job-card gap before the election

[Bose and Das (2018), pp. 205 and 211–212, Table 4](https://doi.org/10.1111/rode.12336) · Timing · [Issue 2](https://github.com/in-rolls/quota_public_works/issues/2)

**The Phase I job-card gap is already visible in 2009. On the same 2,184 councils it is .0339 log points before the election and .0338 in 2010–12.**

The paper reports .039 (.013) and suggests women leaders facilitated job-card issuance. Our independent random-effects fit gives .0345 (.0166). The timing test asks whether councils that later had reserved seats already differed.

The [UP audit report](https://saiindia.gov.in/webroot/uploads/download_audit_report/2009/Uttar_Pradesh_TL_PRI_2009.pdf#page=5) dates the election to October–November 2010. Use R1's 2009 column as the earlier comparison and identify groups by their **2010** status. The fiscal window beginning in 2010 straddles the election. Compare the same councils in all years, retaining positive counts and the same controls. Estimate each gap with pooled regressions and block and year indicators. This keeps the weights fixed. The final column comes from a regression of each later log count minus the 2009 log count, with errors clustered by council.

| Phase I sample | GPs | 2009 | Later | Change (SE) |
|---|---:|---:|---:|---:|
| Exact, 2010–12 | 2,184 | .0339 | .0338 | −.0002 (.0059) |
| Exact, 2011–12 | 2,184 | .0339 | .0327 | −.0012 (.0065) |
| Expanded, 2010–12 | 3,149 | .0365 | .0338 | −.0027 (.0047) |
| Exact, previously reserved, 2010–12 | 958 | .0598 | .0522 | −.0077 (.0104) |

In unreserved councils the mean recorded count rises from 348 to 393. Levels rose even though the relative gap barely moved. The same contrast calculated from one change per council agrees. Omitting each represented district in turn gives changes between −.0045 and +.0046. Equal weighting of the 62 blocks with both groups gives −.0008 without covariates.

All 131 matched Chitrakoot councils and one in Kheri record zero in 2009. A zero could indicate missing coverage. Including all 2,316 councils in levels gives +4.74 cards (SE 3.14) of differential growth. Excluding Chitrakoot gives +2.28 (2.05).

An earlier gap can arise by chance, sorting, anticipation, prior policy or retrospective data construction. The exercise has one baseline year. It cannot test parallel trends or distinguish new issuance from changes in the recorded stock. The original match file, contemporaneous reports and dates of individual card issuance would help. The evidence weakens a claim about new cards caused by the incoming leader. It does not identify a zero policy effect.

## Evidence

[Baseline coverage](results/baseline_coverage.csv) · [Block gaps](results/block_gaps.csv) · [District omissions](results/district_omissions.csv) · [Levels](results/levels.csv) · [Timing](results/timing.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f001_card_timing/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
