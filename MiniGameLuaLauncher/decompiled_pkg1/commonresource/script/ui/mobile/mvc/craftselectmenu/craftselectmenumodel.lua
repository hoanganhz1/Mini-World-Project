local CraftSelectMenuModel = Class("CraftSelectMenuModel", ClassList.UIBaseModel)

function CraftSelectMenuModel:Create(param)
  return ClassList.CraftSelectMenuModel.new(param)
end

function CraftSelectMenuModel:Init()
  self.data.exampleData = {}
  self.data.exampleData.titles = nil
  self.data.exampleData.selectType = self.define.selectTypeEnum.none
  self.data.exampleData.selectTimes = 0
end

function CraftSelectMenuModel:GetSelectType()
  return self.data.exampleData.selectType
end

function CraftSelectMenuModel:SetSelectType(selectType)
  self.data.exampleData.selectType = selectType
end

function CraftSelectMenuModel:GetSelectTimes()
  return self.data.exampleData.selectTimes
end

function CraftSelectMenuModel:SetSelectTimes(selectTimes)
  self.data.exampleData.selectTimes = selectTimes
end

function CraftSelectMenuModel:GetTitles()
  return self.data.exampleData.titles
end

function CraftSelectMenuModel:SetTitles(titles)
  self.data.exampleData.titles = titles
end
