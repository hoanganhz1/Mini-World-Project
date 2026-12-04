local MiniWorksMainCtrl = Class("MiniWorksMainCtrl", ClassList.UIBaseCtrl)

function MiniWorksMainCtrl:Create(param)
  return ClassList.MiniWorksMainCtrl.new(param)
end

function MiniWorksMainCtrl:Init(param)
  self.define.scrollTime = 3
  self.define.listItemType = {
    none = 0,
    topframe = 1,
    choice = 2,
    toyou = 3,
    connoisseur = 4
  }
  self.define.listItems = {
    {
      index = 1,
      tag = "MiniWorksMainListFrameTopFrame",
      nameID = 0,
      size = 3
    },
    {
      index = 2,
      tag = "MiniWorksMainListFrameChoiceCommendFrame",
      nameID = 25200,
      size = 12
    },
    {
      index = 3,
      tag = "MiniWorksMainListFrameToYouCommendFrame",
      nameID = 25201,
      size = 12
    },
    {
      index = 4,
      tag = "MiniWorksMainListFrameConnoisseurCommendFrame",
      nameID = 1304,
      size = 8
    }
  }
  self.lastReflashBtnClickTime = 0
  self.standReportComp1 = {
    "MiniWorksMainListFrameChoiceCommendFrame",
    "MiniWorksMainListFrameToYouCommendFrame",
    "MiniWorksMainListFrameConnoisseurCommendFrame"
  }
  self.standReportComp2 = {
    "EnterDetailBtn",
    "SeeMoreBtn",
    "RefreshBtn",
    "SeeAllBtn",
    "Item1",
    "Item2",
    "Item3",
    "Item4",
    "Item5",
    "Item6",
    "Item7",
    "Item8",
    "Item9",
    "Item10",
    "Item11",
    "Item12"
  }
  self.standReportEvent = {
    {"More", "-"},
    {"More1"},
    {"Refresh"},
    {"More2"}
  }
  self.resetReportData = true
  self.resetReportParam = {}
  self.define.newVersion = {clickTimes = 0}
  self.mReqMapTime_r = nil
  self.mNeedCreateMapCount_r = 0
  self.mCreatedMapCount_r = 0
end

function MiniWorksMainCtrl:reportData(_, ey, m_SlidingPlaneY, dy)
  if not m_SlidingPlaneY then
    ey = self.resetReportParam.ey or 0
    m_SlidingPlaneY = self.resetReportParam.m_SlidingPlaneY or 0
    dy = self.resetReportParam.dy or 0
  end
  if not HasUIFrame("MiniWorksMainListFrame") then
    return
  end
  local listView = getglobal("MiniWorksMainListFrame")
  if not listView:IsShown() then
    return
  end
  local seeBoxTop = listView:GetTop()
  local seeBoxBom = listView:GetBottom()
  local offsetY = ey - m_SlidingPlaneY
  for i, _ in pairs(self.standReportComp3) do
    for t, name in ipairs(self.standReportComp3[i]) do
      if not self.standReportComp3[i][name].reported then
        local top = self.standReportComp3[i][name].top
        local bottom = self.standReportComp3[i][name].bottom
        if seeBoxTop <= top + offsetY + dy and seeBoxBom >= bottom + offsetY + dy then
          self.standReportComp3[i][name].reported = true
          if t <= #self.standReportEvent then
            for _, event in ipairs(self.standReportEvent[t]) do
              standReportEvent("3", reportWorksCardName[i], event, "view")
            end
          else
            local listdata = GetInst("MiniWorksService"):GetMainCommendRandom(i)
            local slot = t - 4
            if slot > #listdata then
              return
            end
            local tb = {
              cid = tostring(listdata[slot]),
              slot = tostring(slot)
            }
            standReportEvent("3", reportWorksCardName[i], "ChoiceMapCard", "view", tb)
          end
        end
      end
    end
  end
  if m_SlidingPlaneY then
    self.resetReportParam.m_SlidingPlaneY = m_SlidingPlaneY
    self.resetReportParam.ey = ey
    self.resetReportParam.dy = dy
  end
