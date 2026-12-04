local VisualCodeSelectorMainView = ClassEx("VisualCodeSelectorMainView")

function VisualCodeSelectorMainView:Create(param)
  return ClassList.VisualCodeSelectorMainView.new(param)
end

function VisualCodeSelectorMainView:Init(param)
  self.root = param.root
end

function VisualCodeSelectorMainView:InitView(ctrl)
  self.widgets = {}
  self.widgets.selectlist = self.root:getChildByPath("selecttypelist")
  self.widgets.rightBG = self.root:getChildByPath("rightBG")
  self.curInputNodeID = nil
  self.ctrl = ctrl
end

function VisualCodeSelectorMainView:OnShow()
  self.root:setVisible(true)
  self.initFlagList = {}
end

function VisualCodeSelectorMainView:OnHide()
  self.root:setVisible(false)
end

function VisualCodeSelectorMainView:OnRemove()
  for key, value in pairs(self.leftNodeList) do
    if value and value.script then
      value.script:OnRemove()
    end
  end
end

function VisualCodeSelectorMainView:loadLeftInputNode()
  if not self.root then
    return
  end
  self.leftNodeList = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.Number] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.Number].uiNode = UIPackage:createObject("ugc_visualcode", "numberInputFrame")
  self.root:addChild(self.leftNodeList[VisualCodeDef.selectorEnum.Number].uiNode)
  self.leftNodeList[VisualCodeDef.selectorEnum.Number].uiNode:setPosition(400, 0)
  self.leftNodeList[VisualCodeDef.selectorEnum.Number].uiNode:setVisible(false)
  self.leftNodeList[VisualCodeDef.selectorEnum.Number].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.Number].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.Number].uiNode:setName("selectNumber")
  self.leftNodeList[VisualCodeDef.selectorEnum.String] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.String].uiNode = UIPackage:createObject("ugc_visualcode", "stringInputFrame")
  self.root:addChild(self.leftNodeList[VisualCodeDef.selectorEnum.String].uiNode)
  self.leftNodeList[VisualCodeDef.selectorEnum.String].uiNode:setPosition(400, 0)
  self.leftNodeList[VisualCodeDef.selectorEnum.String].uiNode:setVisible(false)
  self.leftNodeList[VisualCodeDef.selectorEnum.String].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.String].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.String].uiNode:setName("selectString")
  self.leftNodeList[VisualCodeDef.selectorEnum.Enum] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.Enum].uiNode = UIPackage:createObject("ugc_visualcode", "enumInputFrame")
  self.root:addChild(self.leftNodeList[VisualCodeDef.selectorEnum.Enum].uiNode)
  self.leftNodeList[VisualCodeDef.selectorEnum.Enum].uiNode:setPosition(320, 0)
  self.leftNodeList[VisualCodeDef.selectorEnum.Enum].uiNode:setVisible(false)
  self.leftNodeList[VisualCodeDef.selectorEnum.Enum].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.Enum].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.Enum].uiNode:setName("selectEnum")
  self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput].uiNode = UIPackage:createObject("ugc_visualcode", "goToInputFrame")
  self.root:addChild(self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput].uiNode)
  self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput].uiNode:setPosition(400, 0)
  self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput].uiNode:setVisible(false)
  self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput].uiNode:setName("selectGoToInput")
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].uiNode = UIPackage:createObject("ugc_visualcode", "codeBlockFrame")
  self.root:addChild(self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].uiNode)
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].uiNode:setPosition(297, 0)
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].uiNode:setVisible(false)
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeAdd] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeAdd].uiNode = self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].uiNode
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeAdd].uiNode:setName("selectCodeAdd")
  self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect].uiNode = UIPackage:createObject("ugc_visualcode", "sourceMaterialFrame")
  self.root:addChild(self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect].uiNode)
  self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect].uiNode:setPosition(329, 0)
  self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect].uiNode:setVisible(false)
  self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect].uiNode:setName("selectMatSelect")
  self.leftNodeList[VisualCodeDef.selectorEnum.Triggers] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.Triggers].uiNode = UIPackage:createObject("ugc_visualcode", "triggerlistFrame")
  self.root:addChild(self.leftNodeList[VisualCodeDef.selectorEnum.Triggers].uiNode)
  self.leftNodeList[VisualCodeDef.selectorEnum.Triggers].uiNode:setPosition(400, 0)
  self.leftNodeList[VisualCodeDef.selectorEnum.Triggers].uiNode:setVisible(false)
  self.leftNodeList[VisualCodeDef.selectorEnum.Triggers].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.Triggers].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.Triggers].uiNode:setName("selectTriggers")
  self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast].uiNode = UIPackage:createObject("ugc_visualcode", "boardlistFrame")
  self.root:addChild(self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast].uiNode)
  self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast].uiNode:setPosition(400, 0)
  self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast].uiNode:setVisible(false)
  self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast].uiNode:setName("selectBroadcast")
  self.leftNodeList[VisualCodeDef.selectorEnum.VarLib] = {}
  self.leftNodeList[VisualCodeDef.selectorEnum.VarLib].uiNode = UIPackage:createObject("ugc_visualcode", "varliblistFrame")
  self.root:addChild(self.leftNodeList[VisualCodeDef.selectorEnum.VarLib].uiNode)
  self.leftNodeList[VisualCodeDef.selectorEnum.VarLib].uiNode:setPosition(344, 0)
  self.leftNodeList[VisualCodeDef.selectorEnum.VarLib].uiNode:setVisible(false)
  self.leftNodeList[VisualCodeDef.selectorEnum.VarLib].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.VarLib].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[VisualCodeDef.selectorEnum.VarLib].uiNode:setName("selectVarLib")
  self.leftNodeList[VisualCodeDef.selectorEnum.Enum].script = ClassList.VisualCodeSelectorLeftEnum.new({
    root = self.leftNodeList[VisualCodeDef.selectorEnum.Enum].uiNode,
    view = self
  })
  self.leftNodeList[VisualCodeDef.selectorEnum.Number].script = ClassList.VisualCodeSelectorLeftNumber.new({
    root = self.leftNodeList[VisualCodeDef.selectorEnum.Number].uiNode,
    view = self
  })
  self.leftNodeList[VisualCodeDef.selectorEnum.String].script = ClassList.VisualCodeSelectorLeftString.new({
    root = self.leftNodeList[VisualCodeDef.selectorEnum.String].uiNode,
    view = self
  })
  self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput].script = ClassList.VisualCodeSelectorLeftGoTo.new({
    root = self.leftNodeList[VisualCodeDef.selectorEnum.GoToInput].uiNode,
    view = self
  })
  self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect].script = ClassList.VisualCodeSelectorLeftResource.new({
    root = self.leftNodeList[VisualCodeDef.selectorEnum.MatSelect].uiNode,
    view = self
  })
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].script = ClassList.VisualCodeSelectorLeftCodeBlock.new({
    root = self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].uiNode,
    view = self,
    ctrl = self.ctrl
  })
  self.leftNodeList[VisualCodeDef.selectorEnum.Triggers].script = ClassList.VisualCodeSelectorLeftTriggerList.new({
    root = self.leftNodeList[VisualCodeDef.selectorEnum.Triggers].uiNode,
    view = self
  })
  self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast].script = ClassList.VisualCodeSelectorLeftBoardList.new({
    root = self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast].uiNode,
    view = self
  })
  self.leftNodeList[VisualCodeDef.selectorEnum.VarLib].script = ClassList.VisualCodeSelectorLeftVarlib.new({
    root = self.leftNodeList[VisualCodeDef.selectorEnum.VarLib].uiNode,
    view = self
  })
  self.leftNodeList[VisualCodeDef.selectorEnum.CodeAdd].script = self.leftNodeList[VisualCodeDef.selectorEnum.CodeParam].script
