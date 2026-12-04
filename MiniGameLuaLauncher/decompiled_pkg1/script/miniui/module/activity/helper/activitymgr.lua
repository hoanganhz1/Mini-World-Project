local ActivityMgr = Class("ActivityMgr")
local instance

function ActivityMgr:GetInst()
  if instance == nil then
    instance = ClassList.ActivityMgr.instance()
  end
  return instance
end

function ActivityMgr:Init()
  self.define = {}
  self.define.homepageActBoxName = "MiniLobbyFrameTopActivityRoomBox"
  self.define.homepageTopName = "MiniLobbyFrameTop"
  self.define.actLocalCfgs = GetInst("ActLocalCfg"):GetActLocalCfg()
  self.define.actInvalidIds = {
    4,
    7,
    8,
    16,
    18,
    19,
    20,
    21,
    22,
    23,
    26,
    27,
    28,
    30,
    31,
    32,
    33,
    34,
    35,
    36,
    38,
    41,
    42,
    43,
    45,
    47,
    77,
    57,
    56,
    55,
    54,
    53,
    52,
    50
  }
  self.isInited = false
  self.timeLimitedActCfgs = {}
  self.stationaryActCfgs = {}
  self.curShowActCount = 0
  self.maxShowActCount = 8
  self.show_timeLimitedActCfgs = {}
  self.activityCount = 0
  self.define.activityBoxWidth = 100
  self.define.activityItemWidth = 64
  self.define.activityBtnOffsetX = 20
  self.timeLimitedActBtnCount = 0
  self:RegisterEvents()
end

function ActivityMgr:InitActBtns(callback)
  if self.isInited then
    return
  end
  self.isInited = true
  
  local function initTimeLimitedActBtn(aActEntryCfg)
    local parentName = self.define.homepageActBoxName
    local btnName = self:GetActBtnNameById(aActEntryCfg.baseInfo.id)
    if not getglobal(btnName) then
      local btn = UIFrameMgr:CreateFrameByTemplate("Button", btnName, "TimeLimitedActTemplate", parentName)
      if btn then
        btn:Hide()
        btn:SetClientID(aActEntryCfg.baseInfo.id)
      end
    end
  end
  
  local function initTimeLimitedBtns(actCfg)
    if actCfg and actCfg.activity and actCfg.activity.timeLimitedActEntrys and actCfg.activity.timeLimitedActEntrys.list then
      local timeLimitedActEntryCfg = actCfg.activity.timeLimitedActEntrys.list
      for i = 1, #timeLimitedActEntryCfg do
        local aActEntryCfg = timeLimitedActEntryCfg[i]
        if aActEntryCfg.baseInfo.start_time then
          aActEntryCfg.baseInfo.start_time = aActEntryCfg.baseInfo.start_time / 1000
        end
        if aActEntryCfg.baseInfo.end_time then
          aActEntryCfg.baseInfo.end_time = aActEntryCfg.baseInfo.end_time / 1000
        end
        if check_apiid_ver_conditions(aActEntryCfg.baseInfo) then
          if aActEntryCfg.ctrlInfo and aActEntryCfg.ctrlInfo.list and #aActEntryCfg.ctrlInfo.list > 0 then
            if GetInst("VisualCfgMgr"):SwitchCheck(aActEntryCfg.ctrlInfo) and not self:IsSameAct(aActEntryCfg.baseInfo.id) then
              initTimeLimitedActBtn(aActEntryCfg)
              table.insert(self.timeLimitedActCfgs, aActEntryCfg)
            end
          else
            aActEntryCfg.ctrlInfo = {}
            aActEntryCfg.ctrlInfo.list = {}
            ctrlInfo1 = {
              key = "start_time",
              value = aActEntryCfg.baseInfo.start_time
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo1)
            ctrlInfo2 = {
              key = "end_time",
              value = aActEntryCfg.baseInfo.end_time
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo2)
            ctrlInfo3 = {
              key = "version_min",
              value = aActEntryCfg.baseInfo.version_min
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo3)
            ctrlInfo4 = {
              key = "version_max",
              value = aActEntryCfg.baseInfo.version_max
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo4)
            ctrlInfo5 = {
              key = "apiids",
              value = aActEntryCfg.baseInfo.apiids
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo5)
            ctrlInfo6 = {
              key = "apiids_no",
              value = aActEntryCfg.baseInfo.apiids_no
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo6)
            ctrlInfo7 = {
              key = "userPkgs",
              value = aActEntryCfg.baseInfo.userPkgs
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo7)
            ctrlInfo8 = {
              key = "noUserPkgs",
              value = aActEntryCfg.baseInfo.noUserPkgs
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo8)
            initTimeLimitedActBtn(aActEntryCfg)
            table.insert(self.timeLimitedActCfgs, aActEntryCfg)
          end
        end
      end
    end
  end
  
  local function initStationaryActBtn(aActEntryCfg)
    local parentName = self.define.homepageTopName
    local btnName = self:GetActBtnNameById(aActEntryCfg.baseInfo.id)
    if not getglobal(btnName) then
      local btn = UIFrameMgr:CreateFrameByTemplate("Button", btnName, "StationaryActTemplate", parentName)
      if btn then
        btn:Hide()
        btn:SetFrameLevel(3000)
        btn:SetClientID(aActEntryCfg.baseInfo.id)
      end
    end
  end
  
  local function initStationaryBtns(actCfg)
    if actCfg and actCfg.activity and actCfg.activity.stationaryActEntrys and actCfg.activity.stationaryActEntrys.list then
      local stationaryActEntryCfg = actCfg.activity.stationaryActEntrys.list
      for i = 1, #stationaryActEntryCfg do
        local aActEntryCfg = stationaryActEntryCfg[i]
        aActEntryCfg.ctrlInfo.isExtLink = aActEntryCfg.baseInfo.isExtLink
        if GetInst("VisualCfgMgr"):SwitchCheck(aActEntryCfg.ctrlInfo) and not self:IsSameAct(aActEntryCfg.baseInfo.id) then
          initStationaryActBtn(aActEntryCfg)
          table.insert(self.stationaryActCfgs, aActEntryCfg)
        end
      end
    end
  end
  
  local function initBtns(cfg)
    initTimeLimitedBtns(cfg)
    initStationaryBtns(cfg)
    if callback then
      callback()
    end
  end
  
  local cfg = GetInst("VisualCfgMgr"):GetCfg("activity")
  if cfg then
    initBtns(cfg)
  else
    GetInst("VisualCfgMgr"):ReqCfgMd5List(function()
      GetInst("VisualCfgMgr"):ReqCfg("activity", function(code, ret)
        if code == 0 then
          initBtns(ret)
        end
      end)
    end)
  end
