# move2imu example datasets

Two example datasets containing acceleration bursts from animal tracking
studies, used throughout move2imu examples and tests. These data are
publicly available and downloaded from
[Movebank](https://www.movebank.org/cms/movebank-main).

See the [Movebank Attribute
Dictionary](https://www.movebank.org/cms/movebank-content/movebank-attribute-dictionary)
for details on data attributes.

### Galapagos albatrosses

GPS and acceleration data for Galapagos albatrosses from Movebank study
2911040. Waved albatrosses were tracked during breeding and non-breeding
periods between 2008 and 2010. Acceleration data are provided in burst
format from e-obs tags.

*Format:* A `move2` with 9 tracks and 54 features lasting from
2008-07-27 00:00:00 UTC to 2008-07-27 01:00:00 UTC.

*Source:*
<https://www.movebank.org/cms/webapp?gwt_fragment=page=studies,path=study2911040>

### Lesser black-backed gulls

GPS and acceleration data for lesser black-backed gulls (*Larus fuscus*,
Laridae) breeding at the southern North Sea coast in Belgium and the
Netherlands. Published by the Research Institute for Nature and Forest
(INBO). Data collected by the [LifeWatch](https://lifewatch.be/birds)
GPS tracking network for large birds for the project/study
LBBG_ZEEBRUGGE. Acceleration data are provided in expanded format from
trackers developed by the University of Amsterdam Bird Tracking System
([UvA-BiTS](https://www.uva-bits.nl/)).

Only individual 5508292 is included.

*Format:* A `move2` with 1 track and 1239 features lasting from
2021-03-03 00:57:06 UTC to 2021-03-03 23:44:55 UTC.

*Source:*
<https://www.movebank.org/cms/webapp?gwt_fragment=page=studies,path=study985143423>

## Usage

``` r
albatrosses()

gulls()
```

## Value

`move2` object with GPS and acceleration data columns

## Examples

``` r
albatrosses()
#> A <move2> with `track_id_column` "individual_local_identifier" and
#> `time_column` "timestamp"
#> Containing 9 tracks lasting on average 59.3 mins in a
#> Simple feature collection with 54 features and 21 fields (with 45 geometries empty)
#> Geometry type: POINT
#> Dimension:     XY
#> Bounding box:  xmin: -89.67882 ymin: -9.06721 xmax: -78.67636 ymax: -1.025846
#> Geodetic CRS:  WGS 84
#> # A tibble: 54 × 22
#>    sensor_type_id individual_local_identifier eobs_battery_voltage
#>  *        <int64> <fct>                                       [mV]
#>  1            653 4266-84831108                               3759
#>  2        2365683 4266-84831108                                 NA
#>  3        2365683 4266-84831108                                 NA
#>  4        2365683 4266-84831108                                 NA
#>  5        2365683 4266-84831108                                 NA
#>  6        2365683 4266-84831108                                 NA
#>  7            653 4261-2228                                   3720
#>  8        2365683 4261-2228                                     NA
#>  9        2365683 4261-2228                                     NA
#> 10        2365683 4261-2228                                     NA
#> # ℹ 44 more rows
#> # ℹ 19 more variables: eobs_fix_battery_voltage [mV],
#> #   eobs_horizontal_accuracy_estimate [m], eobs_key_bin_checksum <int64>,
#> #   eobs_speed_accuracy_estimate [m/s], eobs_start_timestamp <dttm>,
#> #   eobs_status <ord>, eobs_temperature [°C], eobs_type_of_fix <fct>,
#> #   eobs_used_time_to_get_fix [s], ground_speed [m/s], heading [°],
#> #   height_above_ellipsoid [m], timestamp <dttm>, visible <lgl>, …
#> Track features:
#> # A tibble: 9 × 52
#>   deployment_id  tag_id individual_id animal_life_stage attachment_type
#>         <int64> <int64>       <int64> <fct>             <fct>          
#> 1       9472222 2911134       2911065 adult             tape           
#> 2       9472220 2911111       2911067 adult             tape           
#> 3       9472218 2911109       2911060 adult             tape           
#> 4       9472214 2911130       2911066 adult             tape           
#> 5       9472208 2911108       2911074 adult             tape           
#> 6       2911178 2911132       2911094 adult             tape           
#> 7       2911168 2911129       2911093 adult             tape           
#> 8       2911167 2911127       2911092 adult             tape           
#> 9       2911150 2911126       2911091 adult             tape           
#> # ℹ 47 more variables: deployment_comments <chr>, deploy_on_timestamp <dttm>,
#> #   duty_cycle <chr>, deployment_local_identifier <fct>,
#> #   manipulation_type <fct>, study_site <chr>, tag_readout_method <fct>,
#> #   sensor_type_ids <chr>, capture_location <POINT [°]>,
#> #   deploy_on_location <POINT [°]>, deploy_off_location <POINT [°]>,
#> #   individual_comments <chr>, individual_local_identifier <fct>,
#> #   taxon_canonical_name <fct>, individual_number_of_deployments <int>, …

gulls()
#> A <move2> with `track_id_column` "individual_local_identifier" and
#> `time_column` "timestamp"
#> Containing 1 track lasting 22.8 hours in a
#> Simple feature collection with 1239 features and 24 fields (with 1180 geometries empty)
#> Geometry type: POINT
#> Dimension:     XY
#> Bounding box:  xmin: -3.123133 ymin: 43.42745 xmax: -1.493399 ymax: 45.34697
#> Geodetic CRS:  WGS 84
#> # A tibble: 1,239 × 25
#>    sensor_type_id individual_local_identifier barometric_pressure
#>  *        <int64> <fct>                                    [mbar]
#>  1            653 5508292                                      NA
#>  2        2365683 5508292                                      NA
#>  3        2365683 5508292                                      NA
#>  4        2365683 5508292                                      NA
#>  5        2365683 5508292                                      NA
#>  6        2365683 5508292                                      NA
#>  7        2365683 5508292                                      NA
#>  8        2365683 5508292                                      NA
#>  9        2365683 5508292                                      NA
#> 10        2365683 5508292                                      NA
#> # ℹ 1,229 more rows
#> # ℹ 22 more variables: external_temperature [°C], gps_dop [1],
#> #   gps_satellite_count [count], gps_time_to_fix [s], ground_speed [m/s],
#> #   heading [°], height_above_msl [m], import_marked_outlier <lgl>,
#> #   location_error_numerical [m], manually_marked_outlier <lgl>,
#> #   timestamp <dttm>, vertical_error_numerical [m], event_id <int64>,
#> #   visible <lgl>, acceleration_raw_x <dbl>, acceleration_raw_y <dbl>, …
#> Track features:
#> # A tibble: 1 × 61
#>   deployment_id    tag_id individual_id alt_project_id animal_life_stage
#>         <int64>   <int64>       <int64> <fct>          <fct>            
#> 1    1790632519 985147368     985147052 LBBG_ZEEBRUGGE adult            
#> # ℹ 56 more variables: animal_mass [g], attachment_type <fct>,
#> #   deployment_comments <chr>, deploy_off_timestamp <dttm>,
#> #   deploy_on_timestamp <dttm>, deployment_end_type <fct>,
#> #   deployment_local_identifier <fct>, location_accuracy_comments <chr>,
#> #   manipulation_type <fct>, study_site <chr>, tag_firmware <fct>,
#> #   tag_readout_method <fct>, sensor_type_ids <chr>,
#> #   capture_location <POINT [°]>, deploy_on_location <POINT [°]>, …
```
