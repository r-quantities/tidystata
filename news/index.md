# Changelog

## tidystata 0.5.0

### Comparability with Stata

- A reproducible comparison against StataNow 19.5 covers summary
  statistics, correlations, tables, recoding, merges and panel
  operations. The randomized runs checked more than 6.7 million values,
  including individual rows and missing positions. Continuous results
  agreed within 1e-12 times the larger of 1 and the absolute Stata
  value. All 954 p-value comparisons agreed on significance at 0.05.
- Pearson tests on three nearly collinear observations now follow
  Stata’s covariance rounding. Spearman tests round intermediate rank
  sums as Stata does, improving agreement for larger samples and sparse
  ties. Warnings flag constant ranks, undefined beta tails and tests
  with two observations.

### Correctness fixes

- Declared frequency levels preserve observed tagged missing categories
  and counts. Empty strings sort consistently across grouping types.
  Cross-tabs distinguish literal `"NA"` from missing column categories,
  and stacked tables preserve displayed missing tags.
- Pearson correlations apply Stata’s three-observation rounding in both
  wide and long output.
- Empty cutpoint vectors give a clear error, duplicate panel times get a
  hint specific to the call, and numeric overflow in
  [`destring()`](https://socimh.github.io/tidystata/reference/type_conversion.md)
  is reported as an invalid conversion. Warnings shorten long inputs,
  and
  [`readr::problems()`](https://readr.tidyverse.org/reference/problems.html)
  retains the full text.

### Performance

- Large grouped summaries, Pearson correlations, missingness tables and
  quantile bins use faster calculations. Optional OpenMP support speeds
  up large grouped summaries and listwise Pearson correlations. The
  default remains one thread. Set `options(tidystata.threads = 2L)`
  through `6L` to request additional threads.
- [`profile_data()`](https://socimh.github.io/tidystata/reference/profile_data.md)
  and
  [`codebook()`](https://socimh.github.io/tidystata/reference/codebook.md)
  process wide integer datasets in batches. Panel shifts use direct
  lookup for compact, interleaved panels.
  [`destring()`](https://socimh.github.io/tidystata/reference/type_conversion.md),
  [`tostring()`](https://socimh.github.io/tidystata/reference/type_conversion.md)
  and
  [`encode()`](https://socimh.github.io/tidystata/reference/type_conversion.md)
  avoid repeated work on large inputs.

### Breaking changes

- Frequency weights must be integers. Zero weights exclude rows from
  counts, estimates and quantile codes.
- Numeric summaries return zero for an empty sum and raw median absolute
  deviation. Multiply raw MAD by 1.4826 for the former scale.
- [`cut_breaks()`](https://socimh.github.io/tidystata/reference/cut.md)
  returns ordered intervals by default. With explicit left-closed
  boundaries, values outside the range and at the upper endpoint become
  missing. Use `labels = NULL` for lower endpoints or `labels = FALSE`
  for zero-based codes. Quantile bins now accept constants and check
  group limits.
- [`codebook()`](https://socimh.github.io/tidystata/reference/codebook.md)
  includes missing counts and percentages by default. Use
  `.detail = FALSE` to get the previous compact columns.
- Empty strings count as missing in tables, indicators, codebooks,
  profiles and row counts. Stata missing tags remain distinct in groups,
  tabulations, duplicate checks, merge keys, panel IDs and row
  categories.
- Weighted Pearson correlations use Stata’s centering.

### Other changes

- [`findit()`](https://socimh.github.io/tidystata/reference/findit.md)
  adds survey table recipes for cell, row and column proportions. The
  survey-analysis vignette compares survey and srvyr estimates with
  Stata.

- [`profile_data()`](https://socimh.github.io/tidystata/reference/profile_data.md)
  reports typed numeric, categorical, text, logical and calendar
  summaries in one table.

- Use `.missing = FALSE` to omit missing responses from frequency tables
  and their tests, or to exclude missing group keys in
  [`tabstat()`](https://socimh.github.io/tidystata/reference/summ.md).
  Two-way tests report when they include missing categories.

- [`mrtab()`](https://socimh.github.io/tidystata/reference/mrtab.md)
  reports multiple selections by respondent and by response. By default
  a respondent must select at least one item. Set `.include = TRUE` to
  count respondents who answered at least one item, including
  nonselections.

- [`tab2()`](https://socimh.github.io/tidystata/reference/tab.md) and
  [`fre2()`](https://socimh.github.io/tidystata/reference/tab.md) offer
  two-sided Fisher tests for 2×2 tables with `.fisher = TRUE`.

- [`tab()`](https://socimh.github.io/tidystata/reference/tab.md) and
  related functions keep unused levels and labelled categories with
  `.drop = FALSE`.

- [`tab2()`](https://socimh.github.io/tidystata/reference/tab.md) and
  [`fre2()`](https://socimh.github.io/tidystata/reference/tab.md) accept
  `.pct` for row, column or overall percentages. Counts remain the
  default.

- [`stata_lag()`](https://socimh.github.io/tidystata/reference/panel.md),
  [`stata_lead()`](https://socimh.github.io/tidystata/reference/panel.md)
  and
  [`stata_diff()`](https://socimh.github.io/tidystata/reference/panel.md)
  accept an optional `id` vector for processing several panels in one
  call.

### Documentation

- The [`xtile()`](https://socimh.github.io/tidystata/reference/cut.md)
  help explains how missing measurements and weights count toward
  Stata’s quantile group limit.
- The frequency table help explains where empty-string rows appear and
  how they contribute to missing subtotals.

## tidystata 0.4.3

CRAN release: 2026-12-10

- Spearman p-values
  ([`spearman()`](https://socimh.github.io/tidystata/reference/corr.md),
  `pwcorr(.method = "spearman")`) no longer differ in the eighth
  significant digit on platforms where GCC fuses multiply-adds by
  default, such as Linux on ARM64.
- Tests that require results identical to base R are skipped when R is
  built without long double. Unexpected test warnings fail development
  and CI runs, but no longer fail CRAN’s checks.

## tidystata 0.4.2

CRAN release: 2026-12-08

- Clarified the package title and description for CRAN resubmission.
- [`findit()`](https://socimh.github.io/tidystata/reference/findit.md)
  help uses `\donttest{}` with an interactive guard for editor and
  clipboard examples.
- Exhaustive coverage, stress and catalogue test suites are skipped on
  CRAN to shorten check time; they still run in development and CI.

## tidystata 0.4.1

- Shorter, task-focused help, with editor and clipboard lookup guidance
  under
  [`findit()`](https://socimh.github.io/tidystata/reference/findit.md).
- Clearer README examples and frequency-table headings.
- Removed the unused `lifecycle` dependency.

## tidystata 0.4.0

- Added
  [`corr()`](https://socimh.github.io/tidystata/reference/corr.md),
  [`spearman()`](https://socimh.github.io/tidystata/reference/corr.md),
  [`encode()`](https://socimh.github.io/tidystata/reference/type_conversion.md)
  and Stata-style
  [`stata_recode()`](https://socimh.github.io/tidystata/reference/stata_recode.md)
  ([`recode()`](https://socimh.github.io/tidystata/reference/stata_recode.md)).
  [`pwcorr()`](https://socimh.github.io/tidystata/reference/corr.md)
  gains listwise deletion and p-value adjustments; Spearman p-values now
  use Stata 18’s beta approximation.
- [`findit()`](https://socimh.github.io/tidystata/reference/findit.md)
  accepts Stata text, improves matching and statistical examples, and
  adds editor/clipboard helpers. The bilingual reference uses smaller
  chapters.
- Breaking changes:
  [`as_character()`](https://socimh.github.io/tidystata/reference/type_conversion.md)
  now aliases
  [`tostring()`](https://socimh.github.io/tidystata/reference/type_conversion.md);
  use
  [`decode()`](https://socimh.github.io/tidystata/reference/type_conversion.md)
  for labels. `pct()` is removed; use
  [`pc()`](https://socimh.github.io/tidystata/reference/std.md). Preview
  helpers become
  [`preview()`](https://socimh.github.io/tidystata/reference/preview.md)
  and
  [`unpreview()`](https://socimh.github.io/tidystata/reference/preview.md),
  with head/tail and interval shortcuts; former names and row-slicing
  helpers are removed without aliases.
- [`isid()`](https://socimh.github.io/tidystata/reference/keys.md)
  replaces `.missok` with `.missing` and rejects empty strings by
  default.
  [`capture()`](https://socimh.github.io/tidystata/reference/capture.md)
  returns the result or invisible `NULL`, replacing Booleans.
- Added label-based dummy names and `.type = "tibble"` for
  [`ds()`](https://socimh.github.io/tidystata/reference/names.md),
  [`summ()`](https://socimh.github.io/tidystata/reference/summ.md) and
  [`tabstat()`](https://socimh.github.io/tidystata/reference/summ.md).
  Summary annotations now use messages.
- Faster, leaner calculations; fixes for weights, missing values,
  conversions, binning, dummy variables and input validation. Clearer
  help and previews.

## tidystata 0.3.2

- Fixed weighted summaries, percentile overflow and
  grouping/weight-column selection in summaries, tabulations and
  correlations.
- [`stata_merge()`](https://socimh.github.io/tidystata/reference/stata_merge.md)
  preserves master keys and matched values, retaining shared values on
  using-only rows.
- Binning handles SPSS missing values and rejects `integer64`; row
  extrema handle one-row groups and missing constants correctly.
- [`tostring()`](https://socimh.github.io/tidystata/reference/type_conversion.md)
  avoids scientific notation;
  [`destring()`](https://socimh.github.io/tidystata/reference/type_conversion.md)
  handles labelled text and rejects doubled signs.
  [`misstable()`](https://socimh.github.io/tidystata/reference/misstable.md)
  counts SPSS missing values.
- Fixed assertion collisions, factor ordering, Cramer’s V, empty dummy
  inputs, selection validation and other edge cases.

## tidystata 0.3.1

- Added a searchable bilingual Stata-to-R reference with source-linked
  examples, alternative approaches and command/package indexes.
- [`findit()`](https://socimh.github.io/tidystata/reference/findit.md)
  improves statistical mappings, missing-value handling, abbreviations
  and query matching. Variable names and hints customize examples;
  compact defaults retain expandable alternatives, qualifications and
  sources.

## tidystata 0.3.0

- Renamed statart to tidystata, focusing on exploration and preparation;
  removed legacy import/export, regression and plotting wrappers.
- Added
  [`findit()`](https://socimh.github.io/tidystata/reference/findit.md)
  for Stata commands, R functions and plain-language questions, with
  bilingual guides and compact, coloured examples.
- Expanded tabulations, weighted summaries, correlations, missing-value
  reports and grouped calculations.
- Added key checks, duplicate handling, Stata-style merges, panel
  operators, transformations and persistent previews.
- Checked statistical conventions against Stata; preserved table
  containers and consistent missing-value and label handling.
- Faster row calculations and aggregation, with fewer dependencies.
  Requires R 4.1.0 and dplyr 1.1.4 or later; flextable is optional.

## tidystata 0.2.0

- Initial CRAN submission.
