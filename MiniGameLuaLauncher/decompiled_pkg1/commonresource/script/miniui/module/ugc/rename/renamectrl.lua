local RenameCtrl = ClassEx("RenameCtrl", ClassList.UIBaseCtrl)

function RenameCtrl:Create(param)
  return ClassList.RenameCtrl.new(param)
end

function RenameCtrl:Init(param)
  self.param = param
end

function RenameCtrl:Start()
end

function RenameCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.okBtn, UIEventType_Click, function(obj, context)
      self:ConfirmBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.okBtnRight, UIEventType_Click, function(obj, context)
      self:ConfirmBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.cancleBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
  end
end

function RenameCtrl:Refresh()
  local name = self.model:GetIncomingParam().name
  local title = self.model:GetIncomingParam().title
  local controllerIndex = self.model:GetIncomingParam().controllerIndex
  local placeHolder = self.model:GetIncomingParam().placeHolder
  self.view:SetName(name)
  self.view:SetTitle(title)
  self.view:SetControllerIndex(controllerIndex)
  if placeHolder and placeHolder ~= "" then
    self.view:SetPlaceHolder(placeHolder)
  end
  if not self.param.notChangeForce then
    self.view:changeFocus()
  end
end

function RenameCtrl:Reset()
end

function RenameCtrl:OnRemove()
end

function RenameCtrl:FGUIHandleEvent(eventName)
end

function RenameCtrl:ConfirmBtnClicked()
  local name = self.view:GetName()
  local filterStr = DefMgr:filterString(name, true)
  if filterStr ~= name or FilterMgr.GetFilterScore(name) then
    self.view:SetName("")
    ShowGameTips(GetS(121), 3)
  else
    if name == "" then
      name = self.model:GetIncomingParam().name
    end
    local callback = self.model:GetIncomingParam().callback
    local checkStringCallBack = self.model:GetIncomingParam().checkStringCallBack
    if checkStringCallBack and checkStringCallBack(name) == false then
      return
    end
    threadpool:work(function()
      callback(name)
      self:CloseBtnClicked()
    end)
  end
end

function RenameCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("RenameAutoGen")
end
