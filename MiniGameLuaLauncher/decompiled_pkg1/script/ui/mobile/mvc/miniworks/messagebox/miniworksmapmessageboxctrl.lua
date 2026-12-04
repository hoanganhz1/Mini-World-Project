local MiniWorksMapMessageBoxCtrl = Class("MiniWorksMapMessageBoxCtrl", ClassList.UIBaseCtrl)

function MiniWorksMapMessageBoxCtrl:Create(param)
  return ClassList.MiniWorksMapMessageBoxCtrl.new(param)
end

function MiniWorksMapMessageBoxCtrl:Init(param)
end

function MiniWorksMapMessageBoxCtrl:Start()
  self:AddGameEvent()
end

function MiniWorksMapMessageBoxCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.CreateByTmpWorldEnd, function(context)
    NewEventBridgeOldEvent(GameEventType.CreateByTmpWorldEnd, context)
    arg1 = GameEventType.CreateByTmpWorldEnd
    self:HandleEvent()
  end)
end

function MiniWorksMapMessageBoxCtrl:Refresh()
  self.model:InitData()
  self.view:SetContent(self.model:GetContentData())
end

function MiniWorksMapMessageBoxCtrl:Reset()
end

function MiniWorksMapMessageBoxCtrl:Show()
end

function MiniWorksMapMessageBoxCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MiniWorksMapMessageBoxCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  if arg1 == "GE_CREATEBYTMPWORLD_END" and eventData then
    GetInst("TempMapInterface"):OnAsyncCreateWorldCall(eventData.body.worldchange.fromowid or 0, eventData.body.worldchange.owid or 0, eventData.body.worldchange.from_http or -1)
  end
end

function MiniWorksMapMessageBoxCtrl:ConfirmBtnClicked()
  local incomingParam = self.model:GetIncomingParam()
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(incomingParam.owid)
  ReqUseTempMap(worlddesc.fromowid, incomingParam.owid, function(wid, wid2, ts, sign)
    HideLobby()
    local callback = self.model:GetCallbackFun()
    if callback then
      callback(wid, wid2, ts, sign)
    end
    self:CloseBtnClicked()
  end)
end
