local CreatorFestivalLotteryCtrl = Class("CreatorFestivalLotteryCtrl", ClassList.UIBaseCtrl)

function CreatorFestivalLotteryCtrl:Create(param)
  return ClassList.CreatorFestivalLotteryCtrl.new(param)
end

function CreatorFestivalLotteryCtrl:Init(param)
  self.define.rotateTimes = 4
  self.define.wheelGiftNum = 7
  self.define.giftGapDis = 25
  self.define.wheelGiftPositionNum = self.define.wheelGiftNum * self.define.giftGapDis
  self.define.wheelGiftPositions = {}
  self.define.wheelInitTime = 5.0E-4
  self.define.MapMax = 4
  self.define.tipTimeInterval = 5
  self.define.tipTimerGid = 0
  self.define.IsReqRotateStatus = false
  self.define.timeRotateStatus = 0
  self.define.RotateStatusReqCount = 0
  self.define.isPlayRotate = false
  self.define.timePlayRotate = 0
  self.define.FingerScale = 1
  self.define.ScaleSpeed = 0.1
  self.define.MaskFingerScale = 1
  self.define.MaskScaleSpeed = 0.1
  self.forceGuideShow = false
  self.shouldJudgeGuideShow = false
end

function CreatorFestivalLotteryCtrl:Start()
  self.view:InitLotteryWheel()
  self.view.root:setUpdateTime(1)
  getglobal("CreatorFestivalLotteryMask"):setUpdateTime(0.08)
end

function CreatorFestivalLotteryCtrl:FreshGuideFinger()
  if self.forceGuideShow or getkv("fingerCreatorFest") == 1 or self.model:GetCurTask() == nil then
    getglobal("CreatorFestivalLotteryTaskBtnFinger"):Hide()
  else
    getglobal("CreatorFestivalLotteryTaskBtnFinger"):Show()
    getglobal("CreatorFestivalLotteryTaskBtn"):setUpdateTime(0.08)
  end
end

function CreatorFestivalLotteryCtrl:Reset()
  self:CloseTipTimer()
end

function CreatorFestivalLotteryCtrl:Refresh()
  local open = getkv("CreatorFestivalShow")
  if not open then
    getglobal("CreatorFestivalLotteryMask"):Show()
    setkv("CreatorFestivalShow", true)
    self.forceGuideShow = true
  else
    self.forceGuideShow = false
  end
  self:ReqRotateConfig()
  self:ReqRotateStatus()
  self:StartTipTimer()
  standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "-", "view")
  standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Lotterybutton", "view")
  standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Morebutton", "view")
end

function CreatorFestivalLotteryCtrl:ReqRotateConfig()
  GetInst("CreatorFestivalService"):ReqRotateConfig(function(config)
    if config == nil then
      ShowGameTips(GetS(37), 3)
      GetInst("UIManager"):Close("CreatorFestival")
      return
    end
    self:ShowMapInfo()
  end)
end

function CreatorFestivalLotteryCtrl:CloseBtn_OnClick()
  self:CloseTipTimer()
end

function CreatorFestivalLotteryCtrl:SetDownloadPic(icon, url)
  if not icon or url == "" then
    return
  end
  local tmpPath = g_download_root .. "creator_" .. ns_advert.func.trimUrlFile(url) .. ".tmp"
  local szFilepath = g_download_root .. "creator_" .. ns_advert.func.trimUrlFile(url) .. "_"
  if gFunc_isFileExist(tmpPath) then
    gFunc_deleteStdioFile(tmpPath)
  end
  if not gFunc_isFileExist(szFilepath) then
    local function downloadFinish()
      gFunc_renameStdioPath(tmpPath, szFilepath)
      
      icon:ReleaseTexture(szFilepath)
      icon:SetTexture(szFilepath)
    end
    
    ns_http.func.downloadPng(url, tmpPath, nil, nil, downloadFinish)
  else
    icon:ReleaseTexture(szFilepath)
    icon:SetTexture(szFilepath)
  end
