# Tests ACC extraction from data.frame inputs `gulls_df()` and `albatrosses_df()`
# which are derived from real move2 inputs. data.frame pipeline ensures
# core tests run even if suggested move2 package is not installed.

test_that("Can get acc from compact-format acc data", {
  alb_data <- albatrosses_df()

  acc <- as_acc_df(alb_data, drop = TRUE)

  non_na <- which(!is.na(alb_data$eobs_acceleration_axes))

  expect_s3_class(acc, "acc")
  expect_length(acc, nrow(alb_data[non_na, ]))
  expect_true(is_uniform(acc))
  expect_identical(
    purrr::map_chr(
      bursts(acc),
      function(x) paste0(colnames(x), collapse = "")
    ),
    as.character(alb_data[non_na, ]$eobs_acceleration_axes)
  )
  expect_identical(
    purrr::map_chr(
      bursts(acc),
      function(x) paste(t(x), collapse = " ")
    ),
    alb_data[non_na, ]$eobs_accelerations_raw
  )
  expect_identical(
    freqs(acc),
    alb_data[non_na, ]$eobs_acceleration_sampling_frequency_per_axis
  )
  expect_identical(
    starts(acc),
    alb_data[non_na, ]$timestamp
  )
})

test_that("Can get acc from expanded-format acc data", {
  gulls_data <- gulls_df()

  acc_i <- which(gulls_data$sensor_type_id == 2365683)
  non_na <- which(!is.na(gulls_data$acceleration_raw_x))

  # Identify time series gap points
  gap_i <- which(c(TRUE, diff(gulls_data$timestamp[non_na]) > 0.5))

  acc <- as_acc_df(gulls_data, colset = acc_colset_raw_xyz(), drop = TRUE)

  expect_s3_class(acc, "acc")
  expect_length(acc, length(gap_i))
  expect_true(is_uniform(acc))
  expect_identical(
    unique(purrr::map(bursts(acc), colnames))[[1]],
    c("X", "Y", "Z")
  )
  expect_identical(
    unlist(purrr::map(bursts(acc), ~ .x[, "X"])),
    gulls_data[non_na, ]$acceleration_raw_x
  )
  expect_identical(
    unlist(purrr::map(bursts(acc), ~ .x[, "Y"])),
    gulls_data[non_na, ]$acceleration_raw_y
  )
  expect_identical(
    unlist(purrr::map(bursts(acc), ~ .x[, "Z"])),
    gulls_data[non_na, ]$acceleration_raw_z
  )
  expect_identical(
    unique(freqs(acc)),
    units::set_units(20, "Hz")
  )
  expect_identical(
    starts(acc),
    sort(gulls_data[non_na, ][gap_i, ]$timestamp)
  )
})

test_that("Can manually specify acc columns to use for parsing", {
  cols <- acc_colset_raw_xyz()
  g <- gulls_df()

  a <- as_acc_df(g, colset = cols)
  i <- which_imu_vals(g, colset = cols)

  expect_equal(
    unlist(lapply(bursts(a), function(b) b[, 1])),
    g[[cols[[1]]]][i]
  )
  expect_equal(
    unlist(lapply(bursts(a), function(b) b[, 2])),
    g[[cols[[2]]]][i]
  )
  expect_equal(
    unlist(lapply(bursts(a), function(b) b[, 3])),
    g[[cols[[3]]]][i]
  )
})

test_that("Can manually specify a subset of expanded-format cols", {
  col <- imu_colset(y = "acceleration_raw_y")
  g <- gulls_df()

  a <- as_acc_df(g, colset = col)
  i <- which_imu_vals(g, colset = col)

  expect_equal(
    unlist(lapply(bursts(a), function(b) b[, 1])),
    g[[as.character(col)]][i]
  )
})

test_that("Can manually specify acc columns in mixed acc type data", {
  alb <- albatrosses_df()
  gul <- gulls_df()
  d <- vctrs::vec_rbind(alb, gul)

  expect_identical(
    as_acc_df(alb, drop = TRUE),
    as_acc_df(d, colset = acc_colset_eobs(), drop = TRUE)
  )
  expect_identical(
    as_acc_df(gul, colset = acc_colset_raw_xyz(), drop = TRUE),
    as_acc_df(d, colset = acc_colset_raw_xyz(), drop = TRUE)
  )
  expect_identical(
    suppressWarnings(as_acc_df(d, drop = TRUE)),
    as_acc_df(
      d,
      colset = list(acc_colset_eobs(), acc_colset_raw_xyz()),
      drop = TRUE
    )
  )
  expect_identical(
    suppressWarnings(as_acc_df(d, drop = TRUE)),
    as_acc_df(
      d,
      colset = list(acc_colset_raw_xyz(), acc_colset_eobs()),
      drop = TRUE
    )
  )
})

