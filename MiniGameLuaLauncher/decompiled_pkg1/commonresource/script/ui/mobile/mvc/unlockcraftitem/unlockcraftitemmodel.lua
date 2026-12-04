local UnlockCraftItemModel = Class("UnlockCraftItemModel", ClassList.UIBaseModel)

function UnlockCraftItemModel:Create(param)
  return ClassList.UnlockCraftItemModel.new(param)
end

function UnlockCraftItemModel:Init()
  self.data.exampleData = {}
  self.data.exampleData.titles = nil
  self.data.exampleData.selectType = self.define.selectTypeEnum.none
  self.data.exampleData.selectTimes = 0
end

function UnlockCraftItemModel:GetSelectType()
  return self.data.exampleData.selectType
end

function UnlockCraftItemModel:SetSelectType(selectType)
  self.data.exampleData.selectType = selectType
end

function UnlockCraftItemModel:GetSelectTimes()
  return self.data.exampleData.selectTimes
end

function UnlockCraftItemModel:SetSelectTimes(selectTimes)
  self.data.exampleData.selectTimes = selectTimes
end

function UnlockCraftItemModel:GetTitles()
  return self.data.exampleData.titles
end

function UnlockCraftItemModel:SetTitles(titles)
  self.data.exampleData.titles = titles
end

function UnlockCraftItemModel:SetShowCnt(cnt)
  self.data.showCnt = cnt
end

function UnlockCraftItemModel:GetShowCnt()
  return self.data.showCnt or 0
end
