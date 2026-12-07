# Split an IMU vector at regular intervals

Split the bursts in an IMU vector into bursts of a given time duration.
The result is a list of vectors of the same length as the input, with
the same class as `x`.

## Usage

``` r
split_imu(x, interval, flatten = FALSE)
```

## Arguments

- x:

  An IMU vector (`acc`, `mag`, or `gyro`)

- interval:

  Numeric or
  [units](https://r-quantities.github.io/units/reference/units.html)
  object defining the time intervals at which `x` will be split. If no
  units are provided, the interval is assumed to be in seconds.

- flatten:

  Logical indicating whether to combine the split pieces into a single
  vector. By default (`flatten = FALSE`), the output is a list of the
  same length as `x`, which retains index correspondence with the input.
  If `flatten = TRUE`, all split pieces are combined into a single
  vector.

## Value

If `flatten = FALSE`, a list of vectors of the same length as `x`, each
with the class of `x`.

If `flatten = TRUE`, a single vector of the same class as `x`.

## Details

Bursts with `NA` frequency will not be split, as a burst duration can't
be derived. In these cases, the burst is returned unchanged.

## Examples

``` r
a <- acc(
  list(cbind(X = 1:60, Y = 1:60), cbind(X = 101:140)),
  frequency = c(units::set_units(20, "Hz"), units::set_units(40, "Hz")),
  start = as.POSIXct(c(0, 10), origin = "1970-01-01", tz = "UTC")
)

x <- split_imu(a, units::set_units(1, "s"))
x
#> [[1]]
#> <acceleration[3]>
#> [1] (10.5 10.5) (30.5 30.5) (50.5 50.5)
#> # frequency: 20 [Hz]
#> 
#> [[2]]
#> <acceleration[1]>
#> [1] (120.5)
#> # frequency: 40 [Hz]
#> 

# By default, `split_imu()` returns a list of the same length as `x`, which
# is useful when data are stored in a data.frame (see below). To instead get
# a single vector of all the split pieces, use `flatten = TRUE`:
flat <- split_imu(a, units::set_units(1, "s"), flatten = TRUE)
flat
#> <acceleration[4]>
#> [1] (10.5 10.5) (30.5 30.5) (50.5 50.5) (120.5)    
#> # frequency: 20 [Hz] - 40 [Hz]

# Start times are updated to match the start of each split component
starts(flat)
#> [1] "1970-01-01 00:00:00 UTC" "1970-01-01 00:00:01 UTC"
#> [3] "1970-01-01 00:00:02 UTC" "1970-01-01 00:00:10 UTC"

# As the bursts immediately follow one another, they can be remerged:
m <- merge_imu(flat, drop = TRUE)
m
#> <acceleration[2]>
#> [1] (30.5 30.5) (120.5)    
#> # frequency: 20 [Hz] - 40 [Hz]

identical(m, a)
#> [1] TRUE

# In a data frame, split and unnest to give each piece its own row
library(dplyr)
#> 
#> Attaching package: ‘dplyr’
#> The following objects are masked from ‘package:stats’:
#> 
#>     filter, lag
#> The following objects are masked from ‘package:base’:
#> 
#>     intersect, setdiff, setequal, union
library(tidyr)

tbl <- tibble::tibble(id = c("a", "b"), burst = a)

tbl <- tbl |>
  mutate(burst = split_imu(burst, units::set_units(1, "s"))) |>
  unnest(burst) |>
  mutate(timestamp = starts(burst))

tbl
#> # A tibble: 4 × 3
#>   id          burst timestamp          
#>   <chr>       <acc> <dttm>             
#> 1 a     (10.5 10.5) 1970-01-01 00:00:00
#> 2 a     (30.5 30.5) 1970-01-01 00:00:01
#> 3 a     (50.5 50.5) 1970-01-01 00:00:02
#> 4 b         (120.5) 1970-01-01 00:00:10

# Use merge_imu() to recover original bursts
tbl |>
  mutate(burst = merge_imu(burst, ids = id, drop = FALSE))
#> # A tibble: 4 × 3
#>   id          burst timestamp          
#>   <chr>       <acc> <dttm>             
#> 1 a     (30.5 30.5) 1970-01-01 00:00:00
#> 2 a              NA 1970-01-01 00:00:01
#> 3 a              NA 1970-01-01 00:00:02
#> 4 b         (120.5) 1970-01-01 00:00:10
```
