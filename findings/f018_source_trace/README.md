# How the UP election locators drifted

All 17 disputed 2010 codes equal the council's position within the block. All 25 disputed 2005 serials or codes were already present in the first archived CSV.

## 2010. A position can differ from a council code

The [June 2024 revision](https://github.com/in-rolls/local_elections_up/commit/4c672b34aa7e70d37d5599ed3e9d8f2354b15b9a) changed the CSV. That file is byte-identical to today's pinned raw 2010 CSV. In Chitrakoot block 3, the printed codes jump from 26 to 28. In Fatehpur block 13 they skip 37 and 42. Counting successive rows loses those gaps.

| Council | Printed serial | Earlier code | Original combined cell | Block position | Revised code | PDF code |
|---|---:|---:|---|---:|---:|---:|
| Kihunia | 124 | blank | 124 30 | 29 | 29 | 30 |
| Baghauli | 780 | 45 | 780 | 43 | 43 | 45 |

The archived before and after values support positional renumbering in these blocks. The revision contains data files, so the generating instruction remains unknown. Never use the row position as a source identifier. Conversely, a mismatch can come from a shifted serial pointing to the wrong row. In gpp_1801.pdf on page 19 the stored serial 427 points to the previous block. The combined field begins with 428.

The [statewide check](results/codes_2010.csv) aligns source order to sorted printed serials only on pages with equal counts. It requires one PDF row, a readable code and agreement between the printed serial and the combined field. Changed pairs also require agreement on the local number from the earlier CSV at the same locator or the combined cell, with no conflicting evidence. The raw and parsed columns are retained separately. The full output is data/derived/up_2010_printed.csv.

Of 51,861 rows, 47,091 pass unchanged, 3,128 have corroborated alternatives and 1,642 are withheld for review. The alternatives change 1,736 serials alone, 1,373 local codes alone and 19 of both. These are proposed locators. The early CSV and combined cells share a source, and a page can have offsetting omissions. Use name checks before changing historical identities. Neither the original election panel nor its cross-year joins are overwritten.

## 2005. Repeated serials and displaced fields

[Trace of the 42 cases](results/trace.csv). Eleven of the 25 early records reuse a serial within district. Basti has 35 entries with serial 479. Across all 25, both identifiers match the [initial CSV](https://github.com/in-rolls/local_elections_up/tree/4353c2a) after allowing for its zero-based page numbering. The retained history does not establish how those initial fields were generated.

Two verified seat errors illustrate why locator checks alone are insufficient.

- Pyarepur Saraiya, record 34618. On page 901 the seat column ends in महिला. The earliest CSV leaves a trailing dash in the category and puts महिला at the start of the winner name. The serial and local number are both correct.
- Kanthari, record 27779. On page 723 the printed serial is 637. The initial CSV has 638 and the name field contains the printed pair 637 11. The council name appears in the reservation field. After subsequent cleaning the seat field loses its female qualifier and the sex field contains महिला followed by a dash and a name. The PDF resolves the category. The misplaced text by itself cannot distinguish winner sex from seat restriction.

The [column screen](results/column_review.csv) finds 275 records with a female marker leading the name field in either CSV or a gender-plus-name pattern in the current sex field. It requires a unique district serial and matching printed local code before reporting a PDF category at that position. In the [linked employment subset](results/linked_review.csv) 26 of 85 readable comparisons conflict with the released flag. Another 19 lack sufficient locator evidence. These are review leads, not 26 newly confirmed errors. Check the council name before changing a flag.

## Reproduce

Use the existing baseline, finding 15's links.R and finding 16's check.R. Keep the [UP archive](https://github.com/in-rolls/local_elections_up/tree/15618681f8498482549af87a048b97e24b7d8f2b) alongside this repository with Git history including 4353c2a and 2f596a9. The audit reads Git objects directly. A partial clone may fetch missing blobs. It uses Poppler pdftotext, Python's standard library and the reproduction R environment.

```sh
Rscript --vanilla findings/f018_source_trace/keys.R
python3 findings/f018_source_trace/trace.py
Rscript --vanilla findings/f018_source_trace/check.R
```

[Checked fields for the original 890 councils](results/source_fields.csv) use the prior PDF review. Join on gp and year within this replication. For disputed values use the printed columns for document lookup and the checked flag for sensitivity. The statewide candidate screen does not change the study sample.

The [cross-election linker](https://github.com/in-rolls/local_elections_up/blob/15618681f8498482549af87a048b97e24b7d8f2b/src/local_elections_up/build/link_elections.py) compares districts, blocks and council names in Hindi and English. The numeric locator discrepancies predate that step. Changing the match threshold cannot recover a reservation token lost during extraction.
