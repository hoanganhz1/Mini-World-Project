ActivityMainFrame = {}
ActivityMainFrame.__index = ActivityMainFrame

function ActivityMainFrame:OnLoad()
  getglobal("ActivityMainFrameBkg"):SetPoint("center", "ActivityMainFrame", "center", 56, 2)
  ActivityMainCtrl:Load()
end

function ActivityMainFrame:OnShow()
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(true)
  end
  standReportEvent("21", "AVTIVITY__CONTENT", "page", "view")
  standReportEvent("21", "ACTIVITIES_TOP", "-", "view")
  standReportEvent("21", "ACTIVITIES_TOP", "Close", "view")
  local tb = {
    "-",
    "FeaturedContent",
    "AvtivityContent",
    "BonusContent",
    "AnnouncementContent",
    "RecommendMapContent",
    "NoviceTaskContent"
  }
  for _, value in ipairs(tb) do
    standReportEvent("21", "ACTIVITIES_CONTAINER", value, "view")
  end
  if ShowFromeDetailView then
    ActivityMainCtrl:Active(ActivityMainCtrl.def.type.recommend)
    ShowFromeDetailView = false
  else
    ActivityMainCtrl:Active()
  end
  local status = GetInst("UserTaskDataManager"):GetNoviceTaskPailianStatus()
  print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161[ActivityMainFrame:OnShow]status\239\188\154", status)
  if status <= 0 then
    if getglobal("ActivityMainFrameTypeBtn6") then
      getglobal("ActivityMainFrameTypeBtn6"):Hide()
    end
  elseif ActivityMainCtrl.AddNoviceTask then
    ActivityMainCtrl:AddNoviceTask()
    self:UpdateTab(ActivityMainCtrl.def.type.novicetask)
  end
  self:sortTable()
end

function ActivityMainFrame:UpdateFirstTabRef()
  local btnPosYTab = {
    342,
    174,
    258,
    90,
    426
  }
  local privilegeBtnShow = false
  if IsShowFguiMain() then
    if IsGuanBanFuliBtnCanShow() then
      btnPosYTab = {
        426,
        90,
        258,
        174,
        342
      }
      privilegeBtnShow = true
    else
      btnPosYTab = {
        342,
        90,
        258,
        174,
        426
      }
      privilegeBtnShow = false
    end
  end
  if self.tabInfo and self.tabInfo[5] and getglobal(self.tabInfo[5].uiName) then
    if privilegeBtnShow then
      getglobal(self.tabInfo[5].uiName):Show()
    else
      getglobal(self.tabInfo[5].uiName):Hide()
    end
  end
  for i = 1, #self.tabInfo do
    local btn = getglobal(self.tabInfo[i].uiName)
    if btn then
      btn:SetPoint("topright", "ActivityMainFrameBkg", "topleft", 6, btnPosYTab[i])
    end
  end
end

function ActivityMainFrame:OnHide()
  self:HideAllChildFrame()
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(false)
  end
end

function ActivityMainFrame:BackBtnOnClick()
  standReportEvent("21", "ACTIVITIES_TOP", "Close", "click")
  getglobal("MItemTipsFrame"):Hide()
  ActivityMainCtrl:AntiActive()
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.FineActivityCmdClose)
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "ActivityMainFrame"
  })
end

function ActivityMainFrame:TypeBtnOnClick(id)
  local index
  if id then
    index = id
  else
    index = this:GetClientID()
  end
  print("ActivityMainFrame:TypeBtnOnClick(): id = ", id)
  print("ActivityMainFrame:TypeBtnOnClick(): index = ", index)
  local tb = {
    "AnnouncementContent",
    "RecommendMapContent",
    "AvtivityContent",
    "BonusContent",
    "FeaturedContent",
    "NoviceTaskContent"
  }
  standReportEvent("21", "ACTIVITIES_CONTAINER", tb[index], "click")
  if tb[index] == "FeaturedContent" then
    ReportEventToAppsFlyer("21", "ACTIVITIES_CONTAINER", "FeaturedContent", "click")
  end
  threadpool:work(function()
    local ret = ActivityMainCtrl:UpdateWelfareConfig()
  end)
  ActivityMainCtrl:SelectType(index)
  if ActivityMainCtrl.def.isConfigWelfareAD then
    threadpool:work(function()
      local ret = ActivityMainCtrl:UpdateWelfareConfig()
      if ret and not ActivityMainCtrl.def.isShowWelfareAD then
        local curType = ActivityMainCtrl.data.curType
        ActivityMainCtrl.data.curType = 1
        print("ActivityMainFrame:TypeBtnOnClick(): curType = ", curType)
        ActivityMainCtrl:SelectType(curType, true)
      end
    end)
  end
  self:UpdateBtnRedTag(self.ctrl.data.redTag)