test_that("Error on duplicate acc rows across colsets", {
  m <- vctrs::vec_rbind(gulls_df(), albatrosses_df())

  # Add raw xyz values to rows that already have eobs data
  eobs_rows <- which(!is.na(m$eobs_accelerations_raw))
  m$acceleration_raw_x[eobs_rows[1:3]] <- 1
  m$acceleration_raw_y[eobs_rows[1:3]] <- 1
  m$acceleration_raw_z[eobs_rows[1:3]] <- 1

  expect_error(
    suppressWarnings(as_acc_df(m)),
    "multiple sources of acc data"
  )
})

test_that("Automatically get all available colsets", {
  gul <- gulls_df()
  alb <- albatrosses_df()
  m <- vctrs::vec_rbind(gul, alb)

  expect_warning(a <- as_acc_df(m, drop = TRUE), "Detected multiple")
  a2 <- c(as_acc_df(gul, drop = TRUE), as_acc_df(alb, drop = TRUE))

  # Ensure same ordering on comparison
  expect_identical(a2[order(starts(a2))], a[order(starts(a))])
})

test_that("Multi-colset coalesce preserves index alignment with drop = FALSE", {
  m <- vctrs::vec_rbind(gulls_df(), albatrosses_df())
  suppressWarnings(a <- as_acc_df(m, drop = FALSE))

  expect_length(a, nrow(m))
})

test_that("Multi-colset coalesce places values at correct indices", {
  m <- vctrs::vec_rbind(gulls_df(), albatrosses_df())

  a_eobs <- as_acc_df(m, colset = acc_colset_eobs(), drop = FALSE)
  a_raw <- as_acc_df(m, colset = acc_colset_raw_xyz(), drop = FALSE)
  suppressWarnings(a_all <- as_acc_df(m, drop = FALSE))

  eobs_idx <- which(!is.na(a_eobs))
  raw_idx <- which(!is.na(a_raw))

  # No overlap between colsets
  expect_length(intersect(eobs_idx, raw_idx), 0)

  # Combined non-NA count matches sum of individual colsets
  expect_equal(sum(!is.na(a_all)), length(eobs_idx) + length(raw_idx))

  # Values at each colset's indices match
  expect_identical(a_all[eobs_idx], a_eobs[eobs_idx])
  expect_identical(a_all[raw_idx], a_raw[raw_idx])
})

test_that("Multi-colset drop = TRUE is subset of drop = FALSE", {
  m <- vctrs::vec_rbind(gulls_df(), albatrosses_df())

  suppressWarnings(a_drop <- as_acc_df(m, drop = TRUE))
  suppressWarnings(a_no_drop <- as_acc_df(m, drop = FALSE))

  expect_identical(a_drop, a_no_drop[!is.na(a_no_drop)])
})

test_that("Correctly error on bad colset specifications", {
  g <- gulls_df()

  expect_error(as_acc_df(g, colset = acc_colset_eobs()), "Missing columns")
  expect_error(as_acc_df(g, colset = "foobar"), "must be an <imu_colset>")
})

test_that("Error on a user-supplied colset whose columns are present but empty", {
  g <- gulls_df()
  g$acceleration_raw_x <- NA_real_
  g$acceleration_raw_y <- NA_real_
  g$acceleration_raw_z <- NA_real_

  # Columns exist (so they pass the "missing columns" check) but hold no data.
  # Without the guard this would fail later with a cryptic `round()` error.
  expect_error(
    as_acc_df(g, colset = acc_colset_raw_xyz()),
    "contain no data"
  )

  # A compact colset has no data when its bursts column is empty, even if the
  # axes and frequency columns are filled
  d <- acc_example_compact(.as.POSIXct(c(0, 10)))
  d$eobs_accelerations_raw <- NA_character_
  colset <- imu_colset(
    bursts = "eobs_accelerations_raw",
    axes = "eobs_acceleration_axes",
    frequency = "eobs_acceleration_sampling_frequency_per_axis"
  )

  expect_error(
    as_acc_df(d, colset = colset),
    class = "move2imu_error_colset_empty"
  )
})

test_that("Can split expanded-format data into bursts by inferred frequency", {
  m1 <- acc_example_expanded(
    c(
      seq(1, 3, by = 0.5),
      4,
      5.5,
      seq(6, 10, by = 0.5),
      seq(10.5, 50, by = 0.75)
    )
  )

  a <- as_acc_df(m1, drop = TRUE)

  expect_length(a, 4)
  expect_equal(purrr::map_int(bursts(a), nrow), c(5, 1, 11, 52))
  expect_equal(as.numeric(freqs(a)), c(2, NA, 2, signif(4 / 3, 6)))
})

