local CurLabel = 7
local LastLabel = 7
local Chosen_Archive_Max = 60
local Review_Archive_Max = 60
local Player_Archive_Max = 20
local Theme_List_Max = 100
local Theme_Archive_Max = 50
local Search_Archive_Max = 60
local Material_Mods_Max = 20
local Connoisseur_Archive_Max = 16
local MapShowIndex = {}
local Chosen_CurLabel = 1
local Chosen_CurOrder = 1
local Review_CurLabel = 1
local Review_CurOrder = 1
local Player_CurLabel = 1
local Player_CurOrder = 1
local Collect_CurLabel = 1
local Collect_CurOrder = 1
local Connoisseur_CurLabel = 1
local Connoisseur_CurOrder = 1
local nextMapSetBlack = false
local nextMapCancelBlack = false
local nextMapSetChosen = false
local nextMapCancelChosen = false
local nextMapCopyOwid = false
local CurTopicObj, MaterialInfoFrame_mod
local mMeteralLoadState = {}
local SingleArchiveOffset = 10
local MiniWorks_CurrentSwitchBtn = {
  1,
  1,
  1,
  5,
  6,
  1,
  1,
  1,
  1
}
local MiniWorks_SwitchBtnNum = {
  5,
  1,
  1,
  1,
  1,
  1,
  1,
  2
}
local MiniWorks_SwitchBtnName = {
  {
    191,
    3816,
    3817,
    3870,
    6063
  },
  {3816, 3817},
  {3816, 3817},
  {3816, 3817},
  {3816, 3817},
  {3816, 3817},
  {3816, 3817},
  {6032, 6033}
}
local MiniWorks_ChildPageName = {
  {
    "MiniWorksFrameConnoisseur",
    "MiniWorksFrameChosen",
    "MiniWorksFramePlayer",
    "MiniWorksFrameReview",
    "MiniWorksFrameMapActivity"
  },
  {},
  {},
  {},
  {},
  {},
  {},
  {
    "MiniWorksFrameMaterial",
    nil
  }
}
local MiniWorks_MainShow = false
local NewGuideStep = g_OverseaCusEnum.NewGuideStep
local Collect_Archive_Max = 40
local SingleArchiveHeight = 138

function GetMapShowIndex()
  return MapShowIndex
end

local t_MiniWorks_FrameName = {
  "MiniWorksFrameMap",
  "MiniWorksFrameReview",
  "MiniWorksFrameSelfCenter",
  "MiniWorksFrameThemeList",
  "MiniWorksFrameCollect",
  "MiniWorksFrameMain",
  "MiniWorksMain",
  "MiniWorksFrameMaterialNew",
  "MiniWorksTemplate",
  "MiniWorksMapTemplate",
  "MiniWorksTopic"
}
local t_LabelInfo = {
  {
    uvName = "icon_map_tab",
    nameId = 6030,
    uvNameClick = "icon_map_tab",
    iconW = "41",
    iconH = "49"
  },
  {
    uvName = "icon_home_tab",
    nameId = 3870,
    uvNameClick = "icon_home_tab",
    iconW = "45",
    iconH = "39"
  },
  {
    uvName = "icon_mine_tab",
    nameId = 6031,
    uvNameClick = "icon_mine_tab",
    iconW = "42",
    iconH = "53"
  },
  {
    uvName = "icon_subject_tab",
    nameId = 3871,
    uvNameClick = "icon_subject_tab",
    iconW = "42",
    iconH = "49"
  },
  {
    uvName = "icon_like_tab",
    nameId = 3872,
    uvNameClick = "icon_like_tab",
    iconW = "40",
    iconH = "42"
  },
  {
    uvName = "icon_search_tab",
    nameId = 3818,
    uvNameClick = "icon_search_tab",
    iconW = "38",
    iconH = "49"
  },
  {
    uvName = "icon_home_tab",
    nameId = 3859,
    uvNameClick = "icon_home_tab",
    iconW = "45",
    iconH = "39"
  },
  {
    uvName = "icon_material_tab",
    nameId = 4777,
    uvNameClick = "icon_material_tab",
    iconW = "31",
    iconH = "42"
  },
  {
    uvName = "icon_mould_tab",
    nameId = 25217,
    uvNameClick = "icon_mould_tab",
    iconW = "31",
    iconH = "42"
  },
  {
    uvName = "icon_mould_tab",
    nameId = 25217,
    uvNameClick = "icon_mould_tab",
    iconW = "31",
    iconH = "42"
  },
  {
    uvName = "icon_topic_tab",
    nameId = 25239,
    uvNameClick = "icon_topic_tab",
    iconW = "42",
    iconH = "49"
  }
}
local reqMapTime_r_map
local createdRoomCount_r_map = 0
report_room_load_start_map = nil
local report_room_load_success_map
report_room_load_interrupt_map = nil
local reqMapTime_r_theme
local createdRoomCount_r_theme = 0
report_room_load_start_theme = nil
local report_room_load_success_theme
report_room_load_interrupt_theme = nil
local reqMapTime_r_collect
createdRoomCount_r_collect = 0
needCreateRoomCount_r_collect = 0
report_room_load_start_collect = nil
report_room_load_success_collect = nil
report_room_load_interrupt_collect = nil
local reqMapTime_r_material
local createdRoomCount_r_material = 0
report_room_load_start_material = nil
local report_room_load_success_material
report_room_load_interrupt_material = nil
local m_ExposureParam = {
  boxFrames = {
    {
      labelid = 7,
      firstShow = true,
      planeOffset = 0,
      boxOffset = 0,
      ui = "MiniWorksMainListFrame"
    },
    {
      labelid = 1,
      firstShow = true,
      planeOffset = 0,
      boxOffset = 0,
      ui = "ConnoisseurArchiveBox"
    },
    {
      labelid = 4,
      firstShow = true,
      planeOffset = 0,
      boxOffset = 0,
      ui = "ThemeListBox"
    }
  },
  updateCD = 0,
  startTime = 0,
  state = 0,
  boxH = 0,
  planeH = 0,
  planeOffset = 0,
  boxOffset = 0,
  Init = function(self)
    print("ExposureInit:")
    local boxs = self.boxFrames
    for i = 1, #boxs do
      if CurLabel == boxs[i].labelid then
        local box = getglobal(boxs[i].ui)
        local plane = getglobal(boxs[i].ui .. "Plane")
        self.boxH = box:GetRealHeight()
        self.planeH = plane:GetHeight()
        if boxs[i].firstShow then
          boxs[i].firstShow = false
          self.planeOffset = self.planeH
          self.boxOffset = 0
          boxs[i].planeOffset = self.planeOffset
          boxs[i].boxOffset = self.boxOffset
          break
        end
        self.planeOffset = boxs[i].planeOffset
        self.boxOffset = boxs[i].boxOffset
        break
      end
    end
    self.startTime = os.time()
    self.state = 0
  end,
  SetParam = function(self, planeH, planeOffset, boxH, boxOffset)
    print("SetParam:")
    print("planeH:" .. planeH, "planeOffset:" .. planeOffset, "boxH:" .. boxH, "boxOffset:" .. boxOffset)
    self.planeH = planeH
    self.planeOffset = planeOffset
    self.boxH = boxH
    self.boxOffset = boxOffset
    local boxs = self.boxFrames
    for i = 1, #boxs do
      if CurLabel == boxs[i].labelid then
        boxs[i].planeOffset = self.planeOffset
        boxs[i].boxOffset = self.boxOffset
        break
      end
    end
  end,
  IsNeededReport = function(self)
    local interval = os.time() - self.startTime
    if self.state == 0 then
      if 1 < interval then
        self.state = 1
        return true
      else
        return false
      end
    elseif self.state == 1 then
      return false
    end
  end,
  Handle = function(self)
    print("Handle:CurLabel = " .. CurLabel)
    print("planeH:" .. self.planeH, "planeOffset:" .. self.planeOffset, "boxH = ", self.boxH)
    if self.planeOffset > self.planeH then
      self.planeOffset = self.planeH
    end
    local viewStart = self.planeH - self.planeOffset + self.boxOffset
    local viewEnd = viewStart + self.boxH
    print("viewStart = " .. viewStart, "viewEnd\t= " .. viewEnd)
    if CurLabel == 7 then
      local group = {
        {
          startPos = 208,
          singleH = 130,
          archiveNum = 6,
          column = 2,
          ui = "MainArchiveBoxSectionWeeklyMaps"
        },
        {
          startPos = 208,
          singleH = 346,
          archiveNum = 8,
          column = 4,
          ui = "MainArchiveBoxSectionConnoisseurMaps"
        },
        {
          startPos = 208,
          singleH = 130,
          archiveNum = 6,
          column = 2,
          ui = "MainArchiveBoxSectionHotMaps"
        },
        {
          startPos = 208,
          singleH = 130,
          archiveNum = 6,
          column = 2,
          ui = "MainArchiveBoxSectionRecommend"
        },
        {
          startPos = 208,
          singleH = 130,
          archiveNum = 6,
          column = 2,
          ui = "MainArchiveBoxFeaturedGameplay"
        },
        {
          startPos = 208,
          singleH = 346,
          archiveNum = 8,
          column = 4,
          ui = "MainArchiveBoxOptimalConnoisseurMaps"
        }
      }
      for i = 2, #group do
        group[i].startPos = group[i - 1].startPos + getglobal(group[i - 1].ui):GetHeight()
      end
      print("Handle:\228\184\187\233\161\181:")
      print(group)
    elseif CurLabel == 1 then
      print("\229\156\176\229\155\190:")
      local singleH = 346
      local column = 4
      local groupType = 1
      local firstUI = "ConnoisseurArchive"
      if MiniWorks_CurrentSwitchBtn[CurLabel] == 1 then
        print("\230\142\168\232\141\144:")
        singleH = 346
        column = 4
        groupType = 5
        firstUI = "ConnoisseurArchive"
      elseif MiniWorks_CurrentSwitchBtn[CurLabel] == 2 then
        print("\231\178\190\233\128\137:")
        singleH = 130
        column = 2
        groupType = 6
        firstUI = "ChosenArchive"
      elseif MiniWorks_CurrentSwitchBtn[CurLabel] == 3 then
        print("\231\142\169\229\174\182:")
        singleH = 130
        column = 2
        groupType = 7
        firstUI = "PlayerArchiveBoxPlayerMapsArchive"
      end
    elseif CurLabel == 4 then
    end
  end,
  HandleClick = function(self, ui, type)
    print("HandleClick: ui =" .. ui .. ", type = " .. type)
    local typeStr = ""
    if type == 2 then
      typeStr = "Click"
    elseif type == 3 then
      typeStr = "Download"
    elseif type == 4 then
      typeStr = "DownloadFinish"
    end
    local id = getglobal(ui):GetClientID()
    local posIndex = id
    Log("id = " .. id)
    if CurLabel == 7 and string.find(ui, "MainArchiveBox") then
      local map = GetMapFromArchiveUi(getglobal(ui))
      if map and CurLabel == 7 then
        if string.find(ui, "WeeklyMaps") then
          local fromId = 1
          statisticsGameEventNew(41120, typeStr, fromId, posIndex, map.owid)
        elseif string.find(ui, "OptimalConnoisseurMaps") then
          local fromId = 6
          statisticsGameEventNew(41120, typeStr, fromId, posIndex, map.owid)
        elseif string.find(ui, "ConnoisseurMaps") then
          local fromId = 2
          statisticsGameEventNew(41120, typeStr, fromId, posIndex, map.owid)
        elseif string.find(ui, "SectionHotMaps") then
          local fromId = 3
          statisticsGameEventNew(41120, typeStr, fromId, posIndex, map.owid)
        elseif string.find(ui, "SectionRecommend") then
          local fromId = 4
          statisticsGameEventNew(41120, typeStr, fromId, posIndex, map.owid)
        elseif string.find(ui, "FeaturedGameplay") then
          local fromId = 5
          statisticsGameEventNew(41120, typeStr, fromId, posIndex, map.owid)
        end
      end
    elseif CurLabel == 1 then
      local map = GetMapFromArchiveUi(getglobal(ui))
      local fromId = MiniWorks_CurrentSwitchBtn[CurLabel] + 4
      if map and CurLabel == 1 then
        statisticsGameEventNew(41121, typeStr, fromId, posIndex, map.owid)
      end
    elseif CurLabel == 4 and string.find(ui, "Theme") then
      print("Theme:")
      if string.find(ui, "ThemeArchive") then
      else
        Log("222:")
        if CurLabel == 4 then
          statisticsGameEventNew(41122, typeStr, posIndex)
        end
      end
    elseif CurLabel == 5 and string.find(ui, "Collect") then
      if type == 3 or type == 4 then
        local map = GetMapFromArchiveUi(getglobal(ui))
        if map and CurLabel == 5 then
          statisticsGameEventNew(41123, typeStr, posIndex, map.owid)
        end
      end
    elseif CurLabel == 6 then
      local map = GetMapFromArchiveUi(getglobal(ui))
      if map then
        Miniworks_UselessReport(3, {
          index = posIndex,
          owid = map.owid
        })
      end
    end
  end,
  GetTopicNameAndId = function(self, index)
    local curTopic
    local topicTitle = ""
    local topicId = 0
    if mapservice.topics then
      local curTopic = mapservice.topics[index]
      if curTopic then
        topicTitle = curTopic.title
        topicId = curTopic.id
      end
    end
    print("GetTopicNameAndId: topicTitle = " .. topicTitle .. ", topicId = " .. topicId)
    return topicTitle, topicId
  end,
  HandleDownLoadClick = function(self, ui)
    print("HandleDownLoadClick: ui =" .. ui)
    local parentUI = getglobal(ui):GetParentFrame():GetName()
    self:HandleClick(parentUI, 3)
  end,
  HandleDownLoadComplete = function(self, ui)
    if getglobal("MiniWorksFrame"):IsShown() then
      print("HandleDownLoadComplete: ui = " .. ui)
      local parentUI = getglobal(ui):GetParentFrame():GetName()
      self:HandleClick(parentUI, 4)
    end
  end
}

function Miniwork_Get_ExposureParam()
  return m_ExposureParam
end

function GetExposureParam()
  return m_ExposureParam
end

local standReportMapData = {
  [7] = "HomeContent",
  [1] = "MapContent",
  [8] = "MaterialContent",
  [4] = "SpecialContent",
  [5] = "CollectionContent",
  [6] = "SearchContent",
  [11] = "TopicContent",
  [10] = "TemplateContent"
}

function MapHandleReport(typeStr, index, owid)
  print("MapHandleReport:")
  statisticsGameEventNew(41123, typeStr, index, owid)
end

function MiniworkDownBtnReporePostion(btnUI, map)
  print("MiniworkDownBtnReporePostion:btnUI = " .. btnUI)
  if btnUI and map then
    Log("OK:")
    local where = 0
    if CurLabel == 7 then
      where = 1
      if string.find(btnUI, "WeeklyMaps") then
      elseif string.find(btnUI, "ConnoisseurMaps") then
        where = 5
      elseif string.find(btnUI, "SectionHotMaps") then
      elseif string.find(btnUI, "SectionRecommend") then
      end
    elseif CurLabel == 1 then
      where = MiniWorks_CurrentSwitchBtn[CurLabel]
    elseif CurLabel == 4 then
      where = 8
    elseif CurLabel == 5 then
      where = 7
    else
      print("ERROR: CurLabel=" .. (CurLabel or "nil"))
    end
    if 0 < where then
    end
    print("MiniworkDownBtnReporePostion: where = " .. where .. " / " .. (map.owid or ""))
  end
end

function Miniworks_UselessReport(nFromId, userdata, nType)
  print("Miniworks_UselessReport:nFromId = ", nFromId)
  print("userdata = ", userdata)
  print("nType = ", nType)
  if nFromId == 1 then
    local index = userdata
    statisticsGameEvent(41103, "%d", index)
    if standReportMapData[index] then
      standReportEvent("3", "MINI_WORKSHOP_CONTAINER_1", standReportMapData[index], "click")
      local mgr = GetInst("ReportPathMgr")
      if mgr then
        mgr:SetCardId(standReportMapData[index])
      end
    end
  elseif nFromId == 2 then
    local search_uin = userdata
    statisticsGameEvent(41104, "%d", search_uin, "%d", nType)
  elseif nFromId == 3 then
    local index = userdata.index or 0
    local owid = userdata.owid or 0
    statisticsGameEvent(41105, "%d", index, "%d", owid)
    if getglobal("SearchArchiveBoxRoleInfo"):IsShown() then
      statisticsGameEventNew(41111, "more", AccountManager:getUin(), owid)
    else
      statisticsGameEventNew(41109, "more", AccountManager:getUin(), owid)
    end
  elseif nFromId == 4 then
  elseif nFromId == 5 then
    local index = userdata
    statisticsGameEvent(41107, "%d", index)
  end
end

function MainArchiveBox_Scroll()
  Log("MainArchiveBox_Scroll:")
  local planeH = arg3
  local planeOffset = arg2
  local boxH = arg1
  local offset = 0 - arg4
  m_ExposureParam:Init()
  m_ExposureParam:SetParam(planeH, planeOffset, boxH, offset)
end

function ConnoisseurArchiveBox_Scroll()
  Log("ConnoisseurArchiveBox_Scroll:")
  local planeH = arg3
  local planeOffset = arg2
  local boxH = arg1
  local offset = 0 - arg4
  m_ExposureParam:Init()
  m_ExposureParam:SetParam(planeH, planeOffset, boxH, offset)
end

function ChosenArchiveBox_Scroll()
  Log("ChosenArchiveBox_Scroll:")
  local planeH = arg3
  local planeOffset = arg2
  local boxH = arg1
  local offset = 0 - arg4
  m_ExposureParam:Init()
  m_ExposureParam:SetParam(planeH, planeOffset, boxH, offset)
end

function PlayerArchiveBox_Scroll()
  Log("PlayerArchiveBox_Scroll:")
  local planeH = arg3
  local planeOffset = arg2
  local boxH = arg1
  local offset = 0 - arg4
  m_ExposureParam:Init()
  m_ExposureParam:SetParam(planeH, planeOffset, boxH, offset)
end

function ThemeListBox_Scroll()
  Log("ThemeListBox_Scroll:")
  local planeH = arg3
  local planeOffset = arg2
  local boxH = arg1
  local offset = 0 - arg4
  m_ExposureParam:Init()
  m_ExposureParam:SetParam(planeH, planeOffset, boxH, offset)
end

local g_ProductionMaps = {}
local bIsHaveChosenMapInProdection = false
local g_nProdectionDynaminCurTime = 0
local g_SubscribeList = {}
local g_SubscribeDynamicList = {}
local g_SubscribeDynamicMapList = {}
local g_SubscribeDynamicMapIDList = {}
local g_SubscribeDynamicPlayerInfo = {}

function SetMiniWorksCurLabel(label)
  CurLabel = label
end

function WorksLabelTemplate_OnClick()
  if GetInst("UIManager"):GetCtrl("MiniWorksMainCtrl") then
    GetInst("UIManager"):GetCtrl("MiniWorksMainCtrl"):report_map_load_interrupt()
  end
  if GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate") then
    GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate"):report_map_load_interrupt()
  end
  report_room_load_interrupt_map()
  report_room_load_interrupt_theme()
  report_room_load_interrupt_collect()
  report_room_load_interrupt_material()
  local label = this:GetClientID()
  if label == 6 then
    standReportEvent("54", "SEARCH_ENTRY_NEW", "SearchEntryNew", "click", {standby1 = 3})
    GetInst("NSearchPlatformService"):ShowSearchPlatform()
    if setReportParamsCache then
      setReportParamsCache("54", "SEARCH_ENTRY_NEW", "SearchEntryNew", g_stat_game_src.game_from_workshop_search)
    end
    return
  end
  Miniworks_UselessReport(1, label)
  MiniworksGotoLabel(label)
  MapDownloadReportMgr:SetMiniWorkType(label)
end

function MiniworksGotoLabel(label)
  if label ~= CurLabel then
    CurLabel = label
    Log("CurLabel = " .. CurLabel)
    UpdateLabelState()
    ShowCurWorksFrame(true)
    m_ExposureParam:Init()
  end
end

function UpdateLabelState()
  if CurLabel and GetChannelConfig():getVersionParamInt("MiniworksLabel" .. CurLabel, 1) == 0 then
    ShowGameTips(GetS(4038), 3)
    CurLabel = LastLabel
  end
  if CurLabel == 2 and CSOWorld:isGmCommandsEnabled() == false then
    ShowGameTips(GetS(4038), 3)
    CurLabel = LastLabel
  end
  local count = #t_LabelInfo
  for i = 1, count do
    local normal = getglobal("MiniWorksFrameLabel" .. i .. "Normal")
    local checked = getglobal("MiniWorksFrameLabel" .. i .. "Checked")
    local name = getglobal("MiniWorksFrameLabel" .. i .. "Name")
    local icon = getglobal("MiniWorksFrameLabel" .. i .. "Icon")
    if CurLabel == i then
      normal:Hide()
      checked:Show()
      name:SetTextColor(255, 153, 63)
      icon:SetTexUV(t_LabelInfo[i].uvNameClick)
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(158, 225, 231)
      icon:SetTexUV(t_LabelInfo[i].uvName)
    end
  end
  if not CSOWorld:isGmCommandsEnabled() then
    getglobal("MiniWorksFrameLabel2Name"):SetTextColor(128, 128, 128)
    getglobal("MiniWorksFrameLabel2Name"):SetShadowColor(80, 80, 80)
  end
  LastLabel = CurLabel
end

function MiniWorksFrameCloseBtn_OnClick()
  if ReportMgr and ReportMgr.setExpInfo then
    ReportMgr:setExpInfo(nil, nil, "")
  end
  if SaveShieldMaps2Local then
    SaveShieldMaps2Local()
  end
  if HasUIFrame("MiniWorksCommendDetail") and getglobal("MiniWorksCommendDetail"):IsShown() then
    GetInst("UIManager"):GetCtrl("MiniWorksMain"):ShowCommendDetailPanel(false)
    return
  elseif HasUIFrame("MapTemplateCommend") and getglobal("MapTemplateCommend"):IsShown() then
    GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate"):ShowTemplateCommendPanel(false)
    return
  else
    standReportEvent("3", "MINI_WORKSHOP_TOP_1", "Close", "click")
  end
  if HasUIFrame("MiniWorksTopic") and getglobal("MiniWorksTopic"):IsShown() then
    GetInst("UIManager"):Close("MiniWorksTopic")
  end
  JsBridge:PopFunction()
  getglobal("MiniWorksFrame"):Hide()
  if not ClientCurGame:isInGame() then
    if isEnableNewLobby and isEnableNewLobby() and newlobby_GetFromNewLobbyOpenMiniWorks() then
      ShowLobby()
      newlobby_SetFromNewLobbyOpenMiniWorks(false)
    elseif not IsLobbyShown() then
      ShowMiniLobby()
    end
  end
  getglobal("NewMiniWorkMainLoadWaitFrame"):Hide()
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "miniworks"})
  GetInst("MiniUIManager"):CloseUI("WorksManageAutoGen")
  EnterMainMenuInfo.MiWorkMoreMapDetailIndex1 = nil
  EnterMainMenuInfo.MiWorkMoreMapDetailIndex2 = nil
  EnterMainMenuInfo.MiWorkTopicIndex1 = nil
  EnterMainMenuInfo.MiWorkTopicIndex2 = nil
  EnterMainMenuInfo.WorksManageOpen = nil
end