end

function ActivityMgr:InitActBtns_New(callback)
  if self.isInited then
    return
  end
  self.isInited = true
  
  local function initTimeLimitedActBtn(aActEntryCfg, idx)
    local actBtn = self:GetActBtnById(aActEntryCfg.baseInfo.id)
    if tolua.isnull(actBtn) then
      self:CreateActBtn(aActEntryCfg.baseInfo.id, idx, aActEntryCfg.baseInfo.http)
    end
  end
  
  local function initTimeLimitedBtns(actCfg)
    if actCfg and actCfg.activity and actCfg.activity.timeLimitedActEntrys and actCfg.activity.timeLimitedActEntrys.list then
      local timeLimitedActEntryCfg = actCfg.activity.timeLimitedActEntrys.list
      for i = 1, #timeLimitedActEntryCfg do
        local aActEntryCfg = timeLimitedActEntryCfg[i]
        if aActEntryCfg.baseInfo.start_time then
          aActEntryCfg.baseInfo.start_time = aActEntryCfg.baseInfo.start_time / 1000
        end
        if aActEntryCfg.baseInfo.end_time then
          aActEntryCfg.baseInfo.end_time = aActEntryCfg.baseInfo.end_time / 1000
        end
        if check_apiid_ver_conditions(aActEntryCfg.baseInfo) then
          if aActEntryCfg.ctrlInfo and aActEntryCfg.ctrlInfo.list and #aActEntryCfg.ctrlInfo.list > 0 then
            if GetInst("VisualCfgMgr"):SwitchCheck(aActEntryCfg.ctrlInfo) and not self:IsSameAct(aActEntryCfg.baseInfo.id) then
              initTimeLimitedActBtn(aActEntryCfg, i)
              table.insert(self.timeLimitedActCfgs, aActEntryCfg)
            end
          else
            aActEntryCfg.ctrlInfo = {}
            aActEntryCfg.ctrlInfo.list = {}
            ctrlInfo1 = {
              key = "start_time",
              value = aActEntryCfg.baseInfo.start_time
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo1)
            ctrlInfo2 = {
              key = "end_time",
              value = aActEntryCfg.baseInfo.end_time
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo2)
            ctrlInfo3 = {
              key = "version_min",
              value = aActEntryCfg.baseInfo.version_min
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo3)
            ctrlInfo4 = {
              key = "version_max",
              value = aActEntryCfg.baseInfo.version_max
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo4)
            ctrlInfo5 = {
              key = "apiids",
              value = aActEntryCfg.baseInfo.apiids
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo5)
            ctrlInfo6 = {
              key = "apiids_no",
              value = aActEntryCfg.baseInfo.apiids_no
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo6)
            ctrlInfo7 = {
              key = "userPkgs",
              value = aActEntryCfg.baseInfo.userPkgs
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo7)
            ctrlInfo8 = {
              key = "noUserPkgs",
              value = aActEntryCfg.baseInfo.noUserPkgs
            }
            table.insert(aActEntryCfg.ctrlInfo.list, ctrlInfo8)
            initTimeLimitedActBtn(aActEntryCfg, i)
            table.insert(self.timeLimitedActCfgs, aActEntryCfg)
          end
        end
      end
    end
  end
  
  local function initStationaryActBtn(aActEntryCfg, idx)
    local actBtn = self:GetActBtnById(aActEntryCfg.baseInfo.id)
    if tolua.isnull(actBtn) then
      self:CreateActBtn(aActEntryCfg.baseInfo.id, idx, aActEntryCfg.baseInfo.http)
    end
  end
  
  local function initStationaryBtns(actCfg)
    if actCfg and actCfg.activity and actCfg.activity.stationaryActEntrys and actCfg.activity.stationaryActEntrys.list then
      local stationaryActEntryCfg = actCfg.activity.stationaryActEntrys.list
      for i = 1, #stationaryActEntryCfg do
        local aActEntryCfg = stationaryActEntryCfg[i]
        aActEntryCfg.ctrlInfo.isExtLink = aActEntryCfg.baseInfo.isExtLink
        if GetInst("VisualCfgMgr"):SwitchCheck(aActEntryCfg.ctrlInfo) and not self:IsSameAct(aActEntryCfg.baseInfo.id) then
          initStationaryActBtn(aActEntryCfg, i)
          table.insert(self.stationaryActCfgs, aActEntryCfg)
        end
      end
    end
  end
  
  local function initBtns(cfg)
    initTimeLimitedBtns(cfg)
    initStationaryBtns(cfg)
    if callback then
      callback()
    end
  end
  
  local cfg = GetInst("VisualCfgMgr"):GetCfg("activity")
  if cfg then
    initBtns(cfg)
  else
    GetInst("VisualCfgMgr"):ReqCfgMd5List(function()
      GetInst("VisualCfgMgr"):ReqCfg("activity", function(code, ret)
        if code == 0 then
          initBtns(ret)
        end
      end)
    end)
  end
end

function ActivityMgr:ShowActBtns()
  self.show_timeLimitedActCfgs = self:GetTimeLimitedActBtnsCfg()
  self:RefreshActivityBoxSize()
  self:ShowTimeLimitedActBtns_New()
  self:ShowStationaryActBtns_New()
end

