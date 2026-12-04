local WorldListUIRequire = Class("WorldListUIRequire")

function WorldListUIRequire:Init()
end

function WorldListUIRequire:GetStartUpRequires()
  local list = {
    "miniui/module/uploadmapv2/UploadMapMgr.lua",
    "miniui/module/uploadmapv2/UploadMapDataHandler.lua"
  }
  return list
end

function WorldListUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/mainv2/mapDetail/NewMapCommonControl.lua",
    "miniui/module/mainv2/maparchivelist/ScrollTextControl.lua",
    "miniui/module/lobby_downloader/MiniUIMiniBaseDownLoaderManager.lua"
  }
  return list
end

function WorldListUIRequire:GetEnterLobbyRequires()
  return nil
end

function WorldListUIRequire:GetMapLoadingRequires()
  return nil
end

function WorldListUIRequire:GetUIModuleRequires()
  local list = {
    MapArchiveList = "miniui/module/mainv2/maparchivelist",
    NewMapDetail = "miniui/module/mainv2/mapDetail",
    CreateCloudArchiveV2 = "ui/mobile/mvc/CloudArchive/CreateCloudArchiveV2",
    FriendCloudArchive = "ui/mobile/mvc/CloudArchive/FriendCloudArchive",
    UnactiveCloudArchive = "ui/mobile/mvc/CloudArchive/UnactiveCloudArchive"
  }
  return list
end

function WorldListUIRequire:GetUIModuleExtraRequires()
  local list = {
    MiniUIDownLoaderMain = {
      "miniui/module/lobby_downloader/MiniUIDownLoaderMain.lua",
      "miniui/module/lobby_downloader/MiniUIDownLoaderView.lua",
      "miniui/module/lobby_downloader/MiniUIDownLoaderModel.lua"
    },
    MiniUIUploadMapPanel = {
      "miniui/module/uploadmapv2/ui/MiniUIUploadMapPanel.lua",
      "miniui/module/uploadmapv2/ui/MiniUIUploadMapPanelModel.lua",
      "miniui/module/uploadmapv2/ui/MiniUIUploadMapPanelView.lua"
    },
    MiniUIUploadMapTips = {
      "miniui/module/uploadmapv2/ui/tips/MiniUIUploadMapTips.lua",
      "miniui/module/uploadmapv2/ui/tips/MiniUIUploadMapTipsView.lua"
    },
    MiniUIUploadMapAskDlg = {
      "miniui/module/uploadmapv2/ui/tips/MiniUIUploadMapAskDlg.lua",
      "miniui/module/uploadmapv2/ui/tips/MiniUIUploadMapAskDlgView.lua"
    },
    LobbyMapArchive_BubbleMain = {
      "miniui/module/lobbyMapArchive/LobbyMapArchive_BubbleMain.lua",
      "miniui/module/lobbyMapArchive/LobbyMapArchive_BubbleModel.lua",
      "miniui/module/lobbyMapArchive/LobbyMapArchive_BubbleView.lua"
    }
  }
  return list
end
