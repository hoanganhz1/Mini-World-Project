local VisualCodeSearchMainView = ClassEx("VisualCodeSearchMainView")
local resultNodeCfg = {
  [VisualCodeDef.VCSearchResultType.CodeBlock] = {
    GetScriptNode = function(param)
      return ClassList.VCSearchResultCodeBlock.new(param)
    end,
    RefreshUINode = function(uiNode, pos)
      uiNode:setPosition(pos.x, pos.y)
      return uiNode
    end
  },
  [VisualCodeDef.VCSearchResultType.CodeBlockSelector] = {
    GetScriptNode = function(param)
      return ClassList.VCSearchResultCodeBlock.new(param)
    end,
    RefreshUINode = function(uiNode, pos)
      uiNode:setPosition(pos.x, pos.y)
      return uiNode
    end
  },
  [VisualCodeDef.VCSearchResultType.EnumSelector] = {
    GetScriptNode = function(param)
      return ClassList.VCSearchResultEnum.new(param)
    end,
    RefreshUINode = function(uiNode, pos)
      uiNode:setPosition(pos.x, pos.y)
      return uiNode
    end
  }
}

function VisualCodeSearchMainView:Create(param)
  return ClassList.VisualCodeSearchMainView.new(param)
end

function VisualCodeSearchMainView:Init(param)
  self.root = param.root
  self.curResultType = nil
  self:InitUI()
end

function VisualCodeSearchMainView:InitUI()
  self.widgets = {}
  self.widgets.main = self.root
  self.widgets.closeBtnCfg = self.widgets.main:getChild("closeBtnCfg")
  self.widgets.closeBtnSelector = self.widgets.main:getChild("closeBtnSelector")
  self.widgets.tagPanel = self.widgets.main:getChild("tagPanel")
  self.widgets.recentSearchPanel = self.widgets.tagPanel:getChild("recentSearchPanel")
  self.widgets.officalTagPanel = self.widgets.tagPanel:getChild("officalTagPanel")
  self.widgets.tagPanelRecentSearchList = self.widgets.recentSearchPanel:getChild("recentSearchList")
  self.widgets.tagPanelofficalTagText = self.widgets.officalTagPanel:getChild("officalTagText")
  self.widgets.tagPanelofficalTagStringList = self.widgets.officalTagPanel:getChild("officalTagList")
  self.widgets.tagPanelClearRecentSearchBtn = self.widgets.recentSearchPanel:getChild("clearRecentSearchBtn")
  self.widgets.inputBar = self.widgets.main:getChildByPath("inputBar")
  self.widgets.whitebg = self.widgets.main:getChildByPath("whitebg")
  self.widgets.inputBkg = self.widgets.main:getChildByPath("inputBkg")
  self.whitebgInitWidth = self.widgets.whitebg:getWidth()
  self.widgets.empty = self.widgets.main:getChild("empty")
  self.widgets.emptyTip = self.widgets.main:getChild("emptyTip")
  self.widgets.resultPanel = self.widgets.main:getChild("VCSearchResult")
  self.widgets.resultPanel:setVisible(false)
  self.uiController = self.widgets.main:getController("cUI")
end

function VisualCodeSearchMainView:OnShow(searchType, blockTypeID)
  if searchType == VisualCodeDef.VCSearchResultType.CodeBlock then
    self.uiController:setSelectedIndex(0)
    self:ReSetListWidth(blockTypeID)
  else
    self.uiController:setSelectedIndex(1)
    self.widgets.whitebg:setPosition(0, 0)
    self.widgets.resultPanel:setPosition(24, 128)
    self.widgets.inputBkg:setWidth(293)
  end
end

function VisualCodeSearchMainView:ReSetListWidth(idx)
  local width = GetInst("VisualCodeDataManager"):GetToolListWidth(idx)
  local inv = width - VisualCodeDef.blockUIDef.BLOCKLISTBASEWIDTH + 10
  self.widgets.whitebg:setWidth(self.whitebgInitWidth + inv)
  self.widgets.whitebg:setPosition(-inv, 0)
  self.widgets.resultPanel:setPosition(-inv + 24, 128)
  self.widgets.inputBkg:setWidth(293 + inv)
end

function VisualCodeSearchMainView:OnHide()
  if self.curResultType and self.searchResultNode and self.searchResultNode[self.curResultType] then
    self.searchResultNode[self.curResultType].scriptNode:OnHide()
  end
end

function VisualCodeSearchMainView:OnRemove()
  if not self.searchResultNode then
    return
  end
  for key, value in pairs(self.searchResultNode) do
    if value and value.scriptNode then
      value.scriptNode:OnRemove()
    end
  end
end

function VisualCodeSearchMainView:RefreshResultList(type, param)
  if not self.searchResultNode then
    self.searchResultNode = {}
  end
  if self.curResultType ~= type then
    self.curResultType = type
  end
  if not self.searchResultNode[type] then
    local typeCfg = resultNodeCfg[type]
    if typeCfg and self.widgets.resultPanel then
      local node = {}
      node.uiNode = self.widgets.resultPanel
      if node.uiNode then
        node.scriptNode = typeCfg.GetScriptNode({
          root = node.uiNode,
          parentRoot = self.root
        })
      end
      self.searchResultNode[type] = node
    end
  end
  if self.searchResultNode[type].scriptNode then
    self.searchResultNode[type].scriptNode:OnShow(param, type)
  end
end

function VisualCodeSearchMainView:HideResultList()
  if not self.searchResultNode then
    return
  end
  if self.searchResultNode[self.curResultType] and self.searchResultNode[self.curResultType].scriptNode then
    self.searchResultNode[self.curResultType].scriptNode:OnHide()
  else
    self.widgets.resultPanel:setVisible(false)
  end
end