function ActivityMgr:ShowTimeLimitedActBtns()
  local weightTempActCfgs = deep_copy_table(self.timeLimitedActCfgs)
  
  local function weightSortFunc(list)
    local len = #list
    for i = 1, len do
      for j = 1, len - i do
        if list[j + 1].baseInfo.weight < list[j].baseInfo.weight then
          local t = list[j + 1]
          list[j + 1] = list[j]
          list[j] = t
        end
      end
    end
  end
  
  table.sort(weightTempActCfgs, weightSortFunc)
  local weightActCfgs = {}
  self.curShowActCount = self:GetCurStationaryActShowCount()
  for i = 1, #weightTempActCfgs do
    local aActEntryCfg = weightTempActCfgs[i]
    if not self:CheckShowActCountLimited() and self:CheckSpecialActCanShow(aActEntryCfg.baseInfo.id) then
      self.curShowActCount = self.curShowActCount + 1
      table.insert(weightActCfgs, aActEntryCfg)
    else
      local btnName = self:GetActBtnNameById(aActEntryCfg.baseInfo.id)
      local btn = getglobal(btnName)
      if btn then
        btn:Hide()
      end
    end
  end
  local timeLimitedActCfgs = {}
  for i = 1, #self.timeLimitedActCfgs do
    for j = 1, #weightActCfgs do
      if self.timeLimitedActCfgs[i].baseInfo.id == weightActCfgs[j].baseInfo.id then
        table.insert(timeLimitedActCfgs, self.timeLimitedActCfgs[i])
        break
      end
    end
  end
  local parentName = self.define.homepageActBoxName
  if self.curShowActCount > 0 then
    local offsetX = -8
    local offsetY = -15
    for i = 1, #timeLimitedActCfgs do
      local aActEntryCfg = timeLimitedActCfgs[i]
      local btnName = self:GetActBtnNameById(aActEntryCfg.baseInfo.id)
      local btn = getglobal(btnName)
      if btn then
        if not btn:IsShown() then
          btn:Show()
        end
        btn:SetPoint("right", parentName, "right", offsetX, offsetY)
        offsetX = offsetX - 75
        if aActEntryCfg.baseInfo.icon and aActEntryCfg.baseInfo.icon ~= "" then
          getglobal(btn:GetName() .. "Icon"):Show()
          DownloadPicAndSet(getglobal(btn:GetName() .. "Icon"), aActEntryCfg.baseInfo.icon)
        else
          getglobal(btn:GetName() .. "Icon"):Hide()
        end
        if aActEntryCfg.baseInfo.name then
          getglobal(btn:GetName() .. "Name"):Show()
          getglobal(btn:GetName() .. "Name"):SetText(aActEntryCfg.baseInfo.name)
        else
          getglobal(btn:GetName() .. "Name"):Hide()
        end
        self:ShowRedPointById(aActEntryCfg.baseInfo.id)
      end
    end
  else
    getglobal(parentName):Hide()
  end
  local curTimeLimitActCount = self.curShowActCount - self:GetCurStationaryActShowCount()
  getglobal(parentName):SetSize(30 + 75 * curTimeLimitActCount, 36)
end

function ActivityMgr:ShowStationaryActBtns()
  local stationaryActCfgs = {}
  for i = 1, #self.stationaryActCfgs do
    local aActEntryCfg = self.stationaryActCfgs[i]
    if self:GetStationaryActIsShow(aActEntryCfg.baseInfo.id) then
      table.insert(stationaryActCfgs, aActEntryCfg)
    else
      local btnName = self:GetActBtnNameById(aActEntryCfg.baseInfo.id)
      local btn = getglobal(btnName)
      if btn then
        btn:Hide()
      end
    end
  end
  local parentName = self.define.homepageActBoxName
  local offsetX = -10
  local offsetY = -15
  for i = 1, #stationaryActCfgs do
    local aActEntryCfg = stationaryActCfgs[i]
    local btnName = self:GetActBtnNameById(aActEntryCfg.baseInfo.id)
    local btn = getglobal(btnName)
    if btn then
      if not btn:IsShown() then
        btn:Show()
      end
      btn:SetPoint("right", parentName, "left", offsetX, offsetY)
      offsetX = offsetX - 75
      if aActEntryCfg.baseInfo.icon and aActEntryCfg.baseInfo.icon ~= "" then
        getglobal(btn:GetName() .. "Icon"):Show()
        DownloadPicAndSet(getglobal(btn:GetName() .. "Icon"), aActEntryCfg.baseInfo.icon)
      else
        getglobal(btn:GetName() .. "Icon"):Hide()
      end
      if aActEntryCfg.baseInfo.name then
        getglobal(btn:GetName() .. "Name"):Show()
        getglobal(btn:GetName() .. "Name"):SetText(aActEntryCfg.baseInfo.name)
      else
        getglobal(btn:GetName() .. "Name"):Hide()
      end
      self:ShowRedPointById(aActEntryCfg.baseInfo.id)
    end
  end
end

function ActivityMgr:RefreshActBtns(isViewReport)
  local function show()
    if isViewReport then
      for i = 1, #self.timeLimitedActCfgs do
        local aActEntryCfg = self.timeLimitedActCfgs[i]
        
        aActEntryCfg.isViewReport = true
      end
      for i = 1, #self.stationaryActCfgs do
        local aActEntryCfg = self.stationaryActCfgs[i]
        aActEntryCfg.isViewReport = true
      end
    end
    self:ShowActBtns()
  end
  
  if g_game_userPkgsRsped then
    if not self.isInited then
      self:InitActBtns_New(show)
    else
      show()
    end
  end
end

function ActivityMgr:CheckShowActCountLimited()
  return self.curShowActCount >= self.maxShowActCount
end

function ActivityMgr:CheckSpecialActCanShow(actId)
  if actId and 0 < actId then
    local singleActMgr = self:GetActMgrById(actId)
    if singleActMgr and singleActMgr.CheckActCanShow then
      return singleActMgr:CheckActCanShow(actId)
    else
      return true
    end
  else
    return true
  end
end