end

function CreatorFestivalLotteryCtrl:ShowRotateStatus()
  self:ShowRotateInfo()
  self:ShowTaskInfo()
end

function CreatorFestivalLotteryCtrl:ShowRotateInfo()
  local status = self.model:GetRotateStatus()
  local config = GetInst("CreatorFestivalService"):GetRotateConfig()
  if config and status and status.msg then
    local msg = status.msg
    local prizedata = config.default
    if msg.count and msg.count == 0 then
      prizedata = config.first
    end
    if prizedata then
      self.m_downloadUrlList = {}
      for i = 1, self.define.wheelGiftNum do
        if prizedata.rotate then
          local ui = self.define.Gifts[i]
          local url = prizedata.rotate[i].icon
          local name = prizedata.rotate[i].name
          if ui and url and url ~= "" then
            self:SetDownloadPic(ui, url)
          end
          if name then
            self.view:SetGiftName(i, name)
          end
        end
      end
    end
  end
  local times = self.model:GetTimes()
  self.view:SetTimes(times)
end

function CreatorFestivalLotteryCtrl:ShowTaskInfo()
  local ret = self.model:GetRotateStatus()
  if ret == nil or ret.msg == nil then
    return
  end
  local mission = ret.msg.mission
  local task
  if mission and mission.enable and mission.enable.label then
    local label = mission.enable.label
    for k, v in pairs(label) do
      if type(k) == "number" and k == 2 and v.task then
        for j, info in pairs(v.task) do
          if type(j) == "number" and info.status == nil then
            task = GetInst("UserTaskDataManager"):GetTaskInfoById(k, j)
            if task then
              task.value = info.value or 0
              task.status = info.status or 0
            end
            break
          end
        end
      end
    end
  end
  if ret.msg.nextTime and ret.msg.nextTime == -1 then
    self.model:SetCurTask(nil)
    local closeTime = GetInst("CreatorFestivalService"):GetCloseTime()
    if closeTime then
      local closetm = uu.get_time_stamp(closeTime)
      self.model:SetCloseTime(closetm)
    end
    self.view:SetTaskInfoText(GetS(110011), true)
  elseif task then
    self.model:SetCurTask(task)
    self.view:SetTaskInfoText(string.format(task.name, task.value, task.target))
    GetInst("UserTaskDataManager"):SetNextTimeStatu(task.event, nil)
    self:OnUpdate()
    standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Gobutton", "view", {
      standby1 = task.taskId
    })
  else
    self.model:SetCurTask(nil)
    self.view:SetTaskInfoText(GetS(110010))
  end
  self:FreshGuideFinger()
end

function CreatorFestivalLotteryCtrl:ReqRotateStatus()
  if self.define.IsReqRotateStatus then
    return
  end
  self.define.IsReqRotateStatus = true
  self.define.timeRotateStatus = AccountManager:getSvrTime()
  GetInst("UserTaskService"):ReqRotateStatus(function(retStr, user_data)
    self:ResetRotateStatusFlag()
    if retStr == nil then
      if IsUIFrameShown("CreatorFestival") then
        ShowGameTips(GetS(37), 3)
      end
      if 3 > self.define.RotateStatusReqCount then
        self.define.RotateStatusReqCount = self.define.RotateStatusReqCount + 1
        self:ReqRotateStatus()
      end
    else
      self.define.RotateStatusReqCount = 0
      local retTable = safe_string2table(retStr)
      if retTable and retTable.ret and retTable.ret == 0 and retTable.msg then
        self.model:SetRotateStatus(retTable)
        self.model:SetTimes(retTable.msg.coin)
        self:ShowRotateStatus()
      else
        print("ReqRotateStatus fail", retStr)
        ShowGameTips(GetS(6359), 3)
      end
    end
  end, nil)
end

