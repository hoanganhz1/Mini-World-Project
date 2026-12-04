_G.uiDisplayStatisticsList = {
  RoomFrame = {
    sceneId = "10",
    cardId = "MINI_MUTIPLAYERLOBBY_TOP_1",
    standby1 = "mini_mutiplayerlobby"
  },
  MiniWorksFrame = {
    sceneId = "3",
    cardId = "MINI_WORKSHOP_TOP_1",
    standby1 = "mini_workshop"
  },
  LobbyFrame = {
    sceneId = "4",
    cardId = "MINI_ARCHIVEMAP_MANAGEMAP_1",
    standby1 = "mini_gameopen"
  },
  lobbyMapArchiveList = {
    sceneId = "4",
    cardId = "MINI_ARCHIVEMAP_MANAGEMAP_1",
    standby1 = "mini_gameopen"
  },
  PlayerExhibitionCenter = {
    sceneId = "7",
    cardId = "PERSONAL_INFO_TOP",
    standby1 = "mini_person_info"
  },
  MiniLobbyFrame = {
    sceneId = "9999",
    cardId = "MINI_HOMEPAGE_TOP_1",
    standby1 = "mini_homepage"
  },
  MiniLobbyEx = {
    sceneId = "9999",
    cardId = "MINI_HOMEPAGE_TOP_1",
    standby1 = "mini_homepage"
  },
  mainAutoGen = {
    sceneId = "1",
    cardId = "MINI_HOMEPAGE_TOP_1",
    standby1 = "1"
  },
  Shop = {
    sceneId = "22",
    cardId = "SHOP_TOP",
    standby1 = "mini_shop"
  }
}
_G.uiDisplayStatisticsListNew = {
  DeveloperEditScriptItem = {
    sceneId = "5002",
    cardId = "DEVELOPER_TOOLS_SCRIPT",
    standby1 = "developer_tools_script"
  },
  DevToolsTabTypeBoxDevEditTrigger = {
    sceneId = "5001",
    cardId = "TRIGGER",
    standby1 = "developer_tools_trigger"
  },
  DevToolsTabTypeBoxBasicSettings = {
    sceneId = "5001",
    cardId = "BASIC",
    standby1 = "developer_tools_basic"
  }
}

function UIDisplayStatisticsSetExtraData(uiName, data)
  if uiDisplayStatisticsList[uiName] then
    uiDisplayStatisticsList[uiName].extraData = data
  end
end

function UIDisplayStatisticsUpdateParam(uiName, key, value)
  if uiName and key and uiDisplayStatisticsList[uiName] then
    uiDisplayStatisticsList[uiName][key] = value or ""
  end
end

function UIDisplayStatisticsUpdateParamForPlayerCenter(isMine)
  local uiName = "PlayerExhibitionCenter"
  if isMine then
    UIDisplayStatisticsUpdateParam(uiName, "sceneId", "7")
    UIDisplayStatisticsUpdateParam(uiName, "cardId", "PERSONAL_INFO_TOP")
    UIDisplayStatisticsUpdateParam(uiName, "standby1", "mini_person_info")
  else
    UIDisplayStatisticsUpdateParam(uiName, "sceneId", "43")
    UIDisplayStatisticsUpdateParam(uiName, "cardId", "PLAYER_INFO_TOP")
    UIDisplayStatisticsUpdateParam(uiName, "standby1", "mini_player_info")
  end
end