function MiniWorksFrameHelpBtn_OnClick()
  standReportEvent("3", "MINI_WORKSHOP_TOP_1", "Help", "click")
  SetMiniWorksBoxsDealMsg(false)
  getglobal("MiniWorksHelpFrame"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("MiniWorksHelpFrame", {enableEscapeClose = true, onAccelKey_Escape = MiniWorksHelpFrameClose_OnClick}, true, true)
  end
  StatisticsTools:gameEvent("OpenWorksHelpFrame")
end

function Miniworks_ReLayoutLeftLabelBtn()
  local LabelBtn = {
    7,
    1,
    9,
    2,
    4,
    5,
    10,
    8,
    6,
    3
  }
  local nBtnNum = #LabelBtn
  local nOffset = 10
  local lastBtn
  
  local function show()
    local isNewCreationCenter = isEnableNewCreationCenter and isEnableNewCreationCenter()
    local topPad = 10
    if isNewCreationCenter then
      threadpool:delay(0.02, function()
        if not GetInst("UIManager"):GetCtrl("lobbyMapArchiveList") then
          GetInst("UIManager"):Open("lobbyMapArchiveList", {})
        end
        local mCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList")
        if mCtrl then
          mCtrl:CloseBtnClicked()
          GetInst("UIManager"):Close("lobbyMapArchiveList")
        end
      end)
      topPad = 60
      getglobal("MiniWorksFrameStartCreatingBtn"):Show()
      getglobal("MiniWorksFrameWorksManageBtn"):Show()
      standReportEvent("3", "MINI_WORKSHOP_CONTAINER_1", "CreateButton", "view")
      standReportEvent("3", "MINI_WORKSHOP_CONTAINER_1", "MycontentContent", "view")
    else
    end
    for i = 1, nBtnNum do
      repeat
        local btn = getglobal("MiniWorksFrameLabel" .. LabelBtn[i])
        if btn then
          if i == 1 then
            btn:SetPoint("top", "MiniWorksFrameLeftLabelsDiban", "top", 0, topPad)
          else
            btn:SetPoint("top", lastBtn:GetName(), "bottom", 0, nOffset)
          end
        end
        if LabelBtn[i] == 2 then
          btn:Hide()
          do break end -- pseudo-goto
          lastBtn = btn
        elseif LabelBtn[i] == 9 then
          if isEducationalVersion and if_open_miniwork_template() then
            lastBtn = btn
            btn:Show()
          else
            btn:Hide()
          end
        elseif LabelBtn[i] == 10 then
          if not isEducationalVersion then
            lastBtn = btn
            btn:Show()
          else
            btn:Hide()
          end
        elseif LabelBtn[i] == 6 then
          if CurLabel == 7 then
            btn:Hide()
          end
        elseif LabelBtn[i] == 3 then
          btn:Hide()
        elseif LabelBtn[i] == 5 and isNewCreationCenter then
          btn:Hide()
        else
          lastBtn = btn
        end
      until true
    end
    local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
    if b_topic_opened then
      getglobal("MiniWorksFrameLabel11"):Show()
    else
      getglobal("MiniWorksFrameLabel11"):Hide()
    end
    for index = nBtnNum, 1, -1 do
      local btn = getglobal("MiniWorksFrameLabel" .. LabelBtn[index])
      if btn:IsShown() then
        local topicLabel = getglobal("MiniWorksFrameLabel11")
        topicLabel:SetPoint("top", btn:GetName(), "bottom", 0, 5)
        return
      end
    end
  end
  
  if IsUserOuterChecker(AccountManager:getUin()) then
    show()
  else
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface then
      cInterface:GetABCfg(show)
    else
      show()
    end
  end
end

function MiniWorksFrame_OnLoad()
  this:setUpdateTime(0.05)
  UITemplateBaseFuncMgr:registerFunc("MiniWorksFrameCloseBtn", MiniWorksFrameCloseBtn_OnClick, "\232\191\183\228\189\160\229\183\165\229\157\138\229\133\179\233\151\173\230\140\137\233\146\174")
  UITemplateBaseFuncMgr:registerFunc("MiniWorksFrameHelpBtn", MiniWorksFrameHelpBtn_OnClick, "\232\191\183\228\189\160\229\183\165\229\157\138\229\184\174\229\138\169\230\140\137\233\146\174")
  getglobal("MiniWorksFrameTitleName"):SetText(GetS(3815))
  local count = #t_LabelInfo
  for i = 1, count do
    local icon = getglobal("MiniWorksFrameLabel" .. i .. "Icon")
    local name = getglobal("MiniWorksFrameLabel" .. i .. "Name")
    icon:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
    icon:SetTexUV(t_LabelInfo[i].uvName)
    name:SetText(GetS(t_LabelInfo[i].nameId))
  end
  Miniworks_ReLayoutLeftLabelBtn()
  local realWidth = getglobal("MiniWorksFrameMap"):GetRealWidth2()
  local ChosenArchiveBoxPlane = getglobal("ChosenArchiveBoxPlane")
  ChosenArchiveBoxPlane:SetWidth(realWidth)
  for i = 1, Chosen_Archive_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("ChosenArchive" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topright", "ChosenArchiveBoxPlane", "top", -5, (i - 1) * SingleArchiveHeight + 8)
      else
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topleft", "ChosenArchiveBoxPlane", "top", 5, (i - 1) * SingleArchiveHeight + 8)
      end
    end
  end
  for i = 1, Review_Archive_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("ReviewArchive" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetPoint("topright", "ReviewArchiveBoxPlane", "top", -8, (i - 1) * SingleArchiveHeight)
      else
        archive:SetPoint("topleft", "ReviewArchiveBoxPlane", "top", 8, (i - 1) * SingleArchiveHeight)
      end
    end
  end
  realWidth = getglobal("MiniWorksFrameTheme"):GetRealWidth2()
  local ThemeArchiveBoxPlane = getglobal("ThemeArchiveBoxPlane")
  ThemeArchiveBoxPlane:SetWidth(realWidth)
  for i = 1, Theme_Archive_Max / 2 do
    for j = 1, 2 do
      local theme = getglobal("ThemeArchive" .. (i - 1) * 2 + j)
      if j == 1 then
        theme:SetWidth(realWidth / 2 - 15)
        theme:SetPoint("topright", "ThemeArchiveBoxPlane", "top", -4, (i - 1) * SingleArchiveHeight + 5)
      else
        theme:SetWidth(realWidth / 2 - 15)
        theme:SetPoint("topleft", "ThemeArchiveBoxPlane", "top", 4, (i - 1) * SingleArchiveHeight + 5)
      end
    end
  end
  realWidth = getglobal("MiniWorksFrameThemeList"):GetRealWidth2()
  local ThemeListBoxPlane = getglobal("ThemeListBoxPlane")
  ThemeListBoxPlane:SetWidth(realWidth)
  for i = 1, Theme_List_Max / 2 do
    for j = 1, 2 do
      local theme = getglobal("Theme" .. (i - 1) * 2 + j)
      if j == 1 then
        theme:SetWidth(realWidth / 2 - 15)
        theme:SetPoint("topright", "ThemeListBoxPlane", "top", -4, (i - 1) * SingleArchiveHeight)
      else
        theme:SetWidth(realWidth / 2 - 15)
        theme:SetPoint("topleft", "ThemeListBoxPlane", "top", 4, (i - 1) * SingleArchiveHeight)
      end
    end
  end
  realWidth = getglobal("MiniWorksFrameCollect"):GetRealWidth2()
  local CollectArchiveBoxPlane = getglobal("CollectArchiveBoxPlane")
  CollectArchiveBoxPlane:SetWidth(realWidth)
  for i = 1, Collect_Archive_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("CollectArchive" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topright", "CollectArchiveBoxPlane", "top", -4, (i - 1) * SingleArchiveHeight)
      else
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topleft", "CollectArchiveBoxPlane", "top", 4, (i - 1) * SingleArchiveHeight)
      end
    end
  end
  realWidth = getglobal("MiniWorksFrameSearch1"):GetRealWidth2()
  local SearchArchiveBoxPlane = getglobal("SearchArchiveBoxPlane")
  SearchArchiveBoxPlane:SetWidth(realWidth)
  for i = 1, Search_Archive_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("SearchArchive" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topright", "SearchArchiveBoxPlane", "top", -3, (i - 1) * SingleArchiveHeight)
      else
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topleft", "SearchArchiveBoxPlane", "top", 3, (i - 1) * SingleArchiveHeight)
      end
    end
  end
  for i = 1, Search_Archive_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("SearchAuthor" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topright", "SearchArchiveBoxPlane", "top", -3, (i - 1) * SingleArchiveHeight)
      else
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topleft", "SearchArchiveBoxPlane", "top", 3, (i - 1) * SingleArchiveHeight)
      end
    end
  end
  realWidth = getglobal("MiniWorksFrameMaterialNew"):GetRealWidth2()
  local MaterialsPlane = getglobal("MaterialsPlane")
  MaterialsPlane:SetWidth(realWidth)
  for i = 1, Material_Mods_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("MaterialsEntry" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topright", "MaterialsPlane", "top", -3, (i - 1) * SingleArchiveHeight)
      else
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topleft", "MaterialsPlane", "top", 3, (i - 1) * SingleArchiveHeight)
      end
    end
  end
  MiniWorksFrame_AddGameEvent()
  getglobal("MiniWorksFrameTitle"):SetFrameLevel(1100)
  getglobal("MiniWorksFrameHelpBtn"):SetFrameLevel(1101)
  getglobal("MiniWorksFrameCloseBtn"):SetFrameLevel(1101)
  getglobal("MiniWorksFrameTopNetwork"):SetFrameLevel(1101)
  getglobal("MiniWorksFrameNSearchBtn"):SetFrameLevel(1101)
  getglobal("PlayerArchiveBoxPlayerMapsRefresh"):SetText(GetS(3849))
  local section_ui_name = "PlayerArchiveBoxPlayerMaps"
  local realWidth = getglobal("MiniWorksFrameMap"):GetRealWidth2()
  local PlayerArchiveBoxPlane = getglobal("PlayerArchiveBoxPlane")
  PlayerArchiveBoxPlane:SetWidth(realWidth)
  for i = 1, Player_Archive_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal(section_ui_name .. "Archive" .. 2 * (i - 1) + j)
      if j == 1 then
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topright", "PlayerArchiveBoxPlane", "top", -5, (i - 1) * SingleArchiveHeight + 8)
      else
        archive:SetWidth(realWidth / 2 - 15)
        archive:SetPoint("topleft", "PlayerArchiveBoxPlane", "top", 5, (i - 1) * SingleArchiveHeight + 8)
      end
    end
  end
end

function MiniWorksFrame_OnShow(label)
  LastOpenLobbyBaseUI = "MiniWorksFrame"
  local guide_condition = GetInst("GuideCondition")
  local guide_config = GetInst("GuideConfig")
  if guide_condition and guide_config and guide_config:GetConfigIsOpen() then
    guide_condition:SetViewPageTimes(GuidePage.MoreWords)
  end
  HideMiniLobby()
  MiniWorksLeftLabelBtnRedTagHandle(false)
  checkS2tAuth()
  if label then
    CurLabel = label
  else
    CurLabel = 7
  end
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetSceneId(3)
    mgr:SetCardId(standReportMapData[CurLabel])
  end
  MapDownloadReportMgr:SetFrameName(ReportDefine.frameDefine.MiniWorkFrame)
  MapDownloadReportMgr:SetMiniWorkType(CurLabel)
  getglobal("MiniWorksFrameBackBtn"):Hide()
  getglobal("MiniWorksFrameCloseBtn"):Show()
  UpdateLabelState()
  FetchActivityInfo()
  ShowCurWorksFrame()
  Miniworks_ReLayoutLeftLabelBtn()
  if CSOWorld:isGmCommandsEnabled() then
    getglobal("MiniWorksFrameSetBlackBtn"):Show()
    getglobal("MiniWorksFrameCancelBlackBtn"):Show()
    getglobal("MiniWorksFrameSetChosenBtn"):Show()
    getglobal("MiniWorksFrameCancelChosenBtn"):Show()
    getglobal("MiniWorksFrameCopyOwidBtn"):Show()
    getglobal("MiniWorksFrameGmReviewBtn"):Show()
  else
    getglobal("MiniWorksFrameSetBlackBtn"):Hide()
    getglobal("MiniWorksFrameCancelBlackBtn"):Hide()
    getglobal("MiniWorksFrameSetChosenBtn"):Hide()
    getglobal("MiniWorksFrameCancelChosenBtn"):Hide()
    getglobal("MiniWorksFrameCopyOwidBtn"):Hide()
    getglobal("MiniWorksFrameGmReviewBtn"):Hide()
  end
  m_ExposureParam:Init()
  statisticsGameEventNew(650, "MiniWorksFrame")
  if AdvertCommonHandle then
    AdvertCommonHandle:ShowAdvert(24, ADVERT_PLAYTYPE.AUTOSHOW_DIALOG)
  end
  if GetInst("UIManager"):GetCtrl("AccountGameMode", "uiCtrlOpenList") then
    GetInst("UIManager"):GetCtrl("AccountGameMode"):Refresh()
  end
  MiniWorksFrame_BuriedDatapoints()
  GetInst("UIManager"):Close("CloudServerLobby")
  standReportWorksComp()
  resetFramePos()
  SetEnterMainMenuBy("MiniWork")
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("MiniWorksFrame", {enableEscapeClose = true, onAccelKey_Escape = MiniWorksFrameCloseBtn_OnClick}, true, true)
  end
end

function MiniWorksFrame_OnHide()
  ShowMiniWorksMainDetail(false, nil, nil, true)
  ShowMiniWorksMain(false)
  ShowMiniWorksMVC(false, "MiniWorksTemplate")
  ShowMiniWorksMVC(false, "MiniWorksMapTemplate")
  if HasUIFrame("MapTemplateCommend") and getglobal("MapTemplateCommend"):IsShown() then
    GetInst("UIManager"):Close("MapTemplateCommend")
  end
  if HasUIFrame("MiniWorksCommendDetail") and getglobal("MiniWorksCommendDetail"):IsShown() then
    GetInst("UIManager"):Close("MiniWorksCommendDetail")
  end
  if HasUIFrame("ComeBackEntrance") and getglobal("ComeBackEntrance"):IsShown() then
    GetInst("UIManager"):Close("ComeBackEntrance")
  end
  if HasUIFrame("MiniWorksTopic") and getglobal("MiniWorksTopic"):IsShown() then
    GetInst("UIManager"):Close("MiniWorksTopic")
  end
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "MiniWorksFrame"
  })
end

function UpdateMiniWorksStateFrame()
  getglobal("MiniWorksFrameTopNetworkStateIcon"):Show()
  getglobal("MiniWorksFrameTopNetworkStateText"):Show()
  if mapservice.net_flow and next(mapservice.net_flow) ~= nil then
    if mapservice.net_flow.color == 0 then
      getglobal("MiniWorksFrameTopNetworkStateIcon"):SetTexUV("icon_wificircle_green")
      getglobal("MiniWorksFrameTopNetworkStateText"):SetText(GetS(4903, "#c288c00", GetS(4904), mapservice.net_flow.cc))
    elseif mapservice.net_flow.color == 1 then
      getglobal("MiniWorksFrameTopNetworkStateIcon"):SetTexUV("icon_wificircle_orange")
      getglobal("MiniWorksFrameTopNetworkStateText"):SetText(GetS(4903, "#cfa9628", GetS(4905), mapservice.net_flow.cc))
    elseif mapservice.net_flow.color == 2 then
      getglobal("MiniWorksFrameTopNetworkStateIcon"):SetTexUV("icon_wificircle_red")
      getglobal("MiniWorksFrameTopNetworkStateText"):SetText(GetS(4903, "#cc82814", GetS(4906), mapservice.net_flow.cc))
    else
      getglobal("MiniWorksFrameTopNetworkStateIcon"):SetTexUV("icon_wificircle_red")
      getglobal("MiniWorksFrameTopNetworkStateText"):SetText(GetS(7323))
    end
  else
    getglobal("MiniWorksFrameTopNetworkStateIcon"):SetTexUV("icon_wificircle_red")
    getglobal("MiniWorksFrameTopNetworkStateText"):SetText(GetS(7323))
  end
end

local WorksRefreshCD = 0
local WorksRefreshTimes = 0
local WorksCanRefresh = true

function CanRefreshWorksByServer()
  if WorksCanRefresh then
    if WorksRefreshTimes == 0 then
      WorksRefreshCD = 1
    end
    WorksRefreshTimes = WorksRefreshTimes + 1
    return true
  else
    return false
  end
end

function MiniWorksFrame_OnUpdate()
  if 0 < WorksRefreshCD then
    WorksRefreshCD = WorksRefreshCD - arg1
    if 3 <= WorksRefreshTimes then
      WorksCanRefresh = false
    end
    if WorksRefreshCD < 0 then
      InitWorksRefreshInfo()
    end
  end
  if mMeteralLoadState then
    for k, v in pairs(mMeteralLoadState) do
      if v.loading and -1 == ModMgr:isLoadCompleted(k) then
        Log("DownloadOk!!!")
        mMeteralLoadState[k] = nil
        SetMeteralBtnDownloadState(v._btnUI, 2)
        MiniworksUpdateMaterialMods()
      end
    end
  end
  m_ExposureParam.updateCD = m_ExposureParam.updateCD + 1
  if m_ExposureParam.updateCD > 20 then
    m_ExposureParam.updateCD = 0
    if m_ExposureParam:IsNeededReport() then
      Log("MiniWorksFrame_OnUpdate:IsNeededReport:true:")
      m_ExposureParam:Handle()
    end
  end
  if not isEnableNewMiniWorksMain or not isEnableNewMiniWorksMain() then
    if getglobal("MiniWorksMain"):IsShown() then
      GetInst("UIManager"):GetCtrl("MiniWorksMain"):UpdateUI_WaterMark()
      getglobal("MiniWorksFrameWaterMarkFrameFont"):SetText("")
    else
      getglobal("MiniWorksFrameWaterMarkFrame"):SetFrameLevel(1510)
      UpdateUI_WaterMark("MiniWorksFrameWaterMarkFrameFont")
    end
  end
end

function InitWorksRefreshInfo()
  WorksCanRefresh = true
  WorksRefreshCD = 0
  WorksRefreshTimes = 0
end

function FindWorldChangeMaps(worldchangeevent)
  local owid = worldchangeevent.owid
  local fromowid = worldchangeevent.fromowid
  local from_tdr
  if worldchangeevent.from_http == 1 then
    from_tdr = false
  else
    from_tdr = true
  end
  local changes = {}
  local archui, map
  local CurLabel = GetCurLabel()
  local CurTopicObj = GetCurTopicObj()
  if HasUIFrame("HotMap") and getglobal("HotMap"):IsShown() then
    local hotMap = GetInst("UIManager"):GetCtrl("HotMap")
    local listdata = hotMap:GetListInfo()
    local local_owid, m, item
    for i = 1, #listdata do
      local_owid = listdata[i].owid
      m = mapservice.mapInfoCache[local_owid]
      if m and (local_owid == owid or local_owid == fromowid) and m.from_tdr == from_tdr then
        table.insert(changes, {
          listdata[i].name,
          m
        })
        break
      end
    end
  end
  if HasUIFrame("RecommendMapFrame") and getglobal("RecommendMapFrame"):IsShown() then
    local listdata = GetChangeInfo()
    local local_owid, m, item
    for i = 1, #listdata do
      local_owid = listdata[i].owid
      m = mapservice.mapInfoCache[local_owid]
      if m and (local_owid == owid or local_owid == fromowid) and m.from_tdr == from_tdr then
        table.insert(changes, {
          listdata[i].name,
          m
        })
        break
      end
    end
  end
  if getglobal("PopularRecommend"):IsShown() then
    local listdata = GetInst("UIManager"):GetCtrl("PopularRecommend"):GetChangeInfo()
    local local_owid, m, item
    for i = 1, #listdata do
      local_owid = listdata[i].owid
      m = mapservice.mapInfoCache[local_owid]
      if m and (local_owid == owid or local_owid == fromowid) and m.from_tdr == from_tdr then
        table.insert(changes, {
          listdata[i].name,
          m
        })
        break
      end
    end
  end
  if HasUIFrame("CenterCollectArchiveBox") and getglobal("CenterCollectArchiveBox"):IsShown() then
    for i = 1, #mapservice.searchCollectMaps do
      local m = mapservice.searchCollectMaps[i]
      if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
        table.insert(changes, {
          "CenterCollectArchive" .. i,
          m
        })
        break
      end
    end
  elseif getglobal("MiniWorksSelfCenterProductionPage"):IsShown() then
    if g_ProductionMaps then
      for i = 1, #g_ProductionMaps do
        local m = g_ProductionMaps[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "ProductionPageMapBoxArchive" .. i,
            m
          })
          break
        end
      end
    end
  elseif getglobal("MiniWorksSelfCenterSubscribePage"):IsShown() then
    if g_SubscribeDynamicList and g_SubscribeDynamicMapList then
      Log("MiniWorksSelfCenterSubscribePage")
      for i = 1, #g_SubscribeDynamicList do
        for j = 1, #g_SubscribeDynamicMapList do
          if g_SubscribeDynamicList[i].wid == g_SubscribeDynamicMapList[j].owid then
            Log("break: i = " .. i .. ", j = " .. j)
            local m = g_SubscribeDynamicMapList[j]
            local WndName = "SubscribePageBoxWnd" .. i
            local ArchiveName = WndName .. "InfoArchive1"
            table.insert(changes, {ArchiveName, m})
            break
          end
        end
      end
    end
  elseif getglobal("MiniWorksSelfCenterEvaluationInvitePage"):IsShown() then
    for i = 1, #mapservice.expertTaskMaps do
      local m = mapservice.expertTaskMaps[i]
      if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
        table.insert(changes, {
          "EvaluationInvite" .. i,
          m
        })
        break
      end
    end
  elseif CurLabel == 1 then
    if MiniWorks_CurrentSwitchBtn[CurLabel] == 2 then
      for i = 1, #mapservice.chosenMaps do
        local m = mapservice.chosenMaps[i]
        Log("[" .. i .. "]: " .. m.owid .. "," .. tostring(m.from_tdr))
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "ChosenArchive" .. i,
            m
          })
          break
        end
      end
    elseif MiniWorks_CurrentSwitchBtn[CurLabel] == 3 then
      for i = 1, #mapservice.playerMaps do
        local m = mapservice.playerMaps[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "PlayerArchiveBoxPlayerMapsArchive" .. i,
            m
          })
          break
        end
      end
    elseif MiniWorks_CurrentSwitchBtn[CurLabel] == 4 then
      for i = 1, #mapservice.reviewMaps do
        local m = mapservice.reviewMaps[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "ReviewArchive" .. i,
            m
          })
          break
        end
      end
    elseif MiniWorks_CurrentSwitchBtn[CurLabel] == 5 then
      for i = 1, #mapservice.activityMaps do
        local m = mapservice.activityMaps[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "MapActivityArchiveBoxActivityMapsArchive" .. i,
            m
          })
          break
        end
      end
    end
  elseif CurLabel == 3 then
  elseif CurLabel == 4 and CurTopicObj ~= nil then
    for i = 1, #CurTopicObj.maps do
      local m = CurTopicObj.maps[i]
      if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
        table.insert(changes, {
          "ThemeArchive" .. i,
          m
        })
        break
      end
    end
  elseif CurLabel == 5 then
    for i = 1, #mapservice.collectMaps do
      local m = mapservice.collectMaps[i]
      if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
        table.insert(changes, {
          "CollectArchive" .. i,
          m
        })
        break
      end
    end
  elseif CurLabel == 7 then
    if UseNewMiniWorksMain then
      local listdata, local_owid, m
      if HasUIFrame("MiniWorksCommendDetail") and getglobal("MiniWorksCommendDetail"):IsShown() then
        changes = GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):GetLoadCells(owid, fromowid, from_tdr)
      else
        local itemname = {
          "ChoiceCommend",
          "ToYouCommend",
          "ConnoisseurCommend"
        }
        for commendType = 1, 3 do
          listdata = GetInst("MiniWorksService"):GetMainCommendRandom(commendType)
          for i = 1, #listdata do
            local_owid = tonumber(listdata[i])
            m = mapservice.mapInfoCache[local_owid]
            if m and (local_owid == owid or local_owid == fromowid) and m.from_tdr == from_tdr then
              table.insert(changes, {
                "MiniWorksMainListFrame" .. itemname[commendType] .. "FrameItem" .. i,
                m
              })
              break
            end
          end
        end
      end
    else
      for i = 1, #mapservice.mainRecommendMaps do
        local m = mapservice.mainRecommendMaps[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "MainArchiveBoxSectionRecommendArchive" .. i,
            m
          })
          break
        end
      end
      for day_index = 1, #mapservice.mainDaily do
        local daily = mapservice.mainDaily[day_index]
        for i = 1, #daily.maps do
          local m = daily.maps[i]
          if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
            table.insert(changes, {
              "MainArchiveBoxSectionDaily" .. day_index .. "Archive" .. i,
              m
            })
            break
          end
        end
      end
      for i = 1, #mapservice.mainLatestMaps do
        local m = mapservice.mainLatestMaps[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "MainArchiveBoxSectionLatestMapsArchive" .. i,
            m
          })
          break
        end
      end
      for i = 1, #mapservice.mainHotMaps do
        local m = mapservice.mainHotMaps[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "MainArchiveBoxSectionHotMapsArchive" .. i,
            m
          })
          break
        end
      end
      for i = 1, #mapservice.mainWeeklyMaps do
        local m = mapservice.mainWeeklyMaps[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "MainArchiveBoxSectionWeeklyMapsArchive" .. i,
            m
          })
          break
        end
      end
      for i = 1, #mapservice.mainFeaturedGameplayMaps do
        local m = mapservice.mainFeaturedGameplayMaps[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          table.insert(changes, {
            "MainArchiveBoxFeaturedGameplayArchive" .. i,
            m
          })
          break
        end
      end
    end
  elseif CurLabel == 9 then
    local maplist = GetInst("MiniWorksService"):GetDataWithKey("templateMaps") or {}
    for i = 1, #maplist do
      local m = maplist[i]
      if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
        table.insert(changes, {
          "MiniWorksTemplateMapsListArchive" .. i,
          m
        })
        break
      end
    end
  elseif CurLabel == 10 then
    if HasUIFrame("MapTemplateCommend") and getglobal("MapTemplateCommend"):IsShown() then
      local ctrl = GetInst("UIManager"):GetCtrl("MapTemplateCommend")
      if ctrl and ctrl.GetCurDownloadItemFrame then
        local frameName, m = ctrl:GetCurDownloadItemFrame(fromowid, owid, from_tdr)
        if frameName and m then
          table.insert(changes, {frameName, m})
        end
      end
    else
      local maplist = GetInst("MiniWorksService"):GetMapTemplateData() or {}
      for i = 1, #maplist do
        local m = maplist[i]
        if (m.owid == owid or m.owid == fromowid) and m.from_tdr == from_tdr then
          local frameName = ""
          local ctrl = GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate")
          if ctrl and ctrl.GetCurDownFrame then
            local frame = ctrl:GetCurDownFrame(fromowid)
            if frame then
              frameName = frame:GetName()
            end
          end
          table.insert(changes, {frameName, m})
          break
        end
      end
    end
  end
  return changes
end

function MiniWorksFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    MiniWorksFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MapTransfer, function(context)
    NewEventBridgeOldEvent(GameEventType.MapTransfer, context)
    arg1 = GameEventType.MapTransfer
    MiniWorksFrame_OnEvent()
  end)
end

function MiniWorksFrame_OnEvent()
  getglobal("WaitDownMapFrame"):setUpdateTime(1)
  local CurLabel = GetCurLabel()
  if arg1 == "GE_WORLD_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local changes = FindWorldChangeMaps(ge.body.worldchange)
    Log("FindWorldChangeMaps: ")
    for i = 1, #changes do
      local archui = getglobal(changes[i][1])
      local map = changes[i][2]
      if UseNewMiniWorksMain and CurLabel == 7 or getglobal("HotMap"):IsShown() then
        UpdateStatusBtn(changes[i][1], map)
      elseif UseNewMiniWorksMain and CurLabel == 10 then
        UpdateDownloadBtnStatus(changes[i][1], map, true)
      else
        UpdateSingleArchiveDownloadState(archui, map)
      end
    end
    if getglobal("LoadingFrame"):IsShown() then
      UpdateLoadingFrameMapDownload()
    end
    if IsMapDetailInfoShown() and CurArchiveMap then
      local funcBtnUi = getglobal("MiniWorksArchiveInfoFrameTopFuncBtn")
      UpdateFuncBtnDownloadState(funcBtnUi, CurArchiveMap)
    end
    if HasUIFrame("ArchiveInfoFrameEx") and getglobal("ArchiveInfoFrameEx"):IsShown() and CurArchiveMap then
      local funcBtnUi = getglobal("ArchiveInfoFrameExBodyRightFuncBtn")
      UpdateFuncBtnDownloadState(funcBtnUi, CurArchiveMap, "ArchiveInfoFrameEx", true)
    end
    local enventMgr = GetInst("eventMgr")
    enventMgr:dispatch(EnumGameEvent.GameEvent_MapDownLoad, ge)
  elseif arg1 == "GE_MAP_TRANSFER" then
    local ge = GameEventQue:getCurEvent()
    local type = ge.body.maptransfer.type
    local code = ge.body.maptransfer.code
    if type == 1 then
      if code == -10 then
        ShowGameTips(GetS(3850), 3)
      elseif code < 0 then
        ShowGameTips(GetS(3851), 3)
      end
    end
  elseif arg1 == "GIE_OWWATCH_RESULT" then
    local ge = GameEventQue:getCurEvent()
    if ge.body.owresult.result == 4 then
    end
  end
end

function ShowCurWorksFrame(statistics, isWorksMgr)
  MiniworksSelfCenterShowBackBtn(false)
  for i = 1, #t_MiniWorks_FrameName do
    local frame = getglobal(t_MiniWorks_FrameName[i])
    if frame then
      local bShow = false
      if i == CurLabel then
        if t_MiniWorks_FrameName[i] ~= "MiniWorksFrameThemeList" and getglobal("MiniWorksFrameTheme"):IsShown() then
          getglobal("MiniWorksFrameTheme"):Hide()
        end
        bShow = true
      end
      if t_MiniWorks_FrameName[i] == "MiniWorksMain" then
        ShowMiniWorksMain(bShow)
      elseif t_MiniWorks_FrameName[i] == "MiniWorksTemplate" or t_MiniWorks_FrameName[i] == "MiniWorksMapTemplate" or t_MiniWorks_FrameName[i] == "MiniWorksTopic" then
        if t_MiniWorks_FrameName[i] == "MiniWorksTopic" then
          local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
          if not b_topic_opened then
            return
          end
        end
        ShowMiniWorksMVC(bShow, t_MiniWorks_FrameName[i])
      elseif bShow then
        frame:Show()
      else
        frame:Hide()
      end
      if bShow then
        local MiniWorksNoNetworkHintTx = getglobal("MiniWorksFrameNoNetworkHintText")
        local isNoNetwork = GetNetworkState()
        if isNoNetwork == 0 then
          local accountSocketIsOpen = AccountManager.conn and AccountManager.conn.isSocketOpen and AccountManager.conn:isSocketOpen()
          if accountSocketIsOpen then
            isNoNetwork = 1
          end
        end
        if GetNetworkState() == 0 and i == 1 then
          local mwnwhText = GetS(7322)
          MiniWorksNoNetworkHintTx:Show()
          MiniWorksNoNetworkHintTx:SetText(mwnwhText, 150, 100, 50)
          MiniWorksNoNetworkHintTx:ScrollFirst()
          frame:Hide()
        else
          MiniWorksNoNetworkHintTx:Hide()
        end
        if statistics then
          StatisticsTools:gameEvent("MiniWorksFrame", "\230\140\137\233\146\174\229\144\141\229\173\151", t_MiniWorks_FrameName[i])
        end
        if CurLabel == 3 then
          getglobal("MiniWorksFrameLabel3RedTag"):Hide()
        end
      elseif CurLabel == 3 then
        getglobal("MiniWorksFrameLabel3RedTag"):Hide()
      end
    end
  end
  ShowWorksManage(isWorksMgr)
end

function NotifyMiniWorksMainShow()
  if GetInst("MiniUIManager"):IsShown("NewMiniworksAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("NewMiniworks"):NotifyMiniWorksMainShow()
    return
  end
  local name = "MiniWorksMain"
  getglobal("NewMiniWorkMainLoadWaitFrame"):Hide()
  if not mapservice.mainPageDataPulled then
    if MiniWorks_MainShow then
      getglobal("NewMiniWorkMainLoadErrorFrame"):Show()
    end
    return
  end
  if MiniWorks_MainShow then
    if isEnableNewMiniWorksMain and isEnableNewMiniWorksMain() then
      if not getglobal("MiniWorksFrame"):IsShown() or CurLabel ~= 7 then
        return
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp",
        "miniui/miniworld/common",
        "miniui/miniworld/c_miniwork"
      })
      local mainName = "newMiniWorksMain"
      local autoGen = "NewMiniWorksMainAutoGen"
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
        mainName = "newMiniWorksMainV2"
        autoGen = "NewMiniWorksMainV2AutoGen"
      end
      GetInst("MiniUIManager"):OpenUI(mainName, "miniui/miniworld/newMiniWorks", autoGen)
      getglobal("MiniWorksFrameNSearchBtn"):Hide()
    else
      GetInst("UIManager"):Open(name)
      local curTabCtrl = GetInst("UIManager"):GetCtrl(name)
      if curTabCtrl and curTabCtrl.Show then
        curTabCtrl:Show()
      end
      getglobal("MiniWorksFrameNSearchBtn"):Show()
    end
  else
    getglobal("MiniWorksFrameNSearchBtn"):Hide()
    if isEnableNewMiniWorksMain and isEnableNewMiniWorksMain() then
      GetInst("MiniUIManager"):HideUI("NewMiniWorksMainAutoGen")
      getglobal("NewMiniWorkMainLoadErrorFrame"):Hide()
      GetInst("MiniUIManager"):CloseUI("MiniWorksDetailsAutoGen")
      GetInst("MiniUIManager"):CloseUI("MiniWorksTopicsAutoGen")
      GetInst("MiniUIManager"):CloseUI("WorksManageAutoGen")
      GetInst("UIManager"):Close("MapDetailInfo")
      GetInst("UIManager"):Hide(name)
      local curTabCtrl = GetInst("UIManager"):GetCtrl(name)
      if curTabCtrl and curTabCtrl.Hide then
        curTabCtrl:Hide()
      end
      if getglobal("MiniWorksFrameNSearchBtn") then
        getglobal("MiniWorksFrameNSearchBtn"):Hide()
      end
    else
      GetInst("UIManager"):Hide(name)
      local curTabCtrl = GetInst("UIManager"):GetCtrl(name)
      if curTabCtrl and curTabCtrl.Hide then
        curTabCtrl:Hide()
      end
      getglobal("MiniWorksFrameNSearchBtn"):Hide()
    end
  end
  MiniWorks_MainShow = false
end

function ShowMiniWorksMain(bShow)
  MiniWorks_MainShow = bShow
  if bShow then
    getglobal("NewMiniWorkMainLoadWaitFrame"):Show()
  else
    getglobal("NewMiniWorkMainLoadWaitFrame"):Hide()
  end
  if not mapservice.mainPageDataPulled then
    ReqMainPageData()
  else
    NotifyMiniWorksMainShow()
  end
end

function ShowMiniWorksMVC(bShow, frameName)
  local name = frameName
  if bShow then
    GetInst("UIManager"):Open(name)
    local curTabCtrl = GetInst("UIManager"):GetCtrl(name)
    if curTabCtrl and curTabCtrl.Show then
      curTabCtrl:Show()
    end
  else
    GetInst("UIManager"):Hide(name)
    local curTabCtrl = GetInst("UIManager"):GetCtrl(name)
    if curTabCtrl and curTabCtrl.Hide then
      curTabCtrl:Hide()
    end
  end
end

function resetFramePos()
  local switchFrames = {
    {
      name = "MiniWorksMain",
      pos = {
        "topleft",
        "MiniWorksFrame",
        "topleft",
        "180",
        "120"
      }
    }
  }
  for index, value in ipairs(switchFrames) do
    local obj = getglobal(value.name)
    if obj then
      obj:SetPoint(value.pos[1], value.pos[2], value.pos[3], value.pos[4], value.pos[5])
    end
  end
end

local lastStr = GetS(3815)

function ShowMiniWorksMainDetail(bShow, strtxt, frameName, notShowMvc)
  if not notShowMvc then
    if frameName == nil then
      ShowMiniWorksMain(not bShow)
    else
      ShowMiniWorksMVC(not bShow, frameName)
    end
  end
  MiniWorksHideLeftBtns(not bShow)
  getglobal("MiniWorksFrameLabel3"):Hide()
  local tabbg = getglobal("MiniWorksFrameTabBkg")
  if bShow then
    tabbg:Hide()
    getglobal("MiniWorksFrameTitleBkgHelp"):Hide()
    getglobal("MiniWorksFrameCloseBtnNormal"):SetTexUV("btn_return")
    getglobal("MiniWorksFrameCloseBtnPushedBG"):SetTexUV("btn_return")
    getglobal("MiniWorksFrameHelpBtn"):Hide()
    getglobal("MiniWorksFrameTitleName"):SetPoint("left", "MiniWorksFrameTitle", "left", 22, 0)
    strtxt = strtxt and strtxt or lastStr
    lastStr = strtxt
    getglobal("MiniWorksFrameTitleName"):SetText(strtxt)
  else
    tabbg:Show()
    getglobal("MiniWorksFrameCloseBtnNormal"):SetTexUV("btn_close")
    getglobal("MiniWorksFrameCloseBtnPushedBG"):SetTexUV("btn_close")
    getglobal("MiniWorksFrameHelpBtn"):Show()
    getglobal("MiniWorksFrameTitleBkgHelp"):Show()
    getglobal("MiniWorksFrameTitleName"):SetPoint("left", "MiniWorksFrameTitle", "left", 77, 0)
    getglobal("MiniWorksFrameTitleName"):SetText(GetS(3815))
  end
end

function HandleGmMapCommands(map)
  if nextMapSetChosen then
    nextMapSetChosen = false
    SetMapChosen(map, true)
    return true
  elseif nextMapCancelChosen then
    nextMapCancelChosen = false
    SetMapChosen(map, false)
    return true
  elseif nextMapSetBlack then
    nextMapSetBlack = false
    SetMapBlack(map, true)
    return true
  elseif nextMapCancelBlack then
    nextMapCancelBlack = false
    SetMapBlack(map, false)
    return true
  elseif nextMapCopyOwid then
    nextMapCopyOwid = false
    GetClientInfo():clickCopy(tostring(map.owid))
    ShowGameTips("Copy: " .. map.owid, 3)
    return true
  end
  return false
end

function GetMapFromArchiveUi(archui)
  local archindex = archui:GetClientID()
  local arch_ui_name = archui:GetName()
  local map
  local isSearchResult = false
  local newVersion = ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong")
  if getglobal("MiniWorksSelfCenterProductionPage"):IsShown() then
    if g_ProductionMaps and 0 < #g_ProductionMaps then
      map = g_ProductionMaps[archindex]
    end
  elseif getglobal("MiniWorksSelfCenterSubscribePage"):IsShown() then
    map = GetSubscribeDynamicMapFromArchive(archui)
  elseif CurLabel == 1 then
    if arch_ui_name:find("ChosenArchive") then
      if newVersion then
        local realIndex = 8 - archindex
        if 0 < MapShowIndex.UpdateChosenArchive - realIndex then
          archindex = MapShowIndex.UpdateChosenArchive - realIndex
        else
          archindex = #mapservice.chosenMaps + MapShowIndex.UpdateChosenArchive - realIndex
        end
      end
      map = mapservice.chosenMaps[archindex]
      if map and map.owid then
        local tempMap = mapservice.mapInfoCache[map.owid]
        if tempMap and tempMap.like then
          map.like = tempMap.like
        end
      end
    elseif arch_ui_name:find("PlayerArchiveBox") then
      if arch_ui_name:find("ActivityMaps") then
      elseif arch_ui_name:find("PlayerMaps") then
        if newVersion then
          local realIndex = 8 - archindex
          if 0 < MapShowIndex.UpdateSectionMaps - realIndex then
            archindex = MapShowIndex.UpdateSectionMaps - realIndex
          else
            archindex = #mapservice.playerMaps + MapShowIndex.UpdateSectionMaps - realIndex
          end
        end
        map = mapservice.playerMaps[archindex]
      end
    elseif arch_ui_name:find("Review") then
      map = mapservice.reviewMaps[archindex]
    elseif arch_ui_name:find("ActivityArchiveBox") then
      map = mapservice.activityMaps[archindex]
    elseif arch_ui_name:find("ConnoisseurArchive") then
      map = mapservice.expertMaps[archindex]
    end
  elseif CurLabel == 3 and getglobal("MiniWorksSelfCenterEvaluationInvitePage"):IsShown() then
    map = mapservice.expertTaskMaps[archindex]
  elseif CurLabel == 4 then
    map = CurTopicObj.maps[archindex]
  elseif CurLabel == 5 then
    map = mapservice.collectMaps[archindex]
  elseif CurLabel == 6 then
  elseif CurLabel == 7 then
    local section_ui = archui:GetParentFrame()
    if section_ui then
      if arch_ui_name:find("SectionRecommend") then
        map = mapservice.mainRecommendMaps[archindex]
      elseif arch_ui_name:find("SectionDaily") then
        local day_index = section_ui:GetClientID()
        local daily = mapservice.mainDaily[day_index] or {}
        if daily and daily.maps then
          map = daily.maps[archindex]
        end
      elseif arch_ui_name:find("SectionLatestMaps") then
        map = mapservice.mainLatestMaps[archindex]
      elseif arch_ui_name:find("SectionHotMaps") then
        map = mapservice.mainHotMaps[archindex]
      elseif arch_ui_name:find("SectionWeeklyMaps") then
        map = mapservice.mainWeeklyMaps[archindex]
      elseif arch_ui_name:find("OptimalConnoisseurMaps") then
        map = mapservice.mainOptimalMaps[archindex]
      elseif arch_ui_name:find("ConnoisseurMap") then
        map = mapservice.mainExpertMaps[archindex]
      elseif arch_ui_name:find("FeaturedGameplay") then
        map = mapservice.mainFeaturedGameplayMaps[archindex]
      end
    end
  elseif CurLabel == 9 then
    local maplist = GetInst("MiniWorksService"):GetDataWithKey("templateMaps") or {}
    map = maplist[archindex]
  elseif CurLabel == 10 then
    local maplist = GetInst("MiniWorksService"):GetMapTemplateData() or {}
    map = maplist[archindex]
  end
  if map then
    Log("GetMapFromArchiveUi " .. arch_ui_name .. " -> " .. tostring(map.owid))
  else
    Log("GetMapFromArchiveUi " .. arch_ui_name .. " -> nil")
  end
  return map, isSearchResult
