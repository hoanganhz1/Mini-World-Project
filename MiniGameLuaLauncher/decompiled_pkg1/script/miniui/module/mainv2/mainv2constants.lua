G_V2LobbyConstants = {}
G_V2LobbyConstants.EUIType = {
  MainLobby = "MainLobby",
  MainLobbyActivity = "MainLobbyActivity",
  Survival = "Survival",
  MultiPlayer = "MultiPlayer",
  MoreGame = "MoreGame",
  Setting = "Setting",
  Profile = "Profile",
  Shop = "Shop",
  Friend = "Friend",
  Welfare = "Welfare",
  Email = "Email",
  DressUp = "DressUp",
  BP = "BP",
  Baoku = "Baoku",
  EmailBinding = "EmailBinding",
  PvpMatch = "PvpMatch",
  TotalMatch = "TotalMatch",
  Vote = "Vote",
  NoviceTask = "NoviceTask",
  HomeLand = "HomeLand",
  ActivityBar = "ActivityBar",
  Comeback = "Comeback",
  HomeFruit = "HomeFruit",
  Download = "Download",
  SocialHall = "SocialHall",
  Notice = "Notice",
  DynamicBtn = "DynamicBtn",
  MiniCoin = "MiniCoin",
  MiniBean = "MiniBean",
  MiniPoint = "MiniPoint",
  ActivityNotice = "ActivityNotice",
  RoleView = "RoleView",
  ActivityList = "ActivityList"
}
G_V2LobbyConstants.EUIAttrMapper = {
  MainLobby = {
    uiType = G_V2LobbyConstants.EUIType.MainLobby,
    displayLobbyEnter = true,
    displayLobbyExit = false,
    isLobby = true,
    uiName = "LobbyMain",
    ctrlClass = "MainV2LobbyCtrl",
    viewClass = "MainV2LobbyView",
    modelClass = "MainV2LobbyModel",
    resPath = "miniui/miniworld/mainv2minilobby",
    submoduleRootPath = "ui://mainv2minilobby",
    bgResPath = "ui/mobile/texture0/bigtex/bg_hall_mi.jpg"
  },
  MainLobbyActivity = {
    uiType = G_V2LobbyConstants.EUIType.MainLobbyActivity,
    uiName = "MainV2Activity",
    ctrlClass = "MainV2ActivityCtrl",
    viewClass = "MainV2ActivityView",
    modelClass = "MainV2ActivityModel"
  },
  Survival = {
    uiType = G_V2LobbyConstants.EUIType.Survival,
    displayLobbyExit = true,
    uiName = "btn_survival",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openSurvival(_param)
    end,
    stringId = 55191
  },
  MultiPlayer = {
    uiType = G_V2LobbyConstants.EUIType.MultiPlayer,
    displayLobbyExit = true,
    uiName = "btn_multiplayer",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openMultiPlayer(_param)
    end,
    stringId = 55387
  },
  SocialHall = {
    uiType = G_V2LobbyConstants.EUIType.SocialHall,
    displayLobbyExit = true,
    uiName = "btn_community",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openSocialHall(_param)
    end,
    stringId = 28850,
    SceneJumpWatcher = {
      maxTime = 90,
      ErrCheckFn = function(emptyTime)
        print("sceneJumpWatcher ErrCheckFn emptyTime", emptyTime)
        if GetInst("MainV2Config"):isUseMainV2() and GetInst("MiniUIManager"):IsShown("MainV2LobbyCtrl") then
          local ctrl = MainLobbyMgr:GetLobbyUI()
          print("sceneJumpWatcher GetIsReqingJoinScene", GetInst("SocialHallDataMgr"):GetIsReqingJoinScene())
          if ctrl:mainUITransformIsEmpty() and not GetInst("SocialHallDataMgr"):GetIsReqingJoinScene() and not getglobal("LoadingFrame"):IsShown() then
            return true
          end
        end
        return false
      end
    }
  },
  MoreGame = {
    uiType = G_V2LobbyConstants.EUIType.MoreGame,
    displayLobbyExit = true,
    uiName = "btn_moregame",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openMoreGame(_param)
    end,
    stringId = 55361
  },
  Profile = {
    uiType = G_V2LobbyConstants.EUIType.Profile,
    displayLobbyExit = true,
    uiName = "PlayerProfile.btn_icon",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openProfile(_param)
    end
  },
  Shop = {
    uiType = G_V2LobbyConstants.EUIType.Shop,
    displayLobbyExit = true,
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openShop(_param)
    end,
    uiName = "btn_icon",
    iconName = "ui://mainV2common/btn_shop_cm",
    stringId = 3745
  },
  Friend = {
    uiType = G_V2LobbyConstants.EUIType.Friend,
    displayLobbyExit = true,
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openFriend(_param)
    end,
    uiName = "btn_icon",
    iconName = "ui://mainV2common/icon_home_cm",
    stringId = 209
  },
  Setting = {
    uiType = G_V2LobbyConstants.EUIType.Setting,
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openSetting(_param)
    end,
    uiName = "btn_white",
    iconName = "ui://mainV2common/icon_setup_cm"
  },
  Welfare = {
    uiType = G_V2LobbyConstants.EUIType.Welfare,
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openWelfare(_param)
    end,
    uiName = "btn_white",
    iconName = "ui://mainV2common/icon_welfare_cm",
    stringId = 32253
  },
  Email = {
    uiType = G_V2LobbyConstants.EUIType.Email,
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openEmail(_param)
    end,
    uiName = "btn_white",
    iconName = "ui://mainV2common/icon_mail_cm",
    stringId = 55598
  },
  Download = {
    uiType = G_V2LobbyConstants.EUIType.Download,
    uiName = "btn_download",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openDownload(_param)
    end
  },
  DressUp = {
    uiType = G_V2LobbyConstants.EUIType.DressUp,
    displayLobbyExit = true,
    uiName = "btn_drssUp",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openDressUp(_param)
    end
  },
  BP = {
    uiType = G_V2LobbyConstants.EUIType.BP,
    displayLobbyExit = true,
    uiName = "btn_bp",
    stringId = 50355
  },
  Baoku = {
    uiType = G_V2LobbyConstants.EUIType.Baoku,
    uiName = "btn_baoku"
  },
  EmailBinding = {
    uiType = G_V2LobbyConstants.EUIType.EmailBinding,
    uiName = "btn_binding"
  },
  NoviceTask = {
    uiType = G_V2LobbyConstants.EUIType.NoviceTask,
    uiName = "btn_task"
  },
  PvpMatch = {
    uiType = G_V2LobbyConstants.EUIType.PvpMatch,
    uiName = "btn_pvpmatch"
  },
  TotalMatch = {
    uiType = G_V2LobbyConstants.EUIType.TotalMatch,
    uiName = "btn_totalmatch"
  },
  Vote = {
    uiType = G_V2LobbyConstants.EUIType.Vote,
    displayLobbyExit = true,
    uiName = "btn_vote"
  },
  ActivityBar = {
    uiType = G_V2LobbyConstants.EUIType.ActivityBar,
    uiName = "btn_putaway"
  },
  Comeback = {
    uiType = G_V2LobbyConstants.EUIType.Comeback,
    uiName = "btn_comeback"
  },
  HomeFruit = {
    uiType = G_V2LobbyConstants.EUIType.HomeFruit,
    displayLobbyExit = true,
    uiName = "btn_homefruit",
    stringId = 41158
  },
  HomeLand = {
    uiType = G_V2LobbyConstants.EUIType.HomeLand,
    displayLobbyExit = true,
    uiName = "btn_homeland",
    stringId = 41200
  },
  RoleView = {
    UIType == G_V2LobbyConstants.EUIType.RoleView,
    ctrlClass = "MainV2RoleCtrl",
    viewClass = "MainV2RoleView",
    modelClass = "MainV2RoleModel"
  },
  ActivityNotice = {
    uiType = G_V2LobbyConstants.EUIType.ActivityNotice,
    jumpTo = function()
      G_MainLobbyJumpUtils:openActivityNotice()
    end,
    uiName = "btn_white",
    iconName = "ui://mainV2common/icon_zixun"
  }
}
G_V2LobbyConstants.MainModuleBtns = {
  G_V2LobbyConstants.EUIType.Survival,
  G_V2LobbyConstants.EUIType.MultiPlayer,
  G_V2LobbyConstants.EUIType.MoreGame,
  G_V2LobbyConstants.EUIType.SocialHall,
  G_V2LobbyConstants.EUIType.Shop,
  G_V2LobbyConstants.EUIType.Friend,
  G_V2LobbyConstants.EUIType.DressUp,
  G_V2LobbyConstants.EUIType.Profile
}
G_V2LobbyConstants.DynamicComponent = {
  RoleView = {}
}
G_V2LobbyConstants.SubModuleBtns = {
  G_V2LobbyConstants.EUIType.Welfare,
  G_V2LobbyConstants.EUIType.Email,
  G_V2LobbyConstants.EUIType.Setting
}
G_V2LobbyConstants.SubModuleDict = {}
G_V2LobbyConstants.SubModuleDict.Module1 = {
  G_V2LobbyConstants.EUIType.Download,
  G_V2LobbyConstants.EUIType.Welfare,
  G_V2LobbyConstants.EUIType.Email,
  G_V2LobbyConstants.EUIType.Setting
}
G_V2LobbyConstants.SubModuleDict.Module2 = {
  G_V2LobbyConstants.EUIType.Shop,
  G_V2LobbyConstants.EUIType.Friend
}
G_V2LobbyConstants.ActivityBarHook = {}
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.ActivityBar] = G_V2LobbyConstants.EUIType.ActivityBar
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.BP] = G_V2LobbyConstants.EUIType.BP
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.Baoku] = G_V2LobbyConstants.EUIType.Baoku
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.EmailBinding] = G_V2LobbyConstants.EUIType.EmailBinding
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.PvpMatch] = G_V2LobbyConstants.EUIType.PvpMatch
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.TotalMatch] = G_V2LobbyConstants.EUIType.TotalMatch
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.Vote] = G_V2LobbyConstants.EUIType.Vote
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.NoviceTask] = G_V2LobbyConstants.EUIType.NoviceTask
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.Comeback] = G_V2LobbyConstants.EUIType.Comeback
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.HomeLand] = G_V2LobbyConstants.EUIType.HomeLand
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.HomeFruit] = G_V2LobbyConstants.EUIType.HomeFruit
G_V2MapArchiveConstants = {}
G_V2MapArchiveConstants.LOCAL_KV_KEY = {
  LAST_PLAY_TIME = "last_play_time_",
  TOTAL_PLAY_TIME = "total_play_time",
  PLAY_TIME_CHECK_POINT_TIME = "play_time_check_point_time"
}
G_V2LobbyConstants.LobbyType = {
  LobbyV1 = "LobbyV1",
  LobbyV2 = "LobbyV2",
  LobbyV3 = "LobbyV3",
  LobbyV4 = "LobbyV4",
  LobbyDefault = "LobbyV3"
}
G_V2LobbyConstants.MergeConstants = {
  EUIType = "EUIType",
  EUIAttrMapper = "EUIAttrMapper"
}
G_V2LobbyConstants.ReplaceConstants = {
  MainModuleBtns = "MainModuleBtns",
  SubModuleBtns = "SubModuleBtns",
  SubModuleDict = "SubModuleDict",
  LobbyType = "LobbyType",
  ActivityBarHook = "ActivityBarHook",
  DynamicComponent = "DynamicComponent"
}