end

function MiniWorksMainCtrl:InitReportData(index, cardName)
  if not index then
    self.standReportComp3 = {}
    for i, comp1 in ipairs(self.standReportComp1) do
      if HasUIFrame(comp1) and getglobal(comp1):IsShown() then
        self.standReportComp3[i] = {}
        for t, comp2 in ipairs(self.standReportComp2) do
          local name = comp1 .. comp2
          if HasUIFrame(name) and getglobal(name):IsShown() then
            local obj = getglobal(name)
            local realTop = obj:GetRealTop()
            local realBottom = obj:GetRealBottom()
            local realHeight = obj:GetRealHeight2()
            self.standReportComp3[i][name] = {}
            self.standReportComp3[i][name].reported = false
            self.standReportComp3[i][name].top = realTop
            self.standReportComp3[i][name].bottom = realTop + realHeight / 2
            self.standReportComp3[i][name].height = realHeight
            table.insert(self.standReportComp3[i], name)
          end
        end
      end
    end
  elseif type(index) == "number" and type(cardName) == "string" then
    if index < 1 or index > #self.standReportComp1 then
      return
    end
    local comp1 = self.standReportComp1[index]
    self.standReportComp3 = self.standReportComp3 or {}
    if HasUIFrame(comp1) then
      if string.find(cardName, "Item1") then
        self.standReportComp3[index] = {}
        for i, comp2 in ipairs(self.standReportComp2) do
          if i < 5 then
            local name = comp1 .. comp2
            if HasUIFrame(name) and getglobal(name):IsShown() then
              local obj = getglobal(name)
              local realTop = obj:GetRealTop()
              local realBottom = obj:GetRealBottom()
              local realHeight = obj:GetRealHeight2()
              self.standReportComp3[index][name] = {}
              self.standReportComp3[index][name].reported = false
              self.standReportComp3[index][name].top = realTop
              self.standReportComp3[index][name].bottom = realTop + realHeight / 2
              self.standReportComp3[index][name].height = realHeight
              table.insert(self.standReportComp3[index], name)
            end
          end
        end
      end
      if HasUIFrame(cardName) and getglobal(cardName):IsShown() then
        local obj = getglobal(cardName)
        local realTop = obj:GetRealTop()
        local realBottom = obj:GetRealBottom()
        local realHeight = obj:GetRealHeight2()
        self.standReportComp3[index][cardName] = {}
        self.standReportComp3[index][cardName].reported = false
        self.standReportComp3[index][cardName].top = realTop
        self.standReportComp3[index][cardName].bottom = realBottom
        self.standReportComp3[index][cardName].height = realHeight
        table.insert(self.standReportComp3[index], cardName)
      end
    end
  elseif type(index) == "number" and cardName == nil then
    self.standReportComp3 = self.standReportComp3 or {}
    local comp1 = self.standReportComp1[index]
    if HasUIFrame(comp1) and getglobal(comp1):IsShown() then
      self.standReportComp3[index] = self.standReportComp3[index] or {}
      for t, comp2 in ipairs(self.standReportComp2) do
        if 4 < t then
          local name = comp1 .. comp2
          if HasUIFrame(name) and getglobal(name):IsShown() then
            self.standReportComp3[index][name] = self.standReportComp3[index][name] or {}
            self.standReportComp3[index][name].reported = false
          end
        end
      end
    end
  end
end

function MiniWorksMainCtrl:ReadyReportData(index)
  if index then
    self.resetReportData = index
  else
    self.resetReportData = true
    self.resetReportParam = {}
  end
  threadpool:delay(5, function()
    if not getglobal("MiniWorksFrame"):IsShown() then
      return
    end
    if self.resetReportData then
      if type(self.resetReportData) == "number" then
        self:InitReportData(self.resetReportData)
        self:reportData()
      else
        self:InitReportData()
        self:reportData(0, 0, 0, 0)
      end
      self.resetReportData = false
    end
  end)
