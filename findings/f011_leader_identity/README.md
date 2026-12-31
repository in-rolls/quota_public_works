# Reservation, leader sex and experience are distinct

[Bose and Das (2018), pp. 205, 208 and 212, Table 4](https://doi.org/10.1111/rode.12336) · Interpretation · [Issue 22](https://github.com/in-rolls/quota_public_works/issues/22)

**Among 105 linked councils coded twice reserved in both election sources, only six have the same normalized winner name across elections.**

A council can have two reserved terms with different leaders. Conversely, an unreserved seat can be won by a woman. Test the interpretation on the overlap with the [separate election returns](https://github.com/in-rolls/quota_spending/blob/a75ec79c35e063bf65736eb44f02a9d083dd7443/data/up/up_05_10.parquet), independently of NREGA linkage. Require unique normalized district, block and 2010 council names. There are 1,001 links with both assignments known. The sources disagree on 100 assignments for 2005 and 103 for 2010. Neither source is a gold standard.

For the continuity comparison keep only councils both sources mark reserved in both elections. Three of 70 Phase I and three of 35 Phase II winner names agree after normalization. Allowing two single-character edits gives the same six. Among 648 councils classified unreserved in 2010 by both sources with a known winner sex, the returns record 96 women.

Name agreement is an imperfect proxy for identity. Transcription, spelling and linkage errors can create apparent turnover. Shared names can generate false continuity. The overlap is selected and cannot estimate turnover in the authors' sample. A leader roster with stable IDs would be stronger. Even if different individuals served, councils and communities could learn from a previous term. The policy contrast cannot by itself establish individual learning or a comparison of all female versus all male leaders. No names are exported.

## Evidence

[Assignments](results/assignments.csv) · [Name comparison](results/name_comparison.csv)

From the repository root run [the baseline](../../README.md#reproduce) and then `Rscript --vanilla findings/f011_leader_identity/check.R`. The [check](check.R) uses the [pinned sources](../../upstream/rde_2018/manifest.csv) under the [documented reconstruction choices](../../reproduction/README.md).
