local NewbieMapCreateModel = Class("NewbieMapCreateModel", ClassList.UIBaseModel)

function NewbieMapCreateModel:Create(params)
  return ClassList.NewbieMapCreateModel.new(params)
end

function NewbieMapCreateModel:Init(param)
  self.super:Init(param)
  Log("=======NewbieMapCreateModel:Init()=======")
  self:Reset()
end

function NewbieMapCreateModel:GetCurSelPageIndex()
  return self:GetByKey("curSelPageIndex")
end

function NewbieMapCreateModel:SetCurSelPageIndex(pageIndex)
  self:SetByKey("curSelPageIndex", pageIndex)
end

function NewbieMapCreateModel:Reset()
  self:SetByKey("curSelPageIndex", 1)
end
