# Changelog

## move2imu (development version)

## move2imu 0.1.0

Initial release, including:

- `acc`, `mag`, and `gyro` vector classes, which store IMU burst
  matrices alongside their sampling frequency and start time metadata.
- Getters and setters for these classes
  ([`bursts()`](https://move2universe.github.io/move2imu/reference/imu-fields.md),
  [`freqs()`](https://move2universe.github.io/move2imu/reference/imu-fields.md),
  [`starts()`](https://move2universe.github.io/move2imu/reference/imu-fields.md)).
- [`as_acc()`](https://move2universe.github.io/move2imu/reference/as_acc.md),
  [`as_mag()`](https://move2universe.github.io/move2imu/reference/as_mag.md),
  and
  [`as_gyro()`](https://move2universe.github.io/move2imu/reference/as_gyro.md)
  extractors to convert IMU data in tabular format (including `move2`
  objects) to `acc`, `mag`, and `gyro` objects.
- Functions to identify and specify data structure in tabular objects
  (e.g.,
  [`active_acc_colsets()`](https://move2universe.github.io/move2imu/reference/active_colsets.md),
  [`imu_colset()`](https://move2universe.github.io/move2imu/reference/imu_colset.md),
  [`acc_sample_rows()`](https://move2universe.github.io/move2imu/reference/sample_rows.md)).
- Exploratory data analysis tools for understanding properties of
  extracted IMU data (e.g.,
  [`n_samples()`](https://move2universe.github.io/move2imu/reference/imu-properties.md),
  [`burst_intervals()`](https://move2universe.github.io/move2imu/reference/imu-properties.md),
  [`burst_dur()`](https://move2universe.github.io/move2imu/reference/imu-properties.md)).
- Plotting functions to visualize burst traces
  ([`plot_imu_trace()`](https://move2universe.github.io/move2imu/reference/plot_imu_trace.md))
  and sampling schedules
  ([`plot_sampling_effort()`](https://move2universe.github.io/move2imu/reference/plot_sampling_effort.md)).
- [`split_imu()`](https://move2universe.github.io/move2imu/reference/split_imu.md)
  and
  [`merge_imu()`](https://move2universe.github.io/move2imu/reference/merge_imu.md)
  for manipulating burst properties.
- [`imu_samples()`](https://move2universe.github.io/move2imu/reference/imu_samples.md)
  to convert `acc`, `mag`, or `gyro` objects to a tabular format with
  one sample per row.
- General units handling with
  [`set_imu_units()`](https://move2universe.github.io/move2imu/reference/set_imu_units.md).
- Basic conversion of raw acceleration values to physical units using
  [`acc_calibration()`](https://move2universe.github.io/move2imu/reference/acc_calibration.md)
  and
  [`transform_imu()`](https://move2universe.github.io/move2imu/reference/transform_imu.md).
- [`vedba()`](https://move2universe.github.io/move2imu/reference/dba.md),
  [`odba()`](https://move2universe.github.io/move2imu/reference/dba.md),
  [`static_acc()`](https://move2universe.github.io/move2imu/reference/static_acc.md),
  and
  [`dynamic_acc()`](https://move2universe.github.io/move2imu/reference/static_acc.md),
  helpers to decompose acceleration and compute dynamic body
  acceleration metrics.
