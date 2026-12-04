local ShopGashaponModel = Class("ShopGashaponModel", ClassList.UIBaseModel)

function ShopGashaponModel:Create(param)
  return ClassList.ShopGashaponModel.new(param)
end

function ShopGashaponModel:Init()
  self.data.tabOpenList = {}
  self.data.curTabType = self.define.tabType.none
end

function ShopGashaponModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function ShopGashaponModel:GetTabOpenList()
  return self.data.tabOpenList
end

function ShopGashaponModel:GetCurTabType()
  return self.data.curTabType
end

function ShopGashaponModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end
