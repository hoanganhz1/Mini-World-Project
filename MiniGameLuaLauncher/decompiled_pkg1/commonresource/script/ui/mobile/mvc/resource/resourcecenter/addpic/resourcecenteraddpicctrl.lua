local ResourceCenterAddPicCtrl = Class("ResourceCenterAddPicCtrl", ClassList.UIBaseCtrl)

function ResourceCenterAddPicCtrl:Create(param)
  return ClassList.ResourceCenterAddPicCtrl.new(param)
end

function ResourceCenterAddPicCtrl:Init(param)
end

function ResourceCenterAddPicCtrl:Start()
end

function ResourceCenterAddPicCtrl:Refresh()
  local str = self.model:getIncomeName()
  self.view:SetEditText(str)
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  local data = self.model:GetIncomingParam()
  if data.fromPicSelector ~= nil then
    self.view.root:SetFrameStrataInt(5)
    self.view.Content:SetFrameStrataInt(5)
    self.view.NameEdit:SetFrameStrataInt(5)
    self.view.OkBtn:SetFrameStrataInt(5)
    self.view.CloseBtn:SetFrameStrataInt(5)
  else
    self.view.root:SetFrameStrataInt(4)
    self.view.Content:SetFrameStrataInt(4)
    self.view.NameEdit:SetFrameStrataInt(4)
    self.view.OkBtn:SetFrameStrataInt(4)
    self.view.CloseBtn:SetFrameStrataInt(4)
  end
end

function ResourceCenterAddPicCtrl:Reset()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
  self.model:SetIncomingParam(nil)
  self.view:SetEditText("")
end

function ResourceCenterAddPicCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ResourceCenterAddPicCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ResourceCenterAddPicCtrl:ConfirmBtnClicked()
  local data = self.model:GetIncomingParam()
  local str_name = self.view:GetEditText()
  if str_name == nil or str_name == "" then
    ShowGameTips(GetS(16169))
    return
  end
  print("ResourceCenterAddPicCtrl:ConfirmBtnClicked()--", str_name)
  if data.opType == "add" and data.callback then
    data.callback(str_name)
  elseif data.opType == "modify" and data.callback then
    data.callback(str_name)
  end
  self:CloseBtnClicked()
end
