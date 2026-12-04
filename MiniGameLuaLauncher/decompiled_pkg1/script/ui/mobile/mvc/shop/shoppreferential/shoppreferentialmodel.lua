local ShopPreferentialModel = Class("ShopPreferentialModel", ClassList.UIBaseModel)

function ShopPreferentialModel:Create(param)
  return ClassList.ShopPreferentialModel.new(param)
end

function ShopPreferentialModel:Init()
  self.data.openView = {}
  self.data.curTabType = self.define.tabType.gift
end

function ShopPreferentialModel:GetCurTabType()
  return self.data.curTabType
end

function ShopPreferentialModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function ShopPreferentialModel:AddTabToOpenList(tabType)
  self.data.openView[tabType] = true
end

function ShopPreferentialModel:DeleteTabFromOpenList(tabType)
  self.data.openView[tabType] = nil
end

function ShopPreferentialModel:GetTabOpenList()
  return self.data.openView
end

function ShopPreferentialModel:ClearTabOpenList()
  self.data.openView = {}
end

return ShopPreferentialModel
