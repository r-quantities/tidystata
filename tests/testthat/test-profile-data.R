test_that("detailed codebooks preserve selection and default schemas", {
  d <- data.frame(a = c(1, NA), b = c("x", ""))
  z <- codebook(d, .detail = TRUE)
  expect_equal(z$miss_n, c(1, 1))
  expect_equal(z$miss_pct, c(50, 50))
  expect_identical(z[names(codebook(d))], codebook(d))
  expect_true(all(is.na(codebook(d[0, ], .detail = TRUE)$miss_pct)))
  expect_equal(ncol(codebook(d, dplyr::starts_with("zzz"), .detail = TRUE)), 6)
  expect_error(codebook(d, .detail = 1), "logical|TRUE")
})

test_that("mixed profiles retain typed ranges and respect categorical order", {
  d <- tibble::tibble(
    x = c(2, NA, 4),
    f = factor(c("a", "b", NA), levels = c("b", "a")),
    txt = c("abc", "", "abc"),
    flag = c(TRUE, FALSE, NA),
    day = as.Date("2020-01-01") + 1:3,
    stamp = as.POSIXct("2020-01-01", tz = "UTC") + 1:3,
    code = haven::labelled_spss(c(1, 1, 9), c(Yes = 1), na_values = 9)
  )
  z <- profile_data(dplyr::group_by(d, f))
  expect_false(dplyr::is_grouped_df(z))
  expect_identical(z$variable, names(d))
  expect_equal(z$mean, c(3, rep(NA_real_, 6)))
  expect_equal(z$sd[1], sqrt(2))
  expect_equal(z$median[1], 3)
  expect_equal(z$top[c(2, 3, 7)], c("b", "abc", "Yes"))
  expect_equal(z$miss_n[7], 1)
  expect_equal(z$empty[3], 1)
  expect_equal(z$min_length[3], 3)
  expect_equal(z$max_length[3], 3)
  expect_equal(z$true_pct[4], 50)
  expect_identical(z$date_min[5], d$day[1])
  expect_equal(z$datetime_max[6], d$stamp[3])
  expect_equal(nrow(profile_data(d, dplyr::starts_with("zzz"))), 0)
  expect_true(all(is.na(profile_data(d[0, ])$mean)))
  expect_equal(profile_data(d, doubled = x * 2)$mean, 6)
})
