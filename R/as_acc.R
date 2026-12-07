#' Convert an object to an `acc` vector
#'
#' @description
#' Extract acceleration data from a `move2` or `data.frame` and convert to an
#' `acc` vector.
#'
#' Data are extracted from the object's [active_acc_colsets()].
#'
#' @param x A `move2` or `data.frame` containing acceleration data. A `move2`
#'   will typically be loaded from disk with [move2::mt_read()] or downloaded
#'   using [move2::movebank_download_study()].
#' @param timestamp When `x` is a `data.frame`, a vector of timestamps
#'   corresponding to the recording time of each row of `x`.
#'
#'   Accepts `POSIXct`, `POSIXlt`, `Date`, or numeric values. `Date` objects
#'   are treated as being recorded at midnight, UTC. Numeric values are
#'   interpreted as the number of seconds since `1970-01-01 00:00:00 UTC`.
#'   Inputs are all converted to `POSIXct`.
#' @param track_id When `x` is a `data.frame`, a vector of IDs identifying the
#'   track (or other grouping variable) for each row in `x`. Bursts are never
#'   built across tracks, and adjacent bursts are only merged within a track.
#'
#'   Provide `NULL` to indicate that all rows belong to the same track.
#' @param colset An `imu_colset` object or list of `imu_colset` objects
#'   specifying the columns of `x` that contain acceleration data. By default,
#'   constructs bursts for all column sets that are detected in `x` that also
#'   contain data (see [active_acc_colsets()]).
#'
#'   Several common colsets are listed under [movebank_acc_colsets()]. To
#'   specify a custom set of columns, use [imu_colset()].
#' @param min_freq For expanded-format data, the minimum allowable burst
#'   frequency in the output. Any burst whose derived frequency falls below
#'   this value is instead split into individual (length-1) bursts.
#'   Increase this value to avoid producing slow-frequency bursts. By default,
#'   samples recorded at at least 0.5 Hz will be combined into bursts.
#'
#'   Inputs with compatible [units][units::units] are converted to Hz
#'   internally. If no units are specified, `min_freq` is assumed to
#'   be in Hz.
#' @param interval_tol Tolerance (in seconds) for noise in the intervals
#'   between recorded timestamps. When grouping expanded-format samples into
#'   bursts, two consecutive sample intervals belong to the same burst if they
#'   differ by at most `interval_tol`. When merging adjacent bursts (see
#'   `merge_continuous`), the next burst must start within `interval_tol` of the
#'   end of the previous one.
#'
#'   The default of 0.001 accommodates timestamps recorded to the
#'   nearest millisecond. See details.
#'
#'   Inputs with compatible [units][units::units] are converted to seconds
#'   internally. If no units are specified, `interval_tol` is assumed to be in
#'   seconds.
#' @param merge_continuous Logical value indicating whether to merge
#'   adjacent bursts. Two adjacent bursts are merged if the end of the first
#'   burst coincides with the start of the second burst (within `interval_tol`)
#'   and they have the same sampling frequency. This is useful for
#'   processing continuous data that have been stored in chunks
#'   split at regular intervals (i.e. in compact-format data). See
#'   [merge_imu()].
#' @param drop Logical indicating whether empty bursts should
#'   be dropped from the output. If `drop = FALSE`, then the length of the
#'   output will match the number of rows in the input data `x` and
#'   bursts will be stored at the index location corresponding to the start time
#'   of the burst.
#' @param ... These dots are for future extensions and must be empty.
#'
#' @details
#' By default (`drop = FALSE`), the output vector will be the same length
#' as the input. This facilitates the use of an IMU burst vector as a column
#' in a data.frame. For expanded data formats, multiple rows of input data will
#' be represented in a single row in the output (corresponding to the start
#' timestamp of the burst).
#'
#' ## Input requirements
#'
#' `as_*()` functions require that the input be sorted by track and in
#' increasing time order (with no duplicate timestamps) within each track. For
#' `move2` inputs, see [move2::mt_is_track_id_cleaved()],
#' [move2::mt_is_time_ordered()], and [move2::mt_filter_unique()] for help
#' diagnosing issues with data organization.
#'
#' IMU data may be stored in **expanded** format (one sample per row, with a
#' column for each axis) or **compact** format (one burst per row, stored as a
#' space-delimited string alongside columns giving the burst's axes and
#' sampling frequency). See [imu_colset()] for more details.
#'
#' `as_*()` will throw an error if the IMU data can't be parsed. Common causes
#' include:
#'
#' - An axis column (expanded format) or burst string (compact format)
#'   contains any non-numeric data values.
#' - The values in a compact-format burst string are separated by something
#'   other than single spaces.
#' - A compact-format burst has no recorded axes or incorrectly recorded axes
#'   (that is, not some combination of `"X"`, `"Y"` or `"Z"`).
#' - The number of values in a compact-format burst is not a multiple of the
#'   number of axes recorded for that burst.
#' - The compact-format frequency column contains invalid (e.g., negative)
#'   values for rows with burst data.
#'
#' ## Dealing with noise in recorded timestamps
#'
#' For expanded-format data, `as_*()` groups samples into bursts by comparing
#' the intervals between consecutive samples. New bursts start when the
#' sampling interval changes. However, this can be complicated if the timestamps
#' contain noise. Noise can result from random errors in the recorded
#' timestamps, small glitches in the actual tag recording times, or from
#' loss of precision due to rounding.
#'
#' `as_*()` functions allow for a small amount of noise when identifying
#' burst start and end times and when deciding if adjacent bursts can be merged
#' together. You can control this with the `interval_tol` argument, which sets
#' how much the intervals between timestamps may vary, in seconds. See
#' `vignette("timestamps", package = "move2imu")` for worked examples.
#'
#' When grouping samples into bursts, two consecutive intervals belong to the
#' same burst if they differ by at most `interval_tol`. For instance, for data
#' recorded at 20 Hz (intervals of 50 ms) with `interval_tol = 0.001` (1 ms), an
#' interval of 50 ms can be followed by one of 49-51 ms without starting a new
#' burst.
#'
#' Similarly, when merging adjacent bursts, the end of the first burst must
#' also be within `interval_tol` of the start of the second burst. Use
#' [burst_intervals()] to see the gap times between adjacent bursts. Adjacent
#' bursts are only merged if they also have the same sampling frequency.
#'
#' ### Guidelines
#'
#' In general, `interval_tol` should be set at least to the precision of your
#' timestamps to correctly absorb artifacts that result from timestamp rounding.
#' For instance, for data reported at the millisecond level, `interval_tol`
#' should be set to `0.001`. If your data contain additional timestamp jitter
#' (see below), then raise the `interval_tol` further to account for it.
#'
#' Sometimes individual timestamps come earlier or later than expected. This
#' perturbs both the preceding and the subsequent timestamps. For
#' instance, at 20 Hz (intervals of 50 ms), a sample recorded 2 ms late gives
#' adjacent intervals of 52 ms and 48 ms. To avoid splitting a burst at this
#' timestamp, the provided `interval_tol` must cover the difference between the
#' two (i.e. `0.004`). Note that this is twice the actual error in the timestamp
#' itself. When `interval_tol` is too low, the burst is split at the late
#' timestamp, often leaving that sample in a single-sample "burst" of its own.
#'
#' You can explore the distribution of sampling intervals in your data with
#' `table(diff(timestamp))`, where `timestamp` is the vector of timestamps
#' in your data.
#'
#' Note that a high `interval_tol` can risk combining signals from different
#' frequencies. For instance, at 50 Hz (20 ms intervals), `interval_tol = 0.005`
#' would allow signals recorded between 40 Hz (25 ms intervals) and 66.7 Hz
#' (15 ms intervals) to be combined. This blending becomes worse at higher
#' frequencies. Keep `interval_tol` below the difference in sampling interval
#' implied by any frequencies that you need to keep apart.
#'
#' ### Timestamp drift
#'
#' Samples that gradually drift in time can have intervals that change by less
#' than `interval_tol` from one to the next, so they are grouped into a single
#' burst. Each burst assumes that its samples are evenly spaced, so recovering
#' the timestamps from such a burst will show a difference between the original
#' timestamps and the burst-derived sample timestamps. You can check whether
#' drift may be present in your data by looking for discrepancies between the
#' burst-derived samples obtained with [imu_samples()] and the original input
#' timestamps.
#'
#' True clock drift (i.e., drift between the tag's reported time and the actual
#' time) can't be accounted for during parsing, as there is no signature of the
#' drift in the timestamps themselves.
#'
#' ### Single-sample bursts
#'
#' A sample that can't be grouped with a neighbouring sample is returned on its
#' own, with `NA` frequency. These samples cannot later be merged with
#' [merge_imu()]. If they should belong to a burst, increase `interval_tol`.
#' Samples in runs whose frequency falls below `min_freq` (0.5 Hz by default)
#' are also returned individually. If you expect slower bursts, lower
#' `min_freq`.
#'
#' @return An object of class `acc` inheriting from class `imu`.
#'
#' @seealso [movebank_acc_colsets()] for supported acceleration column sets
#'   in Movebank.
#'
#' @export
#'
#' @examples
#' # Acceleration samples stored one per row. For a `data.frame`, the timestamp
#' # and track ID of each row are supplied separately.
#' d <- data.frame(
#'   acceleration_x = c(1, 2, 3, 4),
#'   acceleration_y = c(5, 6, 7, 8),
#'   acceleration_z = c(9, 10, 11, 12),
#'   timestamp = as.POSIXct("2024-01-01", tz = "UTC") + seq(0, 0.3, by = 0.1),
#'   id = "tag_1"
#' )
#'
#' # The samples become one 10 Hz burst, placed at the row where it starts
#' as_acc(d, timestamp = d$timestamp, track_id = d$id)
#'
#' # Pass `track_id = NULL` when every row belongs to the same track
#' as_acc(d, timestamp = d$timestamp, track_id = NULL)
#'
#' @examplesIf rlang::is_installed("move2")
#' # Example move2 compact-format data: acc bursts stored in strings in individual rows
#' alb <- albatrosses()
#'
#' # move2 objects provide timestamp and track ID metadata automatically.
#' as_acc(alb)
#'
#' # Expanded-format data: bursts are constructed from samples stored across rows
#' g <- gulls()
#'
#' head(as_acc(g))
#'
#' # Specify the columns to extract explicitly with a colset, e.g. to
#' # pull a single axis from the gulls data:
#' as_acc(g, colset = imu_colset(x = "acceleration_raw_x")) |>
#'   head()
#'
#' # Output is index-matched to the input move2, so the result can be
#' # easily attached:
#' g$a <- as_acc(g)
#'
#' # To instead drop missing bursts, set `drop = TRUE`:
#' as_acc(g, drop = TRUE)
#'
#' # If extracting IMU data from a data.frame, you must separately provide
#' # each record's timestamp and track ID
#' alb_df <- as.data.frame(alb)
#'
#' as_acc(
#'   alb_df,
#'   timestamp = alb_df$timestamp,
#'   track_id = alb_df$individual_local_identifier,
#'   drop = TRUE
#' )
as_acc <- function(x, ...) {
  UseMethod("as_acc")
}

