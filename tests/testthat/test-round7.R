test_that("missingness selections preserve range order and grouped keys", {
  d <- data.frame(
    g = rep(1:4, 2500),
    a = rep(c(1L, NA_integer_), 5000),
    b = rep(c(NA, 1, NaN, 2), 2500)
  )
  expect_identical(
    misstable(d, b:a, .by = g, .all = TRUE),
    misstable(d, b, a, .by = g, .all = TRUE)
  )
  expect_identical(
    misstable(d, g:b, .by = g, .all = TRUE),
    misstable(d, a, b, .by = g, .all = TRUE)
  )
  expect_identical(
    misstable(d, .patterns = TRUE, .all = TRUE),
    misstable(d, g, a, b, .patterns = TRUE, .all = TRUE)
  )
})

test_that("ungrouped Pearson results match grouped results for complete rows", {
  d <- data.frame(x = 1:12, y = rep(c(1L, 2L, NA), 4), z = rep(c(-2L, 4L), 6))
  a <- corr(d)
  b <- corr(transform(d, group = 1L), .by = group)
  b$group <- NULL
  expect_identical(a, b)
  expect_identical(a, corr(d, x, y, z))
  expect_identical(a, corr(transform(d, x = as.double(x))))
  expect_identical(a$n, rep(8L, 3))
})

test_that("native summaries and correlations retain results across uneven worker blocks", {
  old <- options(tidystata.threads = 1L)
  on.exit(options(old))
  i <- seq_len(100003L)
  d <- data.frame(
    x = rep(c(NA_integer_, 1:9), length.out = length(i)),
    y = i %% 17L,
    z = i %% 3L
  )
  a <- data.frame(g = i %% 23L, x = as.double(d$x), y = as.double(d$y))
  run <- function() {
    list(summ(a, .by = g), summ(a, .by = g, .stat = c("mean", "sd")), corr(d))
  }
  ref <- run()
  options(tidystata.threads = 2L)
  expect_identical(run(), ref)
})