end

function ActivityMainFrame:Close()
  if self.frame then
    for i = 1, #self.tabBtns do
      local btns = self.tabBtns[i]
      if btns.btn then
        btns.btn:SetChecked(false)
        btns.btn:Enable()
      end
    end
    self.frame:Hide()
    self:HideAllChildFrame()
    ns_td_exposure_click.report_all()
  end
end

function ActivityMainFrame:Init(isHide)
  self.ctrl = ActivityMainCtrl
  self.frame = getglobal("ActivityMainFrame")
  self.titleIcon = getglobal("ActivityMainFrameTitleIcon")
  self.titleText = getglobal("ActivityMainFrameTitleName")
  self.tabBtns = {}
  for i = 1, self.ctrl.def.typeCount do
    local btn = getglobal("ActivityMainFrameTypeBtn" .. i)
    local name = getglobal("ActivityMainFrameTypeBtn" .. i .. "Name")
    local redTag = getglobal("ActivityMainFrameTypeBtn" .. i .. "RedTag")
    table.insert(self.tabBtns, {
      btn = btn,
      name = name,
      redTag = redTag
    })
  end
  self.tabInfo = {
    {
      uiName = "ActivityMainFrameTypeBtn1",
      nameID = 3449,
      right = 500,
      taskIdx = self.ctrl.def.type.notice
    },
    {
      uiName = "ActivityMainFrameTypeBtn2",
      nameID = 3451,
      right = 300,
      taskIdx = self.ctrl.def.type.activity
    },
    {
      uiName = "ActivityMainFrameTypeBtn3",
      nameID = 3450,
      right = 400,
      taskIdx = self.ctrl.def.type.welfare
    },
    {
      uiName = "ActivityMainFrameTypeBtn4",
      nameID = 3816,
      right = 100,
      taskIdx = self.ctrl.def.type.sift
    },
    {
      uiName = "ActivityMainFrameTypeBtn5",
      nameID = 50103,
      right = 200,
      taskIdx = self.ctrl.def.type.recommend
    }
  }
  self.childFrames = {
    getglobal("AdvertFrame"),
    getglobal("ActivityFrame"),
    getglobal("MarketActivityFrame"),
    getglobal("SiftFrame"),
    getglobal("RecommendMapFrame")
  }
end

function ActivityMainFrame:AddTab(tabIdx, isHideRecommandMap)
  print("hanwo>>[ActivityMainFrame:AddTab]tabIdx:", tabIdx)
  if getglobal("ActivityMainFrameTypeBtn" .. tabIdx) then
    getglobal("ActivityMainFrameTypeBtn" .. tabIdx):Show()
  end
  for i, v in ipairs(self.tabInfo) do
    if v.tabIdx == tabIdx then
      return
    end
  end
  self.ctrl.def.typeCount = self.ctrl.def.typeCount + 1
  local btn = getglobal("ActivityMainFrameTypeBtn" .. tabIdx)
  local name = getglobal("ActivityMainFrameTypeBtn" .. tabIdx .. "Name")
  local redTag = getglobal("ActivityMainFrameTypeBtn" .. tabIdx .. "RedTag")
  table.insert(self.tabBtns, {
    btn = btn,
    name = name,
    redTag = redTag
  })
  table.insert(self.tabInfo, {
    uiName = "ActivityMainFrameTypeBtn" .. tabIdx,
    nameID = 50142,
    right = 410,
    tabIdx = self.ctrl.def.type.novicetask
  })
  table.insert(self.childFrames, getglobal("NoviceTask"))
  self:sortTable()
end

function ActivityMainFrame:AddNoviceTask()
  print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161-\230\150\176\229\162\158\230\180\187\229\138\168\230\160\135\231\173\190\233\161\181[ActivityMainFrame:AddNoviceTask]")
  self:AddTab(self.ctrl.def.type.novicetask)
end

function ActivityMainFrame:UpdateTab(selectType, default)
  selectType = ActivityMainFrame:getShowDefaultType(selectType, default)
  TemplateTabBtn2_SetState(self.tabInfo, selectType)
  for i = 1, #self.tabBtns do
    local btns = self.tabBtns[i]
    if i == selectType then
      btns.btn:Disable(false)
    else
      btns.btn:Enable(false)
    end
  end
end

