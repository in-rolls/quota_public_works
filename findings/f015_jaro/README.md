# Reusing the UP employment match

Applying the quota_spending rule to the Dunning elections links 6,180 councils. The Phase I job-card gap is already .0500 log points in 2009 and .0465 in 2010–12.

| Rule | Linked | Eligible | Phase I timing sample | Change in gap (SE) |
|---|---:|---:|---:|---:|
| UP employment rule | 6,180 | 6,091 | 3,386 | −.00354 (.00441) |
| Reciprocal nearest | 6,251 | 6,163 | 3,413 | −.00392 (.00440) |
| Both margins ≥ .01 | 6,049 | 5,965 | 3,315 | −.00360 (.00449) |
| Both margins ≥ .02 | 5,716 | 5,636 | 3,153 | −.00215 (.00460) |

The .01 sample is my preferred sensitivity comparison because it rules out close competitors on both sides. Neither threshold measures an error probability. The paper reports 5,850 matched councils. Proximity to this count cannot establish the original match.

## What changed

The [UP employment code](https://github.com/in-rolls/quota_spending/blob/a75ec79c35e063bf65736eb44f02a9d083dd7443/scripts/01_data/08_join_mnrega_up.R) scores district, block and council together within district using Jaro distance below .10. It removes duplicate source strings and then duplicate destination strings. We use Dunning election names and verify that all four administrative reports have identical key sets. Compared with our earlier two-edit sample, 5,207 pairs agree, 12 elections change destination, 961 join and 310 leave.

The reciprocal variant requires each side to be the other's unique nearest neighbor. It can retain the strongest match when two sources seek one target. The last two rows additionally require matching digit strings when both contain digits and a minimum gap between first and second place in both directions. All competitors enter before exclusions. Example GP 746 scores Bhunai above Budhnai despite an exact council spelling for Budhnai. The block spellings differ and the .0066 margin flags the pair. [All candidates and runners-up](results/candidates.csv) · [District counts](results/coverage.csv)

## What survives

The [balanced timing comparison](results/timing.csv) uses pooled regressions on positive counts as in [PR 3](https://github.com/in-rolls/quota_public_works/pull/3). The preexisting gap persists. In the [random-effects fits](results/estimates.csv), the Phase I job-card estimate is .0439 under the UP rule and .0398 with the .01 filter. Female person-days move from −.0128 under the original normalized match to +.0293 and +.0367 respectively, with standard errors around .032. The direction remains uncertain.

214 of 216 fits ran. In each previously reserved Phase I male work sample just one council lacks a usable year. The between-council year indicators are linearly dependent and plm fails. [Separate checks](results/men_support.csv) show pooled and complete-panel results rather than filling those two cells.

## Reproduce

After the baseline run `Rscript --vanilla findings/f015_jaro/check.R` and `Rscript --vanilla findings/f015_jaro/support.R`. Normalization uses stringi (tested with 1.8.9). To verify both margin screens independently, run `python findings/f015_jaro/verify_margin.py` with [preclink 1.2.0](https://github.com/finite-sample/preclink/blob/73242796e2ca11cad9e25c0f7f3e773de8712116/src/preclink/filter/margin.py). It checks exact pair sets from the top two distances per side, using negative distances as scores. The CSV retains 17 significant digits. Rounding to .10 or subtracting from one can change threshold decisions for GPs 3131 and 1205.
