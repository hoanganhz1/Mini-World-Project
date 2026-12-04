local CloudServerDilatationCtrl = Class("CloudServerDilatationCtrl", ClassList.UIBaseCtrl)

function CloudServerDilatationCtrl:Create(param)
  return ClassList.CloudServerDilatationCtrl.new(param)
end

function CloudServerDilatationCtrl:Init(param)
  self.define.optionOffsetX = 30
  self.define.optionOffsetY = 40
  self.define.optionHeight = 154
  self.define.optionWidth = 124
  self.define.optionNum = 10
end

function CloudServerDilatationCtrl:Start()
  self:ShowDilatation()
end

function CloudServerDilatationCtrl:Refresh()
end

function CloudServerDilatationCtrl:Reset()
end

function CloudServerDilatationCtrl:ShowDilatation()
  local selfCoinNum = self.model:GetSelfCoinNum()
  local optionListData = self.model:GetDilatationData()
  local selectIndex = self.model:GetCurSelectedIndex()
  self.view:ShowOptionList(selectIndex, optionListData)
  self.view:SetSelfCoinNum(selfCoinNum)
end

function CloudServerDilatationCtrl:OptionClicked()
  local id = this:GetClientID()
  local lastSelectIndex = self.model:GetCurSelectedIndex()
  local data = self.model:GetCurSelectedData()
  self.model:SetCurSelectedIndex(id)
  self.view:SetSelectOptionInfo(id, lastSelectIndex, data)
end
