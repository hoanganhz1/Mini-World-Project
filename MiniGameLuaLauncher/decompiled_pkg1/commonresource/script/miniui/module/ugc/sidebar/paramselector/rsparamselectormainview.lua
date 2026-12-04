local RSParamSelectorMainView = ClassEx("RSParamSelectorMainView")

function RSParamSelectorMainView:Create(param)
  return ClassList.RSParamSelectorMainView.new(param)
end

function RSParamSelectorMainView:Init(param)
  self.root = param.root
end

function RSParamSelectorMainView:InitView(ctrl)
  self.widgets = {}
  self.widgets.selectlist = self.root:getChildByPath("selecttypelist")
  self.widgets.rightBG = self.root:getChildByPath("rightBG")
  self.curInputNodeID = nil
  self.ctrl = ctrl
end

function RSParamSelectorMainView:OnShow()
  self.root:setVisible(true)
  self.initFlagList = {}
end

function RSParamSelectorMainView:OnHide()
  self.root:setVisible(false)
end

function RSParamSelectorMainView:OnRemove()
  for key, value in pairs(self.leftNodeList) do
    if value and value.script then
      value.script:OnRemove()
    end
  end
end

function RSParamSelectorMainView:loadLeftInputNode()
  if not self.root then
    return
  end
  self.leftNodeList = {}
  self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput] = {}
  self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput].uiNode = UIPackage:createObject("ugc_resourcesidebar", "goToInputFrame")
  self.root:addChild(self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput].uiNode)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput].uiNode:setPosition(400, 0)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput].uiNode:setVisible(false)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput].uiNode:setName("selectGoToInput")
  self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect] = {}
  self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect].uiNode = UIPackage:createObject("ugc_resourcesidebar", "sourceMaterialFrame")
  self.root:addChild(self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect].uiNode)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect].uiNode:setPosition(329, 0)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect].uiNode:setVisible(false)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect].uiNode:setName("selectMatSelect")
  self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput].script = ClassList.RSParamSelectorLeftGoTo.new({
    root = self.leftNodeList[SceneEditorUIDef.selectorEnum.GoToInput].uiNode,
    view = self
  })
  self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect].script = ClassList.RSParamSelectorLeftResource.new({
    root = self.leftNodeList[SceneEditorUIDef.selectorEnum.MatSelect].uiNode,
    view = self
  })
end

function RSParamSelectorMainView:GetCurrentLeftNode()
  if self.curInputNodeID then
    return self.leftNodeList[self.curInputNodeID]
  end
  return nil
end

function RSParamSelectorMainView:GetCurrentLeftNodeID()
  return self.curInputNodeID
end

function RSParamSelectorMainView:SetCurrentLeftNode(nodeID, paramData, forceUpdate)
  if nodeID then
    if self.curInputNodeID then
      self.leftNodeList[self.curInputNodeID].script:OnHide()
    end
    local newNode = self.leftNodeList[nodeID]
    if newNode then
      self.curInputNodeID = nodeID
      if forceUpdate or not newNode.script:IsVisible() then
        local isInit = false
        if not self.initFlagList[nodeID] then
          self.initFlagList[nodeID] = true
          isInit = true
        end
        local ret
        newNode.script:OnShow(paramData, isInit)
      end
    end
  end
end

function RSParamSelectorMainView:SetCurrentLeftNodeID(nodeID)
  self.curInputNodeID = nodeID
end

function RSParamSelectorMainView:OpenMouseWheelEvent(enable)
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script and curNode.script.SetMouseWheelEnable then
    curNode.script:SetMouseWheelEnable(enable)
  end
end
