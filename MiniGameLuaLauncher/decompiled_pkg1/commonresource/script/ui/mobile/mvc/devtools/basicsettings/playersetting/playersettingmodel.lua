local PlayerSettingModel = Class("PlayerSettingModel", ClassList.UIBaseModel)

function PlayerSettingModel:Create(param)
  return ClassList.PlayerSettingModel.new(param)
end

function PlayerSettingModel:Init(param)
  self.data = {currPageIndex = 1}
  self.define = param.define
end

function PlayerSettingModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function PlayerSettingModel:SetChildIndex(index)
  self.data.currPageIndex = index
end

function PlayerSettingModel:GetChildIndex()
  return self.data.incomingParam.tabChildIndex
end