function CreatorFestivalLotteryCtrl:ReqPlayRotate()
  GetInst("UserTaskService"):ReqRotate(function(retStr, user_data)
    if retStr == nil then
      if IsUIFrameShown("CreatorFestival") then
        ShowGameTips(GetS(37), 3)
      end
      self:ResetPlayRotate()
    else
      local retTable = safe_string2table(retStr)
      if retTable and retTable.ret and retTable.ret == 0 and retTable.msg then
        self.model:SetTimes(retTable.msg.coin)
        self.model:SetRotateData(retTable)
        self:OnRespRotate()
      else
        print("ReqPlayRotate fail", retStr)
        self:ResetPlayRotate()
      end
    end
  end, nil)
end

function CreatorFestivalLotteryCtrl:ResetPlayRotate()
  self.define.isPlayRotate = false
  self.define.timePlayRotate = 0
end

function CreatorFestivalLotteryCtrl:ResetRotateStatusFlag()
  self.define.IsReqRotateStatus = false
  self.define.timeRotateStatus = 0
end

function CreatorFestivalLotteryCtrl:IsPlayingRotate()
  return self.define.isPlayRotate
end

function CreatorFestivalLotteryCtrl:PlayLottery_OnClick()
  standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Lotterybutton", "click")
  if self.forceGuideShow then
    self.forceGuideShow = false
    self.shouldJudgeGuideShow = true
    getglobal("CreatorFestivalLotteryMask"):Hide()
  end
  local times = self.model:GetTimes()
  if times == nil or times <= 0 then
    ShowGameTipsWithoutFilter(GetS(110021, 3))
    if self.shouldJudgeGuideShow then
      self.shouldJudgeGuideShow = false
      self:FreshGuideFinger()
    end
    return
  end
  if self.define.isPlayRotate then
    return
  end
  self.define.isPlayRotate = true
  self.define.timePlayRotate = AccountManager:getSvrTime()
  self:ReqPlayRotate()
end

function CreatorFestivalLotteryCtrl:OnRespRotate()
  local rotate = self.model:GetRotateData()
  if rotate and rotate.msg and rotate.msg.bonus and rotate.msg.id then
    local times = self.model:GetTimes()
    self.view:SetTimes(times)
    self:RunPlayLottery(rotate.msg.id)
  end
end

function CreatorFestivalLotteryCtrl:RunPlayLottery(stopId)
  if stopId < 1 or stopId > self.define.wheelGiftNum then
    self:ResetPlayRotate()
    return
  end
  local stopPos = self.define.wheelGiftNum - stopId + 1
  local gifStopIndex = self.define.wheelGiftPositionNum * self.define.rotateTimes + stopPos * self.define.giftGapDis + 1
  self.model:SetGiftStopIndex(gifStopIndex)
  self.model:SetWheelUpdateTime(self.define.wheelInitTime)
  self.model:SetRotateIndex(0)
  self.view:GetUIWheel():setUpdateTime(self.model:GetWheelUpdateTime())
end

function CreatorFestivalLotteryCtrl:ShowPrize()
  local rotate = self.model:GetRotateData()
  if rotate and rotate.msg and rotate.msg.bonus then
    SetGameRewardFrameInfo("\232\142\183\229\190\151\229\165\150\229\138\177", rotate.msg.bonus, "", nil)
  end
  if rotate and rotate.msg and rotate.msg.count and rotate.msg.count == 1 then
    self:ReqRotateStatus()
  end
end

function CreatorFestivalLotteryCtrl:WheelUpdate()
  local rotateIndex = self.model:GetRotateIndex()
  local stopIndex = self.model:GetGiftStopIndex()
  if 0 < stopIndex and rotateIndex < stopIndex then
    local time = self.model:GetWheelUpdateTime()
    time, rotateIndex = self:ChangeTimeSpeed(time, rotateIndex, stopIndex)
    self.model:SetRotateIndex(rotateIndex)
    self.model:SetWheelUpdateTime(time)
    self.view:SetGiftsPosition(rotateIndex)
    self.view:GetUIWheel():setUpdateTime(time)
    if rotateIndex == stopIndex then
      self:ResetPlayRotate()
      self:ShowPrize()
      if self.shouldJudgeGuideShow then
        self.shouldJudgeGuideShow = false
        self:FreshGuideFinger()
      end
    end
  end
