local MiniWorksMapModel = Class("MiniWorksMapModel", ClassList.UIBaseModel)

function MiniWorksMapModel:Create(param)
  return ClassList.MiniWorksMapModel.new(param)
end

function MiniWorksMapModel:Init()
  self.data.tabOpenList = {}
  self.data.curTabType = self.define.tabType.none
end

function MiniWorksMapModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function MiniWorksMapModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function MiniWorksMapModel:GetTabOpenList()
  return self.data.tabOpenList
end

function MiniWorksMapModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function MiniWorksMapModel:GetCurTabType()
  return self.data.curTabType
end

function MiniWorksMapModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end
