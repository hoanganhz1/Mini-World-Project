local ChatCfg = {}
local ClsName = "HomeLandChat"
ChatCfg.ScriptEventId = {OnClick = 4}
ChatCfg.MaxMsgNum = 50
ChatCfg.MaxQQFriendNum = 50
ChatCfg.MaxMiniFriendNum = 50
ChatCfg.MiniCaptainUin = 1000
ChatCfg.MaxSameMsgCount = 4
local testName = "UIClientTestCellTmpTmpTmp"
ChatCfg.CellHomeLandForSizeName = testName .. "homeland"
ChatCfg.CellFriendForSizeName = testName .. "friend"
ChatCfg.NavId = {
  HomeLand = 1,
  QQ = 2,
  Mini = 3
}
ChatCfg.UiName = {
  HomeLandChat = ClsName,
  TemplateHomeLandChatTabBtn = "TemplateHomeLandChatTabBtn",
  TemplateHomeLandChatPanel = "TemplateHomeLandChatPanel",
  TemplateMiniFriendItem = "TemplateHomeLandChatFriendItem",
  TemplateChatMsgItem = "MessageTemplate",
  TemplateHomeLandChatMsgItem = "TemplateHomeLandChatMsgItem",
  MainBg = ClsName .. "Bkg",
  TabList = ClsName .. "TabList",
  TabListPanel = ClsName .. "TabListPanel",
  HomeLandPanel = ClsName .. "PanelHomeLand",
  QQPanel = ClsName .. "PanelQQ",
  MiniPanel = ClsName .. "PanelMini",
  MiniCaption = ClsName .. "MiniCaption",
  MiniCaptionQuestion = ClsName .. "MiniCaptionQuestion",
  MiniCaptionQuestionArrow = ClsName .. "MiniCaptionQuestionArrow",
  EmojiMask = ClsName .. "EmojiMask",
  EmojiFrame = ClsName .. "EmojiMaskEmojiFrame",
  Relative = {
    BkgCenter = "BkgCenter",
    Bottom = "Bottom",
    Center = "Center",
    ChatMsgListPanel = "CenterChatMessagesPlane",
    ChatMsgList = "CenterChatMessages",
    ChatMsgItem = "CenterChatMessagesMsg",
    HomeLandChatItem = "CenterChatMessagesMsg",
    TipText = "CenterTipPanelText",
    BgFriendList = "BkgFriendList",
    Bkg2FriendList = "Bkg2FriendList",
    ChatEdit = "BottomChatEdit",
    BottomMiniCaption = "MiniCaption",
    Item = "Item",
    Tab = "Tab",
    FriendListView = "FriendListView",
    FriendListViewPanel = "FriendListViewPlane",
    EmojiBtn = "EmojiBtn"
  }
}
ChatCfg.Layout = {
  NavBar = {
    StartPos = {x = 0, y = 73}
  },
  FriendList = {
    Size = {
      w = 268,
      h = GetScreenHeight() - 14
    },
    Padding = 4
  },
  FriendListItem = {
    Size = {w = 260, h = 89},
    StatusColorNormal = {
      0,
      151,
      137
    },
    StatusColorGray = {
      99,
      106,
      99
    },
    NameColorNormal = {
      61,
      69,
      70
    },
    NameColorGray = {
      61,
      69,
      70
    }
  },
  ChatMsgList = {
    Size = {w = 681, h = 540},
    Padding = 10
  },
  ChatMsgItem = {
    Size = {w = 681, h = 105},
    TextSize = {w = 367, h = 50},
    BgSize = {w = 404, h = 88},
    ArrowSize = {w = 14, h = 27},
    SysTextColor = {
      181,
      181,
      181
    },
    TextColor = {
      61,
      69,
      70
    },
    BgPos = {x = 185, y = 50}
  },
  HomeLandChatMsgItem = {
    Size = {w = 681, h = 86},
    ArrowSize = {w = 14, h = 27},
    BgSize = {w = 383, h = 63},
    SysTextColor = {
      181,
      181,
      181
    },
    TextColor = {
      61,
      69,
      70
    }
  },
  CenterPanel = {
    BgSize1 = {
      876,
      GetScreenHeight()
    },
    BgSize2 = {
      1166,
      GetScreenHeight()
    },
    TipTextColor = {
      73,
      70,
      63
    }
  }
}
ChatCfg.Nav = {
  {
    id = ChatCfg.NavId.HomeLand,
    tag = "home_land",
    title = GetS(395),
    xml = "ui/mobile/texture0/homechest.xml",
    searchbar = "true",
    icon = "icon_homeland_tab",
    nColor = {
      158,
      225,
      231
    },
    cColor = {
      255,
      153,
      63
    },
    statisticsId = 1
  },
  {
    id = ChatCfg.NavId.QQ,
    tag = "qq",
    title = GetS(35204),
    xml = "ui/mobile/texture0/homechest.xml",
    searchbar = "true",
    icon = "icon_qq_tab",
    nColor = {
      158,
      225,
      231
    },
    cColor = {
      255,
      153,
      63
    },
    statisticsId = 2
  },
  {
    id = ChatCfg.NavId.Mini,
    tag = "mini",
    title = GetS(4719),
    xml = "ui/mobile/texture0/miniwork.xml",
    searchbar = "true",
    icon = "icon_mine_tab",
    nColor = {
      158,
      225,
      231
    },
    cColor = {
      255,
      153,
      63
    },
    statisticsId = 7
  }
}
ChatCfg.Emojis = {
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
}
ChatCfg.Report = {SID = "6", CID = "CHAT"}
HomeLandChatCfg = ChatCfg
return ChatCfg