end

function WorksArchive_OnClick()
  Log("WorksArchive_OnClick")
  local archindex = this:GetClientID()
  WorksArchiveMsgCheck.archindex = archindex
  local map, isSearchResult = GetMapFromArchiveUi(this)
  if not map then
    return
  end
  local appendReportInfo = {}
  WorksArchiveMsgCheck.mapinfo = map
  standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], "MapCard1", "click", {
    {
      slot = tostring(archindex),
      cid = tostring(map.owid)
    }
  })
  local verify = BreakLawMapControl:VerifyMapID(map.owid)
  if verify == 1 then
    ShowGameTips(GetS(10565), 3)
    return
  elseif verify == 2 then
    ShowGameTips(GetS(3636), 3)
    return
  end
  if map.owid then
    local tempMap = mapservice.mapInfoCache[map.owid]
    if tempMap and tempMap.like then
      map.like = tempMap.like
    end
  end
  if setReportParamsCache then
    setReportParamsCache("3", "MINI_WORKSHOP_SUBJECT_1", "SubjectCard", g_stat_game_src.game_from_workshop_subjectcard_detail)
  end
  ShowMiniWorksMapDetail(map, {fromUiLabel = CurLabel, fromUiPart = nil}, nil, appendReportInfo)
  local m_ExposureParam = Miniwork_Get_ExposureParam()
  m_ExposureParam:HandleClick(this:GetName(), 2)
  MapDownloadReportMgr:SetMiniWorkHomepageSubType(this:GetName())
  local downBtnUI = this:GetName() .. "FuncBtn"
  MiniworkDownBtnReporePostion(downBtnUI, map)
end

function MapFuncBtn_OnClick(funcBtnUi, map, options, frameName)
  local CurLabel = GetCurLabel()
  map.display_rank = map.display_rank or 0
  Log("MapFuncBtn_OnClick btn=" .. funcBtnUi:GetName() .. "  display_rank:" .. map.display_rank .. "  author_uin:" .. map.author_uin)
  options = options or {}
  if funcBtnUi and map then
    HeadFrameCtrl:SaveFrameIdByUin(map.author_uin, map.author_frame_id)
    if getglobal(funcBtnUi:GetName() .. "Name1"):IsShown() then
      if frameName and frameName == "ArchiveInfoFrameEx" then
        local cid = map and map.owid and tostring(map.owid) or "0"
        ArchiveInfoFrameExFrame_StandReportSingleEvent("MINI_MAP_DETAIL_1", "MapDownload", "click", {cid = cid})
        ReportEventToAppsFlyer("48", "MINI_MAP_DETAIL_1", "MapDownload", "click", "MapID", cid)
        local state = GetMapDownloadBtnState(map)
        if 0 < state.progress then
          ArchiveInfoFrameExFrame_StandReportSingleEvent("MINI_MAP_DETAIL_1", "MapDownload", "map_continue", {cid = cid})
        else
          ArchiveInfoFrameExFrame_StandReportSingleEvent("MINI_MAP_DETAIL_1", "MapDownload", "map_download", {cid = cid})
        end
      end
      if frameName and frameName == "MiniWorksFrameChosen" then
        local type = MiniWorks_CurrentSwitchBtn[CurLabel]
        local state = GetMapDownloadBtnState(map)
        if 0 < state.progress then
          standReportEvent("3", reportWorksCardName[6 + type], "DownloadButton", "map_continue", {
            cid = tostring(map.owid),
            slot = tostring(options.slot)
          })
        else
          standReportEvent("3", reportWorksCardName[6 + type], "DownloadButton", "map_download", {
            cid = tostring(map.owid),
            slot = tostring(options.slot)
          })
        end
      end
      local verify = BreakLawMapControl:VerifyMapID(map.owid)
      if verify == 1 then
        ShowGameTips(GetS(10559), 3)
        return
      elseif verify == 2 then
        ShowGameTips(GetS(3632), 3)
        return
      end
      local download_fail = false
      if getglobal("MiniWorksFrame"):IsShown() then
        if map.display_rank == 2 and mapservice.net_flow.wait and 0 < mapservice.net_flow.wait then
          MessageBox(20, GetS(1064), function(btn)
            if btn == "left" then
              SearchSelectRoomOWByUin(map.author_uin, map.owid, map)
            elseif btn == "right" then
              options.statisticsDownload = true
              if not DownloadMap(map, options) then
                download_fail = true
              end
            end
          end)
        else
          options.statisticsDownload = true
          if not DownloadMap(map, options) then
            download_fail = true
          end
        end
      elseif not DownloadMap(map, options) then
        download_fail = true
      end
      if download_fail and frameName and frameName == "ArchiveInfoFrameEx" then
        local cid = map and map.owid and tostring(map.owid) or "0"
        ArchiveInfoFrameExFrame_StandReportSingleEvent("MINI_MAP_DETAIL_1", "MapDownload", "map_download_failed", {cid = cid})
      end
      local supportlang = map.translate_supportlang or 0
      local sourcelang = map.translate_sourcelang or 0
      if 0 >= supportlang - math.pow(2, sourcelang) then
        supportlang = -1
      end
      MapDownloadReportMgr:TryReportMapDownload(map.owid, supportlang)
      MiniworkDownBtnReporePostion(funcBtnUi:GetName(), map)
    elseif getglobal(funcBtnUi:GetName() .. "Name2"):IsShown() then
      if GetInst("UIManager"):GetCtrl("MapRecommend") then
        if GetInst("UIManager"):GetCtrl("MapRecommend"):GetIsShowMore() then
          standReportEvent("10001", "CONTENT_PAGE_1_MORE", "game_detail_single", "click", standReportDetailMapParam)
        else
          standReportEvent("10001", "CONTENT_PAGE_1", "game_detail_single", "click", standReportDetailMapParam)
        end
      end
      if frameName and frameName == "ArchiveInfoFrameEx" or frameName == "MiniWorksFrameChosen" then
        local cid = map and map.owid and tostring(map.owid) or "0"
        if frameName == "ArchiveInfoFrameEx" then
          ArchiveInfoFrameExFrame_StandReportSingleEvent("MINI_MAP_DETAIL_1", "SinglePlayer", "click", {cid = cid})
        elseif frameName == "MiniWorksFrameChosen" then
          local type = MiniWorks_CurrentSwitchBtn[CurLabel]
          standReportEvent("3", reportWorksCardName[6 + type], "SinglePlayer", "click", {
            cid = tostring(map.owid),
            slot = tostring(options.slot)
          })
        end
        local hundredNum, tenNum, singleNum = 0, 1, 0
        hundredNum = isMapOwner(map)
        singleNum = getMapWorldType(map)
        local standby1 = hundredNum * 100 + tenNum * 10 + singleNum
        InsertStandReportGameOpenParamArg({
          cid = tostring(cid),
          standby1 = tostring(standby1),
          sceneid = "48",
          cardid = "MINI_MAP_DETAIL_1",
          compid = "SinglePlayer"
        })
        if frameName == "MiniWorksFrameChosen" then
          InsertStandReportGameOpenParamArg({
            sceneid = "3",
            cardid = reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[CurLabel]]
          })
        end
      end
      local verify = BreakLawMapControl:VerifyMapID(map.owid)
      if verify == 1 then
        ShowGameTips(GetS(10561), 3)
        return
      elseif verify == 2 then
        ShowGameTips(GetS(3632), 3)
        return
      end
      if EnterDownloadedMap(map) then
        if getglobal("MiniWorksFrame"):IsShown() then
          SetEnterMainMenuBy("MiniWork")
          SetIsMiniWorksGotoCenter(true)
          if HasUIFrame("MiniWorksCommendDetail") and getglobal("MiniWorksCommendDetail"):IsShown() then
            EnterMainMenuInfo.CommendType = GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):GetCommendType()
          end
          if HasUIFrame("MiniWorksPopups") and getglobal("MiniWorksPopups"):IsShown() then
            GetInst("UIManager"):Close("MiniWorksPopups")
          end
        elseif getglobal("PlayerExhibitionCenter"):IsShown() then
          SetEnterMainMenuBy("PlayerCenter")
        end
        if HasUIFrame("PopularRecommend") and getglobal("PopularRecommend"):IsShown() then
          GetInst("UIManager"):Close("PopularRecommend")
        end
        local eventMgr = GetInst("eventMgr")
        eventMgr:dispatch(EnumGameEvent.EnterRoom_OnNormalEnterRoom)
        GetInst("UIManager"):Close("CloudServerLobby")
        GetInst("UIManager"):Close("ComeBackEntrance")
        UIFrameMgr:hideAllFrame()
        ShowLoadingFrame()
      end
    elseif getglobal(funcBtnUi:GetName() .. "Name3"):IsShown() then
      StopDownloadMap(map)
      if frameName and frameName == "ArchiveInfoFrameEx" then
        local cid = map and map.owid and tostring(map.owid) or "0"
        ArchiveInfoFrameExFrame_StandReportSingleEvent("MINI_MAP_DETAIL_1", "MapDownload", "map_pause", {cid = cid})
      end
      if frameName and frameName == "MiniWorksFrameChosen" then
        local type = MiniWorks_CurrentSwitchBtn[CurLabel]
        standReportEvent("3", reportWorksCardName[6 + type], "DownloadButton", "map_pause", {
          cid = tostring(map.owid),
          slot = tostring(options.slot)
        })
      end
    end
  end
end

function WorksArchiveTemplateFuncBtn_OnClick()
  local archui = this:GetParentFrame()
  
  local function checkUI(archui)
    if archui then
      local archindex = archui:GetClientID()
      MapDownloadReportMgr:SetMiniWorkHomepageSubType(archui:GetName())
      Log("WorksArchiveTemplateFuncBtn_OnClick")
      local map, isSearchResult = GetMapFromArchiveUi(archui)
      if map then
        if HandleGmMapCommands(map) then
          return
        end
        local funcBtnUi = getglobal(archui:GetName() .. "FuncBtn")
        local num = 0
        local archiveNum = 0
        local uin = AccountManager:getUin()
        if map.author_uin == uin then
          archiveNum = GetCreateArchiveNum()
          num = CreateArchiveMaxNum()
        else
          archiveNum = GetDownArchiveNum()
          num = DownArchiveMaxNum()
        end
        local btnstate = GetMapDownloadBtnState(map)
        if archiveNum >= num and not getglobal(funcBtnUi:GetName() .. "Name2"):IsShown() and btnstate.buttontype ~= DOWNBTN_PAUSE_DOWNLOAD and btnstate.buttontype ~= DOWNBTN_CONTINUE_DOWNLOAD then
          if map.author_uin == uin and CanShowNotEnoughArchiveWithOperate(function()
            checkUI(archui)
          end) then
            return
          end
          local text = GetS(10)
          MessageBox(4, text)
          return
        end
        if setReportParamsCache then
          setReportParamsCache("3", "MINI_WORKSHOP_SUBJECT_1", "SubjectCard", g_stat_game_src.game_from_workshop_subjectcard)
        end
        MapFuncBtn_OnClick(funcBtnUi, map, {
          fromUiLabel = CurLabel,
          fromUiPart = nil,
          slot = archindex
        }, "MiniWorksFrameChosen", isSearchResult)
      end
    end
  end
  
  checkUI(archui)
end

function MiniWorksFrameSetBlackBtn_OnClick()
  nextMapSetBlack = true
end

function MiniWorksFrameCancelBlackBtn_OnClick()
  nextMapCancelBlack = true
end

function MiniWorksFrameSetChosenBtn_OnClick()
  nextMapSetChosen = true
end

function MiniWorksFrameCancelChosenBtn_OnClick()
  nextMapCancelChosen = true
end

function MiniWorksFrameCopyOwidBtn_OnClick()
  nextMapCopyOwid = true
end

function MiniWorksFrameGmReviewBtn_OnClick()
  MiniworksGotoLabel(2)
end

function MiniWorksFrame_SetFilter(label, order)
  Log("MiniWorksFrame_SetFilter: " .. label .. ", " .. order)
  if CurLabel == 1 then
    if MiniWorks_CurrentSwitchBtn[1] == 1 then
      MiniWorksFrameConnoisseur_SetFilter(label, order)
    elseif MiniWorks_CurrentSwitchBtn[1] == 2 then
      MiniWorksFrameChosen_SetFilter(label, order)
    elseif MiniWorks_CurrentSwitchBtn[1] == 3 then
      MiniWorksFramePlayer_SetFilter(label, order)
    elseif MiniWorks_CurrentSwitchBtn[1] == 4 then
      MiniWorksFrameReview_SetFilter(label, order)
    end
  elseif CurLabel == 3 then
  elseif CurLabel == 5 then
    MiniWorksFrameCollect_SetFilter(label, order)
  end
end

function ShowMapDetail(map, options)
  if map then
    options = options or {}
    local wdesc = CreateWorldDescFromMap(map)
    PrintMapInfo(map)
    if isEnableNewLobby and isEnableNewLobby() then
      GetInst("lobbyDataManager"):SetCurSelectedArchiveData(wdesc.worldid)
    else
      ArchiveWorldDesc = wdesc
      ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
    end
    CurArchiveMap = map
    CurArchiveMapOptions = options
    ShowMapDetailInfo()
  end
end

local checkdelayminiwork = true

function MiniWorksFrame_BuriedDatapoints()
  if checkdelayminiwork == true then
    local playeractive = AccountManager:get_active_days()
    local playermod
    if 2 <= playeractive then
      playermod = 1
    else
      playermod = 0
    end
    statisticsGameEventNew(56103, AccountManager:getUin(), playermod)
    checkdelayminiwork = false
    threadpool:work(function()
      threadpool:wait(300)
      checkdelayminiwork = true
    end)
  end
end

local mainFrameFirstShow = true
local Section_Archive_Max = 20
local section_header_h = 45
local section_heights = {}
local indicator_num = 5
local curPictureIndex = 1
local curPictureTime = 0

function MiniWorksFrameMain_OnShow()
  Log("MiniWorksFrameMain_OnShow")
  ReqMainPageData()
  if mainFrameFirstShow then
    mainFrameFirstShow = false
    UpdateSectionLayout("MainArchiveBoxSectionWeeklyMaps")
    UpdateSectionLayout("MainArchiveBoxSectionConnoisseurMaps")
    UpdateSectionLayout("MainArchiveBoxSectionLatestMaps")
    UpdateSectionLayout("MainArchiveBoxSectionHotMaps")
    UpdateSectionLayout("MainArchiveBoxSectionRecommend")
    UpdateSectionLayout("MainArchiveBoxFeaturedGameplay")
    UpdateSectionLayout("MainArchiveBoxOptimalConnoisseurMaps")
  else
    UpdateWeeklyMaps()
    UpdateLatestMaps()
    UpdateHotMaps()
    UpdateRecommendMaps()
    UpdateFeaturedGameplayMaps()
  end
  curPictureTime = 0
end

function MiniWorksFrameMain_OnHide()
  ShowLoadLoopFrame(false)
  CancelAllDownloadingThumbnails()
  if GetInst("UIManager"):GetCtrl("MiniWorksMain") then
    GetInst("UIManager"):GetCtrl("MiniWorksMain"):report_map_load_interrupt()
  end
end

function MiniWorksFrameMain_OnUpdate()
  local deltatime = arg1
  if curPictureIndex then
    curPictureTime = curPictureTime + deltatime
    local pictureData = mapservice.mainPictures[curPictureIndex]
    if pictureData and curPictureTime > pictureData.staytime then
      MainArchiveBoxPublicityRightBtn_OnClick()
    end
  end
end

function MiniWorksFrameMain_OnPicturesPulled()
  Log("pictures pulled")
  getglobal("MainArchiveBoxPublicity"):Show()
  MiniWorksFrameMain_SwitchPicture(curPictureIndex)
end

function MainArchiveBoxPublicityLeftBtn_OnClick()
  MiniWorksFrameMain_SwitchPicture(curPictureIndex - 1)
end

function MainArchiveBoxPublicityRightBtn_OnClick()
  MiniWorksFrameMain_SwitchPicture(curPictureIndex + 1)
end

function MainArchiveBoxPublicityCenterBtn_OnClick()
  Log("MainArchiveBoxPublicityCenterBtn_OnClick: " .. curPictureIndex)
  local pictureData = mapservice.mainPictures[curPictureIndex]
  if pictureData then
    local jump_type = pictureData.jump_type
    local jump_id = pictureData.jump_id
    if jump_type == 1 then
      JumpToShowSingleMap(jump_id, curPictureIndex)
    elseif jump_type == 2 then
      JumpToTopic(jump_id)
    elseif jump_type == 18 then
      MiniworksGotoLabel(8)
    end
    statisticsGameEvent(402, "%d", curPictureIndex)
  end
end

local statistics_403 = {}

function MiniWorksFrameMain_SwitchPicture(index)
  Log("MiniWorksFrameMain_SwitchPicture " .. index)
  local count = #mapservice.mainPictures
  index = (index - 1) % count + 1
  curPictureIndex = index
  curPictureTime = 0
  if not statistics_403[index] then
    statisticsGameEvent(403, "%d", index)
    statistics_403[index] = 1
  end
  local pic_ui_names = {
    "MainArchiveBoxPublicityPicLeft",
    "MainArchiveBoxPublicityPicCenter",
    "MainArchiveBoxPublicityPicRight"
  }
  local btn_ui_names = {
    "MainArchiveBoxPublicityLeftBtn",
    "MainArchiveBoxPublicityCenterBtn",
    "MainArchiveBoxPublicityRightBtn"
  }
  local pic_indices = {
    (index - 1 - 1) % count + 1,
    index,
    (index + 1 - 1) % count + 1
  }
  for i = 1, 3 do
    local pic_ui_name = pic_ui_names[i]
    local btn_ui_name = btn_ui_names[i]
    local pictureData = mapservice.mainPictures[pic_indices[i]]
    if pictureData then
      getglobal(btn_ui_name):Show()
      getglobal(pic_ui_name):Show()
      getglobal(pic_ui_name):SetTexture("ui/mobile/texture2/bigtex/ckjm_diban04.png")
      local cachePath = "data/http/thumbs/" .. GetCacheFileNameFromUrl(pictureData.url)
      DownloadThumbnail({
        pictureData.url
      }, cachePath, pic_ui_name, nil)
    else
      getglobal(btn_ui_name):Hide()
      getglobal(pic_ui_name):Hide()
    end
  end
  for i = 1, indicator_num do
    if i == curPictureIndex then
      getglobal("MainArchiveBoxPublicityIndicator" .. i):SetTexUV("mngf_icon10")
    else
      getglobal("MainArchiveBoxPublicityIndicator" .. i):SetTexUV("mngf_icon11")
    end
  end
end

function JumpToShowSingleMap(owid, curPictureIndex)
  Log("JumpToShowSingleMap " .. owid .. ", " .. curPictureIndex)
  ReqMapInfo({owid}, RespJumpToShowSingleMap, curPictureIndex)
end

function RespJumpToShowSingleMap(maps, pictureIndex)
  local map = maps[1]
  ShowMapDetail(map, {
    fromUiLabel = CurLabel,
    fromUiPart = "main_pictures_" .. pictureIndex
  })
end

local jumpingTopicId

function JumpToTopic(topic_id)
  if topic_id then
    jumpingTopicId = topic_id
    ReqTopicList()
  end
end

function IsJumpingToTopic()
  return iif(jumpingTopicId, true, false)
end

function RespJumpToTopic()
  if jumpingTopicId then
    for i = 1, #mapservice.topics do
      if mapservice.topics[i].id == jumpingTopicId then
        jumpingTopicId = nil
        MiniworksGotoLabel(4)
        JumpToTopicByIndex(i)
        break
      end
    end
  end
end

function MiniworksMain_SetHorizonLineSize(textName)
end

function MiniWorksFrameMain_OnLatestMapsPulled()
  UpdateLatestMaps()
  getglobal("MainArchiveBoxSectionLatestMapsHeaderText"):SetText(mapservice.mainLatestMapsTitle)
  MiniworksMain_SetHorizonLineSize("MainArchiveBoxSectionLatestMapsHeaderText")
end

function UpdateLatestMaps()
  UpdateSectionMaps("MainArchiveBoxSectionLatestMaps", mapservice.mainLatestMaps)
  UpdateMainLayout()
end

function MainArchiveBoxSectionLatestMapsRefresh_OnClick()
  if CanRefreshWorksByServer() then
    ReqMainLatestMaps()
  else
    MiniWorksFrameMain_OnLatestMapsPulled()
  end
end

function MiniWorksFrameMain_OnWeeklyMapsPulled()
  Log("MiniWorksFrameMain_OnWeeklyMapsPulled:")
  UpdateWeeklyMaps()
  getglobal("MainArchiveBoxSectionWeeklyMapsHeaderText"):SetText(mapservice.mainWeeklyMapsTitle)
  MiniworksMain_SetHorizonLineSize("MainArchiveBoxSectionWeeklyMapsHeaderText")
end

function UpdateWeeklyMaps()
  Log("UpdateWeeklyMaps:")
  UpdateSectionMaps("MainArchiveBoxSectionWeeklyMaps", mapservice.mainWeeklyMaps)
  UpdateMainLayout()
end

function MainArchiveBoxSectionWeeklyMapsRefresh_OnClick()
  if CanRefreshWorksByServer() then
    ReqMainWeeklyMaps()
  else
    MiniWorksFrameMain_OnWeeklyMapsPulled()
  end
end

function MiniWorksFrameMain_OnConnoisseurMapsPulled()
  Log("MiniWorksFrameMain_OnConnoisseurMapsPulled:")
  UpdateConnoisseurMaps()
  getglobal("MainArchiveBoxSectionConnoisseurMapsHeaderText"):SetText(mapservice.mainExpertMapsTitle)
  MiniworksMain_SetHorizonLineSize("MainArchiveBoxSectionConnoisseurMapsHeaderText")
end

function UpdateConnoisseurMaps()
  Log("UpdateConnoisseurMaps:")
  UpdateSectionMaps("MainArchiveBoxSectionConnoisseurMaps", mapservice.mainExpertMaps)
  UpdateMainLayout()
end

function MainArchiveBoxSectionConnoisseurMapsRefresh_OnClick()
  if CanRefreshWorksByServer() then
    ReqMainExpertMaps()
  else
    MiniWorksFrameMain_OnConnoisseurMapsPulled()
  end
end

function MiniWorksFrameMain_OnHotMapsPulled()
  UpdateHotMaps()
  getglobal("MainArchiveBoxSectionHotMapsHeaderText"):SetText(mapservice.mainHotMapsTitle)
  MiniworksMain_SetHorizonLineSize("MainArchiveBoxSectionHotMapsHeaderText")
end

function UpdateHotMaps()
  UpdateSectionMaps("MainArchiveBoxSectionHotMaps", mapservice.mainHotMaps)
  UpdateMainLayout()
end

function MainArchiveBoxSectionHotMapsRefresh_OnClick()
  if CanRefreshWorksByServer() then
    ReqMainHotMaps()
  else
    MiniWorksFrameMain_OnHotMapsPulled()
  end
end

function MiniWorksFrameMain_OnRecommendsUpdated()
  UpdateRecommendMaps()
  getglobal("MainArchiveBoxSectionRecommendHeaderText"):SetText(mapservice.mainRecommendTitle)
end

function UpdateRecommendMaps()
  UpdateSectionMaps("MainArchiveBoxSectionRecommend", mapservice.mainRecommendMaps)
  UpdateMainLayout()
end

function MainArchiveBoxSectionRecommendRefresh_OnClick()
  if CanRefreshWorksByServer() then
    ReqMainRecommendMaps()
  else
    MiniWorksFrameMain_OnRecommendsUpdated()
  end
end

local nextPullDailyIndex = 1

function MiniWorksFrameMain_OnDailyPulled(index)
end

function MainArchiveBoxMoreMap_OnClick()
  ReqMainDaily(nextPullDailyIndex)
end

function MainArchiveBox_OnMoveFinished()
end

function UpdateSectionMaps(section_ui_name, maps)
  Log("UpdateSectionMaps " .. section_ui_name)
  if maps == nil or #maps == 0 or GetNetworkState() == 0 then
    getglobal(section_ui_name):Hide()
  else
    getglobal(section_ui_name):Show()
  end
  local realcount = 0
  local newVersion = false
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") and string.find(section_ui_name, "PlayerArchiveBoxPlayerMaps") then
    newVersion = true
  end
  for i = 1, 100 do
    if not HasUIFrame(section_ui_name .. "Archive" .. i) then
      break
    end
    local archui = getglobal(section_ui_name .. "Archive" .. i)
    if newVersion then
      if maps and i <= #maps and i <= 8 then
        realcount = i
        MapShowIndex.UpdateSectionMaps = MapShowIndex.UpdateSectionMaps or 0
        local maxNum = #maps
        MapShowIndex.UpdateSectionMaps = MapShowIndex.UpdateSectionMaps % maxNum + 1
        local map = maps[MapShowIndex.UpdateSectionMaps]
        archui:Show()
        if string.find(section_ui_name, "ConnoisseurMaps") then
          UpdateSingleConnoisseurArchive(archui, map, true)
        else
          UpdateSingleArchive(archui, map, {hideRankTag = false})
        end
      else
        archui:Hide()
        if string.find(section_ui_name, "ConnoisseurMaps") then
          UpdateSingleConnoisseurArchive(archui, nil)
        else
          UpdateSingleArchive(archui, nil)
        end
      end
    elseif maps and i <= #maps then
      realcount = i
      local map = maps[i]
      archui:Show()
      if string.find(section_ui_name, "ConnoisseurMaps") then
        UpdateSingleConnoisseurArchive(archui, map, true)
      else
        UpdateSingleArchive(archui, map, {hideRankTag = false})
      end
    else
      archui:Hide()
      if string.find(section_ui_name, "ConnoisseurMaps") then
        UpdateSingleConnoisseurArchive(archui, nil)
      else
        UpdateSingleArchive(archui, nil)
      end
    end
  end
  local archiveHeight = SingleArchiveHeight
  local col = 2
  if string.find(section_ui_name, "ConnoisseurMaps") then
    archiveHeight = 346
    col = 4
  end
  totalHeight = section_header_h + math.ceil(realcount / col) * archiveHeight + 8
  section_heights[section_ui_name] = totalHeight
  local section_width = getglobal(section_ui_name):GetWidth()
  getglobal(section_ui_name):SetSize(section_width, totalHeight)
end

function UpdateSectionLayout(section_ui_name)
  for i = 1, 999 do
    if not HasUIFrame(section_ui_name .. "Archive" .. i) then
      break
    end
    local archive = getglobal(section_ui_name .. "Archive" .. i)
    if string.find(section_ui_name, "ConnoisseurMaps") then
      local row = math.floor((i - 1) / 4)
      local col = (i - 1) % 4
      archive:SetPoint("topleft", section_ui_name, "topleft", col * 270 + 13, section_header_h + row * 346)
    else
      local row = math.floor((i - 1) / 2)
      if (i - 1) % 2 == 0 then
        archive:SetPoint("topright", section_ui_name, "top", -8, section_header_h + 4 + row * SingleArchiveHeight)
      else
        archive:SetPoint("topleft", section_ui_name, "top", 8, section_header_h + 4 + row * SingleArchiveHeight)
      end
    end
    archive:Hide()
  end
end

function UpdateMainLayout()
  Log("UpdateMainLayout")
  local layout_uis = {
    "MainArchiveBoxSectionWeeklyMaps",
    "MainArchiveBoxSectionConnoisseurMaps",
    "MainArchiveBoxSectionLatestMaps",
    "MainArchiveBoxSectionHotMaps",
    "MainArchiveBoxSectionRecommend",
    "MainArchiveBoxFeaturedGameplay",
    "MainArchiveBoxOptimalConnoisseurMaps"
  }
  local plane_name = "MainArchiveBoxPlane"
  local y = 158
  for i = 1, #layout_uis do
    local ui_name = layout_uis[i]
    local ui_obj = getglobal(ui_name)
    ui_obj:SetPoint("top", plane_name, "top", 0, y)
    if ui_obj:IsShown() then
      y = y + ui_obj:GetHeight() + 14
    end
    local ui_obj_mapbkg = getglobal(layout_uis[i] .. "MapBkg")
    ui_obj_mapbkg:SetSize(ui_obj:GetWidth(), ui_obj:GetHeight() - 36)
  end
  local plane_width = getglobal(plane_name):GetWidth()
  local totalHeight = y
  local containerHeight = getglobal("MainArchiveBox"):GetRealHeight()
  totalHeight = clamp(totalHeight, containerHeight, nil)
  getglobal(plane_name):SetSize(plane_width, totalHeight)
end

function ConnoisseurInfo_OnClick()
  local uin = tonumber(this:GetClientString())
  print("kekeke ConnoisseurInfo_OnClick", uin)
  SearchPlayerByUin(uin)
end

function SetHeadInfo(headUI, headFrameUI, uin)
  if uin and 0 < uin then
    local t_exhibition = _G.t_exhibition
    threadpool:work(function()
      t_exhibition:GetPlayerProfileByUin(uin, function(ret)
        if ret and ret.ret == 0 then
          local t_exhibition = _G.t_exhibition
          if ret.profile then
            t_exhibition.setRetToPoolByUin(ret, uin)
            local RoleInfo = ret.profile.RoleInfo
            if RoleInfo and RoleInfo.NickName then
              HeadCtrl:SetPlayerHeadByUin(headUI, uin, RoleInfo.head_id, RoleInfo.SkinID, RoleInfo.HasAvatar)
              if RoleInfo.head_frame_id then
                HeadFrameCtrl:SetPlayerheadFrame(headFrameUI, tonumber(RoleInfo.head_frame_id))
              end
            end
          end
        end
      end)
    end)
  end
end

function ConnoisseurArchiveTemplate_OnClick()
  local uiName = this:GetName()
  local index = this:GetClientID()
  WorksArchiveMsgCheck.archindex = index
  local map
  local MapShowIndex = GetMapShowIndex()
  local commentUin
  if string.find(uiName, "CenterConnoisseurArchive") then
    map = mapservice.searchExpertMaps[index]
    commentUin = ns_playercenter.op_uin
  elseif string.find(uiName, "ConnoisseurArchive") then
    local newVersion = ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong")
    if newVersion then
      local realIndex = 8 - index
      if MapShowIndex.UpdateConnoisseurArchive - realIndex > 0 then
        index = MapShowIndex.UpdateConnoisseurArchive - realIndex
      else
        index = #mapservice.expertMaps + MapShowIndex.UpdateConnoisseurArchive - realIndex
      end
    end
    local mapData = FilterConnoisseurArchive()
    map = mapData[index]
    if map and map.owid then
      local tempMap = mapservice.mapInfoCache[map.owid]
      if tempMap and tempMap.like then
        map.like = tempMap.like
      end
    end
    if map then
      commentUin = map.push_comments[1] and map.push_comments[1].uin or nil
    end
  elseif string.find(uiName, "SectionConnoisseurMapsArchive") then
    MapDownloadReportMgr:SetMiniWorkHomepageSubType(uiName)
    map = mapservice.mainExpertMaps[index]
    if map then
      commentUin = map.push_comments[1] and map.push_comments[1].uin or nil
    end
  elseif string.find(uiName, "OptimalConnoisseurMapsArchive") then
    map = mapservice.mainOptimalMaps[index]
    if map then
      commentUin = map.push_comments[1] and map.push_comments[1].uin or nil
    end
  end
  if map then
    standReportEvent("3", reportWorksCardName[7], "DescribeCard", "click", {
      cid = tostring(map.owid),
      slot = tostring(index)
    })
    local verify = BreakLawMapControl:VerifyMapID(map.owid)
    if verify == 1 then
      ShowGameTips(GetS(10565), 3)
      return
    elseif verify == 2 then
      ShowGameTips(GetS(3636), 3)
      return
    end
    WorksArchiveMsgCheck.mapinfo = map
    local worldInfo = CreateWorldDescFromMap(map)
    local fromowid = worldInfo.fromowid
    if fromowid == 0 then
      fromowid = worldInfo.worldid
    end
    ReqConnoisseurMapDetail({fromowid}, function(maps, userdata)
      local mapInfo
      if maps and 0 < #maps then
        mapInfo = maps[1]
      end
      if mapInfo == nil then
        ShowMiniWorksMapDetail(map, nil, commentUin)
      else
        ShowMiniWorksMapDetail(mapInfo, nil, commentUin)
      end
    end)
    GetExposureParam():HandleClick(this:GetName(), 2)
  end
