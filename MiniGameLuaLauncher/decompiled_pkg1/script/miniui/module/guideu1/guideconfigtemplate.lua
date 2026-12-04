GuideCommonTemplateStyle = {
  Style_Dialog = "Style_Dialog",
  Style_Focus = "Style_Focus",
  Style_Unlock = "Style_Unlock",
  Style_Mask_Bubble = "Style_Mask_Bubble",
  Style_Mask_Focus = "Style_Mask_Focus",
  Style_Tips = "Style_Tips",
  Style_Deeplink = "Style_Deeplink",
  Style_Bubble = "Style_Bubble",
  Style_ClickMask_Focus = "Style_ClickMask_Focus"
}
GuideStateEvent = {
  Nothing_Func = "Nothing_Func",
  FocusLobby_Func = "FocusLobby_Func",
  CheckGuide_Func = "CheckGuide_Func",
  LockLobby_Func = "LockLobby_Func",
  UnFocusLobby_Func = "UnFocusLobby_Func",
  LockMultiScrollView = "LockMultiScrollView",
  UnLockMultiScrollView = "UnLockMultiScrollView",
  OpenArchive_Func = "OpenArchive_Func",
  OpenMulti_Func = "OpenMulti_Func",
  FinishStep_Func = "FinishStep_Func",
  StartSingleGame_Func = "StartSingleGame_Func",
  EnableMultiRecentTab_Func = "EnableMultiRecentTab_Func",
  DisableMultiRecentTab_Func = "DisableMultiRecentTab_Func",
  AppearLobby_Func = "AppearLobby_Func",
  AppearMultiLobby_Func = "AppearMultiLobby_Func",
  OpenCreateWorld_Func = "OpenCreateWorld_Func",
  StartWorld_Func = "StartWorld_Func",
  CreateMultiRoom_Func = "CreateMultiRoom_Func",
  QuickJoinRoom_Func = "QuickJoinRoom_Func",
  QuickJoinMapCard_Func = "QuickJoinMapCard_Func"
}
GuideStateEventFunc = {
  Nothing_Func = function(stepData)
  end,
  FocusLobby_Func = function(stepData)
    local lobbyUI = MainLobbyMgr:GetLobbyUI()
    if lobbyUI then
      lobbyUI:onGuideFocus(true, stepData)
    end
  end,
  UnFocusLobby_Func = function(stepData)
    local lobbyUI = MainLobbyMgr:GetLobbyUI()
    if lobbyUI then
      lobbyUI:onGuideFocus(false, stepData)
    end
  end,
  CheckGuide_Func = function(stepData)
    GetInst("MiniUIGuideMgr"):U1CheckGuideWhenFinish({
      SceneId = stepData.SceneId
    })
  end,
  LockLobby_Func = function(stepData)
    local lobbyUI = MainLobbyMgr:GetLobbyUI()
    if lobbyUI then
      lobbyUI:lockAllBtn(stepData)
    end
  end,
  OpenArchive_Func = function(stepData)
    MiniLobbyFrameCenterLocalMap_OnClick()
  end,
  OpenMulti_Func = function(stepData)
    MiniLobbyFrameCenterMultiplayer_OnClick()
  end,
  FinishStep_Func = function(stepData, isSkipExitEvent)
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = stepData.SceneId
    }, isSkipExitEvent)
  end,
  StartSingleGame_Func = function(stepData)
    CreateWorldFrameStartBtn_OnClick(function()
      GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
        SceneId = stepData.SceneId
      })
    end)
  end,
  LockMultiScrollView = function(stepData)
    local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
    if not ui then
      return
    end
    if stepData.GuideId == EGuideId.Multi_Focus_MapCard_V2 then
      ui:SetListCardEnabledByPage(false)
    elseif stepData.GuideId == EGuideId.Multi_Focus_SmallGame_V2 then
      ui:SetListCardEnabledByPage(false)
    end
  end,
  UnLockMultiScrollView = function(stepData)
    local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
    if not ui then
      return
    end
    if stepData.GuideId == EGuideId.Multi_Focus_MapCard_V2 then
      ui:SetListCardEnabledByPage(true)
    elseif stepData.GuideId == EGuideId.Multi_Focus_SmallGame_V2 then
      ui:SetListCardEnabledByPage(true)
    end
  end,
  EnableMultiRecentTab_Func = function(stepData)
    DebugGuideLog("\230\152\190\231\164\186\232\129\148\230\156\186\229\164\167\229\142\133\230\156\128\232\191\145\233\161\181\231\173\190")
    local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
    if not ui then
      return
    end
    ui:appearMultiLobbyUI(true, {uiType = "RecentTab"})
    CallGuideStateEventFunc(GuideStateEvent.CheckGuide_Func, stepData)
  end,
  DisableMultiRecentTab_Func = function(stepData)
    DebugGuideLog("\233\154\144\232\151\143\232\129\148\230\156\186\229\164\167\229\142\133\230\156\128\232\191\145\233\161\181\231\173\190")
    local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
    if not ui then
      return
    end
    ui:appearMultiLobbyUI(false, {uiType = "RecentTab"})
  end,
  AppearLobby_Func = function(stepData)
    local autoappear = stepData.param.autoappear
    if not autoappear or type(autoappear) ~= "table" then
      return
    end
    DebugGuideLog("[AppearLobby_Func]\230\152\190\231\164\186\229\164\167\229\142\133\231\155\184\229\133\179UI autoappear=", autoappear)
    local lobbyUI = MainLobbyMgr:GetLobbyUI()
    if lobbyUI then
      for i, uiType in ipairs(autoappear) do
        lobbyUI:appearLobbyUI(true, uiType)
      end
    end
  end,
  AppearMultiLobby_Func = function(stepData)
    local autoappear = stepData.param.autoappear
    if not autoappear or type(autoappear) ~= "table" then
      return
    end
    DebugGuideLog("[AppearMultiLobby_Func]\230\152\190\231\164\186\232\129\148\230\156\186\229\164\167\229\142\133\231\155\184\229\133\179UI autoappear=", autoappear)
    local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
    if ui then
      for i, uiType in ipairs(autoappear) do
        ui:appearMultiLobbyUI(true, uiType)
      end
    end
  end,
  OpenCreateWorld_Func = function(stepData)
    CallGuideStateEventFunc(GuideStateEvent.FinishStep_Func, stepData, true)
    if not GetInst("GuideConfig"):IsUseOldConfig() then
      local ui = GetInst("MiniUIManager"):GetCtrl("MapArchiveList")
      ui:CreateNewWorld_OnClick()
    else
      GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):CreateWorldBtnClicked()
    end
  end,
  StartWorld_Func = function(stepData)
    CallGuideStateEventFunc(GuideStateEvent.CheckGuide_Func, stepData)
  end,
  CreateMultiRoom_Func = function(stepData)
    local ui = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
    ui:doCreateMultiRoom()
  end,
  QuickJoinRoom_Func = function(stepData)
    if not GetInst("GuideConfig"):IsUseOldConfig() then
    else
      RoomFrameBottomFastEnterBtn_OnClick()
    end
  end,
  QuickJoinMapCard_Func = function(stepData)
    if not GetInst("GuideConfig"):IsUseOldConfig() then
    else
      RoomFrameMapTypeRoomBtn_OnClick()
    end
  end
}

