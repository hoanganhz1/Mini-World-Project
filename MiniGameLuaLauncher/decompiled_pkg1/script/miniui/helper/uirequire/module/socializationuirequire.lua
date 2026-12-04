local SocializationUIRequire = Class("SocializationUIRequire")

function SocializationUIRequire:Init()
end

function SocializationUIRequire:GetStartUpRequires()
  return nil
end

function SocializationUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/SocialHall/Manager/SocialHallDataMgr.lua",
    "miniui/module/SocialHallActivity/SocialHallActivityManager.lua",
    "miniui/module/SocialRoomMatch/SocialRoomMatchService.lua"
  }
  return list
end

function SocializationUIRequire:GetEnterLobbyRequires()
  return nil
end

function SocializationUIRequire:GetMapLoadingRequires()
  return nil
end

function SocializationUIRequire:GetUIModuleRequires()
  local list = {
    SocialHall = "miniui/module/SocialHall",
    SocialHallReward = "ui/mobile/mvc/SocialHallReward",
    SocialHallPuzzle = "ui/mobile/mvc/socialHallPuzzle",
    SocialRoomMatch = "miniui/module/SocialRoomMatch"
  }
  return list
end

function SocializationUIRequire:GetUIModuleExtraRequires()
  local list = {
    SocialHall = {
      "miniui/module/SocialHall/Manager/SocialHallDataMgr.lua"
    }
  }
  return list
end