end

function ReqConnoisseurMapDetail(owids, callback)
  local function resp(maps, userdata)
    if callback then
      callback(maps, userdata)
    end
  end
  
  ReqMapInfo(owids, resp, nil, {"normal", "select"}, true)
end

function MiniWorksFrameConnoisseurFilter_OnClick()
  standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], "ContentComboBox", "click")
  getglobal("ConnoisseurArchiveBox"):setDealMsg(false)
  ShowArchiveFilterFrame(Connoisseur_CurLabel, Connoisseur_CurOrder, mapservice.expertOrderNames, 1)
end

function MiniWorksFrameConnoisseurFilter2_OnClick()
  standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], "RankComboBox", "click")
  getglobal("ConnoisseurArchiveBox"):setDealMsg(false)
  ShowArchiveFilterFrame(Connoisseur_CurLabel, Connoisseur_CurOrder, mapservice.expertOrderNames, 2)
end

function MiniWorksFrameConnoisseurRefresh_OnClick()
  ReqExpertMaps(Connoisseur_CurLabel, Connoisseur_CurOrder, true)
  standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], "Refresh", "click")
end

function MiniWorksFrameConnoisseur_OnLoad()
end

function MiniWorksFrameConnoisseur_OnShow()
  local planeWidth = getglobal("ConnoisseurArchiveBoxPlane"):GetRealWidth()
  local width = 256
  local offsetX = 10
  local offsetXList = {
    -399,
    -133,
    133,
    399
  }
  for i = 1, Connoisseur_Archive_Max / 4 do
    for j = 1, 4 do
      local index = j + (i - 1) * 4
      local archui = getglobal("ConnoisseurArchive" .. index)
      archui:SetPoint("top", "ConnoisseurArchiveBoxPlane", "top", offsetXList[j], (i - 1) * 337)
    end
  end
  if next(mapservice.expertMaps) == nil then
    ReqExpertMaps(Connoisseur_CurLabel, Connoisseur_CurOrder, true)
  else
    report_room_load_start_map()
  end
  UpdateConnoisseurArchive()
  UpdateFilterName(6)
end

function MiniWorksFrameConnoisseur_OnHide()
  report_room_load_interrupt_map()
end

function MiniWorksFrameExpert_OnExpertMapsPulled(isrefresh)
  if isrefresh then
    getglobal("ConnoisseurArchiveBox"):resetOffsetPos()
  end
  UpdateConnoisseurArchive()
  if getglobal("MiniWorksFrame"):IsShown() and getglobal("ArchiveInfoFrameIntroduce"):IsShown() and CurArchiveMap ~= nil then
    UpdateShareArchiveInfoIntroduce()
  end
end

function FilterConnoisseurArchive()
  local filterType = GetDownArchiveType()
  if tonumber(filterType) == 1 then
    return mapservice.expertMaps
  end
  local retTable = {}
  for i, v in ipairs(mapservice.expertMaps) do
    local gameLabel = tonumber(v.label) or 0
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(v.worldtype or 0)
    end
    if gameLabel == filterType then
      table.insert(retTable, v)
    end
  end
  return retTable
end

function UpdateConnoisseurArchive()
  local retTable = FilterConnoisseurArchive()
  if #retTable == 0 then
    getglobal("MiniWorksFrameMapTipsFrame"):Show()
  else
    getglobal("MiniWorksFrameMapTipsFrame"):Hide()
  end
  local newVersion = false
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") then
    newVersion = true
  end
  for i = 1, Connoisseur_Archive_Max do
    local archui = getglobal("ConnoisseurArchive" .. i)
    if newVersion then
      if i <= #retTable and i <= 8 then
        MapShowIndex.UpdateConnoisseurArchive = MapShowIndex.UpdateConnoisseurArchive or 0
        local maxNum = #retTable
        MapShowIndex.UpdateConnoisseurArchive = MapShowIndex.UpdateConnoisseurArchive % maxNum + 1
        local map = retTable[MapShowIndex.UpdateConnoisseurArchive]
        archui:Show()
        UpdateSingleConnoisseurArchive(archui, map, true)
        createdRoomCount_r_map = createdRoomCount_r_map + 1
      else
        archui:Hide()
        UpdateSingleConnoisseurArchive(archui, nil)
      end
    elseif i <= #retTable then
      local map = retTable[i]
      archui:Show()
      UpdateSingleConnoisseurArchive(archui, map, true)
      createdRoomCount_r_map = createdRoomCount_r_map + 1
    else
      archui:Hide()
      UpdateSingleConnoisseurArchive(archui, nil)
    end
  end
  local lines = math.ceil(#retTable / 4)
  if newVersion then
    local temp = 8 <= #retTable and 8 or #retTable
    lines = temp / 4
  end
  local height = lines * 346
  local boxHeight = getglobal("ChosenArchiveBox"):GetRealHeight()
  height = height > boxHeight and height or boxHeight
  getglobal("ConnoisseurArchiveBoxPlane"):SetHeight(height)
  local t = next(retTable)
  local roomCount = #retTable
  if next(retTable) ~= nil and (roomCount == 0 or roomCount <= createdRoomCount_r_map) then
    report_room_load_success_map()
  end
end

function ConnoisseurArchiveBox_OnMovieFinished()
end

function MiniWorksFrameConnoisseur_SetFilter(label, order)
  Log("MiniWorksFrameConnoisseur_SetFilter: " .. label .. ", " .. order)
  if label ~= Connoisseur_CurLabel or order ~= Connoisseur_CurOrder then
    if label ~= Connoisseur_CurLabel then
      standReportEvent("3", "MINI_WORKSHOP_MAPREC_1", "ContentComboBox", "click", {
        standby1 = tostring(label)
      })
    else
      standReportEvent("3", "MINI_WORKSHOP_MAPREC_1", "RankComboBox", "click", {
        standby1 = tostring(order)
      })
    end
    Connoisseur_CurLabel = label
    Connoisseur_CurOrder = order
    ReqExpertMaps(Connoisseur_CurLabel, Connoisseur_CurOrder, true)
    Log("Connoisseur_CurOrder = " .. type(Connoisseur_CurOrder) .. ", " .. Connoisseur_CurOrder)
    UpdateFilterName(6)
    WorksFilterStatistics(6, label, order)
  end
end

local chosenFrameFirstShow = true

function MiniWorksFrameChosen_OnLoad()
  UpdateChosenArchive(0)
end

function MiniWorksFrameChosen_OnShow()
  if chosenFrameFirstShow then
    chosenFrameFirstShow = false
    ReqChosenMaps(Chosen_CurLabel, Chosen_CurOrder, true)
  end
  UpdateChosenArchive(#mapservice.chosenMaps)
  UpdateFilterName(1)
end

function MiniWorksFrameChosen_OnHide()
  ShowLoadLoopFrame(false)
  CancelAllDownloadingThumbnails()
end

function MiniWorksFrameChosen_OnChosenMapsPulled(num_pulled, isrefresh)
  if isrefresh then
    getglobal("ChosenArchiveBox"):resetOffsetPos()
  end
  UpdateChosenArchive(num_pulled)
  if getglobal("MiniWorksFrame"):IsShown() and getglobal("ArchiveInfoFrameIntroduce"):IsShown() and CurArchiveMap ~= nil then
    UpdateShareArchiveInfoIntroduce()
  end
end

function MiniWorksFrameChosenFilter_OnClick()
  ShowArchiveFilterFrame(Chosen_CurLabel, Chosen_CurOrder, mapservice.chosenOrderNames, 1)
end

function MiniWorksFrameChosenFilter2_OnClick()
  ShowArchiveFilterFrame(Chosen_CurLabel, Chosen_CurOrder, mapservice.chosenOrderNames, 2)
end

function MiniWorksFrameChosen_SetFilter(label, order)
  Log("MiniWorksFrameChosen_SetFilter: " .. label .. ", " .. order)
  if label ~= Chosen_CurLabel or order ~= Chosen_CurOrder then
    if label ~= Chosen_CurLabel then
      standReportEvent("3", "MINI_WORKSHOP_NICEMAP_1", "ContentComboBox", "click", {
        standby1 = tostring(label)
      })
    else
      standReportEvent("3", "MINI_WORKSHOP_NICEMAP_1", "RankComboBox", "click", {
        standby1 = tostring(order)
      })
    end
    Chosen_CurLabel = label
    Chosen_CurOrder = order
    ReqChosenMaps(Chosen_CurLabel, Chosen_CurOrder, true)
    Log("Chosen_CurOrder = " .. type(Chosen_CurOrder) .. ", " .. Chosen_CurOrder)
    UpdateFilterName(1)
    WorksFilterStatistics(1, label, order)
  end
end

function MiniWorksFrameChosenRefresh_OnClick()
  if Chosen_CurOrder == 1 then
    ReqChosenMaps(Chosen_CurLabel, Chosen_CurOrder, true)
  else
    ReqChosenMaps(Chosen_CurLabel, Chosen_CurOrder, true)
  end
  standReportEvent("3", reportWorksCardName[8], "Refresh", "click")
end

function ChosenArchiveBox_OnMovieFinished()
  if getglobal("ChosenArchiveBoxMoreMap"):IsShown() and Chosen_CurOrder ~= 1 then
    ReqChosenMaps(Chosen_CurLabel, Chosen_CurOrder, false)
  end
end

function ChosenArchiveBoxMoreMap_OnClick()
  if Chosen_CurOrder ~= 1 then
    ReqChosenMaps(Chosen_CurLabel, Chosen_CurOrder, false)
  end
end

function ChosenArchiveBoxMoreMap2_OnClick()
  if Chosen_CurOrder == 1 then
    ReqChosenMaps(Chosen_CurLabel, Chosen_CurOrder, true)
  end
end

function UpdateChosenArchive(num_pulled)
  local newVersion = false
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") then
    newVersion = true
  end
  for i = 1, Chosen_Archive_Max do
    local archui = getglobal("ChosenArchive" .. i)
    if newVersion then
      if i <= #mapservice.chosenMaps and i <= 8 then
        archui:Show()
        MapShowIndex.UpdateChosenArchive = MapShowIndex.UpdateChosenArchive or 0
        local maxNum = #mapservice.chosenMaps
        MapShowIndex.UpdateChosenArchive = MapShowIndex.UpdateChosenArchive % maxNum + 1
        local map = mapservice.chosenMaps[MapShowIndex.UpdateChosenArchive]
        UpdateSingleArchive(archui, map, {hideRankTag = false})
      else
        archui:Hide()
        UpdateSingleArchive(archui, nil)
      end
    elseif i <= #mapservice.chosenMaps then
      local map = mapservice.chosenMaps[i]
      archui:Show()
      UpdateSingleArchive(archui, map, {hideRankTag = false})
    else
      archui:Hide()
      UpdateSingleArchive(archui, nil)
    end
  end
  local plane = getglobal("ChosenArchiveBoxPlane")
  local totalHeight = math.ceil(#mapservice.chosenMaps / 2) * SingleArchiveHeight
  if newVersion then
    local tempNum = #mapservice.chosenMaps >= 8 and 8 or #mapservice.chosenMaps
    totalHeight = math.ceil(tempNum / 2) * SingleArchiveHeight
  end
  getglobal("ChosenArchiveBoxMoreMap"):SetPoint("top", "ChosenArchiveBoxPlane", "top", 0, totalHeight + 8)
  getglobal("ChosenArchiveBoxMoreMap2"):SetPoint("top", "ChosenArchiveBoxPlane", "top", 0, totalHeight + 8)
  getglobal("ChosenArchiveBoxMoreMapNotice"):SetPoint("top", "ChosenArchiveBoxPlane", "top", 0, totalHeight + 8)
  if Chosen_CurOrder == 1 then
    getglobal("ChosenArchiveBoxMoreMap"):Hide()
    getglobal("ChosenArchiveBoxMoreMapNotice"):Hide()
    if num_pulled ~= nil and num_pulled < 20 or #mapservice.chosenMaps >= Chosen_Archive_Max then
      getglobal("ChosenArchiveBoxMoreMap2"):Hide()
    else
    end
  else
    getglobal("ChosenArchiveBoxMoreMap2"):Hide()
    if num_pulled ~= nil and num_pulled < 20 or #mapservice.chosenMaps >= Chosen_Archive_Max then
      getglobal("ChosenArchiveBoxMoreMap"):Hide()
      getglobal("ChosenArchiveBoxMoreMapNotice"):Show()
    else
      getglobal("ChosenArchiveBoxMoreMap"):Show()
      getglobal("ChosenArchiveBoxMoreMapNotice"):Hide()
    end
  end
  local height = getglobal("ChosenArchiveBox"):GetRealHeight()
  if totalHeight < height then
    totalHeight = height
  end
  plane:SetHeight(totalHeight + 63 + 16)
  if newVersion then
    plane:SetHeight(totalHeight + 16)
  end
end

local reviewFrameFirstShow = true

function MiniWorksFrameReview_OnLoad()
  UpdateReviewArchive(0)
end

function MiniWorksFrameReview_OnShow()
  if reviewFrameFirstShow then
    reviewFrameFirstShow = false
    ReqReviewMaps(Review_CurLabel, Review_CurOrder, true)
  end
  UpdateReviewArchive(#mapservice.reviewMaps)
  UpdateFilterName(2)
end

function MiniWorksFrameReview_OnHide()
  ShowLoadLoopFrame(false)
  CancelAllDownloadingThumbnails()
end

function MiniWorksFrameReview_OnReviewMapsPulled(num_pulled, isrefresh)
  if isrefresh then
    getglobal("ReviewArchiveBox"):resetOffsetPos()
  end
  UpdateReviewArchive(num_pulled)
  if getglobal("MiniWorksFrame"):IsShown() and getglobal("ArchiveInfoFrameIntroduce"):IsShown() and CurArchiveMap ~= nil then
    UpdateShareArchiveInfoIntroduce()
  end
end

function MiniWorksFrameReviewFilter_OnClick()
  ShowArchiveFilterFrame(Review_CurLabel, Review_CurOrder, mapservice.reviewOrderNames, 1)
end

function MiniWorksFrameReviewFilter2_OnClick()
  ShowArchiveFilterFrame(Review_CurLabel, Review_CurOrder, mapservice.reviewOrderNames, 2)
end

function MiniWorksFrameReview_SetFilter(label, order)
  Log("MiniWorksFrameReview_SetFilter: " .. label .. ", " .. order)
  if label ~= Review_CurLabel or order ~= Review_CurOrder then
    Review_CurLabel = label
    Review_CurOrder = order
    ReqReviewMaps(Review_CurLabel, Review_CurOrder, true)
    Log("Review_CurOrder = " .. type(Review_CurOrder) .. ", " .. Review_CurOrder)
    UpdateFilterName(2)
    WorksFilterStatistics(2, label, order)
  end
end

function MiniWorksFrameReviewRefresh_OnClick()
  if Review_CurOrder == 1 then
    ReqReviewMaps(Review_CurLabel, Review_CurOrder, true)
  else
    ReqReviewMaps(Review_CurLabel, Review_CurOrder, true)
  end
end

function ReviewArchiveBox_OnMovieFinished()
  if getglobal("ReviewArchiveBoxMoreMap"):IsShown() and Review_CurOrder ~= 1 then
    ReqReviewMaps(Review_CurLabel, Review_CurOrder, false)
  end
end

function ReviewArchiveBoxMoreMap_OnClick()
  if Review_CurOrder ~= 1 then
    ReqReviewMaps(Review_CurLabel, Review_CurOrder, false)
  end
end

function ReviewArchiveBoxMoreMap2_OnClick()
  if Review_CurOrder == 1 then
    ReqReviewMaps(Review_CurLabel, Review_CurOrder, true)
  end
end

function UpdateReviewArchive(num_pulled)
  if #mapservice.reviewMaps == 0 then
    getglobal("MiniWorksFrameMapTipsFrame"):Show()
  else
    getglobal("MiniWorksFrameMapTipsFrame"):Hide()
  end
  for i = 1, Review_Archive_Max do
    local archui = getglobal("ReviewArchive" .. i)
    if i <= #mapservice.reviewMaps then
      local map = mapservice.reviewMaps[i]
      archui:Show()
      UpdateSingleArchive(archui, map, {hideRankTag = true})
    else
      archui:Hide()
      UpdateSingleArchive(archui, nil)
    end
  end
  local plane = getglobal("ReviewArchiveBoxPlane")
  local totalHeight = math.ceil(#mapservice.reviewMaps / 2) * SingleArchiveHeight
  getglobal("ReviewArchiveBoxMoreMap"):SetPoint("top", "ReviewArchiveBoxPlane", "top", 0, totalHeight + 8)
  getglobal("ReviewArchiveBoxMoreMap2"):SetPoint("top", "ReviewArchiveBoxPlane", "top", 0, totalHeight + 8)
  getglobal("ReviewArchiveBoxMoreMapNotice"):SetPoint("top", "ReviewArchiveBoxPlane", "top", 0, totalHeight + 8)
  if Review_CurOrder == 1 then
    getglobal("ReviewArchiveBoxMoreMap"):Hide()
    getglobal("ReviewArchiveBoxMoreMapNotice"):Hide()
    if num_pulled ~= nil and num_pulled < 20 or #mapservice.reviewMaps >= Review_Archive_Max then
      getglobal("ReviewArchiveBoxMoreMap2"):Hide()
    else
      getglobal("ReviewArchiveBoxMoreMap2"):Show()
    end
  else
    getglobal("ReviewArchiveBoxMoreMap2"):Hide()
    if num_pulled ~= nil and num_pulled < 20 or #mapservice.reviewMaps >= Review_Archive_Max then
      getglobal("ReviewArchiveBoxMoreMap"):Hide()
      getglobal("ReviewArchiveBoxMoreMapNotice"):Show()
    else
      getglobal("ReviewArchiveBoxMoreMap"):Show()
      getglobal("ReviewArchiveBoxMoreMapNotice"):Hide()
    end
  end
  local height = getglobal("ReviewArchiveBox"):GetRealHeight()
  if totalHeight < height then
    totalHeight = height
  end
  local plane_width = plane:GetWidth()
  plane:SetSize(plane_width, totalHeight + 63 + 16)
end

local setPlayerMapsScroll = false
local playerFrame_firstShow = true
local MiniWorksFrameMap_firstShow = true

function MiniWorksFramePlayer_OnLoad()
end

function MiniWorksFramePlayer_OnShow()
  if playerFrame_firstShow then
    playerFrame_firstShow = false
    setPlayerMapsScroll = false
    ReqPlayerMapsRand(Player_CurLabel)
  else
    UpdatePlayerArchive()
  end
  UpdateFilterName(3)
  UpdatePlayerLayout()
end

function MiniWorksFramePlayer_OnHide()
  ShowLoadLoopFrame(false)
  CancelAllDownloadingThumbnails()
end

function PlayerArchiveBoxActivityMapsRefresh_OnClick()
  if CanRefreshWorksByServer() then
    ReqActivityMaps()
  else
    MiniWorksFramePlayer_OnActivityMapsPulled()
  end
end

function PlayerArchiveBoxPlayerMapsRefresh_OnClick()
  setPlayerMapsScroll = false
  if CanRefreshWorksByServer() then
    ReqPlayerMapsRand(Player_CurLabel)
  else
    MiniWorksFramePlayer_OnMapsPulled()
  end
  standReportEvent("3", reportWorksCardName[9], "Refresh", "click")
end

function PlayerArchiveBoxMoreMap_OnClick()
  setPlayerMapsScroll = true
  ReqPlayerMapsRand(Player_CurLabel)
end

function MiniWorksFramePlayerFilter_OnClick()
  ShowArchiveFilterFrame(Player_CurLabel, Player_CurOrder, mapservice.playerOrderNames, 1)
end

function MiniWorksFramePlayerFilter2_OnClick()
  ShowArchiveFilterFrame(Player_CurLabel, Player_CurOrder, mapservice.playerOrderNames, 2)
end

function MiniWorksFramePlayer_SetFilter(label, order)
  Log("MiniWorksFramePlayer_SetFilter: " .. label .. ", " .. order)
  if label ~= Player_CurLabel or order ~= Player_CurOrder then
    if label ~= Player_CurLabel then
      standReportEvent("3", "MINI_WORKSHOP_PLAYERMAP_1", "ContentComboBox", "click", {
        standby1 = tostring(label)
      })
    else
      standReportEvent("3", "MINI_WORKSHOP_PLAYERMAP_1", "RankComboBox", "click", {
        standby1 = tostring(order)
      })
    end
    Player_CurLabel = label
    Player_CurOrder = order
    setPlayerMapsScroll = false
    ReqPlayerMapsRand(Player_CurLabel)
    UpdateFilterName(3)
    WorksFilterStatistics(3, label, order)
  end
end

function MiniWorksFramePlayer_OnActivityMapsPulled()
  UpdateActivityArchive()
  UpdateMapActivityLayout()
  if getglobal("MiniWorksFrame"):IsShown() and getglobal("ArchiveInfoFrameIntroduce"):IsShown() and CurArchiveMap ~= nil then
    UpdateShareArchiveInfoIntroduce()
  end
end

function MiniWorksFramePlayer_OnMapsPulled()
  if setPlayerMapsScroll then
    setPlayerMapsScroll = false
    getglobal("PlayerArchiveBox"):setCurOffsetY(-407)
  end
  getglobal("PlayerArchiveBox"):resetOffsetPos()
  UpdatePlayerArchive()
  UpdatePlayerLayout()
  if getglobal("MiniWorksFrame"):IsShown() and getglobal("ArchiveInfoFrameIntroduce"):IsShown() and CurArchiveMap ~= nil then
    UpdateShareArchiveInfoIntroduce()
  end
end

function UpdateActivityArchive()
  MiniWorksFrameMap_IsShowActivityBtn()
  UpdateMapActivityArchive()
end

function UpdatePlayerArchive()
  UpdateSectionMaps("PlayerArchiveBoxPlayerMaps", mapservice.playerMaps)
end

function UpdatePlayerLayout()
  Log("UpdatePlayerLayout")
  local layout_uis = {
    "PlayerArchiveBoxPlayerMaps"
  }
  local plane_name = "PlayerArchiveBoxPlane"
  local y = 0
  for i = 1, #layout_uis do
    local ui_name = layout_uis[i]
    local ui_obj = getglobal(ui_name)
    ui_obj:SetPoint("top", plane_name, "top", 0, y)
    if ui_obj:IsShown() then
      y = y + ui_obj:GetHeight() + 8
    end
  end
  local totalHeight = y
  local containerHeight = getglobal("PlayerArchiveBox"):GetRealHeight()
  totalHeight = clamp(totalHeight, containerHeight, nil)
  getglobal(plane_name):SetSize(1246, totalHeight)
end

function MiniWorksFrameMapActivity_OnLoad()
  UpdateMapActivityLayout()
  local section_ui_name = "MapActivityArchiveBoxActivityMaps"
  for i = 1, 999 do
    if not HasUIFrame(section_ui_name .. "Archive" .. i) then
      break
    end
    local archive = getglobal(section_ui_name .. "Archive" .. i)
    local row = math.floor((i - 1) / 2)
    if (i - 1) % 2 == 0 then
      archive:SetPoint("topright", section_ui_name, "top", -8, row * SingleArchiveHeight)
    else
      archive:SetPoint("topleft", section_ui_name, "top", 8, row * SingleArchiveHeight)
    end
  end
end

function MiniWorksFrameMapActivity_OnShow()
  UpdateMapActivityArchive()
  UpdateActivityArchive()
  UpdateMapActivityLayout()
end

function MiniWorksFrameMapActivity_OnHide()
end

function UpdateMapActivityLayout()
  Log("UpdateMapActivityLayout")
  local layout_uis = {
    "MapActivityArchiveBoxTitleFrame",
    "MapActivityArchiveBoxActivityMaps"
  }
  local plane_name = "MapActivityArchiveBoxPlane"
  local y = 0
  for i = 1, #layout_uis do
    local ui_name = layout_uis[i]
    local ui_obj = getglobal(ui_name)
    ui_obj:SetPoint("top", plane_name, "top", 0, y)
    if ui_obj:IsShown() then
      y = y + ui_obj:GetHeight() + 8
    end
  end
  local totalHeight = y
  local containerHeight = getglobal("MapActivityArchiveBox"):GetRealHeight()
  totalHeight = clamp(totalHeight, containerHeight, nil)
  getglobal(plane_name):SetSize(1246, totalHeight)
end

function UpdateMapActivityArchive()
  local ActivityTitle = mapservice.curActivityName or "\230\180\187\229\138\168"
  getglobal("MapActivityArchiveBoxTitleFrameText"):SetText(ActivityTitle)
  UpdateSectionMaps("MapActivityArchiveBoxActivityMaps", mapservice.activityMaps)
end

function MiniWorksFrameMap_IsShowActivityBtn()
  local num = #mapservice.activityMaps or 0
  getglobal("MiniWorksFrameMapSwitchBtn5"):SetPoint("left", "MiniWorksFrameMapSwitchBtn3", "right", 10, 0)
  if 0 < num and MiniWorks_SwitchBtnNum[1] >= 5 then
    getglobal("MiniWorksFrameMapSwitchBtn5"):Show()
    if getglobal("MiniWorksFrameMapSwitchBtn4"):IsShown() and getglobal("MiniWorksFrameMapSwitchBtn5"):IsShown() then
      getglobal("MiniWorksFrameMapSwitchBtn5"):SetPoint("left", "MiniWorksFrameMapSwitchBtn4", "right", 10, 0)
    else
    end
  end
  FetchActivityInfo()
  if not (mapservice.curActivityId ~= 0 and mapservice.curActivityId) or mapservice.curActivityType == 2 then
    getglobal("MiniWorksFrameMapSwitchBtn5"):Hide()
  end
end

function MiniWorksSwitchBtnLayout(btnIndex)
  getglobal("MiniWorksFrameMapTipsFrame"):Hide()
  local last_btn
  local parentUIName = t_MiniWorks_FrameName[CurLabel]
  for i = 1, MiniWorks_SwitchBtnNum[CurLabel] do
    local btn = getglobal(parentUIName .. "SwitchBtn" .. i)
    local name = getglobal(parentUIName .. "SwitchBtn" .. i .. "Name")
    local name_text = GetS(MiniWorks_SwitchBtnName[CurLabel][i])
    local pic = getglobal(btn:GetName() .. "Pic")
    local child_page = getglobal(MiniWorks_ChildPageName[CurLabel][i])
    if btn then
      if 0 < btnIndex then
        if 1 < i and last_btn then
          btn:SetPoint("topleft", last_btn:GetName(), "topright", 10, 0)
        end
        if name and name_text then
          name:SetText(name_text)
        end
      end
      if btnIndex then
        if i == btnIndex then
          if pic then
            btn:SetSize(120, 49)
            pic:SetTexUV("tab_up_h")
            name:SetTextColor(76, 76, 76)
          end
          if child_page then
            child_page:Show()
          end
        else
          if pic then
            btn:SetSize(120, 46)
            pic:SetTexUV("tab_up_n")
            name:SetTextColor(191, 228, 227)
          end
          if child_page then
            child_page:Hide()
          end
        end
      end
    end
    if btn:IsShown() then
      last_btn = btn
    end
  end
  MiniWorks_CurrentSwitchBtn[CurLabel] = btnIndex
end

function MiniWorksSwitchBtnTemplate_OnClick()
  local btnID = this:GetClientID()
  local btnIndex = btnID % 10
  if MiniWorks_CurrentSwitchBtn[CurLabel] == btnIndex then
    return
  end
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(btnIndex)
  end
  MapDownloadReportMgr:SetMiniWorkMapSubType(btnID)
  MiniWorksSwitchBtnLayout(btnIndex)
  if CurLabel == 1 then
    m_ExposureParam:Init()
  end
  local tb = {
    "-",
    "ContentComboBox",
    "RankComboBox",
    "Refresh"
  }
  for _, v in ipairs(tb) do
    if v == "RankComboBox" then
      standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], v, "view", {standby1 = "0"})
    elseif v == "ContentComboBox" then
      standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], v, "view", {
        standby1 = tostring(Connoisseur_CurLabel)
      })
    else
      standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], v, "view")
    end
  end
end

function MiniWorksFrameMap_OnShow()
  if CSOWorld:isGmCommandsEnabled() or getExpert().stat == 2 then
    getglobal("MiniWorksFrameMapSwitchBtn4"):Show()
  else
    getglobal("MiniWorksFrameMapSwitchBtn4"):Hide()
  end
  local tb = {
    "-",
    "ContentComboBox",
    "RankComboBox",
    "Refresh"
  }
  for _, v in ipairs(tb) do
    if v == "RankComboBox" then
      standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], v, "view", {standby1 = "0"})
    elseif v == "ContentComboBox" then
      standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], v, "view", {
        standby1 = tostring(Connoisseur_CurLabel)
      })
    else
      standReportEvent("3", reportWorksCardName[6 + MiniWorks_CurrentSwitchBtn[1]], v, "view")
    end
  end
  MiniWorksSwitchBtnLayout(MiniWorks_CurrentSwitchBtn[CurLabel])
  MapDownloadReportMgr:SetMiniWorkMapSubType(MiniWorks_CurrentSwitchBtn[CurLabel])
  if MiniWorksFrameMap_firstShow then
    MiniWorksFrameMap_firstShow = false
    ReqActivityMaps()
    MiniWorksFrameMap_IsShowActivityBtn()
  elseif #mapservice.activityMaps <= 0 then
    ReqActivityMaps()
    MiniWorksFrameMap_IsShowActivityBtn()
  end
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(MiniWorks_CurrentSwitchBtn[CurLabel])
  end
end

function MiniWorksFrameMap_OnLoad()
end

function MiniWorksFrameMap_OnHide()
end

function MiniWorksFrameMaterialNew_OnShow()
  standReportEvent("3", "MINI_WORKSHOP_TEXTURE_1", "-", "view")
  MiniWorksSwitchBtnLayout(MiniWorks_CurrentSwitchBtn[CurLabel])
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(1)
  end
end

function MiniWorksFrameMaterialNew_OnHide()
end

function MiniWorksFrameSelfCenter_OnShow()
  MiniWorksSetRoleInfo("MiniWorksFrameSelfCenterTopHeadBtnIcon", "MiniWorksFrameSelfCenterTopName", "MiniWorksFrameSelfCenterTopMini")
  local CoinNum = AccountManager:getAccountData():getMiniCoin()
  getglobal("MiniWorksFrameSelfCenterTopCoin"):SetText(CoinNum)
  if getExpert().stat == 2 then
    getglobal("MiniWorksFrameSelfCenterEvaluationInvite"):Show()
  else
    getglobal("MiniWorksFrameSelfCenterEvaluationInvite"):Hide()
  end
end

function MiniWorksSetRoleInfo(strHeadIcon, strName, strUin)
  local head_path_ = getkv("head_pic_cache")
  if head_path_ and 0 < #head_path_ and gFunc_isStdioFileExist(head_path_) then
    getglobal(strHeadIcon):SetTexture(head_path_)
  else
    local index = GetHeadIconIndex()
    getglobal(strHeadIcon):SetTexture("ui/roleicons/" .. index .. ".png")
  end
  local name = getglobal(strName)
  name:SetText(AccountManager:getNickName())
  getglobal(strUin):SetText(GetMyUin())
end

function MiniWorksHideLeftBtns(bShow)
  local btnNum = #t_LabelInfo
  for i = 1, btnNum do
    local btn = getglobal("MiniWorksFrameLabel" .. i)
    if nil ~= btn then
      if i == 2 then
        if bShow and CSOWorld:isGmCommandsEnabled() then
          btn:Show()
        else
          btn:Hide()
        end
      elseif i == 5 then
        if isEnableNewCreationCenter and isEnableNewCreationCenter() then
          btn:Hide()
        end
      elseif i == 6 then
        btn:Hide()
      elseif bShow then
        btn:Show()
      else
        btn:Hide()
      end
    end
  end
  local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
  if b_topic_opened then
    getglobal("MiniWorksFrameLabel11"):Show()
  else
    getglobal("MiniWorksFrameLabel11"):Hide()
  end
  local diban = getglobal("MiniWorksFrameLeftLabelsDiban")
  if nil ~= diban then
    if bShow then
      diban:Show()
    else
      diban:Hide()
    end
  end
end

function Miniworks_IsShowSelfCentr(bShow)
  if bShow then
    getglobal("MiniWorksFrameSelfCenter"):Show()
  else
    getglobal("MiniWorksFrameSelfCenter"):Hide()
  end
  MiniWorksHideLeftBtns(bShow)
end

function MiniworksSelfCenterShowBackBtn(bShow)
  if bShow then
    getglobal("MiniWorksFrameBackBtn"):Show()
    getglobal("MiniWorksFrameCloseBtn"):Hide()
  else
    getglobal("MiniWorksFrameBackBtn"):Hide()
    getglobal("MiniWorksFrameCloseBtn"):Show()
  end
