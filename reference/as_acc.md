# Convert an object to an `acc` vector

Extract acceleration data from a `move2` or `data.frame` and convert to
an `acc` vector.

Data are extracted from the object's
[`active_acc_colsets()`](https://move2universe.github.io/move2imu/reference/active_colsets.md).

## Usage

``` r
as_acc(x, ...)

# Default S3 method
as_acc(x, ...)

# S3 method for class 'move2'
as_acc(
  x,
  colset = NULL,
  min_freq = 0.5,
  interval_tol = 0.001,
  merge_continuous = TRUE,
  drop = FALSE,
  ...
)

# S3 method for class 'data.frame'
as_acc(
  x,
  timestamp,
  track_id,
  colset = NULL,
  min_freq = 0.5,
  interval_tol = 0.001,
  merge_continuous = TRUE,
  drop = FALSE,
  ...
)
```

## Arguments

- x:

  A `move2` or `data.frame` containing acceleration data. A `move2` will
  typically be loaded from disk with
  [`move2::mt_read()`](https://bartk.gitlab.io/move2/reference/mt_read.html)
  or downloaded using
  [`move2::movebank_download_study()`](https://bartk.gitlab.io/move2/reference/movebank_download_study.html).

- ...:

  These dots are for future extensions and must be empty.

- colset:

  An `imu_colset` object or list of `imu_colset` objects specifying the
  columns of `x` that contain acceleration data. By default, constructs
  bursts for all column sets that are detected in `x` that also contain
  data (see
  [`active_acc_colsets()`](https://move2universe.github.io/move2imu/reference/active_colsets.md)).

  Several common colsets are listed under
  [`movebank_acc_colsets()`](https://move2universe.github.io/move2imu/reference/movebank_colsets.md).
  To specify a custom set of columns, use
  [`imu_colset()`](https://move2universe.github.io/move2imu/reference/imu_colset.md).

- min_freq:

  For expanded-format data, the minimum allowable burst frequency in the
  output. Any burst whose derived frequency falls below this value is
  instead split into individual (length-1) bursts. Increase this value
  to avoid producing slow-frequency bursts. By default, samples recorded
  at at least 0.5 Hz will be combined into bursts.

  Inputs with compatible
  [units](https://r-quantities.github.io/units/reference/units.html) are
  converted to Hz internally. If no units are specified, `min_freq` is
  assumed to be in Hz.

- interval_tol:

  Tolerance (in seconds) for noise in the intervals between recorded
  timestamps. When grouping expanded-format samples into bursts, two
  consecutive sample intervals belong to the same burst if they differ
  by at most `interval_tol`. When merging adjacent bursts (see
  `merge_continuous`), the next burst must start within `interval_tol`
  of the end of the previous one.

  The default of 0.001 accommodates timestamps recorded to the nearest
  millisecond. See details.

  Inputs with compatible
  [units](https://r-quantities.github.io/units/reference/units.html) are
  converted to seconds internally. If no units are specified,
  `interval_tol` is assumed to be in seconds.

- merge_continuous:

  Logical value indicating whether to merge adjacent bursts. Two
  adjacent bursts are merged if the end of the first burst coincides
  with the start of the second burst (within `interval_tol`) and they
  have the same sampling frequency. This is useful for processing
  continuous data that have been stored in chunks split at regular
  intervals (i.e. in compact-format data). See
  [`merge_imu()`](https://move2universe.github.io/move2imu/reference/merge_imu.md).

- drop:

  Logical indicating whether empty bursts should be dropped from the
  output. If `drop = FALSE`, then the length of the output will match
  the number of rows in the input data `x` and bursts will be stored at
  the index location corresponding to the start time of the burst.

- timestamp:

  When `x` is a `data.frame`, a vector of timestamps corresponding to
  the recording time of each row of `x`.

  Accepts `POSIXct`, `POSIXlt`, `Date`, or numeric values. `Date`
  objects are treated as being recorded at midnight, UTC. Numeric values
  are interpreted as the number of seconds since
  `1970-01-01 00:00:00 UTC`. Inputs are all converted to `POSIXct`.

- track_id:

  When `x` is a `data.frame`, a vector of IDs identifying the track (or
  other grouping variable) for each row in `x`. Bursts are never built
  across tracks, and adjacent bursts are only merged within a track.

  Provide `NULL` to indicate that all rows belong to the same track.

## Value

An object of class `acc` inheriting from class `imu`.

## Details

By default (`drop = FALSE`), the output vector will be the same length
as the input. This facilitates the use of an IMU burst vector as a
column in a data.frame. For expanded data formats, multiple rows of
input data will be represented in a single row in the output
(corresponding to the start timestamp of the burst).

### Input requirements

`as_*()` functions require that the input be sorted by track and
strictly increasing in time. Duplicate timestamps within a single track
must be resolved before calling `as_*()`. For `move2` inputs, see
[`move2::mt_is_track_id_cleaved()`](https://bartk.gitlab.io/move2/reference/assertions.html),
[`move2::mt_is_time_ordered()`](https://bartk.gitlab.io/move2/reference/assertions.html),
and
[`move2::mt_filter_unique()`](https://bartk.gitlab.io/move2/reference/mt_filter_unique.html)
for help diagnosing issues with data organization.

IMU data may be stored in **expanded** format (one sample per row, with
a column for each axis) or **compact** format (one burst per row, stored
as a space-delimited string alongside columns giving the burst's axes
and sampling frequency). See
[`imu_colset()`](https://move2universe.github.io/move2imu/reference/imu_colset.md)
for more details.

`as_*()` will throw an error if the IMU data can't be parsed. Common
causes include:

- An axis column (expanded format) or burst string (compact format)
  contains any non-numeric data values.

- The values in a compact-format burst string are separated by something
  other than single spaces.

- A compact-format burst has no recorded axes or incorrectly recorded
  axes (that is, not some combination of `"X"`, `"Y"` or `"Z"`).

- The number of values in a compact-format burst is not a multiple of
  the number of axes recorded for that burst.

- The compact-format frequency column contains invalid (e.g., negative)
  values for rows with burst data.

### Dealing with noise in recorded timestamps

For expanded-format data, `as_*()` groups samples into bursts by
comparing the intervals between consecutive samples. New bursts start
when the sampling interval changes. However, this can be complicated if
the timestamps contain noise. Noise can result from random errors in the
recorded timestamps, small glitches in the actual tag recording times,
or from loss of precision due to rounding.

`as_*()` functions allow for a small amount of noise when identifying
burst start and end times and when deciding if adjacent bursts can be
merged together. You can control this with the `interval_tol` argument,
which sets how much the intervals between timestamps may vary, in
seconds. See
[`vignette("timestamps", package = "move2imu")`](https://move2universe.github.io/move2imu/articles/timestamps.md)
for worked examples.

When grouping samples into bursts, two consecutive intervals belong to
the same burst if they differ by at most `interval_tol`. For instance,
for data recorded at 20 Hz (intervals of 50 ms) with
`interval_tol = 0.001` (1 ms), an interval of 50 ms can be followed by
one of 49-51 ms without starting a new burst.

Similarly, when merging adjacent bursts, the end of the first burst must
also be within `interval_tol` of the start of the second burst. Use
[`burst_intervals()`](https://move2universe.github.io/move2imu/reference/imu-properties.md)
to see the gap times between adjacent bursts. Adjacent bursts are only
merged if they also have the same sampling frequency.

#### Guidelines

In general, `interval_tol` should be set at least to the precision of
your timestamps to correctly absorb artifacts that result from timestamp
rounding. For instance, for data reported at the millisecond level,
`interval_tol` should be set to `0.001`. If your data contain additional
timestamp jitter (see below), then raise the `interval_tol` further to
account for it.

Sometimes individual timestamps come earlier or later than expected.
This perturbs both the preceding and the subsequent timestamps. For
instance, at 20 Hz (intervals of 50 ms), a sample recorded 2 ms late
gives adjacent intervals of 52 ms and 48 ms. To avoid splitting a burst
at this timestamp, the provided `interval_tol` must cover the difference
between the two (i.e. `0.004`). Note that this is twice the actual error
in the timestamp itself. When `interval_tol` is too low, the burst is
split at the late timestamp, often leaving that sample in a
single-sample "burst" of its own.

You can explore the distribution of sampling intervals in your data with
`table(diff(timestamp))`, where `timestamp` is the vector of timestamps
in your data.

Note that a high `interval_tol` can risk combining signals from
different frequencies. For instance, at 50 Hz (20 ms intervals),
`interval_tol = 0.005` would allow signals recorded between 40 Hz (25 ms
intervals) and 66.7 Hz (15 ms intervals) to be combined. This blending
becomes worse at higher frequencies. Keep `interval_tol` below the
difference in sampling interval implied by any frequencies that you need
to keep apart.

#### Timestamp drift

Samples that gradually drift in time can have intervals that change by
less than `interval_tol` from one to the next, so they are grouped into
a single burst. Each burst assumes that its samples are evenly spaced,
so recovering the timestamps from such a burst will show a difference
between the original timestamps and the burst-derived sample timestamps.
You can check whether drift may be present in your data by looking for
discrepancies between the burst-derived samples obtained with
[`imu_samples()`](https://move2universe.github.io/move2imu/reference/imu_samples.md)
and the original input timestamps.

True clock drift (i.e., drift between the tag's reported time and the
actual time) can't be accounted for during parsing, as there is no
signature of the drift in the timestamps themselves.

#### Single-sample bursts

A sample that can't be grouped with a neighbouring sample is returned on
its own, with `NA` frequency. These samples cannot later be merged with
[`merge_imu()`](https://move2universe.github.io/move2imu/reference/merge_imu.md).
If they should belong to a burst, increase `interval_tol`. Samples in
runs whose frequency falls below `min_freq` (0.5 Hz by default) are also
returned individually. If you expect slower bursts, lower `min_freq`.

## See also

[`movebank_acc_colsets()`](https://move2universe.github.io/move2imu/reference/movebank_colsets.md)
for supported acceleration column sets in Movebank.

## Examples

``` r
# Acceleration samples stored one per row. For a `data.frame`, the timestamp
# and track ID of each row are supplied separately.
d <- data.frame(
  acceleration_x = c(1, 2, 3, 4),
  acceleration_y = c(5, 6, 7, 8),
  acceleration_z = c(9, 10, 11, 12),
  timestamp = as.POSIXct("2024-01-01", tz = "UTC") + seq(0, 0.3, by = 0.1),
  id = "tag_1"
)

# The samples become one 10 Hz burst, placed at the row where it starts
as_acc(d, timestamp = d$timestamp, track_id = d$id)
#> <acceleration[4]>
#> [1] (2.5 6.5 10.5) <NA>           <NA>           <NA>          
#> # frequency: 10 [Hz]

# Pass `track_id = NULL` when every row belongs to the same track
as_acc(d, timestamp = d$timestamp, track_id = NULL)
#> <acceleration[4]>
#> [1] (2.5 6.5 10.5) <NA>           <NA>           <NA>          
#> # frequency: 10 [Hz]

# Example move2 compact-format data: acc bursts stored in strings in individual rows
alb <- albatrosses()

# move2 objects provide timestamp and track ID metadata automatically.
as_acc(alb)
#> <acceleration[54]>
#>  [1] <NA>              (1824.17 1913.83) (1904.3 1926.5)   (1823.27 1913.42)
#>  [5] (1826.7 1915.7)   (1719.07 1908.8)  <NA>              (1943.47 2028.05)
#>  [9] (1927.98 2013.72) (1926.7 2008.82)  (1940.97 2023.93) (1940.02 2021.87)
#> [13] (1969.07 2044.2)  <NA>              (1962.88 2033.35) (2062.08 2023.48)
#> [17] (2090.73 2025.83) (2083.92 2051.48) (1887.58 1927.13) <NA>             
#> [21] (1846.38 1948.13) (1881.15 1938.03) (1841.58 2093.23) (1778.92 2129.55)
#> [25] (1812.17 1952.13) <NA>              (1790.4 1927.4)   (1811.85 1923.43)
#> [29] (1804.47 1935.05) (1811.45 1937.57) (2012.53 2227.17) <NA>             
#> [33] (1970.52 2238.62) (2130.75 2082.43) (1997.18 2074.33) (2049.4 2060.38) 
#> [37] (1975.93 1868.22) <NA>              (1920.02 2128.58) (1879.35 1920.62)
#> [41] (1927.5 1941.72)  (1949.27 1962.57) (1936.87 1918.93) <NA>             
#> [45] (1672.52 1865.77) (1942.15 1922.33) (2072.85 1952.1)  (1617.97 1944.63)
#> [49] (1845.87 1921.13) <NA>              (1838.77 1929.6)  (1843.57 1929.52)
#> [53] (1852.25 1929.65) (1829.97 1932.28)
#> # frequency: 5 [Hz]

# Expanded-format data: bursts are constructed from samples stored across rows
g <- gulls()

head(as_acc(g))
#> <acceleration[6]>
#> [1] <NA>                    (-97.75 323.55 1963.95) <NA>                   
#> [4] <NA>                    <NA>                    <NA>                   
#> # frequency: 20 [Hz]

# Specify the columns to extract explicitly with a colset, e.g. to
# pull a single axis from the gulls data:
as_acc(g, colset = imu_colset(x = "acceleration_raw_x")) |>
  head()
#> <acceleration[6]>
#> [1] <NA>     (-97.75) <NA>     <NA>     <NA>     <NA>    
#> # frequency: 20 [Hz]

# Output is index-matched to the input move2, so the result can be
# easily attached:
g$a <- as_acc(g)

# To instead drop missing bursts, set `drop = TRUE`:
as_acc(g, drop = TRUE)
#> <acceleration[59]>
#>  [1] (-97.75 323.55 1963.95)  (-95 267.65 1914.25)     (7.1 301.85 1990.9)     
#>  [4] (77.65 372.95 1824.75)   (46.9 349.8 1989)        (-29.15 251.05 2046.6)  
#>  [7] (119.8 229.3 2016.6)     (142 214.65 2010.2)      (11.45 270.5 2002.95)   
#> [10] (0.4 162.35 1993)        (-12.1 139.65 1962.35)   (336 403.35 1916.3)     
#> [13] (-168.85 571.75 1854.15) (-280.5 543.2 1928.8)    (-186.1 570.55 1866.95) 
#> [16] (-113.85 541.65 1900.4)  (-221.35 564 1924.8)     (-202 515.6 1754.85)    
#> [19] (-191.1 498.15 1806.95)  (710.15 266.85 1854.85)  (-123.35 586.2 1935.45) 
#> [22] (-211.1 569.7 1885.2)    (-168.95 529.8 1907.7)   (511.8 268.9 1912.55)   
#> [25] (328.2 277.55 1982.5)    (-169.35 549.45 1857.1)  (-157.7 577.95 1910.3)  
#> [28] (353 374.6 2069.4)       (-77.75 526.6 2053.4)    (-213.55 510.35 1899.85)
#> [31] (548.8 370.9 1784.35)    (102.95 258.4 2014.15)   (-167.15 674.7 1961.2)  
#> [34] (160.3 311.8 2062.7)     (75.7 318.6 1945.35)     (64.65 295.65 1895.85)  
#> [37] (180.35 249.8 1932)      (-96.05 404.35 1908.9)   (376.3 149.5 1997.5)    
#> [40] (-26.5 580.45 1975.45)   (300.3 367.2 1938.7)     (145.15 261.4 1834.15)  
#> [43] (-303.65 644.45 1884.4)  (127.3 319.6 2049)       (126.15 426.2 1936.1)   
#> [46] (232.95 319.1 1879.4)    (101.5 287.65 1947.15)   (187.05 328.45 2010.8)  
#> [49] (125.6 258.8 2052.9)     (412.05 303.05 1866.4)   (219.25 281.75 1997.2)  
#> [52] (104.1 219.75 1918.6)    (67.7 163.4 1911.65)     (65.9 221.15 1943.15)   
#> [55] (81.7 310.9 1975.45)     (69.6 258.85 1897.65)    (147.1 407.4 2043.85)   
#> [58] (67 294.4 1886.05)       (19.1 378.15 1886.05)   
#> # frequency: 20 [Hz]

# If extracting IMU data from a data.frame, you must separately provide
# each record's timestamp and track ID
alb_df <- as.data.frame(alb)

as_acc(
  alb_df,
  timestamp = alb_df$timestamp,
  track_id = alb_df$individual_local_identifier,
  drop = TRUE
)
#> <acceleration[45]>
#>  [1] (1824.17 1913.83) (1904.3 1926.5)   (1823.27 1913.42) (1826.7 1915.7)  
#>  [5] (1719.07 1908.8)  (1943.47 2028.05) (1927.98 2013.72) (1926.7 2008.82) 
#>  [9] (1940.97 2023.93) (1940.02 2021.87) (1969.07 2044.2)  (1962.88 2033.35)
#> [13] (2062.08 2023.48) (2090.73 2025.83) (2083.92 2051.48) (1887.58 1927.13)
#> [17] (1846.38 1948.13) (1881.15 1938.03) (1841.58 2093.23) (1778.92 2129.55)
#> [21] (1812.17 1952.13) (1790.4 1927.4)   (1811.85 1923.43) (1804.47 1935.05)
#> [25] (1811.45 1937.57) (2012.53 2227.17) (1970.52 2238.62) (2130.75 2082.43)
#> [29] (1997.18 2074.33) (2049.4 2060.38)  (1975.93 1868.22) (1920.02 2128.58)
#> [33] (1879.35 1920.62) (1927.5 1941.72)  (1949.27 1962.57) (1936.87 1918.93)
#> [37] (1672.52 1865.77) (1942.15 1922.33) (2072.85 1952.1)  (1617.97 1944.63)
#> [41] (1845.87 1921.13) (1838.77 1929.6)  (1843.57 1929.52) (1852.25 1929.65)
#> [45] (1829.97 1932.28)
#> # frequency: 5 [Hz]
```
