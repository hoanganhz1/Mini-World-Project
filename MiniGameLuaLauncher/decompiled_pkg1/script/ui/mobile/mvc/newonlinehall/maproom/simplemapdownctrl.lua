local SimpleMapDownCtrl = Class("SimpleMapDownCtrl", ClassList.UIBaseCtrl)

function SimpleMapDownCtrl:Create(param)
  return ClassList.SimpleMapDownCtrl.new(param)
end

function SimpleMapDownCtrl:Init(param)
  self.autoJumpCreate = false
  self.define.ReportMain = "9918"
end

function SimpleMapDownCtrl:Start()
  self:AddGameEvent()
end

function SimpleMapDownCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    self:HandleEvent()
  end)
end

function SimpleMapDownCtrl:Refresh()
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    GetInst("UIManager"):Close(self.define.uiName)
    return
  end
  self.autoJumpCreate = false
  local mapInfo = self.model:GetMapInfo()
  self.norDesc = GetS(26095)
  if self.model:GetApdCode() then
    self.norDesc = string.format("%s(%s)", GetS(26095) or "", tostring(self.model:GetApdCode()))
  end
  if mapInfo then
    self:RefreshUIShow(mapInfo, true)
    standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "-", "view", {
      cid = tostring(mapInfo.owid)
    })
    standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Close", "view")
  else
    self:CloseSelfFrame()
  end
end

function SimpleMapDownCtrl:Reset()
  self.autoJumpCreate = false
end

function SimpleMapDownCtrl:OnUpdate()
end

function SimpleMapDownCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function SimpleMapDownCtrl:CloseBtnClicked()
  self:CloseSelfFrame()
  standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Close", "click")
end

function SimpleMapDownCtrl:CloseSelfFrame()
  local mapInfo = self.model:GetMapInfo()
  if mapInfo then
    local state = GetMapDownloadBtnState(mapInfo)
    if state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
    end
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function SimpleMapDownCtrl:HandleEvent()
  if not self.view.root:IsShown() then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  if "GE_WORLD_CHANGE" == arg1 then
    local ge = GameEventQue:getCurEvent()
    local mapInfo = self.model:GetMapInfo()
    local fromowid = ge.body.worldchange.fromowid
    if mapInfo and fromowid and fromowid == mapInfo.owid then
      self:RefreshUIShow(mapInfo)
    end
  end
end

function SimpleMapDownCtrl:RefreshUIShow(mapInfo, isFirst)
  local state = GetMapDownloadBtnState(mapInfo)
  self.view:UpdateDownloadProgress()
  local buttontype = state.buttontype
  if state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD and isFirst then
    buttontype = DOWNBTN_DOWNLOAD
  end
  self.view:UpdateBtnState(buttontype, mapInfo, isFirst)
  self.view:UpdateSizeText(mapInfo.size, state.progress or 0)
  if buttontype == DOWNBTN_DOWNLOAD then
    self.view:UpdateDesc(self.norDesc or GetS(26095))
  elseif buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
    self.view:UpdateDesc("\228\184\139\232\189\189\229\183\178\230\154\130\229\129\156\226\128\166\226\128\166")
  elseif buttontype == DOWNBTN_PAUSE_DOWNLOAD then
    self.view:UpdateDesc("\228\184\139\232\189\189\228\184\173\239\188\140\232\175\183\232\128\144\229\191\131\231\173\137\229\190\133\226\128\166\226\128\166")
    self.view:UpdateDownloadProgress(state.progress)
  elseif buttontype == DOWNBTN_ENTERWORLD then
    if self.autoJumpCreate then
      self.view:UpdateDesc("\229\156\176\229\155\190\228\184\139\232\189\189\229\174\140\230\136\144")
      self:CreateBtnClicked()
    else
      self.view:UpdateDesc(self.norDesc or GetS(26095))
    end
  end
end

function SimpleMapDownCtrl:EnterRoomSuccess(result, cid)
  self:CloseSelfFrame()
