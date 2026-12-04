_G.GameEnum = {}
GameEnum.eLoginType = {
  ePassword = "Passwd",
  eQuestion = "question",
  eWechat = "wechat",
  eQQ = "qq",
  eKuaishou = "kuaishou",
  eFacebook = "facebook",
  ePhone = "phone",
  eChannel = "channel",
  eIOS = "ios",
  eToken = "token"
}
GameEnum.eGameApiId = {eHonor = 306}
GameEnum.eLang = {
  eCN = 0,
  eEN = 1,
  eTW = 2,
  eTHA = 3,
  eESN = 4,
  ePTB = 5,
  eFRA = 6,
  eJPN = 7,
  eARA = 8,
  eKOR = 9,
  eVIE = 10,
  eRUS = 11,
  eTUR = 12,
  eITA = 13,
  eGER = 14,
  eIND = 15,
  eMSA = 16
}
GameEnum.eConstant = {eMaxStrongPopupQueueLength = 7, eForceEndCmdWaitPageFlag = "force"}
GameEnum.eModuleSwitch = {eNewDeepLinkJump = true}
GameEnum.eMiniWorksLable = {
  eHome = 0,
  eMap = 1,
  eTheme = 2,
  eCollect = 3,
  eTemplate = 4,
  eMaterial = 5
}
GameEnum.eMultiRoomComId = {
  [1] = "AllContent",
  [2] = "AdventureContent",
  [3] = "CreativeContent",
  [4] = "BattleContent",
  [5] = "ParkourContent",
  [6] = "PuzzleContent",
  [7] = "ElectronicCoentent",
  [8] = "OtherContent"
}
GameEnum.DeeplinkCfg = {maxWaitTime = 10}
GameEnum.eTestReprotTag = {
  eMultRoom = "",
  eWorks_Home = "",
  eWorks_Map = "",
  eWorks_Theme = "",
  eWorks_Collect = "",
  eWorks_Template = "",
  eWorks_Material = ""
}
GameEnum.eUniverseOperationLangs = {
  [GameEnum.eLang.eCN] = true,
  [GameEnum.eLang.eEN] = true,
  [GameEnum.eLang.eTW] = true,
  [GameEnum.eLang.eTHA] = true,
  [GameEnum.eLang.eESN] = true,
  [GameEnum.eLang.ePTB] = true,
  [GameEnum.eLang.eJPN] = true,
  [GameEnum.eLang.eVIE] = true,
  [GameEnum.eLang.eIND] = true,
  [GameEnum.eLang.eMSA] = true
}
GameEnum.eReportImmediatelyType = {eAll = "eAll", ePart = "ePart"}
GameEnum.reportImmediately_Cfg = {
  [3] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "MINI_WORKSHOP_CONTAINER_1",
        nil,
        "view"
      }
    }
  },
  [37] = {
    type = GameEnum.eReportImmediatelyType.eAll
  },
  [10000] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "tech_login_page",
        nil,
        "app_active"
      },
      {
        "tech_login_page",
        nil,
        "page_load_success"
      },
      {
        "tech_login_page",
        nil,
        "page_show"
      },
      {
        "tech_login_page",
        nil,
        "single_mode_start"
      },
      {
        "tech_login_page",
        nil,
        "login_success"
      },
      {
        "tech_login_page",
        nil,
        "login_click"
      },
      {
        "tech_login_page",
        nil,
        "login_active"
      },
      {
        "MINI_LANDINGPAGE_START_1",
        "offlinemode",
        "view"
      },
      {
        "MINI_LANDINGPAGE_START_1",
        "offlinemode",
        "click"
      },
      {
        "OFFLINE_MODE_POPUP",
        "-",
        "view"
      },
      {
        "OFFLINE_MODE_POPUP",
        "offlineconfirm",
        "view"
      },
      {
        "OFFLINE_MODE_POPUP",
        "offlineconfirm",
        "click"
      },
      {
        "OFFLINE_MODE_POPUP",
        "offlinecancel",
        "view"
      },
      {
        "OFFLINE_MODE_POPUP",
        "offlinecancel",
        "click"
      },
      {
        "MINI_LANDINGPAGE_START_1",
        "CachepageButton",
        "click"
      },
      {
        "TECH_MARK",
        "LoginHttp",
        nil
      },
      {
        "TECH_MARK",
        "LoginAuth",
        nil
      }
    }
  },
  [29] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "OTHER",
        "offlinemode",
        "view"
      },
      {
        "OTHER",
        "offlinemode",
        "click"
      },
      {
        "OTHER",
        "offlineon",
        "view"
      },
      {
        "OTHER",
        "offlineonconfirm",
        "view"
      },
      {
        "OTHER",
        "offlineonconfirm",
        "click"
      },
      {
        "OTHER",
        "offlineoncancel",
        "view"
      },
      {
        "OTHER",
        "offlineoncancel",
        "click"
      },
      {
        "OTHER",
        "offlineoff",
        "view"
      },
      {
        "OTHER",
        "offlineoffconfirm",
        "view"
      },
      {
        "OTHER",
        "offlineoffconfirm",
        "click"
      },
      {
        "OTHER",
        "offlineoffcancel",
        "view"
      },
      {
        "OTHER",
        "offlineoffcancel",
        "click"
      }
    }
  },
  [36] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "tech_reg_page",
        nil,
        "page_show"
      },
      {
        "tech_reg_page",
        nil,
        "reg_success"
      },
      {
        "tech_reg_page",
        nil,
        "reg_failed"
      },
      {
        "TECH_MARK",
        "CreateRole_Enter",
        nil
      },
      {
        "TECH_MARK",
        "CreateRole_Req",
        nil
      },
      {
        "TECH_MARK",
        "CreateRole_Finish",
        nil
      }
    }
  },
  [9999] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "tech_main_page",
        nil,
        "page_active"
      },
      {
        "tech_main_page",
        nil,
        "page_show"
      }
    }
  },
  [10001] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "tech_main_page",
        nil,
        "page_show"
      }
    }
  },
  [10] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "MINI_MUTIPLAYERLOBBY_CONTAINER_1",
        nil,
        "page_load_success"
      }
    }
  },
  [4] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "MINI_ARCHIVEMAP_MANAGEMAP_1",
        "CreateMap",
        "view"
      }
    }
  },
  [31] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "FRIEND_FRIEND_CONTENT",
        "Follow",
        "click"
      },
      {
        "FRIEND_CHAT_CONTENT",
        "chat_user",
        "view"
      },
      {
        "FRIEND_CHAT_CONTENT",
        "msg_send",
        "click"
      },
      {
        "FRIEND_CHAT_CONTENT",
        "room_invite_receive",
        "click"
      }
    }
  },
  [28] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "MINI_POPUP_FRIENDSINVITE_1",
        "Accept",
        "click"
      }
    }
  },
  [32] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "MINI_OLDGAMEOPEN_GAME_1",
        "CreateWorld",
        "view"
      }
    }
  },
  [6] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "MINI_MY_HOMELAND_CONTAINER",
        nil,
        "view"
      }
    }
  },
  [1003] = {
    type = GameEnum.eReportImmediatelyType.ePart,
    match = {
      {
        "GAME_OPEN_INFO",
        "game_start",
        "success"
      },
      {
        "GAME_OPEN_INFO",
        "game_exit",
        "active"
      },
      {
        "GAME_OPEN_INFO",
        "game_heartbeat",
        "active"
      },
      {
        "ROOM_INVITE_POPUP",
        "Group_invite",
        "click"
      },
      {
        "ROOM_INVITE_POPUP",
        "User_id",
        "click"
      },
      {
        "ROOM_INVITE_POPUP",
        "Recent_invite",
        "click"
      },
      {
        "ROOM_INVITE_POPUP",
        "All_user_invite",
        "click"
      }
    }
  },
  [9815] = {
    type = GameEnum.eReportImmediatelyType.eAll,
    match = {
      {
        "TREASURE_REDEEM_REWARD",
        "ItemExchange",
        "success"
      },
      {
        "TREASURE_REDEEM_REWARD",
        "ItemExchange",
        "failed"
      },
      {
        "TREASURE_REDEEM_REWARD",
        "ItemExchange",
        "click"
      },
      {
        "TREASURE_REDEEM_REWARD",
        "MiniTreasure",
        "view"
      },
      {
        "TREASURE_MAINPAGE",
        "MiniTreasure",
        "view"
      },
      {
        "TREASURE_MAINPAGE",
        "GoButton",
        "click"
      },
      {
        "TREASURE_MAINPAGE",
        "MissionReward",
        "click"
      },
      {
        "TREASURE_MAINPAGE",
        "MissionReward",
        "success"
      },
      {
        "TREASURE_MAINPAGE",
        "MissionReward",
        "failed"
      },
      {
        "LEFT_BUTTON",
        "MissionList",
        "click"
      },
      {
        "LEFT_BUTTON",
        "RedeemList",
        "click"
      },
      {
        "LEFT_BUTTON",
        "RedeemReward",
        "click"
      },
      {
        "REDEEM_POP_UP",
        "RedeemPopOut",
        "view"
      },
      {
        "REDEEM_POP_UP",
        "GoButton",
        "click"
      }
    }
  },
  [2902] = {
    type = GameEnum.eReportImmediatelyType.eAll
  },
  [3910] = {
    type = GameEnum.eReportImmediatelyType.eAll
  },
  [0] = {
    type = GameEnum.eReportImmediatelyType.eAll
  },
  [420] = {
    type = GameEnum.eReportImmediatelyType.eAll,
    match = {
      {
        "MINI_NEW_GUIDE_MODE",
        "Checkpoint",
        "active"
      },
      {
        "MINI_NEW_GUIDE_MODE",
        "Skip_guide",
        "active"
      },
      {
        "MINI_NEW_GUIDE_MODE",
        "Quit_guide",
        "active"
      },
      {
        "MINI_NEW_GUIDE_MODE",
        "Guide_Finish_Trans",
        "game_open"
      },
      {
        "MINI_NEW_GUIDE_MODE",
        "Guide_Finish_Trans",
        "game_active"
      },
      {
        "MINI_CREATEWORLD__NORMALMODE_1",
        "Startgame",
        "game_open"
      },
      {
        "MINI_CREATEWORLD__NORMALMODE_1",
        "Startgame",
        "game_active"
      }
    }
  }
}
UserTaskReportType = {
  UserTaskReportType_KILLMOB = 0,
  UserTaskReportType_EXPLORE = 1,
  UserTaskReportType_TAMED = 2,
  UserTaskReportType_CRAFT = 3,
  UserTaskReportType_ITEMGET = 4,
  UserTaskReportType_DEAL = 5,
  UserTaskReportType_CostCoin = 10,
  UserTaskReportType_MapDownLoad = 11001,
  UserTaskReportType_MulGame = 15003,
  UserTaskReportType_AddFriend = 16004,
  UserTaskReportType_SendPost = 16001,
  UserTaskReportType_LikePost = 16002,
  UserTaskReportType_MapEmoji = 10017,
  UserTaskReportType_MapMessage = 10016,
  UserTaskReportType_MulGamePlay = 15004,
  UserTaskReportType_Share = 16005,
  UserTaskReportType_PlayMap = 14006,
  UserTaskReportType_HomeWater = 12001,
  UserTaskReportType_BuySkin = 13010,
  UserTaskReportType_LotteryMountTen = 13009,
  UserTaskReportType_LotteryMountOnce = 13008,
  UserTaskReportType_RechargeAll = 13007,
  UserTaskReportType_RechargeOnce = 13006,
  UserTaskReportType_LotteryFive = 13005,
  UserTaskReportType_LotteryOnce = 13004,
  UserTaskReportType_GiftTo = 11,
  UserTaskReportType_AdAdvent = 17001,
  UserTaskReportType_AdShop = 17003,
  UserTaskReportType_RechargeNew = 13013,
  UserTaskReportType_RechargeNew1 = 13012,
  UserTaskReportType_WholeCreateVote = 21,
  UserTaskReportType_WorldCupLottery = 22,
  UserTaskReportType_WorldCupShare = 23,
  UserTaskReportType_WorldCupAD = 24,
  UserTaskReportType_LoginEveryDay = 14001,
  UserTaskReportType_WatchAD = 13001,
  UserTaskReportType_WatchADNow = 13015,
  UserTaskReportType_AvatarWatchAD = 13016,
  UserTaskReportType_Jump = 13014,
  UserTaskReportType_Angle = 14,
  UserTaskReportType_DriftBottle = 16,
  UserTaskReportType_CHESTANDJAR = 15,
  SocialHallTask_GetFragment = 17022,
  SocialHallTask_JoinTeam = 17005,
  SocialHallTask_Talk = 17013,
  SocialHallTask_EnterMap = 17010,
  UserTaskReportType_JoinTimeLimitGame = 17002,
  MultiGamePlayTime = 14015,
  MultiGamePlayDayContinue = 14016,
  MultiGamePlayDayTotal = 14017
}
ActivityRechargeShopViewType = {
  anyRecharge = "anyRecharge",
  rechargeByNum = "rechargeByNum",
  receiveReward = "receiveReward"
}
ActivityRechargeCostTaskStatus = {
  receiveReward = "receiveReward",
  needCost = "needCost",
  complete = "complete"
}
ActivityRechargeViewType = {rewardView = "rewardView", tipView = "tipView"}
GameEnum.eBlackboardKey = {
  eJoinByFriend = "eJoinByFriend",
  eCid = "eCid",
  eErrorCode = "eErrorCode",
  eCid_forCrashReport = "eCid_forCrashReport",
  eCachForGameOpenReport = "eCachForGameOpenReport",
  eCachForGameJoinReport = "eCachForGameJoinReport",
  eAnyRedPoint = "eAnyRedPoint",
  eShopPurchaseInfo = "eShopPurchaseInfo"
}
EnumMATaskParam = {
  MapDownLoad = {
    user_action = "map_download",
    task_id = 2245611,
    extParam = {num = 1},
    sendType = UserTaskReportType.UserTaskReportType_MapDownLoad
  },
  MulGameTime = {
    user_action = "multigame_time",
    task_id = 2245612,
    extParam = {num = 60},
    sendType = UserTaskReportType.UserTaskReportType_MulGame
  },
  AddFriend = {
    user_action = "add_friend",
    task_id = 2245613,
    extParam = {num = 1},
    sendType = UserTaskReportType.UserTaskReportType_AddFriend
  },
  SendPost = {
    user_action = "send_post",
    task_id = 2245614,
    extParam = {num = 1},
    sendType = UserTaskReportType.UserTaskReportType_SendPost
  },
  LikePost = {
    user_action = "like_post",
    task_id = 2245615,
    extParam = {num = 1},
    sendType = UserTaskReportType.UserTaskReportType_LikePost
  },
  MapEmoji = {
    user_action = "map_emoji",
    task_id = 2245616,
    extParam = {num = 1},
    sendType = UserTaskReportType.UserTaskReportType_MapEmoji
  },
  MapMessage = {
    user_action = "map_message",
    task_id = 2245617,
    extParam = {num = 1},
    sendType = UserTaskReportType.UserTaskReportType_MapMessage
  },
  Tamed = {
    user_action = "in_game",
    task_id = 2245617,
    dateKey = "tame_biology"
  },
  KillMonster = {
    user_action = "in_game",
    task_id = 2245617,
    dateKey = "kill_monster"
  },
  CraftItem = {
    user_action = "in_game",
    task_id = 2245617,
    dateKey = "craft_item"
  },
  MerchantBuy = {
    user_action = "in_game",
    task_id = 2245617,
    dateKey = "merchant_buy"
  },
  ItemObtain = {
    user_action = "in_game",
    task_id = 2245617,
    dateKey = "item_obtain"
  },
  ExploreArea = {
    user_action = "in_game",
    task_id = 2245617,
    dateKey = "explore_area"
  }
}
EnumMATaskTriggerType = {
  UserTaskMangerTrig = "EnumMATaskTriggerType.UserTaskMangerTrig",
  ScripTrig = "EnumMATaskTriggerType.ScripTrig"
}
EnumMATasks = {
  map_download = {
    MATaskParam = EnumMATaskParam.MapDownLoad,
    trigType = EnumMATaskTriggerType.ScripTrig
  },
  multigame_time = {
    MATaskParam = EnumMATaskParam.MulGameTime,
    trigType = EnumMATaskTriggerType.ScripTrig
  },
  add_friend = {
    MATaskParam = EnumMATaskParam.AddFriend,
    trigType = EnumMATaskTriggerType.ScripTrig
  },
  send_post = {
    MATaskParam = EnumMATaskParam.SendPost,
    trigType = EnumMATaskTriggerType.ScripTrig
  },
  like_post = {
    MATaskParam = EnumMATaskParam.LikePost,
    trigType = EnumMATaskTriggerType.ScripTrig
  },
  map_emoji = {
    MATaskParam = EnumMATaskParam.MapEmoji,
    trigType = EnumMATaskTriggerType.ScripTrig
  },
  map_message = {
    MATaskParam = EnumMATaskParam.MapMessage,
    trigType = EnumMATaskTriggerType.ScripTrig
  },
  tame_biology = {
    MATaskParam = EnumMATaskParam.Tamed,
    RegType = UserTaskReportType.UserTaskReportType_TAMED,
    trigType = EnumMATaskTriggerType.UserTaskMangerTrig
  },
  kill_monster = {
    MATaskParam = EnumMATaskParam.KillMonster,
    RegType = UserTaskReportType.UserTaskReportType_KILLMOB,
    trigType = EnumMATaskTriggerType.UserTaskMangerTrig
  },
  explore_area = {
    MATaskParam = EnumMATaskParam.ExploreArea,
    RegType = UserTaskReportType.UserTaskReportType_EXPLORE,
    trigType = EnumMATaskTriggerType.UserTaskMangerTrig
  },
  craft_item = {
    MATaskParam = EnumMATaskParam.CraftItem,
    RegType = UserTaskReportType.UserTaskReportType_CRAFT,
    trigType = EnumMATaskTriggerType.UserTaskMangerTrig
  },
  merchant_buy = {
    MATaskParam = EnumMATaskParam.MerchantBuy,
    RegType = UserTaskReportType.UserTaskReportType_DEAL,
    trigType = EnumMATaskTriggerType.UserTaskMangerTrig
  },
  item_obtain = {
    MATaskParam = EnumMATaskParam.ItemObtain,
    RegType = UserTaskReportType.UserTaskReportType_ITEMGET,
    trigType = EnumMATaskTriggerType.UserTaskMangerTrig
  }
}
EnumComeBackTaskParam = {
  [53] = {
    eventId = 53,
    task_id = 2245617,
    regType = UserTaskReportType.UserTaskReportType_TAMED
  },
  [54] = {
    eventId = 54,
    regType = UserTaskReportType.UserTaskReportType_KILLMOB
  },
  [56] = {
    eventId = 56,
    task_id = 2245617,
    regType = UserTaskReportType.UserTaskReportType_CRAFT
  },
  [57] = {
    eventId = 57,
    task_id = 2245617,
    regType = UserTaskReportType.UserTaskReportType_DEAL
  },
  [58] = {
    eventId = 58,
    task_id = 2245617,
    regType = UserTaskReportType.UserTaskReportType_ITEMGET
  },
  [55] = {
    eventId = 55,
    task_id = 2245617,
    regType = UserTaskReportType.UserTaskReportType_EXPLORE
  }
}
GameEnum.eEvent = {
  ePageClose = "ePageClose",
  eJumpToOther = "eJumpToOther",
  eImageDownloaded = "eImageDownloaded",
  eGetABSuccess = "eGetABSuccess",
  eRefreshData = "eRefreshData",
  ePlayAdvert = "ePlayAdvert",
  eStartGameLuckySquare = "eStartGameLuckySquare"
}
GameEnumMarketActivityVersion = {version1 = "1", version2 = "2"}
EnumGameEvent = {
  TaskService_GetTaskStatus = "TreasureActivity_GetTaskStatus",
  TaskService_GetTaskTrigger = "TaskService_GetTaskTrigger",
  TaskService_GetTaskCfg = "TaskService_GetTaskCfg",
  TaskService_GetGiftState = "TreasureActivity_GetGiftState",
  TaskService_GetReceiveGifts = "TreasureActivity_GetReceiveGifts",
  TaskService_Fail = "TaskService_Fail",
  TreasureActivity_GetRecord = "TreasureActivity_GetRecord",
  ConvertService_GetItemCountRecord = "ConvertService_GetItemCountRecord",
  ConvertService_GetGivenInfo = "ConvertService_GetGivenInfo",
  TreasureActivity_GetExchangeCount = "TreasureActivity_GetExchangeCount",
  TreasureActivity_GetOptExchange = "TreasureActivity_GetOptExchange",
  TreasureActivity_GetNoticeModeExchange = "TreasureActivity_GetNoticeModeExchange",
  TreasureActivity_JumpToTask = "TreasureActivity_JumpToTask",
  TreasureActivity_BGDownLoadSuccess = "TreasureActivity_BGDownLoadSuccess",
  ConvertService_OnGetCfg = "ConvertService_OnGetCfg",
  MiniLobby_OnShowImmediately = "MiniLobby_OnShowImmediately",
  MiniLobby_OnShowPushTask = "MiniLobby_OnShowPushTask",
  MiniLobby_OnUpdate = "MiniLobby_OnUpdate",
  MiniLobby_OnHide = "MiniLobby_OnHide",
  BattlePass_OnGetRewardInfo = "BattlePass_OnGetRewardInfo",
  BattlePass_OnMissionChange = "BattlePass_OnMissionChange",
  BattlePass_OnScoreChange = "BattlePass_OnScoreChange",
  BattlePass_OnImgDownLoaded = "BattlePass_OnImgDownLoaded",
  WholeCreate_OnGetMapListId = "WholeCreate_OnGetMapListId",
  WholeCreate_OnGetRewardCfg = "WholeCreate_OnGetRewardCfg",
  WholeCreate_OnGetVoteRank = "WholeCreate_OnGetVoteRank",
  WholeCreate_OnGetVoteCfg = "WholeCreate_OnGetVoteCfg",
  WholeCreate_BGDownLoadSuccess = "WholeCreate_BGDownLoadSuccess",
  WholeCreate_VoteSuccess = "WholeCreate_VoteSuccess",
  EnterRoom_OnQuickEnterRoom = "EnterRoom_OnQuickEnterRoom",
  EnterRoom_OnNormalEnterRoom = "EnterRoom_OnNormalEnterRoom",
  FineActivityCmdClose = "FineActivityClose",
  Tool_SnapImgSuccess = "Tool_SnapImgSuccess",
  MultiGame_SetRoomLeftBtn = "MultiGame_SetRoomLeftBtn",
  MultiGame_GetConfig = "MultiGame_GetConfig",
  MultiGame_OnEnterMap = "MultiGame_OnEnterMap",
  MultiGame_ClosePage = "MultiGame_ClosePage",
  MultiGame_OpenPage = "MultiGame_OpenPage",
  MultiGame_RefreshRoomInfo = "MultiGame_RefreshRoomInfo",
  Archive_GetArchiveInfo = "Archive_GetArchiveInfo",
  Competition_OnGetCommonCfg = "Competition_OnGetCommonCfg",
  Competition_OnLotteryImgDownSuccess = "Competition_OnLotteryImgDownSuccess",
  NoticeMode_DealActivityComplete = "NoticeMode_DealActivityComplete",
  Notice_GetLuaActivityComplete = "Notice_GetLuaActivityComplete",
  Notice_ImageDownloaded = "Notice_ImageDownloaded",
  Notice_ImageDownloadFail = "Notice_ImageDownloadFail",
  Notice_MarketActivityTaskComplete = "Notice_MarketActivityTaskComplete",
  MpaArchive_MapImageDownLoadSuccess = "MpaArchive_MapImageDownLoadSuccess",
  CloudArchive_Download = "CloudArchive_Download",
  ArchiveList_Charge = "ArchiveList_Charge",
  CloudArchive_UnactiveOK = "CloudArchive_UnactiveOK",
  Shop_Skin_Buy_Finish = "Shop_Skin_Buy_Finish",
  Shop_Skin_Take_Off = "Shop_Skin_Take_Off",
  Player_Seat_Info_Refresh = "Player_Seat_Info_Refresh",
  ConvertTokenMall_OnGetConvert = "ConvertTokenMall_OnGetConvert",
  ConvertTokenMall_RefreshView = "ConvertTokenMall_RefreshView",
  MiniLobby_On_Switch_Account = "MiniLobby_On_Switch_Account",
  StrongPopQueue_NewerTaskNodeComplete = "StrongPopQueue_NewerTaskNodeComplete",
  GameEvent_MapDownLoad = "GameEvent_MapDownLoad",
  ReturnToLoginFrame_Logout = "ReturnToLoginFrame_Logout",
  CfgGet_ShopCfg2 = "CfgGet_ShopCfg2",
  ShopJump_OnJumpClick = "OnJumpClick",
  CDKEY_FAILED = "CDKEY_FAILED",
  CDKEY_SUCCESS = "CDKEY_SUCCESS",
  DYNAMIC_CONFIG_PARSE_COMPLETED = "DYNAMIC_CONFIG_PARSE_COMPLETED"
}
TaskType = {
  baoku = "baoku",
  worldCub = "worldcupevent",
  wholeCreate = "quanming_creation_festival",
  timeLimitRecharge = "commercializationevent",
  benefits = "benefits",
  avatarpurchase = "avatarpurchase",
  socialevent = "socialevent",
  h5eventmission = "h5eventmission"
}
TaskGiftType = {exchange = "exchange", account = "account"}
TaskName2TypeID = {
  [TaskType.baoku] = 0,
  [TaskType.worldCub] = 6,
  [TaskType.wholeCreate] = 11,
  [TaskType.timeLimitRecharge] = 7,
  [TaskType.benefits] = 3,
  [TaskType.avatarpurchase] = 8,
  [TaskType.socialevent] = 10,
  [TaskType.h5eventmission] = 12
}
TaskStatueTreasureEnum = {
  TaskNotReceived = 1,
  TaskReceived = 2,
  TaskCompleted = 3,
  TaskRewardReceived = 4
}
MultiplePlayFrameColumnEnum = {
  map = 0,
  room = 1,
  recent = 2
}
CloudEnterGameScene = {
  hall = "10",
  mapRoom = "1004",
  mapDetail = "48",
  activity = "9806",
  archiveMapDetail = "4"
}
BaseFrameInfo = {
  PlayMainFrame = {
    showFunc = function()
    end,
    isLobby = false
  },
  MiniLobbyFrame = {showFunc = ShowMiniLobby, isLobby = true},
  lobbyMapArchiveList = {showFunc = JumpToLocalMap, isLobby = true},
  RoomFrame = {showFunc = MiniLobbyFrameCenterMultiplayer_OnClick, isLobby = true},
  MiniWorksFrame = {showFunc = JumpToMiniWorks, isLobby = true},
  MapArchiveList = {showFunc = JumpToLocalMap, isLobby = true},
  NewMiniworks = {showFunc = JumpToMiniWorks, isLobby = true},
  GameHallMain = {showFunc = JumpToMultiplayerWithoutLoading, isLobby = true},
  MainV2LobbyCtrl = {showFunc = ShowMiniLobby, isLobby = true}
}
RoomRecommendInfo = {
  {str = 55193, img = "bg_02.png"},
  {str = 55194, img = "bg_03.png"},
  {str = 55196, img = "bg_04.png"},
  {str = 55195, img = "bg_01.png"},
  {str = 55197, img = "bg_01.png"},
  {str = 55198, img = "bg_03.png"},
  {str = 55199, img = "bg_02.png"},
  {str = 55200, img = "bg_04.png"},
  {str = 55201, img = "bg_01.png"}
}
Enum_CloudArchive = {
  DownloadStatus = {
    Downloading = 1,
    ReqBackup = 2,
    Idle = 3,
    Finish = 3
  },
  SaveBackupStatus = {
    IDLE = 1,
    RUNNING = 2,
    FINISH = 3
  },
  BackupQueryReqStatus = {
    IDLE = 1,
    RUNNING = 2,
    FINISH = 3
  },
  BackupServiceStatus = {
    RUNNING = 0,
    FINISH = 1,
    ERROR = 2
  }
}
WikiConfigEnum = {
  SurvivalModel = 0,
  CreateModel = 1,
  DevelopeEditModel = 2,
  DevelopePlayModel = 3,
  TaskPopup = 4,
  ComposePopup = 5,
  CompleteCraftsmanTb = 6,
  IncompleteCraftsmanTb = 7,
  RuneTabel = 8,
  DeadPopup = 9,
  BagPopup = 10,
  BlueprintTable = 11,
  CustomModel = 12,
  ItemCustomModel = 13,
  BookEditTable = 14,
  FullyCustomModel = 15,
  VehicleEditFrame = 16,
  MapEdit = 17,
  VehicleActioner = 18,
  CreateMonster = 19,
  CloudPortal = 20,
  TransferFrame = 21,
  CameraFrame = 22,
  DevTools = 23,
  DeveloperStore = 24,
  ModsLib = 25,
  Process = 26
}
GameEnum.EnterModule = {Homeland = "homeland"}
