local ChatConfig = {}
_G.g_ChatConfig = ChatConfig
ChatConfig.emojis = {
  [1] = {
    sTitle = "\231\134\138\229\173\169\229\173\144",
    bVip = false,
    huiresXml = "ui/mobile/texture2/emoticon.xml",
    {code = "#A106", icon = "qinqin.png"},
    {
      code = "#A101",
      icon = "xieyanxiao.png"
    },
    {code = "#A104", icon = "xianqi.png"},
    {code = "#A102", icon = "baimu.png"},
    {
      code = "#A103",
      icon = "shengqi.png"
    },
    {code = "#A105", icon = "daku.png"},
    {code = "#A107", icon = "xihuan.png"},
    {
      code = "#A108",
      icon = "wabikong.png"
    },
    {
      code = "#A109",
      icon = "dianzan.png"
    },
    {code = "#A110", icon = "haixiu.png"},
    {code = "#A111", icon = "liulei.png"},
    {code = "#A112", icon = "keai.png"},
    {
      code = "#A113",
      icon = "shouqibao.png"
    },
    {code = "#A114", icon = "kun.png"},
    {code = "#A115", icon = "jingya.png"},
    {code = "#A116", icon = "yun.png"},
    {
      code = "#A117",
      icon = "shaojiao.png"
    },
    {code = "#A118", icon = "bye.png"}
  },
  [2] = {
    sTitle = "\232\138\177\229\176\143\230\165\188",
    bVip = true,
    huiresXml = "ui/mobile/texture2/emoticon.xml",
    {
      code = "#A306",
      vipEnable = true,
      icon = "hua_qinqin.png"
    },
    {
      code = "#A301",
      vipEnable = true,
      icon = "hua_xieyanxiao.png"
    },
    {
      code = "#A304",
      vipEnable = true,
      icon = "hua_xianqi.png"
    },
    {
      code = "#A302",
      vipEnable = true,
      icon = "hua_baimu.png"
    },
    {
      code = "#A303",
      vipEnable = true,
      icon = "hua_shengqi.png"
    },
    {
      code = "#A305",
      vipEnable = true,
      icon = "hua_daku.png"
    },
    {
      code = "#A307",
      vipEnable = true,
      icon = "hua_xihuan.png"
    },
    {
      code = "#A308",
      vipEnable = true,
      icon = "hua_wabikong.png"
    },
    {
      code = "#A309",
      vipEnable = true,
      icon = "hua_dianzan.png"
    },
    {
      code = "#A310",
      vipEnable = true,
      icon = "hua_haixiu.png"
    },
    {
      code = "#A311",
      vipEnable = true,
      icon = "hua_liulei.png"
    },
    {
      code = "#A312",
      vipEnable = true,
      icon = "hua_keai.png"
    },
    {
      code = "#A313",
      vipEnable = true,
      icon = "hua_shouqibao.png"
    },
    {
      code = "#A314",
      vipEnable = true,
      icon = "hua_kun.png"
    },
    {
      code = "#A315",
      vipEnable = true,
      icon = "hua_jingya.png"
    },
    {
      code = "#A316",
      vipEnable = true,
      icon = "hua_yun.png"
    },
    {
      code = "#A317",
      vipEnable = true,
      icon = "hua_shaojiao.png"
    },
    {
      code = "#A318",
      vipEnable = true,
      icon = "hua_bye.png"
    }
  },
  [3] = {
    sTitle = "\229\138\168\230\128\129\232\161\168\230\131\133",
    bVip = false,
    huiresXml = "ui/mobile/texture2/emoticon.xml",
    parsKey = "&IM&F&C",
    prefix = "@IMFC&",
    {
      code = "@IMFC&1",
      autoSend = true,
      row_col = {1, 6},
      mod = 6,
      icon = "1_1.png"
    },
    {
      code = "@IMFC&2",
      autoSend = true,
      row_col = {1, 3},
      mod = 3,
      icon = "2_0.png"
    }
  }
}
ChatConfig.EVENT = {
  CHAT_MODULE_ON_RECEIVE_FRIEND_MSG = "CHAT_MODULE_ON_RECEIVE_FRIEND_MSG",
  CHAT_MODULE_ON_RECEIVE_ROOM_MSG = "CHAT_MODULE_ON_RECEIVE_ROOM_MSG",
  CHAT_SPEECH_RECOGNIZE_FAIL = "CHAT_SPEECH_RECOGNIZE_FAIL",
  CHAT_SPEECH_RECOGNIZE_START = "CHAT_SPEECH_RECOGNIZE_START",
  CHAT_SPEECH_RECOGNIZE_COMPLETED = "CHAT_SPEECH_RECOGNIZE_COMPLETED",
  CHAT_SPEECH_RECOGNIZE_MICDB = "CHAT_SPEECH_RECOGNIZE_MICDB"
}
ChatConfig.transEmoji = {
  ["#A106"] = "qinqin",
  ["#A101"] = "xieyanxiao",
  ["#A104"] = "xianqi",
  ["#A102"] = "baimu",
  ["#A103"] = "shengqi",
  ["#A105"] = "daku",
  ["#A107"] = "xihuan",
  ["#A108"] = "wabikong",
  ["#A109"] = "dianzan",
  ["#A110"] = "haixiu",
  ["#A111"] = "liulei",
  ["#A112"] = "keai",
  ["#A113"] = "shouqibao",
  ["#A114"] = "kun",
  ["#A115"] = "jingya",
  ["#A116"] = "yun",
  ["#A117"] = "shaojiao",
  ["#A118"] = "bye",
  ["#A306"] = "hua_qinqin",
  ["#A301"] = "hua_xieyanxiao",
  ["#A304"] = "hua_xianqi",
  ["#A302"] = "hua_baimu",
  ["#A303"] = "hua_shengqi",
  ["#A305"] = "hua_daku",
  ["#A307"] = "hua_xihuan",
  ["#A308"] = "hua_wabikong",
  ["#A309"] = "hua_dianzan",
  ["#A310"] = "hua_haixiu",
  ["#A311"] = "hua_liulei",
  ["#A312"] = "hua_keai",
  ["#A313"] = "hua_shouqibao",
  ["#A314"] = "hua_kun",
  ["#A315"] = "hua_jingya",
  ["#A316"] = "hua_yun",
  ["#A317"] = "hua_shaojiao",
  ["#A318"] = "hua_bye"
}