end

function MiniWorks_InitBoxFrameArchive(box_name, offset_X, archive_h, offset_top)
  local plane_name = box_name .. "Plane"
  for i = 1, 999 do
    if not HasUIFrame(box_name .. "Archive" .. i) then
      break
    end
    local archive = getglobal(box_name .. "Archive" .. i)
    local row = math.floor((i - 1) / 2)
    if (i - 1) % 2 == 0 then
      archive:SetPoint("topright", plane_name, "top", 0 - offset_X, offset_top + row * archive_h)
    else
      archive:SetPoint("topleft", plane_name, "top", offset_X, offset_top + row * archive_h)
    end
    archive:Hide()
  end
end

function MiniWorksSelfCenterProductionPageCloseBtn_OnClick()
  this:GetParentFrame():Hide()
end

function SubscribePageBoxWnd_OnClick()
  local uin = getglobal(this:GetName() .. "Mini"):GetText()
  print("**************", this:GetName())
  OpenProductionPage(uin, true)
end

function MiniWorksSelfCenterProductionEnter_OnClick()
  OpenProductionPage(GetMyUin(), true)
  MapDownloadReportMgr:SetMiniWorkMyTypeSubType(ReportDefine.MiniWorkMytypeSubDefine.MyMap)
end

function OpenProductionPage(uin, bIsEnterFromSelfCenter)
  if uin then
    if false == bIsEnterFromSelfCenter and uin == GetMyUin() then
      ShowGameTips("\228\184\141\232\131\189\230\159\165\231\156\139\232\135\170\229\183\177")
    else
      local uinName = getglobal("MiniWorksFrameSelfCenterTopName"):GetText()
      local head_path_ = getkv("head_pic_cache")
      if head_path_ and 0 < #head_path_ and gFunc_isStdioFileExist(head_path_) then
        SetProductionPageSelfInfo(uin, uinName, head_path_, bIsEnterFromSelfCenter)
      else
        local index = GetHeadIconIndex()
        local uinIcon = "ui/roleicons/" .. index .. ".png"
        SetProductionPageSelfInfo(uin, uinName, uinIcon, bIsEnterFromSelfCenter)
      end
      local productionFrame = getglobal("MiniWorksSelfCenterProductionPage")
      productionFrame:Show()
      local w = productionFrame:GetRealWidth()
      local h = productionFrame:GetRealHeight()
      productionFrame:SetSize(w - 1, h - 1)
      productionFrame:SetSize(w, h)
    end
  end
end

function SetProductionPageSelfInfo(uin, uinName, uinIcon, bIsEnterFromSelfCenter)
  local titleFrame = getglobal("MiniWorksSelfCenterProductionPageTitleFrame")
  local topFrame = getglobal("ProductionPageInfoFrame")
  local uinObj = getglobal("ProductionPageInfoFrameMini")
  local takeBtn01 = getglobal("ProductionPageInfoFrameTakeBtn01")
  local takeBtn02 = getglobal("ProductionPageInfoFrameTakeBtn02")
  local signatureObj1 = getglobal("ProductionPageInfoFrameIntroduceEdit")
  local signatureObj2 = getglobal("ProductionPageInfoFrameIntroduce")
  local signatureIconObj = getglobal("ProductionPageInfoFrameIntroduceEditIcon")
  if bIsEnterFromSelfCenter then
    titleFrame:Show()
    topFrame:SetPoint("top", "MiniWorksSelfCenterProductionPage", "top", 0, 140)
  else
    titleFrame:Hide()
    topFrame:SetPoint("top", "MiniWorksSelfCenterProductionPage", "top", 0, 65)
  end
  getglobal("ProductionPageInfoFrameName"):SetText(uinName)
  getglobal("ProductionPageInfoFrameHeadBtnIcon"):SetTexture(uinIcon)
  uinObj:SetText(uin)
  if uin and uin == GetMyUin() then
    takeBtn01:Hide()
    takeBtn02:Hide()
    signatureIconObj:Show()
    signatureObj1:Show()
    signatureObj2:Hide()
    signatureObj1:Clear()
  else
    takeBtn01:Hide()
    takeBtn02:Hide()
    signatureIconObj:Hide()
    signatureObj1:Hide()
    signatureObj2:Show()
    signatureObj2:SetText(GetS(6059))
  end
  ReqProductionMapsByUin(uin, ReqProductionMap_OnResults)
end

function ProdectionMapsLayout(maps, box_name, archive_h, offset_top)
  local totalHeight = 0
  if g_ProductionMaps then
    local sum = #g_ProductionMaps
    for i = 1, 999 do
      if not HasUIFrame(box_name .. "Archive" .. i) then
        break
      end
      local archive = getglobal(box_name .. "Archive" .. i)
      if i <= sum then
        archive:Show()
        UpdateSingleArchive(archive, g_ProductionMaps[i], {hideRankTag = false})
      else
        archive:Hide()
      end
    end
    totalHeight = math.ceil(sum / 2) * archive_h + offset_top
    boxHeight = getglobal(box_name):GetRealHeight()
    if totalHeight < boxHeight then
      totalHeight = boxHeight
    end
  end
  local plane = getglobal(box_name .. "Plane")
  local planeWidth = plane:GetWidth()
  plane:SetSize(planeWidth, totalHeight)
end

function ReqProductionMap_OnResults(maps, target_uin)
  g_ProductionMaps = nil
  g_ProductionMaps = {}
  g_ProductionMaps = maps
  local num = #g_ProductionMaps
  Log("ReqProductionMap_OnResults: maps num = " .. num)
  GetProductionPageIntroduce(target_uin)
  ProdectionMapsLayout(g_ProductionMaps, "ProductionPageMapBox", 132, 14)
end

function ReqProductionMapsByUin(target_uin, callback, selcet, notuse_cache)
  if not CheckUin() then
    return
  end
  local uu_ = tonumber(target_uin) or 0
  if uu_ < 1000 or uu_ >= ns_const.__INT32__ then
    ShowGameTips(GetS(6351), 3)
    return
  end
  target_uin = getLongUin(target_uin)
  Log("ReqProductionMapsByUin " .. target_uin)
  mapservice.searchingUin = target_uin
  mapservice.searchedMaps = {}
  mapservice.searchResultsPulledHttp = false
  ShowLoadLoopFrame(true, "file:miniworks -- func:ReqProductionMapsByUin")
  if selcet then
    local url = mapservice.getserver() .. "/miniw/map/?act=search_user_select_maps&op_uin=" .. target_uin
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespProductionMapsByUin, {_callback = callback, _target_uin = target_uin}, nil, true)
  elseif g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[target_uin] and g_HttpMergeData.search_user_maps[target_uin].data and not notuse_cache then
    if type(g_HttpMergeData.search_user_maps[target_uin].data) == "string" then
      g_HttpMergeData.search_user_maps[target_uin].data = safe_string2table(g_HttpMergeData.search_user_maps[target_uin].data)
    end
    RespProductionMapsByUin(g_HttpMergeData.search_user_maps[target_uin].data, {
      _callback = callback,
      _target_uin = target_uin,
      _select = selcet
    }, true)
  else
    local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. target_uin
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespProductionMapsByUin, {
      _callback = callback,
      _target_uin = target_uin,
      _select = selcet
    }, nil, true)
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. target_uin
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, RespProductionMapsByUin, {_callback = callback, _target_uin = target_uin}, nil, true)
  return true
end

function RespProductionMapsByUin(ret, data, usecache)
  mapservice.searchResultsPulledHttp = true
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  if not data._select and not usecache then
    if not g_HttpMergeData.search_user_maps then
      g_HttpMergeData.search_user_maps = {}
    end
    if not g_HttpMergeData.search_user_maps[data._target_uin] then
      g_HttpMergeData.search_user_maps[data._target_uin] = {}
    end
    g_HttpMergeData.search_user_maps[data._target_uin].data = ret
    g_HttpMergeData.search_user_maps[data._target_uin].time = os.time()
  end
  Log("RespProductionMapsByUin")
  if ret.urls then
    SetMapServers(ret.urls)
  end
  local maps = {}
  bIsHaveChosenMapInProdection = false
  if GetClientInfo():GetAppId() == 999 then
    bIsHaveChosenMapInProdection = true
  end
  if ret.map_info_list then
    for owid, src in pairs(ret.map_info_list) do
      local map = CreateMapInfoFromHttpResp(src, nil, nil, owid)
      map.owid = owid
      PrintMapInfo(map)
      table.insert(maps, map)
      if map.display_rank == 2 then
        bIsHaveChosenMapInProdection = true
      end
    end
  end
  if data and data._callback then
    data._callback(maps, data._target_uin)
  end
end

function ProductionPageIntroduceEdit_OnFocusGained()
end

function ProductionPageIntroduceEdit_OnFocusLost()
  SaveProductionPageIntroduce(this:GetText())
end

function ProductionPageIntroduceEdit_OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
end

function SaveProductionPageIntroduce(text)
  if text then
    Log("SaveProductionPageIntroduce: text = " .. text)
    if CheckFilterString(text) then
      return
    end
    local signature_ = ns_http.func.base64_encode(text)
    local uin_ = GetMyUin()
    local url_ = g_http_root_map .. "miniw/profile?act=setProfile&signature=" .. signature_ .. "&" .. http_getS1Map()
    url_ = url_ .. "&" .. http_getRealNameMobileSum(signature_)
    Log("signature_=" .. signature_)
    Log("url_ = " .. url_)
    ns_http.func.rpc(url_, Resp_SaveProductionPageIntroduce, nil, nil, true)
  end
end

function Resp_SaveProductionPageIntroduce(ret)
  if ret then
    Log("Resp_SaveProductionPageIntroduce: ret = ")
    if ret.ret == 0 then
    end
  end
end

function GetProductionPageIntroduce(uin, call_back, extend, fast)
  local uin_ = uin
  fast = fast or 110
  local url_ = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. uin_ .. "&" .. "fast=" .. tostring(fast) .. "&" .. http_getS1Map()
  Log("url_ = " .. url_)
  if call_back == nil then
    call_back = Resp_GetProductionPageIntroduce
  end
  if extend == nil then
    extend = uin
  end
  ns_http.func.rpc(url_, call_back, extend, nil, true)
end

function SetUserHeadIconByUrl(url_, checked_, uin_, headIcon_)
  Log("call SetUserHeadIconByUrl")
  if url_ and 3 < #url_ then
    local file_name_ = g_photo_root .. getHttpUrlLastPart(url_) .. "_"
    
    local function downloadPng_head_cb()
      Log("call downloadPng_head_cb, file=" .. file_name_)
      if uin_ == GetMyUin() then
        setkv("head_pic_cache", file_name_)
      end
      headIcon_:SetTexture(file_name_)
    end
    
    ns_http.func.downloadPng(url_, file_name_, nil, nil, downloadPng_head_cb)
  else
    if url_ == "d" then
      local file_name_ = "ui/roleicons/" .. GetHeadIconIndex() .. ".png"
      if uin_ == GetMyUin() then
        setkv("head_pic_cache", nil)
      end
      headIcon_:SetTexture(file_name_)
    else
    end
  end
end

function Resp_GetProductionPageIntroduce(ret, uin_)
  if ret then
    Log("Resp_GetProductionPageIntroduce: uin_=" .. uin_ .. "ret = ")
    local headObj = getglobal("ProductionPageInfoFrameHeadBtnIcon")
    local nameObj = getglobal("ProductionPageInfoFrameName")
    local watchObj = getglobal("ProductionPageInfoFrameWatchNum")
    local fansObj = getglobal("ProductionPageInfoFrameFansNum")
    local takeBtn01 = getglobal("ProductionPageInfoFrameTakeBtn01")
    local takeBtn02 = getglobal("ProductionPageInfoFrameTakeBtn02")
    local signatureObj1 = getglobal("ProductionPageInfoFrameIntroduceEdit")
    local signatureObj2 = getglobal("ProductionPageInfoFrameIntroduce")
    if ret.ret == 0 and ret.profile and ret.profile.RoleInfo then
      local uin = ret.profile.uin or uin_
      local signature = ""
      if ret.profile.signature then
        Log("Have, signature_1:" .. signature)
        signature = ns_http.func.base64_decode(ret.profile.signature)
      end
      local name = ret.profile.RoleInfo.NickName or "\229\144\141\229\173\151\230\156\128\229\164\154\228\184\131\228\184\170\229\173\151"
      local model = ret.profile.RoleInfo.Model or 0
      local skinid = ret.profile.RoleInfo.SkinID or 0
      Log("uin = " .. uin)
      nameObj:SetText(name)
      if ret.profile.header and ret.profile.header.url then
        SetUserHeadIconByUrl(ret.profile.header.url, ret.profile.header.checked, uin, headObj)
      else
        headObj:SetTexture("ui/roleicons/" .. GetHeadIconIndex(model, skinid) .. ".png")
      end
      changeHeadFrameTxtPic(ret.profile.head_frame_id or 1, "ProductionPageInfoFrameHeadBtnIconFrame")
      if signature and signature ~= "" then
        Log("signature = " .. signature)
        if CheckFilterString(signature) then
          Log("have filterstring!!!")
        else
          signatureObj1:SetText(signature)
          signatureObj2:SetText(signature)
        end
      end
      if uin and uin == GetMyUin() then
        signatureObj1:Show()
        signatureObj2:Hide()
        MiniworksGetSubscribeNumByUin()
      else
        local fansNum = 0
        local SubscribeNum = 0
        local ret = false
        ret, fansNum, SubscribeNum = MiniworksGetSubscribeStateByUin(uin)
        Log("fansNum: " .. fansNum)
        Log("SubscribeNum: " .. SubscribeNum)
        signatureObj1:Hide()
        signatureObj2:Show()
        MiniworksUpdateSubscribeUI(fansNum, SubscribeNum)
      end
    else
      signatureObj1:Clear()
      signatureObj2:SetText(GetS(6082))
    end
  end
end

function MiniworksGetSubscribeStateByUin(_uin)
  Log("MiniworksGetSubscribeStateByUin:")
  if g_SubscribeList and _uin then
    Log("uin = " .. _uin)
    for k, v in pairs(g_SubscribeList) do
      if _uin == k then
        local fansNum = v.besub_cc or 0
        local SubscribeNum = v.sub_cc or 0
        Log("true: " .. "fansNum = " .. fansNum .. ", SubscribeNum = " .. SubscribeNum)
        return true, fansNum, SubscribeNum
      end
    end
  end
  Log("false")
  return false, 0, 0
end

function MiniworksGetSubscribeNumByUin()
  Log("MiniworksGetSubscribeNumByUin")
  if ns_version and ns_version.proxy_url then
    local url = ns_version.proxy_url .. "/miniw/subsp/?act=get_subsp_info"
    url = UrlAddAuth(url)
    Log("url = " .. url)
    ns_http.func.rpc(url, Resp_MiniworksGetSubscribeNumByUin, nil, nil, true)
  end
end

function Resp_MiniworksGetSubscribeNumByUin(ret)
  local fansNum = 0
  local SubscribeNum = 0
  if ret and ret.ret == 0 and ret.infos then
    fansNum = ret.infos.besub_cc or 0
    SubscribeNum = ret.infos.sub_cc or 0
  end
  MiniworksUpdateSubscribeUI(fansNum, SubscribeNum)
end

function MiniworksSetOrCancelsubscribe(bIsCancel, _op_uin)
  Log("MiniworksSetOrCancelsubscribe")
  if ns_version and ns_version.proxy_url then
    local url = ns_version.proxy_url .. "/miniw/subsp/?act=add"
    url = url .. "&op_uin=" .. getLongUin(_op_uin)
    url = UrlAddAuth(url)
    if bIsCancel then
      url = url .. "&cancel=1"
    end
    Log("  url = " .. url)
    ShowLoadLoopFrame(true, "file:miniworks -- func:MiniworksSetOrCancelsubscribe")
    ns_http.func.rpc(url, Resp_MiniworksSetOrCancelsubscribe, bIsCancel, nil, true)
  end
end

function Resp_MiniworksSetOrCancelsubscribe(ret, bIsCancel)
  Log("Resp_MiniworksSetOrCancelsubscribe:")
  ShowLoadLoopFrame(false)
  if ret and ret.ret == 0 then
    if getglobal("ArchiveInfoFrameEx"):IsShown() then
      local fansObj = getglobal("ProductionPageInfoFrameFansNum")
      local text = 0
      local num = 0
      if getglobal("MiniWorksSelfCenterProductionPage"):IsShown() then
        text = fansObj:GetText()
        num = tonumber(text) or 0
      end
      if bIsCancel then
        Log("Cancel Successful! ")
        if 0 < num then
          num = num - 1
        end
      else
        Log("Subscribe Successful! ")
        num = num + 1
      end
      MiniworksUpdateSubscribeUI(num, -1, bIsCancel)
      MiniworksGetSubscribeList(0)
    elseif getglobal("MiniWorksSelfCenterSubscribePage"):IsShown() then
      MiniworksGetSubscribeList(0, UpdateSubscribePageUsersList)
    end
  end
end

function MiniworksUpdateSubscribeUI(fansNum, SubscribeNum, bIsCancel)
  if getglobal("MiniWorksSelfCenterProductionPage"):IsShown() then
    local watchObj = getglobal("ProductionPageInfoFrameWatchNum")
    local fansObj = getglobal("ProductionPageInfoFrameFansNum")
    local btn1 = getglobal("ProductionPageInfoFrameTakeBtn01")
    local btn2 = getglobal("ProductionPageInfoFrameTakeBtn02")
    if nil ~= bIsCancel then
      Log("1111")
      if bIsCancel then
        Log("2222")
        btn1:Show()
        btn2:Hide()
      else
        Log("3333")
        btn1:Hide()
        btn2:Show()
      end
    end
    if 0 <= fansNum then
      fansObj:SetText(fansNum)
    end
    if 0 <= SubscribeNum then
      watchObj:SetText(SubscribeNum)
    end
  end
end

function MiniworksUpdateTakeBtn(bIsCancel)
  if getglobal("ArchiveInfoFrameEx"):IsShown() then
    local btn1 = getglobal("ArchiveInfoFrameExBodyRightMapDetailsTakeBtn01")
    local btn2 = getglobal("ArchiveInfoFrameExBodyRightMapDetailsTakeBtn02")
    if nil ~= bIsCancel then
      Log("1111")
      if bIsCancel then
        Log("2222")
        btn1:Show()
        btn2:Hide()
      else
        Log("3333")
        btn1:Hide()
        btn2:Show()
      end
    end
  end
  if getglobal("MapDetailInfo"):IsShown() and IsShowFguiStartMain() then
    local takeBtn01 = getglobal("MapDetailInfoContentPanelIntroduceTakeBtn01")
    local takeBtn02 = getglobal("MapDetailInfoContentPanelIntroduceTakeBtn02")
    if nil ~= bIsCancel then
      if bIsCancel then
        takeBtn01:Show()
        takeBtn02:Hide()
      else
        takeBtn01:Hide()
        takeBtn02:Show()
      end
    end
  end
  SandboxLua.eventDispatcher:Emit(nil, "UPDATE_FOCUSSTATE", MNSandbox.SandboxContext():SetData_Bool("bIsCancel", bIsCancel))
end

function MiniworksGetSubscribeList(CurTime, callback)
  if ns_version and ns_version.proxy_url then
    ShowLoadLoopFrame(false)
    ShowLoadLoopFrame(true, "file:miniworks -- func:MiniworksGetSubscribeList")
    local url = ns_version.proxy_url .. "/miniw/subsp/?act=get_list"
    url = UrlAddAuth(url)
    if CurTime and 0 < CurTime then
      url = url .. "&ct=" .. CurTime
    end
    Log("MiniworksGetSubscribeList:")
    Log("url = " .. url)
    if callback then
      ns_http.func.rpc(url, Resp_MiniworksGetSubscribeList, callback, nil, true)
    else
      ns_http.func.rpc(url, Resp_MiniworksGetSubscribeList, nil, nil, true)
    end
  end
end

function Resp_MiniworksGetSubscribeList(ret, _callback)
  ShowLoadLoopFrame(false)
  Log("Resp_MiniworksGetSubscribeList:")
  if ret and ret.ret == 0 and ret.uin_list then
    g_SubscribeList = nil
    g_SubscribeList = {}
    g_SubscribeList = ret.uin_list
  end
  g_SubscribeDynamicMapIDList = nil
  g_SubscribeDynamicMapIDList = {}
  if _callback then
    _callback()
  end
end

function MiniWorksSelfCenterProductionPage_OnShow()
  if getglobal("ArchiveInfoFrameEx"):IsShown() then
    GetInst("UIManager"):Close("ArchiveInfoFrameEx")
  end
  getglobal(t_MiniWorks_FrameName[CurLabel]):Hide()
  if getglobal("MiniWorksFrameTheme"):IsShown() then
    getglobal("MiniWorksFrameTheme"):Hide()
  end
  SetMiniWorksBoxsDealMsg(false)
  MiniWorksProductionPageSwitchBtnLayout(1)
  local Suo1 = getglobal("ProductionPageInfoFrameSwitchBtn1SuoIcon")
  local Suo2 = getglobal("ProductionPageInfoFrameSwitchBtn2SuoIcon")
  local Suo3 = getglobal("ProductionPageInfoFrameSwitchBtn3SuoIcon")
  Suo1:Hide()
  Suo2:Show()
  Suo3:Show()
end

function MiniWorksSelfCenterProductionPage_OnHide()
  if getglobal("MiniWorksFrame"):IsShown() and HasUIFrame("MiniWorksCommendDetail") and not getglobal("MiniWorksCommendDetail"):IsShown() and (not ("MiniWorksMapTemplate" == t_MiniWorks_FrameName[CurLabel] and HasUIFrame("MapTemplateCommend")) or not getglobal("MapTemplateCommend"):IsShown()) then
    ShowCurWorksFrame()
  end
  SetMiniWorksBoxsDealMsg(true)
end

function MiniWorksSelfCenterProductionPage_OnLoad()
  MiniWorks_InitBoxFrameArchive("ProductionPageMapBox", 24, 132, 14)
end

function MiniWorksProductionPageUpdateSelfInfo(bIsSelf)
  if bIsSelf then
  else
  end
end

function MiniWorksProductionPageSwitchBtnLayout(index)
  if index then
    local btnNum = 3
    local Name = "ProductionPageInfoFrameSwitchBtn"
    local ChildFrames = {
      "MiniWorksSelfCenterProductionPage"
    }
    local btn1 = getglobal(Name .. "1")
    local btn2 = getglobal(Name .. "2")
    local btn3 = getglobal(Name .. "3")
    local offsetX = 18
    btn1:SetPoint("center", "ProductionPageInfoFrameFenGeXian", "center", 0, 0)
    btn2:Hide()
    btn3:Hide()
    local TextNameIndex = {
      6030,
      6074,
      4777
    }
    if ChildFrames and ChildFrames[index] then
      local frameObj = getglobal(ChildFrames[i])
      for i = 1, btnNum do
        local btnName = Name .. i
        local textName = btnName .. "Name"
        local text = GetS(TextNameIndex[i])
        local btnBkg = getglobal(btnName .. "Pic")
        local textObj = getglobal(textName)
        textObj:SetText(text)
        if index == i then
          btnBkg:SetTexUV("mngfg_btn09")
          textObj:SetTextColor(254, 249, 209)
          frameObj:Show()
        else
          btnBkg:SetTexUV("mngfg_btn010")
          textObj:SetTextColor(228, 205, 145)
          frameObj:Hide()
        end
      end
    else
    end
  end
end

function MiniWorksProductionSwitchBtnTemplate_OnClick()
  local index = this:GetClientID()
  MiniWorksProductionPageSwitchBtnLayout(index)
end

function ProductionPageInfoFrameTakeBtn_Onclick(index)
  Log("ProductionPageInfoFrameTakeBtn_Onclick:")
  local uiParent = this:GetParentFrame()
  local uin = getglobal(uiParent:GetName() .. "Mini"):GetText()
  Log("uin = " .. uin)
  TakeOrCancleSubscribeCommonHandle(index, uin)
end

function TakeOrCancleSubscribeCommonHandle(index, uin)
  local longuin = getLongUin(uin)
  if index == 1 then
    ReqFollowPlayer(longuin, true)
    MiniworksSetOrCancelsubscribe(false, uin)
  elseif index == 2 then
    ReqFollowPlayer(longuin, false)
    MiniworksSetOrCancelsubscribe(true, uin)
  end
end

function ResourceShop_OnClick()
  standReportEvent("3", "MINI_WORKSHOP_CONTAINER_1", "ResourceContent", "click")
  GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromLobby)
  local ret = OpenResShop({isFromLobby = true})
  if ret then
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
    if not ctrl then
      GetInst("UIManager"):Open("ResourceCenter", {UpdateView = false})
      GetInst("UIManager"):Close("ResourceCenter")
    end
    local frame = getglobal("ResourceShop")
    if frame and not frame:IsShown() then
      frame:Show()
    end
    getglobal("MiniWorksFrame"):Hide()
    GetInst("MiniUIManager"):CloseUI("NewMiniWorksMainAutoGen")
  end
end

function SubscribeWndLayout()
  local box_name = "SubscribePageBox"
  local archive_h = 115
  local plane_name = box_name .. "Plane"
  local titleHeight = 42
  local topOffset = 10
  local y = topOffset
  for i = 1, 999 do
    if not HasUIFrame(box_name .. "Wnd" .. i) then
      break
    end
    local Wnd = getglobal(box_name .. "Wnd" .. i)
    if Wnd:IsShown() then
      Wnd:SetPoint("top", plane_name, "top", 0, y)
      y = y + archive_h
    end
  end
  local boxHeight = getglobal(box_name):GetRealHeight()
  if y < boxHeight then
    y = boxHeight
  end
  local plane = getglobal(plane_name)
  local planeWidth = plane:GetWidth()
  plane:SetSize(planeWidth, y)
end

function SubscribeMapLayout(InfoName)
  local offset_X = 24
  local archive_h = 132
  local offset_top = 83
  local y = 0
  for i = 1, 999 do
    if not HasUIFrame(InfoName .. "Archive" .. i) then
      break
    end
    local archive = getglobal(InfoName .. "Archive" .. i)
    if (i - 1) % 2 == 0 then
      archive:SetPoint("topright", InfoName, "top", 0 - offset_X, offset_top + y)
    else
      archive:SetPoint("topleft", InfoName, "top", offset_X, offset_top + y)
    end
    local row = math.floor(i / 2)
    y = row * archive_h
  end
  local totalHeight = y + offset_top + archive_h
  local InfoObj = getglobal(InfoName)
  local infoWidth = InfoObj:GetWidth()
  InfoObj:SetSize(infoWidth, totalHeight)
end

function MiniWorksSelfCenterSubscribeEnter_OnClick()
  getglobal("MiniWorksSelfCenterSubscribePage"):Show()
  MapDownloadReportMgr:SetMiniWorkMyTypeSubType(ReportDefine.MiniWorkMytypeSubDefine.Subscribe)
end

function MiniWorksSelfCenterSubscribePageCloseBtn_OnClick()
  this:GetParentFrame():Hide()
end

function MiniWorksSelfCenterSubscribePage_OnShow()
  getglobal("SubscribePageBox"):resetOffsetPos()
  MiniworksGetSubscribeList(0, UpdateSubscribePageUsersList)
end

function UpdateSubscribePageUsersList()
  Log("UpdateSubscribePageUsersList:")
  local uinList = {}
  for k, v in pairs(g_SubscribeList) do
    table.insert(uinList, k)
  end
  for i = 1, 999 do
    local WndName = "SubscribePageBoxWnd" .. i
    if not HasUIFrame(WndName) then
      break
    end
    local WndObj = getglobal(WndName)
    if uinList and 0 < #uinList and uinList[i] then
      WndObj:Show()
      local userdata = {
        _uin = uinList[i],
        _WndObj = WndObj
      }
      GetSubscribeDynamicSelfInfo(uinList[i], Resp_UpdateSubscribeSignalUserInfo, userdata)
    else
      WndObj:Hide()
    end
  end
  SubscribeWndLayout()
end

function Resp_UpdateSubscribeSignalUserInfo(ret, userdata)
  Log("Resp_UpdateSubscribeSignalUserInfo:")
  if ret and ret.ret == 0 and ret.profile and userdata then
    local WndObj = userdata._WndObj
    local WndName = WndObj:GetName()
    local InfoName = getglobal(WndName .. "Name")
    local InfoMini = getglobal(WndName .. "Mini")
    local headObj = getglobal(WndName .. "HeadBtnBkg")
    local infoNameStr = ""
    if ret.profile.RoleInfo and ret.profile.RoleInfo.NickName then
      infoNameStr = ret.profile.RoleInfo.NickName
    end
    InfoName:SetText(infoNameStr)
    local infoMiniStr = userdata._uin or 0
    InfoMini:SetText(infoMiniStr)
    local model = ret.profile.RoleInfo and ret.profile.RoleInfo.Model or 0
    local skinid = ret.profile.RoleInfo and ret.profile.RoleInfo.SkinID or 0
    if ret.profile.header and ret.profile.header.url then
      SetUserHeadIconByUrl(ret.profile.header.url, ret.profile.header.checked, uin, headObj)
    else
      headObj:SetTexture("ui/roleicons/" .. GetHeadIconIndex(model, skinid) .. ".png")
    end
    local headFrameUI = WndName .. "HeadBtnFrame"
    local headFrameId = ret.profile.head_frame_id or 1
    Log("HeadFrameId = " .. headFrameId)
    changeHeadFrameTxtPic(ret.profile.head_frame_id or 1, headFrameUI)
    local bIsExisted = false
    ret.profile.uin = infoMiniStr
    if 0 < #g_SubscribeDynamicPlayerInfo then
      for i = 1, #g_SubscribeDynamicPlayerInfo do
        if ret.profile.uin == g_SubscribeDynamicPlayerInfo[i].profile.uin then
          bIsExisted = true
        end
      end
    end
    if not bIsExisted then
      Log("Save UserProfile, uin = " .. ret.profile.uin)
      table.insert(g_SubscribeDynamicPlayerInfo, ret)
    end
  end
end

function UpdateSubscribePageDynamicUI()
  UpdateSubscribeDynamic()
  SubscribeWndLayout()
end

function MiniWorksSelfCenterSubscribePage_OnHide()
end

function SubscribePageBox_OnMovieFinished()
  Log("SubscribePageBox_OnMovieFinished")
  Log("g_nProdectionDynaminCurTime = " .. g_nProdectionDynaminCurTime)
  if g_nProdectionDynaminCurTime <= 0 then
  else
    MiniworksGetSubscribeList(g_nProdectionDynaminCurTime, UpdateSubscribePageDynamicUI)
  end
end

function UpdateSubscribeDynamic()
  Log("UpdateSubscribeDynamic:")
  for i = 1, 999 do
    local WndName = "SubscribePageBoxWnd" .. i
    if not HasUIFrame(WndName) then
      break
    end
    local WndObj = getglobal(WndName)
    if g_SubscribeDynamicList and 0 < #g_SubscribeDynamicList and g_SubscribeDynamicList[i] then
      WndObj:Show()
      UpdateSignalSubscribeDynamic(WndObj, g_SubscribeDynamicList[i])
    else
      WndObj:Hide()
    end
  end
end

function UpdateSignalSubscribeDynamic(_WndObj, _SignalDynamic)
  local WndName = _WndObj:GetName()
  local timeObj = getglobal(WndName .. "Time")
  local timeString = tostring(_SignalDynamic.t or 0)
  timeString = os.date("%Y-%m-%d    %H:%M:%S", timeString)
  timeObj:SetText(timeString)
  local userdata = {
    uin = _SignalDynamic.uin,
    WndObj = _WndObj
  }
  GetSubscribeDynamicSelfInfo(_SignalDynamic.uin, Rest_GetSubscribeDynamicSelfInfo, userdata)
end

function RestSubscribeDynamicMap(maps, _WndObj)
  if true then
    repeat
      Log("RestSubscribeDynamicMap:")
      Log("maps:")
      do break end -- pseudo-goto
      local WndName = _WndObj:GetName()
      local InfoName = WndName .. "Info"
      if maps and maps[1] and _WndObj then
        local map = maps[1]
        local archui = getglobal(InfoName .. "Archive1")
        UpdateSingleArchive(archui, map, {hideRankTag = false})
        table.insert(g_SubscribeDynamicMapList, map)
      else
        getglobal(InfoName .. "Archive1"):Hide()
        getglobal(InfoName .. "Error"):Show()
        else
          for i = 1, #maps do
            local map = maps[i]
            table.insert(g_SubscribeDynamicMapList, map)
          end
          for i = 1, 999 do
            local WndName = "SubscribePageBoxWnd" .. i
            local ArchiveName = WndName .. "InfoArchive1"
            if not HasUIFrame(WndName) then
              break
            end
            if i > #g_SubscribeDynamicList then
              break
            end
            local errObj = getglobal(WndName .. "InfoError")
            local archui = getglobal(ArchiveName)
            for k = 1, #g_SubscribeDynamicMapList do
              if g_SubscribeDynamicList[i] and g_SubscribeDynamicList[i].wid == g_SubscribeDynamicMapList[k].owid then
                local map = g_SubscribeDynamicMapList[k]
                errObj:Hide()
                archui:Show()
                UpdateSingleArchive(archui, map, {hideRankTag = false})
                break
              else
                errObj:Show()
                archui:Hide()
              end
            end
          end
        end
      end
    until true
