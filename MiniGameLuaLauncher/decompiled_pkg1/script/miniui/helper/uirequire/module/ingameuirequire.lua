local InGameUIRequire = Class("InGameUIRequire")

function InGameUIRequire:Init()
end

function InGameUIRequire:GetStartUpRequires()
  return nil
end

function InGameUIRequire:GetStartLoadingRequires()
  return nil
end

function InGameUIRequire:GetEnterLobbyRequires()
  return nil
end

function InGameUIRequire:GetMapLoadingRequires()
  local list = {
    "miniui/module/cloudVipKickoff/CloudVipKickoffDataMgr.lua",
    "miniui/module/BattleEndFriendList/BattleEndFriendListGData.lua",
    "miniui/module/BotConversationsFrame/BotConversationsMgr.lua",
    "miniui/module/activity/timeLimited/Act_66/IceFieldHomePageInterface.lua",
    "miniui/module/activity/timeLimited/Act_66/IceFieldHomePageService.lua",
    "miniui/module/activity/timeLimited/Act_66/IceFieldHomePageData.lua",
    "miniui/module/activity/timeLimited/Act_66/IceFieldHomePageRedPointCtrl.lua",
    "miniui/module/NewFramework/RecruitMain/RecruitDataService.lua",
    "miniui/module/activity/helper/ActivityUtil.lua",
    "miniui/module/activity/helper/ActLocalCfg.lua",
    "miniui/module/activity/helper/ActivityMgr.lua"
  }
  return list
end

function InGameUIRequire:GetUIModuleRequires()
  local list = {
    GameSprayPaint = "miniui/module/GameSprayPaint",
    main_camera = "miniui/module/main_camera",
    main_postcard = "miniui/module/main_postcard",
    main_share = "miniui/module/main_share",
    BattleEndFriendList = "miniui/module/BattleEndFriendList",
    Comp_Game02 = "miniui/module/cloudVipKickoff/Comp_Game02",
    Comp_room02 = "miniui/module/cloudVipKickoff/Comp_room02",
    Comp_room01 = "miniui/module/cloudVipKickoff/Comp_room01",
    Comp_Game03 = "miniui/module/cloudVipKickoff/Comp_Game03",
    Comp_Game01 = "miniui/module/cloudVipKickoff/Comp_Game01",
    Comp_chat02 = "miniui/module/cloudVipKickoff/Comp_chat02",
    Comp_chat01 = "miniui/module/cloudVipKickoff/Comp_chat01",
    GameSettlement = "miniui/module/GameSettlement",
    BotConversationsFrame = "miniui/module/BotConversationsFrame",
    MapTransitionInGame = "miniui/module/ingame_maptransition"
  }
  return list
end

function InGameUIRequire:GetUIModuleExtraRequires()
  local list = {
    BattleEndFriendList = {
      "miniui/module/BattleEndFriendList/BattleEndFriendListGData.lua"
    }
  }
  return list
end