test_that("Can use `min_freq` to avoid building bursts below freq thresh", {
  m1 <- acc_example_expanded(
    c(
      seq(1, 3, by = 0.5),
      4,
      5.5,
      seq(6, 10, by = 0.5),
      seq(10.5, 50, by = 0.75)
    )
  )

  a1 <- as_acc_df(m1, min_freq = 1, drop = TRUE)
  a2 <- as_acc_df(m1, min_freq = 2, drop = TRUE)

  # First bursts should be identical, but final burst should be split
  # fully into length-1 "bursts"
  expect_identical(a2[1:3], a1[1:3])
  expect_length(a2, length(a1) - 1 + nrow(bursts(a1)[[4]]))
  expect_identical(do.call(rbind, bursts(a2)[4:length(a2)]), bursts(a1)[[4]])
  expect_true(all(is.na(freqs(a2)[4:length(a2)])))

  expect_length(as_acc_df(m1, min_freq = Inf, drop = TRUE), nrow(m1))
  expect_identical(a1, as_acc_df(m1, min_freq = 0, drop = TRUE))

  # A units-valued `min_freq` is accepted and matches the bare-numeric (Hz) form
  expect_identical(
    as_acc_df(m1, min_freq = units::set_units(2, "Hz"), drop = TRUE),
    a2
  )

  # If `drop = FALSE`, partitioned bursts should fill indices that were
  # previously empty, and overall vector length should stay the same.
  g <- gulls_df()

  expect_length(as_acc_df(g, min_freq = 40, drop = FALSE), nrow(g))
})

test_that("Can drop missing acc values", {
  gulls_data <- gulls_df()

  # Provide cols explicitly below to avoid irrelevant multi-col warnings
  cols <- acc_colset_raw_xyz()

  acc <- as_acc_df(gulls_data, colset = cols, drop = FALSE)

  expect_identical(
    as_acc_df(gulls_data, colset = cols, drop = TRUE),
    acc[!is.na(acc)]
  )
  expect_length(acc, nrow(gulls_data))

  # Each burst is attached at its first row index; every other row is NA.
  first_i <- sapply(
    parse_bursts(
      gulls_data,
      colset = cols,
      timestamp = gulls_data$timestamp,
      track_id = as.character(gulls_data$id)
    )$bursts,
    function(x) x[1]
  )
  expect_equal(which(!is.na(acc)), sort(first_i))

  alb <- albatrosses_df()
  acc <- as_acc_df(alb, drop = FALSE)

  expect_identical(as_acc_df(alb, drop = TRUE), acc[!is.na(acc)])
})

test_that("Retain burst dimensions when missing data in some axes", {
  g <- gulls_df()

  g[["acceleration_raw_x"]][1:100] <- NA

  a <- as_acc_df(g, colset = acc_colset_raw_xyz(), drop = TRUE)
  expect_true(all(purrr::map(bursts(a), ncol) == 3))
})

test_that("Preserve time zone", {
  g <- gulls_df()
  a <- albatrosses_df()

  expect_equal(attr(starts(acc()), "tzone"), "UTC")
  expect_equal(attr(starts(acc(acc_burst_example(), 1)), "tzone"), "UTC")

  expect_equal(attr(starts(as_acc_df(a)), "tzone"), "UTC")

  a$timestamp <- seq_len(nrow(a))
  expect_equal(attr(starts(as_acc_df(a)), "tzone"), "UTC")

  a$timestamp <- .as.POSIXct(a$timestamp, "CET")
  # Set the attribute directly: `as.POSIXct(<POSIXct>, tz = )` ignores `tz`
  # before R 4.3, so this line was a silent no-op there.
  attr(g$timestamp, "tzone") <- "CET"
  expect_equal(attr(starts(as_acc_df(a)), "tzone"), "CET")
  expect_equal(attr(starts(as_acc_df(g)), "tzone"), "CET")
})

test_that("Equivalent data in burst and expanded format produce same acc", {
  t1 <- data.frame(
    id = 1,
    acceleration_x = as.numeric(1:10),
    acceleration_y = as.numeric(1:10),
    acceleration_z = as.numeric(1:10),
    timestamp = .as.POSIXct(seq(1, 1.9, by = 0.1)),
    x = 1,
    y = 1
  )

  t2 <- data.frame(
    id = 1,
    acceleration_axes = "XYZ",
    acceleration_sampling_frequency_per_axis = 10,
    accelerations_raw = c(
      paste0(rep(1:5, each = 3), collapse = " "),
      paste0(rep(6:10, each = 3), collapse = " ")
    ),
    timestamp = .as.POSIXct(c(1, 1.5)),
    x = 1,
    y = 1
  )

  expect_identical(as_acc_df(t1, drop = TRUE), as_acc_df(t2, drop = TRUE))
})

test_that("as_acc() checks expanded-format coltypes", {
  g <- gulls_df()
  g[["acceleration_raw_x"]] <- "foobar"

  expect_error(
    as_acc_df(g, colset = acc_colset_raw_xyz()),
    "Detected non-numeric column"
  )
  expect_silent(as_acc_df(g, colset = imu_colset(y = "acceleration_raw_y")))
})