end

function SimpleMapDownCtrl:EnterRoomFail(result, cid)
end

function SimpleMapDownCtrl:DownloadBtnClicked()
  Log("DownloadBtnClicked:")
  local mapInfo = self.model:GetMapInfo()
  standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "DownloadMap", "click", {
    cid = tostring(mapInfo.owid)
  })
  if mapInfo then
    local state = GetMapDownloadBtnState(mapInfo)
    if state.buttontype == DOWNBTN_DOWNLOAD or state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
      self.autoJumpCreate = true
      DownloadMap(mapInfo, {})
      standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "DownloadMap", "map_download", {
        cid = tostring(mapInfo.owid)
      })
    end
  end
  if isEnableNewCreatRoom and isEnableNewCreatRoom() then
    self.autoJumpCreate = true
  end
end

function SimpleMapDownCtrl:ContinueBtnClicked()
  Log("ContinueBtnClicked:")
  local mapInfo = self.model:GetMapInfo()
  if mapInfo then
    local state = GetMapDownloadBtnState(mapInfo)
    if state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
      standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Continue", "click")
      DownloadMap(mapInfo, {})
    end
  end
end

function SimpleMapDownCtrl:PauseBtnClicked()
  Log("PauseBtnClicked:")
  local mapInfo = self.model:GetMapInfo()
  if mapInfo then
    local state = GetMapDownloadBtnState(mapInfo)
    if state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
      standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Pause", "click")
      StopDownloadMap(mapInfo)
    end
  end
end

function SimpleMapDownCtrl:CreateBtnClicked()
  Log("CreateRoomBtnClicked:")
  local mapInfo = self.model:GetMapInfo()
  if mapInfo then
    local state = GetMapDownloadBtnState(mapInfo)
    if state.buttontype == DOWNBTN_ENTERWORLD then
      local worldInfo = AccountManager:findWorldDesc(mapInfo.owid)
      local standby1 = ""
      standby1 = tostring(isMapOwner(worldInfo))
      standby1 = standby1 .. "2"
      standby1 = standby1 .. tostring(getMapWorldType(worldInfo))
      InsertStandReportGameOpenParamArg({
        standby1 = standby1,
        sceneid = 9918,
        cardid = "QUICK_MATCH_FAILED_POPUP",
        compid = "CreatRoom"
      })
      GetInst("ReportGameDataManager"):NewGameLoadParam("9918", "QUICK_MATCH_FAILED_POPUP", "CreatRoom")
      GetInst("ReportGameDataManager"):SetGameMapOwn(isMapOwner(worldInfo))
      GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().onlineMode)
      GetInst("ReportGameDataManager"):SetGameMapMode(worldInfo.worldtype)
      standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "CreatRoom", "click", {
        cid = tostring(mapInfo.owid),
        standby1 = standby1
      })
      if isEnableNewCreatRoom and isEnableNewCreatRoom() then
        CreateRoomFrameSetStartGameBtn_OnClick(mapInfo.owid, {
          maxPeople = 6,
          authority = 6,
          style = 0,
          password = "",
          name = mapInfo.name,
          backUp = false
        }, true)
      else
        local isRecommend = false
        FastOpenOnLine(tonumber(mapInfo.owid), isRecommend, true, true)
      end
      self:CloseSelfFrame()
    end
  end
end

function SimpleMapDownCtrl:RetryBtnClicked()
  Log("RetryBtnClicked:")
  standReportEvent(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Retry", "click")
  local mapInfo = self.model:GetMapInfo()
  InsertStandReportGameJoinParamArg({
    sceneid = self.define.ReportMain,
    cardid = "QUICK_MATCH_FAILED_POPUP",
    compid = "Retry"
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Retry")
  if mapInfo then
    RoomFrame_SetQuickMatchReportInfo(self.define.ReportMain, "QUICK_MATCH_FAILED_POPUP", "Retry")
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, mapInfo.owid)
    self:CloseSelfFrame()
  end
end
