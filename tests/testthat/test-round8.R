test_that("batch profiles agree with narrow profiles in mixed surveys", {
  d <- data.frame(
    value = c(1L, NA, -2147483647L, 2147483647L, 2L),
    blank = rep(NA_integer_, 5),
    tied = c(4L, 2L, 4L, 2L, NA),
    day = as.Date("2020-01-01") + 0:4,
    group = factor(c("b", "a", NA, "a", "b")),
    text = c("a", "a", "b", NA, ""),
    flag = c(TRUE, TRUE, NA, FALSE, FALSE)
  )
  attr(d$value, "label") <- "Measurement"
  wide <- d[rep(seq_along(d), 40L)]
  for (fun in list(profile_data, codebook)) {
    expect_identical(fun(wide)[seq_along(d), ], fun(d))
    expect_identical(fun(wide[0L, ])[seq_along(d), ], fun(d[0L, ]))
  }
  expect_identical(
    codebook(wide, .detail = TRUE)[seq_along(d), ],
    codebook(d, .detail = TRUE)
  )
})

test_that("interleaved integer panels preserve gaps and original positions", {
  id <- rep(-9999:10000, 5L)
  t <- rep(c(-3L, -2L, 0L, 1L, 2L), each = 20000)
  x <- as.double(seq_along(t))
  for (shift in c(-2L, -1L, 0L, 1L, 2L)) {
    ref <- x[match(id * 10L + t - shift, id * 10L + t)]
    actual <- if (shift < 0) {
      stata_lead(x, -shift, time = t, id = id)
    } else {
      stata_lag(x, shift, time = t, id = id)
    }
    expect_identical(actual, ref)
  }
  expect_identical(
    stata_diff(x, time = t, id = id),
    x - stata_lag(x, time = t, id = id)
  )
  t[20001] <- t[1]
  expect_error(stata_lag(x, time = t, id = id), "Repeated|repeated|once")
})

test_that("late dictionary additions preserve repeated invalid positions", {
  numbers <- c(paste0(1:10000, ".002"), "-0", "+3.", NA_character_)
  expect_identical(destring(numbers), as.numeric(numbers))
  expect_identical(1 / destring(numbers), 1 / as.numeric(numbers))
  expect_warning(bad <- destring(c(numbers, "1.2.3")), "not a number")
  expect_identical(attr(bad, "problems")$row, 10004L)
  x <- c(rep("1", 262144L), "bad", "3.5", "bad", NA_character_)
  expect_warning(parsed <- destring(x), "not numbers")
  expect_identical(attr(parsed, "problems")$row, c(262145L, 262147L))
  expect_identical(as.vector(tail(parsed, 4)), c(NA, 3.5, NA, NA))
  y <- c(rep(2, 262144L), 1e-10, NaN, NA, -1e-10)
  expect_identical(tail(tostring(y), 4), tostring(tail(y, 4)))
})
