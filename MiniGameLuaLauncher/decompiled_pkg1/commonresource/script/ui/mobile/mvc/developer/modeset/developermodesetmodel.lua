local DeveloperModeSetModel = Class("DeveloperModeSetModel", ClassList.UIBaseModel)

function DeveloperModeSetModel:Create(param)
  return ClassList.DeveloperModeSetModel.new(param)
end

function DeveloperModeSetModel:Init()
  self.data.selectTabType = 0
end

function DeveloperModeSetModel:GetTabType()
  return self.data.selectTabType
end

function DeveloperModeSetModel:SetTabType(tabType)
  self.data.selectTabType = tabType
end
