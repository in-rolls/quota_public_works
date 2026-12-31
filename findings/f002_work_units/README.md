# Women employed, days worked and days per household

[Bose and Das (2018), pp. 207 and 210–213, Tables 2 and 4](https://doi.org/10.1111/rode.12336) · Measurement · [Issue 4](https://github.com/in-rolls/quota_public_works/issues/4)

**The Phase I positive-log fit excludes 843 of 6,948 council-years with zero female work. The estimates remain imprecise across several definitions.**

The design discussion names the number of women employed. Table 2 gives totals of female person-days, and p. 212 describes days per employed household. Each answers a different question. In our Phase I unreserved group the means are 526 female person-days, 27 female workers and 3.27 female days per employed household, next to 583.679 in Table 2. The scale favors totals for that exhibit.

| Phase I outcome | Council-years | Estimate (SE) |
|---|---:|---:|
| Log positive female days | 6,105 | −.0128 (.0398) |
| Log of one plus female days | 6,948 | −.0196 (.0620) |
| Any female work | 6,948 | −.0019 (.0098) |
| Total female days | 6,948 | 25.98 (27.82) |
| Female workers | 6,948 | .54 (1.06) |
| Female days per employed household | 6,944 | −.039 (.101) |

Table 4 prints .048 (.034) and one N of 9,797 across the Phase I outcomes. That leaves the treatment of zeros and row-specific counts unclear. Keeping zero outcomes changes the question to include whether any work occurred. Conditioning on employment can itself select on policy. In Phase II the level ratio is −.550 (.202) while its positive log is −.057 (.035). This exploratory comparison does not identify a role-model mechanism. Recovering the exact numerator, denominator and zero rule would settle the relevant specification.

## Evidence

[Work](results/work.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f002_work_units/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