end

function MiniWorksMainCtrl:Start()
  self.view:InitTopFrame()
  self.view.root:setUpdateTime(0.05)
end

function MiniWorksMainCtrl:Refresh()
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") then
    self.define.newVersion.clickTimes = 0
    self:UpdateFreshBtnRedTagState()
  else
    self:UpdateMoreBtnRedTagState()
  end
  GetInst("MiniWorksService"):ReqMainInfo()
  if GetInst("MiniWorksService"):CheckIfCacheOverTime() or GetInst("MiniWorksService"):CheckIfMainIdsEmpty() then
    self:ReadyReportData()
    return
  end
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") then
    if self.model:GetListSize(2) == 0 then
      GetInst("MiniWorksService"):DoMainCommendRandom(2)
      GetInst("MiniWorksService"):ReqMainMaps(2, GetInst("MiniWorksService"):GetMainCommendRandom(2), {justRefresh = false})
    else
      self.view:InitCommendFrame(2)
    end
    if getglobal("MiniWorksMainListFrameChoiceCommendFrame"):IsShown() then
      getglobal("MiniWorksMainListFrameChoiceCommendFrame"):Hide()
    end
    if getglobal("MiniWorksMainListFrameConnoisseurCommendFrame"):IsShown() then
      getglobal("MiniWorksMainListFrameConnoisseurCommendFrame"):Hide()
    end
  else
    if not getglobal("MiniWorksMainListFrameChoiceCommendFrame"):IsShown() then
      getglobal("MiniWorksMainListFrameChoiceCommendFrame"):Show()
    end
    if not getglobal("MiniWorksMainListFrameConnoisseurCommendFrame"):IsShown() then
      getglobal("MiniWorksMainListFrameConnoisseurCommendFrame"):Show()
    end
    self:report_map_load_start()
    local size = 0
    for i = 1, 3 do
      size = self.model:GetListSize(i)
      if size == 0 then
        GetInst("MiniWorksService"):DoMainCommendRandom(i)
        GetInst("MiniWorksService"):ReqMainMaps(i, GetInst("MiniWorksService"):GetMainCommendRandom(i), {justRefresh = false})
      elseif self:HasShieldMap(GetInst("MiniWorksService"):GetMainCommendRandom(i)) then
        GetInst("MiniWorksService"):DoMainCommendRandom(i)
        GetInst("MiniWorksService"):ReqMainMaps(i, GetInst("MiniWorksService"):GetMainCommendRandom(i), {justRefresh = false})
      else
        self.view:InitCommendFrame(i)
      end
    end
  end
  self:ReadyReportData()
end

function MiniWorksMainCtrl:Reset()
end

function MiniWorksMainCtrl:Show()
end

function MiniWorksMainCtrl:OnShow()
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(1)
  end
end

function MiniWorksMainCtrl:Hide()
  GetInst("MiniWorksService"):ResetServiceStatus()
  self.model:SetEndTime(0)
  self.model:SetScroll(false)
  ShowLoadLoopFrame(false)
end

function MiniWorksMainCtrl:Update()
  local nowTime = AccountManager:getSvrTime()
  if self.model:CheckTime(nowTime) then
    self:LunBoLeftBtnClicked(true)
  end
end

function MiniWorksMainCtrl:UpdateUI_WaterMark()
  self.view:UpdateUI_WaterMark_UI()
end

function MiniWorksMainCtrl:RefreshLunBoFrame(centeridx, bStart, fromUI)
  self.model:SetCurPicIndex(centeridx)
  self.view:SetPic(centeridx, fromUI)
  if bStart then
    self.model:SetEndTime(AccountManager:getSvrTime() + self.define.scrollTime)
  end