function ActivityMgr:GetReportParam(actId)
  local param = {}
  if actId == 29 then
    param.standby2 = getkv("miniVipBtn_click_uin" .. AccountManager:getUin()) and 0 or 1
  elseif actId == 46 then
    param.standby2 = getkv("newyearbtnclick") and 0 or 1
  elseif 61 <= actId and actId <= 65 then
    if GetInst("JumpToMapInterface"):CheckRedtag(actId) then
      param.standby2 = 1
    else
      param.standby2 = 0
    end
  else
    local singleActMgr = self:GetActMgrById(actId)
    if singleActMgr and singleActMgr.GetActReportParam then
      param = singleActMgr:GetActReportParam(actId)
    end
  end
  return param
end

function ActivityMgr:ReportActData(actId, event)
  local reportId = self.define.actLocalCfgs[actId] and self.define.actLocalCfgs[actId].reportId
  if reportId then
    local reportParam = {
      standby1 = self:GetActNameById(actId)
    }
    local extraReportParam = self:GetReportParam(actId)
    if extraReportParam then
      for k, v in pairs(extraReportParam) do
        if k ~= "standby1" then
          reportParam[k] = v
        end
      end
    end
    MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TELESCOPICLIST_1", reportId, event, reportParam)
  end
end

function ActivityMgr:ShowTimeLimitActBtn()
  local actId = this:GetClientID()
  if self:GetActIsValid(actId) then
    local aActCfg = self:GetActCfgById(actId)
    if aActCfg and aActCfg.isViewReport then
      aActCfg.isViewReport = false
      self:ReportActData(actId, "view")
    end
    self:ShowRedPointById(actId)
    self:ShowTimeLimitActBtnEx(actId)
  end
end

function ActivityMgr:ClickTimeLimitActBtn()
  local actId = this:GetClientID()
  if self:GetActIsValid(actId) then
    self:ReportActData(actId, "click")
    local aActCtrlInfo = self:GetActCtrlInfoById(actId)
    if aActCtrlInfo.start_time and not getkv("activity" .. actId .. aActCtrlInfo.start_time) then
      setkv("activity" .. actId .. aActCtrlInfo.start_time, true)
    end
    local nowTime = getServerTime()
    setkv("activity" .. actId .. "time", nowTime, "activity" .. actId, AccountManager:getUin())
    self:ShowRedPointById(actId)
    local jumpId = self.define.actLocalCfgs[actId] and self.define.actLocalCfgs[actId].jumpId
    if g_jump_ui_switch[jumpId] then
      g_jump_ui_switch[jumpId]()
    end
    self:ClickTimeLimitActBtnEx(actId)
  else
    ShowGameTips("\230\151\160\230\149\136\230\147\141\228\189\156\239\188\140\230\180\187\229\138\168\229\183\178\228\184\139\231\186\191")
  end
end

function ActivityMgr:ShowTimeLimitActBtnEx(actId)
  if actId == 29 then
    GetInst("MembersSysMgr"):ShowAct()
  elseif actId == 40 then
    GetInst("LimitRechargeDataMgr"):ReqConfig()
    GetInst("LimitRechargeDataMgr"):OnLobbyShow()
  elseif actId == 46 then
    GetInst("NewYearMapInterface"):RefreshBtnRedTag(this:GetName())
  elseif actId == 48 then
    GetInst("SkinCollectManager"):CheckRedtag()
  elseif actId == 49 then
    GetInst("AggActInterface"):OnBtnShow()
  elseif 61 <= actId and actId <= 65 then
    GetInst("JumpToMapInterface"):RefreshBtnRedtag(actId, this:GetName())
  else
    local singleActMgr = self:GetActMgrById(actId)
    if singleActMgr and singleActMgr.ShowAct then
      singleActMgr:ShowAct(actId)
    end
  end
end

function ActivityMgr:ClickTimeLimitActBtnEx(actId)
  if actId == 29 then
    GetInst("MembersSysMgr"):ClickAct()
  elseif actId == 46 then
    GetInst("NewYearMapInterface"):OpenMainUI()
    GetInst("NewYearMapInterface"):ClickBtnRedTag()
  elseif 61 <= actId and actId <= 65 then
    GetInst("JumpToMapInterface"):JumpToMapByActID(actId)
  else
    local singleActMgr = self:GetActMgrById(actId)
    if singleActMgr and singleActMgr.ClickAct then
      singleActMgr:ClickAct(actId)
    end
  end
end

function ActivityMgr:ShowStationaryActBtn()
  local actId = this:GetClientID()
  if self:GetActIsValid(actId) then
    local singleActMgr = self:GetActMgrById(actId)
    if singleActMgr and singleActMgr.ShowAct then
      singleActMgr:ShowAct(actId)
    end
  end
end

function ActivityMgr:ClickStationaryActBtn()
  local actId = this:GetClientID()
  if self:GetActIsValid(actId) then
    local singleActMgr = self:GetActMgrById(actId)
    if singleActMgr and singleActMgr.ClickAct then
      singleActMgr:ClickAct(actId)
    end
  else
    ShowGameTips("\230\151\160\230\149\136\230\147\141\228\189\156\239\188\140\230\180\187\229\138\168\229\183\178\228\184\139\231\186\191")
  end
end

function ActivityMgr:ShowRedPointById(actId)
  local redPointCanShow = false
  local singleActMgr = self:GetActMgrById(actId)
  if singleActMgr and singleActMgr.IsContinueRedPointShow then
    return
  end
  if singleActMgr and singleActMgr.CheckActRedPointCanShow then
    redPointCanShow = singleActMgr:CheckActRedPointCanShow(actId)
  else
    local aActCtrlInfo = self:GetActCtrlInfoById(actId)
    if aActCtrlInfo then
      local nowTime = getServerTime()
      local lastTime = getkv("activity" .. actId .. "time", "activity" .. actId, AccountManager:getUin()) or 0
      local aActBaseInfo = self:GetActBaseInfoById(actId)
      local cd
      if aActBaseInfo.cd then
        cd = tonumber(aActBaseInfo.cd)
      else
        cd = tonumber(aActCtrlInfo.cd)
      end
      local toggle = tonumber(aActCtrlInfo.red_dot_toggle)
      if toggle then
        if toggle ~= 0 and aActCtrlInfo.start_time and not getkv("activity" .. actId .. aActCtrlInfo.start_time) then
          redPointCanShow = true
        end
      elseif cd and cd <= nowTime - lastTime then
        redPointCanShow = true
      end
    end
  end
  local btnName = self:GetActBtnNameById(actId)
  if btnName then
    if redPointCanShow then
      getglobal(btnName .. "RedTag"):Show()
    else
      getglobal(btnName .. "RedTag"):Hide()
    end
  else
    getglobal(btnName .. "RedTag"):Hide()
  end
