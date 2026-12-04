local RentDebugCtrl = Class("RentDebugCtrl", ClassList.UIBaseCtrl)

function RentDebugCtrl:Create(param)
  local obj = ClassList.RentDebugCtrl.new(param)
  obj:AfterInit()
  return obj
end

function RentDebugCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function RentDebugCtrl:Init(param)
end

function RentDebugCtrl:AfterInit(param)
  self.define.DEFINE_DEFAULT_LIMIT_TIME = 5
  self.define.EVT_GEN_PREFIX = "RentDebugCtrl"
  self.define.step = {
    Init = 1,
    Check = 2,
    Uploading = 3,
    Req = 4,
    End = 5
  }
  self.define.errorCode = {
    [1] = "\230\137\190\228\184\141\229\136\176\230\136\191\233\151\180",
    [2] = "\229\156\176\229\155\190\228\184\141\230\148\175\230\140\129\229\188\128\229\144\175\228\186\145\230\156\141\230\136\191\233\151\180",
    [3] = "\229\156\176\229\155\190\229\155\160\229\174\161\230\160\184\231\138\182\230\128\129\230\151\160\230\179\149\229\188\128\229\144\175\228\186\145\230\156\141\230\136\191\233\151\180",
    [4] = "\229\156\176\229\155\190\228\184\141\229\173\152\229\156\168(\229\143\175\232\131\189\232\162\171\229\136\160\228\186\134)",
    [5] = "\230\178\161\230\156\137\232\182\179\229\164\159\231\154\132\230\156\141\229\138\161\229\153\168\232\181\132\230\186\144\229\188\128\229\144\175\228\186\145\230\156\141\230\136\191\233\151\180",
    [6] = "\229\174\162\230\136\183\231\171\175\228\184\142\228\186\145\230\156\141\231\137\136\230\156\172\228\184\141\229\140\185\233\133\141",
    [7] = "\228\186\145\230\156\141\230\136\191\233\151\180\229\140\185\233\133\141\232\182\133\230\151\182",
    [8] = "\229\136\155\229\187\186\228\186\145\230\156\141\230\136\191\233\151\180\233\162\145\231\142\135\233\153\144\229\136\182",
    [9] = "node\230\156\141\229\138\161\229\153\168\229\144\175\229\138\168\228\186\145\230\156\141\230\136\191\233\151\180\229\164\177\232\180\165",
    [10] = "\230\136\191\233\151\180\231\166\129\230\173\162\228\184\173\233\128\148\229\138\160\229\133\165",
    [11] = "\233\157\158\230\155\157\229\133\137\230\136\191\233\151\180",
    [12] = "\232\175\183\230\177\130node\230\156\141\229\138\161\229\153\168\229\136\155\229\187\186\230\136\191\233\151\180\232\182\133\230\151\182",
    [15] = "\230\136\191\233\151\180\229\183\178\230\187\161",
    [16] = "\229\156\176\229\155\190\230\136\191\233\151\180\229\173\152\230\161\163\228\184\141\229\173\152\229\156\168",
    [17] = "V2\230\142\165\229\143\163\228\184\173\231\154\132\228\184\154\229\138\161ID\228\184\141\229\173\152\229\156\168",
    [18] = "\229\156\176\229\155\190\231\166\129\230\173\162\232\174\191\233\151\174",
    [400] = "\229\174\162\230\136\183\231\171\175\232\175\183\230\177\130\229\143\130\230\149\176\233\148\153\232\175\175",
    [401] = "\232\190\190\229\136\176\228\186\134\229\174\162\230\136\183\231\171\175http\232\175\183\230\177\130\232\182\133\230\151\182\230\151\182\233\151\180",
    [403] = "\229\174\162\230\136\183\231\171\175\233\137\180\230\157\131\229\164\177\232\180\165",
    [500] = "\229\134\133\233\131\168\233\128\187\232\190\145\229\188\149\232\181\183\231\154\132\230\156\141\229\138\161\229\153\168\229\134\133\233\131\168\233\148\153\232\175\175",
    [501] = "\230\149\176\230\141\174\229\186\147\229\188\149\232\181\183\231\154\132\230\156\141\229\138\161\229\134\133\233\131\168\233\148\153\232\175\175",
    [502] = "\231\188\147\229\173\152\229\188\149\232\181\183\231\154\132\230\156\141\229\138\161\229\134\133\233\131\168\233\148\153\232\175\175",
    [503] = "\230\156\141\229\138\161\229\134\133\233\131\168\233\148\153\232\175\175(\230\156\170\231\159\165\230\158\154\228\184\190)",
    [504] = "\230\156\141\229\138\161\229\153\168\232\181\132\230\186\144\229\164\132\228\186\142\231\134\148\230\150\173\231\138\182\230\128\129"
  }
  self.evt_name = "Evt_MapUpload_Pro"
  self.startTime = os.time()
  self.sanboxEvtListener = {}
  self.sandBoxEvtHandler = self:FuncHandler(self, self.SandboxHandleEvent)
  self.step = self.define.step.Init
end

function RentDebugCtrl:Start()
  SandboxLua.eventDispatcher:CreateEvent(nil, self.evt_name)
end