end

function MiniWorksMainCtrl:JumpToH5Game()
end

function MiniWorksMainCtrl:JumpToShowMapDetail(jumpId, idx)
  local function resp(maps, idx)
    if maps and 0 < #maps then
      ShowMapDetail(maps[1], {
        fromUiLabel = 7,
        
        fromUiPart = "main_pictures_" .. idx
      })
    end
  end
  
  ReqMapInfo({jumpId}, resp, idx)
end

function MiniWorksMainCtrl:LunBoBtnClicked()
  local picList = GetInst("MiniWorksService"):GetDetailDataInfo("picInfoData", "picList")
  if not picList or #picList == 0 then
    return
  end
  local curIdx, count = self.model:GetCurPicIndex(), #picList
  local dataidx = {
    curIdx,
    curIdx % count + 1,
    (curIdx + 1) % count + 1
  }
  local btnIdx = this:GetClientID()
  local picInfo = picList[dataidx[btnIdx]]
  if picInfo then
    local jump_type = picInfo.jump_type
    local jump_id = picInfo.jump_id
    local action = picInfo.action
    local action_url = picInfo.action_url
    standReportEvent("3", "MINI_WORKSHOP_BANNER_1", "RecCard", "click", {
      slot = dataidx[btnIdx]
    })
    if action and action_url then
      global_jump_ui(action, action_url)
    elseif jump_type == 1 then
      ShowMiniWorksMapDetailByMapID(jump_id)
    elseif jump_type == 2 then
      JumpToTopic(jump_id)
    elseif jump_type == 3 then
      self:JumpToH5Game()
    elseif jump_type == 18 then
      MiniworksGotoLabel(8)
    end
    statisticsInGameToStr(41204, -1, dataidx[btnIdx])
  end
end

function MiniWorksMainCtrl:LunBoLeftBtnClicked(fromUI)
  local picList = GetInst("MiniWorksService"):GetDetailDataInfo("picInfoData", "picList")
  if not picList or #picList == 0 then
    return
  end
  local curIdx = self.model:GetCurPicIndex()
  curIdx = (curIdx + 3) % #picList
  curIdx = curIdx == 0 and 1 or curIdx
  self:RefreshLunBoFrame(curIdx, true, fromUI)
  if not fromUI then
    standReportEvent("3", "MINI_WORKSHOP_BANNER_1", "LeftPage", "click")
  end
end

function MiniWorksMainCtrl:LunBoRightBtnClicked()
  local picList = GetInst("MiniWorksService"):GetDetailDataInfo("picInfoData", "picList")
  if not picList or #picList == 0 then
    return
  end
  local curIdx = self.model:GetCurPicIndex()
  curIdx = (curIdx - 3) % #picList
  if curIdx < 0 then
    curIdx = curIdx + 1 + #picList
  end
  curIdx = curIdx == 0 and #picList or curIdx
  if curIdx < 0 then
    curIdx = #picList
  end
  if curIdx > #picList then
    curIdx = 1
  end
  self:RefreshLunBoFrame(curIdx, true)
  standReportEvent("3", "MINI_WORKSHOP_BANNER_1", "RightPage", "click")
end

function MiniWorksMainCtrl:ListItemStatusBtnClicked()
  local parentFrame = this:GetParentFrame()
  
  local function checkUI(parentFrame)
    local clientId = parentFrame:GetClientID()
    local commendType = parentFrame:GetParentFrame():GetClientID() - 1
    local listdata = GetInst("MiniWorksService"):GetMainCommendRandom(commendType)
    local owid = tonumber(listdata[clientId])
    if not owid then
      return
    end
    local maps = mapservice.mapInfoCache
    local map = maps[owid]
    if not map then
      return
    end
    if HandleGmMapCommands(map) then
      return
    end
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
    if archiveNum >= num and btnstate.buttontype == DOWNBTN_DOWNLOAD then
      if map.author_uin == uin and CanShowNotEnoughArchiveWithOperate(function()
        checkUI(parentFrame)
      end) then
        return
      end
      MessageBox(4, GetS(10))
      return
    end
    if btnstate.buttontype ~= DOWNBTN_DOWNLOAD and setReportParamsCache then
      setReportParamsCache("3", reportWorksCardName[commendType], "SinglePlayer", g_stat_game_src.game_from_workshop, {
        cid = tostring(owid)
      })
    end
    MapStatusBtnOnClick(parentFrame:GetName(), map, {
      fromUiLabel = 7,
      fromUiPart = nil,
      enter = 1,
      clientId = clientId
    }, commendType)
  end
  
  checkUI(parentFrame)
