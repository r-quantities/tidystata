# Tabulate multiple-response indicators

Compare the percentage of respondents selecting each option with its
percentage of all selections. Each row is one questionnaire.

## Usage

``` r
mrtab(
  .data,
  ...,
  .by = NULL,
  .wt = NULL,
  .wt_type = c("frequency", "analytic"),
  .include = FALSE
)
```

## Arguments

- .data:

  A data frame, tibble or data.table with one row per respondent.

- ...:

  Select numeric 0/1 or logical indicators. Omit for all columns except
  grouping keys and the weight column. Named expressions are allowed.

- .by:

  Optional grouping columns. Overrides existing groups.

- .wt:

  Optional numeric column or one weight per input row. Zero and missing
  weights exclude rows. Negative weights are invalid.

- .wt_type:

  Frequency weights must be whole numbers. Analytic weights are
  normalized to the number of included respondents per group.

- .include:

  Count people with observed items but no selections as respondents.
  Defaults to `FALSE`, matching Stata's community command `mrtab` 2.20.
  Use `TRUE` for its `include` option.

## Value

An ungrouped table with one row per group and option. Group keys precede
`variable`, optional variable `label`, selection count `n`,
`respondents`, `responses`, `respondent_pct`, `response_pct` and
`miss_n`. Percentages use the 0–100 scale and are missing for zero
denominators. The usual input table class is retained where supported.

## Details

By default, a respondent needs at least one selection. Completely
unanswered questionnaires are excluded. Unknown items contribute no
selection and appear in the unweighted `miss_n` among included
respondents. SPSS user missings count as unknown. Analytic weights
normalize over included respondents by group. Respondent percentages can
sum above 100. Response percentages sum to 100 when there are
selections.

## See also

Other tabulation functions:
[`tab()`](https://socimh.github.io/tidystata/reference/tab.md)

## Examples

``` r
d <- data.frame(bus = c(1, 0, 1), walk = c(1, 1, 0), site = c(1, 1, 2))
mrtab(d, bus:walk)
#>   variable n respondents responses respondent_pct response_pct miss_n
#> 1      bus 2           3         4       66.66667           50      0
#> 2     walk 2           3         4       66.66667           50      0

mrtab(d, bus:walk, .by = site)
#>   site variable n respondents responses respondent_pct response_pct miss_n
#> 1    1      bus 1           2         3             50     33.33333      0
#> 2    1     walk 2           2         3            100     66.66667      0
#> 3    2      bus 1           1         1            100    100.00000      0
#> 4    2     walk 0           1         1              0      0.00000      0
```