#' @rdname as_acc
#' @export
as_acc.default <- function(x, ...) {
  vctrs::vec_cast(x, new_imu("acc"))
}

#' @rdname as_acc
#' @export
as_acc.move2 <- function(x,
                         colset = NULL,
                         min_freq = 0.5,
                         interval_tol = 1e-3,
                         merge_continuous = TRUE,
                         drop = FALSE,
                         ...) {
  check_move2_dots(...)
  rlang::check_dots_empty()

  as_imu(
    x,
    sensor = "acc",
    colset = colset,
    min_freq = min_freq,
    interval_tol = interval_tol,
    merge_continuous = merge_continuous,
    drop = drop,
    ...,
    call = rlang::current_env()
  )
}

#' @rdname as_acc
#' @export
as_acc.data.frame <- function(x,
                              timestamp,
                              track_id,
                              colset = NULL,
                              min_freq = 0.5,
                              interval_tol = 1e-3,
                              merge_continuous = TRUE,
                              drop = FALSE,
                              ...) {
  rlang::check_dots_empty()

  as_imu(
    x,
    sensor = "acc",
    colset = colset,
    min_freq = min_freq,
    interval_tol = interval_tol,
    merge_continuous = merge_continuous,
    drop = drop,
    timestamp = timestamp,
    track_id = track_id,
    ...,
    call = rlang::current_env()
  )
}