test_that("Expanded bursts inherit the storage mode of their input columns", {
  t <- data.frame(
    acceleration_x = 1:10,
    acceleration_y = 1:10,
    acceleration_z = 1:10,
    ts = .as.POSIXct(seq(1, 1.9, by = 0.1))
  )

  a_int <- as_acc(t, timestamp = t$ts, track_id = NULL, drop = TRUE)

  expect_identical(storage.mode(bursts(a_int)[[1]]), "integer")
  expect_identical(unlist(bursts(a_int)), rep(1:10, 3))

  t[1:3] <- lapply(t[1:3], as.double)

  a_dbl <- as_acc(t, timestamp = t$ts, track_id = NULL, drop = TRUE)

  expect_identical(storage.mode(bursts(a_dbl)[[1]]), "double")
  expect_identical(unlist(bursts(a_dbl)), rep(as.numeric(1:10), 3))
})

test_that("as_acc() errors when expanded-format columns have mismatched units", {
  g <- gulls_df()

  g$acceleration_raw_x <- units::set_units(
    as.numeric(g$acceleration_raw_x),
    "m/s^2"
  )

  expect_error(
    as_acc_df(g, colset = acc_colset_raw_xyz()),
    "Multiple units detected"
  )
})

test_that("as_acc() uses column units as burst units for expanded data", {
  cols <- as.character(acc_colset_raw_xyz())

  g_plain <- gulls_df()
  g_units <- g_plain

  for (col in cols) {
    g_plain[[col]] <- as.numeric(g_plain[[col]])
    g_units[[col]] <- units::set_units(as.numeric(g_units[[col]]), "m/s^2")
  }

  a <- as_acc_df(g_units, colset = acc_colset_raw_xyz(), drop = TRUE)

  expect_s3_class(bursts(a)[[1]], "units")
  expect_identical(units::deparse_unit(bursts(a)[[1]]), "m s-2")

  # Units aside, the parse is unchanged
  expect_identical(
    drop_imu_units(a),
    as_acc_df(g_plain, colset = acc_colset_raw_xyz(), drop = TRUE)
  )
})

test_that("as_acc() errors on swapped burst column types", {
  a <- albatrosses_df()

  # Swap bursts and frequency columns
  expect_error(
    as_acc_df(
      a,
      colset = imu_colset(
        bursts = "eobs_acceleration_sampling_frequency_per_axis",
        axes = "eobs_acceleration_axes",
        frequency = "eobs_accelerations_raw"
      )
    ),
    "must be character"
  )

  # The bursts check fires first, so `axes` and `frequency` need their own
  # inputs to be reached at all.
  a$scratch_num <- 1
  a$scratch_chr <- "XYZ"

  expect_error(
    as_acc_df(
      a,
      colset = imu_colset(
        bursts = "eobs_accelerations_raw",
        axes = "scratch_num",
        frequency = "eobs_acceleration_sampling_frequency_per_axis"
      )
    ),
    "must be character"
  )

  expect_error(
    as_acc_df(
      a,
      colset = imu_colset(
        bursts = "eobs_accelerations_raw",
        axes = "eobs_acceleration_axes",
        frequency = "scratch_chr"
      )
    ),
    "must be numeric"
  )
})

test_that("Custom compact-format colset works end-to-end", {
  alb <- albatrosses_df()

  a <- as_acc_df(alb, colset = acc_colset_eobs())

  colnames(alb)[colnames(alb) == "eobs_acceleration_axes"] <- "my_axes"
  colnames(alb)[
    colnames(alb) == "eobs_acceleration_sampling_frequency_per_axis"
  ] <- "my_freq"
  colnames(alb)[colnames(alb) == "eobs_accelerations_raw"] <- "my_bursts"

  # Use the eobs columns via a custom colset (equivalent to acc_colset_eobs())
  custom <- imu_colset(
    bursts = "my_bursts",
    axes = "my_axes",
    frequency = "my_freq"
  )

  expect_identical(as_acc_df(alb, colset = custom), a)
})

test_that("Custom expanded-format colset works end-to-end", {
  gul <- gulls_df()

  a <- as_acc_df(gul, colset = acc_colset_raw_xyz())

  colnames(gul)[colnames(gul) == "acceleration_raw_x"] <- "acc_x"
  colnames(gul)[colnames(gul) == "acceleration_raw_y"] <- "acc_y"
  colnames(gul)[colnames(gul) == "acceleration_raw_z"] <- "acc_z"

  # Use the raw xyz columns via a custom colset (equivalent to
  # acc_colset_raw_xyz())
  custom <- imu_colset(x = "acc_x", y = "acc_y", z = "acc_z")

  expect_identical(as_acc_df(gul, colset = custom), a)
})