end

function GetSubscribeDynamicSelfInfo(_op_uin, _callback, _userdata)
  local uin_ = _op_uin
  local url_ = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. uin_ .. "&" .. "fast=110" .. "&" .. http_getS1Map()
  Log("url_ = " .. url_)
  if _callback then
    if g_SubscribeDynamicPlayerInfo and 0 < #g_SubscribeDynamicPlayerInfo then
      for i = 1, #g_SubscribeDynamicPlayerInfo do
        if _op_uin == g_SubscribeDynamicPlayerInfo[i].profile.uin then
          _callback(g_SubscribeDynamicPlayerInfo[i], _userdata)
          return
        end
      end
    end
    Log("Don`t_Existed, Need_Get_From_Server")
    ns_http.func.rpc(url_, _callback, _userdata, nil, true)
  end
end

function Rest_GetSubscribeDynamicSelfInfo(ret, _userdata)
  Log("Rest_GetSubscribeDynamicSelfInfo:")
  local WndObj = _userdata.WndObj
  local WndName = WndObj:GetName()
  local InfoName = getglobal(WndName .. "InfoName")
  local InfoMini = getglobal(WndName .. "InfoMini")
  local headObj = getglobal(WndName .. "InfoHead")
  if ret and ret.ret == 0 and ret.profile then
    local infoNameStr = ""
    if ret.profile.RoleInfo and ret.profile.RoleInfo.NickName then
      infoNameStr = ret.profile.RoleInfo.NickName
    end
    InfoName:SetText(infoNameStr)
    local infoMiniStr = _userdata.uin or 0
    InfoMini:SetText(infoMiniStr)
    local model = ret.profile.RoleInfo.Model or 0
    local skinid = ret.profile.RoleInfo.SkinID or 0
    if ret.profile.header and ret.profile.header.url then
      SetUserHeadIconByUrl(ret.profile.header.url, ret.profile.header.checked, uin, headObj)
    else
      headObj:SetTexture("ui/roleicons/" .. GetHeadIconIndex(model, skinid) .. ".png")
    end
    ret.profile.uin = infoMiniStr
    table.insert(g_SubscribeDynamicPlayerInfo, ret)
  end
end

function GetSubscribeDynamicMapFromArchive(archui)
  Log("GetSubscribeDynamicMapFromArchive:")
  local map
  local WndObj = archui:GetParentFrame():GetParentFrame()
  local archindex = WndObj:GetClientID() or 1
  if g_SubscribeDynamicList and g_SubscribeDynamicList[archindex] and g_SubscribeDynamicMapList then
    for i = 1, #g_SubscribeDynamicMapList do
      if g_SubscribeDynamicList[archindex].wid == g_SubscribeDynamicMapList[i].owid then
        Log("break: i = " .. i)
        map = g_SubscribeDynamicMapList[i]
        break
      end
    end
  end
  return map
end

function MiniWorksSelfCenterPurchaseEnter_OnClick()
  getglobal("MiniWorksSelfCenterPurchasePage"):Show()
end

function MiniWorksSelfCenterPurchasePageCloseBtn_OnClick()
  this:GetParentFrame():Hide()
end

function MiniWorksSelfCenterPurchasePage_OnShow()
end

function MiniWorksSelfCenterPurchasePage_OnHide()
end

function MiniWorksSelfCenterHomeEnter_OnClick()
  getglobal("MiniWorksSelfCenterHomePage"):Show()
end

function MiniWorksSelfCenterHomePageCloseBtn_OnClick()
  this:GetParentFrame():Hide()
end

function MiniWorksSelfCenterHomePage_OnShow()
end

function MiniWorksSelfCenterHomePage_OnHide()
end

local t_AttentionConnoisseurUins = {}
local t_ConnoisseurUins = {}
local pullingAttentionConnoisseurUins = false

function AttentionConnoisseruOnSwitchAccount()
  t_AttentionConnoisseurUins = {}
  pullingAttentionConnoisseurUins = false
end

function UpdateAttentionConnoisseurUins(t_ConnoisseurUins)
  t_AttentionConnoisseurUins = {}
  for i = 1, #t_ConnoisseurUins do
    local fridData = GetFlowingPlayerData and GetFlowingPlayerData(tonumber(t_ConnoisseurUins[i])) or nil
    if fridData then
      table.insert(t_AttentionConnoisseurUins, tonumber(t_ConnoisseurUins[i]))
    end
  end
  print("kekeke t_AttentionConnoisseurUins", t_AttentionConnoisseurUins)
end

function UpdateAttentionConnoisserurUI()
  for i = 1, 999 do
    if HasUIFrame("AttentionConnoisseur" .. i) == false then
      break
    end
    local ui = getglobal("AttentionConnoisseur" .. i)
    if i <= #t_AttentionConnoisseurUins then
      ui:Show()
      local fridData = GetFlowingPlayerData and GetFlowingPlayerData(t_AttentionConnoisseurUins[i]) or nil
      if fridData then
        getglobal(ui:GetName() .. "Name"):SetText(fridData.name or "")
        getglobal(ui:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(fridData.uin or 0)))
        HeadCtrl:SetPlayerHeadByUin(ui:GetName() .. "HeadBtnIcon", fridData.uin, fridData.headmodel, fridData.headskin)
        if fridData.headurl and fridData.headurl ~= "" then
          HeadCtrl:SetPlayerHead(ui:GetName() .. "HeadBtnIcon", 1, fridData.headurl)
        end
        HeadFrameCtrl:SetPlayerheadFrameName(ui:GetName() .. "HeadBtnFrame", fridData.headframe)
      else
        getglobal(ui:GetName() .. "Name"):SetText("???")
        getglobal(ui:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(t_AttentionConnoisseurUins[i] or 0)))
        getglobal(ui:GetName() .. "HeadBtnIcon"):SetTexture("items/hand.png")
      end
    else
      ui:Hide()
    end
  end
  local num = #t_AttentionConnoisseurUins
  local height = math.max((num - 1) * 117 + 109, 515)
  getglobal("AttentionConnoisseurBoxPlane"):SetHeight(height)
end

function AttentionConnoisserurRefreshUpdate()
  threadpool:work(function()
    local box = getglobal("AttentionConnoisseurBox")
    while box:IsShown() do
      for i = 1, 999 do
        if HasUIFrame("AttentionConnoisseur" .. i) == false then
          break
        end
        local fridUi = getglobal("AttentionConnoisseur" .. i)
        local top = fridUi:GetRealTop()
        local boxtop = box:GetRealTop()
        if fridUi:IsShown() and top - boxtop <= 465 then
          local fridData = GetFlowingPlayerData and GetFlowingPlayerData(t_AttentionConnoisseurUins[i]) or nil
          if fridData and fridData.needpull and fridData.needpull < 3 then
            fridData.needpull = fridData.needpull + 1
            local code, ret = BuddyManager:query_friend_info(fridData.uin)
            if not box:IsShown() then
              return
            end
            if code == ErrorCode.OK then
              OnFriendInfo(ret)
            else
              ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
            end
          end
        end
      end
      threadpool:wait(2)
    end
  end)
end

function ReqConnoisseurUins()
  if pullingAttentionConnoisseurUins then
    return
  end
  pullingAttentionConnoisseurUins = true
  local url = mapservice.getserver() .. "/miniw/map/?act=get_all_experter_list"
  url = UrlAddAuth(url)
  if GetClientInfo():isPureServer() == false then
    ShowLoadLoopFrame(true, "file:miniworks -- func:ReqConnoisseurUins")
  end
  ns_http.func.rpc(url, RespConnoisseurUins, nil, nil, true)
end

function RespConnoisseurUins(data)
  print("kekeke RespConnoisseurUins:", data)
  ShowLoadLoopFrame(false)
  if pullingAttentionConnoisseurUins then
    pullingAttentionConnoisseurUins = false
    if data.ret ~= "" then
      local t = StringSplit(data.ret, ",")
      if t then
        print("kekeke t_ConnoisseurUins", t)
        t_ConnoisseurUins = t
        UpdateAttentionConnoisseurUins(t)
        UpdateAttentionConnoisserurUI()
        AttentionConnoisserurRefreshUpdate()
      end
    end
  end
end

function AttentionConnoisseurBox_OnMouseMove()
  getglobal("AttentionConnoisseurBoxFuncFrame"):Hide()
end

function AttentionConnoisseurTemplate_OnClick()
  getglobal("AttentionConnoisseurBoxFuncFrame"):Hide()
end

function AttentionConnoisseurTemplateFuncBtn_OnClick()
  if getglobal("AttentionConnoisseurBoxFuncFrame"):IsShown() then
    getglobal("AttentionConnoisseurBoxFuncFrame"):Hide()
  else
    local index = this:GetParentFrame():GetClientID()
    local top = this:GetRealTop()
    local boxtop = getglobal("AttentionConnoisseurBox"):GetRealTop()
    if 324 < top - boxtop then
      getglobal("AttentionConnoisseurBoxFuncFrameArrow"):setUvType(5)
      getglobal("AttentionConnoisseurBoxFuncFrame"):SetPoint("bottomright", this:GetName(), "topright", 12, 14)
      getglobal("AttentionConnoisseurBoxFuncFrameArrow"):SetPoint("top", "AttentionConnoisseurBoxFuncFrame", "bottomright", -45, -13)
    else
      getglobal("AttentionConnoisseurBoxFuncFrameArrow"):setUvType(0)
      getglobal("AttentionConnoisseurBoxFuncFrame"):SetPoint("topright", this:GetName(), "bottomright", 12, -14)
      getglobal("AttentionConnoisseurBoxFuncFrameArrow"):SetPoint("bottom", "AttentionConnoisseurBoxFuncFrame", "topright", -45, 13)
    end
    getglobal("AttentionConnoisseurBoxFuncFrame"):SetClientID(index)
    getglobal("AttentionConnoisseurBoxFuncFrame"):Show()
  end
end

function AttentionConnoisseurBoxFuncCancelAttention_OnClick()
  local index = this:GetParentFrame():GetClientID()
  if 0 < index and index <= #t_AttentionConnoisseurUins then
    local uin = t_AttentionConnoisseurUins[index]
    ReqFollowPlayer(uin, false)
    local txt_ = getglobal("PlayerCenterFrameSubPage1Info2Txt")
    local text_ = GetS(210) .. ":" .. ns_playercenter.attention_count - 1
    txt_:SetText(text_)
    if ns_playercenter.server_ret.profile and ns_playercenter.server_ret.profile.relation then
      ns_playercenter.server_ret.profile.relation.friend_beattention = ns_playercenter.attention_count - 1
    end
  end
end

function RemoveAttentionConnoisseur(uin)
  for k, v in ipairs(t_AttentionConnoisseurUins) do
    if v == uin then
      table.remove(t_AttentionConnoisseurUins, k)
      return true
    end
  end
  return false
end

function TryAddAttentionConnoisseur(uin)
  print("kekeke TryAddAttentionConnoisseur", t_ConnoisseurUins, uin)
  for k, v in ipairs(t_ConnoisseurUins) do
    if tonumber(v) == uin then
      table.insert(t_AttentionConnoisseurUins, tonumber(v))
      break
    end
  end
end

function UpdateAttentionConnoisseurOnChange(uin, type)
  print("kekeke UpdateAttentionConnoisseurOnChange", uin, type)
  if type == "remove" then
    if RemoveAttentionConnoisseur(uin) and getglobal("AttentionConnoisseurBox"):IsShown() then
      getglobal("AttentionConnoisseurBoxFuncFrame"):Hide()
      UpdateAttentionConnoisserurUI()
    end
  elseif type == "add" then
    TryAddAttentionConnoisseur(uin)
  end
  print("kekeke t_AttentionConnoisseurUins", t_AttentionConnoisseurUins)
end

function AttentionConnoisseurBoxFuncDetail_OnClick()
  local index = this:GetParentFrame():GetClientID()
  if 0 < index and index <= #t_AttentionConnoisseurUins then
    local uin = t_AttentionConnoisseurUins[index]
    SearchPlayerByUin(uin)
  end
end

function MiniWorksSelfCenterAttentionConnoisseurEnter_OnClick()
  getglobal("MiniWorksSelfCenterAttentionConnoisseurPage"):Show()
  MapDownloadReportMgr:SetMiniWorkMyTypeSubType(ReportDefine.MiniWorkMytypeSubDefine.Attention)
end

function MiniWorksSelfCenterAttentionConnoisseurPageCloseBtn_OnClick()
  this:GetParentFrame():Hide()
end

function MiniWorksSelfCenterAttentionConnoisseurPage_OnLoad()
  for i = 1, 999 do
    if HasUIFrame("AttentionConnoisseur" .. i) == false then
      break
    end
    local ui = getglobal("AttentionConnoisseur" .. i)
    ui:SetPoint("topleft", "AttentionConnoisseurBoxPlane", "topleft", 0, 117 * (i - 1))
  end
end

function MiniWorksSelfCenterAttentionConnoisseurPage_OnShow()
  if next(t_AttentionConnoisseurUins) == nil then
    ReqConnoisseurUins()
    UpdateAttentionConnoisserurUI()
  else
    UpdateAttentionConnoisserurUI()
    AttentionConnoisserurRefreshUpdate()
  end
end

function MiniWorksSelfCenterAttentionConnoisseurPage_OnHide()
  getglobal("AttentionConnoisseurBoxFuncFrame"):Hide()
end

function MiniWorksSelfCenterAttentionConnoisseurPage_OnClick()
  getglobal("AttentionConnoisseurBoxFuncFrame"):Hide()
end

local EvaluationInviteArchive_Max = 20

function MiniWorksSelfCenterEvaluationInviteEnter_OnClick()
  getglobal("MiniWorksFrameSelfCenterEvaluationInviteRedTag"):Hide()
  getglobal("MiniWorksSelfCenterEvaluationInvitePage"):Show()
end

function MiniWorksSelfCenterEvaluationInvitePageCloseBtn_OnClick()
  this:GetParentFrame():Hide()
end

function MiniWorksSelfCenterEvaluationInvitePageRefresh_OnClick()
  EvaluationInviteArchiveLayout(false)
  getglobal("EvaluationInviteBox"):resetOffsetPos()
  ReqExpertTaskMaps()
end

function EvaluationInviteArchiveLayout(isShow)
  for i = 1, EvaluationInviteArchive_Max / 2 do
    for j = 1, 2 do
      local index = j + (i - 1) * 2
      local archUI = getglobal("EvaluationInvite" .. index)
      if isShow then
        archUI:Show()
        archUI:SetWidth(591)
        local likeIcon = getglobal("EvaluationInvite" .. index .. "NowPlayerIcon")
        local funcBtn = getglobal("EvaluationInvite" .. index .. "FuncBtn")
        archUI:SetPoint("topleft", "EvaluationInviteBoxPlane", "topleft", (j - 1) * 617, (i - 1) * 130)
        funcBtn:SetPoint("right", archUI:GetName(), "right", -5, -10)
        likeIcon:SetTexUV("mngf_icon_js")
      else
        archUI:Hide()
      end
    end
  end
end

function MiniWorksSelfCenterEvaluationInvitePage_OnLoad()
  EvaluationInviteArchiveLayout(true)
end

function MiniWorksSelfCenterEvaluationInvitePage_OnShow()
  EvaluationInviteArchiveLayout(false)
  getglobal("EvaluationInviteBox"):resetOffsetPos()
  if next(mapservice.expertTaskMapsAllOwids) == nil then
    local t = getkv("expert_task_owids", "expert_task")
    if t and next(t) ~= nil then
      print("kekeke MiniWorksSelfCenterEvaluationInvitePage_OnShow t", t)
      for i = 1, #t do
        table.insert(mapservice.expertTaskMapsAllOwids, t[i])
      end
    else
      print("kekeke MiniWorksSelfCenterEvaluationInvitePage_OnShow t is nil")
      ReqExpertTaskMaps()
      return
    end
  end
  if next(mapservice.expertTaskMaps) == nil then
    ReqExpertTaskMapDetail()
  else
    UpdateEvaluationInviteArchive()
  end
end

function MiniWorksSelfCenterEvaluationInvitePage_OnHide()
end

