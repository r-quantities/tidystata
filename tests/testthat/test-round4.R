test_that("compact weighted means reproduce the general route in input order", {
  d <- data.frame(g = c(1L, NA, 0L, 0L, NA, 1L), x = c(3, 7, NA, 2, 8, 5))
  for (w in list(c(0, 1, 2, 0, 3, 0.5), rep(0, 6), rep(c(1e-308, 1e308), 3))) {
    for (type in c("frequency", "analytic")) {
      weights <- if (type == "frequency") ceiling(w) else w
      z <- summ(
        d,
        x,
        .by = g,
        .wt = weights,
        .wt_type = type,
        .stat = "mean",
        .sort = FALSE
      )
      ref <- summ(
        d,
        x,
        .by = g,
        .wt = weights,
        .wt_type = type,
        .stat = c("mean", "n"),
        .sort = FALSE
      )
      expect_identical(z$g, ref$g)
      expect_identical(z$mean, ref$mean)
    }
  }
})

test_that("compact summaries keep warnings, variable order and key order", {
  d <- data.frame(g = c(2L, 1L, NA, 1L), a = c(NA, 4, 1, 3), b = 1:4)
  actual <- summ(
    d,
    dplyr::all_of(c("b", "a")),
    .by = g,
    .stat = c("n", "mean", "sd")
  )
  expect_identical(actual$name, rep(c("b", "a"), 3))
  expect_identical(actual$g, rep(c(1L, 2L, NA), each = 2))
  expect_identical(actual$n, c(2L, 2L, 1L, 0L, 1L, 1L))
  d$a <- NA_real_
  expect_warning(summ(d, a, .by = g, .stat = "mean"), "entirely missing")
})

test_that("grouped defaults preserve exact distinct identities and extrema", {
  d <- data.frame(
    g = rep(c(2L, 1L, NA), each = 4),
    x = c(
      -0,
      0,
      1,
      1 + .Machine$double.eps,
      Inf,
      Inf,
      -Inf,
      NaN,
      rep(NA_real_, 4)
    ),
    y = rep(c(2L, 1L, 2L, NA), 3)
  )
  result <- summ(d, .by = g, .sort = FALSE)
  d$g <- as.double(d$g)
  reference <- summ(d, .by = g, .sort = FALSE)
  reference$g <- as.integer(reference$g)
  expect_identical(result, reference)
  expect_identical(1 / result$min, 1 / reference$min)
})

test_that("short and wide row means preserve observation order and missingness", {
  for (k in c(1L, 4L, 16L, 17L)) {
    x <- rep(c(.Machine$integer.max, -.Machine$integer.max, NA_integer_), k)
    items <- as.data.frame(matrix(x, ncol = k))
    items[1, 1] <- NA_integer_
    expected <- rowMeans(items, na.rm = TRUE)
    expected[is.nan(expected)] <- NA_real_
    expect_identical(row_mean(items), expected)
    expect_identical(row_sum(items), rowSums(items, na.rm = TRUE))
    expect_identical(row_mean(items, na.rm = FALSE), rowMeans(items))
  }
  for (k in c(4L, 16L, 17L)) {
    d <- as.data.frame(matrix(
      rep(c(1e16, -1e16, 1, 2, NA), length.out = k * 7),
      7
    ))
    d[1, ] <- NA_real_
    expected <- rowMeans(d, na.rm = TRUE)
    expected[1] <- NA_real_
    expect_identical(row_mean(d), expected)
    expect_identical(row_sum(d), rowSums(d, na.rm = TRUE))
  }
})

test_that("whole panel differences preserve gaps and fractional time matches", {
  x <- c(3, 4, 9, 7, 4, 5)
  id <- rep(1:2, each = 3)
  expect_identical(
    stata_diff(x, time = c(1L, 2L, 4L, 1L, 2L, 3L), id = id),
    c(NA, 1, NA, NA, -3, 1)
  )
  expect_identical(
    stata_diff(x, time = c(1, 1.5, 2, 1, 1.5, 2), id = id),
    c(NA, NA, 6, NA, NA, -2)
  )
})

test_that("integer missing counts preserve sorted keys, holes and SPSS masks", {
  d <- data.frame(g = c(1L, NA, -1L, 1L, -1L), x = c(NA, 0, 1, NaN, 1))
  d$y <- haven::labelled_spss(c(1, 99, 2, NA, 99), na_values = 99)
  z <- misstable(d, .by = g)
  expect_identical(z$g, rep(c(-1L, 1L, NA), each = 2))
  expect_identical(z$miss_n, c(0L, 1L, 2L, 1L, 0L, 1L))
  expect_identical(z$valid_n, c(2L, 1L, 0L, 1L, 1L, 0L))
  expect_identical(z$miss_pct, c(0, 50, 100, 50, 0, 100))
})
