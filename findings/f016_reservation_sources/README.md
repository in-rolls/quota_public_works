# Same council name and employment record, different reservation status

The Dunning and election-return series disagree on women's reservation in 2010 for 93 of 890 eligible councils. They disagree in 2005 for 90, including 24 that disagree in both years.

[Earlier Dunning validation](https://github.com/in-rolls/quota_spending/blob/a75ec79c35e063bf65736eb44f02a9d083dd7443/scripts/04_replications/04_dunning_up.R) compared 2005 election names. Here we compare the Dunning file to 2010 election names and hold the administrative destination fixed. The two scripts cover different samples.

## Check the source rows

Barabanki accounts for 50 of the 93 disagreements in 2010. I inspected five disputed entries in the [2010 district return](https://github.com/in-rolls/local_elections_up/blob/15618681f8498482549af87a048b97e24b7d8f2b/data/raw/2010/pradhan/gpp_1401.pdf). Read the seat category in column four. The later columns separately describe the candidate.

| Banki council | Printed page and row | Dunning 2010 | Seat category on the return | Women's quota |
|---|---|---|---|---|
| Aseni | 16, 361 | No | पिछड़ी जाति - महिला | Yes |
| Chheda Nagar | 16, 372 | No | महिला | Yes |
| Badel | 17, 394 | Yes | अनारक्षित | No |
| Basti | 17, 397 | Yes | पिछड़ी जाति | No |
| Bhuhera | 17, 402 | Yes | अनारक्षित | No |

In Basti a woman won a seat reserved for a backward caste. The seat category has no female restriction. The PDF supports the return coding in these five selected cases. They share one block and cannot establish which series is correct elsewhere. [All 159 discrepancies](results/disagreements.csv) include zero-based page indices and row numbers for inspection. The 2010 PDF cannot resolve 2005 classifications.

## How much does it matter?

The [stored UP employment file](https://github.com/in-rolls/quota_spending/blob/a75ec79c35e063bf65736eb44f02a9d083dd7443/data/up/mnrega_elex_up_05_10.parquet) covers [six of nine districts](results/stored.csv) here. Among 918 unique shared normalized election strings, 898 survive the UP rule on Dunning names. All 898 point to the same employment record. [Spelling check](results/spelling.csv) · [Eligible comparisons](results/same_destination.csv) · [Broader overlap by outcome ID](results/assignment.csv)

For the same 583 Phase I councils with positive card counts throughout, replacing only the 2010 women-reserved indicator moves the adjusted 2010–12 log gap from .0309 to .0148. The 2009 gap also falls from .0298 to .0119. The estimated differential growth barely changes, from .0010 (SE .0096) to .0029 (.0095). [Same-sample comparisons](results/same_timing.csv) include the much smaller Phase II subset. The analysis holds controls fixed, including Dunning caste status. It cannot identify the effect in the authors' undisclosed linked sample.

## Reproduce

After the baseline run `Rscript --vanilla findings/f015_jaro/links.R` followed by `Rscript --vanilla findings/f016_reservation_sources/check.R`. The second script checks the SHA-256 digest of the additional pinned file and fetches it when using default paths. To inspect the pages, use the linked PDF with SHA-256 `736b32c63710b65fa97d9cb86e97e0ec4d7ba5e1a21aebc110b401bb7d92c2cb`. No individual winner information is included in the outputs.
