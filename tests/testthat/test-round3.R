test_that("weight shortcuts preserve validation and row alignment", {
  d <- data.frame(g = c(1L, 1L, 2L, 2L), x = c(1L, 2L, NA, 1L))
  w <- c(3, 1, 0, 0)
  expect_identical(
    tab(d, x, .by = g, .wt = w),
    tab(d, x, .by = g, .wt = setNames(w, letters[1:4]))
  )
  expect_message(z <- tab(d, x, .wt = c(NA, 2, 0, 1)), "Excluded 1")
  expect_identical(z$n, c(1, 2))
  expect_error(tab(d, x, .wt = c(1, 0, -1, Inf)), "finite")
  expect_error(tab(d, x, .wt = c(1, 0, -1, 2)), "negative")
})

test_that("packed missing patterns retain the first and last bits and ties", {
  for (width in c(4L, 8L, 16L, 32L, 33L)) {
    d <- as.data.frame(matrix(1L, 5, width))
    d[[1]][1] <- NA_integer_
    d[[width]][2] <- NA_integer_
    d[3, ] <- NA_integer_
    result <- misstable(d, .patterns = TRUE, .all = TRUE)
    expect_identical(result$n, c(2L, 1L, 1L, 1L))
    expect_identical(result[[1L]], c(1L, 1L, 0L, 0L))
    expect_identical(result[[width]], c(1L, 0L, 1L, 0L))
    expect_identical(result$percent, c(40, 20, 20, 20))
  }
  expect_null(missing_pattern_counts(list(c(FALSE, NA)), 1:2))
  expect_error(missing_pattern_counts(list(TRUE), 2L), "index")
})

test_that("mean-only weighted summaries retain the detailed arithmetic", {
  d <- data.frame(
    g = rep(1:6, each = 2),
    x = c(1, 4, -4, 4, 1e308, 0, 1, 1, 2, 3, Inf, 7),
    w = c(0.5, 1, 1, 1, 1e-308, 1e308, 1e308, 1e308, 0, 0, 0, 1)
  )
  for (type in c("analytic", "frequency")) {
    if (type == "frequency") {
      d$w <- ceiling(d$w)
    }
    one <- summ(d, x, .by = g, .wt = w, .wt_type = type, .stat = "mean")
    more <- summ(
      d,
      x,
      .by = g,
      .wt = w,
      .wt_type = type,
      .stat = c("mean", "n")
    )
    expect_identical(one$mean, more$mean)
    expect_identical(1 / one$mean, 1 / more$mean)
  }
})

test_that("common Pearson samples retain pairwise arithmetic and counts", {
  d <- data.frame(
    a = c(1e16, 1e16 + 2, 1e16 + 4, NA, 0),
    b = c(4, 2, 5, 3, NaN),
    c = c(8, 3, 1, 0, 1),
    constant = 1
  )
  for (rows in list(1:5, 1L, integer(), 4:5)) {
    x <- d[rows, ]
    expected <- pwcorr(x[stats::complete.cases(x), ], .adjust = "sidak")
    expect_identical(pwcorr(x, .listwise = TRUE, .adjust = "sidak"), expected)
    expected$p <- NULL
    expect_identical(corr(x), expected)
  }
})

test_that("explicit panel identifiers reproduce grouped shifts and differences", {
  d <- data.frame(
    id = rep(1:2, each = 4),
    t = rep(c(1L, 2L, 4L, 5L), 2),
    x = c(1, 3, 6, 10, 11, 15, NA, 21)
  )
  for (i in list(1:8, c(6, 2, 7, 1, 8, 3, 5, 4))) {
    z <- d[i, ]
    for (fun in list(stata_lag, stata_lead, stata_diff)) {
      for (k in 0:2) {
        ref <- dplyr::mutate(z, value = fun(x, k, t), .by = id)
        expect_identical(fun(z$x, k, z$t, id = z$id), ref$value)
      }
    }
  }
  id <- factor(c("a", NA, "a", NA))
  t <- as.Date("2020-01-01") + c(0, 0, 1, 1)
  x <- haven::labelled(1:4, c(first = 1L))
  expect_identical(
    stata_lag(x, time = t, id = id),
    vctrs::vec_slice(x, c(NA, NA, 1L, 2L))
  )
  expect_identical(
    stata_diff(t, time = c(1, 1, 2, 2), id = id),
    as.difftime(c(NA, NA, 1, 1), units = "days")
  )
  expect_identical(
    stata_lead(1:4, time = c(1, NA, 2, 2), id = id),
    c(3L, NA, NA, NA)
  )
  expect_error(stata_diff(1:4, time = c(1, 1, 1, 2), id = id), "Repeated time")
  expect_error(stata_lag(1:3, time = 1:3, id = 1:2), "same length")
  expect_error(stata_lead(1:3, time = 1:3, id = list(1, 2, 3)), "atomic")
  expect_identical(
    stata_diff(integer(), time = integer(), id = integer()),
    numeric()
  )
})

test_that("missing counts stack in key order and preserve missing groups", {
  d <- data.frame(
    g = factor(c("a", NA, "b", "a"), levels = c("b", "unused", "a")),
    x = c(NA, NA, 1, 1),
    y = c(NA, 1, NA, NA)
  )
  z <- misstable(d, x, y, .by = g)
  expect_identical(z$g, d$g[c(3, 3, 1, 1, 2, 2)])
  expect_identical(z$variable, rep(c("x", "y"), 3))
  expect_identical(z$miss_n, c(0L, 1L, 1L, 2L, 1L, 0L))
  expect_identical(z$miss_pct, c(0, 100, 50, 100, 100, 0))
  expect_identical(misstable(d[0, ], .by = g, .all = TRUE), z[0, ])
  expect_identical(misstable(d[0, ], x, .all = TRUE)$miss_pct, NA_real_)
})
