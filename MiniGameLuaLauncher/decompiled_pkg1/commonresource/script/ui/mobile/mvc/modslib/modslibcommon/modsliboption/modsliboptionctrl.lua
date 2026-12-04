local ModsLibOptionCtrl = Class("ModsLibOptionCtrl", ClassList.UIBaseCtrl)

function ModsLibOptionCtrl:Create(param)
  return ClassList.ModsLibOptionCtrl.new(param)
end

function ModsLibOptionCtrl:Init(param)
  self.define.OptionItemCount = 20
  self.define.OptionWidth = 533
  self.define.OptionHeight = 50
  self.define.OptionOffsetY = 15
end

function ModsLibOptionCtrl:Start()
end

function ModsLibOptionCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  self.view:Update(incomingParam)
end

function ModsLibOptionCtrl:Reset()
end

function ModsLibOptionCtrl:OnClose(strType, index)
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnClose then
    incomingParam.OnClose(strType, index)
  end
end

function ModsLibOptionCtrl:CloseBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OnClose("cancel", 0)
end

function ModsLibOptionCtrl:OptionOnClick(index)
  local index = this:GetClientID()
  GetInst("UIManager"):Close(self.define.uiName)
  self:OnClose("ok", index)
end