end

function MiniWorksMainCtrl:ListItemClicked()
  if self.model:IsScroll() then
    return
  end
  local clientId = this:GetClientID()
  local commendType = this:GetParentFrame():GetClientID() - 1
  local listdata = GetInst("MiniWorksService"):GetMainCommendRandom(commendType)
  local owid = tonumber(listdata[clientId])
  if not owid then
    return
  end
  standReportEvent("3", reportWorksCardName[commendType], "ChoiceMapCard", "click", {
    cid = tostring(owid),
    slot = tostring(clientId)
  })
  if setReportParamsCache then
    setReportParamsCache("3", reportWorksCardName[commendType], "ChoiceMapCard", g_stat_game_src.game_from_wrokshop_detail, {
      cid = tostring(owid)
    })
  end
  ShowMapDetailInfoPanel(commendType, owid)
end

function MiniWorksMainCtrl:RefreshBtnClicked()
  local curTime = os.time()
  if curTime > self.lastReflashBtnClickTime then
    self.lastReflashBtnClickTime = curTime
  else
    return
  end
  local id = this:GetParentFrame():GetClientID()
  local typeList = {
    [2] = "choice",
    [3] = "toyou",
    [4] = "jsj"
  }
  local strType = typeList[id] or nil
  self.define.newVersion.clickTimes = self.define.newVersion.clickTimes + 1
  self:UpdateFreshBtnRedTagState()
  local commendType = this:GetParentFrame():GetClientID() - 1
  GetInst("MiniWorksService"):DoMainCommendRandom(commendType)
  GetInst("MiniWorksService"):ReqMainMaps(commendType, GetInst("MiniWorksService"):GetMainCommendRandom(commendType), {justRefresh = true})
  statisticsInGameToStr(41201, -1, commendType)
  standReportEvent("3", reportWorksCardName[commendType], "Refresh", "click")
  self:ReadyReportData(commendType)
end

function MiniWorksMainCtrl:EnterDetail(clientId)
  local typeNames = GetInst("MiniWorksService"):GetDetailDef("commendDetail", "typeNames")
  if not if_open_gf_second_page(typeNames[clientId - 1]) then
    return false
  end
  self:ShowCommendDetailPanel(true, clientId)
  return true
end

function MiniWorksMainCtrl:EnterDetailBtnClicked()
  local clientId = this:GetParentFrame():GetClientID()
  standReportEvent("3", reportWorksCardName[clientId - 1], "More", "click")
  self:EnterDetail(clientId)
  statisticsInGameToStr(41200, -1, clientId - 1)
end

function MiniWorksMainCtrl:LoadErrorRefreshBtnClicked()
  GetInst("MiniWorksService"):ResetServiceStatus()
  GetInst("MiniWorksService"):ReqMainInfo()
end

local enterSubDetail

