# Recount Dunning disagreements after checking the UP returns

Two corrected 2005 flags reduce disagreements from 159 to 157 among the same 890 councils. The broader match gives 158 among 896 councils. That last count uses a different denominator.

| Measure | Original | Five checked | All linked |
|---|---:|---:|---:|
| Dunning comparison councils | 890 | 890 | 896 |
| Dunning disagreements in either year | 159 | 157 | 158 |

A council that disagrees in both years counts once. The check independently recounts the 890 councils from finding 017, then reconciles the district totals with the alternative links. The printed flags affect the source comparison. Bose and Das used Dunning’s data, which remain unchanged here.

The [UP source audit](https://github.com/in-rolls/local_elections_up/pull/19)
reads the seat column separately from the winner. The five checked changes
are statewide. The broad scenario uses all 98,150 linked rows, changing
119 known flags and filling 745 missing ones. The other rows retain their
original coding. The broad run tests sensitivity because 114 disagreements
still need visual review. Percentages marked pp are percentage points.

## Reproduce the comparison

Run `Rscript --vanilla findings/f020_printed_flags/check.R` at the repository root.
It checks the [comparison](comparison.csv) against the aggregate tables
for the [original](results/base), [five checked](results/five) and
[broader](results/all) runs using base R.

The [shared replay](https://github.com/in-rolls/quota_spending_review/tree/2acfc526f05a3773f1fb4e3d8c758fdc008554aa/audits/up_returns) records the source versions, input requirements
and commands for rebuilding the estimates from the study snapshots.

To regenerate the district tables, first run the baseline and finding 015
in this project at 9c76d7a. After the shared replay, set `D` to the scratch
directory printed by that run and use
`Rscript --vanilla findings/f020_printed_flags/recount.R` from this project.
The script uses the three rebuilt spending matches in place of the single
archived match file required by finding 016.
