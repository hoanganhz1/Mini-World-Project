local TemplateModel = Class("TemplateModel", ClassList.UIBaseModel)

function TemplateModel:Create(param)
  return ClassList.TemplateModel.new(param)
end

function TemplateModel:Init()
  self.data.exampleData = {}
  self.data.exampleData.titles = nil
  self.data.exampleData.selectType = self.define.selectTypeEnum.none
  self.data.exampleData.selectTimes = 0
end

function TemplateModel:GetSelectType()
  return self.data.exampleData.selectType
end

function TemplateModel:SetSelectType(selectType)
  self.data.exampleData.selectType = selectType
end

function TemplateModel:GetSelectTimes()
  return self.data.exampleData.selectTimes
end

function TemplateModel:SetSelectTimes(selectTimes)
  self.data.exampleData.selectTimes = selectTimes
end

function TemplateModel:GetTitles()
  return self.data.exampleData.titles
end

function TemplateModel:SetTitles(titles)
  self.data.exampleData.titles = titles
end