function MiniWorksMainCtrl:ShowCommendDetailPanel(bshow, commendtype)
  if bshow then
    local comp = {
      "-",
      "ContentComboBox",
      "RankComboBox",
      "SelectRank",
      "Return"
    }
    enterSubDetail = commendtype - 1
    GetInst("UIManager"):Open("MiniWorksCommendDetail", {
      commendtype = commendtype - 1
    })
    local strtxt = GetS(self.define.listItems[commendtype].nameID)
    ShowMiniWorksMainDetail(true, strtxt)
    for _, value in ipairs(comp) do
      standReportEvent("3", reportWorksCardName[3 + commendtype - 1], value, "view")
    end
  else
    GetInst("UIManager"):Close("MiniWorksCommendDetail")
    if enterSubDetail then
      standReportEvent("3", reportWorksCardName[3 + enterSubDetail], "Return", "click")
    end
    ShowMiniWorksMainDetail(false)
  end
end

function MiniWorksMainCtrl:OnNotifyLoadError(bShow)
  if getglobal("MiniWorksFrame"):IsShown() then
    self.view:ShowErrorFrame(bShow)
  end
end

function MiniWorksMainCtrl:OnNotifyLoadDetailComplete(commendType, init)
  if getglobal("MiniWorksFrame"):IsShown() then
    if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") then
      if commendType == 2 then
        local size = self.view:InitCommendFrame(commendType)
        if not init then
          self.model:SetListSize(commendType, size)
        end
      end
    else
      local size = self.view:InitCommendFrame(commendType)
      if not init then
        self.model:SetListSize(commendType, size)
      end
    end
  end
end

function MiniWorksMainCtrl:OnScrollPosition()
  self.model:SetScroll(true)
  if self.resetReportData then
    if type(self.resetReportData) == "number" then
      self:InitReportData(self.resetReportData)
    else
      self:InitReportData()
    end
    self.resetReportData = false
  end
  self:reportData(arg1, arg2, arg3, arg4)
end

function MiniWorksMainCtrl:MoreBtnOnClick()
  local id = this:GetParentFrame():GetClientID()
  local typeList = {
    [2] = "choice",
    [3] = "toyou",
    [4] = "jsj"
  }
  local strType = typeList[id] or nil
  if strType then
    self.model:SetMoreBtnRedTagStateByType(strType)
    self:UpdateMoreBtnRedTagState()
  end
  SaveShieldMaps2Local()
  local clientId = this:GetParentFrame():GetClientID()
  standReportEvent("3", reportWorksCardName[clientId - 1], "More2", "click")
  self:EnterDetail(clientId)
  statisticsInGameToStr(41205, -1, clientId - 1)
end

function MiniWorksMainCtrl:SeeAllBtnOnClick()
  local clientId = this:GetParentFrame():GetClientID()
  standReportEvent("3", reportWorksCardName[clientId - 1], "More1", "click")
  self:EnterDetail(clientId)
  statisticsInGameToStr(41206, -1, clientId - 1)
end

function MiniWorksMainCtrl:UpdateMoreBtnRedTagState()
  local typeList = {
    {strType = "choice", state = true},
    {strType = "toyou", state = true},
    {strType = "jsj", state = false}
  }
  for i = 1, #typeList do
    local strType = typeList[i].strType
    local state = self.model:GetMoreBtnRedTagStateByType(strType)
    self.view:UpdateMoreBtnRedTagState(strType, state)
  end
end

function MiniWorksMainCtrl:UpdateFreshBtnRedTagState()
  local typeList = {
    {strType = "choice", state = true},
    {strType = "toyou", state = true},
    {strType = "jsj", state = false}
  }
  for i = 1, #typeList do
    local strType = typeList[i].strType
    if self.define.newVersion.clickTimes < 5 then
      self.view:UpdateRefreshBtnedTagState(strType, true)
    else
      self.view:UpdateRefreshBtnedTagState(strType, false)
    end
  end
end

function MiniWorksMainCtrl:setReqMapTime(time)
  self.mReqMapTime_r = time
end

function MiniWorksMainCtrl:getReqMapTime()
  return self.mReqMapTime_r
end

function MiniWorksMainCtrl:plusCreatedMapCount()
  self.mCreatedMapCount_r = self.mCreatedMapCount_r + 1
