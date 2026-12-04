local ModsLibCreateCtrl = Class("ModsLibCreateCtrl", ClassList.UIBaseCtrl)

function ModsLibCreateCtrl:Create(param)
  return ClassList.ModsLibCreateCtrl.new(param)
end

function ModsLibCreateCtrl:Init(param)
  self.define.TYPE_BLOCK = 1
  self.define.TYPE_ACTOR = 2
  self.define.TYPE_ITEM = 3
  self.define.TYPE_RECIPE = 4
  self.define.TYPE_SMELT = 5
  self.define.TYPE_PLOT = 6
  self.define.BtnDescID = {
    3931,
    3932,
    3933,
    1231,
    1230,
    11006,
    9550
  }
  self.enableEscapeClose = true
end

function ModsLibCreateCtrl:Start()
end

function ModsLibCreateCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  self.view:Update(incomingParam.createType)
end

function ModsLibCreateCtrl:Reset()
end

function ModsLibCreateCtrl:OnCloseBtnClick()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnCreateBtnClick then
    incomingParam.OnCreateBtnClick(0)
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function ModsLibCreateCtrl:OnCreateBtnClick()
  local index = this:GetClientID()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnCreateBtnClick then
    incomingParam.OnCreateBtnClick(index)
  end
  GetInst("UIManager"):Close(self.define.uiName)
end
