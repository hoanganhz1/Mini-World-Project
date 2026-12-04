local MiniWorksUIRequire = Class("MiniWorksUIRequire")

function MiniWorksUIRequire:Init()
end

function MiniWorksUIRequire:GetStartUpRequires()
  return nil
end

function MiniWorksUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/Report/ReportManager.lua",
    "miniui/module/commentSystem/CommentSystemService.lua",
    "miniui/module/commentSystem/CommentSystemInterface.lua",
    "miniui/module/commentSystemNew/CommentSystemServiceNew.lua",
    "miniui/module/commentSystemNew/CommentSystemInterfaceNew.lua",
    "miniui/module/commentSystemNew/GameTimeLenthReport.lua"
  }
  return list
end

function MiniWorksUIRequire:GetEnterLobbyRequires()
  return nil
end

function MiniWorksUIRequire:GetMapLoadingRequires()
  return nil
end

function MiniWorksUIRequire:GetUIModuleRequires()
  local list = {
    Report = "miniui/module/Report",
    SearchPlatform = "miniui/module/SearchPlatform",
    MapCommentMainPage = "miniui/module/commentSystem/mapCommentMainPage",
    MapComment = "miniui/module/commentSystem/mapComment",
    FriendSearch = "miniui/module/commentSystem/subpage/FriendSearch",
    MakeComment = "miniui/module/commentSystem/subpage/MakeComment",
    IndependentPage = "miniui/module/commentSystem/independentPage",
    IndependentPageNew = "miniui/module/commentSystemNew/independentPage",
    MapCommentMainPageNew = "miniui/module/commentSystemNew/mapCommentMainPage",
    MapCommentNew = "miniui/module/commentSystemNew/mapComment",
    FriendSearchNew = "miniui/module/commentSystemNew/subpage/FriendSearch",
    MakeCommentNew = "miniui/module/commentSystemNew/subpage/MakeComment",
    NewMiniworks = "miniui/module/newMiniworks",
    MapShield = "miniui/module/mapShield"
  }
  return list
end

function MiniWorksUIRequire:GetUIModuleExtraRequires()
  return nil
end
