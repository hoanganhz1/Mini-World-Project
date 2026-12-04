local ContentDevelopmentUIRequire = Class("ContentDevelopmentUIRequire")

function ContentDevelopmentUIRequire:Init()
end

function ContentDevelopmentUIRequire:GetStartUpRequires()
  local list = {
    "miniui/module/ContentDevelopment/mapKindMgr/MapKindMgr.lua"
  }
  return list
end

function ContentDevelopmentUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/ContentDevelopment/miniworks/MiniWorksMainInterface.lua",
    "miniui/module/ContentDevelopment/miniworks/MiniWorksMainService.lua",
    "miniui/module/ContentDevelopment/musicclub/clubMain/clubMainManager.lua",
    "miniui/module/ContentDevelopment/musicclub/QQMusicClubInterface.lua",
    "miniui/module/ContentDevelopment/createRoom/CreateRoomChoice.lua",
    "miniui/module/ContentDevelopment/createRoom/CreateRoomInteface.lua",
    "miniui/module/ContentDevelopment/createRoomNew/CreateRoomChoiceNew.lua",
    "miniui/module/ContentDevelopment/createRoomNew/PreinstallRoomNameMgrNew.lua",
    "miniui/module/ContentDevelopment/share/shareInterface.lua",
    "miniui/module/ContentDevelopment/MessageBox/MessageBoxInterface.lua",
    "miniui/module/ContentDevelopment/TeamupPreSetMain/TeamupPreSetService.lua",
    "miniui/module/ContentDevelopment/creationCenter/CreationCenterInterface.lua",
    "miniui/module/ContentDevelopment/GameHall/RecentlyPlayed/RecentlyDataManager.lua",
    "miniui/module/ContentDevelopment/CommonMgr/MapPlayTimeMgr.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallDefaultCfg.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallToolInterface.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallCacheManager.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallSpreadManager.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallBannerManager.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallDataManager.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallMergeReport.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentCfgTemplate.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentCfgHome.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentSubCfgTemplate.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentSubCfgMap.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentSubCfgRoom.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentSubCfgHotRankMap.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentSubCfgSelectedMap.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentSubCfgTopic.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentSubCfgActivity.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/GameHallContentSubCfgLittleGameMap.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/CompContenItemAdapterBase.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/CompContentHorItemAdapter.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/CompContentRoomItemAdapter.lua",
    "miniui/module/ContentDevelopment/GameHall/GameHallContentPage/CompContentTopicItemAdapter.lua",
    "miniui/module/ContentDevelopment/PlayerInfoCard/PlayerInfoCardMgr.lua",
    "miniui/module/ContentDevelopment/creationCenter/MapFileParseInterface.lua",
    "miniui/module/ContentDevelopment/creationCenter/CreationCenterDataMgr.lua",
    "miniui/module/ContentDevelopment/creationCenter/CreationCenterHome/CreationCenterHomeService.lua",
    "miniui/module/ContentDevelopment/creationCenter/CreatorComments/CreatorCommentsService.lua",
    "miniui/module/ContentDevelopment/creationCenter/CreatorTasks/CreatorTasksService.lua",
    "miniui/module/ContentDevelopment/creationCenter/CreationCenterDataCenter/DataCenterService.lua",
    "miniui/module/ContentDevelopment/creationCenter/CreationCenterGuide/CreationCenterGuideService.lua",
    "miniui/module/ContentDevelopment/InspireDataService/InspireDataService.lua",
    "miniui/module/ContentDevelopment/ExitGameMenu/ExitGameMenuInterface.lua",
    "miniui/module/ContentDevelopment/MapBindTags/MapBindTagsInterface.lua",
    "miniui/module/ContentDevelopment/ExitGameMenu/TriggerMapInteractiveInterFace.lua",
    "miniui/module/ContentDevelopment/RaceSystem/RaceSystemInterface.lua",
    "miniui/module/ContentDevelopment/RaceSystem/RaceSystemServer.lua",
    "miniui/module/ContentDevelopment/RaceSystem/SelectRace/SelectRaceService.lua",
    "miniui/module/ContentDevelopment/NationalCreateFestival/NationalCreateFestivalMgr.lua",
    "miniui/module/ContentDevelopment/NationalCreateFestival/NationalCreateFestivalService.lua"
  }
  return list