end

function CreatorFestivalLotteryCtrl:ChangeTimeSpeed(time, rotateIndex, stopIndex)
  local mult = 0
  local dt = GetClientApp():GetFrameTime()
  if stopIndex - rotateIndex < 15 then
    mult = 1
  elseif stopIndex - rotateIndex < 28 then
    mult = 1.5
  elseif stopIndex - rotateIndex < stopIndex / 4 then
    mult = 2
  elseif stopIndex - rotateIndex < stopIndex / 2 then
    mult = 3
  elseif stopIndex - rotateIndex < stopIndex * 3 / 4 then
    mult = 4
  else
    mult = 5
  end
  rotateIndex = rotateIndex + math.floor(mult * dt / 0.013 + 0.5)
  if stopIndex < rotateIndex then
    rotateIndex = stopIndex
  end
  return time, rotateIndex
end

function CreatorFestivalLotteryCtrl:TaskBtn_OnClick()
  local task = self.model:GetCurTask()
  if task then
    if tonumber(task.jump) then
      global_jump_ui(task.jump)
    else
      global_jump_ui(99, task.jump)
    end
    GetInst("UIManager"):Close("CreatorFestival")
    standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Gobutton", "click", {
      standby1 = task.taskId
    })
    setkv("fingerCreatorFest", 1)
    self:FreshGuideFinger()
  end
end

function CreatorFestivalLotteryCtrl:JumpBtn_OnClick()
  local jump = GetInst("CreatorFestivalService"):GetJump()
  self:GotoMiniworkTheme(jump)
end

function CreatorFestivalLotteryCtrl:GotoMiniworkTheme(jumpid)
  standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Morebutton", "click")
  GetInst("UIManager"):Close("CreatorFestival")
  JumpToTopic(tonumber(jumpid))
  getglobal("MiniWorksFrame"):Show()
end

function CreatorFestivalLotteryCtrl:ShowMapInfo()
  local mapids = GetInst("CreatorFestivalService"):GetMapIds()
  if mapids == nil then
    return
  end
  GetInst("CreatorFestivalService"):RequestMapInfo(mapids, function(maps, userdata)
    self.view:refreshAllMap(mapids)
  end)
  ReqCollectMaps()
end

function CreatorFestivalLotteryCtrl:OnClickMapPic()
  local clientId = this:GetClientID()
  local owid = self.model:GetMapId(clientId)
  if owid == nil then
    return
  end
  ShowMiniWorksMapDetailByMapID(owid)
  standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Map", "click", {standby1 = owid, standby2 = clientId})
end

function CreatorFestivalLotteryCtrl:TryJoinOnlineMap(owid, isAgain)
  GetInst("CreatorFestivalService"):FindOnlineRoomByOwid(owid, function(cb_owid, ...)
    if cb_owid == nil or cb_owid == owid then
      self:TryJoinOnlineMapFail(isAgain, owid, ...)
    end
  end)
end

function CreatorFestivalLotteryCtrl:TryJoinOnlineMapFail(isAgain, owid, tips)
  if self:IsDownloadMap(owid) then
    self:EnterMapWorld(owid)
  else
    self:DoDownloadMap(owid)
  end
end

function CreatorFestivalLotteryCtrl:DoDownloadMap(owid)
  local map = GetInst("CreatorFestivalService"):GetMapInfoByOwid(owid)
  if map == nil then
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
  if archiveNum >= num then
    ShowGameTips(GetS(10))
    return
  end
  local options = {}
  options.statisticsDownload = true
  local isBeginDownload = GetInst("CreatorFestivalService"):DownloadActivityMap(map, options, function(...)
    self:DownloadMapUpdateState(...)
  end)
  if isBeginDownload then
    local clientId = self.model:GetMapClientIdByOwid(owid)
    self.view:ShowDowloadMap(clientId, true)
    standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Map", "map_download", {
      cid = tostring(map.owid)
    })
  end
  local supportlang = map.translate_supportlang or 0
  local sourcelang = map.translate_sourcelang or 0
  if 0 >= supportlang - math.pow(2, sourcelang) then
    supportlang = -1
  end
  MapDownloadReportMgr:TryReportMapDownload(map.owid, supportlang)