end

function ActivityMgr:IsSameAct(actId)
  for i = 1, #self.timeLimitedActCfgs do
    if self.timeLimitedActCfgs[i].baseInfo.id == actId then
      return true
    end
  end
  for i = 1, #self.stationaryActCfgs do
    if self.stationaryActCfgs[i].baseInfo.id == actId then
      return true
    end
  end
  return false
end

function ActivityMgr:GetActMgrById(actId)
  local mgrName = self.define.actLocalCfgs[actId] and self.define.actLocalCfgs[actId].mgrName or nil
  if mgrName then
    return GetInst(mgrName)
  else
    return nil
  end
end

function ActivityMgr:GetActCfgById(actId)
  for i = 1, #self.timeLimitedActCfgs do
    if self.timeLimitedActCfgs[i].baseInfo.id == actId then
      return self.timeLimitedActCfgs[i]
    end
  end
  for i = 1, #self.stationaryActCfgs do
    if self.stationaryActCfgs[i].baseInfo.id == actId then
      return self.stationaryActCfgs[i]
    end
  end
  return nil
end

function ActivityMgr:GetActNameById(actId)
  local actionConfig = self:GetActCfgById(actId)
  local name
  if actionConfig and actionConfig.baseInfo and actionConfig.baseInfo.name then
    name = actionConfig.baseInfo.name
  end
  return name
end

function ActivityMgr:GetActBtnNameById(actId)
  local btnName
  if actId and 0 < actId then
    btnName = self.define.homepageActBoxName .. "Act" .. actId .. "Btn"
  end
  return btnName
end

function ActivityMgr:GetActBaseInfoById(actId)
  local baseInfo
  if actId and 0 < actId then
    local actCfg = self:GetActCfgById(actId)
    if actCfg then
      baseInfo = actCfg.baseInfo
    end
  end
  return baseInfo
end

function ActivityMgr:GetActCtrlInfoById(actId)
  local ctrlInfo = {}
  if actId and 0 < actId then
    local actCfg = self:GetActCfgById(actId)
    if actCfg and actCfg.ctrlInfo and actCfg.ctrlInfo.list then
      for i = 1, #actCfg.ctrlInfo.list do
        local aCtrlInfo = actCfg.ctrlInfo.list[i]
        ctrlInfo[aCtrlInfo.key] = aCtrlInfo.value
      end
    end
  end
  return ctrlInfo
end

function ActivityMgr:GetStationaryActIsShow(actId)
  local singleActMgr = self:GetActMgrById(actId)
  if singleActMgr and singleActMgr.CheckActCanShow and singleActMgr:CheckActCanShow(actId) then
    return true
  end
  return false
end

function ActivityMgr:GetCurStationaryActShowCount()
  local curShowCount = 0
  for k, v in pairs(self.define.actLocalCfgs) do
    if 1000 < k then
      local singleActMgr = self:GetActMgrById(k)
      if singleActMgr and singleActMgr.CheckActCanShow and singleActMgr:CheckActCanShow(k) then
        curShowCount = curShowCount + 1
      end
    end
  end
  return curShowCount
end

function ActivityMgr:ReqActCfgById(actId, callback)
  if actId then
    if self:GetActIsValid(actId) then
      local key = "Act_" .. actId
      GetInst("VisualCfgMgr"):ReqCfg(key, function(code, ret)
        callback(code, ret)
      end)
    else
      ShowGameTips("\230\151\160\230\149\136\230\147\141\228\189\156\239\188\140\230\180\187\229\138\168\229\183\178\228\184\139\231\186\191")
    end
  else
    callback(-1, nil)
  end
end

function ActivityMgr:GetActIsValid(actId)
  local isValid = true
  if not actId then
    isValid = false
  elseif type(actId) == "number" then
    for i = 1, #self.define.actInvalidIds do
      if self.define.actInvalidIds[i] == actId then
        isValid = false
        break
      end
    end
  end
  return isValid
end

function ActivityMgr:ShowRedPointById_New(actId)
  local redPointCanShow = false
  local singleActMgr = self:GetActMgrById(actId)
  if singleActMgr and singleActMgr.IsContinueRedPointShow then
    return
  end
  if singleActMgr and singleActMgr.CheckActRedPointCanShow then
    redPointCanShow = singleActMgr:CheckActRedPointCanShow(actId)
  else
    local aActCtrlInfo = self:GetActCtrlInfoById(actId)
    if aActCtrlInfo then
      local nowTime = getServerTime()
      local lastTime = getkv("activity" .. actId .. "time", "activity" .. actId, AccountManager:getUin()) or 0
      local aActBaseInfo = self:GetActBaseInfoById(actId)
      local cd
      if aActBaseInfo.cd then
        cd = tonumber(aActBaseInfo.cd)
      else
        cd = tonumber(aActCtrlInfo.cd)
      end
      local toggle = tonumber(aActCtrlInfo.red_dot_toggle)
      if toggle then
        if toggle ~= 0 and aActCtrlInfo.start_time and not getkv("activity" .. actId .. aActCtrlInfo.start_time) then
          redPointCanShow = true
        end
      elseif cd and cd <= nowTime - lastTime then
        redPointCanShow = true
      end
    end
  end
  return redPointCanShow
end

