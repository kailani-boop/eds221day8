library(tidyverse)


# Creating dates and times -----------------------------------------------

# the order of the letters in the function name describes the order
# of the components in the date string
ymd("2017-01-31")
mdy("January 31st, 2017")
dmy("31-Jan-2017")

# type and class of a date
my_date <- dmy("31-Jan-2017")
typeof(my_date)
class(my_date)

unclass(my_date) # 17197 --> num of days since 1970
unclass(dmy("31-Jan-1900")) # -25537
# under the hood, *dates* are doubles. days since 1970-01-01

# Datetimes --------------------------------------------------------------

ymd_hms("2017-01-31 20:11:59")
mdy_hm("01/31/2017 08:01")
# lubridate functions will do their best to infer the date format for you
ymd_hms("2017_1_31 20^11^59") # still works
ymd_hms("2017_Janu_31 20^11^59") # doesn't work

# datetimes under the hood are doubles, the number of *seconds* since 1/1/1970
my_datetime <- mdy_hm("01/31/2017 08:01")
class(my_datetime) # "POSIXct" "POSIXt"
unclass(my_datetime) # 1485849660 seconds since date

# because dates and times are just numbers, it's easy to add to them
my_datetime
my_datetime + 1
my_datetime + 60 * 60 * 24

# this can get funky, so instead use eg. days()
my_datetime + days(3)


# Getting components -----------------------------------------------------

# functions like year(), month(), hour(), minute() all extract components
# do a plural for adding an amount of time
year(my_datetime)
month(my_datetime)

month(my_datetime, label = TRUE)

wday(my_datetime)
wday(my_datetime, label = TRUE)


# Datetimes in data frames -----------------------------------------------

library(nycflights13)
glimpse(flights)

flights |>
  mutate(
    # make_datetime() assembles dates and times from components
    departure = make_datetime(year, month, day, hour, minute),
    # extract the day of week component from the departure
    dep_wday = wday(departure, label = TRUE) # without label it's an integer. with it's <ord>
  ) |>
  select(departure, dep_wday)