end

function CreatorFestivalLotteryCtrl:DownloadMapUpdateState(owid, fromowid, from_tdr)
  for clientId = 1, self.define.MapMax do
    local cur_owid = self.model:GetMapId(clientId)
    if cur_owid == fromowid then
      local map = GetInst("CreatorFestivalService"):GetMapInfoByOwid(cur_owid)
      if map and (map.owid == fromowid or map.owid == owid) and map.from_tdr == from_tdr then
        local state = GetMapDownloadBtnState(map)
        if state.buttontype == DOWNBTN_ENTERWORLD then
          self.view:HideDowloadMap(clientId)
        else
          self.view:ShowDowloadMap(clientId)
          self.view:updateMapProgress(clientId, state, map)
        end
        return true
      end
    end
  end
  return false
end

function CreatorFestivalLotteryCtrl:EnterMapWorld(owid)
  local map = GetInst("CreatorFestivalService"):GetMapInfoByOwid(owid)
  if map == nil then
    return
  end
  if EnterDownloadedMap(map) then
    UIFrameMgr:hideAllFrame()
    ShowLoadingFrame()
  end
end

function CreatorFestivalLotteryCtrl:OnClickMapCollect()
  local clientId = this:GetParentFrame():GetClientID()
  local owid = self.model:GetMapId(clientId)
  local map = GetInst("CreatorFestivalService"):GetMapInfoByOwid(owid)
  if map == nil then
    return
  end
  if GetInst("CreatorFestivalService"):isCollectedMap(owid) then
    GetInst("CreatorFestivalService"):RemoveCollectMapReq(map)
  else
    GetInst("CreatorFestivalService"):AddCollectMapReq(map)
  end
  standReportEvent("9910", "MAINCONTENT_ACTIVITIES", "Collectionbutton", "click", {standby1 = owid, standby2 = clientId})
end

function CreatorFestivalLotteryCtrl:IsDownloadMap(owid)
  local worldDesc = AccountManager:findWorldDesc(owid)
  if worldDesc then
    return IsDownloadMap(worldDesc)
  end
  return false
end

function CreatorFestivalLotteryCtrl:OnRefreshCollectBtn()
  for clientId = 1, self.define.MapMax do
    local owid = self.model:GetMapId(clientId)
    if owid then
      local isCollected = GetInst("CreatorFestivalService"):isCollectedMap(owid)
      self.view:SetCollectBtnPic(clientId, isCollected)
    end
  end
end

function CreatorFestivalLotteryCtrl:StartTipTimer()
  local function tipFunc()
    if IsUIFrameShown("CreatorFestivalLottery") then
      self:PlayLotteryTip()
    end
  end
  
  self:CloseTipTimer()
  self.define.tipTimerGid = threadpool:timer(800000, self.define.tipTimeInterval, tipFunc, nil)
end

function CreatorFestivalLotteryCtrl:CloseTipTimer()
  if self.define.tipTimerGid > 0 then
    threadpool:kick(self.define.tipTimerGid)
    self.define.tipTimerGid = 0
  end
end

function CreatorFestivalLotteryCtrl:PlayLotteryTip()
  local text = self:CreateTipText()
  text = "#cf3b122" .. text .. "#n"
  ShowGameTips(text, 3)
end

