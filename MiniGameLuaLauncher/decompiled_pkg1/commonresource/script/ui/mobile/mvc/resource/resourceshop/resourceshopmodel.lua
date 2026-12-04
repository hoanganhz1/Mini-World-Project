local ResourceShopModel = Class("ResourceShopModel", ClassList.UIBaseModel)

function ResourceShopModel:Create(param)
  return ClassList.ResourceShopModel.new(param)
end

function ResourceShopModel:Init()
  self.data.tabIndex = 0
  self.data.childTabIndexs = {}
  self.data.tabOpenList = {}
  self.data.curGMCmd = self.define.gmCmd.none
end

function ResourceShopModel:SetTabIndex(index)
  self.data.tabIndex = index
end

function ResourceShopModel:GetTabIndex()
  return self.data.tabIndex
end

function ResourceShopModel:SetChildTabIndex(index)
  self.data.childTabIndexs[self.data.tabIndex] = index
end

function ResourceShopModel:GetChildTabIndex(curTabIndex)
  local curTabIndex = curTabIndex or self.data.tabIndex
  return self.data.childTabIndexs[curTabIndex]
end

function ResourceShopModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function ResourceShopModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function ResourceShopModel:GetTabOpenList()
  return self.data.tabOpenList
end

function ResourceShopModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function ResourceShopModel:GetCurGMCmd()
  return self.data.curGMCmd
end

function ResourceShopModel:SetCurGMCmd(gmCmd)
  self.data.curGMCmd = gmCmd or self.define.gmCmd.none
end
