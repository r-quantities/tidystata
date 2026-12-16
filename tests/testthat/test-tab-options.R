test_that("declared categories expand only within observed group keys", {
  d <- data.frame(
    g = factor(c(1, 2), levels = 1:3),
    a = ordered(c("b", "a"), levels = c("b", "a", "c")),
    b = haven::labelled(c(1, 3), c(One = 1, Two = 2))
  )
  z <- tab(d, a, .by = g, .drop = FALSE)
  expect_identical(z$n, c(1L, 0L, 0L, 0L, 1L, 0L))
  expect_identical(levels(z$a), levels(d$a))
  expect_true(is.ordered(z$a))
  expect_equal(tab1(d, b, .drop = FALSE)$b$n, c(1, 0, 1))
  expect_equal(fre1(d, b, .drop = FALSE)$b$n, c(1, 0, 1, 2))
  expect_equal(fre(d, a, .drop = FALSE)$n, c(1, 1, 0, 2))
  expect_equal(tab(d, a, b, .drop = FALSE)$n, c(1, 0, 0, 0, 0, 1, 0, 0, 0))
  expect_equal(tab2(d, a, b, .drop = FALSE)[[3]], c(0, 0, 0))
  expect_equal(tab(d[0, ], a, .drop = FALSE)$n, rep(0, 3))
  expect_true(all(is.na(fre(d[0, ], a, .drop = FALSE)$percent)))
  expect_identical(tab(d, a), tab(d, a, .drop = TRUE))
  d$a[2] <- NA
  expanded <- tab(d, a, .drop = FALSE, .by = g, .missing = TRUE)
  expect_equal(sum(is.na(expanded$a)), 1)
  expect_equal(expanded$n[is.na(expanded$a)], 1)
  big <- data.frame(a = factor(1, levels = 1:1001))
  big$b <- big$a
  expect_error(tab(big, a, b, .drop = FALSE), "million")
})

test_that("Fisher and Pearson use observed counts before percentages", {
  d <- data.frame(
    a = factor(c(1, 1, 2, 2), levels = 1:3),
    b = c(1, 2, 1, 2),
    w = c(3, 1, 1, 3)
  )
  z <- suppressMessages(fre2(
    d,
    a,
    b,
    .wt = w,
    .pct = "row",
    .drop = FALSE,
    .chi2 = TRUE,
    .fisher = TRUE
  ))
  expect_true(is.na(z[[2]][3]))
  expect_equal(attr(z, "chi2")$statistic, 2)
  exact <- attr(z, "fisher")
  expect_equal(exact$p_value, 34 / 70)
  ref <- stats::fisher.test(matrix(c(3, 1, 1, 3), 2))
  expect_equal(exact$odds_ratio, unname(ref$estimate))
  expect_equal(c(exact$conf_low, exact$conf_high), as.numeric(ref$conf.int))
  expect_error(tab2(d, a, b, .fisher = TRUE, .wt = w / 2), "whole")
  expect_error(
    tab2(d, a, b, .fisher = TRUE, .wt = w, .wt_type = "analytic"),
    "whole"
  )
  expect_error(tab2(d[1:2, ], a, b, .fisher = TRUE), "nonempty")
  expect_null(attr(tab2(d, a, b), "fisher"))
})

test_that("frequency tables include missing responses with eligible weights", {
  d <- tibble::tibble(
    x = c(1, NA, 1, 2),
    y = c(1, 1, NA, NA),
    w = c(2, 3, 0, NA)
  )
  joint <- suppressMessages(tab(d, x, y, .wt = w))
  expect_equal(joint$n, c(2, 3))
  expect_equal(joint$percent, c(40, 60))
  expect_equal(joint$valid, c(100, NA))
  expect_equal(suppressMessages(tab(d, x, y, .wt = w, .missing = FALSE))$n, 2)
  for (fn in list(tab, tab1, tab2, fre, fre1, fre2)) {
    expect_identical(fn(d, x, y), fn(d, x, y, .missing = TRUE))
    expect_false(identical(fn(d, x, y), fn(d, x, y, .missing = FALSE)))
  }
})

test_that("Fisher can include missing responses in a two by two table", {
  d <- tibble::tibble(x = c(1, 1, NA, NA), y = c(1, 2, 1, 2))
  expect_message(
    out <- fre2(d, x, y, .fisher = TRUE),
    "Missing categories are included"
  )
  expect_equal(attr(out, "fisher")$p_value, 1)
})
