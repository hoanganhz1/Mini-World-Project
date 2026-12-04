local RoomMatchCtrl = Class("RoomMatchCtrl", ClassList.UIBaseCtrl)

function RoomMatchCtrl:Create(param)
  return ClassList.RoomMatchCtrl.new(param)
end

function RoomMatchCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function RoomMatchCtrl:Init(param)
  self.define.DEFINE_DEFAULT_LIMIT_TIME = 5
  self.define.DEFINE_HTTP_REQ_OUT_TIME = 2
  self.define.EVT_GEN_PREFIX = "RoomMatchCtrl"
end

function RoomMatchCtrl:Start()
  self:AddGameEvent()
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RESULT", self.define.EVT_GEN_PREFIX)
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RENT_RESULT", self.define.EVT_GEN_PREFIX)
  self.view.root:setUpdateTime(0.05)
end

function RoomMatchCtrl:Refresh()
  self.model:StopMatch(nil, true)
  if self.model:GetIncomingParam() and self.model:GetIncomingParam().reportGameJoinParam then
    InsertStandReportGameJoinParamArg(self.model:GetIncomingParam().reportGameJoinParam)
    local reportGameJoinParam = self.model:GetIncomingParam().reportGameJoinParam
    GetInst("ReportGameDataManager"):NewGameJoinParam(reportGameJoinParam.sceneid, reportGameJoinParam.cardid, reportGameJoinParam.compid, reportGameJoinParam.trace_id, reportGameJoinParam.alg_inter, reportGameJoinParam.requestid)
    GetInst("ReportGameDataManager"):SetJoinSlot(reportGameJoinParam.slot)
    self.cacheReportGameJoinParam = self.model:GetIncomingParam().reportGameJoinParam
  end
  if self.model:GetIncomingParam() then
    self.view:ShowType(self.model:GetIncomingParam().loadingType)
  else
    self.view:ShowType()
  end
  self.model:StartMatch()
end

function RoomMatchCtrl:Reset()
end

function RoomMatchCtrl:OnHide()
  self.model:StopMatch(nil, true)
end

function RoomMatchCtrl:OnUpdate()
  if self.view.root:IsShown() then
    self.view:OnUpdateTxt(self.model:GetCostTime())
    local overtime, genkey = self.model:IsOverTime()
    if overtime and genkey then
      self:StopMatch(genkey)
    end
  end
end

function RoomMatchCtrl:CloseSelfFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function RoomMatchCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.RsconnectResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RsconnectResult, context)
    arg1 = GameEventType.RsconnectResult
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RsConnectRentResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RsConnectRentResult, context)
    arg1 = GameEventType.RsConnectRentResult
    self:HandleEvent()
  end)
end

function RoomMatchCtrl:HandleEvent()
  if not self.view.root:IsShown() then
    return
  end
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent(), self.define.EVT_GEN_PREFIX) then
    return
  end
  local ge = GameEventQue:getCurEvent()
  local evt = arg1
  self.model:HandleEvent(evt, ge, ge.genid)
end

function RoomMatchCtrl:RefreshUIShow(txt, type)
  self.view:UpdateView(txt, type)
end

function RoomMatchCtrl:ReportJoinFailed(suc, rptInfos)
  if rptInfos and next(rptInfos) then
    local rtb = self.cacheReportGameJoinParam or {}
    if rptInfos.descNum > 0 then
      local eventTb = {
        standby1 = table.concat(rptInfos.failedCode or {}, ","),
        standby2 = rptInfos.totleNum or 0,
        standby3 = suc and 1 or 0,
        slot = rptInfos.reqStep,
        trace_id = rtb.trace_id
      }
      standReportEvent(rtb.sceneid or "", rtb.cardid or "", rtb.compid or "", "game_join_failed_2", eventTb)
    elseif not suc then
      local eventTb = {
        standby1 = table.concat(rptInfos.failedCode or {}, ","),
        standby2 = rptInfos.totleNum or 0,
        standby3 = 3,
        slot = rptInfos.reqStep,
        trace_id = rtb.trace_id
      }
      standReportEvent(rtb.sceneid or "", rtb.cardid or "", rtb.compid or "", "game_join_failed_2", eventTb)
    end
    inGameReportMgr:GetInst():endReportScheduler()
    GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eCid_forCrashReport)
  end
end

function RoomMatchCtrl:StopMatch(genkey, force)
  if not self.view.root:IsShown() then
    return
  end
  local customCallBack
  local curMapwid = self.model:GetMapwid()
  local forceQuickUpCSRoom = self.model:GetIncomingParam().forceQuickUpCSRoom
  if self.model:GetIncomingParam() and "function" == type(self.model:GetIncomingParam().callback) then
    customCallBack = self.model:GetIncomingParam().callback
  end
  if genkey == nil or force then
    local _, rptInfo = self.model:StopMatch(nil, true)
    self:CloseSelfFrame()
    self:ReportJoinFailed(true, rptInfo)
    if customCallBack then
      customCallBack(true)
    end
  else
    local autoCSRoomCheck = self.model:GetRoomTypeCondition()[AllRoomManager.RoomType.QuickupCloudServer]
    local ret, rptInfo, requestid = self.model:StopMatch(genkey)
    if ret then
      self:CloseSelfFrame()
      if not ClientCurGame or not ClientCurGame:isInGame() then
        self:ReportJoinFailed(false, rptInfo)
        local quickupOuttime = rptInfo.lastTime and rptInfo.lastTime > 1 and rptInfo.lastTime or 1
        local tipFailedCode
        if curMapwid ~= 0 and autoCSRoomCheck then
          if not ns_version or not ns_version.closeRoomMatchGroundCloud then
            forceQuickUpCSRoom = true
            quickupOuttime = self.model:GetTimeLimit()
            if ns_version and "number" == type(ns_version.allCloudABOneKeyRentTime) then
              local lastTime = ns_version.allCloudABOneKeyRentTime
              if lastTime < 5 then
                lastTime = 5
              end
              if quickupOuttime < lastTime then
                quickupOuttime = lastTime
              end
            end
          end
          if forceQuickUpCSRoom or GetInst("RoomService"):CheckMapSupportQuickupRent(curMapwid) then
            local function successCall()
              if customCallBack then
                customCallBack(true)
              end
            end
            
            local ret, tips, failed_code = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(curMapwid, {
              outtime = quickupOuttime,
              requestid = requestid,
              successCall = successCall,
              forceQuickUpCSRoom = forceQuickUpCSRoom
            })
            if ret then
              return
            else
              tipFailedCode = failed_code
            end
          end
        end
        if customCallBack then
          customCallBack(false, tipFailedCode)
        elseif forceQuickUpCSRoom then
          if tipFailedCode then
            ShowGameTips(string.format("%s(%s)", GetS(26099) or "", tostring(tipFailedCode)))
          else
            ShowGameTips(GetS(26099))
          end
        else
          local tips = GetS(26005)
          if tipFailedCode then
            tips = string.format("%s(%s)", GetS(26005) or "", tostring(tipFailedCode))
          end
          local param = {
            tip = tips,
            mapwid = 0,
            curHostUin = "",
            showType = 1
          }
          GetInst("UIManager"):Open("NRSConnectLost", param)
        end
      else
        self:ReportJoinFailed(true, rptInfo)
        if customCallBack then
          customCallBack(true)
        end
      end
    end
  end
end
