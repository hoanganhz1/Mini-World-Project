local GameHallMainCtrl = Class("GameHallMainCtrl", ClassList.UIBaseCtrl)

function GameHallMainCtrl:Create(param)
  return ClassList.GameHallMainCtrl.new(param)
end

function GameHallMainCtrl:Init(param)
  self.super:Init(param)
end

function GameHallMainCtrl:Start()
  self.Def_Rpt_SceneID = "66"
  self.Def_Rpt_Top_CardID = "GAME_LOBBY_TOP"
  self.Def_Rpt_Main_CardID = "GAME_LOBBY_CONTAINER"
  self.super:Start()
  self.model:InitData()
  self.view:InitView(self.model:GetFuncShowData())
  self:ReportBaseViewEvent()
  self.view.widgets.tablist:setTouchable(false)
  self.view.widgets.tablist:setNumItems(#self.model:GetLeftTabData())
  self:InitShowStatus()
  self:CleanCacheShowingDatas()
  self.view.widgets.tablist:setTouchable(true)
  SetGuideStep(nil)
end

function GameHallMainCtrl:Refresh()
  self.super:Refresh()
end

function GameHallMainCtrl:Reset()
  self:SaveShowingDatas()
  self.view:closeAllPage()
  self.super:Reset()
  if MiniUI_SvrMapDetail then
    MiniUI_SvrMapDetail.CloseUI()
  end
end

function GameHallMainCtrl:FGUIHandleEvent(eventName)
end

function GameHallMainCtrl:ReportBaseViewEvent()
  self:StandbyReport(self.Def_Rpt_Top_CardID, "-", "view")
  self:StandbyReport(self.Def_Rpt_Top_CardID, "Return", "view")
  self:StandbyReport(self.Def_Rpt_Main_CardID, "-", "view")
  local funcShowData = self.model:GetFuncShowData()
  if funcShowData.showCreate then
    self:StandbyReport(self.Def_Rpt_Main_CardID, "CreatRoom", "view")
  end
  if funcShowData.showTeam then
    self:StandbyReport(self.Def_Rpt_Main_CardID, "Server", "view")
  end
  if funcShowData.showRecently then
    self:StandbyReport(self.Def_Rpt_Main_CardID, "Recent", "view")
  end
  if funcShowData.showScan then
    self:StandbyReport(self.Def_Rpt_Main_CardID, "Scan", "view")
  end
  self:StandbyReport(self.Def_Rpt_Main_CardID, "SearchBox", "view")
  for index, value in ipairs(self.model:GetLeftTabData()) do
    if value.RptCompID then
      self:StandbyReport(self.Def_Rpt_Main_CardID, value.RptCompID, "view")
    end
  end
end

function GameHallMainCtrl:CloseHallMain()
  GetInst("MiniUIManager"):CloseUI("GameHallMainAutoGen")
  threadpool:work(function()
    RoomFrameBackBtn_OnClick()
    threadpool:wait(0.1)
    GetInst("UserTaskInterface"):UserTaskReFresh(true)
  end)
end

function GameHallMainCtrl:BreturnClick(obj, context)
  self:StandbyReport(self.Def_Rpt_Top_CardID, "Return", "click")
  GetInst("MiniUIManager"):CloseUI("GameHallMainAutoGen")
  threadpool:work(function()
    RoomFrameBackBtn_OnClick()
    threadpool:wait(0.1)
    GetInst("UserTaskInterface"):UserTaskReFreshWithoutNewNovice(true)
  end)
  GetMainV2LobbyCtrl():onShowGuide()
end

function GameHallMainCtrl:LastClick(obj, context)
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if curGuideData and curGuideData.meta.type == "recentguide" then
      local tb = {}
      tb.standby1 = curGuideData.meta.type
      local guideReport = GetInst("GuideReport")
      tb.standby2 = curGuideData.stepIndex
      guideReport:ReportData("Next", "click", tb)
    end
  end
  self:StandbyReport(self.Def_Rpt_Top_CardID, "Recent", "click")
  GetInst("GameHallToolInterface"):OpenRecentlyUI()
end

function GameHallMainCtrl:TablistClickItem(obj, context)
  if IsMiniLobbyShown() then
    HideMiniLobby()
  end
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  local tabInfo = self.model:GetTabInfoByInx(index)
  if tabInfo and tabInfo.RptCompID then
    self:StandbyReport(self.Def_Rpt_Main_CardID, tabInfo.RptCompID, "click")
  end
  self:SetSelctTab(index)
end

function GameHallMainCtrl:TablistItemRenderer(comp, idx, obj)
  local data = self.model:GetTabInfoByInx(idx + 1)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if data then
    local ntext = itemObj:getChild("ntext")
    local htext = itemObj:getChild("htext")
    local ico = itemObj:getChild("ico")
    local selectico = itemObj:getChild("selectico")
    if data.localurls then
      if 1 <= #data.localurls then
        ico:setURL(data.localurls[1])
        if #data.localurls >= 2 then
          selectico:setURL(data.localurls[2])
        end
      end
    elseif data.httpurls and 1 <= #data.httpurls then
      GetInst("NewMiniWorksService"):DownloadPng(ico, data.httpurls[1])
      if 2 <= #data.httpurls then
        GetInst("NewMiniWorksService"):DownloadPng(selectico, data.httpurls[2])
      end
    end
    ntext:setText(data.title)
    htext:setText(data.title)
    local multiType = GroupMetaType[GuideMetaGroup.Multiplaylobby]
    local uiType, metaType
    if idx == 0 then
      uiType = "MapCardTab"
      metaType = multiType.mapcardguide1
    elseif idx == 1 then
      uiType = "SmallCardTab"
      metaType = multiType.mapcardguide2
    end
    if uiType then
      local isDisplay = true
      self.view.guideTarget[uiType] = itemObj
      local isGuideFinish, isNotConfig = GetInst("MiniUIGuideMgr"):CheckGuideIsFinished(false, metaType)
      if not isGuideFinish then
        isDisplay = false
      elseif isNotConfig then
        local status = GetInst("GuideStatus"):GetSceneUIStatus(uiType)
        isDisplay = status == 1
      end
      local unlockTab = GetInst("GuideStatus"):GetUnlockMultiTab()
      if unlockTab then
        if unlockTab == 1 and idx == 0 then
          isDisplay = true
        elseif unlockTab == 2 and idx == 1 then
          isDisplay = true
        end
      end
      self.view:displayNode({isDisplay = isDisplay, uiType = uiType})
    end
  end
end

function GameHallMainCtrl:SetSelctTab(luaindex, contentData)
  local c_index = luaindex - 1
  if 0 <= c_index and c_index < self.view.widgets.tablist:numChildren() then
    self.view.widgets.tablist:setSelectedIndex(c_index)
    self.view.widgets.tablist:scrollToView(c_index)
    local itemIndex = self.view.widgets.tablist:childIndexToItemIndex(c_index) + 1 or 1
    if itemIndex < 1 then
      itemIndex = 1
    end
    local tabInfo = self.model:GetTabInfoByInx(itemIndex)
    local inst = GetInst("ReportPathMgr")
    if inst and tabInfo then
      inst:SetCardId(tabInfo.RptCompID)
      inst:SetLabelId(1)
    end
    if not self.view:GetPageCodeCtrl(itemIndex) then
      local param = self:GetCreateParam(luaindex, contentData)
      self.view:CreatePage(param)
      self.view:ShowPage(itemIndex)
    else
      self.view:ShowPage(itemIndex, contentData)
    end
  end
end

function GameHallMainCtrl:GetCreateParam(index, contentData)
  local tabInfo = self.model:GetTabInfoByInx(index)
  if tabInfo then
    local cparam = {}
    cparam.name = tabInfo.name
    cparam.classlua = tabInfo.name .. "AutoGen"
    cparam.packagename = "GameHall"
    cparam.index = index
    cparam.param = tabInfo
    cparam.param.RptUpCardID = self.Def_Rpt_Main_CardID
    cparam.param.RptSceneID = self.Def_Rpt_SceneID
    cparam.lastShowingData = contentData
    return cparam
  else
    return nil
  end
end

function GameHallMainCtrl:SetFrameLevel(value)
end

function GameHallMainCtrl:StandbyReport(cID, oID, event, eventTb)
  GetInst("GameHallToolInterface"):StandbyReport(self.Def_Rpt_SceneID, cID, oID, event, eventTb)
end

function GameHallMainCtrl:CleanCacheShowingDatas()
  GetInst("GameHallDataManager"):CacheShowingData(nil)
end

function GameHallMainCtrl:SaveShowingDatas()
  pcall(function()
    local curPage = self.view.currentPage
    if curPage then
      local pageCtrl = self.view:GetPageCodeCtrl(curPage)
      if pageCtrl and pageCtrl.GetCfgToken and pageCtrl.GetShowingDatas then
        local cfgToken = pageCtrl:GetCfgToken()
        local pageShowingData = pageCtrl:GetShowingDatas()
        if cfgToken and pageShowingData then
          GetInst("GameHallDataManager"):CacheShowingData({cfgToken = cfgToken, pageShowingData = pageShowingData})
        end
      end
    end
  end)
end

function GameHallMainCtrl:InitShowStatus()
  local selectTab = 1
  local flag = GetInst("GuideStatus"):GetSceneUIStatusFlag()
  if flag == 1 then
    local unlockTab = GetInst("GuideStatus"):GetUnlockMultiTab()
    if unlockTab and 0 < unlockTab then
      DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\229\188\149\229\175\188\233\161\181\231\173\190[InitShowStatus] unlockTab=", unlockTab)
      self:SetSelctTab(unlockTab)
      return
    else
      local multiType = GroupMetaType[GuideMetaGroup.Multiplaylobby]
      local isGuideFinish1, isNotConfig1 = GetInst("MiniUIGuideMgr"):CheckGuideIsFinished(false, multiType.mapcardguide1)
      local isGuideFinish2, isNotConfig2 = GetInst("MiniUIGuideMgr"):CheckGuideIsFinished(false, multiType.mapcardguide2)
      local status1 = GetInst("GuideStatus"):GetSceneUIStatus("MapCardTab")
      local status2 = GetInst("GuideStatus"):GetSceneUIStatus("SmallCardTab")
      DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\229\188\149\229\175\188\229\156\176\229\155\190\229\141\161\231\138\182\230\128\129 isGuideFinish1=", isGuideFinish1, ",isNotConfig1=", isNotConfig1, ",status1=", status1)
      DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\229\188\149\229\175\188\229\176\143\230\184\184\230\136\143\231\138\182\230\128\129 isGuideFinish2=", isGuideFinish2, ",isNotConfig2=", isNotConfig2, ",status2=", status2)
      local isBreak = false
      if isGuideFinish1 and status1 == 1 then
        selectTab = 1
        isBreak = true
      elseif isGuideFinish2 and status2 == 1 then
        selectTab = 2
        isBreak = true
      end
      if isBreak then
        DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\229\188\149\229\175\188\233\161\181\231\173\190[InitShowStatus] selectTab=", selectTab)
        self:SetSelctTab(selectTab)
        return
      end
    end
  end
  local param = self.model:GetIncomingParam()
  if param and param.jumpParam and self:JumpToSubPage(param.jumpParam) then
    return
  end
  if param and param.keepLastShow then
    local lastShowingData = GetInst("GameHallDataManager"):GetLastShowingData()
    if "table" == type(lastShowingData) and lastShowingData.cfgToken then
      for index, tabData in ipairs(self.model:GetLeftTabData() or {}) do
        if tabData.GetCfgToken and tabData:GetCfgToken() == lastShowingData.cfgToken then
          self:SetSelctTab(index, lastShowingData.pageShowingData)
          return
        end
      end
    end
  end
  self:SetSelctTab(selectTab)
end

function GameHallMainCtrl:JumpToSubPage(jumpParam)
  if "string" == type(jumpParam) then
    for tabIdx, tabData in ipairs(self.model:GetLeftTabData() or {}) do
      for secIdx, subPage in ipairs(tabData.subPages) do
        if subPage.RptCardID == jumpParam then
          local packLastShowingData = {
            cfgToken = subPage.cfg_token
          }
          self:SetSelctTab(tabIdx, packLastShowingData)
          return true
        end
      end
    end
  end
  return false
end

function GameHallMainCtrl:SetTablistVisable(bShow)
  self.view.widgets.tablist:setVisible(bShow)
end

function GameHallMainCtrl:SetTabVisableByIndex(index, bShow)
  local c_index = index - 1
  if 0 <= c_index and c_index < self.view.widgets.tablist:numChildren() then
    local item = self.view.widgets.tablist:getChildAt(c_index)
    item:setVisible(bShow)
  end
end

function GameHallMainCtrl:SetListCardEnabledByPage(enabled, page)
  local curPage = page or self.view.currentPage
  if curPage then
    local contentPageCtrl = self.view:GetPageCodeCtrl(curPage)
    if contentPageCtrl and contentPageCtrl.view then
      local code = contentPageCtrl.view:GetPageCode(0)
      if code and code.ctrl and code.ctrl.view then
        local listCard = code.ctrl.view.widgets.listCards
        if listCard then
          DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\230\187\145\229\138\168-" .. (enabled and "\232\167\163\233\148\129" or "\233\148\129\228\189\143"))
          listCard:getScrollPane():setTouchEffect(enabled)
          if not enabled then
          else
          end
        end
      end
    end
  end
end
