test_that("numeric missingness scans preserve keys, ties and NA semantics", {
  d <- data.frame(
    g = rep(c(1L, NA, -1L, 1L), 2500),
    x = rep(c(1L, NA, 1L, NA), 2500),
    y = rep(c(NaN, 0, 1, NA), 2500)
  )
  z <- misstable(d, x, y, .by = g, .all = TRUE)
  d$g <- as.double(d$g)
  ref <- misstable(d, x, y, .by = g, .all = TRUE)
  ref$g <- as.integer(ref$g)
  expect_identical(z, ref)
  z <- misstable(d, x, y, .patterns = TRUE, .all = TRUE)
  expect_identical(z$x, c(1L, 1L, 0L, 0L))
  expect_identical(z$y, c(1L, 0L, 1L, 0L))
  expect_identical(z$n, rep(2500L, 4))
})

test_that("ordered duplicate runs and shuffled keys return the same report", {
  d <- data.frame(
    pid = rep(1:2500, each = 4),
    wave = rep(c(1L, 2L, 2L, 4L), 2500)
  )
  z <- duplicates_report(d, pid, wave)
  expect_identical(z$observations, c(5000L, 5000L))
  expect_identical(z$surplus, c(0L, 2500L))
  expect_identical(z, duplicates_report(d[nrow(d):1, ], pid, wave))
})

test_that("compact cross tables preserve missing codes, holes and totals", {
  d <- data.frame(
    x = c(1L, 1L, 4L, NA),
    y = c(2L, NA, 2L, 3L),
    w = c(2, 3, 4, 5)
  )
  z <- tab2(.missing = TRUE, d, x, y, .wt = w)
  expect_identical(z[[2]], c(2, 4, 0))
  expect_identical(z[[3]], c(0, 0, 5))
  expect_identical(z[[4]], c(3, 0, 0))
  expect_identical(
    tab2(.missing = TRUE, d, x, y, .total = TRUE)$total,
    c(2L, 1L, 1L, 4L)
  )
})

test_that("late groups, all-missing items and extreme values retain the fallback results", {
  d <- data.frame(
    g = rep(c(1L, 2L), each = 6000),
    k = rep(c("alpha", NA_character_), 6000),
    x = rep(c(1, -1, NA, 2), 3000)
  )
  for (v in list(d$x, rep(NA_real_, 12000), rep(.Machine$double.xmax, 12000))) {
    d$x <- v
    ref <- d
    ref$g <- as.double(ref$g)
    s <- c("n", "mean", "sd")
    if (all(is.na(v))) {
      expect_warning(
        a <- summ(d, x, .by = c(g, k), .stat = s),
        "entirely missing"
      )
      expect_warning(
        b <- summ(ref, x, .by = c(g, k), .stat = s),
        "entirely missing"
      )
    } else {
      a <- summ(d, x, .by = c(g, k), .stat = s)
      b <- summ(ref, x, .by = c(g, k), .stat = s)
    }
    b$g <- as.integer(b$g)
    expect_identical(a, b)
  }
})

test_that("compact pairs keep first-seen keys and corrected means", {
  d <- data.frame(
    g = rep(c(3L, 1L, NA_integer_, 2L), 3000),
    f = rep(c("b", "a", "a"), 4000),
    x = 1e16 + (seq_len(12000) %% 19L) * 2,
    y = rep(c(1L, 0L, NA), 4000)
  )
  for (keys in list(c("g", "f"), c("f", "g"))) {
    s <- c("sd", "mean", "n")
    z <- summ(d, x, y, .by = tidyselect::all_of(keys), .stat = s, .sort = FALSE)
    ref <- d
    ref$g <- as.double(ref$g)
    expected <- summ(
      ref,
      x,
      y,
      .by = tidyselect::all_of(keys),
      .stat = s,
      .sort = FALSE
    )
    expected$g <- as.integer(expected$g)
    expect_identical(z, expected)
  }
})
