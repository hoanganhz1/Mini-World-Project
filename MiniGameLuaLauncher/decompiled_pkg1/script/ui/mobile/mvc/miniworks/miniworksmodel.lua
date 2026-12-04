local MiniWorksModel = Class("MiniWorksModel", ClassList.UIBaseModel)

function MiniWorksModel:Create(param)
  return ClassList.MiniWorksModel.new(param)
end

function MiniWorksModel:Init()
  self.data.tabOpenList = {}
  self.data.curTabType = self.define.tabType.none
  self.data.isDetailPanelShow = false
end

function MiniWorksModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function MiniWorksModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function MiniWorksModel:GetTabOpenList()
  return self.data.tabOpenList
end

function MiniWorksModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function MiniWorksModel:GetCurTabType()
  return self.data.curTabType
end

function MiniWorksModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function MiniWorksModel:GetDetailPanel()
  return self.data.isDetailPanelShow
end

function MiniWorksModel:SetDetailPanel(bshow)
  self.data.isDetailPanelShow = bshow
end