end

function ContentDevelopmentUIRequire:GetEnterLobbyRequires()
  local list = {
    "miniui/module/ContentDevelopment/share/MapAndMiniBeansShare/MapAndMiniBeansShareModel.lua"
  }
  return list
end

function ContentDevelopmentUIRequire:GetMapLoadingRequires()
  return nil
end

function ContentDevelopmentUIRequire:GetUIModuleRequires()
  local list = {
    SocialRoomDetail = "miniui/module/ContentDevelopment/SocialRoomDetail",
    SocialRoomSimple = "miniui/module/ContentDevelopment/SocialRoomDetail",
    SimpleCreateTeamBox = "miniui/module/ContentDevelopment/SimpleCreateTeamBox",
    FullGuideTmmTip = "miniui/module/ContentDevelopment/FullGuideTmmTip",
    ArchiveInfoDetail = "miniui/module/ContentDevelopment/ArchiveInfoDetail",
    RoomDetail = "miniui/module/ContentDevelopment/RoomDetail",
    MapDescShare = "miniui/module/ContentDevelopment/share/MapDescShare",
    MapAndMiniBeansShare = "miniui/module/ContentDevelopment/share/MapAndMiniBeansShare",
    FullMapDescShare = "miniui/module/ContentDevelopment/share/FullMapDescShare",
    FullMapAndMiniBeansShare = "miniui/module/ContentDevelopment/share/FullMapAndMiniBeansShare",
    MiniWorksDetails = "miniui/module/ContentDevelopment/miniworks/MiniWorksDetails",
    NewMiniWorksDetails = "miniui/module/ContentDevelopment/miniworks/NewMiniWorksDetails",
    MiniWorksTopics = "miniui/module/ContentDevelopment/miniworks/MiniWorksTopics",
    NewMiniWorksTopics = "miniui/module/ContentDevelopment/miniworks/NewMiniWorksTopics",
    MiniWorksTopicList = "miniui/module/ContentDevelopment/miniworks/MiniWorksTopicList",
    NewMiniWorksMain = "miniui/module/ContentDevelopment/miniworks/NewMiniWorksMain",
    NewMiniWorksMainV2 = "miniui/module/ContentDevelopment/miniworks/NewMiniWorksMainV2",
    MapUploadDetails = "miniui/module/ContentDevelopment/mapupload/MapUploadDetails",
    clubMain = "miniui/module/ContentDevelopment/musicclub/clubMain",
    ScoreRankMain = "miniui/module/ContentDevelopment/ScoreRankMain",
    RoomArchive = "miniui/module/ContentDevelopment/createRoom/roomArchive",
    NewCreateRoom = "miniui/module/ContentDevelopment/createRoom/createRoom",
    RoomArchiveNew = "miniui/module/ContentDevelopment/createRoomNew/roomArchiveNew",
    NewCreateRoomNew = "miniui/module/ContentDevelopment/createRoomNew/createRoomNew",
    MessageBox = "miniui/module/ContentDevelopment/MessageBox",
    TeamupPreSetMain = "miniui/module/ContentDevelopment/TeamupPreSetMain",
    localTestTool = "miniui/module/ContentDevelopment/localTestTool",
    WorksManage = "miniui/module/ContentDevelopment/creationCenter/WorksManage",
    RecentlyPlayed = "miniui/module/ContentDevelopment/GameHall/RecentlyPlayed",
    TopicMaps = "miniui/module/ContentDevelopment/GameHall/TopicMaps",
    CreationTip = "miniui/module/ContentDevelopment/CreationTip",
    GameHallMain = "miniui/module/ContentDevelopment/GameHall/GameHallMain",
    GameHallContentPage = "miniui/module/ContentDevelopment/GameHall/GameHallContentPage",
    GameHallCompComList = "miniui/module/ContentDevelopment/GameHall/GameHallContentPage",
    PlayerInfoCard = "miniui/module/ContentDevelopment/PlayerInfoCard",
    CreationCenterMain = "miniui/module/ContentDevelopment/creationCenter/CreationCenterMain",
    CreationCenterHome = "miniui/module/ContentDevelopment/creationCenter/CreationCenterHome",
    CreationCenterWorks = "miniui/module/ContentDevelopment/creationCenter/CreationCenterWorks",
    CreatorComments = "miniui/module/ContentDevelopment/creationCenter/CreatorComments",
    CreatorTasks = "miniui/module/ContentDevelopment/creationCenter/CreatorTasks",
    CommentReply = "miniui/module/ContentDevelopment/creationCenter/CommentReply",
    CreatorInterests = "miniui/module/ContentDevelopment/creationCenter/CreatorInterests",
    TaskAward = "miniui/module/ContentDevelopment/creationCenter/TaskAward",
    TaskHelp = "miniui/module/ContentDevelopment/creationCenter/TaskHelp",
    DataCenterMain = "miniui/module/ContentDevelopment/creationCenter/CreationCenterDataCenter/DataCenterMain",
    DataCenterWorkDetail = "miniui/module/ContentDevelopment/creationCenter/CreationCenterDataCenter/DataCenterWorkDetail",
    CreationCenterGuide = "miniui/module/ContentDevelopment/creationCenter/CreationCenterGuide",
    CreatorTemplate = "miniui/module/ContentDevelopment/creationCenter/CreatorTemplate",
    WorksDetail = "miniui/module/ContentDevelopment/creationCenter/WorksDetail",
    ExitGameMenu = "miniui/module/ContentDevelopment/ExitGameMenu",
    ShareMapSelectTag = "miniui/module/ContentDevelopment/MapBindTags/ShareMapSelectTag",
    TagMaps = "miniui/module/ContentDevelopment/MapBindTags/TagMaps",
    collectFrom = "miniui/module/ContentDevelopment/ExitGameMenu/collectFrom",
    thumbupFrom = "miniui/module/ContentDevelopment/ExitGameMenu/thumbupFrom",
    RaceSystemMain = "miniui/module/ContentDevelopment/RaceSystem/RaceSystemMain",
    hall = "miniui/module/ContentDevelopment/RaceSystem/hall",
    raceDetailMain = "miniui/module/ContentDevelopment/RaceSystem/themeRace/raceDetailMain",
    raceThemeMain = "miniui/module/ContentDevelopment/RaceSystem/themeRace/raceThemeMain",
    raceContributionMain = "miniui/module/ContentDevelopment/RaceSystem/themeRace/raceContributionMain",
    SelectRace = "miniui/module/ContentDevelopment/RaceSystem/SelectRace",
    NationalCreateFestival = "miniui/module/ContentDevelopment/NationalCreateFestival"
  }
  return list
end

function ContentDevelopmentUIRequire:GetUIModuleExtraRequires()
  local list = {
    NewMiniWorksMain = {
      "miniui/module/ContentDevelopment/miniworks/MiniWorksMainInterface.lua",
      "miniui/module/ContentDevelopment/miniworks/MiniWorksMainService.lua"
    },
    NewMiniWorksMainV2 = {
      "miniui/module/ContentDevelopment/miniworks/MiniWorksMainInterface.lua",
      "miniui/module/ContentDevelopment/miniworks/MiniWorksMainService.lua"
    },
    clubMain = {
      "miniui/module/ContentDevelopment/musicclub/clubMain/clubMainManager.lua",
      "miniui/module/ContentDevelopment/musicclub/QQMusicClubInterface.lua"
    },
    CreationTip = {
      "miniui/module/ContentDevelopment/CreationTip/CreationTipMgr.lua"
    }
  }
  return list
end
