# xtile() and cut_breaks() against Stata's `xtile` and `egen cut()`
# (data-raw/stata-parity/xtile.do).
input <- stata_fixture("summ-input")
groups <- stata_fixture("xtile-output")
cuts <- stata_fixture("cut-output")

test_that("xtile() matches Stata's xtile, nquantiles()", {
  for (n in c(2, 3, 4, 5, 10)) {
    for (group in unique(input$g)) {
      rows <- input$g == group & !is.na(input$x)
      x <- input$x[rows]
      expected <- groups[[paste0("q", n)]][rows]
      if (anyNA(expected)) {
        expect_error(xtile(x, n, labels = FALSE), "observation count")
        next
      }
      label <- paste("n =", n, "group", group)
      expect_identical(
        suppressWarnings(xtile(x, n, labels = FALSE)),
        as.integer(expected),
        label = label
      )
      for (wt in c("fw", "aw")) {
        expect_identical(
          suppressWarnings(xtile(x, n, labels = FALSE, wt = input[[wt]][rows])),
          as.integer(groups[[paste0(substr(wt, 1, 1), "q", n)]][rows]),
          label = paste(label, wt)
        )
      }
    }
  }
})

test_that("cut_breaks() uses egen cut()'s left-closed intervals", {
  x <- cuts$x
  for (range in c("in", "wide")) {
    narrow <- range == "in"
    at <- if (narrow) c(0, 2.5, 5, 10) else c(-10, 0, 2.5, 5, 10, 40)
    expected <- if (narrow) cuts$c_in else cuts$c_at
    codes <- if (narrow) cuts$c_inic else cuts$c_ic
    intervals <- cut_breaks(x, breaks = at)
    expect_true(is.ordered(intervals))
    expect_equal(at[as.integer(intervals)], expected)
    expect_equal(cut_breaks(x, breaks = at, labels = NULL), expected)
    expect_identical(
      cut_breaks(x, breaks = at, labels = FALSE),
      as.integer(codes)
    )
  }
})

test_that("xtile group limits include missing measurements as Stata does", {
  ref <- stata_fixture("review-050")
  expected <- stats::setNames(ref$value, ref$metric)
  expect_equal(expected[["quantile_short_rc"]], 198)
  expect_error(xtile(1:2, n = 5), "observation count")
  x <- c(1, 2, NA, NA, NA)
  expect_equal(expected[["quantile_excluded_rc"]], 198)
  expect_error(xtile(x, n = 5, wt = c(1, 1, 0, NA, 0)), "observation count")
  for (kind in c("unweighted", "weighted")) {
    wt <- if (kind == "weighted") rep(1, 5) else NULL
    codes <- unname(expected[paste0("quantile_", kind, "_", 1:2)])
    expect_stata_equal(
      suppressWarnings(cut_quantile(x, n = 5, labels = FALSE, wt = wt)),
      c(codes, NA, NA, NA)
    )
  }
})