function ActivityMgr:ClickTimeLimitActBtn_New(actId, index, jmpContent)
  if self:GetActIsValid(actId) then
    self:ReportActData_New(actId, "click", index)
    local aActCtrlInfo = self:GetActCtrlInfoById(actId)
    if aActCtrlInfo.start_time and not getkv("activity" .. actId .. aActCtrlInfo.start_time) then
      setkv("activity" .. actId .. aActCtrlInfo.start_time, true)
    end
    local nowTime = getServerTime()
    setkv("activity" .. actId .. "time", nowTime, "activity" .. actId, AccountManager:getUin())
    local jumpId = self.define.actLocalCfgs[actId] and self.define.actLocalCfgs[actId].jumpId
    if g_jump_ui_switch[jumpId] then
      if jumpId == 1038 and jmpContent then
        g_jump_ui_switch[jumpId](jmpContent)
      else
        g_jump_ui_switch[jumpId]()
      end
    end
    self:ClickTimeLimitActBtnEx(actId)
  else
    ShowGameTips("\230\151\160\230\149\136\230\147\141\228\189\156\239\188\140\230\180\187\229\138\168\229\183\178\228\184\139\231\186\191")
  end
end

function ActivityMgr:ClickStationaryActBtn_New(actId, index)
  if self:GetActIsValid(actId) then
    self:ReportActData_New(actId, "click", index)
    local singleActMgr = self:GetActMgrById(actId)
    if singleActMgr and singleActMgr.ClickAct then
      singleActMgr:ClickAct(actId)
    end
  else
    ShowGameTips("\230\151\160\230\149\136\230\147\141\228\189\156\239\188\140\230\180\187\229\138\168\229\183\178\228\184\139\231\186\191")
  end
end

function ActivityMgr:RefreshActBtnTips(node, isshow, tips_type)
  if tolua.isnull(node) then
    return
  end
  local actController = node:getController("showtips")
  if actController then
    if isshow then
      if tips_type == 2 then
        actController:setSelectedIndex(2)
      else
        actController:setSelectedIndex(1)
      end
    else
      actController:setSelectedIndex(0)
    end
  end
end

function ActivityMgr:SetActBtnTipsContent(node, content, tips_type)
  if tolua.isnull(node) then
    return
  end
  if tips_type == 2 then
    local tips2 = node:getChild("Tips2")
    if not tolua.isnull(tips2) then
      tips2:setText(content)
    end
  else
    local tips = node:getChild("Tips")
    if not tolua.isnull(tips) then
      tips:setText(content)
    end
  end
end

function ActivityMgr:GetRedTagIsShown(actBtn)
  local isShowRedTag = false
  if not tolua.isnull(actBtn) then
    local reddot = actBtn:getChild("reddot")
    if not tolua.isnull(reddot) then
      local reddotController = reddot:getController("reddot")
      if reddotController then
        local selectedIndex = reddotController:getSelectedIndex()
        if selectedIndex ~= 0 then
          isShowRedTag = true
        end
      end
    end
  end
  return isShowRedTag
end

function ActivityMgr:RefreshRedTag(actBtn, isShow, num)
  if tolua.isnull(actBtn) then
    return
  end
  local reddot = actBtn:getChild("reddot")
  if not tolua.isnull(reddot) then
    local reddotController = reddot:getController("reddot")
    if reddotController then
      if isShow then
        if num then
          local redcountText = reddot:getChild("num")
          local countStr = ""
          if num <= 99 then
            countStr = tostring(num)
          else
            countStr = "99+"
          end
          reddotController:setSelectedIndex(2)
          redcountText:setText(countStr)
        else
          reddotController:setSelectedIndex(1)
        end
      else
        reddotController:setSelectedIndex(0)
      end
    end
  end
end

function ActivityMgr:SetActBtnIcon(actBtn, path)
  if tolua.isnull(actBtn) then
    return
  end
  local actIcon = actBtn:getChild("ld_icon")
  if not tolua.isnull(actIcon) then
    actIcon:setURL(path)
  end
end

function ActivityMgr:GetActBtnById(actId)
  local homePageCtrl = GetInst("MiniUIManager"):GetCtrl("HomePage")
  if homePageCtrl and actId then
    return homePageCtrl:GetActivityBtn(actId)
  end
  return nil
end

function ActivityMgr:GetActivityBoxBar()
  local homePageCtrl = GetInst("MiniUIManager"):GetCtrl("HomePage")
  if homePageCtrl then
    return homePageCtrl:GetActivityBoxBar()
  end
  return nil
end

function ActivityMgr:GetActivityBox()
  local homePageCtrl = GetInst("MiniUIManager"):GetCtrl("HomePage")
  if homePageCtrl then
    return homePageCtrl:GetActivityBox()
  end
  return nil
end

function ActivityMgr:GetActivityBoxBg()
  local homePageCtrl = GetInst("MiniUIManager"):GetCtrl("HomePage")
  if homePageCtrl then
    return homePageCtrl:GetActivityBoxBg()
  end
  return nil
end

function ActivityMgr:RefreshActBtnTime(node, isshow, content)
  if tolua.isnull(node) then
    return
  end
  local timeController = node:getController("showTime")
  if timeController then
    if isshow then
      timeController:setSelectedIndex(1)
      local contentTxt = node:getChild("timeContent")
      if not tolua.isnull(contentTxt) then
        contentTxt:setText(content)
      end
    else
      timeController:setSelectedIndex(0)
    end
  end
end

function ActivityMgr:ReportActData_New(actId, event, index)
  local reportId = self.define.actLocalCfgs[actId] and self.define.actLocalCfgs[actId].reportId
  if reportId then
    local reportParam = {
      standby1 = self:GetActNameById(actId),
      button_state = self:GetRedTagIsShown(actId) and 1 or 0,
      slot = index
    }
    MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TELESCOPICLIST_2", reportId, event, reportParam)
  end
end

function ActivityMgr:RefreshActivityBoxSize()
  local activitybox = self:GetActivityBox()
  local activityboxBg = self:GetActivityBoxBg()
  if not tolua.isnull(activitybox) and not tolua.isnull(activityboxBg) then
    local offsetX = self.define.activityItemWidth + self.define.activityBtnOffsetX
    activitybox:setWidth(self.define.activityBoxWidth + offsetX * self.activityCount)
    activityboxBg:setWidth(self.define.activityBoxWidth + offsetX * self.activityCount)
  end