end

function VisualCodeSelectorMainView:GetCurrentLeftNode()
  if self.curInputNodeID then
    return self.leftNodeList[self.curInputNodeID]
  end
  return nil
end

function VisualCodeSelectorMainView:GetCurrentLeftNodeID()
  return self.curInputNodeID
end

function VisualCodeSelectorMainView:SetCurrentLeftNode(nodeID, paramData, curClickedBlock, forceUpdate)
  if nodeID then
    if self.curInputNodeID then
      self.leftNodeList[self.curInputNodeID].script:OnHide()
    end
    local newNode = self.leftNodeList[nodeID]
    if newNode then
      self.curInputNodeID = nodeID
      if forceUpdate or not newNode.script:IsVisible(paramData.blockFCID) then
        local isInit = false
        if not self.initFlagList[nodeID] then
          self.initFlagList[nodeID] = true
          isInit = true
        end
        local ret
        if curClickedBlock and curClickedBlock.uiNode then
          if self:MoveLayer(curClickedBlock.uiNode, newNode.uiNode, paramData.blockFCID ~= nil) then
            newNode.script:OnShow(paramData, isInit, curClickedBlock.uiNode)
          end
        else
          newNode.script:OnShow(paramData, isInit)
        end
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CHANGE_SELECTOR_TAB)
      end
    end
  end
