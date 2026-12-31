# Does changing the match change the conclusion?

Expanding the name match changes the sign in 21 of 108 fits. Sixteen move by more than one baseline standard error.

| Phase I, all councils | Literal | Normalized | Through one edit | Through two edits |
|---|---:|---:|---:|---:|
| Log cards | .0480 | .0345 | .0341 | .0322 |
| Councils | 1,729 | 2,315 | 3,157 | 3,377 |
| Log female person-days | −.0409 | −.0128 | .0365 | .0288 |
| Councils | 1,712 | 2,287 | 3,107 | 3,321 |

The cards gap stays positive. All four female work estimates are imprecise. Opening up the match changes sample composition and may admit errors. Neither mechanism is identified separately here. Several slopes start near zero. The sign count alone overstates how often the change is consequential.

## When matching and extreme ratios interact

For the eight projects-per-lakh comparisons that moved by over one baseline standard error, cap both samples at the 99th percentile from the normalized sample. This is a follow-up chosen after seeing the changes.

| Previously unreserved councils | Normalized | Expanded | Normalized capped | Expanded capped |
|---|---:|---:|---:|---:|
| Phase I roads | .113 | −.464 | −.047 | −.047 |
| Phase II flood control | 1.675 | −2.802 | 1.691 | −.054 |

The road gap between samples almost disappears. Ten added council-years exceed 25 road projects per lakh. The flood comparison remains sensitive even after capping. It grows from 97 to 159 councils. Neither test validates a specific match.

## Reproduce

After the baseline run `Rscript --vanilla findings/f013_matches/check.R` and then `Rscript --vanilla findings/f013_matches/joint.R`. [All 432 fits](results/matches.csv) and [16 follow-up fits](results/joint.csv) use the original reconstruction's random-effects model and council-clustered errors. The code checks the normalized fit and sample nesting by size for every comparison.

Literal matches require block and council names to agree after case and whitespace cleanup. Normalized matches use the baseline block mapping and remove punctuation and spaces. Added matches must be unique nearest neighbors in both directions within block, with at least five letters per edit. See [the linkage code](../../reproduction/link.R). The standardized shift divides by the normalized estimate's standard error. It is descriptive because samples overlap.

[Issue 26](https://github.com/in-rolls/quota_public_works/issues/26)