test_that("interval_tol and min_freq control burst parsing", {
  # 1 Hz data with one timestamp recorded 1.5 ms late. Consecutive intervals
  # (1.0015 s then 0.9985 s) differ by 3 ms, more than the default
  # `interval_tol`.
  ts <- cumsum(c(0, rep(1, 26), 1.0015, 0.9985, 1, 1))
  m <- acc_example_expanded(ts)

  expect_equal(n_samples(as_acc_df(m, drop = TRUE)), c(27, 1, 3))

  # A burst whose frequency equals `min_freq` exactly is kept whole
  expect_length(
    as_acc_df(m, interval_tol = 0.004, min_freq = 1, drop = TRUE),
    1
  )

  # Genuinely slow data (0.5 Hz) fall below the floor and are exploded into
  # individual (length-1) bursts; with no floor they stay a single burst.
  slow <- acc_example_expanded(cumsum(c(0, rep(2, 9))))
  expect_length(as_acc_df(slow, min_freq = 1, drop = TRUE), 10)
  expect_length(as_acc_df(slow, min_freq = 0, drop = TRUE), 1)

  # `interval_tol` acts during parsing, so gaps are already addressed without
  # needing a merge
  two <- acc_example_expanded(c(0:9, 10.5 + 0:9))
  expect_length(as_acc_df(two, drop = TRUE), 2)
  expect_length(
    as_acc_df(two, interval_tol = 0.5, merge_continuous = FALSE, drop = TRUE),
    1
  )
})

test_that("`min_freq` of 0.5 Hz applies by default", {
  # Single samples recorded alongside irregular GPS fixes, roughly every 5
  # minutes. Without the default frequency floor, they would pair up into
  # two-sample bursts.
  ts <- cumsum(c(0, 300, 301.5, 298, 302, 299.2, 300.8, 297.5, 303))
  m <- acc_example_expanded(ts)

  expect_equal(n_samples(as_acc_df(m, drop = TRUE)), rep(1, length(ts)))
  expect_equal(
    n_samples(as_acc_df(m, min_freq = 0, drop = TRUE)),
    c(2, 2, 2, 2, 1)
  )
})

test_that("Rounded millisecond timestamps parse into one burst by default", {
  # 16 Hz has a 62.5 ms period, so millisecond timestamps alternate between
  # 62 and 63 ms intervals
  ts <- floor(seq(0, by = 0.0625, length.out = 200) * 1000) / 1000
  a <- as_acc_df(acc_example_expanded(ts), drop = TRUE)

  expect_length(a, 1)
  expect_equal(as.numeric(freqs(a)), 16, tolerance = 1e-3)
})

test_that("Changes in sampling period are split only when larger than `interval_tol`", {
  # A change of tag setting from 20 Hz to 25 Hz (50 ms to 40 ms) is split
  ts <- c(
    seq(0, by = 0.05, length.out = 50),
    2.45 + seq(0.04, by = 0.04, length.out = 50)
  )
  a <- as_acc_df(acc_example_expanded(ts), drop = TRUE)
  expect_equal(as.numeric(freqs(a)), c(20, 25))

  # 100 Hz to about 90.9 Hz changes the period by exactly 1 ms (10 ms to
  # 11 ms), which the default `interval_tol` treats as timestamp noise. The
  # samples form one burst at an averaged frequency.
  ts <- c(
    seq(0, by = 0.01, length.out = 50),
    0.49 + seq(0.011, by = 0.011, length.out = 50)
  )
  m <- acc_example_expanded(ts)

  expect_length(as_acc_df(m, drop = TRUE), 1)

  # A smaller `interval_tol` separates the two rates
  expect_length(as_acc_df(m, interval_tol = 1e-4, drop = TRUE), 2)
})

test_that("A lone late timestamp is split off on its own", {
  # 20 Hz samples where one timestamp is recorded 2.5 ms late
  ts <- cumsum(c(0, rep(0.05, 5), 0.0525, 0.0475, rep(0.05, 4)))
  m <- acc_example_expanded(ts)

  # With the default `interval_tol`, the late sample is returned on its own and
  # the samples on either side keep their 20 Hz frequency
  a <- as_acc_df(m, drop = TRUE)
  expect_equal(n_samples(a), c(6, 1, 5))
  expect_equal(as.numeric(freqs(a)), c(20, NA, 20))

  # The late sample's intervals (52.5 ms then 47.5 ms) differ by 5 ms. A
  # `interval_tol` covering that keeps all samples in one burst.
  b <- as_acc_df(m, interval_tol = 0.006, merge_continuous = FALSE, drop = TRUE)
  expect_equal(n_samples(b), 12)
  expect_equal(as.numeric(freqs(b)), 20)
})

