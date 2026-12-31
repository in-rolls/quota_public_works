# What if the right councils got the wrong outcomes?

The Phase I job-card gap survives random link errors. The gap in growth stays close to zero.

## Timing

The primary comparison uses the same 2,184 councils from 2009 through 2012. It estimates how much faster recorded cards grew in councils reserved in 2010. The change in the adjusted log gap is −0.00017 (council-clustered SE 0.00592). Deleting any one council gives −0.00192 to +0.00260. The [timing results](results/timing.csv) also show what happens when we trim or cap each tail of council log growth at the first and 99th percentiles, retaining ties.

| Matching rule | Councils before trimming | Full | Trim | Cap |
|---|---:|---:|---:|---:|
| Literal | 1,614 | −.00051 | −.00146 | .00077 |
| Normalized | 2,184 | −.00017 | −.00002 | .00106 |
| Expanded | 3,149 | −.00273 | −.00184 | −.00149 |

Swapping 5% of normalized matches within blocks puts the middle 95% of simulated growth differences between −.00344 and +.00350. The range describes the simulated errors only. It excludes sampling uncertainty. The 2009 positive-count restriction still excludes all of Chitrakoot. See [the earlier timing analysis](https://github.com/in-rolls/quota_public_works/pull/3).

## All 108 comparisons

The [council-level fits](results/swaps.csv) give one vote to each council. Average its modeled outcome over usable years, controlling for the fractions contributed by the earliest and latest year, block and the baseline demographics and caste controls. This changes the weighting of unbalanced panels relative to the random-effects models. It keeps councils that have fewer than three usable years. Timing uses balanced councils and matches the pooled change regression.

For each fit simulate 500 random orderings within blocks. Pair neighbors, leave an odd council out, and sample disjoint pairs across blocks to exchange approximately 1%, 5% or 10% of council outcomes. Hold controls, year shares and inclusion fixed. This tests arbitrary within-block errors, including swaps between councils of the same status. It cannot establish a true error rate or capture systematic errors related to reservation, missing data or name similarity.

For speed, residualize reservation against controls and divide by the residual sum of squares to get each outcome's regression weight. Each swap changes the slope by the weight difference times the reverse outcome difference. Check the first draw against a direct refit for every model. Use R's dfbeta for all single deletions and refit the largest change directly. Singleton blocks carry zero weight.

At 5%, the Phase I job-card coefficient stays positive in 500 of 500 draws. The female work coefficient changes sign in 86 of 500. A single deletion can change the sign in 18 of 108 fits, including 12 of 42 spending ratios. Many are already near zero. Sign changes alone say little about effect size.

Run `Rscript --vanilla findings/f014_swaps/check.R` after the baseline with the same QUOTA_SPENDING setting. The timing file uses the cards row to identify the outcome and reports differences in log growth.

[Issue 28](https://github.com/in-rolls/quota_public_works/issues/28)