end

function ActivityMgr:GetTimeLimitedActBtnsCfg()
  local weightTempActCfgs = deep_copy_table(self.timeLimitedActCfgs)
  
  local function weightSortFunc(list)
    local len = #list
    for i = 1, len do
      for j = 1, len - i do
        if list[j + 1].baseInfo.weight < list[j].baseInfo.weight then
          local t = list[j + 1]
          list[j + 1] = list[j]
          list[j] = t
        end
      end
    end
  end
  
  table.sort(weightTempActCfgs, weightSortFunc)
  local weightActCfgs = {}
  self.curShowActCount = self:GetCurStationaryActShowCount()
  self.activityCount = self:GetCurStationaryActShowCount()
  for i = 1, #weightTempActCfgs do
    local aActEntryCfg = weightTempActCfgs[i]
    if not self:CheckShowActCountLimited() and self:CheckSpecialActCanShow(aActEntryCfg.baseInfo.id) then
      self.curShowActCount = self.curShowActCount + 1
      table.insert(weightActCfgs, aActEntryCfg)
    else
      local actBtn = self:GetActBtnById(aActEntryCfg.baseInfo.id)
      if not tolua.isnull(actBtn) then
        actBtn:setVisible(false)
      end
    end
  end
  local timeLimitedActCfgs = {}
  for i = 1, #self.timeLimitedActCfgs do
    for j = 1, #weightActCfgs do
      if self.timeLimitedActCfgs[i].baseInfo.id == weightActCfgs[j].baseInfo.id then
        table.insert(timeLimitedActCfgs, self.timeLimitedActCfgs[i])
        break
      end
    end
  end
  if self.curShowActCount > 0 then
    self.timeLimitedActBtnCount = #timeLimitedActCfgs
    self.activityCount = self.activityCount + #timeLimitedActCfgs
  end
  return timeLimitedActCfgs
end

function ActivityMgr:ShowTimeLimitedActBtns_New()
  local timeLimitedActCfgs = self.show_timeLimitedActCfgs or {}
  if self.curShowActCount > 0 then
    local activityboxBar = self:GetActivityBoxBar()
    if activityboxBar then
      local activityBtnStartPosX = activityboxBar:getPosition().x + activityboxBar:getWidth() - 10
      local offsetX = self.define.activityItemWidth + self.define.activityBtnOffsetX
      local activityBtnPosX = activityBtnStartPosX - offsetX
      for i = 1, #timeLimitedActCfgs do
        local aActEntryCfg = timeLimitedActCfgs[i]
        local btn = self:GetActBtnById(aActEntryCfg.baseInfo.id)
        if tolua.isnull(btn) then
          btn = self:CreateActBtn(aActEntryCfg.baseInfo.id, i, aActEntryCfg.baseInfo.http)
        end
        if not btn:isVisible() then
          GetInst("GameHallToolInterface"):SetCustomKv(btn, "report", true)
          btn:setVisible(true)
        end
        btn:setPosition(activityBtnPosX, activityboxBar:getHeight() * 0.5)
        activityBtnPosX = activityBtnPosX - offsetX
        if aActEntryCfg.baseInfo.icon and aActEntryCfg.baseInfo.icon ~= "" then
          local ld_icon = btn:getChild("ld_icon")
          if not tolua.isnull(ld_icon) then
            DownloadPicAndSet(ld_icon, aActEntryCfg.baseInfo.icon)
          end
        else
          local ld_icon = btn:getChild("ld_icon")
          if not tolua.isnull(ld_icon) then
            ld_icon:setVisible(false)
          end
        end
        local actBtnName = btn:getChild("lbl_name")
        if not tolua.isnull(actBtnName) then
          if aActEntryCfg.baseInfo.name then
            actBtnName:setText(aActEntryCfg.baseInfo.name)
          else
            actBtnName:setText("")
          end
        end
        local isShowRedTag = self:ShowRedPointById_New(aActEntryCfg.baseInfo.id)
        self:RefreshRedTag(btn, isShowRedTag)
        local report = GetInst("GameHallToolInterface"):GetCustomKv(btn, "report")
        if btn:isVisible() and report then
          GetInst("GameHallToolInterface"):SetCustomKv(btn, "report", false)
          if self:GetActIsValid(aActEntryCfg.baseInfo.id) then
            local aActCfg = self:GetActCfgById(aActEntryCfg.baseInfo.id)
            if aActCfg and aActCfg.isViewReport then
              aActCfg.isViewReport = false
              self:ReportActData_New(aActEntryCfg.baseInfo.id, "view", i)
            end
            self:ShowTimeLimitActBtnEx(aActEntryCfg.baseInfo.id)
          end
        end
        if btn.listener then
          GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.listener)
        end
        btn.listener = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
          local actId = GetInst("GameHallToolInterface"):GetCustomKv(obj, "id")
          local index = GetInst("GameHallToolInterface"):GetCustomKv(obj, "index")
          if actId and index then
            local jmpContent = GetInst("GameHallToolInterface"):GetCustomKv(obj, "jmpContent")
            self:ClickTimeLimitActBtn_New(actId, index, jmpContent)
            local isShowRedTag = self:ShowRedPointById_New(actId)
            self:RefreshRedTag(btn, isShowRedTag)
          end
        end)
      end
    end
  end
end

