# Profile mixed columns without treating categories as measurements

Add type-specific statistics to the detailed
[`codebook()`](https://socimh.github.io/tidystata/reference/codebook.md)
of a dataset.

## Usage

``` r
profile_data(.data, ...)
```

## Arguments

- .data:

  A data frame, tibble, or data.table.

- ...:

  \<[`tidy-select`](https://dplyr.tidyverse.org/reference/dplyr_tidy_select.html)\>
  or
  \<[`data-masking`](https://rlang.r-lib.org/reference/args_data_masking.html)\>
  Columns to select or compute with
  [`select_or_transmute()`](https://socimh.github.io/tidystata/reference/select_or_transmute.md).
  Existing columns, selection helpers, and named expressions can be
  mixed. Omit to include all columns.

## Value

An ungrouped table with one row per selected variable, retaining the
usual input table class. Each statistic has its own typed column.
Inapplicable and undefined statistics are missing. Variable labels
appear when available.

## Details

Groups are ignored. All statistics exclude missing observations. Numeric
variables show the mean, sample standard deviation, minimum, median and
maximum. Factors, haven-labelled variables and strings show the most
frequent observed value and its count. Ties use the first value in
category order. Codes are counted before decoding labels. Strings report
the empty count separately. Lengths and frequencies exclude empty
strings. Logical percentages use observed rows on a 0–100 scale. Dates
and datetimes have separate range columns. Datetimes display in UTC.
Other types retain their codebook statistics only.

## See also

Other inspection functions:
[`browse()`](https://socimh.github.io/tidystata/reference/browse.md),
[`codebook()`](https://socimh.github.io/tidystata/reference/codebook.md),
[`misstable()`](https://socimh.github.io/tidystata/reference/misstable.md),
[`names`](https://socimh.github.io/tidystata/reference/names.md),
[`var_type()`](https://socimh.github.io/tidystata/reference/var_type.md),
[`variables()`](https://socimh.github.io/tidystata/reference/variables.md)

## Examples

``` r
profile_data(lifeexp)
#> # A tibble: 6 × 25
#>   variable  label      type      n miss_n miss_pct unique     mean      sd   min
#>   <chr>     <chr>      <chr> <int>  <int>    <dbl>  <int>    <dbl>   <dbl> <dbl>
#> 1 region    Region     doub…    68      0     0         3   NA     NA       NA  
#> 2 country   Country    char…    68      0     0        68   NA     NA       NA  
#> 3 popgrowth Avg. annu… doub…    68      0     0        32    0.553  1.06e0  -2.5
#> 4 lexp      Life expe… doub…    68      0     0        20   71.7    5.16e0  57  
#> 5 gnppc     GNP per c… doub…    67      1     1.47     64 9137.     1.15e4 170  
#> 6 safewater Safe water doub…    54     14    20.6      32   77.2    2.06e1  36  
#> # ℹ 15 more variables: median <dbl>, max <dbl>, top <chr>, top_n <int>,
#> #   empty <int>, min_length <int>, max_length <int>, true_n <int>,
#> #   false_n <int>, true_pct <dbl>, false_pct <dbl>, date_min <date>,
#> #   date_max <date>, datetime_min <dttm>, datetime_max <dttm>

profile_data(lifeexp, country, high = lexp >= 70)
#> # A tibble: 2 × 25
#>   variable label   type        n miss_n miss_pct unique  mean    sd   min median
#>   <chr>    <chr>   <chr>   <int>  <int>    <dbl>  <int> <dbl> <dbl> <dbl>  <dbl>
#> 1 country  Country charac…    68      0        0     68    NA    NA    NA     NA
#> 2 high     NA      logical    68      0        0      2    NA    NA    NA     NA
#> # ℹ 14 more variables: max <dbl>, top <chr>, top_n <int>, empty <int>,
#> #   min_length <int>, max_length <int>, true_n <int>, false_n <int>,
#> #   true_pct <dbl>, false_pct <dbl>, date_min <date>, date_max <date>,
#> #   datetime_min <dttm>, datetime_max <dttm>
```
