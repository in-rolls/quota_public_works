# What do the printed election returns say?

In 890 selected councils, the published UP panel's women's reservation flag agrees with the printed category in 890 of 890 cases for 2010 and 888 of 890 for 2005. The row locators are less reliable.

| Election | Disagreements with Dunning | PDF supports UP panel | PDF supports Dunning | Different serial or local number |
|---|---:|---:|---:|---:|
| 2005 | 90 | 88 | 2 | 25 |
| 2010 | 93 | 93 | 0 | 17 |

The two exceptions are Pyarepur Saraiya (2005 page 901, row 335) and Kanthari (page 723, row 637). Both printed seat categories include महिला. Both 2005 panel flags are zero. The stored serial for Kanthari is 638, the next council. On page 893, Utkhara's stored serial 6 leads to Amauli Kiratpur. The matching name is at 9. Both have a zero flag. Differences in local numbers may also reflect recoding.

[District totals](results/coverage.csv) · [Every checked row](results/verified.csv) · [Disagreements](results/disputed.csv) · [Locator differences](results/locators.csv)

## What the checks establish

The six districts and 890 records come from the shared name and employment matches in finding 16. This selects easier links. The checks establish how the printed seat categories were coded at the selected rows. They cannot certify statewide accuracy, establish that a particular fuzzy match is right or prove that a council was unchanged across elections.

For 2010 use the district file, printed page and serial number. Compare the local code separately. For 2005, look on the stored page for a unique matching council name in the two PDFs, allowing one encoded character of difference only with matching serial and local code. Six cases required [visual adjudication](manual.csv). Kishunpur versus Kishundaspur on page 893 illustrates why a legible seat category can coexist with uncertainty about the historical council identity. The checks do not select rows on the basis of reservation status.

The files use legacy fonts. Poppler gives encoded text. The reader isolates the seat column by position and accepts only the observed category vocabulary. The code stops on an unrecognized selected category. The separate winner and candidate columns are excluded. The automated comparison is supplemented by visual checks of selected rows. The printed PDF and the UP panel derive from the same returns.

## Effect on the comparison

Replacing only disputed flags supported by the printed categories lowers the Phase I job-card log gap from .0309 to .0148 in the 583-council subset. The earlier gap falls too, from .0298 to .0119. Differential growth goes from .0010 (SE .0096) to .0029 (.0095). Among previously reserved councils the later gap goes from .0528 to .0223, including the change in who qualifies for that subgroup. [Timing estimates](results/timing.csv) hold the demographic and caste controls fixed. Phase II has only 80 councils here and is shown in aggregate.

## Reproduce

Run the baseline, then `Rscript --vanilla findings/f015_jaro/links.R` and `Rscript --vanilla findings/f017_returns/check.R`. The latter runs finding 16 and checks the SHA-256 of [seven PDFs](sources.sha256) from [the UP election archive](https://github.com/in-rolls/local_elections_up/tree/15618681f8498482549af87a048b97e24b7d8f2b/data/raw). The default download cache is data/derived/returns. Set UP_RETURNS to an existing directory containing these files by basename. Requires Poppler pdftotext and R xml2. All reported pages are one-based.
