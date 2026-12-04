return {
  policyAgeControl = {
    city = "Shenzhen,Beijing",
    age_control = {
      {
        pay = {amount = 0, once = 0},
        holidayList = {
          "2019-11-30 00:00:00 - 2019-12-01 00:00:00"
        },
        inhibitLogin = {min = 8, max = 22},
        age = {min = 0, max = 7},
        onlineTimeLimit = {holiday = 3, work = 1.5}
      },
      {
        pay = {amount = 200, once = 50},
        holidayList = {
          "2019-11-30 00:00:00 - 2019-12-01 00:00:00"
        },
        inhibitLogin = {min = 8, max = 22},
        age = {min = 8, max = 15},
        onlineTimeLimit = {holiday = 3, work = 1.5}
      },
      {
        pay = {amount = 400, once = 100},
        holidayList = {
          "2019-11-30 00:00:00 - 2019-12-01 00:00:00"
        },
        inhibitLogin = {min = 8, max = 22},
        age = {min = 16, max = 17},
        onlineTimeLimit = {holiday = 3, work = 1.5}
      }
    }
  },
  policyAgeControlurl = {
    test_url = "http://120.24.64.132:8087/miniw/profile?time=1622082207&uin=1166200&auth=9b84b4c51686eef8a8a6b9740cc7ece5&act=getAgeControl",
    url = "http://shequ.mini1.cn:8087/miniw/profile?time=1622082207&uin=1166200&auth=9b84b4c51686eef8a8a6b9740cc7ece5&act=getAgeControl",
    displace = 10
  }
}