function UpdateEvaluationInviteArchive()
  for i = 1, EvaluationInviteArchive_Max do
    local archUI = getglobal("EvaluationInvite" .. i)
    if i <= #mapservice.expertTaskMaps then
      local map = mapservice.expertTaskMaps[i]
      archUI:Show()
      UpdateSingleArchive(archUI, map)
      local nowPlayer = getglobal(archUI:GetName() .. "NowPlayer")
      if map.rank == 1 and map.push_up1 and map.push_up1 > 0 then
        nowPlayer:SetText(GetS(1306, map.push_up1))
      else
        nowPlayer:SetText(GetS(1307))
      end
    else
      archUI:Hide()
    end
  end
  local num = #mapservice.expertTaskMaps
  print("kekeke UpdateEvaluationInviteArchive num", num)
  local height = math.ceil(#mapservice.expertTaskMaps / 2) * 130
  height = 515 < height and height or 515
  getglobal("EvaluationInviteBoxPlane"):SetHeight(height)
end

function MiniWorksLeftLabelBtnRedTagHandle(bIsShow)
  Log("MiniWorksLeftLabelBtnRedTagHandle:")
  local needShow = false
  for i = 1, Theme_List_Max do
    if i <= #mapservice.topics then
      local topic = mapservice.topics[i]
      if MiniWorksThemeredTag_SaveOrGet(topic.id, topic.red_version, false) then
        needShow = true
      end
    end
  end
  if needShow then
    getglobal("MiniWorksFrameLabel4RedTag"):Show()
  else
    getglobal("MiniWorksFrameLabel4RedTag"):Hide()
  end
  local time = getkv("expert_task_time")
  if getExpert() == 2 and (time == nil or not AccountManager:isSameDay(time, os.time())) then
    setkv("expert_task_time", os.time())
    getglobal("MiniWorksFrameLabel3RedTag"):Show()
    getglobal("MiniWorksFrameSelfCenterEvaluationInviteRedTag"):Show()
  end
end

function MiniWorksThemeredTag_SaveOrGet(themeId, red_version, bIsSave)
  Log("MiniWorksThemeredTag_SaveOrGet:")
  if themeId and red_version and 0 ~= red_version then
    local uin = GetMyUin()
    local strFlag = "map_topic_red_"
    local filename = "map_topic_redtag"
    local k = "" .. themeId .. red_version
    local cache = getkv(filename, filename) or {}
    if bIsSave then
      print("Save:")
      cache[k] = true
      setkv(filename, cache, filename)
    else
      print("Get:")
      if cache and cache[k] then
        print("111:")
        return false
      else
        print("222")
        return true
      end
    end
  else
    return false
  end
end

function MiniWorksThemeredTag_Update(themeIndex, bIsSave)
  print("MiniWorksThemeredTag_Update: themeIndex = ", themeIndex)
  print(mapservice.topics[themeIndex])
  local uiName = "Theme" .. themeIndex
  local themeObj = getglobal(uiName)
  local topicOjb = mapservice.topics[themeIndex]
  local redtagObj = getglobal(uiName .. "RedTag")
  redtagObj:Hide()
  if MiniWorksThemeredTag_SaveOrGet(topicOjb.id, topicOjb.red_version, bIsSave) then
    redtagObj:Show()
  end
end

local ThemeList_FirstShow = true

function ThemeListTemplate_OnClick()
  local index = this:GetClientID()
  JumpToTopicByIndex(index)
  MiniWorksThemeredTag_Update(index, true)
  m_ExposureParam:HandleClick(this:GetName(), 2)
  local id = tostring(mapservice.topics[index].id)
  standReportEvent("3", "MINI_WORKSHOP_SUBJECT_1", "SubjectCard", "click", {
    slot = tostring(index),
    cid = id,
    ctype = "10"
  })
end

function JumpToTopicByIndex(index)
  EnterMainMenuInfo.MiWorkCurrentIndex = index
  if isEnableNewMiniWorksMain and isEnableNewMiniWorksMain() then
    local config = {
      isOldData = true,
      item_id = "MINI_WORKSHOP_SUBJECT_1",
      id = mapservice.topics[index].id,
      title = mapservice.topics[index].title,
      txt1 = mapservice.topics[index].txt_big,
      pic1 = mapservice.topics[index].pic_big,
      map_list = mapservice.topics[index].map_owids
    }
    UIPackage:addPackage("miniui/miniworld/common_comp")
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
      GetInst("MiniUIManager"):OpenUI("new_main_topicdetail", "miniui/miniworld/newMiniWorks", "NewMiniWorksTopicsAutoGen", {config = config})
    else
      GetInst("MiniUIManager"):OpenUI("MiniWorksTopics", "miniui/miniworld/newMiniWorks", "MiniWorksTopicsAutoGen", {config = config})
    end
  else
    CurTopicObj = mapservice.topics[index]
    getglobal("MiniWorksFrameThemeList"):Hide()
    getglobal("MiniWorksFrameTheme"):Show()
    getglobal("ThemeArchiveBox"):resetOffsetPos()
  end
  if index == 1 and not AccountManager:getNoviceGuideState("guideworksnovice") then
    AccountManager:setNoviceGuideState("guideworksnovice", true)
    getglobal("MiniWorksFrameThemeListGuide"):Hide()
  end
end

function MiniWorksFrameThemeListGuide_OnLoad()
  this:setUpdateTime(0.05)
end

local FingerScale = 1
local ScaleSpeed = 0.1

function MiniWorksFrameThemeListGuide_OnUpdate()
  FingerScale = FingerScale + ScaleSpeed
  if 1.3 < FingerScale then
    FingerScale = 1.3
    ScaleSpeed = -0.05
  elseif FingerScale < 1 then
    FingerScale = 1
    ScaleSpeed = 0.05
  end
  local width = 100 * FingerScale
  local height = 100 * FingerScale
  getglobal("MiniWorksFrameThemeListGuideFinger"):SetSize(width, height)
end

function MiniWorksFrameThemeList_OnLoad()
end

function MiniWorksFrameThemeList_OnShow()
  standReportEvent("3", "MINI_WORKSHOP_SUBJECT_1", "-", "view")
  getglobal("MiniWorksFrameThemeListGuide"):Hide()
  if ThemeList_FirstShow then
    ThemeList_FirstShow = false
    if not AccountManager:getNoviceGuideState("guideworksnovice") then
      getglobal("MiniWorksFrameThemeListGuide"):Show()
    end
  end
  if CurTopicObj ~= nil then
    getglobal("MiniWorksFrameThemeList"):Hide()
    getglobal("MiniWorksFrameTheme"):Show()
  end
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(1)
  end
  if mapservice.topics then
    Log("LLDO:topic_test: topics = :")
  end
  threadpool:work(function()
    ReqTopicList()
  end)
end

function MiniWorksFrameThemeList_OnHide()
end

function MiniWorksFrameThemeList_OnThemeListPulled()
  UpdateThemeList()
  if IsJumpingToTopic() then
    RespJumpToTopic()
  end
end

function UpdateThemeList()
  print("UpdateThemeList:")
  for i = 1, Theme_List_Max do
    local themeui = getglobal("Theme" .. i)
    if i <= #mapservice.topics then
      local topic = mapservice.topics[i]
      themeui:Show()
      UpdateSingleTopic(themeui, topic)
      createdRoomCount_r_theme = createdRoomCount_r_theme + 1
      MiniWorksThemeredTag_Update(i, false)
    else
      themeui:Hide()
      UpdateSingleTopic(themeui, nil)
    end
  end
  MiniWorksLeftLabelBtnRedTagHandle(true)
  local plane = getglobal("ThemeListBoxPlane")
  local totalHeight = math.ceil(#mapservice.topics / 2) * SingleArchiveHeight + 16
  local height = getglobal("ThemeListBox"):GetRealHeight()
  if totalHeight < height then
    totalHeight = height
  end
  plane:SetHeight(totalHeight)
  local roomCount = #mapservice.topics
  if roomCount == 0 or roomCount <= createdRoomCount_r_theme then
    report_room_load_success_theme()
  end
end

function UpdateSingleTopic(ui, topic)
  local uiname = ui:GetName()
  if topic then
    local title = topic.title or ""
    getglobal(uiname .. "Name"):SetText(title)
    local desc = topic.txt_small or ""
    getglobal(uiname .. "Desc"):SetText(desc)
    getglobal(uiname .. "Pic"):SetTexture(mapservice.thumbnailDefaultTexture)
    local texurl = topic.pic_small
    if texurl and texurl ~= "" then
      local filename = mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(texurl) .. "_"
      ns_http.func.downloadPng(texurl, filename, nil, uiname .. "Pic", function(name)
        getglobal(name):SetTexture(filename)
        getglobal(name):Show()
      end)
    end
  else
    getglobal(uiname .. "Pic"):SetTexture("")
  end
end

function MiniWorksFrameThemeBackBtn_OnClick()
  CurTopicIndex = -1
  CurTopicObj = nil
  getglobal("MiniWorksFrameTheme"):Hide()
  getglobal("MiniWorksFrameThemeList"):Show()
end

function MiniWorksFrameBackBtn_OnClick()
  if getglobal("MiniWorksFrameTheme"):IsShown() then
    CurTopicIndex = -1
    CurTopicObj = nil
    getglobal("MiniWorksFrameTheme"):Hide()
    getglobal("MiniWorksFrameThemeList"):Show()
  end
  RoomFrameShowBackBtn(false)
end

function ThemeArchiveBoxMoreMap_OnClick()
end

function MiniWorksFrameTheme_OnShow()
  ClearThemeMapsUi()
  ReqTopicMaps(CurTopicObj)
  MiniworksSelfCenterShowBackBtn(true)
end

function MiniWorksFrameTheme_OnHide()
  MiniworksSelfCenterShowBackBtn(false)
  report_room_load_interrupt_theme()
end

function MiniWorksFrameThemeList_OnThemeMapsPulled()
  UpdateThemeMaps()
end

function ClearThemeMapsUi()
  getglobal("MiniWorksFrameThemeTitleFrameDesc"):SetText("")
  for i = 1, Theme_Archive_Max do
    local archui = getglobal("ThemeArchive" .. i)
    archui:Hide()
    UpdateSingleArchive(archui, nil)
  end
  local plane = getglobal("ThemeArchiveBoxPlane")
  local publicityHeight = 318
  local scaleY = UIFrameMgr:GetScreenScaleY()
  local totalHeight = publicityHeight + math.ceil(#CurTopicObj.maps / 2) * SingleArchiveHeight + 16
  local height = getglobal("ThemeArchiveBox"):GetHeight() / scaleY
  if totalHeight < height then
    totalHeight = height
  end
  plane:SetHeight(totalHeight)
end

function UpdateThemeMaps()
  if CurTopicObj then
    local title_ = CurTopicObj.title or ""
    getglobal("MiniWorksFrameThemeTitleFrameTitle"):SetText(title_)
    local desc = CurTopicObj.txt_big or ""
    getglobal("MiniWorksFrameThemeTitleFrameDesc"):SetText("\226\128\148\226\128\148" .. desc)
    for i = 1, Theme_Archive_Max do
      local archui = getglobal("ThemeArchive" .. i)
      if i <= #CurTopicObj.maps then
        local map = CurTopicObj.maps[i]
        archui:Show()
        UpdateSingleArchive(archui, map, {hideRankTag = true})
      else
        archui:Hide()
        UpdateSingleArchive(archui, nil)
      end
    end
    local plane = getglobal("ThemeArchiveBoxPlane")
    local publicityHeight = 318
    local totalHeight = publicityHeight + math.ceil(#CurTopicObj.maps / 2) * SingleArchiveHeight + 16
    local height = getglobal("ThemeArchiveBox"):GetHeight()
    if totalHeight < height then
      totalHeight = height
    end
    plane:SetHeight(totalHeight)
  end
end

function MiniWorksFrameCollect_OnLoad()
end

function MiniWorksFrameCollect_OnShow()
  local temp = {
    "-",
    "ContentComboBox",
    "RankComboBox",
    "Refrech"
  }
  for _, value in ipairs(temp) do
    standReportEvent("3", "MINI_WORKSHOP_COLLECT_1", value, "view")
  end
  UpdateFilterName(5)
  if IsUserOuterChecker(AccountManager:getUin()) then
    getglobal("MiniWorksFrameCollectClearAllCollectionBtn"):Show()
  else
    getglobal("MiniWorksFrameCollectClearAllCollectionBtn"):Hide()
  end
  report_room_load_start_collect()
  needCreateRoomCount_r_collect = #mapservice.collectMapAllOwids
  CollectMapsDoFilter(Collect_CurLabel)
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(1)
  end
end

function MiniWorksFrameCollect_OnHide()
  ShowLoadLoopFrame(false)
  CancelAllDownloadingThumbnails()
  report_room_load_interrupt_collect()
end

function MiniWorksFrameCollectRefresh_OnClick()
  if CanRefreshWorksByServer() then
    ReqCollectMaps()
  else
    MiniWorksFrameCollect_OnMapsPulled()
  end
  standReportEvent("3", "MINI_WORKSHOP_COLLECT_1", "Refrech", "click")
end

function MiniWorksFrameCollectFilter_OnClick()
  ShowArchiveFilterFrame(Collect_CurLabel, Collect_CurOrder, mapservice.collectOrderNames, 1)
end

function MiniWorksFrameCollectFilter2_OnClick()
  ShowArchiveFilterFrame(Collect_CurLabel, Collect_CurOrder, mapservice.collectOrderNames, 2)
end

function MiniWorksFrameCollect_SetFilter(label, order)
  Log("MiniWorksFrameCollect_SetFilter: " .. label .. ", " .. order)
  if label ~= Collect_CurLabel or order ~= Collect_CurOrder then
    Collect_CurLabel = label
    Collect_CurOrder = order
    CollectMapsDoFilter(Collect_CurLabel)
    UpdateFilterName(5)
    WorksFilterStatistics(5, label, order)
  end
end

function MiniWorksFrameCollect_OnMapsPulled()
  UpdateCollectArchive()
  if getglobal("MiniWorksFrame"):IsShown() and getglobal("ArchiveInfoFrameIntroduce"):IsShown() and CurArchiveMap ~= nil then
    UpdateShareArchiveInfoIntroduce()
  elseif getglobal("MiniWorksFrame"):IsShown() and getglobal("ArchiveInfoFrameEx"):IsShown() and CurArchiveMap ~= nil then
    MiniWorksMapInfoIntroduce()
  end
  if isEnableNewLobby() and GetInst("UIManager"):GetCtrl("lobbyMapArchiveList") then
    GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):updateCollectView(true)
  end
end

function UpdateCollectArchive()
  Log("UpdateCollectArchive")
  for i = 1, Collect_Archive_Max do
    local archui = getglobal("CollectArchive" .. i)
    if i <= #mapservice.collectMaps then
      local map = mapservice.collectMaps[i]
      archui:Show()
      UpdateSingleArchive(archui, map)
      createdRoomCount_r_collect = createdRoomCount_r_collect + 1
    else
      archui:Hide()
      UpdateSingleArchive(archui, nil)
    end
  end
  if #mapservice.collectMaps == 0 then
    getglobal("MiniWorksFrameCollectTipsFrame"):Show()
  else
    getglobal("MiniWorksFrameCollectTipsFrame"):Hide()
  end
  local plane = getglobal("CollectArchiveBoxPlane")
  local totalHeight = math.ceil(#mapservice.collectMaps / 2) * SingleArchiveHeight + 16
  local scaleY = UIFrameMgr:GetScreenScaleY()
  local height = getglobal("CollectArchiveBox"):GetRealHeight() / scaleY
  if totalHeight < height then
    totalHeight = height
  end
  plane:SetHeight(totalHeight)
  local roomCount = needCreateRoomCount_r_collect
  if roomCount == 0 or roomCount <= createdRoomCount_r_collect then
    report_room_load_success_collect()
  end
end

function MiniWorksFrameSearch1InputEdit_OnFocusLost()
  if GetClientInfo():isMobile() then
    MiniWorksFrameSearch1InputBtn_OnClick()
  end
end

function MiniWorksFrameSearch1InputEdit_OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  MiniWorksFrameSearch1InputBtn_OnClick()
end

function MiniWorksFrameSearch1InputBtn_OnClick()
  local input = getglobal("MiniWorksFrameSearch1InputEdit"):GetText()
  if input == nil or input == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  input = LuaReomve(input, " ")
  input = LuaReomve(input, "\r")
  input = LuaReomve(input, "\n")
  if CheckFilterString(input) and not getglobal("MiniWorksFrameSetBlackBtn"):IsShown() then
    return
  end
  if not CanUseNet() then
    return
  end
  for i = 1, Search_Archive_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("SearchArchive" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetPoint("topright", "SearchArchiveBoxPlane", "top", -3, (i - 1) * SingleArchiveHeight)
      else
        archive:SetPoint("topleft", "SearchArchiveBoxPlane", "top", 3, (i - 1) * SingleArchiveHeight)
      end
    end
  end
  for i = 1, 60 do
    getglobal("SearchAuthor" .. i):Hide()
  end
  getglobal("SearchArchiveBox"):setCurOffsetY(0)
  getglobal("SearchArchiveBoxRoleInfo"):Hide()
  ReqSearchMapsByType(input)
end

function MiniWorksFrameSearch1_OnResultsPulled()
  local uin = tonumber(getglobal("MiniWorksFrameSearch1InputEdit"):GetText()) or 0
  if #mapservice.searchedMaps == 0 then
    ShowGameTips(GetS(3831), 3)
    Miniworks_UselessReport(2, uin, 2)
  else
    Miniworks_UselessReport(2, uin, 1)
  end
  UpdateSearchArchive()
  if getglobal("MiniWorksFrame"):IsShown() and getglobal("ArchiveInfoFrameIntroduce"):IsShown() and CurArchiveMap ~= nil then
    UpdateShareArchiveInfoIntroduce()
  end
end

function MiniWorksFrameSearch1_OnLoad()
end

function MiniWorksFrameSearch1_OnShow()
  if not getglobal("ArchiveInfoFrameEx"):IsShown() then
    MiniWorksFrameSearch1DelBtn_OnClick()
  end
  UpdateMiniWorksFrameSearch1()
end

function MiniWorksFrameSearch1_OnHide()
  ShowLoadLoopFrame(false)
  CancelAllDownloadingThumbnails()
end

function UpdateSearchArchive()
  for i = 1, Search_Archive_Max do
    local archui = getglobal("SearchArchive" .. i)
    if i <= #mapservice.searchedMaps then
      local map = mapservice.searchedMaps[i]
      archui:Show()
      UpdateSingleArchive(archui, map)
    else
      archui:Hide()
      UpdateSingleArchive(archui, nil)
    end
  end
  local plane = getglobal("SearchArchiveBoxPlane")
  local totalHeight = (math.ceil(#mapservice.searchedMaps / 2) + 1) * SingleArchiveHeight
  if totalHeight < getglobal("SearchArchiveBox"):GetRealHeight() then
    totalHeight = getglobal("SearchArchiveBox"):GetRealHeight()
  end
  plane:SetHeight(totalHeight)
end

function MiniWorksFrame_ShowSearchUinUI(uin)
  HideLobby()
  getglobal("MiniWorksFrame"):Show()
  local searchLabel = 6
  if searchLabel ~= CurLabel then
    CurLabel = searchLabel
    UpdateLabelState()
    ShowCurWorksFrame(true)
  end
  getglobal("MiniWorksFrameSearch1InputEdit"):SetText(tostring(uin))
  MiniWorksFrameSearch1InputBtn_OnClick()
end

function MiniWorksFrameMaterial_OnShow()
  ReqMaterialMods()
  MiniworksUpdateMaterialMods()
end

function MiniWorksFrameMaterial_OnHide()
  ShowLoadLoopFrame(false)
  CancelAllDownloadingThumbnails()
  report_room_load_interrupt_material()
end

function MiniWorksFrameMaterial_OnMaterialModsPulled()
  MiniworksUpdateMaterialMods()
end

function MiniWorksFrameMaterial_OnUnlockStateUpdated()
  MiniworksUpdateMaterialMods()
  if getglobal("MaterialInfoFrame"):IsShown() then
    SetMaterialInfoFrame(MaterialInfoFrame_mod)
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
      getglobal("MaterialInfoFrame"):Hide()
    end
  end
end

function MiniworksUpdateMaterialMods()
  Log("MiniworksUpdateMaterialMods")
  local materialLibCtrl = GetInst("UIManager"):GetCtrl("MaterialLib")
  local materialLibMaterialCtrl = GetInst("UIManager"):GetCtrl("MaterialLibMaterial")
  if materialLibCtrl and IsUIFrameShown("MaterialLib") and materialLibMaterialCtrl and IsUIFrameShown("MaterialLibMaterial") then
    materialLibMaterialCtrl:UpdateMaterialMods()
    return
  end
  for i = 1, Material_Mods_Max do
    local ui = getglobal("MaterialsEntry" .. i)
    if i <= #mapservice.materialmods then
      local mod = mapservice.materialmods[i]
      Log(mod.uuid)
      ui:Show()
      UpdateSingleMod(ui, mod)
      createdRoomCount_r_material = createdRoomCount_r_material + 1
    else
      ui:Hide()
      UpdateSingleMod(ui, nil)
    end
  end
  local plane = getglobal("MaterialsPlane")
  local totalHeight = math.ceil(#mapservice.materialmods / 2) * SingleArchiveHeight + 16
  local height = getglobal("Materials"):GetRealHeight()
  if totalHeight < height then
    totalHeight = height
  end
  plane:SetHeight(totalHeight)
  report_room_load_success_material()
end

local buyingMaterialMod

function Miniworks_DownLoadMeteralPack(mod, btnUI)
  Log("Miniworks_DownLoadMeteralPack: btnUI = " .. btnUI)
  local modSize = ModMgr:isModExisted(mod.uuid)
  if -1 == modSize then
    JumpToShowMaterialMod()
  else
    if not GetInst("UIManager"):CheckUINeedPkg("Material") then
      return
    end
    Log("DownLoad: uuid = " .. mod.uuid)
    if mMeteralLoadState and mMeteralLoadState[mod.uuid] and mMeteralLoadState[mod.uuid].loading then
      Log("Is Loading Now!")
    else
      Log("Start Load!")
      ModMgr:downLoadModFile(mod.uuid)
      mMeteralLoadState[mod.uuid] = {
        loading = true,
        toLoadSize = modSize,
        _btnUI = btnUI
      }
      SetMeteralBtnDownloadState(btnUI, 1)
    end
    if mod.cost_item_id == 10000 then
      statisticsGameEvent(10002, "%d", 1)
    elseif mod.cost_item_id == 10002 then
      statisticsGameEvent(10002, "%d", 2)
    end
  end
end

function SetMeteralBtnDownloadState(btnUI, state)
  Log("SetMeteralBtnDownloadState: state = " .. state)
  if btnUI then
    local downicon = getglobal(btnUI .. "DownIcon")
    local downsize = getglobal(btnUI .. "DownSize")
    local text = getglobal(btnUI .. "TxtUse")
    Log("btnUI = " .. btnUI)
    downicon:Hide()
    downsize:Hide()
    if 1 == state then
      text:Show()
      text:SetText(GetS(9258))
    elseif 2 == state then
      text:Show()
      text:SetText(GetS(4772))
      text:SetTextColor(51, 55, 55)
    end
  end
end

function MiniworksModTemplateFuncBtn_OnClick()
  local index = this:GetParentFrame():GetClientID()
  local mod = mapservice.materialmods[index]
  local userdata = {
    _mod = mod,
    _btnUI = this:GetName()
  }
  if ns_data.mod_unlock_list and ns_data.mod_unlock_list[mod.uuid] then
    Miniworks_DownLoadMeteralPack(mod, this:GetName())
  else
    ReqGetMaterialModUnlocked(mod.uuid, function(hasunlocked, userdata)
      local mod = userdata._mod
      local btnUI = userdata._btnUI
      Log("material mod " .. mod.uuid .. "  hasunlocked=" .. tostring(hasunlocked))
      if hasunlocked then
        if not ns_data.mod_unlock_list then
          ns_data.mod_unlock_list = {}
        end
        ns_data.mod_unlock_list[mod.uuid] = true
        Miniworks_DownLoadMeteralPack(mod, btnUI)
      else
        AskBuyMaterialMod(mod)
      end
    end, userdata)
  end
end

function JumpToShowMaterialMod()
  local creationCenterMainCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
  if creationCenterMainCtrl and GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
    creationCenterMainCtrl:ReturnBtnClick()
  end
  getglobal("MiniWorksFrame"):Hide()
  ShowLobby()
  local worldlist = AccountManager:getMyWorldList()
  if worldlist:getNumWorld() > 0 then
    local wdesc = worldlist:getWorldDesc(0)
    if isEnableNewLobby and isEnableNewLobby() then
      GetInst("lobbyDataManager"):SetCurSelectedArchiveData(wdesc.worldid)
    else
      ArchiveWorldDesc = wdesc
      ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
    end
    ShowMapDetailInfo()
    getglobal("ArchiveInfoFrameEditMaterialBtnGuide"):Show()
  end
end

function AskBuyMaterialMod(mod)
  if mod.cost_item_id > 0 and 0 < mod.cost_item_num then
    local costItem = ItemDefCsv:get(mod.cost_item_id)
    local canAfford = false
    if mod.cost_item_id == 10000 then
      canAfford = mod.cost_item_num <= AccountManager:getAccountData():getMiniBean()
    elseif mod.cost_item_id == 10002 then
      canAfford = mod.cost_item_num <= AccountManager:getAccountData():getMiniCoin()
    else
      return
    end
    if canAfford then
      buyingMaterialMod = mod
      local text = GetS(3801, costItem.Name, mod.cost_item_num, mod.name)
      StoreMsgBox(5, text, GetS(3802), -4, mod.cost_item_num, mod.cost_item_num, mod.cost_item_id)
      getglobal("StoreMsgboxFrame"):SetClientString("\231\161\174\232\174\164\232\167\163\233\148\129\230\157\144\232\180\168\229\140\133")
    else
      buyingMaterialMod = nil
      if mod.cost_item_id == 10000 then
        ShowGameTips(GetS(4775), 3)
        getglobal("BeanConvertFrame"):Show()
      elseif mod.cost_item_id == 10002 then
        local lackNum = mod.cost_item_num - AccountManager:getAccountData():getMiniCoin()
        local cost, buyNum = GetPayRealCost(lackNum)
        local text = GetS(453, cost, buyNum)
        StoreMsgBox(6, text, GetS(456), -3, lackNum, mod.cost_item_num, nil, NotEnoughMiniCoinCharge, cost)
      end
    end
  end
end

function ConfirmBuyMaterialMod()
  Log("ConfirmBuyMaterialMod " .. buyingMaterialMod.uuid)
  ReqUnlockMaterialMod(buyingMaterialMod)
end

function MiniworksModTemplate_OnClick()
  local index = this:GetClientID()
  local mod = mapservice.materialmods[index]
  SetMaterialInfoFrame(mod)
  standReportEvent("3", "MINI_WORKSHOP_TEXTURE_1", "TextureCard", "click", {
    slot = tostring(index)
  })
end

function MiniworksMod_OnClick(index)
  local mod = mapservice.materialmods[index]
  SetMaterialInfoFrame(mod)
end

function UpdateSingleArchive(archui, map, options)
  if options == nil then
    options = {hideRankTag = false}
  end
  local archname = archui:GetName()
  if map then
    local mapname = map.name or ""
    if getglobal("SearchArchiveBox"):IsShown() then
      local input = getglobal("MiniWorksFrameSearch1InputEdit"):GetText()
      local text = JoinHighlightString(mapname, input)
      getglobal(archname .. "Name"):SetText(ReplaceFilterString(text))
    else
      getglobal(archname .. "Name"):SetText(ReplaceFilterString(mapname))
    end
    GetMapThumbnail(map, archname .. "Pic")
    local author_name = map.author_name or ""
    local author_uin = map.author_uin or ""
    G_VipNamePreFixEntrency(getglobal(archname .. "AuthorName"), author_uin, ReplaceFilterString(author_name), {
      r = 101,
      g = 116,
      b = 118
    })
    local download_num = map.download_count or 0
    if lang_show_as_K() and 1000 < download_num then
      getglobal(archname .. "Down"):SetText(string.format("%0.1f", download_num / 1000) .. "K")
    elseif 10000 < download_num then
      getglobal(archname .. "Down"):SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
    else
      getglobal(archname .. "Down"):SetText(tostring(download_num))
    end
    local play_cc_ui = getglobal(archname .. "NowPlayer")
    local play_cc_ui_icon = getglobal(archname .. "NowPlayerIcon")
    if nil ~= play_cc_ui then
      play_cc_ui:Hide()
      play_cc_ui_icon:Hide()
    end
    GetInst("MapKindMgr"):ShowKind(map.label, 1, 1, map.worldtype, getglobal(archname .. "LabelName"), getglobal(archname .. "LabelIcon"), nil)
    local display_rank = map.display_rank or 0
    local TagName = getglobal(archname .. "TagName")
    local TagBkg = getglobal(archname .. "TagBkg")
    if display_rank == 0 or options.hideRankTag then
      TagBkg:Hide()
      TagName:Hide()
    elseif display_rank == 1 then
      TagBkg:Show()
      TagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      TagBkg:SetTexUV("label_map_hot")
      TagName:Show()
      TagName:SetText(GetS(3842))
      TagName:SetTextColor(55, 54, 49)
    elseif display_rank == 2 then
      TagBkg:Show()
      TagBkg:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      TagBkg:SetTexUV("label_map_selection")
      TagName:Show()
      TagName:SetText(GetS(3843))
      TagName:SetTextColor(55, 54, 50)
    elseif display_rank == 3 then
      TagBkg:Hide()
      TagName:Hide()
    end
    if map.open_code == 1 then
      getglobal(archname .. "HaveCodePic"):Show()
    else
      getglobal(archname .. "HaveCodePic"):Hide()
    end
    if map.have_mod == 1 and not getglobal(archname .. "HaveCodePic"):IsShown() then
      getglobal(archname .. "HaveModPic"):Show()
    else
      getglobal(archname .. "HaveModPic"):Hide()
    end
    local isShowActivity = false
    if 0 < map.activityId and type(mapservice.allActivity) == "table" then
      for i = 1, #mapservice.allActivity do
        if map.activityId == mapservice.allActivity[i].id then
          isShowActivity = true
        end
      end
    end
    if isShowActivity then
      getglobal(archname .. "ActivityLabelBkg"):Show()
      getglobal(archname .. "ActivityLabelName"):Show()
    else
      getglobal(archname .. "ActivityLabelBkg"):Hide()
      getglobal(archname .. "ActivityLabelName"):Hide()
    end
    SetArchiveGradeUI(getglobal(archname .. "Grade"), map.star or 3)
    UpdateSingleArchiveDownloadState(archui, map)
  else
    getglobal(archname .. "Pic"):SetTexture("")
  end
end

function UpdateSingleConnoisseurArchive(archui, map, showConnoisseurInfo)
  local archuiName = archui:GetName()
  if map then
    GetMapThumbnail(map, archuiName .. "Pic")
    local gameLabel = tonumber(map.label) or 0
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(map.worldtype or 0)
    end
    SetRoomTag(nil, getglobal(archuiName .. "LabelName"), gameLabel)
    local mapname = map.name or ""
    getglobal(archuiName .. "Name"):SetText(ReplaceFilterString(mapname))
    local display_rank = map.display_rank or 0
    print("kekeke display_rank", display_rank)
    if display_rank == 0 then
      getglobal(archuiName .. "TagBkg"):Hide()
      getglobal(archuiName .. "TagName"):Hide()
    elseif display_rank == 1 then
      getglobal(archuiName .. "TagBkg"):Show()
      getglobal(archuiName .. "TagBkg"):SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      getglobal(archuiName .. "TagBkg"):SetTexUV("label_map_hot")
      getglobal(archuiName .. "TagName"):Show()
      getglobal(archuiName .. "TagName"):SetText(GetS(3842))
    elseif display_rank == 2 then
      getglobal(archuiName .. "TagBkg"):Show()
      getglobal(archuiName .. "TagBkg"):SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      getglobal(archuiName .. "TagBkg"):SetTexUV("label_map_selection")
      getglobal(archuiName .. "TagName"):Show()
      getglobal(archuiName .. "TagName"):SetText(GetS(3843))
    elseif display_rank == 3 then
      getglobal(archuiName .. "TagBkg"):Show()
      getglobal(archuiName .. "TagBkg"):SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      getglobal(archuiName .. "TagBkg"):SetTexUV("label_map_hot")
      getglobal(archuiName .. "TagName"):Show()
      getglobal(archuiName .. "TagName"):SetText(GetS(191))
    end
    getglobal(archuiName .. "ConnoisseurInfo"):SetClientString("")
    if map.push_comments and type(map.push_comments) == "table" and next(map.push_comments) ~= nil and map.push_comments[1] then
      getglobal(archuiName .. "Desc"):SetText(unescape(map.push_comments[1].msg))
      if showConnoisseurInfo then
        SetHeadInfo(archuiName .. "ConnoisseurInfoHead", archuiName .. "ConnoisseurInfoHeadFrame", tonumber(map.push_comments[1].uin))
        getglobal(archuiName .. "ConnoisseurInfoName"):SetText(GetS(1308, ReplaceFilterString(unescape(map.push_comments[1].nickname))))
        getglobal(archuiName .. "ConnoisseurInfoHead"):Show()
        getglobal(archuiName .. "ConnoisseurInfo"):SetClientString(tostring(map.push_comments[1].uin))
      end
    else
      getglobal(archuiName .. "Desc"):SetText("")
      if showConnoisseurInfo then
        getglobal(archuiName .. "ConnoisseurInfoName"):SetText("")
        getglobal(archuiName .. "ConnoisseurInfoHead"):SetTexture("")
        getglobal(archuiName .. "ConnoisseurInfoHead"):Hide()
      end
    end
  else
    getglobal(archuiName .. "Pic"):SetTexture("")
  end
end

function UpdateSingleMod(ui, mod, options)
  options = options or {}
  local uiname = ui:GetName()
  if mod then
    getglobal(uiname .. "Name"):SetText(mod.name or "")
    getglobal(uiname .. "Pic"):SetTexture(mapservice.thumbnailDefaultTexture)
    if mod.thumb_url and #mod.thumb_url > 0 then
      local cachePath = mapservice.downloadThumbnailRoot .. GetCacheFileNameFromUrl(mod.thumb_url)
      DownloadThumbnail({
        mod.thumb_url
      }, cachePath, uiname .. "Pic")
    end
    G_VipNamePreFixEntrency(getglobal(uiname .. "AuthorName"), mod.author_uin, mod.author_name, {
      r = 101,
      g = 116,
      b = 118
    })
    getglobal(uiname .. "Desc"):SetText(mod.desc or "")
    local download_num = mod.download_count or 0
    if lang_show_as_K() and 1000 < download_num then
      getglobal(uiname .. "Down"):SetText(string.format("%0.1f", download_num / 1000) .. "K")
    elseif 10000 < download_num then
      getglobal(uiname .. "Down"):SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
    else
      getglobal(uiname .. "Down"):SetText(tostring(download_num))
    end
    UpdateSingleModFuncBtn(getglobal(uiname .. "FuncBtn"), mod)
  else
    getglobal(uiname .. "Pic"):SetTexture("")
  end
end

function UpdateSingleModFuncBtn(funcBtn, mod)
  local getglobal = getglobal
  if mapservice.unlockedModsPulled then
    local funcBtnName = funcBtn:GetName()
    local TxtUse = getglobal(funcBtnName .. "TxtUse")
    local CostIcon = getglobal(funcBtnName .. "CostIcon")
    local CostNum = getglobal(funcBtnName .. "CostNum")
    funcBtn:Show()
    local hasunlocked = mapservice.unlockedModUuids[mod.uuid] == true
    if hasunlocked then
      TxtUse:Show()
      TxtUse:SetText(GetS(4772))
      CostIcon:Hide()
      CostNum:Hide()
      local modSize = ModMgr:isModExisted(mod.uuid) or 0
      Log("UpdateSingleModFuncBtn, modSize = " .. modSize)
      if funcBtnName == "MaterialInfoFrameIntroduceUnlockBtn" then
        getglobal(funcBtnName .. "TxtUnlock"):Hide()
      elseif -1 == modSize then
        getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg15")
        getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg15")
      else
        getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg9")
        getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg9")
      end
      local modSize = ModMgr:isModExisted(mod.uuid) or 0
      Log("UpdateSingleModFuncBtn, modSize = " .. modSize)
      if -1 == modSize then
        Log("UpdateSingleModFuncBtn: uuid = " .. mod.uuid .. ", Existed!!!")
        getglobal(funcBtnName .. "DownIcon"):Hide()
        getglobal(funcBtnName .. "DownSize"):Hide()
      else
        Log("UpdateSingleModFuncBtn: uuid = " .. mod.uuid .. ", Not Existed!!!")
        modSize = modSize / 1024 / 1024
        local modSize = string.format("%.1f", modSize)
        TxtUse:Hide()
        getglobal(funcBtnName .. "DownIcon"):Show()
        getglobal(funcBtnName .. "DownSize"):Hide()
      end
    else
      TxtUse:SetText(GetS(4771))
      TxtUse:SetTextColor(55, 54, 51)
      CostIcon:Show()
      CostNum:Show()
      if funcBtnName == "MaterialInfoFrameIntroduceUnlockBtn" then
        TxtUse:Hide()
        getglobal(funcBtnName .. "TxtUnlock"):Show()
        SetItemIcon(getglobal(funcBtnName .. "CostIcon"), mod.cost_item_id)
        getglobal(funcBtnName .. "CostNum"):SetText(tostring(mod.cost_item_num))
      else
        TxtUse:Show()
        if 0 < mod.cost_item_num and 0 <= mod.cost_item_id then
          if mod.cost_item_id ~= 10002 then
            if mod.cost_item_id == 10000 then
              getglobal(funcBtnName .. "CostIcon"):SetTexUV("icon_bean")
            else
              SetItemIcon(getglobal(funcBtnName .. "CostIcon"), mod.cost_item_id)
            end
          end
          getglobal(funcBtnName .. "CostNum"):SetText(tostring(mod.cost_item_num))
        else
          getglobal(funcBtnName .. "CostIcon"):Hide()
          getglobal(funcBtnName .. "CostNum"):Hide()
        end
        getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg9")
        getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg9")
      end
      getglobal(funcBtnName .. "DownIcon"):Hide()
      getglobal(funcBtnName .. "DownSize"):Hide()
    end
  else
    funcBtn:Hide()
  end
end

function UpdateSingleArchiveDownloadState(archui, map)
  local funcBtnUi = getglobal(archui:GetName() .. "FuncBtn")
  UpdateFuncBtnDownloadState(funcBtnUi, map)
end

function UpdateFuncBtnDownloadState(funcBtnUi, map, frameName, isDownloaded)
  local funcBtnName = funcBtnUi:GetName()
  local isBigBtn = false
  if string.find(funcBtnName, "ArchiveInfoFrameExBodyRightFuncBtn") or string.find(funcBtnName, "MapRoomBodyRightDownloadBtn") then
    isBigBtn = true
  end
  Log("UpdateFuncBtnDownloadState " .. funcBtnName)
  local state = GetMapDownloadBtnState(map)
  getglobal(funcBtnName .. "ProgressTex"):SetWidth(90 * (state.progress / 100))
  if not isBigBtn then
    getglobal(funcBtnName .. "ProgressTex"):SetWidth(90 * (state.progress / 100))
  else
    getglobal(funcBtnName .. "ProgressTex"):SetWidth(180 * (state.progress / 100))
  end
  local size = map.size or 0
  Log("UpdateFuncBtnDownloadState size:" .. size)
  getglobal(funcBtnName .. "Size"):SetText(string.format("%0.2f", size / 1048576) .. "M")
  if not isBigBtn then
    if 100 > size / 1048576 then
      getglobal(funcBtnName .. "Size"):SetFontSize(18)
    else
      getglobal(funcBtnName .. "Size"):SetFontSize(17)
    end
  end
  local PicDown = getglobal(funcBtnName .. "PicDown")
  if state.buttontype == DOWNBTN_DOWNLOAD then
    if nil ~= PicDown then
      PicDown:Show()
      PicDown:SetTexUV("icon_download_black")
    end
    getglobal(funcBtnName .. "Name1"):Show()
    getglobal(funcBtnName .. "Name1"):SetSize(1, 1)
    getglobal(funcBtnName .. "Name1"):SetTextColor(55, 54, 51)
    getglobal(funcBtnName .. "Name2"):Hide()
    getglobal(funcBtnName .. "Name3"):Hide()
    getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg9")
    getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg9")
    if isBigBtn then
      getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg3")
      getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg3")
    end
    getglobal(funcBtnName .. "ProgressBarBkg"):Hide()
    getglobal(funcBtnName .. "ProgressTex"):Hide()
    getglobal(funcBtnName .. "Size"):Show()
  elseif state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
    if nil ~= PicDown then
      PicDown:Show()
      PicDown:SetTexUV("icon_download_black")
      if isBigBtn then
        PicDown:Hide()
      end
    end
    getglobal(funcBtnName .. "Name1"):Show()
    getglobal(funcBtnName .. "Name1"):SetTextColor(55, 54, 51)
    getglobal(funcBtnName .. "Name1"):SetSize(1, 1)
    getglobal(funcBtnName .. "Name2"):Hide()
    getglobal(funcBtnName .. "Name3"):Hide()
    getglobal(funcBtnName .. "ProgressBarBkg"):Show()
    getglobal(funcBtnName .. "ProgressTex"):Show()
    getglobal(funcBtnName .. "Size"):Show()
    if isBigBtn then
      getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg2")
      getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg2")
      getglobal(funcBtnName .. "Name1"):SetText(GetS(434))
      getglobal(funcBtnName .. "Name1"):SetSize(200, 23)
      getglobal(funcBtnName .. "Size"):Hide()
    else
      getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg9")
      getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg9")
    end
  elseif state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
    if nil ~= PicDown then
      PicDown:Hide()
    end
    getglobal(funcBtnName .. "Name1"):Hide()
    getglobal(funcBtnName .. "Name2"):Hide()
    getglobal(funcBtnName .. "Name3"):Show()
    getglobal(funcBtnName .. "Name3"):SetTextColor(55, 51, 51)
    getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg21")
    getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg21")
    if isBigBtn then
      getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg3_1")
      getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg3_1")
    end
    getglobal(funcBtnName .. "ProgressBarBkg"):Show()
    getglobal(funcBtnName .. "ProgressTex"):Show()
    getglobal(funcBtnName .. "Size"):Hide()
  elseif state.buttontype == DOWNBTN_ENTERWORLD then
    if nil ~= PicDown then
      PicDown:Hide()
    end
    getglobal(funcBtnName .. "Name1"):Hide()
    getglobal(funcBtnName .. "Name2"):Show()
    getglobal(funcBtnName .. "Name3"):Hide()
    getglobal(funcBtnName .. "Name2"):SetTextColor(51, 55, 55)
    getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg15")
    getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg15")
    if isBigBtn then
      getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg2")
      getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg2")
    end
    getglobal(funcBtnName .. "ProgressBarBkg"):Hide()
    getglobal(funcBtnName .. "ProgressTex"):Hide()
    getglobal(funcBtnName .. "Size"):Hide()
    if frameName and frameName == "ArchiveInfoFrameEx" then
      local isBanReport = GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx").model:GetIsBanReport()
      if not isBanReport then
        ArchiveInfoFrameExFrame_StandReportSingleEvent("MINI_MAP_DETAIL_1", "SinglePlayer", "view", {cid = cid})
      end
    end
  end
  return state.buttontype
end

function UpdateFilterName(curlabel)
  local mapKinds = GetInst("MapKindMgr"):GetMapKinds(1, 1)
  if curlabel == 1 then
    local t_ChosenOrdelId = {
      3852,
      3863,
      3846,
      3847
    }
    getglobal("MiniWorksFrameChosenFilterType"):SetText(GetS(mapKinds[Chosen_CurLabel].nameId))
    getglobal("MiniWorksFrameChosenFilter2Type"):SetText(GetS(t_ChosenOrdelId[Chosen_CurOrder]))
  elseif curlabel == 2 then
    local t_ReviewOrdelId = {
      3852,
      4040,
      3847
    }
    getglobal("MiniWorksFrameReviewFilterType"):SetText(GetS(mapKinds[Review_CurLabel].nameId))
    getglobal("MiniWorksFrameReviewFilter2Type"):SetText(GetS(t_ReviewOrdelId[Review_CurOrder]))
  elseif curlabel == 3 then
    local t_PlayerOrdelId = {3852}
    getglobal("MiniWorksFramePlayerFilterType"):SetText(GetS(mapKinds[Player_CurLabel].nameId))
    getglobal("MiniWorksFramePlayerFilter2Type"):SetText(GetS(t_PlayerOrdelId[Player_CurOrder]))
  elseif curlabel == 5 then
    local t_CollectOrdelId = {3852}
    getglobal("MiniWorksFrameCollectFilterType"):SetText(GetS(mapKinds[Collect_CurLabel].nameId))
    getglobal("MiniWorksFrameCollectFilter2Type"):SetText(GetS(t_CollectOrdelId[Collect_CurOrder]))
  elseif curlabel == 6 then
    local t_ConnoisseurOrdelId = {3852}
    getglobal("MiniWorksFrameConnoisseurFilterType"):SetText(GetS(mapKinds[Connoisseur_CurLabel].nameId))
    getglobal("MiniWorksFrameConnoisseurFilter2Type"):SetText(GetS(t_ConnoisseurOrdelId[Connoisseur_CurOrder]))
  end
end

function WorksFilterStatistics(curlabel, gamelabel, order)
  local t_LabelName = {
    "\231\187\188\229\144\136",
    "\231\148\159\229\173\152",
    "\229\136\155\233\128\160",
    "\229\175\185\230\136\152",
    "\231\148\181\232\183\175",
    "\232\167\163\229\175\134",
    "\232\183\145\233\133\183",
    "\229\133\182\228\187\150"
  }
  local t_PlayerOrderName = {"\233\154\143\230\156\186"}
  local t_ChosenOrderName = {
    "\230\156\128\230\150\176",
    "\228\184\139\232\189\189\230\172\161\230\149\176",
    "\230\156\172\229\145\168\231\131\173\233\151\168",
    "\232\175\132\229\136\134"
  }
  local t_ReviewOrderName = {
    "\230\156\128\230\150\176",
    "\228\184\139\232\189\189\230\172\161\230\149\176",
    "\230\156\172\229\145\168\231\131\173\233\151\168",
    "\232\175\132\229\136\134"
  }
  local t_CollectOrderName = {"\233\187\152\232\174\164"}
  local orderName, eventName
  if curlabel == 1 then
    orderName = t_ChosenOrderName[order]
    eventName = "WorksChosenFilter"
  elseif curlabel == 2 then
    orderName = t_ReviewOrderName[order]
    eventName = "WorksReviewFilter"
  elseif curlabel == 3 then
    orderName = t_PlayerOrderName[order]
    eventName = "WorksPlayerFilter"
  elseif curlabel == 5 then
    orderName = t_CollectOrderName[order]
    eventName = "WorksCollectFilter"
  elseif curlabel == 6 then
    orderName = t_CollectOrderName[order]
    eventName = "WorksConnoisseurFilter"
  else
    return
  end
  StatisticsTools:gameEvent(eventName, "\231\177\187\229\136\171", t_LabelName[gamelabel], "\230\142\146\232\161\140", orderName)
end

function SetMiniWorksBoxsDealMsg(isDeal)
  getglobal("MiniWorksMapTemplateListView"):setDealMsg(isDeal)
  getglobal("MiniWorksMainListFrame"):setDealMsg(isDeal)
  getglobal("ConnoisseurArchiveBox"):setDealMsg(isDeal)
  getglobal("ChosenArchiveBox"):setDealMsg(isDeal)
  getglobal("ReviewArchiveBox"):setDealMsg(isDeal)
  getglobal("PlayerArchiveBox"):setDealMsg(isDeal)
  getglobal("ThemeListBox"):setDealMsg(isDeal)
  getglobal("ThemeArchiveBox"):setDealMsg(isDeal)
  getglobal("CollectArchiveBox"):setDealMsg(isDeal)
  getglobal("SearchArchiveBox"):setDealMsg(isDeal)
  getglobal("Materials"):setDealMsg(isDeal)
  getglobal("SubscribePageBox"):setDealMsg(isDeal)
end

function MiniWorksHelpFrame_OnLoad()
  getglobal("WorksHelpBoxContent"):SetText(GetS(3833), 61, 69, 70)
  getglobal("MiniWorksHelpFrameTitleName"):SetText(GetS(3832))
end

function MiniWorksHelpFrame_OnShow()
  SetMiniWorksBoxsDealMsg(false)
  local lines = getglobal("WorksHelpBoxContent"):GetTextLines()
  if lines <= 14 then
    getglobal("WorksHelpBoxPlane"):SetSize(890, 370)
    getglobal("WorksHelpBoxContent"):SetSize(890, 370)
  else
    getglobal("WorksHelpBoxPlane"):SetSize(890, 370 + (lines - 14) * 30)
    getglobal("WorksHelpBoxContent"):SetSize(890, 370 + (lines - 14) * 30)
  end
end

function MiniWorksHelpFrameClose_OnClick()
  getglobal("MiniWorksHelpFrame"):Hide()
  SetMiniWorksBoxsDealMsg(true)
end

function SetMaterialInfoFrame(mod)
  MaterialInfoFrame_mod = mod
  getglobal("MaterialInfoFrameIntroduceName"):SetText(mod.name or "")
  G_VipNamePreFixEntrency(getglobal("MaterialInfoFrameIntroduceAuthor"), mod.author_uin, mod.author_name, {
    r = 101,
    g = 116,
    b = 118
  })
  getglobal("MaterialInfoFrameIntroduceThumb"):SetTexture(mapservice.thumbnailDefaultTexture)
  if mod.thumb_url and #mod.thumb_url > 0 then
    local cachePath = mapservice.downloadThumbnailRoot .. GetCacheFileNameFromUrl(mod.thumb_url)
    DownloadThumbnail({
      mod.thumb_url
    }, cachePath, "MaterialInfoFrameIntroduceThumb")
  end
  getglobal("MaterialInfoFrameIntroduceDesc"):SetText(mod.desc or "")
  UpdateSingleModFuncBtn(getglobal("MaterialInfoFrameIntroduceUnlockBtn"), mod)
  if not getglobal("MaterialInfoFrame"):IsShown() then
    getglobal("MaterialInfoFrame"):Show()
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
      getglobal("MaterialInfoFrame"):SetFrameLevel(2400)
      getglobal("MaterialInfoFrameMask"):SetFrameLevel(2399)
    end
    SetMiniWorksBoxsDealMsg(false)
  end
end

function MaterialInfoFrameUnlockBtn_OnClick()
  local mod = MaterialInfoFrame_mod
  local userdata = {
    _mod = mod,
    _btnUI = this:GetName()
  }
  ReqGetMaterialModUnlocked(mod.uuid, function(hasunlocked, userdata)
    local mod = userdata._mod
    local btnUI = userdata._btnUI
    Log("material mod " .. mod.uuid .. "  hasunlocked=" .. tostring(hasunlocked))
    if hasunlocked then
      getglobal("MaterialInfoFrame"):Hide()
      Miniworks_DownLoadMeteralPack(mod, btnUI)
    else
      AskBuyMaterialMod(mod)
    end
  end, userdata)
end

function MaterialInfoFrame_OnShow()
  getglobal("MaterialInfoFrameMask"):Show()
end

function MaterialInfoFrame_OnHide()
  getglobal("MaterialInfoFrameMask"):Hide()
  SetMiniWorksBoxsDealMsg(true)
  local materialLibCtrl = GetInst("UIManager"):GetCtrl("MaterialLib")
  local MaterialLibMaterialCtrl = GetInst("UIManager"):GetCtrl("MaterialLibMaterial")
  if materialLibCtrl and IsUIFrameShown("MaterialLib") and MaterialLibMaterialCtrl and IsUIFrameShown("MaterialLibMaterial") then
    MaterialLibMaterialCtrl:SetSlidingDealMsg(true)
  end
end

function MaterialInfoFrameCloseBtn_OnClick()
  getglobal("MaterialInfoFrame"):Hide()
end

function MaterialInfoFrameMask_OnClick()
  MaterialInfoFrameCloseBtn_OnClick()
end

local WaitDowmMapTime = 0

function SetWaitDownMapFrame(map, options, waitTime)
  mapservice.wait_down.map = map
  mapservice.wait_down.options = options
  WaitDowmMapTime = math.random(math.ceil(waitTime / 2), waitTime)
  if WaitDowmMapTime < 2 then
    WaitDowmMapTime = 2
  end
  getglobal("WaitDownMapFrameText"):SetText(GetS(4902, WaitDowmMapTime))
  getglobal("WaitDownMapFrame"):Show()
end

function WaitDownMapFrameNoWaitBtn_OnClick()
  ClearWaitDownMapInfo()
  getglobal("WaitDownMapFrame"):Hide()
end

function WaitDownMapFrame_OnUpdate()
  WaitDowmMapTime = WaitDowmMapTime - arg1
  if WaitDowmMapTime <= 0 then
    if mapservice.wait_down.map and mapservice.wait_down.options then
      ReqDownloadNewMap(mapservice.wait_down.map, mapservice.wait_down.options)
      ClearWaitDownMapInfo()
      getglobal("WaitDownMapFrame"):Hide()
    end
  else
    getglobal("WaitDownMapFrameText"):SetText(GetS(4902, math.ceil(WaitDowmMapTime)))
  end
end

function ClearWaitDownMapInfo()
  mapservice.wait_down = {}
  WaitDowmMapTime = 0
end

function MiniWorksFrameMain_OnOptimalConnoisseurMapsPulled()
  Log("MiniWorksFrameMain_OnOptimalConnoisseurMapsPulled:")
  UpdateOptimalConnoisseurMaps()
  getglobal("MainArchiveBoxOptimalConnoisseurMapsHeaderText"):SetText(mapservice.mainOptimalTitle)
  MiniworksMain_SetHorizonLineSize("MainArchiveBoxOptimalConnoisseurMapsHeaderText")
end

function UpdateOptimalConnoisseurMaps()
  Log("UpdateConnoisseurMaps:")
  UpdateSectionMaps("MainArchiveBoxOptimalConnoisseurMaps", mapservice.mainOptimalMaps)
  UpdateMainLayout()
end

function MainArchiveBoxSectionOptimalConnoisseurMapsRefresh_OnClick()
  if CanRefreshWorksByServer() then
    ReqMainOptimalConnoisseurMaps()
  else
    MiniWorksFrameMain_OnOptimalConnoisseurMapsPulled()
  end
end

function UpdateFeaturedGameplayMaps()
  UpdateSectionMaps("MainArchiveBoxFeaturedGameplay", mapservice.mainFeaturedGameplayMaps)
  UpdateMainLayout()
end

function MiniWorksFrameMain_OnFeaturedGameplayMapsPulled()
  UpdateFeaturedGameplayMaps()
  getglobal("MainArchiveBoxFeaturedGameplayHeaderText"):SetText(mapservice.mainFeaturedGameplayTitle)
end

function MainArchiveBoxSectionFeaturedGameplayMapsRefresh_OnClick()
  if CanRefreshWorksByServer() then
    ReqMainFeaturedGameplayMaps()
  else
    MiniWorksFrameMain_OnFeaturedGameplayMapsPulled()
  end
end

function WorksSelectAuthorTemplateFuncBtn_OnClick()
  local target_uin = this:GetClientUserData(0)
  if target_uin == nil then
    return
  end
  for i = 1, 60 do
    getglobal("SearchAuthor" .. i):Hide()
  end
  ShowLoadLoopFrame(true, "file:miniworks -- func:WorksSelectAuthorTemplateFuncBtn_OnClick")
  mapservice.searchingUin = target_uin
  mapservice.searchedMaps = {}
  mapservice.searchResultsPulledHttp = false
  if g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[target_uin] and g_HttpMergeData.search_user_maps[target_uin].data then
    if type(g_HttpMergeData.search_user_maps[target_uin].data) == "string" then
      g_HttpMergeData.search_user_maps[target_uin].data = safe_string2table(g_HttpMergeData.search_user_maps[target_uin].data)
    end
    RespSearchMapsByUin(g_HttpMergeData.search_user_maps[target_uin].data, {_uin = target_uin}, true)
  else
    local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. target_uin
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespSearchMapsByUin, {_uin = target_uin}, nil, true)
  end
  local url = mapservice.getserver() .. "/miniw/profile/?act=getProfileBatch2&op_uin_list=" .. target_uin
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, RespSearchMapsByUinInfo, nil, nil, true)
  clearAllWorkSearchUI()
  getglobal("SearchArchiveBoxRoleInfo"):Show()
  for i = 1, Search_Archive_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("SearchArchive" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetPoint("topright", "SearchArchiveBoxPlane", "top", -3, (i - 1) * SingleArchiveHeight + 130)
      else
        archive:SetPoint("topleft", "SearchArchiveBoxPlane", "top", 3, (i - 1) * SingleArchiveHeight + 130)
      end
    end
  end
  getglobal("SearchArchiveBox"):setCurOffsetY(0)
  statisticsGameEventNew(41110, "more", AccountManager:getUin(), target_uin)
  if CanFollowPlayer(target_uin) then
    getglobal("SearchArchiveBoxRoleInfoFocus"):Enable()
    getglobal("SearchArchiveBoxRoleInfoFocusIcon"):SetTexUV("icon_like_n.png")
  else
    getglobal("SearchArchiveBoxRoleInfoFocus"):Disable()
    getglobal("SearchArchiveBoxRoleInfoFocusIcon"):SetTexUV("icon_like_h.png")
  end
end

function WorksSelectAuthorTemplateWorkSpaceBtn_OnClick()
  local target_uin = this:GetClientUserData(0)
  if target_uin == nil or target_uin <= 0 then
    ShowGameTips("\230\156\170\232\142\183\229\143\150\229\183\165\228\189\156\229\174\164id")
    return
  end
end

function RespSearchMapsByUinInfo(ret)
  if ret[1].profile and ret[1].profile.RoleInfo then
    HeadCtrl:SetPlayerHeadByUin("SearchArchiveBoxRoleInfoHeadIcon", ret[1].uin, ret[1].profile.RoleInfo.head_id, nil, ret[1].profile.RoleInfo.HasAvatar)
    HeadFrameCtrl:SetPlayerheadFrameName("SearchArchiveBoxRoleInfoHeadIconBox", ret[1].profile.head_frame_id)
    getglobal("SearchArchiveBoxRoleInfoUin"):SetText(getShortUin(ret[1].uin))
    getglobal("SearchArchiveBoxRoleInfoName"):SetText(ReplaceFilterString(ret[1].profile.RoleInfo.NickName))
  end
end

function MiniWorksFrameSearch1SwitchBtn_OnClick()
  local typeName = getglobal("MiniWorksFrameSearch1SwitchBtnType")
  local switchBtn = getglobal("MiniWorksFrameSearch1Filter")
  local filter = getglobal("ArchiveFilterFrame")
  local default = getglobal("MiniWorksFrameSearch1InputEdit")
  if mapservice.searchType == 1 then
    mapservice.searchType = 2
    UpdateMiniWorksFrameSearch1()
  elseif if_open_word_search() then
    mapservice.searchType = 1
    UpdateMiniWorksFrameSearch1()
  end
  statisticsGameEventNew(41108, "change", AccountManager:getUin())
end

function UpdateMiniWorksFrameSearch1()
  local typeName = getglobal("MiniWorksFrameSearch1SwitchBtnType")
  local switchBtn = getglobal("MiniWorksFrameSearch1Filter")
  local filter = getglobal("ArchiveFilterFrame")
  local default = getglobal("MiniWorksFrameSearch1InputEdit")
  if mapservice.searchType == 1 then
    typeName:SetText(GetS(21818))
    switchBtn:Show()
    default:SetDefaultText(GetS(21820))
  elseif if_open_word_search() then
    typeName:SetText(GetS(21817))
    switchBtn:Hide()
    filter:Hide()
    default:SetDefaultText(GetS(21819))
  end
end

function SearchArchiveBoxRoleInfoBack_OnClick()
  local ret = mapservice.searchLastList
  if ret == nil then
    return
  end
  getglobal("SearchArchiveBoxRoleInfo"):Hide()
  local input = getglobal("MiniWorksFrameSearch1InputEdit"):GetText()
  for i = 1, 60 do
    local icon = getglobal("SearchAuthor" .. i .. "PicIcon")
    local workFram = getglobal("SearchAuthor" .. i)
    local uinFram = getglobal("SearchArchive" .. i)
    local name = getglobal("SearchAuthor" .. i .. "Name")
    local uin = getglobal("SearchAuthor" .. i .. "AuthorName")
    local btn = getglobal("SearchAuthor" .. i .. "FuncBtn")
    local funCount = getglobal("SearchAuthor" .. i .. "Down")
    local mapCount = getglobal("SearchAuthor" .. i .. "NowPlayer")
    uinFram:Hide()
    local num = #ret
    if i <= num then
      workFram:Show()
      if ret[i].profile.RoleInfo and ret[i].profile.RoleInfo.NickName then
        local text = JoinHighlightString(ret[i].profile.RoleInfo.NickName, input)
        name:SetText(ReplaceFilterString(text))
        HeadCtrl:SetPlayerHeadByUin("SearchArchiveBoxRoleInfoHeadIcon", ret[1].uin, ret[1].profile.RoleInfo.head_id, nil, ret[1].profile.RoleInfo.HasAvatar)
      end
      uin:SetText("(" .. getShortUin(ret[i].uin) .. ")")
      btn:SetClientUserData(0, ret[i].uin)
      funCount:SetText(ret[i].profile.fun_count)
      mapCount:SetText(ret[i].profile.map_count)
    else
      workFram:Hide()
    end
  end
end

function MiniWorksFrameSearch1DelBtn_OnClick()
  for i = 1, 60 do
    getglobal("SearchAuthor" .. i):Hide()
    getglobal("SearchArchive" .. i):Hide()
    getglobal("SearchArchiveBoxRoleInfo"):Hide()
  end
  for i = 1, 10 do
    getglobal("SearchHotWord" .. i):Hide()
    getglobal("SearchRecord" .. i):Hide()
  end
  getglobal("SearchArchiveBoxNull"):Hide()
  getglobal("SearchArchiveBoxNullTitle"):Hide()
  getglobal("MiniWorksFrameSearch1InputEdit"):SetText("")
  getglobal("SearchArchiveBoxHistoryRecord"):Show()
  getglobal("SearchArchiveBoxDelBtn"):Show()
  getglobal("SearchArchiveBoxLine"):Show()
  updateWorkSearchRecordView()
  if not if_open_word_search() then
    mapservice.searchType = 1
    MiniWorksFrameSearch1SwitchBtn_OnClick()
  end
end

function clearAllWorkSearchUI()
  for i = 1, 10 do
    getglobal("SearchHotWord" .. i):Hide()
    getglobal("SearchRecord" .. i):Hide()
  end
  for i = 1, Search_Archive_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("SearchArchive" .. (i - 1) * 2 + j)
      if j == 1 then
        archive:SetPoint("topright", "SearchArchiveBoxPlane", "top", -3, (i - 1) * SingleArchiveHeight)
      else
        archive:SetPoint("topleft", "SearchArchiveBoxPlane", "top", 3, (i - 1) * SingleArchiveHeight)
      end
    end
  end
  getglobal("SearchArchiveBoxHotRecommend"):Hide()
  getglobal("SearchArchiveBoxHistoryRecord"):Hide()
  getglobal("SearchArchiveBoxDelBtn"):Hide()
  getglobal("SearchArchiveBoxLine"):Hide()
  getglobal("SearchArchiveBoxLine1"):Hide()
  getglobal("SearchArchiveBoxNull"):Hide()
  getglobal("SearchArchiveBoxNullTitle"):Hide()
end

function updateWorkSearchHotView()
  local url = mapservice.getserver() .. "/miniw/map/?act=search_by_key&type=hot_words"
  url = UrlAddAuth(url)
  Log("Work Search Player " .. url)
  ns_http.func.rpc(url, RespSearchMapsByHot, nil, nil, true)
end

function RespSearchMapsByHot(ret)
  if ret and ret.ret == 0 and ret.data.msg and next(ret.data.msg) then
    local text = {}
    for i = 1, #ret.data.msg do
      table.insert(text, ret.data.msg[i])
    end
    local num = #mapservice.searchRecordMap
    local recordHight = 2
    local recordSum = 0
    if num <= 0 then
      recordHight = 0
      getglobal("SearchArchiveBoxHistoryRecord"):Hide()
      getglobal("SearchArchiveBoxLine"):Hide()
      getglobal("SearchArchiveBoxDelBtn"):Hide()
    else
      for i = 1, num do
        local recordBtn = getglobal("SearchRecord" .. i)
        local width = recordBtn:GetWidth()
        recordSum = recordSum + width
        if 950 < recordSum then
          recordSum = width
          recordHight = recordHight + 1
        end
      end
      getglobal("SearchArchiveBoxHistoryRecord"):Show()
      getglobal("SearchArchiveBoxLine"):Show()
      getglobal("SearchArchiveBoxDelBtn"):Show()
    end
    getglobal("SearchArchiveBoxHotRecommend"):SetPoint("topleft", "SearchArchiveBox", "topleft", 19, recordHight * 60 + 21)
    local sum = 0
    local heigh = recordHight + 1
    for i = 1, #text do
      local hotBtn = getglobal("SearchHotWord" .. i)
      local name = getglobal("SearchHotWord" .. i .. "Name")
      name:SetText(text[i])
      local len = getStringCharCount(name:GetText())
      hotBtn:SetSize(len * 22 + 20, 50)
      name:SetSize(len * 25, 25)
      local width = hotBtn:GetWidth()
      sum = sum + width
      if i == 1 then
        hotBtn:SetPoint("topleft", "SearchArchiveBox", "topleft", 32, heigh * 65)
        heigh = heigh + 1
      elseif 1 < i then
        hotBtn:SetPoint("left", "SearchHotWord" .. i - 1, "right", 10, 0)
      end
      if 950 < sum then
        sum = width
        hotBtn:SetPoint("topleft", "SearchArchiveBox", "topleft", 32, heigh * 65)
        heigh = heigh + 1
      end
      hotBtn:Show()
    end
  else
    for i = 1, 10 do
      getglobal("SearchHotWord" .. i):Hide()
    end
    getglobal("SearchArchiveBoxHotRecommend"):Hide()
    getglobal("SearchArchiveBoxLine1"):Hide()
  end
end

function updateWorkSearchRecordView()
  local num = #mapservice.searchRecordMap
  if num == 0 then
    getglobal("SearchArchiveBoxDelBtn"):Hide()
    return
  else
    getglobal("SearchArchiveBoxDelBtn"):Show()
  end
  local sum1 = 0
  local heigh1 = 1
  for i = 1, num do
    local recordBtn = getglobal("SearchRecord" .. i)
    local recordName = getglobal("SearchRecord" .. i .. "Name")
    recordName:SetText(mapservice.searchRecordMap[i][1])
    local len = getStringCharCount(recordName:GetText())
    recordBtn:SetSize(len * 22 + 20, 50)
    recordName:SetSize(len * 25, 25)
    local width = recordBtn:GetWidth()
    sum1 = sum1 + width
    if i == 1 then
      recordBtn:SetPoint("topleft", "SearchArchiveBox", "topleft", 32, heigh1 * 65)
      heigh1 = heigh1 + 1
    elseif 1 < i then
      recordBtn:SetPoint("left", "SearchRecord" .. i - 1, "right", 10, 0)
    end
    if 950 < sum1 then
      sum1 = width
      recordBtn:SetPoint("topleft", "SearchArchiveBox", "topleft", 32, heigh1 * 65)
      heigh1 = heigh1 + 1
    end
    recordBtn:Show()
  end
end

function WorkSelectHotWordTemplate_OnClick()
  local id = this:GetClientID()
  local input = getglobal("SearchHotWord" .. id .. "Name"):GetText()
  local url = mapservice.getserver() .. "/miniw/map/?act=search_by_key&type=map&key=" .. input
  url = UrlAddAuth(url)
  Log("Work Search Map " .. url)
  ns_http.func.rpc(url, RespSearchMapsByMap, nil, nil, true)
  getglobal("MiniWorksFrameSearch1InputEdit"):SetText(getglobal(this:GetName() .. "Name"):GetText())
  clearAllWorkSearchUI()
  mapservice.searchType = 2
end

function WorkSelectTemplate_OnClick()
  local id = this:GetClientID()
  local name = getglobal("MiniWorksFrameSearch1SwitchBtnType")
  if mapservice.searchRecordMap[id][1] and mapservice.searchRecordMap[id][3] == 1 then
    if mapservice.searchRecordMap[id][2] == 1 then
      mapservice.searchType = 1
      getglobal("MiniWorksFrameSearch1Filter"):Show()
      name:SetText(GetS(21818))
    elseif mapservice.searchRecordMap[id][2] == 2 then
      mapservice.searchType = 2
      getglobal("MiniWorksFrameSearch1Filter"):Hide()
      name:SetText(GetS(21817))
    end
    ReqSearchMapsByType(mapservice.searchRecordMap[id][1], true)
    statisticsGameEventNew(41112, "onClick")
  end
  getglobal("MiniWorksFrameSearch1InputEdit"):SetText(getglobal(this:GetName() .. "Name"):GetText())
  clearAllWorkSearchUI()
end

function SearchArchiveBoxDelBtn_OnClick()
  MessageBox(5, GetS(21822), function(btn)
    if btn == "left" then
      mapservice.searchRecordMap = {}
      MiniWorksFrameSearch1DelBtn_OnClick()
      statisticsGameEventNew(41108, "delete", AccountManager:getUin())
    end
  end)
end

function SearchArchiveBoxRoleInfoAttention_OnClick()
  if t_exhibition:CheckOtherProfileBlackStat() then
    ShowGameTips(string.format(GetS(10593), GetS(4738)))
    return
  end
  local uin = tonumber(getglobal("SearchArchiveBoxRoleInfoUin"):GetText())
  ReqFollowPlayer(uin, true)
  t_exhibition.self_data_dirty = true
  if CanFollowPlayer(uin) then
    getglobal("SearchArchiveBoxRoleInfoFocus"):Disable()
    getglobal("SearchArchiveBoxRoleInfoFocusIcon"):SetTexUV("icon_like_h.png")
  else
    getglobal("SearchArchiveBoxRoleInfoFocus"):Enable()
    getglobal("SearchArchiveBoxRoleInfoFocusIcon"):SetTexUV("icon_like_n.png")
  end
  statisticsGameEventNew(41110, "follow", AccountManager:getUin(), uin)
end

function SearchAuthorPic_OnClick()
  local target_uin = this:GetClientUserData(0)
  if not target_uin then
    return
  end
  SearchPlayerByUin(target_uin)
  statisticsGameEventNew(41110, "more", AccountManager:getUin(), target_uin)
end

function getStringCharCount(str)
  local lenInByte = #str
  local charCount = 0
  local i = 1
  while lenInByte >= i do
    local curByte = string.byte(str, i)
    local byteCount = 1
    if 0 < curByte and curByte <= 127 then
      byteCount = 2
    elseif 192 <= curByte and curByte < 223 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 239 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    end
    local char = string.sub(str, i, i + byteCount - 1)
    i = i + byteCount
    charCount = charCount + 1
  end
  return charCount
end

function MiniWorksFrameCollectClearAllCollectionBtn_OnClick()
  local function callback(flag, data)
    if flag == "left" then
      ReqClearAllCollectMaps()
    end
  end
  
  titles = "\231\161\174\232\174\164\232\166\129\230\184\133\231\169\186\230\130\168\230\148\182\232\151\143\231\154\132\229\133\168\233\131\168\229\156\176\229\155\190\228\185\136\239\188\159"
  MessageBox(5, titles, callback, nil)
end

function reSetExposureParam(planeH, planeOffset, boxH, offset)
  m_ExposureParam:Init()
  m_ExposureParam:SetParam(planeH, planeOffset, boxH, offset)
end

function standReportWorksComp()
  local tb = {
    MINI_WORKSHOP_TOP_1 = {
      "-",
      "Close",
      "Help"
    },
    MINI_WORKSHOP_CONTAINER_1 = {
      "-",
      "HomeContent",
      "MapContent",
      "MaterialContent",
      "SpecialContent",
      "CollectionContent",
      "SearchContent",
      "ResourceContent"
    },
    MINI_WORKSHOP_BANNER_1 = {
      "-",
      "LeftPage",
      "RightPage"
    }
  }
  for key, val in pairs(tb) do
    for _, comp in ipairs(val) do
      standReportEvent("3", key, comp, "view")
    end
  end
end

function MiniWorksCommendDetailListScroll(arg1, arg2, arg3, arg4)
  Log("MainArchiveBox_Scroll:")
  local planeH = arg3
  local planeOffset = arg2
  local boxH = arg1
  local offset = 0 - arg4
  m_ExposureParam:Init()
  m_ExposureParam:SetParam(planeH, planeOffset, boxH, offset)
end

function GetCurLabel()
  return CurLabel
end

function GetCurTopicObj()
  return CurTopicObj
end

function NewMiniWorkMainLoadErrFrame_OnClick()
  getglobal("NewMiniWorkMainLoadErrorFrame"):Hide()
  ShowMiniWorksMain(true)
end

function MiniWorksSwitchAccountHandel()
  local mCtrl = GetInst("MiniUIManager"):GetCtrl("NewMiniWorksMain")
  if mCtrl then
    mCtrl.isClose = true
  end
  GetInst("MiniUIManager"):CloseUI("NewMiniWorksMainAutoGen")
  GetInst("MiniUIManager"):CloseUI("WorksManageAutoGen")
end

function GetMiniWorks_CurrentSwitchBtn()
  return MiniWorks_CurrentSwitchBtn
end

function SetMiniWorks_CurrentSwitchBtn(value)
  MiniWorks_CurrentSwitchBtn = value
end

function SetCurLabel(value)
  CurLabel = value
end

function SetCurTopicObj(value)
  CurTopicObj = value
end

function StartCreatingBtn_OnClick()
  getOfficialRankTemplateList()
  standReportEvent("3", "MINI_WORKSHOP_CONTAINER_1", "CreateButton", "click")
end

function WorksManageBtn_OnClick()
  if GetInst("MiniUIManager"):IsShown("WorksManageAutoGen") then
    return
  end
  local normal = getglobal("MiniWorksFrameLabel" .. CurLabel .. "Normal")
  local checked = getglobal("MiniWorksFrameLabel" .. CurLabel .. "Checked")
  local name = getglobal("MiniWorksFrameLabel" .. CurLabel .. "Name")
  if normal then
    normal:Show()
    checked:Hide()
    name:SetTextColor(158, 225, 231)
  end
  CurLabel = -1
  ShowCurWorksFrame(true, true)
  standReportEvent("3", "MINI_WORKSHOP_CONTAINER_1", "MycontentContent", "click")
end

function ShowWorksManage(bShow)
  if bShow then
    getglobal("MiniWorksFrameWorksManageBtnNormal"):Hide()
    getglobal("MiniWorksFrameWorksManageBtnChecked"):Show()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp",
      "miniui/miniworld/common",
      "miniui/miniworld/CreationCenter"
    })
    GetInst("MiniUIManager"):OpenUI("WorksManage", "miniui/miniworld/CreationCenter", "WorksManageAutoGen")
  else
    GetInst("MiniUIManager"):HideUI("WorksManageAutoGen")
    getglobal("MiniWorksFrameWorksManageBtnNormal"):Show()
    getglobal("MiniWorksFrameWorksManageBtnChecked"):Hide()
  end
end

local reqMapTime_r

local function setReqMapTime(time)
  reqMapTime_r = time
end

local function getReqMapTime(time)
  reqMapTime_r = time
end

local createdRoomCount = 0

local function report_works_page_load_success()
  local roomCount = #AllRoomManager:GetMapTypeRoomCache(mRootName).cache
  if roomCount == 0 or roomCount <= createdRoomCount then
    local reqMapTime = getShowRoomReqMapTime()
    if reqMapTime then
      local reqMapDuration = os.time() - reqMapTime
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "", "page_load_success", {
        standby1 = {
          sec_dur = reqMapDuration,
          map_count = roomCount,
          ping = AccountManager:getSelfPing()
        }
      })
      setShowRoomReqMapTime(nil)
    end
  end
end

local function report_works_load_start()
  setReqMapTime(os.time())
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "load_start", "active")
  if ReportEventToAppsFlyer then
    ReportEventToAppsFlyer("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "load_start", "active")
  end
end

local function report_works_load_success()
  local roomCount = #AllRoomManager:GetMapTypeRoomCache(mRootName).cache
  if roomCount == 0 or roomCount <= createdRoomCount then
    local reqMapTime = getReqMapTime()
    if reqMapTime then
      local reqMapDuration = os.time() - reqMapTime
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "load_success", "active", {
        standby1 = {game_load_dur = reqMapDuration, map_count = roomCount}
      })
      setReqMapTime(nil)
    end
  end
end

local function report_works_load_interrupt()
  local reqMapTime = getReqMapTime()
  if reqMapTime then
    local reqMapDuration = os.time() - reqMapTime
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "load_success", "active", {
      standby1 = {game_load_dur = reqMapDuration, map_count = createdRoomCount}
    })
    setReqMapTime(nil)
  end
  createdRoomCount = 0
end

function report_room_load_start_map()
  reqMapTime_r_map = os.time()
  createdRoomCount_r_map = 0
  standReportEvent(GameEnum.eTestReprotTag.eWorks_Map .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active", {
    standby1 = {
      label = GameEnum.eMiniWorksLable.eMap
    }
  })
  if ReportEventToAppsFlyer then
    ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Map .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active")
  end
end

function report_room_load_success_map()
  if reqMapTime_r_map then
    local reqMapDuration = os.time() - reqMapTime_r_map
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Map .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r_map,
        label = GameEnum.eMiniWorksLable.eMap
      }
    })
    if ReportEventToAppsFlyer then
      ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Map .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active")
    end
    reqMapTime_r_map = nil
    createdRoomCount_r_map = 0
  end