function ActivityMainFrame:UpdateTitle(data)
  if data == nil then
    return
  end
  local selectType = data.curType
  if selectType == nil then
    return
  end
  local title = ""
  if selectType == self.ctrl.def.type.notice and data.typeData[selectType] then
    title = GetS(3449)
  elseif selectType == self.ctrl.def.type.activity then
    title = GetS(3451)
  elseif selectType == self.ctrl.def.type.welfare then
    title = GetS(3450)
  elseif selectType == self.ctrl.def.type.sift then
    title = GetS(32515)
  elseif selectType == self.ctrl.def.type.recommend then
    title = GetS(50101)
  elseif selectType == self.ctrl.def.type.novicetask then
    title = GetS(1000165)
  end
  self.titleText:SetText(title)
end

function ActivityMainFrame:ShowActivityByType(data, isStatistic)
  local selectType = data.curType
  print("ShowActivityByType(): selectType = ", selectType)
  local typeData = data.typeData[selectType]
  getglobal("MItemTipsFrame"):Hide()
  if selectType == self.ctrl.def.type.notice then
    ns_advert.func.resetMAUI()
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "OpenADBtn")
    self:ShowChildFrame(selectType)
  elseif selectType == self.ctrl.def.type.activity then
    ns_activity.func.resetMAUI()
    if not isStatistic and not GetClientInfo():isPC() then
      if t_ad_data.canShow(10) then
        OnReqWatchADActivityFrame()
      end
      statisticsGameEvent(701, "%s", "OnClick", "%lls", "OpenACTBtn")
    end
    self:ShowChildFrame(selectType)
    self.ctrl:CheckRedTagForActivity()
    self:UpdateRedTagByType(self.ctrl.data.redTag, self.ctrl.def.type.activity, self.ctrl.data.typeData)
  elseif selectType == self.ctrl.def.type.welfare then
    ns_ma.func.resetMAUI()
    if not isStatistic then
      for i = 1, ns_ma.fuli_tab_max do
        if CanViewMarketActivityMgr.taskCfg[i] then
          local cfg = CanViewMarketActivityMgr.taskCfg[i][1]
          standReportEvent("21", "BONUS_CONTENT", "ActivityPit", "view", {
            slot = i,
            cid = cfg.task_id,
            ctype = 2,
            standby1 = self.ctrl.appendReportInfo and self.ctrl.appendReportInfo.standby1
          })
          standReportEvent("21", "BONUS_CONTENT", "ActivityDisplay", "view", {
            slot = i,
            cid = cfg.task_i,
            ctype = 2,
            standby1 = self.ctrl.appendReportInfo and self.ctrl.appendReportInfo.standby1
          })
        end
      end
    end
    if t_ad_data.canShow(11) then
      OnReqWatchADMarketActivity()
    end
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "OpenMABtn")
    print("ShowActivityByType(): tostring(ns_ma.server_config) = ", tostring(ns_ma.server_config))
    if CanViewMarketActivityMgr.taskCfg and #CanViewMarketActivityMgr.taskCfg > 0 then
      self:ShowChildFrame(selectType)
      self.welfareShowFailByNoCfg = false
    elseif self.ns_ma_server_config_initOK then
      ShowGameTips(GetS(442), 3)
    else
      self.welfareShowFailByNoCfg = true
    end
    MiniLog("activity frame ext self.ctrl:CheckRedTagForWelfare")
    self.ctrl:CheckRedTagForWelfare(true)
    MiniLog("activity frame ext self.ctrl:CheckRedTagForWelfare complete")
    self:UpdateRedTagByType(self.ctrl.data.redTag, self.ctrl.def.type.welfare, self.ctrl.data.typeData)
  elseif selectType == self.ctrl.def.type.sift then
    ns_sift.func.resetMAUI()
    statisticsGameEventNew(1701, get_game_lang())
    if CanViewNoticeFineNotice and CanViewNoticeFineNotice.fineCfg and 0 < #CanViewNoticeFineNotice.fineCfg then
      standReportEvent("21", "FEATURED_CONTENT", "-", "view")
      for i = 1, #CanViewNoticeFineNotice.fineCfg do
        standReportEvent("21", "FEATURED_CONTENT", "ActivityPit", "view", {
          slot = i,
          cid = CanViewNoticeFineNotice.fineCfg[i].id,
          ctype = 2
        })
      end
    else
    end
    if CanViewNoticeFineNotice.fineCfg and CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id] then
      ns_sift.func.updateContent(CanViewNoticeFineNotice.fineCfg[ns_sift.open_cell_id].id, true)
    end
    self:ShowChildFrame(selectType)
    if ns_sift.open_cell_id ~= 0 then
      SiftCellBtn_OnClick(true)
    end
  elseif selectType == self.ctrl.def.type.recommend then
    SetIsShowRecommendRedPoint(false)
    self.ctrl:CheckRedTagForMap()
    local aActivityBtnRedTag = getglobal("ActivityMainFrameTypeBtn5RedTag")
    aActivityBtnRedTag:Hide()
    self:ShowChildFrame(selectType)
  elseif selectType == self.ctrl.def.type.novicetask then
    self:ShowChildFrame(selectType)
  end