test_that("as_acc() validates tolerances", {
  compact <- data.frame(
    acceleration_axes = "XYZ",
    acceleration_sampling_frequency_per_axis = 10,
    accelerations_raw = "1 2 3 4 5 6",
    ts = .as.POSIXct(1)
  )

  expect_error(
    as_acc(compact, timestamp = compact$ts, track_id = NULL, min_freq = -1),
    "`min_freq` must be greater than or equal to 0"
  )
  expect_error(
    as_acc(
      compact,
      timestamp = compact$ts,
      track_id = NULL,
      interval_tol = -1,
      merge_continuous = FALSE
    ),
    "`interval_tol` must be greater than or equal to 0"
  )

  # An input with no rows to parse is checked the same way
  expect_error(
    as_acc(
      compact[0, ],
      timestamp = compact$ts[0],
      track_id = NULL,
      interval_tol = -1
    ),
    "`interval_tol` must be greater than or equal to 0"
  )
})

test_that("duplicate timestamps within a track are rejected", {
  expect_error(
    as_acc_df(acc_example_expanded(c(0, 0, 0, 1, 2, 3))),
    class = "move2imu_error_timestamp_duplicated"
  )

  # Duplicates shared across different tracks should be fine
  two_tracks <- acc_example_expanded(c(0, 0), id = c("a", "b"))
  expect_no_error(as_acc_df(two_tracks))
})

test_that("out-of-order timestamps within a track are rejected", {
  # Put problem timestamp in second track to also ensure all tracks are checked
  expect_error(
    as_acc_df(acc_example_expanded(
      c(0, 0.05, 0.10, 0, 0.10, 0.05),
      id = c("a", "a", "a", "b", "b", "b")
    )),
    class = "move2imu_error_timestamp_unordered"
  )
})

test_that("out-of-order timestamps are reported before duplicates", {
  expect_error(
    as_acc_df(acc_example_expanded(c(0, 0, 1, 0.5))),
    class = "move2imu_error_timestamp_unordered"
  )
})

test_that("NA timestamps on IMU records are rejected", {
  expect_error(
    as_acc_df(acc_example_expanded(c(0, 0.05, NA, 0.10))),
    "must be non-NA"
  )

  # NA values outside of IMU data rows don't error
  d <- data.frame(
    id = 1,
    acceleration_x = c(1, 2, NA, 3),
    acceleration_y = c(1, 2, NA, 3),
    acceleration_z = c(1, 2, NA, 3),
    timestamp = as.POSIXct(
      c(0, 0.05, NA, 0.10),
      tz = "UTC",
      origin = "2020-01-01"
    ),
    x = 1,
    y = 1
  )
  expect_no_error(as_acc_df(d, drop = TRUE))
})

test_that("Only IMU records are considered when checking data ordering", {
  d <- data.frame(
    id = 1,
    acceleration_raw_x = c(1, NA, 2, NA, 3),
    acceleration_raw_y = c(4, NA, 5, NA, 6),
    acceleration_raw_z = c(7, NA, 8, NA, 9),
    timestamp = as.POSIXct(
      c(0, 0.05, 0.05, 0.02, 0.10),
      tz = "UTC",
      origin = "2020-01-01"
    ),
    x = 1,
    y = 1
  )

  # Across all records the timestamps are neither ordered nor unique
  expect_true(any(time_steps(d$timestamp, d$id) <= 0))

  # But the acc records alone are strictly increasing
  expect_no_error(a <- as_acc_df(d, drop = TRUE))
  expect_length(a, 1)
  expect_identical(n_samples(a), 3L)
  expect_equal(as.numeric(freqs(a)), 20)
  expect_identical(bursts(a)[[1]][, "X"], c(1, 2, 3))
})

test_that("compact bursts must also be ordered and unique within a track", {
  expect_error(
    as_acc_df(acc_example_compact(.as.POSIXct(c(2, 0)))),
    class = "move2imu_error_timestamp_unordered"
  )
  expect_error(
    as_acc_df(acc_example_compact(.as.POSIXct(c(0, 0)))),
    class = "move2imu_error_timestamp_duplicated"
  )
  expect_no_error(as_acc_df(acc_example_compact(.as.POSIXct(c(0, 2)))))

  comp <- acc_example_compact(.as.POSIXct(c(0, 0)), id = c(1, 2))
  expect_no_error(as_acc_df(comp))
})

test_that("compact rows without burst values become missing bursts", {
  d <- acc_example_compact(.as.POSIXct(c(0, 10)))

  # Axes and frequency alone are not data
  d$eobs_accelerations_raw[2] <- NA
  a <- as_acc_df(d)

  expect_identical(is.na(a), c(FALSE, TRUE))
  expect_identical(is.na(a), !acc_sample_rows(d))

  # Empty strings are missing too, as in data read with `read.csv()`
  d$eobs_accelerations_raw[2] <- ""
  a <- as_acc_df(d)

  expect_identical(is.na(a), c(FALSE, TRUE))
  expect_identical(is.na(a), !acc_sample_rows(d))

  # A bursts column with only empty strings has no data
  d$eobs_accelerations_raw <- ""
  expect_error(
    active_acc_colsets(d),
    class = "move2imu_error_colset_not_detected"
  )
})

