local function _DebugGuideLog(...)
  DebugGuideLog("GuideConstants", ...)
end

EGuideScene = {
  CreateRole = "CreateRole",
  Lobby = "Lobby",
  MultiLobby = "MultiLobby",
  Single = "Single",
  MoreGame = "MoreGame",
  SingleCreateWorld = "SingleCreateWorld"
}
EGuideU1 = {
  Finger = "Finger",
  PopupDialog = "PopupDialog",
  Bubble = "Bubble",
  ClickArea = "ClickArea",
  Mask = "Mask",
  MapTypePopupDialog = "MapTypePopupDialog",
  Talk = "Talk",
  DeepLink = "DeepLink",
  Dialog = "Dialog",
  Unlock = "Unlock",
  DownLoadTips = "DownLoadTips",
  Skip = "Skip"
}
EGuideComponentIndex = {
  Finger = {Default = "Default"},
  PopupDialog = {Default = "Default"},
  Bubble = {
    Default = "Default",
    Style1 = "Style1",
    Style2 = "Style2",
    Style3 = "Style3",
    Style4 = "Style4",
    Style5 = "Style5"
  },
  ClickArea = {Default = "Default"},
  Mask = {Default = "Default"},
  MapTypePopupDialog = {Default = "Default"},
  Talk = {Default = "Default"},
  Dialog = {Default = "Default"},
  Unlock = {
    Default = "Default",
    Style1 = "Style1",
    Style2 = "Style2"
  },
  Skip = {Default = "Default"}
}
EGuideAction = {
  LeaveMultiLobbyWithoutEnterGame = "LeaveMultiLobbyWithoutEnterGame"
}
EEntrance = {
  Single_to_MultiGame = "Single_to_MultiGame",
  Single_to_SingleGame = "Single_to_SingleGame",
  Multi_to_MultiGame = "Multi_to_MultiGame",
  Multi_to_SingleGame = "Multi_to_SingleGame",
  Miniwork_to_SingleGame = "Miniwork_to_SingleGame",
  Miniwork_to_MultiGame = "Miniwork_to_MultiGame",
  Other = "Other",
  CreateRole_to_SingleAdvGame = "CreateRole_to_SingleAdvGame",
  CreateRole_to_SingleCreateGame = "CreateRole_to_SingleCreateGame",
  CreateRole_to_MultiGame = "CreateRole_to_MultiGame"
}
EGuideId = {
  CreateRole_Talk_All = 10,
  CreateRole_Dialog = 20,
  Archive_Focus_CreateMap = 300,
  Archive_Popup_All = 301,
  Archive_Bubble_MyMap = 310,
  Archive_Bubble_CreateMap = 320,
  Archive_Bubble_Close = 330,
  Archive_Dialog_V2 = 340,
  Archive_Focus_CreateMap_V2 = 341,
  Archive_Unlock_MyMap_V2 = 342,
  Archive_Focus_MyMap_V2 = 343,
  Archive_Focus_MyMap_Exit_V2 = 344,
  Archive_Focus_CreateMap_Exit_V2 = 345,
  Archive_Focus_DownloadMap_V2 = 346,
  Archive_Focus_CreateType_V2 = 500,
  Archive_Focus_StartGame_V2 = 501,
  Lobby_Focus_Archive = 101,
  Lobby_Focus_Multi = 100,
  Lobby_Deeplink = 102,
  Lobby_Bubble_Archive = 103,
  Lobby_Bubble_Multi = 104,
  Lobby_LouBubble_Homeland = 105,
  Lobby_LouBubble_SocialHall = 106,
  Lobby_Dialog_V2 = 110,
  Lobby_Focus_Archive_V2 = 111,
  Lobby_Focus_Multi_V2 = 112,
  Lobby_Focus_Moregame_V2 = 113,
  Lobby_Unlock_Archive_V2 = 121,
  Lobby_Unlock_Multi_V2 = 122,
  Lobby_Unlock_Moregame_V2 = 123,
  Multi_Focus_MapCard = 200,
  Multi_Popup_All = 201,
  Multi_Focus_QuickJoin = 202,
  Multi_ForceFocus_QuickJoin = 203,
  Multi_Dialog_V2 = 210,
  Multi_Focus_MapCard_V2 = 211,
  Multi_Focus_SmallGame_V2 = 212,
  Multi_Unlock_Recent_V2 = 213,
  Multi_Focus_Recent_V2 = 214,
  Multi_Focus_CreateRoom_V2 = 215,
  MoreGame_Dialog_V2 = 900,
  MoreGame_Tips_V2 = 901
}
GuideLogTag = {
  LoadGuideConfigFile = "[LoadGuideConfigFile]",
  LoadGuideConfig = "[LoadGuideConfig]",
  UpdateGuideRecommendMaps = "[UpdateGuideRecommendMaps]"
}
GUIDE_OPEN_COMPONENT_LOG = false
GUIDE_ENABLE = true
