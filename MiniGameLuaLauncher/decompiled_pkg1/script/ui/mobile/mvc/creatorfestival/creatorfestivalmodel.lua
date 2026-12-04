local CreatorFestivalModel = Class("CreatorFestivalModel", ClassList.UIBaseModel)

function CreatorFestivalModel:Create(param)
  return ClassList.CreatorFestivalModel.new(param)
end

function CreatorFestivalModel:Init()
  self.data.tabId = 1
end

function CreatorFestivalModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function CreatorFestivalModel:GetIncomingParam()
  return self.data.incomingParam
end

function CreatorFestivalModel:SetCurTabId(tabId)
end
