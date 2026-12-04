G_V4LobbyConstants = {}
G_V4LobbyConstants.EUIAttrMapper = {
  MainLobby = {
    uiType = G_V2LobbyConstants.EUIType.MainLobby,
    displayLobbyEnter = false,
    isLobby = true,
    uiName = "LobbyMain",
    ctrlClass = "MainV2LobbyCtrl",
    viewClass = "MainV4LobbyView",
    modelClass = "MainV2LobbyModel",
    resPath = "miniui/miniworld/mainv4lobby",
    submoduleRootPath = "ui://mainv4lobby",
    bgResPath = "ui/mobile/texture0/bigtex/bg_hall_mi.jpg"
  },
  MainLobbyActivity = {
    uiType = G_V2LobbyConstants.EUIType.MainLobbyActivity,
    uiName = "MainV4Activity",
    ctrlClass = "MainV2ActivityCtrl",
    viewClass = "MainV4ActivityView",
    modelClass = "MainV4ActivityModel"
  },
  Survival = {
    uiName = "btn_survival"
  },
  MultiPlayer = {
    uiName = "btn_multiplayer"
  },
  SocialHall = {
    uiName = "btn_community"
  },
  MoreGame = {
    uiName = "btn_moregame"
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
    iconName = "icon/icon_download_h"
  },
  Setting = {
    uiName = "btn_white",
    iconName = "icon/icon_setup"
  },
  BP = {
    uiName = "btn_icon",
    iconName = "icon/icon_Pleasure",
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
    iconName = "icon/ico_xinjian"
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
G_V4LobbyConstants.MainModuleBtns = {
  G_V2LobbyConstants.EUIType.Survival,
  G_V2LobbyConstants.EUIType.MultiPlayer,
  G_V2LobbyConstants.EUIType.MoreGame,
  G_V2LobbyConstants.EUIType.SocialHall,
  G_V2LobbyConstants.EUIType.Profile,
  G_V2LobbyConstants.EUIType.MiniCoin,
  G_V2LobbyConstants.EUIType.MiniBean,
  G_V2LobbyConstants.EUIType.MiniPoint
}
G_V4LobbyConstants.SubModuleBtns = {
  G_V2LobbyConstants.EUIType.Setting,
  G_V2LobbyConstants.EUIType.ActivityNotice
}
G_V4LobbyConstants.SubModuleDict = {}
G_V4LobbyConstants.SubModuleDict.Module1 = {
  G_V2LobbyConstants.EUIType.Email,
  G_V2LobbyConstants.EUIType.Friend
}
G_V4LobbyConstants.SubModuleDict.Module2 = {}
G_V4LobbyConstants.SubModuleDict.Module3 = {
  G_V2LobbyConstants.EUIType.Setting,
  G_V2LobbyConstants.EUIType.Download,
  G_V2LobbyConstants.EUIType.ActivityNotice
}
G_V4LobbyConstants.SubModuleDict.Module4 = {
  G_V2LobbyConstants.EUIType.Shop
}
