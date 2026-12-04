local AISearchMainView = ClassEx("AISearchMainView")
local resultNodeCfg = {
  [AIDefine.AISearchResultType.CodeBlock] = {
    GetScriptNode = function(param)
      return ClassList.AISearchResultCodeBlock.new(param)
    end,
    RefreshUINode = function(uiNode, pos)
      uiNode:setPosition(pos.x, pos.y)
      return uiNode
    end
  },
  [AIDefine.AISearchResultType.CodeBlockSelector] = {
    GetScriptNode = function(param)
      return ClassList.AISearchResultCodeBlock.new(param)
    end,
    RefreshUINode = function(uiNode, pos)
      uiNode:setPosition(pos.x, pos.y)
      return uiNode
    end
  },
  [AIDefine.AISearchResultType.EnumSelector] = {
    GetScriptNode = function(param)
      return ClassList.AISearchResultEnum.new(param)
    end,
    RefreshUINode = function(uiNode, pos)
      uiNode:setPosition(pos.x, pos.y)
      return uiNode
    end
  }
}

function AISearchMainView:Create(param)
  return ClassList.AISearchMainView.new(param)
end

function AISearchMainView:Init(param)
  self.root = param.root
  self.curResultType = nil
  self.searchMainPos = param.searchMainPos
  self.selectorMainPos = param.selectorMainPos
  self:InitUI()
end

function AISearchMainView:InitUI()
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

function AISearchMainView:OnShow(searchType, blockTypeID)
  if searchType == AIDefine.AISearchResultType.CodeBlock then
    self.uiController:setSelectedIndex(0)
    self.root:setPosition(self.searchMainPos.x, self.searchMainPos.y)
  else
    self.uiController:setSelectedIndex(1)
    self.root:setPosition(self.selectorMainPos.x, self.selectorMainPos.y)
    self.widgets.whitebg:setPosition(0, 0)
    self.widgets.resultPanel:setPosition(24, 128)
    self.widgets.inputBkg:setWidth(293)
  end
end

function AISearchMainView:ReSetListWidth(idx)
  local width = GetInst("VisualCodeDataManager"):GetToolListWidth(idx)
  local inv = width - AIDefine.blockUIDef.BLOCKLISTBASEWIDTH + 10
  self.widgets.whitebg:setWidth(self.whitebgInitWidth + inv)
  self.widgets.whitebg:setPosition(-inv, 0)
  self.widgets.resultPanel:setPosition(-inv + 24, 128)
  self.widgets.inputBkg:setWidth(293 + inv)
end

function AISearchMainView:OnHide()
  if self.curResultType and self.searchResultNode and self.searchResultNode[self.curResultType] then
    self.searchResultNode[self.curResultType].scriptNode:OnHide()
  end
end

function AISearchMainView:OnRemove()
  if not self.searchResultNode then
    return
  end
  for key, value in pairs(self.searchResultNode) do
    if value and value.scriptNode then
      value.scriptNode:OnRemove()
    end
  end
end

function AISearchMainView:RefreshResultList(typ, param)
  if not self.searchResultNode then
    self.searchResultNode = {}
  end
  if self.curResultType ~= typ then
    self.curResultType = typ
  end
  if not self.searchResultNode[typ] then
    local typeCfg = resultNodeCfg[typ]
    if typeCfg and self.widgets.resultPanel then
      local node = {}
      node.uiNode = self.widgets.resultPanel
      if node.uiNode then
        node.scriptNode = typeCfg.GetScriptNode({
          root = node.uiNode,
          parentRoot = self.root
        })
      end
      self.searchResultNode[typ] = node
    end
  end
  if self.searchResultNode[typ].scriptNode then
    self.searchResultNode[typ].scriptNode:OnShow(param, typ)
  end
end

function AISearchMainView:HideResultList()
  if not self.searchResultNode then
    return
  end
  if self.searchResultNode[self.curResultType] and self.searchResultNode[self.curResultType].scriptNode then
    self.searchResultNode[self.curResultType].scriptNode:OnHide()
  else
    self.widgets.resultPanel:setVisible(false)
  end
end
