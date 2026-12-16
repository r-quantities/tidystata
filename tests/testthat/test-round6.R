test_that("parallel summaries preserve order, signed zeros and extreme arithmetic", {
  old <- options(tidystata.threads = 1L)
  on.exit(options(old))
  i <- seq_len(100000L)
  d <- data.frame(
    g = rep(c(8:1, NA_integer_, 0L), 10000),
    x = rep(c(-0, 0, NA_real_, NaN, 1e16, -1e16, 1), length.out = length(i)),
    y = as.double(i %% 113L),
    z = rep(c(.Machine$double.xmax, Inf, -Inf, -0, NA_real_), 20000)
  )
  compute <- function() {
    list(
      summ(d, .by = g, .sort = FALSE),
      summ(d, x, y, .by = g, .stat = c("mean", "sd")),
      summ(d, y, .by = g, .stat = "mean")
    )
  }
  expected <- compute()
  options(tidystata.threads = 2L)
  actual <- compute()
  expect_identical(actual, expected)
  expect_identical(1 / actual[[1]]$min, 1 / expected[[1]]$min)
})

test_that("listwise correlations keep pair order and exact centers across threads", {
  old <- options(tidystata.threads = 1L)
  on.exit(options(old))
  i <- seq_len(120000L)
  d <- data.frame(x = i %% 7L, y = i %% 5L, z = i %% 11L)
  d$x[i %% 17L == 0L] <- NA_integer_
  for (data in list(d, transform(d, w = 1e16 + i * 2))) {
    options(tidystata.threads = 1L)
    expected <- corr(data)
    options(tidystata.threads = 2L)
    expect_identical(corr(data), expected)
    expect_identical(corr(data), expected)
  }
})

test_that("invalid thread settings fall back to one with a single warning", {
  i <- seq_len(100000L)
  d <- data.frame(x = i %% 7L, y = i %% 11L)
  withr::local_options(list(tidystata.threads = 1L))
  expected <- corr(d)
  options(tidystata.threads = 7L)
  expect_warning(actual <- corr(d), "tidystata.threads must be a whole number")
  expect_identical(actual, expected)
  expect_no_warning(actual <- corr(d))
  expect_identical(actual, expected)
})