test_that("compact rows missing only a frequency keep their samples", {
  d <- acc_example_compact(.as.POSIXct(c(0, 10)))
  d$eobs_acceleration_sampling_frequency_per_axis[2] <- NA

  a <- as_acc_df(d)

  expect_identical(is.na(a), c(FALSE, FALSE))
  expect_identical(is.na(a), !acc_sample_rows(d))
  expect_identical(bursts(a)[[2]], bursts(a)[[1]])
  expect_true(is.na(freqs(a)[2]))

  # The colset is still detected when no row has a frequency
  d$eobs_acceleration_sampling_frequency_per_axis <- NA_real_

  a <- as_acc_df(d)

  expect_identical(is.na(a), c(FALSE, FALSE))
  expect_identical(acc_sample_rows(d), c(TRUE, TRUE))
  expect_true(all(is.na(freqs(a))))
})

test_that("compact bursts must hold a whole number of numeric samples", {
  d <- acc_example_compact(.as.POSIXct(c(0, 10)))

  bad <- c("1 2 3 4 5", "  ", "1 2 abc")

  for (b in bad) {
    d$eobs_accelerations_raw[2] <- b
    expect_error(as_acc_df(d), class = "move2imu_error_bursts_invalid")
  }

  # A burst with no axes can't be shaped into samples, though the row still
  # holds data
  d$eobs_accelerations_raw[2] <- "1 2 3"

  for (axes in c("", NA)) {
    d$eobs_acceleration_axes[2] <- axes
    expect_identical(acc_sample_rows(d), c(TRUE, TRUE))
    expect_error(as_acc_df(d), class = "move2imu_error_bursts_invalid")
  }

  # All invalid rows are reported
  d$eobs_acceleration_axes <- "XYZ"
  d$eobs_accelerations_raw <- "1 2"
  expect_error(as_acc_df(d), "rows 1 and 2")
})

test_that("tracks that are not grouped together are rejected", {
  d <- acc_example_expanded(c(1, 2, 3, 4), id = c("a", "b", "a", "b"))

  expect_error(as_acc_df(d), "Not all tracks are grouped")

  d$id <- c("a", "a", "b", "b")
  expect_s3_class(as_acc_df(d), "acc")
})

test_that("as_acc() treats NULL track_id as a single track", {
  # Two tracks that are contiguous in time, so the only thing keeping their
  # samples in separate bursts is the track ID.
  d <- acc_example_expanded(
    seq(0, 0.5, by = 0.1),
    id = rep(c("a", "b"), each = 3)
  )

  per_track <- as_acc_df(d, drop = TRUE)
  one_track <- as_acc(d, timestamp = d$timestamp, track_id = NULL, drop = TRUE)

  # One burst per track, versus a single burst spanning every sample
  expect_length(per_track, 2)
  expect_identical(purrr::map_int(bursts(per_track), nrow), c(3L, 3L))

  expect_length(one_track, 1)
  expect_identical(nrow(bursts(one_track)[[1]]), 6L)

  # A single supplied track ID is equivalent to NULL
  expect_identical(
    as_acc(
      d,
      timestamp = d$timestamp,
      track_id = rep("a", nrow(d)),
      drop = TRUE
    ),
    one_track
  )
})

test_that("a single IMU record is parsed without ordering checks", {
  # One row has nothing to compare against, so the ordering checks short-circuit.
  # Expanded data cannot derive a frequency from a lone sample.
  e <- acc_example_expanded(0)

  a <- as_acc_df(e, drop = TRUE)

  expect_length(a, 1)
  expect_identical(n_samples(a), 1L)
  expect_true(is.na(freqs(a)))

  # A compact row carries its own frequency, so it parses fully
  c1 <- as_acc_df(acc_example_compact(.as.POSIXct(0)), drop = TRUE)

  expect_length(c1, 1)
  expect_identical(n_samples(c1), 20L)
})

test_that("track IDs are compared by observed value, not declared levels", {
  # Subsetting a factor track_id leaves its unused levels behind. Those must not
  # be counted as tracks that the data failed to group.
  d <- acc_example_expanded(c(1, 2, 3, 4), id = c("a", "a", "b", "b"))
  d$id <- factor(d$id, levels = c("a", "b", "unused"))

  expect_identical(
    as_acc_df(d, drop = TRUE),
    as_acc_df(
      acc_example_expanded(c(1, 2, 3, 4), id = c("a", "a", "b", "b")),
      drop = TRUE
    )
  )
})

test_that("an empty input returns an empty vector", {
  empty <- gulls_df()[0, ]
  a <- as_acc_df(empty)

  expect_s3_class(a, "acc")
  expect_length(a, 0)
})

