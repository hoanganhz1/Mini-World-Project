local RoomMatchNewCtrl = Class("RoomMatchNewCtrl", ClassList.UIBaseCtrl)

function RoomMatchNewCtrl:Create(param)
  return ClassList.RoomMatchNewCtrl.new(param)
end

function RoomMatchNewCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function RoomMatchNewCtrl:Init(param)
  self.define.DEFINE_DEFAULT_LIMIT_TIME = 5
  self.define.DEFINE_HTTP_REQ_OUT_TIME = 2
  self.define.EVT_GEN_PREFIX = "RoomMatchNewCtrl"
end

function RoomMatchNewCtrl:Start()
  self:RegisterEvent("GIE_RSCONNECT_RESULT")
  self:RegisterEvent("GIE_RSCONNECT_RENT_RESULT")
  self:AddGameEvent()
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RESULT", self.define.EVT_GEN_PREFIX)
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RENT_RESULT", self.define.EVT_GEN_PREFIX)
  self.view.root:setUpdateTime(0.05)
end

function RoomMatchNewCtrl:AddGameEvent()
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

function RoomMatchNewCtrl:Refresh()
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

function RoomMatchNewCtrl:Reset()
end

function RoomMatchNewCtrl:OnHide()
  self.model:StopMatch(nil, true)
end

function RoomMatchNewCtrl:OnUpdate()
  if self.view.root:IsShown() then
    self.view:OnUpdateTxt(self.model:GetCostTime())
    local overtime, genkey = self.model:IsOverTime()
    if overtime and genkey then
      self:StopMatch(genkey)
    end
  end
end

function RoomMatchNewCtrl:CloseSelfFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function RoomMatchNewCtrl:HandleEvent()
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

function RoomMatchNewCtrl:RefreshUIShow(txt, type)
  self.view:UpdateView(txt, type)
end

function RoomMatchNewCtrl:ReportJoinFailed(suc, rptInfos)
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
  end
end

function RoomMatchNewCtrl:StopMatch(genkey, force)
  if not self.view.root:IsShown() then
    return
  end
  local customCallBack
  local curMapwid = self.model:GetMapwid()
  if self.model:GetIncomingParam() and "function" == type(self.model:GetIncomingParam().callback) then
    customCallBack = self.model:GetIncomingParam().callback
  end
  if genkey == nil or force then
    local _, rptInfo = self.model:StopMatch(nil, true)
    self:CloseSelfFrame()
    self:ReportJoinFailed(true, rptInfo)
  else
    local ret, rptInfo, requestid = self.model:StopMatch(genkey)
    if ret then
      self:CloseSelfFrame()
      if not ClientCurGame or not ClientCurGame:isInGame() then
        self:ReportJoinFailed(false, rptInfo)
        if customCallBack then
          customCallBack(false, tipFailedCode)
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
