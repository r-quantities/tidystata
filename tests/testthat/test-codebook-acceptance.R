# Public codebook acceptance: 100 numbered scenarios.
# Expected counts are hand-calculated or derived with base R, never tidystata
# internals. Structured columns count complete observed rows; lists retain the
# established element identity semantics (NULL and empty vectors are elements).

cb_expect <- function(
  data,
  n,
  unique,
  type = NULL,
  variables = names(data),
  labels = NULL
) {
  out <- codebook(data)
  expect_identical(
    class(out),
    if (inherits(data, "data.table")) {
      c("data.table", "data.frame")
    } else if (inherits(data, "tbl_df")) {
      c("tbl_df", "tbl", "data.frame")
    } else {
      "data.frame"
    }
  )
  expect_false(inherits(out, "grouped_df"))
  expect_false(inherits(out, "rowwise_df"))
  expect_identical(out$variable, variables)
  expect_equal(out$n, n)
  expect_equal(out$miss_n, nrow(data) - n)
  expect_equal(
    out$miss_pct,
    if (nrow(data)) {
      100 * (nrow(data) - n) / nrow(data)
    } else {
      rep(NA_real_, length(n))
    }
  )
  expect_equal(out$unique, unique)
  expect_identical(
    names(out),
    if (is.null(labels)) {
      c("variable", "type", "n", "miss_n", "miss_pct", "unique")
    } else {
      c("variable", "label", "type", "n", "miss_n", "miss_pct", "unique")
    }
  )
  if (!is.null(type)) {
    expect_identical(out$type, type)
  }
  if (!is.null(labels)) {
    expect_identical(out$label, labels)
  }
  invisible(out)
}

# Keep the original case numbers and test names in both tiers.
cb_core <- c(
  c(1, 4, 6, 10:12, 15, 17, 20), # storage, missingness and dimensions
  c(21, 24, 27, 29), # calendar, units and integer64
  c(31, 33, 34, 36, 39, 41, 43, 46, 47), # imported codes and labels
  c(52, 56, 58:60, 69, 71, 76, 78), # selection, evaluation and grouping
  c(81, 82, 85, 87, 89:92), # structured columns and table classes
  94:100 # errors and end-to-end use
)
cb_case <- function(id, title, code) {
  if (stress_tier() != "cran" || id %in% cb_core) {
    test_that(sprintf("codebook coverage %03d: %s", id, title), {
      code()
    })
  }
}

