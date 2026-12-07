options("keyring_backend" = "env")

move2::movebank_store_credentials(
  Sys.getenv("MOVEBANK_USERNAME"),
  Sys.getenv("MOVEBANK_PASSWORD")
)

# Galapagos Albatrosses
d1 <- as.Date("2008-07-27")

alb <- move2::movebank_download_study(
  2911040,
  sensor_type_id = c("gps", "acceleration"),
  timestamp_start = as.POSIXct(d1),
  timestamp_end = as.POSIXct(d1) + 3600
)

alb <- alb[order(move2::mt_track_id(alb), move2::mt_time(alb)), ]

saveRDS(alb, "inst/extdata/albatrosses.rds")
