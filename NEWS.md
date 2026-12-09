# move2imu (development version)

# move2imu 0.1.0

Initial release, including:

- `acc`, `mag`, and `gyro` vector classes, which store IMU burst matrices
  alongside their sampling frequency and start time metadata.
- Getters and setters for these classes (`bursts()`, `freqs()`, `starts()`).
- `as_acc()`, `as_mag()`, and `as_gyro()` extractors to convert IMU data in
  tabular format (including `move2` objects) to `acc`, `mag`, and `gyro`
  objects.
- Functions to identify and specify data structure in tabular objects
  (e.g., `active_acc_colsets()`, `imu_colset()`, `acc_sample_rows()`).
- Exploratory data analysis tools for understanding properties of extracted
  IMU data (e.g., `n_samples()`, `burst_intervals()`, `burst_dur()`).
- Plotting functions to visualize burst traces (`plot_imu_trace()`) and
  sampling schedules (`plot_sampling_effort()`).
- `split_imu()` and `merge_imu()` for manipulating burst properties.
- `imu_samples()` to convert `acc`, `mag`, or `gyro` objects to a tabular
  format with one sample per row.
- General units handling with `set_imu_units()`.
- Basic conversion of raw acceleration values to physical units using
  `acc_calibration()` and `transform_imu()`.
- `vedba()`, `odba()`, `static_acc()`, and `dynamic_acc()`, helpers to
  decompose acceleration and compute dynamic body acceleration metrics.
