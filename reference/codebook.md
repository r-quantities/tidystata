# Inspect a dataset's codebook

Inspect the types, observed counts, distinct observed values, and
variable labels of a dataset or selected columns.

## Usage

``` r
codebook(.data, ..., .detail = TRUE)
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

- .detail:

  Include `miss_n` and `miss_pct` (0–100) before `unique`. Defaults to
  `TRUE`. The percentage is missing for zero rows.

## Value

An ungrouped table with one row per selected variable, in selection
order, with `variable`, `type`, `n` (observed values), `miss_n`,
`miss_pct`, and `unique` (distinct observed values). A `label` column is
included when labels are available. Empty or entirely missing columns
have zero counts; selecting no columns returns zero rows with the same
schema. The input's data.frame, tibble, or data.table container and
supported preview settings are preserved; other subclasses are not
reconstructed.

## Details

**Counting**

- Counts ignore existing groups. Data are ungrouped before selection, so
  grouping columns can be omitted. The input data remain unchanged.

- Missing values, including empty strings, `NaN`, tagged missing values,
  and SPSS user-missing values, are excluded.

- List columns count distinct elements without flattening; `NULL` and
  empty elements are included. Matrix and nested data-frame columns
  count complete rows, excluding rows with missing cells.

**Labels and types**

- Variable labels come from the `label` attribute, not value labels.
  Unlabelled variables receive `NA` when a label column is present.

- Units are appended to `type` when available.

## See also

[`ds()`](https://socimh.github.io/tidystata/reference/names.md),
[`variables()`](https://socimh.github.io/tidystata/reference/variables.md),
[`browse()`](https://socimh.github.io/tidystata/reference/browse.md)

Other inspection functions:
[`browse()`](https://socimh.github.io/tidystata/reference/browse.md),
[`misstable()`](https://socimh.github.io/tidystata/reference/misstable.md),
[`names`](https://socimh.github.io/tidystata/reference/names.md),
[`profile_data()`](https://socimh.github.io/tidystata/reference/profile_data.md),
[`var_type()`](https://socimh.github.io/tidystata/reference/var_type.md),
[`variables()`](https://socimh.github.io/tidystata/reference/variables.md)

## Examples

``` r
# All variables
codebook(lifeexp)
#> # A tibble: 6 × 7
#>   variable  label                    type             n miss_n miss_pct unique
#>   <chr>     <chr>                    <chr>        <int>  <int>    <dbl>  <int>
#> 1 region    Region                   double+label    68      0     0         3
#> 2 country   Country                  character       68      0     0        68
#> 3 popgrowth Avg. annual % growth     double          68      0     0        32
#> 4 lexp      Life expectancy at birth double          68      0     0        20
#> 5 gnppc     GNP per capita           double          67      1     1.47     64
#> 6 safewater Safe water               double          54     14    20.6      32

codebook(lifeexp, .detail = FALSE)
#> # A tibble: 6 × 5
#>   variable  label                    type             n unique
#>   <chr>     <chr>                    <chr>        <int>  <int>
#> 1 region    Region                   double+label    68      3
#> 2 country   Country                  character       68     68
#> 3 popgrowth Avg. annual % growth     double          68     32
#> 4 lexp      Life expectancy at birth double          68     20
#> 5 gnppc     GNP per capita           double          67     64
#> 6 safewater Safe water               double          54     32

# Selected variables
codebook(lifeexp, 1:4)
#> # A tibble: 4 × 7
#>   variable  label                    type             n miss_n miss_pct unique
#>   <chr>     <chr>                    <chr>        <int>  <int>    <dbl>  <int>
#> 1 region    Region                   double+label    68      0        0      3
#> 2 country   Country                  character       68      0        0     68
#> 3 popgrowth Avg. annual % growth     double          68      0        0     32
#> 4 lexp      Life expectancy at birth double          68      0        0     20

codebook(lifeexp, where(is.numeric))
#> # A tibble: 5 × 7
#>   variable  label                    type             n miss_n miss_pct unique
#>   <chr>     <chr>                    <chr>        <int>  <int>    <dbl>  <int>
#> 1 region    Region                   double+label    68      0     0         3
#> 2 popgrowth Avg. annual % growth     double          68      0     0        32
#> 3 lexp      Life expectancy at birth double          68      0     0        20
#> 4 gnppc     GNP per capita           double          67      1     1.47     64
#> 5 safewater Safe water               double          54     14    20.6      32

# Inspect an existing column alongside a computed column
codebook(lifeexp, country, gnppc_thousands = gnppc / 1000)
#> # A tibble: 2 × 7
#>   variable        label          type          n miss_n miss_pct unique
#>   <chr>           <chr>          <chr>     <int>  <int>    <dbl>  <int>
#> 1 country         Country        character    68      0     0        68
#> 2 gnppc_thousands GNP per capita double       67      1     1.47     64

starwars <- dplyr::starwars
codebook(starwars, films:starships)
#> # A tibble: 3 × 6
#>   variable  type      n miss_n miss_pct unique
#>   <chr>     <chr> <int>  <int>    <dbl>  <int>
#> 1 films     list     87      0        0     24
#> 2 vehicles  list     87      0        0     11
#> 3 starships list     87      0        0     16

codebook(starwars, ends_with("color"))
#> # A tibble: 3 × 6
#>   variable   type          n miss_n miss_pct unique
#>   <chr>      <chr>     <int>  <int>    <dbl>  <int>
#> 1 hair_color character    82      5     5.75     11
#> 2 skin_color character    87      0     0        31
#> 3 eye_color  character    87      0     0        15
```