end

function MiniWorksMainCtrl:report_map_load_start()
  self.mNeedCreateMapCount_r = 20
  self:setReqMapTime(os.time())
  self.mCreatedMapCount_r = 0
  standReportEvent(GameEnum.eTestReprotTag.eWorks_Home .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active", {
    standby1 = {
      label = GameEnum.eMiniWorksLable.eHome
    }
  })
  ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Home .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_start", "active")
end

function MiniWorksMainCtrl:report_map_load_success()
  local reqMapTime = self:getReqMapTime()
  if reqMapTime then
    local reqMapDuration = os.time() - reqMapTime
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Home .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = self.mCreatedMapCount_r,
        label = GameEnum.eMiniWorksLable.eHome
      }
    })
    ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eWorks_Home .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_success", "active")
    self:setReqMapTime(nil)
    self.mCreatedMapCount_r = 0
  end
end

function MiniWorksMainCtrl:report_map_load_interrupt()
  local reqMapTime = self:getReqMapTime()
  if reqMapTime then
    local reqMapDuration = os.time() - reqMapTime
    standReportEvent(GameEnum.eTestReprotTag.eWorks_Home .. "3", "MINI_WORKSHOP_CONTAINER_1", "load_interrupt", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = self.mCreatedMapCount_r,
        label = GameEnum.eMiniWorksLable.eHome
      }
    })
    self:setReqMapTime(nil)
    self.mCreatedMapCount_r = 0
  end
end

function MiniWorksMainCtrl:HasShieldMap(curMaps)
  local shieldMaps = getkv("MapShield") or {}
  if #shieldMaps <= 0 then
    return false
  end
  for i = 1, #curMaps do
    for j = 1, #shieldMaps do
      if tostring(curMaps[i]) == tostring(shieldMaps[j].value) then
        return true
      end
    end
  end
  return false
end

function MiniWorksMainCtrl:MapShieldBtnClicked()
  local parentFrame = this:GetParentFrame()
  local clientId = parentFrame:GetClientID()
  local commendType = parentFrame:GetParentFrame():GetClientID() - 1
  local listdata = GetInst("MiniWorksService"):GetMainCommendRandom(commendType)
  local mapID = tonumber(listdata[clientId])
  if not mapID then
    return
  end
  local maps = mapservice.mapInfoCache
  local map = maps[mapID]
  if not map then
    return
  end
  self.curParentFrameName = parentFrame:GetName()
  self.curCommendType = commendType
  local param = {}
  param.label = map.label
  param.mapID = mapID
  param.author = map.author_name
  GetInst("MiniUIManager"):OpenUI("shieldFrame", "miniui/miniworld/mapShield", "MapShieldAutoGen", param)
end

function MiniWorksMainCtrl:GetCommendType()
  return self.curCommendType
end

function MiniWorksMainCtrl:CancleMapShield_OnClick()
  local parentFrame = this:GetParentFrame()
  local clientId = parentFrame:GetClientID()
  local commendType = parentFrame:GetParentFrame():GetClientID() - 1
  local listdata = GetInst("MiniWorksService"):GetMainCommendRandom(commendType)
  local mapID = tonumber(listdata[clientId])
  local mapShieldCacheList = GetMapShieldCacheList() or {}
  for i = 1, #mapShieldCacheList do
    if tostring(mapID) == tostring(mapShieldCacheList[i].value) then
      table.remove(mapShieldCacheList, i)
      break
    end
  end
  self:HideShieldCover(parentFrame:GetName())
  standReportEvent("3", reportWorksCardName[commendType], "map_dislike_cancel", "click", {cid = mapID})
end

function MiniWorksMainCtrl:ShowShieldCover(shieldReason)
  self.view:ShowShieldCover(self.curParentFrameName, shieldReason)
end

function MiniWorksMainCtrl:HideShieldCover(parentFrameName)
  self.view:HideShieldCover(parentFrameName)
end
