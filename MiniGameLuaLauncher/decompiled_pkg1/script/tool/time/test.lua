function MyTest()
  local time_helper_v2 = TimerHelperV2.time_helper
  
  local time1 = os.time({
    year = 2021,
    month = 1,
    day = 31,
    hour = 0,
    min = 0,
    sec = 0
  })
  local time2 = os.time({
    year = 2022,
    month = 3,
    day = 31,
    hour = 23,
    min = 59,
    sec = 59
  })
  local time3 = os.time()
  local in_time_range_r = time_helper_v2.in_time_range_r(time1, time2, time3)
  print("start test in_time_range_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("time3:", time_helper_v2.unix_2_date_time_str(time3))
  print("in_time_range_r test res", "---------->", in_time_range_r)
  time1 = os.time({
    year = 2021,
    month = 1,
    day = 31,
    hour = 0,
    min = 0,
    sec = 0
  })
  time2 = os.time({
    year = 2022,
    month = 3,
    day = 24,
    hour = 0,
    min = 0,
    sec = 0
  })
  local diff_time_range_r = time_helper_v2.diff_time_range_r(time1, time3, time2)
  print("start test diff_time_range_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("time3:", time_helper_v2.unix_2_date_time_str(time3))
  print("diff_time_range_r test res", "---------->", diff_time_range_r)
  time1 = os.time({
    year = 2021,
    month = 1,
    day = 31,
    hour = 0,
    min = 0,
    sec = 0
  })
  time2 = os.time({
    year = 2022,
    month = 3,
    day = 24,
    hour = 0,
    min = 0,
    sec = 0
  })
  local same_hour_r = time_helper_v2.same_hour_r(time1, time2)
  print("start test same_hour_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("same_hour_r  test res", "---------->", same_hour_r)
  time1 = os.time({
    year = 2021,
    month = 1,
    day = 31,
    hour = 0,
    min = 0,
    sec = 0
  })
  time2 = os.time({
    year = 2022,
    month = 3,
    day = 24,
    hour = 0,
    min = 0,
    sec = 0
  })
  local same_day_r = time_helper_v2.same_day_r(time1, time2)
  print("start test same_day_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("same_day_r test res", "---------->", same_day_r)
  time1 = os.time({
    year = 2021,
    month = 12,
    day = 31,
    hour = 0,
    min = 0,
    sec = 0
  })
  time2 = os.time({
    year = 2022,
    month = 1,
    day = 1,
    hour = 0,
    min = 0,
    sec = 0
  })
  local same_week_r = time_helper_v2.same_week_r(time1, time2, true)
  print("start test same_week_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("same_week_r test res", "---------->", same_week_r)
  time1 = os.time({
    year = 2021,
    month = 12,
    day = 31,
    hour = 0,
    min = 0,
    sec = 0
  })
  time2 = os.time({
    year = 2022,
    month = 1,
    day = 1,
    hour = 0,
    min = 0,
    sec = 0
  })
  local same_month_r = time_helper_v2.same_month_r(time1, time2)
  print("start test same_month_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("same_month_r test res", "---------->", same_month_r)
  time1 = os.time({
    year = 2021,
    month = 12,
    day = 31,
    hour = 0,
    min = 0,
    sec = 0
  })
  time2 = os.time({
    year = 2022,
    month = 1,
    day = 1,
    hour = 0,
    min = 0,
    sec = 0
  })
  local same_year_r = time_helper_v2.same_year_r(time1, time2)
  print("start test same_year_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("same_year_r test res", "---------->", same_year_r)
  time1 = os.time({
    year = 2022,
    month = 1,
    day = 1,
    hour = 23,
    min = 59,
    sec = 59
  })
  time2 = os.time({
    year = 2022,
    month = 1,
    day = 1,
    hour = 0,
    min = 0,
    sec = 0
  })
  local diff_min_r = time_helper_v2.diff_min_r(time1, time2)
  print("start test diff_min_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("diff_min_r test res", "---------->", diff_min_r)
  time1 = os.time({
    year = 2022,
    month = 1,
    day = 1,
    hour = 23,
    min = 59,
    sec = 59
  })
  time2 = os.time({
    year = 2022,
    month = 1,
    day = 1,
    hour = 23,
    min = 0,
    sec = 0
  })
  local diff_hour_r = time_helper_v2.diff_hour_r(time1, time2)
  print("start test diff_hour_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("diff_hour_r test res", "---------->", diff_hour_r)
  time1 = os.time({
    year = 2022,
    month = 1,
    day = 1,
    hour = 23,
    min = 59,
    sec = 59
  })
  time2 = os.time({
    year = 2022,
    month = 1,
    day = 2,
    hour = 0,
    min = 0,
    sec = 0
  })
  local diff_day_r = time_helper_v2.diff_day_r(time1, time2)
  print("start test diff_day_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("diff_day_r test res", "---------->", diff_day_r)
  time1 = os.time(os.date("*t", os.time({
    year = 2022,
    month = 3,
    day = 6,
    hour = 23,
    min = 59,
    sec = 59
  })))
  time2 = os.time(os.date("*t", os.time({
    year = 2022,
    month = 3,
    day = 7,
    hour = 0,
    min = 0,
    sec = 0
  })))
  local diff_week_r = time_helper_v2.diff_week_r(time1, time2, false)
  print("start test diff_week_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("diff_week_r test res", "---------->", diff_week_r)
  time1 = os.time({
    year = 2020,
    month = 12,
    day = 31,
    hour = 23,
    min = 59,
    sec = 59
  })
  time2 = os.time({
    year = 2022,
    month = 1,
    day = 2,
    hour = 0,
    min = 0,
    sec = 0
  })
  local diff_month_r = time_helper_v2.diff_month_r(time1, time2)
  print("start test diff_month_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("diff_month_r test res", "---------->", diff_month_r)
  time1 = os.time({
    year = 2020,
    month = 1,
    day = 31,
    hour = 23,
    min = 59,
    sec = 59
  })
  time2 = os.time({
    year = 2017,
    month = 3,
    day = 7,
    hour = 0,
    min = 0,
    sec = 0
  })
  local diff_year_r = time_helper_v2.diff_year_r(time1, time2)
  print("start test diff_year_r")
  print("time1:", time_helper_v2.unix_2_date_time_str(time1))
  print("time2:", time_helper_v2.unix_2_date_time_str(time2))
  print("diff_year_r test res", "---------->", diff_year_r)
end
