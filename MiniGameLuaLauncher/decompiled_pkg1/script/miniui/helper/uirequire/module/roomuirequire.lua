local RoomUIRequire = Class("RoomUIRequire")

function RoomUIRequire:Init()
end

function RoomUIRequire:GetStartUpRequires()
  return nil
end

function RoomUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/CreateServer/CreateServerManager.lua",
    "miniui/module/CreateServer/CreateServer_Server.lua",
    "miniui/module/SvrMapDetail/SvrMapHelper.lua",
    "miniui/module/SvrMapDetail/Comment/SvrCommentSystemInterface.lua",
    "miniui/module/SvrMapDetail/Comment/SvrCommentSystemService.lua",
    "ui/mobile/mvc/multiGameFeatureTable/multiGameFeatureServer.lua",
    "ui/mobile/mvc/multiGameFeatureTable/multiGameFeatureMgr.lua",
    "ui/mobile/mvc/multiGame/multiGameManager.lua",
    "ui/mobile/mvc/multiGameNewAndRank/MultiGameNewAndRankServer.lua",
    "mgrs/ConfigLoader/MultiGameRankLoader.lua"
  }
  return list
end

function RoomUIRequire:GetEnterLobbyRequires()
  return nil
end

function RoomUIRequire:GetMapLoadingRequires()
  return nil
end

function RoomUIRequire:GetUIModuleRequires()
  local list = {
    CreateServer = "miniui/module/CreateServer",
    CreateServer_Default = "miniui/module/CreateServer_Default",
    CreateServer_Management = "miniui/module/CreateServer_Management",
    CreateServer_Info = "miniui/module/CreateServer_Info",
    CreateServer_BaseSetting = "miniui/module/CreateServer_BaseSetting",
    CreateServer_PlayerSetting = "miniui/module/CreateServer_PlayerSetting",
    CreateServer_Archive = "miniui/module/CreateServer_Archive",
    CreateServer_Status = "miniui/module/CreateServer_Status",
    CreateServer_notice = "miniui/module/CreateServer_notice",
    CreateServer_Rename = "miniui/module/CreateServer_Rename",
    SvrMapDetail = "miniui/module/SvrMapDetail",
    SvrMapComment = "miniui/module/SvrMapDetail/Comment",
    v2GameFeature = "ui/mobile/mvc/multiGameFeatureTable/featureV2View",
    multiGameFeature = "ui/mobile/mvc/multiGameFeatureTable/featureView"
  }
  return list
end

function RoomUIRequire:GetUIModuleExtraRequires()
  local list = {
    multiGame = {
      "ui/mobile/mvc/multiGame/multiGameCtrl.lua",
      "ui/mobile/mvc/multiGame/multiGameModel.lua",
      "ui/mobile/mvc/multiGame/multiGameView.lua",
      "ui/mobile/mvc/multiGame/multiGameAutoGen.lua",
      "ui/mobile/mvc/multiGameNewAndRank/MultiGameNewCtrl.lua",
      "ui/mobile/mvc/multiGameNewAndRank/MultiGameNewView.lua",
      "ui/mobile/mvc/multiGameRecent/multiGameRecentCtrl.lua",
      "ui/mobile/mvc/multiGameRecent/multiGameRecentView.lua",
      "ui/mobile/mvc/multiGameNewAndRank/MultiGameRankCtrl.lua",
      "ui/mobile/mvc/multiGameNewAndRank/MultiGameRankModel.lua",
      "ui/mobile/mvc/multiGameNewAndRank/MultiGameRankView.lua",
      "ui/mobile/mvc/multiGameMapTable/multiGameMapCtrl.lua",
      "ui/mobile/mvc/multiGameRoomTable/multiGameRoomCtrl.lua"
    }
  }
  return list
end
