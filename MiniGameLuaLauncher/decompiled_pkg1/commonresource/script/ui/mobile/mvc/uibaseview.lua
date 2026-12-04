local UIBaseView = Class("UIBaseView")
UIType = {OgreUI = 1, FGUI = 2}

function UIBaseView:Create(param)
  return ClassList.UIBaseView.new(param)
end

function UIBaseView:Init(param)
  self.root = param.root or getglobal(param.define.uiName)
  self.define = param.define
  self.uiType = param.uiType or UIType.OgreUI
end

function UIBaseView:GetChild(childName, node)
  if self.uiType == UIType.OgreUI then
    local node = node or self.root
    local selfName = node:GetName()
    local childFullName = selfName .. childName
    return getglobal(childFullName)
  elseif self.uiType == UIType.FGUI then
    local node = node or self.root
    return node:getChild(childName)
  end
end

function UIBaseView:GetParent()
  if self.uiType == UIType.OgreUI then
    return self.root:GetParentFrame()
  elseif self.uiType == UIType.FGUI then
    return self.root:getParent()
  end
end

function UIBaseView:AdaptScreenLogic()
end

function UIBaseView:CalcEdgeOffset()
  if self.uiType == UIType.FGUI then
    if self.__lockCalcEdge then
      return
    end
    self.__lockCalcEdge = true
    local screenEdgeOffset = GetInst("MiniUIManager"):GetMiniUIEdge()
    local screen = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    local screenW = screen:getWidth()
    local newWidth = screenW - screenEdgeOffset * 2
    if not self.__ingorMinWidthLimit then
      local minW = math.min(self.root:getInitSize().width, 1280)
      newWidth = math.max(newWidth, minW)
    end
    self.root:setWidth(newWidth)
    self.root:setPosition((screenW - newWidth) / 2, self.root:getY())
    self:__adapterScreen_bkg()
    self.__lockCalcEdge = false
  end
end

function UIBaseView:MakeFullScreen(callEdge, bkgName, ingorMinWidthLimit)
  if self.uiType == UIType.FGUI then
    self.__ingorMinWidthLimit = ingorMinWidthLimit
    self.__adapterScreen_bkgName = bkgName
    self.root:unMakeFullScreen()
    local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    local width = scence:getWidth()
    local height = scence:getHeight()
    self.root:setSize(width, height)
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    if callEdge then
      self:CalcEdgeOffset()
    else
      self:__adapterScreen_bkg()
    end
  end
end

function UIBaseView:__adapterScreen_bkg()
  if self.__adapterScreen_bkgName then
    local bgnode = self.root:getChildByPath(self.__adapterScreen_bkgName)
    if bgnode then
      local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
      local width = scence:getWidth()
      local height = scence:getHeight()
      bgnode:setWidth(width)
      bgnode:setHeight(height)
      bgnode:setPosition((self.root:getWidth() - width) * 0.5, (self.root:getHeight() - height) * 0.5)
      bgnode:addRelation(self.root, Center_Center_RelationType)
    end
  end
end
