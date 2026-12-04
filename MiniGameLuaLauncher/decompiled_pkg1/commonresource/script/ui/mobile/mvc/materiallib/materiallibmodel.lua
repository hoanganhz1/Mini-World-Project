local MaterialLibModel = Class("MaterialLibModel", ClassList.UIBaseModel)

function MaterialLibModel:Create(param)
  return ClassList.MaterialLibModel.new(param)
end

function MaterialLibModel:Init()
  self.data.tabIndex = 0
  self.data.childTabIndexs = {}
  self.data.tabOpenList = {}
  self.data.curGMCmd = self.define.gmCmd.none
end

function MaterialLibModel:SetTabIndex(index)
  self.data.tabIndex = index
end

function MaterialLibModel:GetTabIndex()
  return self.data.tabIndex
end

function MaterialLibModel:SetChildTabIndex(index)
  self.data.childTabIndexs[self.data.tabIndex] = index
end

function MaterialLibModel:GetChildTabIndex(curTabIndex)
  local curTabIndex = curTabIndex or self.data.tabIndex
  return self.data.childTabIndexs[curTabIndex]
end

function MaterialLibModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function MaterialLibModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function MaterialLibModel:GetTabOpenList()
  return self.data.tabOpenList
end

function MaterialLibModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function MaterialLibModel:GetCurGMCmd()
  return self.data.curGMCmd
end

function MaterialLibModel:SetCurGMCmd(gmCmd)
  self.data.curGMCmd = gmCmd or self.define.gmCmd.none
end