end

function ActivityMainFrame:getShowDefaultType(recommendType, default)
  local hideTable = self:getHideTable()
  if hideTable[recommendType] then
    MiniLog("xch: \230\149\176\230\141\174\230\156\170\232\142\183\229\143\150\229\174\140\229\133\168\239\188\140\229\155\160\230\173\164\233\156\128\232\166\129\229\133\136\232\142\183\229\143\150\230\149\176\230\141\174\229\134\141\229\177\149\231\164\186\230\160\143\231\155\174", recommendType)
    if default and not hideTable[default] then
      return default
    end
    local sortTabInfo = deep_copy_table(self.tabInfo)
    table.sort(sortTabInfo, function(a, b)
      return a.right < b.right
    end)
    for i, info in ipairs(sortTabInfo) do
      if not hideTable[info.taskIdx] then
        return info.taskIdx
      end
    end
  else
    return recommendType
  end
end

function ActivityMainFrame:getHideTable()
  local hideTable = {}
  if not (CanViewNoticeFineNotice and CanViewNoticeFineNotice.fineCfg) or #CanViewNoticeFineNotice.fineCfg <= 0 then
    hideTable[self.ctrl.def.type.sift] = 1
  end
  if not next(mapservice.mapInfoCache) then
    hideTable[self.ctrl.def.type.recommend] = 1
  end
  if not ns_data.recommend or not check_apiid_ver_conditions(ns_data.recommend) then
    hideTable[self.ctrl.def.type.recommend] = 1
  end
  if not ns_advert.content_list then
    ns_advert.func.cleanData()
  end
  if not ns_advert.content_list or #ns_advert.content_list == 0 then
    hideTable[self.ctrl.def.type.notice] = 1
  end
  if not CanViewMarketActivityMgr.taskCfg or 0 >= #CanViewMarketActivityMgr.taskCfg then
    hideTable[self.ctrl.def.type.welfare] = 1
  end
  return hideTable
end

function ActivityMainFrame:sortTable()
  local hideTabType = self:getHideTable()
  local sortTabInfo = deep_copy_table(self.tabInfo)
  print("check  tableInfo ", sortTabInfo)
  for i = #sortTabInfo, 1, -1 do
    local tableInfo = sortTabInfo[i]
    if hideTabType[tableInfo.taskIdx] then
      print("get  hideTabType ", tableInfo)
      getglobal(tableInfo.uiName):Hide()
      table.remove(sortTabInfo, i)
    end
  end
  print("after remove  sortTabInfo ", sortTabInfo)
  table.sort(sortTabInfo, function(a, b)
    return a.right < b.right
  end)
  local _startPosY = 90
  for i, v in ipairs(sortTabInfo) do
    local _tabItem = getglobal(v.uiName)
    if _tabItem then
      local pos = _startPosY + (i - 1) * 85
      print("\230\151\167\230\180\187\229\138\168-\230\152\190\231\164\186\233\161\181\231\173\190 uiName=", v.uiName, "pos=", pos)
      _tabItem:Show()
      _tabItem:SetPoint("topright", "ActivityMainFrameBkg", "topleft", 6, pos)
    end
  end
end

function ActivityMainFrame:ShowChildFrame(selectType)
  MiniLog("ActivityMainFrame:ShowChildFrame(): selectType = ", selectType)
  for i = 1, #self.childFrames do
    if i == selectType then
      if selectType == self.ctrl.def.type.novicetask then
        GetInst("UserTaskInterface"):OpenNoviceTask()
      else
        self.childFrames[i]:Show()
      end
    elseif i == self.ctrl.def.type.novicetask then
      if getglobal("NoviceTask") and getglobal("NoviceTask"):IsShown() then
        getglobal("NoviceTask"):Hide()
      end
    else
      self.childFrames[i]:Hide()
    end
  end
end