end

function report_room_load_interrupt_map()
  if reqMapTime_r_map then
    local reqMapDuration = os.time() - reqMapTime_r_map
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Map .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_interrupt", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r_map,
        label = GameEnum.eMiniWorksLable.eMap
      }
    })
    reqMapTime_r_map = nil
  end
  createdRoomCount_r_map = 0
end

function report_room_load_start_theme()
  reqMapTime_r_theme = os.time()
  createdRoomCount_r_theme = 0
  standReportEvent(GameEnum.eTestReprotTag.eWorks_Theme .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active", {
    standby1 = {
      label = GameEnum.eMiniWorksLable.eTheme
    }
  })
  if ReportEventToAppsFlyer then
    ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Theme .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active")
  end
end

function report_room_load_success_theme()
  if reqMapTime_r_theme then
    local reqMapDuration = os.time() - reqMapTime_r_theme
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Theme .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r_theme,
        label = GameEnum.eMiniWorksLable.eTheme
      }
    })
    if ReportEventToAppsFlyer then
      ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Theme .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active")
    end
    reqMapTime_r_theme = nil
    createdRoomCount_r_theme = 0
  end
end

function report_room_load_interrupt_theme()
  if reqMapTime_r_theme then
    local reqMapDuration = os.time() - reqMapTime_r_theme
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Theme .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_interrupt", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r_theme,
        label = GameEnum.eMiniWorksLable.eTheme
      }
    })
    reqMapTime_r_theme = nil
  end
  createdRoomCount_r_theme = 0
end

function report_room_load_start_collect()
  reqMapTime_r_collect = os.time()
  createdRoomCount_r_collect = 0
  standReportEvent(GameEnum.eTestReprotTag.eWorks_Collect .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active", {
    standby1 = {
      label = GameEnum.eMiniWorksLable.eCollect
    }
  })
  if ReportEventToAppsFlyer then
    ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Collect .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active")
  end
end

function report_room_load_success_collect()
  if reqMapTime_r_collect then
    local reqMapDuration = os.time() - reqMapTime_r_collect
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Collect .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r_collect,
        label = GameEnum.eMiniWorksLable.eCollect
      }
    })
    if ReportEventToAppsFlyer then
      ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Collect .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active")
    end
    reqMapTime_r_collect = nil
    createdRoomCount_r_collect = 0
  end
end

function report_room_load_interrupt_collect()
  if reqMapTime_r_collect then
    local reqMapDuration = os.time() - reqMapTime_r_collect
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Collect .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_interrupt", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r_collect,
        label = GameEnum.eMiniWorksLable.eCollect
      }
    })
    reqMapTime_r_collect = nil
  end
  createdRoomCount_r_collect = 0
end

function report_room_load_start_material()
  reqMapTime_r_material = os.time()
  createdRoomCount_r_material = 0
  standReportEvent(GameEnum.eTestReprotTag.eWorks_Material .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active", {
    standby1 = {
      label = GameEnum.eMiniWorksLable.eMaterial
    }
  })
  if ReportEventToAppsFlyer then
    ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Material .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active")
  end
end

function report_room_load_success_material()
  local roomCount = #mapservice.materialmods
  if (roomCount == 0 or roomCount <= createdRoomCount_r_material) and reqMapTime_r_material then
    local reqMapDuration = os.time() - reqMapTime_r_material
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Material .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r_material,
        label = GameEnum.eMiniWorksLable.eMaterial
      }
    })
    if ReportEventToAppsFlyer then
      ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Material .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active")
    end
    reqMapTime_r_material = nil
    createdRoomCount_r_material = 0
  end
end

function report_room_load_interrupt_material()
  if reqMapTime_r_material then
    local reqMapDuration = os.time() - reqMapTime_r_material
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Material .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_interrupt", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r_material,
        label = GameEnum.eMiniWorksLable.eMaterial
      }
    })
    reqMapTime_r_material = nil
  end
  createdRoomCount_r_material = 0
end