function CreatorFestivalLotteryCtrl:CreateTipText()
  local nickname = DefMgr:getRandomName(0)
  nickname = Utf8StringSub(nickname, 2) .. "***"
  local propList = {
    {
      "\230\176\184\228\185\133\232\163\133\230\137\174",
      1,
      1
    },
    {
      "\232\191\183\228\189\160\229\184\129",
      30,
      50
    },
    {
      "\229\136\155\233\128\160\231\166\143\232\162\139",
      1,
      1
    }
  }
  local rd = math.random(1, 3)
  local text = GetS(100611, nickname, propList[rd][1], "")
  return text
end

function CreatorFestivalLotteryCtrl:OnTaskFinish()
  self:ReqRotateStatus()
end

function CreatorFestivalLotteryCtrl:convertTime(countdown)
  local hour = math.floor(countdown / 3600)
  local remain = countdown - hour * 3600
  local minute = math.floor(remain / 60)
  local seconds = remain - minute * 60
  local hourStr = ""
  local minuteStr = ""
  local secondsStr = ""
  if 0 <= hour and hour < 10 then
    hourStr = "0" .. hour
  else
    hourStr = "" .. hour
  end
  if 0 <= minute and minute < 10 then
    minuteStr = "0" .. minute
  else
    minuteStr = "" .. minute
  end
  if 0 <= seconds and seconds < 10 then
    secondsStr = "0" .. seconds
  else
    secondsStr = "" .. seconds
  end
  return hourStr .. ":" .. minuteStr .. ":" .. secondsStr
end

function CreatorFestivalLotteryCtrl:OnUpdate()
  local nextTime = self.model:GetTaskTime()
  if nextTime and 0 < nextTime then
    local countdown = nextTime - AccountManager:getSvrTime()
    local timeStr = "00:00"
    if 0 < countdown then
      timeStr = self:convertTime(countdown)
    else
      self:ReqRotateStatus()
    end
    self.view:SetTaskTimeText(GetS(110007), timeStr)
  elseif nextTime and nextTime == -1 then
    local timeStr = "00:00"
    local closeTime = self.model:GetCloseTime()
    if closeTime then
      local countdown = closeTime - AccountManager:getSvrTime()
      if 0 < countdown then
        timeStr = self:convertTime(countdown)
      end
      self.view:SetTaskTimeText(GetS(110008), timeStr)
    end
  end
  if self.define.timePlayRotate ~= 0 then
    local outTime = AccountManager:getSvrTime() - self.define.timePlayRotate
    if 60 < outTime then
      self:ResetPlayRotate()
    end
  end
  if self.define.timeRotateStatus ~= 0 then
    local outTime = AccountManager:getSvrTime() - self.define.timeRotateStatus
    if 60 < outTime then
      self:ResetRotateStatusFlag()
    end
  end
end

function CreatorFestivalLotteryCtrl_OnLoadGuide()
end

function CreatorFestivalLotteryCtrl:OnUpdateGuide()
  self.define.FingerScale = self.define.FingerScale + self.define.ScaleSpeed
  if self.define.FingerScale > 1.3 then
    self.define.FingerScale = 1.3
    self.define.ScaleSpeed = -0.05
  elseif self.define.FingerScale < 1 then
    self.define.FingerScale = 1
    self.define.ScaleSpeed = 0.05
  end
  local width = 100 * self.define.FingerScale
  local height = 100 * self.define.FingerScale
  getglobal("CreatorFestivalLotteryTaskBtnFinger"):SetSize(width, height)
end

function CreatorFestivalLotteryCtrl:OnUpdateMaskGuide()
  self.define.MaskFingerScale = self.define.MaskFingerScale + self.define.MaskScaleSpeed
  if self.define.MaskFingerScale > 1.3 then
    self.define.MaskFingerScale = 1.3
    self.define.MaskScaleSpeed = -0.05
  elseif self.define.MaskFingerScale < 1 then
    self.define.MaskFingerScale = 1
    self.define.MaskScaleSpeed = 0.05
  end
  local width = 100 * self.define.MaskFingerScale
  local height = 100 * self.define.MaskFingerScale
  getglobal("CreatorFestivalLotteryMaskFingerIcon"):SetSize(width, height)
end