function CallGuideStateEventFunc(event, data, ...)
  if GuideStateEventFunc[event] then
    GuideStateEventFunc[event](data, ...)
  end
end

GuideConfigTemplate = {
  Style_Mask_Bubble = {
    cfg = {},
    cfgDict = {
      ClickArea = "btn_clickarea",
      Skip = "node_skip"
    },
    content = {
      {
        type = EGuideU1.Mask
      },
      {
        type = EGuideU1.ClickArea
      },
      {
        type = EGuideU1.Bubble,
        componentName = EGuideComponentIndex.Bubble.Style1
      },
      {
        type = EGuideU1.Skip
      }
    },
    uiResName = "GuideMain_Common_Mask",
    onExitEvent = GuideStateEvent.CheckGuide_Func
  },
  Style_Dialog = {
    cfg = {},
    cfgDict = {Skip = "node_skip"},
    content = {
      {
        type = EGuideU1.Dialog
      },
      {
        type = EGuideU1.Skip
      }
    },
    onExitEvent = GuideStateEvent.CheckGuide_Func
  },
  Style_Focus = {
    cfg = {},
    cfgDict = {
      ClickArea = "btn_clickarea",
      Skip = "node_skip"
    },
    content = {
      {
        type = EGuideU1.Finger
      },
      {
        type = EGuideU1.Bubble
      },
      {
        type = EGuideU1.ClickArea
      },
      {
        type = EGuideU1.Skip
      }
    }
  },
  Style_Mask_Focus = {
    cfg = {},
    cfgDict = {
      ClickArea = "btn_clickarea",
      Skip = "node_skip"
    },
    content = {
      {
        type = EGuideU1.ClickArea
      },
      {
        type = EGuideU1.Bubble
      },
      {
        type = EGuideU1.Finger
      },
      {
        type = EGuideU1.Skip
      }
    },
    uiResName = "GuideMain_Common_Mask"
  },
  Style_ClickMask_Focus = {
    cfg = {},
    cfgDict = {
      ClickArea = "btn_clickarea",
      Skip = "node_skip"
    },
    content = {
      {
        type = EGuideU1.Mask
      },
      {
        type = EGuideU1.ClickArea
      },
      {
        type = EGuideU1.Bubble
      },
      {
        type = EGuideU1.Finger
      },
      {
        type = EGuideU1.Skip
      }
    },
    uiResName = "GuideMain_Common"
  },
  Style_Unlock = {
    cfg = {},
    cfgDict = {Skip = "node_skip"},
    content = {
      {
        type = EGuideU1.Unlock
      },
      {
        type = EGuideU1.Skip
      }
    },
    onExitEvent = GuideStateEvent.CheckGuide_Func
  },
  Style_Tips = {
    cfg = {},
    cfgDict = {Skip = "node_skip"},
    content = {
      {
        type = EGuideU1.DownLoadTips
      },
      {
        type = EGuideU1.Skip
      }
    },
    onExitEvent = GuideStateEvent.CheckGuide_Func
  },
  Style_Deeplink = {
    cfg = {},
    cfgDict = {Skip = "node_skip"},
    content = {
      {
        type = EGuideU1.DeepLink
      },
      {
        type = EGuideU1.Skip
      }
    },
    uiResName = "GuideMain_Common"
  },
  Style_Bubble = {
    cfg = {},
    cfgDict = {Skip = "node_skip"},
    content = {
      {
        type = EGuideU1.Mask
      },
      {
        type = EGuideU1.Bubble
      },
      {
        type = EGuideU1.Skip
      }
    },
    uiResName = "GuideMain_Common"
  }
}
EGuideComponentStyle = {
  Finger = {
    Default = "GuideFinger"
  },
  PopupDialog = {
    Default = "GuidePopupDialog"
  },
  Bubble = {
    Default = "GuideBubble_Style1",
    Style1 = "GuideBubble_Style1",
    Style2 = "GuideBubble_Style2",
    Style3 = "GuideBubble_Style3",
    Style4 = "GuideBubble_Style4",
    Style5 = "GuideBubble_Style5"
  },
  ClickArea = {
    Default = "GuideClickArea_Style1"
  },
  Mask = {
    Default = "GuideMask_Style1",
    Style1 = "GuideMask_Style1",
    Style2 = "GuideMask_Style2"
  },
  MapTypePopupDialog = {
    Default = "GuidePlayTypeDialog"
  },
  Talk = {Default = "GuideTalk"},
  Dialog = {
    Default = "GuideDialog"
  },
  Unlock = {
    Default = "GuideUnlock_Style2",
    Style1 = "GuideUnlock_Style1",
    Style2 = "GuideUnlock_Style2"
  },
  DownLoadTips = {
    Default = "GuideDownlowadTips"
  },
  Skip = {Default = "GuideSkip"}
}
GuideMetaGroup = {
  Createrole = "createrole",
  Lobby = "lobby",
  Multiplaylobby = "multiplaylobby",
  Archive = "archive",
  Myworld = "myworld",
  Homepage = "homepage",
  Moreworlds = "moreworlds"
}
GroupMetaType = {
  createrole = {talk = "talk", introduce1 = "introduce1"},
  lobby = {
    multiplaylobby = "multiplaylobby",
    archive = "archive",
    mappopup = "mappopup",
    lobbybubble = "lobbybubble",
    lobbybubble2multi = "lobbybubble2multi"
  },
  multiplaylobby = {
    mapcard = "mapcard",
    typepopup = "typepopup",
    quickjoin = "quickjoin",
    quickjoinforce = "quickjoinforce",
    introduce4 = "introduce4",
    mapcardguide1 = "mapcardguide1",
    mapcardguide2 = "mapcardguide2",
    unlockrecent = "unlockrecent",
    recentguide = "recentguide",
    createroomguide = "createroomguide"
  },
  archive = {
    createworld = "createworld",
    createpopup = "createpopup",
    archivebubble = "archivebubble"
  },
  myworld = {
    introduce3 = "introduce3",
    createworldguide = "createworldguide",
    exitmapeffect = "exitmapeffect",
    exitmapbubble1 = "exitmapbubble1",
    exitmapbubble2 = "exitmapbubble2",
    downloadguide = "downloadguide",
    survivalguide = "survivalguide",
    startgameguide = "startgameguide"
  },
  homepage = {
    introduce2 = "introduce2",
    unlockmyworld = "unlockmyworld",
    unlockmultiplay = "unlockmultiplay",
    unlockmoreworlds = "unlockmoreworlds",
    gotomultiplaylobby = "gotomultiplaylobby",
    gotomyworld = "gotomyworld",
    gotomoreworlds = "gotomoreworlds"
  },
  moreworlds = {introduce5 = "introduce5"}
}