test_that("burst frequency is span-based (unbiased) for non-uniform spacing", {
  # Uniform spacing: span frequency equals the mean instantaneous frequency.
  m_uniform <- acc_example_expanded(c(0, 1, 2))
  expect_equal(as.numeric(freqs(as_acc_df(m_uniform, drop = TRUE))), 1)

  # Non-uniform spacing normally splits bursts, but a interval_tol covering the
  # 0.4 s deviation incorporates them together.
  # The derived frequency is biased with (mean(1/diff)); instead use (n-1)/span.
  m_jitter <- acc_example_expanded(c(0, 1, 2.4))
  a <- as_acc_df(m_jitter, interval_tol = 0.4, drop = TRUE)

  expect_length(a, 1)
  expect_equal(as.numeric(freqs(a)), signif(2 / 2.4, 6))
})

test_that("as_acc() validates timestamp and track_id for data.frame input", {
  # Unlike the move2 method, which reads both from the object's metadata, the
  # tabular method takes them as arguments and has to check them itself.
  d <- acc_example_expanded(c(1, 2, 3, 4), id = c("a", "a", "b", "b"))

  expect_error(as_acc(d), 'argument "timestamp" is missing')
  expect_error(
    as_acc(d, timestamp = d$timestamp),
    "track_id = NULL",
    class = "move2imu_error_track_unspecified"
  )
  expect_no_error(as_acc(
    d,
    timestamp = as.numeric(d$timestamp),
    track_id = NULL
  ))
  # Rejected by the shared `timestamp_to_POSIXct()`, so the wording matches the
  # one used by `acc()`/`starts<-` rather than being specific to this entry point
  expect_error(
    as_acc(d, timestamp = as.character(d$timestamp), track_id = NULL),
    "must be a timestamp, not <character>"
  )

  # `units` vectors are numeric, but their unit would be silently ignored, so we
  # don't accept them
  expect_error(
    as_acc(
      d,
      timestamp = units::set_units(as.numeric(d$timestamp), "s"),
      track_id = NULL
    ),
    "must be a timestamp, not <units>"
  )
  expect_error(
    as_acc(d, timestamp = d$timestamp[1:2], track_id = NULL),
    "must be the same length"
  )
  expect_error(
    as_acc(d, timestamp = d$timestamp, track_id = d$id[1:2]),
    "must be the same length"
  )
  expect_error(
    as_acc(d, timestamp = d$timestamp, track_id = c("a", NA, "b", "b")),
    "must not contain missing values"
  )
})

test_that("as_acc() rejects unused arguments for either burst format", {
  df <- data.frame(
    acceleration_x = as.numeric(1:4),
    acceleration_y = as.numeric(1:4),
    acceleration_z = as.numeric(1:4),
    ts = .as.POSIXct(1:4)
  )

  expect_error(
    as_acc_df(albatrosses_df(), typo = 1),
    "`\\.\\.\\.` must be empty"
  )
  expect_error(as_acc_df(gulls_df(), typo = 1), "`\\.\\.\\.` must be empty")
  expect_error(
    as_acc(df, timestamp = df$ts, track_id = NULL, typo = 1),
    "`\\.\\.\\.` must be empty"
  )
})

test_that("Timestamps that are not POSIXct are normalized", {
  # move2 permits a `numeric`, `Date`, or `POSIXt` time column, so the tabular
  # method accepts the same range through its `timestamp` argument.
  d <- as_acc_df(acc_example_compact(as.Date(c("2020-01-01", "2020-01-02"))))
  expect_identical(
    starts(d),
    as.POSIXct(c("2020-01-01", "2020-01-02"), tz = "UTC")
  )

  # Numeric timestamps are seconds since the epoch
  n <- as_acc_df(acc_example_compact(c(0, 10)))
  expect_identical(starts(n), .as.POSIXct(c(0, 10)))

  e <- acc_example_expanded(seq(0, 0.9, by = 0.1))
  a <- as_acc_df(e, drop = TRUE)

  expect_identical(
    as_acc(
      e,
      timestamp = as.POSIXlt(e$timestamp),
      track_id = e$id,
      drop = TRUE
    ),
    a
  )
  expect_identical(
    as_acc(
      e,
      timestamp = as.numeric(e$timestamp),
      track_id = e$id,
      drop = TRUE
    ),
    a
  )

  # Burst frequencies are derived from the timestamps for expanded data, so a
  # `Date` column must be seconds there too: a daily series is 1/86400 Hz.
  # `min_freq = 0` keeps such a slow series as a single burst.
  e$timestamp <- as.Date("2020-01-01") + seq_len(nrow(e)) - 1

  daily <- as_acc_df(e, min_freq = 0, drop = TRUE)

  expect_equal(as.numeric(freqs(daily)), signif(1 / 86400, 6))
  expect_identical(starts(daily), as.POSIXct("2020-01-01", tz = "UTC"))
})