function ActivityMainFrame:HideAllChildFrame()
  MiniLog("Hide all child frame ", gDebugTraceback())
  if not self.childFrames then
    return
  end
  for i = 1, #self.childFrames do
    if i == self.ctrl.def.type.novicetask then
      if getglobal("NoviceTask") and getglobal("NoviceTask"):IsShown() then
        getglobal("NoviceTask"):Hide()
      end
    else
      self.childFrames[i]:Hide()
    end
  end
end

function ActivityMainFrame:UpdateRedTag(redTagData, typeData)
  if self.ctrl then
    self:UpdateBtnRedTag(redTagData)
    self:UpdateTabRedTag(redTagData)
    for i = 1, self.ctrl.def.typeCount do
      self:UpdateRedTagByType(redTagData, i, typeData)
    end
  end
end

function ActivityMainFrame:UpdateBtnRedTag(redTagData)
  if not redTagData then
    return
  end
  local haveRedTag = false
  for i = 1, self.ctrl.def.typeCount do
    local aRedTagData = redTagData[i]
    if aRedTagData then
      for k, v in pairs(aRedTagData) do
        if v then
          haveRedTag = true
          break
        end
      end
    else
      print("error ActivityMainFrame:UpdateBtnRedTag aRedTagData is nil, and i ==", i)
    end
  end
  if haveRedTag then
    getglobal("GongNengFrameActivityGNBtnRedTag"):Show()
    GetInst("RedPointManager"):MiniLobbyFrameTopActivityRedTag()
  else
    getglobal("GongNengFrameActivityGNBtnRedTag"):Hide()
    HideMiniLobbyActivityRedTag()
  end
  if if_showOppoVivoRedTag() then
    ShowMiniLobbyChannelRewardRedTag()
  else
    HideMiniLobbyChannelRewardRedTag()
  end
end

function ActivityMainFrame:UpdateTabRedTag(redTagData)
  for i = 1, self.ctrl.def.typeCount do
    local haveRedTag = false
    local aRedTagData = redTagData[i]
    local subTabRedTagCnt = 0
    local tabName, uiName
    local typeInfo = self.tabInfo[i]
    if typeInfo then
      tabName = GetS(typeInfo.nameID)
      uiName = typeInfo.uiName
    else
      tabName = "invalid"
      uiName = ""
    end
    if aRedTagData then
      for k, v in pairs(aRedTagData) do
        if v ~= false then
          subTabRedTagCnt = subTabRedTagCnt + 1
          haveRedTag = true
        end
      end
    end
    if haveRedTag then
    else
    end
    if haveRedTag then
      getglobal("ActivityMainFrameTypeBtn" .. i .. "RedTag"):Show()
    else
      getglobal("ActivityMainFrameTypeBtn" .. i .. "RedTag"):Hide()
    end
  end
end

function ActivityMainFrame:UpdateRedTagByType(redTagData, selectType, typeData)
  if not redTagData or not redTagData[selectType] then
    return
  end
  local typeRedTagData = redTagData[selectType]
  local typeData = typeData[selectType]
  if selectType == self.ctrl.def.type.notice then
  elseif selectType == self.ctrl.def.type.activity then
    if typeData then
      for i = 1, #typeData do
        local aActivityBtnRedTag = getglobal(typeData[i].Name .. "BtnRedTag")
        if typeRedTagData and typeRedTagData[i] then
          if i == 3 then
            ShowMiniLobbyRoomBoxSignRedTag()
          elseif i == 8 then
            ShowMiniLobbyRoomBoxTreasuryRedTag()
          end
          aActivityBtnRedTag:Show()
        else
          if i == 3 then
            HideMiniLobbyRoomBoxSignRedTag()
          elseif i == 8 then
            HideMiniLobbyRoomBoxTreasuryRedTag()
          end
          aActivityBtnRedTag:Hide()
        end
      end
    end
  elseif selectType == self.ctrl.def.type.welfare then
    for i = 1, self.ctrl.def.typeWelfareCount do
      local aWelfareBtnRedTag = getglobal("MarketActivityFrameFuli" .. i .. "BtnRedTag")
      if typeRedTagData[i] then
        aWelfareBtnRedTag:Show()
        ShowMiniLobbyRoomBoxWelfareRedTag()
      else
        aWelfareBtnRedTag:Hide()
        HideMiniLobbyRoomBoxWelfareRedTag()
      end
    end
  elseif selectType == self.ctrl.def.type.sift then
  end
end

function ActivityMainFrame:tabIsHaveRedPoint(index)
  if self.tabBtns and self.tabBtns[index] and self.tabBtns[index].redTag and self.tabBtns[index].redTag:IsShown() then
    return true
  end
  return false
end