function RentDebugCtrl:Refresh()
  self.startTime = os.time()
  self.debugWorldId = tostring(self.model:GetIncomingParam().worldId)
  local callBack = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.evt_name, self.sandBoxEvtHandler)
  table.insert(self.sanboxEvtListener, {
    evt = self.evt_name,
    callBack = callBack
  })
  if self.model:GetIncomingParam() then
  end
  self.view:ShowType(2)
  self:ToInitStep()
end

function RentDebugCtrl:Reset()
  for index, value in ipairs(self.sanboxEvtListener) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, value.evt, value.callBack)
  end
  self.sanboxEvtListener = {}
  self.debugWorldId = 0
end

function RentDebugCtrl:OnHide()
end

function RentDebugCtrl:OnUpdate()
  if self.view.root:IsShown() then
    self:RefreshUIShow()
  end
end

function RentDebugCtrl:CloseSelfFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function RentDebugCtrl:HandleEvent()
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

function RentDebugCtrl:SandboxHandleEvent(context)
  if self.view.root:IsShown() then
    local paramData = context:GetParamData() or {}
    local worldId = tostring(paramData.worldId)
    local codeStr = paramData.codeStr
    local codeValue = paramData.codeValue
    local isRentDebug = paramData.isRentDebug
    if isRentDebug and worldId == self.debugWorldId then
      if codeStr == "MapUploadNoModify" then
        if self.step == self.define.step.Uploading or self.step == self.define.step.Check then
          self:ToReqStep()
        end
      elseif codeStr == "MapUploadEnd" then
        if self.step == self.define.step.Uploading then
          GetInst("ShareArchiveInterface"):SaveRentDebugUploadInfo(worldId, paramData.shareVersion)
          self:ToReqStep()
        end
      elseif codeStr == "MapUploadFailed" then
        self:ToFailedEnd()
      elseif codeStr == "OKBtnOnClickPre" then
        if self.step == self.define.step.Init then
          self.step = self.define.step.Check
        end
      elseif codeStr == "OKBtnOnClick" and self.step == self.define.step.Check then
        if codeValue then
          self:ToUploadStep()
        else
          self:ToFailedEnd()
        end
      end
    end
  end
end

function RentDebugCtrl:ToInitStep()
  if not self.view.root:IsShown() then
    return
  end
  local param = self.model:GetIncomingParam()
  param.rentDebug = true
  self.step = self.define.step.Init
  self:RefreshUIShow("\229\136\157\229\167\139\229\140\150\228\184\173...")
  GetInst("UIManager"):Open("ShareArchive", param)
end

function RentDebugCtrl:ToUploadStep()
  if not self.view.root:IsShown() then
    return
  end
  self.step = self.define.step.Uploading
  self:RefreshUIShow("\230\149\176\230\141\174\228\184\138\228\188\160\228\184\173...")
end

function RentDebugCtrl:ToReqStep()
  if not self.view.root:IsShown() then
    return
  end
  self.step = self.define.step.Req
  self:RefreshUIShow("\228\186\145\230\156\141\232\191\158\230\142\165\228\184\173...")
  threadpool:work(function()
    local isOk = false
    repeat
      local worldDesc = AccountManager:findWorldDesc(tonumber(self.debugWorldId) or 0)
      if not worldDesc then
      else
        local owid = worldDesc.fromowid
        if owid == 0 then
          owid = worldDesc.worldid
        end
        local ret, tips, failedCode = GetInst("RoomService"):ReqCreateQuickupCSRoomByMap(owid, {
          forceQuickUpCSRoom = true,
          rentDebug = true,
          showLoadLoop = false
        })
        if not ret then
          self:ShowErrorCodeTip(math.floor((failedCode or 0) / 1000), failedCode)
        else
          isOk = true
          break -- pseudo-goto
        end
      end
    until true
    if not isOk then
      self:ToFailedEnd("\232\176\131\232\175\149\232\175\183\230\177\130\229\164\177\232\180\165")
    else
      self:ToSuccessEnd()
    end
  end)
end

function RentDebugCtrl:ShowErrorCodeTip(code, failedCode)
  if self.define.errorCode[code] then
    ShowGameTipsWithoutFilter(self.define.errorCode[code] .. "(" .. tostring(failedCode) .. ")", 3)
  else
    ShowGameTipsWithoutFilter(GetS(35888) .. "(" .. tostring(failedCode) .. ")", 3)
  end
end

function RentDebugCtrl:ToFailedEnd(tip)
  if not self.view.root:IsShown() then
    return
  end
  self.step = self.define.step.End
  self:RefreshUIShow("\232\176\131\232\175\149\232\175\183\230\177\130\229\164\177\232\180\165...")
  if tip then
    ShowGameTips(tostring(tip), 3)
  end
  self:CloseSelfFrame()
end

function RentDebugCtrl:ToSuccessEnd()
  if not self.view.root:IsShown() then
    return
  end
  self.step = self.define.step.End
  self:RefreshUIShow("\232\175\183\230\177\130\230\136\144\229\138\159...")
  self:CloseSelfFrame()
end

function RentDebugCtrl:RefreshUIShow(text)
  if text then
    self.stepText = text
  end
  self.view:OnUpdateTxt(self.stepText, os.time() - self.startTime)
end

function RentDebugCtrl:GetCostTime()
end
