local TeamUpUIRequire = Class("TeamUpUIRequire")

function TeamUpUIRequire:Init()
end

function TeamUpUIRequire:GetStartUpRequires()
  local list = {
    "miniui/module/TeamVocie/TeamVocieManage.lua",
    "miniui/module/TeamupHelper/TeamupService.lua",
    "miniui/module/TeamupHelper/TeamupInterface.lua"
  }
  return list
end

function TeamUpUIRequire:GetStartLoadingRequires()
  return nil
end

function TeamUpUIRequire:GetEnterLobbyRequires()
  return nil
end

function TeamUpUIRequire:GetMapLoadingRequires()
  return nil
end

function TeamUpUIRequire:GetUIModuleRequires()
  local list = {
    TeamupMain = "miniui/module/TeamupMain",
    TeamupFriendlist = "miniui/module/TeamupFriendlist",
    TeamupChat = "miniui/module/TeamupChat",
    TeamupArchiveSelector = "miniui/module/TeamupArchiveSelector",
    TeamupMin = "miniui/module/TeamupMin",
    TeamupMsgBox = "miniui/module/TeamupMsgBox",
    TeamVocieNewbieGuide = "miniui/module/TeamVocie/TeamVocieNewbieGuide",
    common_invite = "miniui/module/common_invite"
  }
  return list
end

function TeamUpUIRequire:GetUIModuleExtraRequires()
  local list = {
    TeamupMain = {
      "miniui/module/TeamupHelper/TeamupGuideService.lua",
      "miniui/module/TeamupChat/TeamupChatDataManager.lua"
    },
    TeamupChat = {
      "miniui/module/TeamupChat/TeamupChatDataManager.lua"
    },
    TeamupMin = {
      "miniui/module/TeamupHelper/TeamupGuideService.lua",
      "miniui/module/TeamupChat/TeamupChatDataManager.lua"
    }
  }
  return list
end
