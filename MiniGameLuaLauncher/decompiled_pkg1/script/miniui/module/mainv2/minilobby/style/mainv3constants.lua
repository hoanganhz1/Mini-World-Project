G_V3LobbyConstants = {}
G_V3LobbyConstants.EUIAttrMapper = {
  MainLobby = {
    uiType = G_V2LobbyConstants.EUIType.MainLobby,
    displayLobbyEnter = false,
    isLobby = true,
    uiName = "LobbyMain",
    ctrlClass = "MainV2LobbyCtrl",
    viewClass = "MainV3LobbyView",
    modelClass = "MainV2LobbyModel",
    resPath = "miniui/miniworld/mainv3lobby",
    submoduleRootPath = "ui://mainv3lobby",
    bgResPath = "ui/mobile/texture0/bigtex/bg_hall_mi2.jpg"
  },
  MainLobbyActivity = {
    uiType = G_V2LobbyConstants.EUIType.MainLobbyActivity,
    uiName = "MainV3Activity",
    ctrlClass = "MainV2ActivityCtrl",
    viewClass = "MainV3ActivityView",
    modelClass = "MainV3ActivityModel"
  },
  Survival = {
    uiName = "btn_survival",
    picPath = "ui/mobile/texture0/bigtex/img_board_start.png",
    modelPath = "ui/models/selrole1.omod"
  },
  MultiPlayer = {
    uiName = "btn_multiplayer",
    picPath = "ui/mobile/texture0/bigtex/img_board_online.png",
    modelPath = "ui/models/selrole2.omod"
  },
  SocialHall = {
    uiName = "btn_community",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:JumpByConfig()
    end,
    remotePicKey = "MiniLobbyHomePicture_cache",
    getRemotePicPath = function()
      if not ns_shop_config2 or not ns_shop_config2.HomePicture_url then
        return nil
      end
      local localversion = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
      local checkversion = 0
      if ns_shop_config2.version_min then
        checkversion = GetClientInfo():clientVersionFromStr(ns_shop_config2.version_min)
      end
      if localversion < checkversion then
        return nil
      end
      local HomePicture_url = ns_shop_config2.HomePicture_url
      if ns_shop_config2.HWHomePicture_url then
        local config = Check_IPAndLangs(ns_shop_config2.HWHomePicture_url)
        if config and config.pic then
          HomePicture_url = config.pic
        end
      end
      return HomePicture_url
    end,
    picPath = "ui/mobile/texture0/bigtex/ljdt_qukuaitu04.png"
  },
  MoreGame = {
    uiName = "btn_moregame",
    remotePicKey = "MiniLobbyWorkshopPicture_cache",
    getRemotePicPath = function()
      local defaultPicPath = "ui/mobile/texture0/bigtex/moregame.png"
      if not ns_shop_config2 or not ns_shop_config2.WorkshopPicture_url then
        return defaultPicPath
      end
      local localversion = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
      local checkversion = 0
      if ns_shop_config2.version_min then
        checkversion = GetClientInfo():clientVersionFromStr(ns_shop_config2.version_min)
      end
      if localversion < checkversion then
        return defaultPicPath
      end
      local WorkshopPicture_url = ns_shop_config2.WorkshopPicture_url
      if ns_shop_config2.HWWorkshopPicture_url then
        local config = Check_IPAndLangs(ns_shop_config2.HWWorkshopPicture_url)
        if config and config.pic then
          WorkshopPicture_url = config.pic
        end
      end
      return WorkshopPicture_url
    end,
    picPath = "ui/mobile/texture0/bigtex/moregame.png"
  },
  Profile = {
    uiName = "PlayerProfile.btn_head"
  },
  ActivityNotice = {
    uiName = "btn_white",
    iconName = "icon/icon_zixun"
  },
  Friend = {
    uiName = "btn_icon",
    iconName = "icon/icon_friend"
  },
  Download = {
    uiName = "btn_white",
    iconName = "icon/icon_download"
  },
  Setting = {
    uiName = "btn_white",
    iconName = "icon/icon_setup"
  },
  BP = {
    uiName = "btn_icon",
    iconName = "icon/icon_battlepass",
    jumpTo = function(_param)
      if threadpool.running then
        G_MainLobbyJumpUtils:openBP(_param)
      else
        threadpool:work(function()
          G_MainLobbyJumpUtils:openBP(_param)
        end)
      end
    end
  },
  MiniCoin = {
    uiType = G_V2LobbyConstants.EUIType.MiniCoin,
    uiName = "MiniCoin.btn_add",
    jumpTo = function()
      G_MainLobbyJumpUtils:doAddMiniCoin()
    end
  },
  MiniBean = {
    uiType = G_V2LobbyConstants.EUIType.MiniBean,
    uiName = "MiniBean.btn_add",
    jumpTo = function()
      G_MainLobbyJumpUtils:doAddMiniBean()
    end
  },
  MiniPoint = {
    uiType = G_V2LobbyConstants.EUIType.MiniPoint,
    uiName = "MiniPoint.btn_add",
    jumpTo = function()
      G_MainLobbyJumpUtils:doAddMiniPoint()
    end
  },
  HomeFruit = {
    uiName = "btn_icon",
    iconName = "icon/icon_homefruit",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openHomeLand(_param, false)
    end
  },
  HomeLand = {
    uiName = "btn_icon",
    iconName = "icon/icon_gardenscene",
    jumpTo = function(_param)
      G_MainLobbyJumpUtils:openHomeLand(_param, true)
    end
  },
  Welfare = {
    uiName = "btn_icon",
    iconName = "icon/icon_gift",
    jumpTo = function(_param)
      local miniUIManager = GetInst("MiniUIManager")
      miniUIManager:OpenUI("activity_center", "miniui/miniworld/activity_center", "activityCenterMainPageAutoGen")
    end
  },
  Shop = {
    uiName = "btn_icon",
    iconName = "icon/icon_shop"
  },
  Email = {
    uiName = "btn_icon",
    iconName = "icon/icon_xinjian"
  }
}
G_V2LobbyConstants.ActivityBarHook = {}
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.ActivityBar] = G_V2LobbyConstants.EUIType.ActivityBar
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.EmailBinding] = G_V2LobbyConstants.EUIType.EmailBinding
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.PvpMatch] = G_V2LobbyConstants.EUIType.PvpMatch
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.TotalMatch] = G_V2LobbyConstants.EUIType.TotalMatch
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.Vote] = G_V2LobbyConstants.EUIType.Vote
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.NoviceTask] = G_V2LobbyConstants.EUIType.NoviceTask
G_V2LobbyConstants.ActivityBarHook[G_V2LobbyConstants.EUIType.Comeback] = G_V2LobbyConstants.EUIType.Comeback
G_V3LobbyConstants.MainModuleBtns = {
  G_V2LobbyConstants.EUIType.Survival,
  G_V2LobbyConstants.EUIType.MultiPlayer,
  G_V2LobbyConstants.EUIType.MoreGame,
  G_V2LobbyConstants.EUIType.SocialHall,
  G_V2LobbyConstants.EUIType.Profile,
  G_V2LobbyConstants.EUIType.MiniCoin,
  G_V2LobbyConstants.EUIType.MiniBean,
  G_V2LobbyConstants.EUIType.MiniPoint
}
G_V3LobbyConstants.SubModuleBtns = {
  G_V2LobbyConstants.EUIType.Setting,
  G_V2LobbyConstants.EUIType.ActivityNotice
}
G_V3LobbyConstants.DynamicComponent = {}
G_V3LobbyConstants.SubModuleDict = {}
G_V3LobbyConstants.SubModuleDict.Module1 = {
  G_V2LobbyConstants.EUIType.Setting,
  G_V2LobbyConstants.EUIType.Download,
  G_V2LobbyConstants.EUIType.ActivityNotice
}
G_V3LobbyConstants.SubModuleDict.Module2 = {
  G_V2LobbyConstants.EUIType.BP,
  G_V2LobbyConstants.EUIType.Friend,
  G_V2LobbyConstants.EUIType.Shop
}
G_V3LobbyConstants.SubModuleDict.Module3 = {
  G_V2LobbyConstants.EUIType.Email,
  G_V2LobbyConstants.EUIType.Welfare
}
