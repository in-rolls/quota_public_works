# Political reservation for women and delivery of public works program

[Nayana Bose and Shreyasee Das (2018)](https://doi.org/10.1111/rode.12336) · [Exhibit ledger](reproduction/exhibits.csv) · [Methods and sample](reproduction/README.md) · [Source manifest](upstream/rde_2018/manifest.csv)

**Did reserving council leadership for women increase access to rural employment?** The Phase I job-card gap is already visible before the election. Among the same 2,184 councils the adjusted difference is .0339 log points in 2009 and .0338 in 2010–12. The difference in growth is −.0002 (SE .0059). The estimate for women's days of work is imprecise and changes sign across linkage rules.

| Comparison, Phase I | Published (SE) | Independent R (SE) |
|---|---:|---:|
| Job cards, log | .039 (.013) | .0345 (.0166) |
| Demand, log, household-month proxy in R | .028 (.013) | .0258 (.0180) |
| Female person-days, log | .048 (.034) | −.0128 (.0398) |
| Water projects, log, councils unreserved in 2005 | .069 (.039) | .0531 (.0377) |
| Targeted irrigation projects per lakh rupees | −41.79 (15.55) | −2.11 (3.15) |

**Coverage.** All six main tables, 44 descriptive or assignment comparisons and 108 panel regressions. The authors report 5,850 matched councils. We link 3,608 by normalized names, with 3,559 eligible for the primary analysis. A wider spelling rule links 5,529. We lack the authors' linkage, annual demand measure, estimation code and original report snapshot. These comparisons cannot establish an error in their calculations.

## Findings

The first three bear on the causal interpretation of the main result. Next come experience and leader identity, then specific outcomes, spending and reporting. Each report distinguishes the published comparisons from the reconstructed sample.

| Rank | Evidence | Implication |
|---|---|---|
| 1 | [The job-card gap before the election](https://github.com/in-rolls/quota_public_works/blob/f001_card_timing/findings/f001_card_timing/README.md) · [Issue 2](https://github.com/in-rolls/quota_public_works/issues/2) · [PR 3](https://github.com/in-rolls/quota_public_works/pull/3) | The Phase I job-card gap is already visible in 2009. On the same 2,184 councils it is .0339 log points before the election and .0338 in 2010–12. |
| 2 | [Applications and the share issued](findings/f019_applications/README.md) · [Issue 38](https://github.com/in-rolls/quota_public_works/issues/38) | The Phase I log gap is .03448 for cards issued, .03493 for recorded applications and −.00045 for the issuance ratio. The application gap predates the election. |
| 3 | [Can a past reservation test establish random assignment?](https://github.com/in-rolls/quota_public_works/blob/f007_assignment/findings/f007_assignment/README.md) · [Issue 14](https://github.com/in-rolls/quota_public_works/issues/14) · [PR 15](https://github.com/in-rolls/quota_public_works/pull/15) | The earlier reservation weakly predicts 2010 status. Predetermined demographics jointly predict it in Phase I even after block and caste controls. |
| 4 | [Do two reserved terms deliver a larger effect?](https://github.com/in-rolls/quota_public_works/blob/f005_experience/findings/f005_experience/README.md) · [Issue 10](https://github.com/in-rolls/quota_public_works/issues/10) · [PR 11](https://github.com/in-rolls/quota_public_works/pull/11) | The two Phase I subgroup effects differ by .033 log points for cards and .023 for demand. Neither difference is precise. |
| 5 | [Reservation, leader sex and experience are distinct](https://github.com/in-rolls/quota_public_works/blob/f011_leader_identity/findings/f011_leader_identity/README.md) · [Issue 22](https://github.com/in-rolls/quota_public_works/issues/22) · [PR 23](https://github.com/in-rolls/quota_public_works/pull/23) | Among 105 linked councils coded twice reserved in both election sources, only six have the same normalized winner name across elections. |
| 6 | [Where the seven percent water result comes from](https://github.com/in-rolls/quota_public_works/blob/f003_water/findings/f003_water/README.md) · [Issue 6](https://github.com/in-rolls/quota_public_works/issues/6) · [PR 7](https://github.com/in-rolls/quota_public_works/pull/7) | One of six water comparisons carries a 10% star. The project category includes trenches, terracing and dams as well as ponds. |
| 7 | [Women employed, days worked and days per household](https://github.com/in-rolls/quota_public_works/blob/f002_work_units/findings/f002_work_units/README.md) · [Issue 4](https://github.com/in-rolls/quota_public_works/issues/4) · [PR 5](https://github.com/in-rolls/quota_public_works/pull/5) | The Phase I positive-log fit excludes 843 of 6,948 council-years with zero female work. The estimates remain imprecise across several definitions. |
| 8 | [Project counts and spending on targeted irrigation](https://github.com/in-rolls/quota_public_works/blob/f004_targeting/findings/f004_targeting/README.md) · [Issue 8](https://github.com/in-rolls/quota_public_works/issues/8) · [PR 9](https://github.com/in-rolls/quota_public_works/pull/9) | Page 205 describes significantly fewer projects for SC/ST households. The significant estimates concern projects per rupee. Page 216 distinguishes the two. |
| 9 | [How much do small spending denominators matter?](https://github.com/in-rolls/quota_public_works/blob/f008_productivity/findings/f008_productivity/README.md) · [Issue 16](https://github.com/in-rolls/quota_public_works/issues/16) · [PR 17](https://github.com/in-rolls/quota_public_works/pull/17) | Excluding nine low-spending council-years moves the reconstructed Phase II water productivity estimate from +12.07 to +2.09 projects per lakh. |
| 10 | [Do the published subgroups recover the full sample?](https://github.com/in-rolls/quota_public_works/blob/f009_table_counts/findings/f009_table_counts/README.md) · [Issue 18](https://github.com/in-rolls/quota_public_works/issues/18) · [PR 19](https://github.com/in-rolls/quota_public_works/pull/19) | For Phase I drought-proofing the two groups sum to 7,241 observations. The full column prints 7,214. |

### Open questions

[What changes when more council names are linked?](https://github.com/in-rolls/quota_public_works/blob/f006_linkage/findings/f006_linkage/README.md) · [Issue 12](https://github.com/in-rolls/quota_public_works/issues/12) · [PR 13](https://github.com/in-rolls/quota_public_works/pull/13)

The Phase I female person-day coefficient ranges from −.041 to +.029 across linkage rules. The positive job-card association survives all three.

[Can monthly demand recover annual households?](https://github.com/in-rolls/quota_public_works/blob/f010_demand/findings/f010_demand/README.md) · [Issue 20](https://github.com/in-rolls/quota_public_works/issues/20) · [PR 21](https://github.com/in-rolls/quota_public_works/pull/21)

In Phase I unreserved councils, monthly household demand sums to 453 per year against 179 in print. The independent demand outcome counts repeat requests.

## Reproduce

Use R with the packages in [versions.txt](reproduction/environment/versions.txt) and curl. From the repository root, run the following commands. The first downloads about 123 MB of public data. Set `QUOTA_SPENDING` to an existing quota_spending checkout to use its files instead. The same hashes are required.

```sh
./reproduction/run.sh
```

Each finding has a separate review branch. To check it, switch to the branch named in the evidence link and run its check from the repository root after the baseline. For example, for the first timing comparison run

```sh
git fetch origin f001_card_timing
git switch --detach FETCH_HEAD
Rscript --vanilla findings/f001_card_timing/check.R
```

The source-only first commit is tagged `upstream_v1`. [PR 1](https://github.com/in-rolls/quota_public_works/pull/1) records the independent reproduction.

### UP matching and ambiguity

[UP employment linkage and preclink checks](findings/f015_jaro/README.md) compare four rules using the same election inputs. The pre-election job-card gap remains visible under each.

### Reservation status in the two election sources

[Source comparison and five checked election returns](findings/f016_reservation_sources/README.md) document 93 disagreements in 2010 among 890 councils with the same normalized election name and employment record.

### Printed election returns

[Seat categories and row locators in 2005 and 2010](findings/f017_returns/README.md) compare 1,780 records in the shared sample. The printed categories support 181 of the UP panel's 183 disputed flags.