end

function VisualCodeSelectorMainView:SetCurrentLeftNodeID(nodeID)
  self.curInputNodeID = nodeID
end

function VisualCodeSelectorMainView:OnCustomVarChange(bcreate, vardata)
  if self.curInputNodeID and self.curInputNodeID == VisualCodeDef.selectorEnum.VarLib then
    local newNode = self.leftNodeList[VisualCodeDef.selectorEnum.VarLib]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnCustomVarChange(bcreate, vardata)
    end
  end
end

function VisualCodeSelectorMainView:OnCustomVarDel(param)
  if self.curInputNodeID and self.curInputNodeID == VisualCodeDef.selectorEnum.VarLib then
    local newNode = self.leftNodeList[VisualCodeDef.selectorEnum.VarLib]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnCustomVarDel(param)
    end
  end
end

function VisualCodeSelectorMainView:OnBroadcastRename(param)
  if self.curInputNodeID and self.curInputNodeID == VisualCodeDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastRename(param)
    end
  end
end

function VisualCodeSelectorMainView:OnBroadcastEditClick(param)
  if self.curInputNodeID and self.curInputNodeID == VisualCodeDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastEditClick(param)
    end
  end
end

function VisualCodeSelectorMainView:OnBroadcastEdit(param)
  if self.curInputNodeID and self.curInputNodeID == VisualCodeDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastEdit(param)
    end
  end
end

function VisualCodeSelectorMainView:OnBroadcastCreate(param)
  if self.curInputNodeID and self.curInputNodeID == VisualCodeDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastCreate(param)
    end
  end
end

function VisualCodeSelectorMainView:OnBroadcastDelete(param)
  if self.curInputNodeID and self.curInputNodeID == VisualCodeDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[VisualCodeDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastDelete(param)
    end
  end
end

function VisualCodeSelectorMainView:MoveLayer(blockUINode, selectorUINode, isAddMode)
  local ret = false
  if not tolua.isnull(blockUINode) then
    local blockSize = blockUINode:getSize()
    local blockPosRT = blockUINode:localToGlobal({
      x = 200,
      y = blockSize.height / 2
    })
    local selectorPosMid = selectorUINode:localToGlobal({x = 0, y = -100})
    local selectorSize = selectorUINode:getSize()
    selectorPosMid.y = selectorPosMid.y + selectorSize.height
    local deltaPos = {
      x = selectorPosMid.x - blockPosRT.x,
      y = selectorPosMid.y - blockPosRT.y
    }
    if deltaPos.x > 0 then
      deltaPos.x = 0
    end
    if deltaPos.y > 0 then
      deltaPos.y = 0
    end
    if not isAddMode then
      deltaPos.y = 0
    end
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.MOVE_LAYER, {
      deltaX = deltaPos.x,
      deltaY = deltaPos.y
    })
    ret = true
  end
  return ret
end

function VisualCodeSelectorMainView:AfterUploadCustomPic()
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script and curNode.script.OnAfterUploadCustomPic then
    curNode.script:OnAfterUploadCustomPic()
  end
end

function VisualCodeSelectorMainView:OnRefreshCurrentCustomPlugin()
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script and curNode.script.OnRefreshCurrentCustomPlugin then
    curNode.script:OnRefreshCurrentCustomPlugin()
  end
end

function VisualCodeSelectorMainView:OpenMouseWheelEvent(enable)
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script and curNode.script.SetMouseWheelEnable then
    curNode.script:SetMouseWheelEnable(enable)
  end
end