cb_case(1, "integer storage and repeated values", function() {
  cb_expect(tibble::tibble(x = c(1L, 1L, 2L, NA_integer_)), 3, 2, "integer")
})
cb_case(2, "doubles exclude ordinary missing values", function() {
  cb_expect(tibble::tibble(x = c(1.5, NA, 2.5, 1.5)), 3, 2, "double")
})
cb_case(3, "logical values count both observed states", function() {
  cb_expect(tibble::tibble(x = c(TRUE, FALSE, TRUE, NA)), 3, 2, "logical")
})
cb_case(4, "empty strings are missing but spaces remain observed", function() {
  cb_expect(tibble::tibble(x = c("", " ", "a", "", NA)), 2, 2, "character")
})
cb_case(5, "Unicode character values retain identity", function() {
  cb_expect(
    tibble::tibble(x = c("\u4e2d", "\u6587", "\u4e2d", NA)),
    3,
    2,
    "character"
  )
})
cb_case(6, "factor counts omit unused levels", function() {
  cb_expect(
    tibble::tibble(x = factor(c("a", "a", NA), levels = c("a", "b"))),
    2,
    1,
    "factor"
  )
})
cb_case(7, "ordered factors preserve their type", function() {
  cb_expect(
    tibble::tibble(
      x = ordered(c("low", "high", NA), levels = c("low", "middle", "high"))
    ),
    2,
    2,
    "ordered"
  )
})
cb_case(8, "complex missing values are excluded", function() {
  cb_expect(
    tibble::tibble(x = c(1 + 2i, 1 + 2i, 2 + 1i, NA_complex_)),
    3,
    2,
    "complex"
  )
})
cb_case(9, "raw zero is observed", function() {
  cb_expect(tibble::tibble(x = as.raw(c(0, 0, 255))), 3, 2, "raw")
})
cb_case(10, "all missing numeric columns retain a row", function() {
  cb_expect(tibble::tibble(x = c(NA_real_, NA_real_)), 0, 0, "double")
})
cb_case(11, "NaN is missing", function() {
  cb_expect(tibble::tibble(x = c(NaN, NaN, 1)), 1, 1, "double")
})
cb_case(12, "infinities are observed distinct values", function() {
  cb_expect(tibble::tibble(x = c(Inf, -Inf, Inf, NA)), 3, 2, "double")
})
cb_case(13, "signed zeros have one identity", function() {
  cb_expect(tibble::tibble(x = c(0, -0, 0)), 3, 1, "double")
})
cb_case(14, "singleton observation", function() {
  cb_expect(tibble::tibble(x = 42), 1, 1, "double")
})
cb_case(15, "typed zero-row columns retain type and zero counts", function() {
  cb_expect(
    tibble::tibble(i = integer(), c = character(), l = logical()),
    c(0, 0, 0),
    c(0, 0, 0),
    c("integer", "character", "logical")
  )
})
cb_case(16, "no columns return the fixed empty schema", function() {
  cb_expect(tibble::tibble(), integer(), integer(), character())
})
cb_case(17, "zero-column data frame with rows remains empty", function() {
  cb_expect(
    data.frame(row.names = seq_len(4)),
    integer(),
    integer(),
    character()
  )
})
cb_case(18, "all unique values have unique count equal to n", function() {
  cb_expect(tibble::tibble(x = seq_len(1000)), 1000, 1000, "integer")
})
cb_case(19, "repetition changes n but not unique count", function() {
  x <- rep(c(3, 7, 11), c(20, 30, 50))
  cb_expect(tibble::tibble(x = x), 100, 3, "double")
})
cb_case(20, "mixed storage reports in input column order", function() {
  cb_expect(
    tibble::tibble(z = c("a", NA), a = c(1L, 2L), m = c(TRUE, NA)),
    c(1, 2, 1),
    c(1, 2, 1),
    c("character", "integer", "logical")
  )
})
cb_case(21, "leap dates use observed date identity", function() {
  cb_expect(
    tibble::tibble(
      x = as.Date(c("2024-02-29", "2024-02-29", "2024-03-01", NA))
    ),
    3,
    2,
    "date"
  )
})
cb_case(22, "datetime fractions count separate instants", function() {
  x <- as.POSIXct(c(0, 0.1, 0.1, NA), origin = "1970-01-01", tz = "UTC")
  cb_expect(tibble::tibble(x = x), 3, 2, "datetime")
})
cb_case(23, "timezone does not change instant counts", function() {
  x <- as.POSIXct(
    c(0, 0, 3600, NA),
    origin = "1970-01-01",
    tz = "America/New_York"
  )
  cb_expect(tibble::tibble(x = x), 3, 2, "datetime")
})
cb_case(24, "duration includes its declared unit", function() {
  cb_expect(
    tibble::tibble(x = as.difftime(c(1, 1, 2, NA), units = "hours")),
    3,
    2,
    "duration [hours]"
  )
})
cb_case(25, "all missing duration retains unit metadata", function() {
  cb_expect(
    tibble::tibble(x = as.difftime(c(NA_real_, NA_real_), units = "mins")),
    0,
    0,
    "duration [mins]"
  )
})
cb_case(26, "hms reports seconds and missingness", function() {
  skip_if_not_installed("hms")
  cb_expect(
    tibble::tibble(x = hms::as_hms(c(0, 3600, 3600, NA))),
    3,
    2,
    "time [secs]"
  )
})
cb_case(27, "measured units are displayed without conversion", function() {
  skip_if_not_installed("units")
  cb_expect(
    tibble::tibble(x = units::set_units(c(1, 1, 2, NA), "cm")),
    3,
    2,
    "units [cm]"
  )
})
cb_case(28, "empty measured vector retains unit", function() {
  skip_if_not_installed("units")
  cb_expect(
    tibble::tibble(x = units::set_units(numeric(), "m")),
    0,
    0,
    "units [m]"
  )
})
cb_case(
  29,
  "integer64 identity survives values above double precision",
  function() {
    skip_if_not_installed("bit64")
    x <- bit64::as.integer64(c(
      "9007199254740992",
      "9007199254740993",
      "9007199254740993",
      NA
    ))
    cb_expect(tibble::tibble(x = x), 3, 2, "integer64")
  }
)
cb_case(30, "deterministic wider data agree with base counts", function() {
  x <- tibble::as_tibble(stats::setNames(
    lapply(seq_len(30), function(i) {
      replace((seq_len(100) * i) %% 17, seq(i, 100, by = 31), NA)
    }),
    paste0("v", seq_len(30))
  ))
  cb_expect(
    x,
    unname(vapply(x, function(z) sum(!is.na(z)), integer(1))),
    unname(vapply(x, function(z) length(unique(z[!is.na(z)])), integer(1)))
  )
})
cb_case(31, "numeric haven labels do not merge value codes", function() {
  x <- haven::labelled(c(1, 2, 2, NA), labels = c(Same = 1, Same = 2))
  cb_expect(tibble::tibble(x = x), 3, 2, "double+label")
})
cb_case(32, "character haven labels preserve raw identities", function() {
  x <- haven::labelled(
    c("a", "b", "a", NA),
    labels = c(Alpha = "a", Beta = "b")
  )
  cb_expect(tibble::tibble(x = x), 3, 2, "character+label")
})
cb_case(33, "tagged missing codes are all excluded", function() {
  x <- haven::labelled(c(
    1,
    haven::tagged_na("a"),
    haven::tagged_na("z"),
    NA,
    1
  ))
  cb_expect(tibble::tibble(x = x), 2, 1, "double+label")
})
cb_case(
  34,
  "SPSS discrete user missing codes are excluded from unique",
  function() {
    x <- haven::labelled_spss(c(1, 1, 99, NA), na_values = 99)
    cb_expect(tibble::tibble(x = x), 2, 1, "double+label")
  }
)
cb_case(35, "SPSS multiple missing codes are excluded", function() {
  x <- haven::labelled_spss(c(1, 2, 97, 98, 99, NA), na_values = c(97, 98, 99))
  cb_expect(tibble::tibble(x = x), 2, 2, "double+label")
})
cb_case(36, "SPSS missing range includes its endpoints", function() {
  x <- haven::labelled_spss(c(1, 96, 97, 98, 99, 100, NA), na_range = c(97, 99))
  cb_expect(tibble::tibble(x = x), 3, 3, "double+label")
})
cb_case(37, "SPSS range and discrete exclusions compose", function() {
  x <- haven::labelled_spss(
    c(1, 1, 9, 97, 98, 99, NA),
    na_values = 9,
    na_range = c(97, 99)
  )
  cb_expect(tibble::tibble(x = x), 2, 1, "double+label")
})
cb_case(38, "SPSS all user missing has no observed identities", function() {
  x <- haven::labelled_spss(c(97, 98, 99, NA), na_range = c(97, 99))
  cb_expect(tibble::tibble(x = x), 0, 0, "double+label")
})
cb_case(39, "SPSS character missing code is omitted", function() {
  x <- haven::labelled_spss(
    c("yes", "yes", "missing", NA),
    na_values = "missing"
  )
  cb_expect(tibble::tibble(x = x), 2, 1, "character+label")
})
cb_case(40, "one variable label adds the ordered label column", function() {
  cb_expect(
    tibble::tibble(x = structure(c(1, NA), label = "Age in years")),
    1,
    1,
    "double",
    labels = "Age in years"
  )
})
cb_case(41, "mixed labels use NA for unlabelled variables", function() {
  cb_expect(
    tibble::tibble(a = structure(1:2, label = "Identifier"), b = c("a", "b")),
    c(2, 2),
    c(2, 2),
    c("integer", "character"),
    labels = c("Identifier", NA_character_)
  )
})
cb_case(42, "empty string label is treated as absent metadata", function() {
  cb_expect(tibble::tibble(x = structure(1:2, label = "")), 2, 2, "integer")
})
cb_case(43, "Unicode and multiline labels are unchanged", function() {
  label <- "\u5e74\u9f84\nAge"
  cb_expect(
    tibble::tibble(x = structure(1:2, label = label)),
    2,
    2,
    "integer",
    labels = label
  )
})
cb_case(44, "unselected labels do not add a label column", function() {
  x <- tibble::tibble(a = structure(1:2, label = "Hidden"), b = 1:2)
  out <- codebook(x, b)
  expect_identical(
    names(out),
    c("variable", "type", "n", "miss_n", "miss_pct", "unique")
  )
  expect_identical(out$variable, "b")
})
cb_case(45, "labelled empty column retains its label", function() {
  cb_expect(
    tibble::tibble(x = structure(integer(), label = "Empty measurement")),
    0,
    0,
    "integer",
    labels = "Empty measurement"
  )
})
cb_case(46, "value labels and variable labels remain distinct", function() {
  x <- haven::labelled(
    c(1, 2, NA),
    labels = c(No = 1, Yes = 2),
    label = "Response"
  )
  cb_expect(tibble::tibble(x = x), 2, 2, "double+label", labels = "Response")
})
cb_case(47, "labelled source is not mutated", function() {
  x <- tibble::tibble(
    x = haven::labelled_spss(
      c(1, 99, NA),
      labels = c(Yes = 1),
      na_values = 99,
      label = "Response"
    )
  )
  before <- serialize(x, NULL)
  out <- codebook(x)
  expect_identical(serialize(x, NULL), before)
  expect_equal(out$n, 1)
  expect_equal(out$unique, 1)
})
cb_case(48, "measured source is not mutated", function() {
  skip_if_not_installed("units")
  x <- tibble::tibble(x = units::set_units(c(1, NA, 1), "kg"))
  before <- serialize(x, NULL)
  cb_expect(x, 2, 1, "units [kg]")
  expect_identical(serialize(x, NULL), before)
})
cb_case(
  49,
  "all missing labelled source retains type and metadata",
  function() {
    x <- haven::labelled(
      c(NA_real_, haven::tagged_na("a")),
      labels = c(Yes = 1),
      label = "Unobserved"
    )
    cb_expect(
      tibble::tibble(x = x),
      0,
      0,
      "double+label",
      labels = "Unobserved"
    )
  }
)
cb_case(50, "list column label describes the whole variable", function() {
  x <- structure(list(1:2, 1:2, NA), label = "Nested responses")
  cb_expect(tibble::tibble(x = x), 2, 1, "list", labels = "Nested responses")
})
cb_case(51, "bare selection returns only requested variable", function() {
  out <- codebook(tibble::tibble(a = 1:2, b = c(3, NA)), b)
  expect_identical(out$variable, "b")
  expect_equal(out$n, 1)
})
cb_case(52, "positive positions preserve requested order", function() {
  out <- codebook(tibble::tibble(a = 1:2, b = 1:2, c = 1:2), 3, 1)
  expect_identical(out$variable, c("c", "a"))
})
cb_case(53, "negative selection omits specified columns", function() {
  out <- codebook(tibble::tibble(a = 1:2, b = 1:2, c = 1:2), -b)
  expect_identical(out$variable, c("a", "c"))
})
cb_case(54, "starts_with selects matching names", function() {
  out <- codebook(
    tibble::tibble(pre_a = 1:2, z = 1:2, pre_b = 1:2),
    tidyselect::starts_with("pre_")
  )
  expect_identical(out$variable, c("pre_a", "pre_b"))
})
cb_case(55, "ends_with selects matching names", function() {
  out <- codebook(
    tibble::tibble(a_id = 1:2, id_b = 1:2, c_id = 1:2),
    tidyselect::ends_with("_id")
  )
  expect_identical(out$variable, c("a_id", "c_id"))
})
cb_case(56, "where selects numeric storage types", function() {
  out <- codebook(
    tibble::tibble(i = 1:2, c = c("a", "b"), d = c(1, 2)),
    tidyselect::where(is.numeric)
  )
  expect_identical(out$variable, c("i", "d"))
})
cb_case(57, "all_of supports programmatic selection order", function() {
  wanted <- c("b", "a")
  out <- codebook(
    tibble::tibble(a = 1:2, b = 1:2, c = 1:2),
    tidyselect::all_of(wanted)
  )
  expect_identical(out$variable, wanted)
})
cb_case(58, "absent any_of selection has fixed empty schema", function() {
  out <- codebook(tibble::tibble(a = 1:2), tidyselect::any_of("absent"))
  expect_equal(nrow(out), 0)
  expect_identical(
    names(out),
    c("variable", "type", "n", "miss_n", "miss_pct", "unique")
  )
})
cb_case(59, "renamed selection retains original label", function() {
  out <- codebook(
    tibble::tibble(a = structure(1:2, label = "Original")),
    renamed = a
  )
  expect_identical(out$variable, "renamed")
  expect_identical(out$label, "Original")
})
cb_case(60, "computed column counts transformed values", function() {
  out <- codebook(tibble::tibble(x = c(1, 1, 2, NA)), squared = x^2)
  expect_identical(out$variable, "squared")
  expect_equal(out$n, 3)
  expect_equal(out$unique, 2)
})
cb_case(61, "logical computed columns retain logical type", function() {
  out <- codebook(tibble::tibble(x = c(1, 2, 3, NA)), positive = x > 1)
  expect_identical(out$type, "logical")
  expect_equal(out$n, 3)
  expect_equal(out$unique, 2)
})
cb_case(62, "multiple computed columns follow expression order", function() {
  out <- codebook(
    tibble::tibble(x = c(1, 2, NA)),
    square = x^2,
    present = !is.na(x)
  )
  expect_identical(out$variable, c("square", "present"))
  expect_equal(out$n, c(2, 3))
  expect_equal(out$unique, c(2, 2))
})
cb_case(63, "programmatic unquoting selects a column", function() {
  var <- rlang::sym("b")
  out <- codebook(tibble::tibble(a = 1:2, b = c(1, NA)), !!var)
  expect_identical(out$variable, "b")
  expect_equal(out$n, 1)
})
cb_case(64, "data pronoun computes without column ambiguity", function() {
  out <- codebook(tibble::tibble(x = c(1, 2, NA)), shifted = .data$x + 1)
  expect_identical(out$variable, "shifted")
  expect_equal(out$n, 2)
  expect_equal(out$unique, 2)
})
cb_case(65, "environment pronoun is available in computation", function() {
  offset <- 5
  out <- codebook(
    tibble::tibble(x = c(1, 1, NA), offset = c(10, 20, 30)),
    shifted = x + .env$offset
  )
  expect_identical(out$variable, "shifted")
  expect_equal(out$n, 2)
  expect_equal(out$unique, 1)
})
cb_case(66, "no-match prefix returns an empty result", function() {
  out <- codebook(tibble::tibble(a = 1:2), tidyselect::starts_with("none"))
  expect_equal(nrow(out), 0)
  expect_identical(out$variable, character())
})
cb_case(67, "explicit everything matches omitted selection", function() {
  x <- tibble::tibble(a = c(1, NA), b = c("a", "b"))
  expect_identical(codebook(x, tidyselect::everything()), codebook(x))
})
cb_case(68, "repeated selection does not duplicate variables", function() {
  out <- codebook(tibble::tibble(a = 1:2, b = 1:2), a, a)
  expect_identical(out$variable, "a")
  expect_equal(nrow(out), 1)
})
cb_case(69, "accepted computation is not rerun", function() {
  counter <- new.env(parent = emptyenv())
  counter$n <- 0L
  transform <- function(a) {
    force(a)
    counter$n <- counter$n + 1L
    a * 2
  }
  x <- tibble::tibble(a = 1:3)
  out <- codebook(x, doubled = transform(a))
  expect_identical(counter$n, 1L)
  expect_identical(out$variable, "doubled")
  expect_equal(out$unique, 3)
})
cb_case(70, "filtering and selection compose in a pipeline", function() {
  x <- tibble::tibble(id = 1:5, score = c(10, 10, NA, 20, 30))
  out <- x |> dplyr::filter(id <= 4) |> codebook(score)
  expect_identical(out$variable, "score")
  expect_equal(out$n, 3)
  expect_equal(out$unique, 2)
})
cb_case(71, "existing groups do not partition the codebook", function() {
  x <- dplyr::group_by(tibble::tibble(g = c("a", "b", "a"), x = c(1, 1, NA)), g)
  cb_expect(x, c(3, 2), c(2, 1), c("character", "double"))
})
cb_case(72, "multiple groups still yield one row per variable", function() {
  x <- dplyr::group_by(
    tibble::tibble(g = c("a", "a", "b"), h = c(1L, 2L, 1L), x = c(1, NA, 3)),
    g,
    h
  )
  cb_expect(x, c(3, 3, 2), c(2, 2, 2), c("character", "integer", "double"))
})
cb_case(73, "grouped factor includes only observed levels", function() {
  x <- dplyr::group_by(
    tibble::tibble(g = factor(c("a", "a"), levels = c("a", "b")), x = c(1, NA)),
    g,
    .drop = FALSE
  )
  cb_expect(x, c(2, 1), c(1, 1), c("factor", "double"))
})
cb_case(74, "zero-row grouped data retain all variables", function() {
  x <- dplyr::group_by(tibble::tibble(g = character(), x = double()), g)
  cb_expect(x, c(0, 0), c(0, 0), c("character", "double"))
})
cb_case(75, "missing grouping keys are counted as missing data", function() {
  x <- dplyr::group_by(tibble::tibble(g = c("a", NA, "b"), x = c(1, 2, NA)), g)
  cb_expect(x, c(2, 2), c(2, 2), c("character", "double"))
})
cb_case(76, "rowwise data are summarized as whole columns", function() {
  x <- dplyr::rowwise(tibble::tibble(a = c(1, 1, NA), b = c("x", "y", "x")))
  cb_expect(x, c(2, 3), c(1, 2), c("double", "character"))
})
cb_case(77, "rowwise identifier remains an ordinary variable", function() {
  x <- dplyr::rowwise(tibble::tibble(id = c("a", "b"), x = c(1, NA)), id)
  cb_expect(x, c(2, 1), c(2, 1), c("character", "double"))
})
cb_case(78, "grouped selection omits keys and preserves input", function() {
  x <- dplyr::group_by(tibble::tibble(g = c("b", "a", "b"), x = c(1, NA, 2)), g)
  before <- serialize(x, NULL)
  out <- codebook(x, x)
  expect_identical(serialize(x, NULL), before)
  expect_identical(out$variable, "x")
  expect_equal(out$n, 2)
})
cb_case(79, "row permutation leaves codebook counts invariant", function() {
  x <- tibble::tibble(a = c(1, 2, 1, NA), b = c("a", "b", "a", NA))
  expect_identical(codebook(x[c(4, 1, 3, 2), ]), codebook(x))
})
cb_case(80, "duplicating rows doubles n and preserves unique", function() {
  x <- tibble::tibble(a = c(1, NA, 1), b = c("a", "b", "b"))
  out <- codebook(dplyr::bind_rows(x, x))
  expect_equal(out$n, c(4, 6))
  expect_equal(out$unique, c(1, 2))
})
cb_case(81, "list duplicate vectors count one identity", function() {
  cb_expect(tibble::tibble(x = list(1:2, 1:2, 3:4, NA)), 3, 2, "list")
})
cb_case(82, "NULL and empty vectors remain list elements", function() {
  cb_expect(tibble::tibble(x = list(NULL, integer(), NULL, NA)), 3, 2, "list")
})
cb_case(83, "nested list structure is compared by identity", function() {
  cb_expect(
    tibble::tibble(x = list(list(a = 1), list(a = 1), list(a = 2))),
    3,
    2,
    "list"
  )
})
cb_case(84, "empty list column keeps one metadata row", function() {
  cb_expect(tibble::tibble(x = list()), 0, 0, "list")
})
cb_case(85, "matrix columns count complete row observations", function() {
  x <- matrix(c(1, 1, NA, 2, 2, NA), nrow = 3)
  cb_expect(tibble::tibble(x = x), 2, 1, "double")
})
cb_case(
  86,
  "partial-missing matrix rows are incomplete observations",
  function() {
    x <- matrix(c(1, 1, 2, NA, 3, 3), nrow = 3)
    cb_expect(tibble::tibble(x = x), 2, 2, "double")
  }
)
cb_case(87, "nested data frame uses complete-row identity", function() {
  x <- data.frame(a = c(1, 1, NA), b = c("x", "x", NA))
  cb_expect(tibble::tibble(x = x), 2, 1, "dataframe")
})
cb_case(88, "all incomplete nested rows have zero counts", function() {
  x <- data.frame(a = c(1, NA_real_), b = c(NA_real_, 2))
  cb_expect(tibble::tibble(x = x), 0, 0, "dataframe")
})
cb_case(
  89,
  "base data frame returns data frame and preserves row names",
  function() {
    x <- data.frame(a = c(1, 1, NA), row.names = c("one", "two", "three"))
    before <- serialize(x, NULL)
    cb_expect(x, 2, 1, "double")
    expect_identical(serialize(x, NULL), before)
  }
)
cb_case(90, "data.table input returns data.table without mutation", function() {
  skip_if_not_installed("data.table")
  x <- data.table::data.table(a = c(1, 1, NA), b = c("x", "y", "x"))
  before <- data.table::copy(x)
  cb_expect(x, c(2, 3), c(1, 2), c("double", "character"))
  expect_identical(x, before)
})
cb_case(91, "metadata-like input names do not collide", function() {
  nms <- c(
    "value",
    "variable",
    "label",
    "unit",
    "type",
    "n",
    "miss_n",
    "miss_pct",
    "unique"
  )
  x <- tibble::as_tibble(stats::setNames(
    rep(list(c(1, 1, NA)), length(nms)),
    nms
  ))
  cb_expect(
    x,
    rep(2, length(nms)),
    rep(1, length(nms)),
    rep("double", length(nms))
  )
})
cb_case(92, "Unicode non-syntactic names remain exact", function() {
  nms <- c("\u5e74\u9f84", "with spaces", "x-y", ".data")
  x <- tibble::as_tibble(stats::setNames(rep(list(c(1, NA)), length(nms)), nms))
  cb_expect(x, rep(1, 4), rep(1, 4), rep("double", 4))
})
cb_case(93, "reserved value name carries a variable label", function() {
  cb_expect(
    tibble::tibble(value = structure(c(1, NA), label = "Response")),
    1,
    1,
    "double",
    labels = "Response"
  )
})
cb_case(94, "NULL is rejected as non-data-frame input", function() {
  expect_error(codebook(NULL))
})
cb_case(95, "atomic vector input is rejected", function() {
  expect_error(codebook(1:3))
})
cb_case(96, "list input is rejected despite named columns", function() {
  expect_error(codebook(list(a = 1:3)))
})
cb_case(97, "absent bare selection errors", function() {
  expect_error(codebook(tibble::tibble(a = 1:3), absent))
})
cb_case(98, "out-of-range positional selection errors", function() {
  expect_error(codebook(tibble::tibble(a = 1:3), 1:10))
})
cb_case(99, "invalid computed output size errors", function() {
  expect_error(codebook(tibble::tibble(a = 1:3), bad = a[1:2]))
})
cb_case(100, "codebook integrates labelled survey preparation", function() {
  raw <- tibble::tibble(
    id = 1:6,
    age = c(20, 30, NA, 40, 50, 60),
    response = haven::labelled_spss(
      c(1, 2, 99, 1, 2, 99),
      labels = c(Yes = 1, No = 2),
      na_values = 99,
      label = "Response"
    )
  )
  prepared <- raw |>
    dplyr::filter(!is.na(age)) |>
    dplyr::mutate(adult = age >= 30)
  before <- serialize(prepared, NULL)
  out <- codebook(prepared, response, adult)
  expect_identical(out$variable, c("response", "adult"))
  expect_identical(out$label, c("Response", NA_character_))
  expect_equal(out$n, c(4, 5))
  expect_equal(out$unique, c(2, 2))
  expect_identical(serialize(prepared, NULL), before)
})
