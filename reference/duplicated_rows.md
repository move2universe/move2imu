# Identify data rows with multiple sources of IMU data

Return a logical vector flagging rows of a `move2` or `data.frame` where
more than one column set for a given sensor contains data. Functions
that extract IMU data will error if a single row contains multiple
sources of IMU data for the same sensor.

To resolve duplicated rows, pass a specific set of IMU columns to the
`colset` argument of `as_*()` or remove the duplicated data.

- `duplicated_acc_rows()`: Checks acceleration column sets used by
  [`as_acc()`](https://move2universe.github.io/move2imu/reference/as_acc.md).

- `duplicated_mag_rows()`: Checks magnetometer column sets used by
  [`as_mag()`](https://move2universe.github.io/move2imu/reference/as_mag.md).

- `duplicated_gyro_rows()`: Checks gyroscope column sets used by
  [`as_gyro()`](https://move2universe.github.io/move2imu/reference/as_gyro.md).

## Usage

``` r
duplicated_acc_rows(x, colsets = NULL)

duplicated_mag_rows(x, colsets = NULL)

duplicated_gyro_rows(x, colsets = NULL)
```

## Arguments

- x:

  A `move2` or `data.frame`.

- colsets:

  A list of `imu_colset` objects to check for overlap. Defaults to the
  column sets detected by the corresponding `active_*_colsets()`.

## Value

A logical vector of length `nrow(x)` with `TRUE` values indicating rows
that contain multiple sources of IMU data across the indicated column
sets.

## See also

[`active_acc_colsets()`](https://move2universe.github.io/move2imu/reference/active_colsets.md),
[`active_mag_colsets()`](https://move2universe.github.io/move2imu/reference/active_colsets.md),
[`active_gyro_colsets()`](https://move2universe.github.io/move2imu/reference/active_colsets.md)
to identify available column sets in a tabular data source.

[`as_acc()`](https://move2universe.github.io/move2imu/reference/as_acc.md),
[`as_mag()`](https://move2universe.github.io/move2imu/reference/as_mag.md),
[`as_gyro()`](https://move2universe.github.io/move2imu/reference/as_gyro.md)
to extract IMU data from a tabular data source.

## Examples

``` r
# Data frame with overlapping acceleration records in two different colsets
d <- data.frame(
  timestamp = as.POSIXct("2024-01-01", tz = "UTC") + c(0, 0.1, 0.2),
  acceleration_raw_x = c(1, NA, 1),
  acceleration_raw_y = c(2, NA, 2),
  acceleration_raw_z = c(3, NA, 3),
  eobs_accelerations_raw = c(NA, "1 2 3", "1 2 3"),
  eobs_acceleration_axes = c(NA, "XYZ", "XYZ"),
  eobs_acceleration_sampling_frequency_per_axis = c(NA, 10, 10)
)

active_cols <- active_acc_colsets(d)
active_cols
#> $eobs
#> <imu_colset> [
#>   bursts = "eobs_accelerations_raw",
#>   axes = "eobs_acceleration_axes",
#>   frequency = "eobs_acceleration_sampling_frequency_per_axis"
#> ]
#> 
#> $raw_xyz
#> <imu_colset> [
#>   X = "acceleration_raw_x",
#>   Y = "acceleration_raw_y",
#>   Z = "acceleration_raw_z"
#> ]
#> 

duplicated_acc_rows(d)
#> [1] FALSE FALSE  TRUE

# `as_acc()` fails if duplicates exist
try(as_acc(d, timestamp = d$timestamp, track_id = NULL))
#> Warning: Detected multiple valid acc column sets.
#> Error in as_acc(d, timestamp = d$timestamp, track_id = NULL) : 
#>   `x` contains 1 row with multiple sources of acc data.
#> ℹ Use `duplicated_acc_rows()` (`?move2imu::duplicated_acc_rows()`) to identify
#>   duplications.

# Extract from one colset to avoid conflicts
as_acc(
  d,
  colset = active_cols$raw_xyz,
  timestamp = d$timestamp,
  track_id = NULL
)
#> <acceleration[3]>
#> [1] (1 2 3) <NA>    <NA>   
#> # frequency: 5 [Hz]
```