function ActivityMgr:ShowStationaryActBtns_New()
  local stationaryActCfgs = {}
  for i = 1, #self.stationaryActCfgs do
    local aActEntryCfg = self.stationaryActCfgs[i]
    if self:GetStationaryActIsShow(aActEntryCfg.baseInfo.id) then
      table.insert(stationaryActCfgs, aActEntryCfg)
    else
      local actBtn = self:GetActBtnById(aActEntryCfg.baseInfo.id)
      if not tolua.isnull(actBtn) then
        actBtn:setVisible(false)
      end
    end
  end
  local activityboxBar = self:GetActivityBoxBar()
  if activityboxBar then
    local activityBtnStartPosX = activityboxBar:getPosition().x + activityboxBar:getWidth() - 10
    local offsetX = self.define.activityItemWidth + self.define.activityBtnOffsetX
    local activityBtnPosX = activityBtnStartPosX - offsetX * (self.timeLimitedActBtnCount + 1)
    for i = 1, #stationaryActCfgs do
      local aActEntryCfg = stationaryActCfgs[i]
      local btn = self:GetActBtnById(aActEntryCfg.baseInfo.id)
      if tolua.isnull(btn) then
        btn = self:CreateActBtn(aActEntryCfg.baseInfo.id, i, aActEntryCfg.baseInfo.http)
      end
      if not btn:isVisible() then
        GetInst("GameHallToolInterface"):SetCustomKv(btn, "report", true)
        btn:setVisible(true)
      end
      btn:setPosition(activityBtnPosX, activityboxBar:getHeight() * 0.5)
      activityBtnPosX = activityBtnPosX - offsetX
      if aActEntryCfg.baseInfo.icon and aActEntryCfg.baseInfo.icon ~= "" then
        local ld_icon = btn:getChild("ld_icon")
        if not tolua.isnull(ld_icon) then
          DownloadPicAndSet(ld_icon, aActEntryCfg.baseInfo.icon)
        end
      else
        local ld_icon = btn:getChild("ld_icon")
        if not tolua.isnull(ld_icon) then
          ld_icon:setVisible(false)
        end
      end
      local actBtnName = btn:getChild("lbl_name")
      if not tolua.isnull(actBtnName) then
        if aActEntryCfg.baseInfo.name then
          actBtnName:setText(aActEntryCfg.baseInfo.name)
        else
          actBtnName:setText("")
        end
      end
      local isShowRedTag = self:ShowRedPointById_New(aActEntryCfg.baseInfo.id)
      self:RefreshRedTag(btn, isShowRedTag)
      local report = GetInst("GameHallToolInterface"):GetCustomKv(btn, "report")
      if btn:isVisible() and report then
        GetInst("GameHallToolInterface"):SetCustomKv(btn, "report", false)
        if self:GetActIsValid(aActEntryCfg.baseInfo.id) then
          local singleActMgr = self:GetActMgrById(aActEntryCfg.baseInfo.id)
          if singleActMgr and singleActMgr.isViewReport then
            singleActMgr.isViewReport = false
            self:ReportActData_New(aActEntryCfg.baseInfo.id, "view", i)
          end
          if singleActMgr and singleActMgr.ShowAct then
            singleActMgr:ShowAct(aActEntryCfg.baseInfo.id)
          end
        end
      end
      if btn.listener then
        GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.listener)
      end
      btn.listener = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
        local actId = GetInst("GameHallToolInterface"):GetCustomKv(obj, "id")
        local index = GetInst("GameHallToolInterface"):GetCustomKv(obj, "index")
        if actId and index then
          self:ClickTimeLimitActBtn_New(actId, index)
          local isShowRedTag = self:ShowRedPointById_New(actId)
          self:RefreshRedTag(btn, isShowRedTag)
        end
      end)
    end
  end
end

function ActivityMgr:CreateActBtn(id, idx, jmpContent)
  local activityBtn = self:GetActBtnById(id)
  if tolua.isnull(activityBtn) then
    activityBtn = UIPackage:createObject("homepage_v2", "activity_item")
    if not tolua.isnull(activityBtn) then
      activityBtn:setName("Act" .. id .. "Btn")
      activityBtn:setVisible(false)
      local activityboxBar = self:GetActivityBoxBar()
      if activityboxBar then
        activityboxBar:addChild(activityBtn)
      end
      activityBtn:center(true)
      GetInst("GameHallToolInterface"):SetCustomKv(activityBtn, "id", id)
      GetInst("GameHallToolInterface"):SetCustomKv(activityBtn, "index", idx)
      GetInst("GameHallToolInterface"):SetCustomKv(activityBtn, "jmpContent", jmpContent)
    end
  end
  return activityBtn
end

function ActivityMgr:PlayActivityBoxTween(isshow)
  if self.tween and not self.tween:isCompleted() then
    return
  end
  local minWidth = self.define.activityBoxWidth
  local offsetX = self.define.activityItemWidth + self.define.activityBtnOffsetX
  local curWidth = minWidth + offsetX * self.activityCount
  self.startValue = 0
  self.endValue = 0
  if isshow then
    self.startValue = minWidth
    self.endValue = curWidth
  else
    self.startValue = curWidth
    self.endValue = minWidth
  end
  local activityboxBg = self:GetActivityBoxBg()
  local activitybox = self:GetActivityBox()
  if not tolua.isnull(activitybox) and not tolua.isnull(activityboxBg) then
    activityboxBg:setAlpha(1)
    self.tween = GTween:to(self.startValue, self.endValue, 0.2):setTarget(activitybox, Width_TweenPropType):onComplete(cc.handler(self, self.onComplete))
    GetInst("MiniUIComponents"):run(self.tween, "GTweener.onComplete", function()
      if self.tween ~= nil then
        self.tween:kill()
        self.tween = nil
      end
    end)
  end
end

function ActivityMgr:onComplete()
  local activityboxBg = self:GetActivityBoxBg()
  if not tolua.isnull(activityboxBg) and self.endValue < self.startValue then
    activityboxBg:setAlpha(0)
  end
end

function ActivityMgr:RegisterEvents()
  self:UnRegEvents()
  local eventName = "IceFieldActivity_RedPoint"
  SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
  self.event_handler_IceFieldActivity_RedPoint = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
    local param = context:GetParamData() or {}
    local actId = 66
    local btn = self:GetActBtnById(actId)
    if btn then
      local isShowRedTag = param.redShow
      self:RefreshRedTag(btn, isShowRedTag)
    else
      MiniLog("On ActivityMgr:RegisterEvents() no btn ")
    end
  end)
end

function ActivityMgr:UnRegEvents()
  if self.event_handler_IceFieldActivity_RedPoint then
    GetInst("MiniUIScheduler"):unreg(self.event_handler_IceFieldActivity_RedPoint)
    self.event_handler_IceFieldActivity_RedPoint = nil
  end
end
