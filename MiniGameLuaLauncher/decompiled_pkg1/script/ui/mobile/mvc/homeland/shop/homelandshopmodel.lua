local HomelandShopModel = Class("HomelandShopModel", ClassList.UIBaseModel)

function HomelandShopModel:Create(param)
  return ClassList.HomelandShopModel.new(param)
end

function HomelandShopModel:Init()
  self.data.tabOpenList = {}
  self.data.curTabType = self.define.tabType.Furniture
  self.data.refreshFlag = false
end

function HomelandShopModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function HomelandShopModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function HomelandShopModel:GetTabOpenList()
  return self.data.tabOpenList
end

function HomelandShopModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function HomelandShopModel:GetCurTabType()
  return self.data.curTabType
end

function HomelandShopModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end
