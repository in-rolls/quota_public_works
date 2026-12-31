# What changes when more council names are linked?

[Bose and Das (2018), p. 208, endnote 16 and Tables 4–5](https://doi.org/10.1111/rode.12336) · Sample · [Issue 12](https://github.com/in-rolls/quota_public_works/issues/12)

**The Phase I female person-day coefficient ranges from −.041 to +.029 across linkage rules. The positive job-card association survives all three.**

The authors report 5,850 matches. Of 7,012 unique election codes, 6,942 have known reservation in both years. The main linkage finds 3,608 names before eligibility filters, including 3,559 eligible councils. Broader matching finds 5,529 before filters and 5,456 eligible. The normalized exact sample is primary. No threshold was chosen to hit the published N.

| Phase I log outcome | Literal | Normalized exact | Expanded |
|---|---:|---:|---:|
| Job cards | .0480 | .0345 | .0322 |
| Women's person-days | −.0409 | −.0128 | .0288 |
| Water, unreserved in 2005 | .0249 | .0531 | .0224 |

Only the linkage rule varies. The literal subset requires identical block and council names after trimming and capitalizing. The expanded rule adds 1,510 one-edit and 411 two-edit pairs, requiring reciprocal unique nearest matches. [Block variants](../../reproduction/results/blocks.csv) rely on independent council-name overlap. The administrative file already has duplicate and year screens. Similar exact matching rates among Phase I reserved and unreserved councils (55.4% and 55.6% of those with both assignments known) cannot establish that missing outcomes are representative.

The female estimates are imprecise under all three rules. Better coverage may add different kinds of councils or introduce incorrect pairs. A verified crosswalk and the original exclusions are needed to separate those explanations. None of the three versions is the authors' panel.

## Evidence

[Coverage](results/coverage.csv) · [Sensitivity](results/sensitivity.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f006_linkage/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
