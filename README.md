# Political reservation for women and delivery of public works program

[Nayana Bose and Shreyasee Das (2018)](https://doi.org/10.1111/rode.12336) · [Exhibit ledger](reproduction/exhibits.csv) · [Methods and sample](reproduction/README.md) · [Source manifest](upstream/rde_2018/manifest.csv)

**Did reserving council leadership for women increase access to rural employment?** The independent Uttar Pradesh analysis recovers a similar positive job-card gap in Phase I. The estimate for women's days of work is imprecise and changes sign across linkage rules.

| Comparison, Phase I | Published (SE) | Independent R (SE) |
|---|---:|---:|
| Job cards, log | .039 (.013) | .0345 (.0166) |
| Demand, log, household-month proxy in R | .028 (.013) | .0258 (.0180) |
| Female person-days, log | .048 (.034) | −.0128 (.0398) |
| Water projects, log, councils unreserved in 2005 | .069 (.039) | .0531 (.0377) |
| Targeted irrigation projects per lakh rupees | −41.79 (15.55) | −2.11 (3.15) |

**Coverage.** All six main tables, 44 descriptive or assignment comparisons and 108 panel regressions. The authors report 5,850 matched councils. We link 3,608 by normalized names, with 3,559 eligible for the primary analysis. A wider spelling rule links 5,529. We lack the authors' linkage, annual demand measure, estimation code and original report snapshot. These comparisons cannot establish an error in their calculations.

## Reproduce

Use R with the packages in [versions.txt](reproduction/environment/versions.txt) and curl. From the repository root, run the following commands. The first downloads about 123 MB of public data. Set `QUOTA_SPENDING` to an existing quota_spending checkout to use its files instead. The same hashes are required.

```sh
./reproduction/run.sh
```

The source-only first commit is tagged `upstream_v1`. [PR 1](https://github.com/in-rolls/quota_public_works/pull/1) records the independent reproduction.
