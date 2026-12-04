local AIEditorSelectorMainView = ClassEx("AIEditorSelectorMainView")

function AIEditorSelectorMainView:Create(param)
  return ClassList.AIEditorSelectorMainView.new(param)
end

function AIEditorSelectorMainView:Init(param)
  self.root = param.root
end

function AIEditorSelectorMainView:InitView(ctrl)
  self.widgets = {}
  self.widgets.selectlist = self.root:getChildByPath("selecttypelist")
  self.widgets.rightBG = self.root:getChildByPath("rightBG")
  self.curInputNodeID = nil
  self.ctrl = ctrl
end

function AIEditorSelectorMainView:OnShow()
  self.root:setVisible(true)
  self.initFlagList = {}
end

function AIEditorSelectorMainView:OnHide()
  self.root:setVisible(false)
end

function AIEditorSelectorMainView:OnRemove()
  for key, value in pairs(self.leftNodeList) do
    if value and value.script then
      value.script:OnRemove()
    end
  end
end

function AIEditorSelectorMainView:loadLeftInputNode()
  if not self.root then
    return
  end
  self.leftNodeList = {}
  self.leftNodeList[AIDefine.selectorEnum.Number] = {}
  self.leftNodeList[AIDefine.selectorEnum.Number].uiNode = UIPackage:createObject("ugc_aieditor", "numberInputFrame")
  self.root:addChild(self.leftNodeList[AIDefine.selectorEnum.Number].uiNode)
  self.leftNodeList[AIDefine.selectorEnum.Number].uiNode:setPosition(400, 0)
  self.leftNodeList[AIDefine.selectorEnum.Number].uiNode:setVisible(false)
  self.leftNodeList[AIDefine.selectorEnum.Number].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.Number].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.Number].uiNode:setName("selectNumber")
  self.leftNodeList[AIDefine.selectorEnum.String] = {}
  self.leftNodeList[AIDefine.selectorEnum.String].uiNode = UIPackage:createObject("ugc_aieditor", "stringInputFrame")
  self.root:addChild(self.leftNodeList[AIDefine.selectorEnum.String].uiNode)
  self.leftNodeList[AIDefine.selectorEnum.String].uiNode:setPosition(400, 0)
  self.leftNodeList[AIDefine.selectorEnum.String].uiNode:setVisible(false)
  self.leftNodeList[AIDefine.selectorEnum.String].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.String].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.String].uiNode:setName("selectString")
  self.leftNodeList[AIDefine.selectorEnum.Enum] = {}
  self.leftNodeList[AIDefine.selectorEnum.Enum].uiNode = UIPackage:createObject("ugc_aieditor", "enumInputFrame")
  self.root:addChild(self.leftNodeList[AIDefine.selectorEnum.Enum].uiNode)
  self.leftNodeList[AIDefine.selectorEnum.Enum].uiNode:setPosition(320, 0)
  self.leftNodeList[AIDefine.selectorEnum.Enum].uiNode:setVisible(false)
  self.leftNodeList[AIDefine.selectorEnum.Enum].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.Enum].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.Enum].uiNode:setName("selectEnum")
  self.leftNodeList[AIDefine.selectorEnum.GoToInput] = {}
  self.leftNodeList[AIDefine.selectorEnum.GoToInput].uiNode = UIPackage:createObject("ugc_aieditor", "goToInputFrame")
  self.root:addChild(self.leftNodeList[AIDefine.selectorEnum.GoToInput].uiNode)
  self.leftNodeList[AIDefine.selectorEnum.GoToInput].uiNode:setPosition(400, 0)
  self.leftNodeList[AIDefine.selectorEnum.GoToInput].uiNode:setVisible(false)
  self.leftNodeList[AIDefine.selectorEnum.GoToInput].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.GoToInput].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.GoToInput].uiNode:setName("selectGoToInput")
  self.leftNodeList[AIDefine.selectorEnum.CodeParam] = {}
  self.leftNodeList[AIDefine.selectorEnum.CodeParam].uiNode = UIPackage:createObject("ugc_aieditor", "codeBlockFrame")
  self.root:addChild(self.leftNodeList[AIDefine.selectorEnum.CodeParam].uiNode)
  self.leftNodeList[AIDefine.selectorEnum.CodeParam].uiNode:setPosition(335, 0)
  self.leftNodeList[AIDefine.selectorEnum.CodeParam].uiNode:setVisible(false)
  self.leftNodeList[AIDefine.selectorEnum.CodeParam].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.CodeParam].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.GoToInput].uiNode:setName("selectCodeParam")
  self.leftNodeList[AIDefine.selectorEnum.MatSelect] = {}
  self.leftNodeList[AIDefine.selectorEnum.MatSelect].uiNode = UIPackage:createObject("ugc_aieditor", "sourceMaterialFrame")
  self.root:addChild(self.leftNodeList[AIDefine.selectorEnum.MatSelect].uiNode)
  self.leftNodeList[AIDefine.selectorEnum.MatSelect].uiNode:setPosition(329, 0)
  self.leftNodeList[AIDefine.selectorEnum.MatSelect].uiNode:setVisible(false)
  self.leftNodeList[AIDefine.selectorEnum.MatSelect].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.MatSelect].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.MatSelect].uiNode:setName("selectMatSelect")
  self.leftNodeList[AIDefine.selectorEnum.VarLib] = {}
  self.leftNodeList[AIDefine.selectorEnum.VarLib].uiNode = UIPackage:createObject("ugc_aieditor", "varliblistFrame")
  self.root:addChild(self.leftNodeList[AIDefine.selectorEnum.VarLib].uiNode)
  self.leftNodeList[AIDefine.selectorEnum.VarLib].uiNode:setPosition(344, 0)
  self.leftNodeList[AIDefine.selectorEnum.VarLib].uiNode:setVisible(false)
  self.leftNodeList[AIDefine.selectorEnum.VarLib].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.VarLib].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.VarLib].uiNode:setName("selectVarLib")
  self.leftNodeList[AIDefine.selectorEnum.Broadcast] = {}
  self.leftNodeList[AIDefine.selectorEnum.Broadcast].uiNode = UIPackage:createObject("ugc_aieditor", "boardlistFrame")
  self.root:addChild(self.leftNodeList[AIDefine.selectorEnum.Broadcast].uiNode)
  self.leftNodeList[AIDefine.selectorEnum.Broadcast].uiNode:setPosition(400, 0)
  self.leftNodeList[AIDefine.selectorEnum.Broadcast].uiNode:setVisible(false)
  self.leftNodeList[AIDefine.selectorEnum.Broadcast].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.Broadcast].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.Broadcast].uiNode:setName("selectBroadcast")
  self.leftNodeList[AIDefine.selectorEnum.Enum].script = ClassList.AIEditorSelectorLeftEnum.new({
    root = self.leftNodeList[AIDefine.selectorEnum.Enum].uiNode,
    view = self
  })
  self.leftNodeList[AIDefine.selectorEnum.Number].script = ClassList.AIEditorSelectorLeftNumber.new({
    root = self.leftNodeList[AIDefine.selectorEnum.Number].uiNode,
    view = self
  })
  self.leftNodeList[AIDefine.selectorEnum.String].script = ClassList.AIEditorSelectorLeftString.new({
    root = self.leftNodeList[AIDefine.selectorEnum.String].uiNode,
    view = self
  })
  self.leftNodeList[AIDefine.selectorEnum.GoToInput].script = ClassList.AIEditorSelectorLeftGoTo.new({
    root = self.leftNodeList[AIDefine.selectorEnum.GoToInput].uiNode,
    view = self
  })
  self.leftNodeList[AIDefine.selectorEnum.MatSelect].script = ClassList.AIEditorSelectorLeftResource.new({
    root = self.leftNodeList[AIDefine.selectorEnum.MatSelect].uiNode,
    view = self
  })
  self.leftNodeList[AIDefine.selectorEnum.CodeParam].script = ClassList.AIEditorSelectorLeftCodeBlock.new({
    root = self.leftNodeList[AIDefine.selectorEnum.CodeParam].uiNode,
    view = self,
    ctrl = self.ctrl
  })
  self.leftNodeList[AIDefine.selectorEnum.Broadcast].script = ClassList.AIEditorSelectorLeftBoardList.new({
    root = self.leftNodeList[AIDefine.selectorEnum.Broadcast].uiNode,
    view = self
  })
  self.leftNodeList[AIDefine.selectorEnum.VarLib].script = ClassList.AIEditorSelectorLeftVarlib.new({
    root = self.leftNodeList[AIDefine.selectorEnum.VarLib].uiNode,
    view = self
  })
  self.leftNodeList[AIDefine.selectorEnum.Search] = {}
  self.leftNodeList[AIDefine.selectorEnum.Search].uiNode = UIPackage:createObject("ugc_aieditor", "SourceMaterialSearchMain")
  self.root:addChild(self.leftNodeList[AIDefine.selectorEnum.Search].uiNode)
  self.leftNodeList[AIDefine.selectorEnum.Search].uiNode:setPosition(329, 0)
  self.leftNodeList[AIDefine.selectorEnum.Search].uiNode:setVisible(false)
  self.leftNodeList[AIDefine.selectorEnum.Search].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.Search].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[AIDefine.selectorEnum.Search].uiNode:setName("SearchMatSelect")
  self.leftNodeList[AIDefine.selectorEnum.Search].script = ClassList.AIEditorSelectorLeftSearch.new({
    root = self.leftNodeList[AIDefine.selectorEnum.Search].uiNode,
    view = self
  })
end

function AIEditorSelectorMainView:GetCurrentLeftNode()
  if self.curInputNodeID then
    return self.leftNodeList[self.curInputNodeID]
  end
  return nil
end

function AIEditorSelectorMainView:GetCurrentLeftNodeID()
  return self.curInputNodeID
end

function AIEditorSelectorMainView:SetCurrentLeftNode(nodeID, paramData, curClickedBlock, forceUpdate)
  if nodeID then
    if self.curInputNodeID then
      self.leftNodeList[self.curInputNodeID].script:OnHide()
    end
    self.leftNodeList[AIDefine.selectorEnum.Search].script:OnHide()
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
        GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.CHANGE_SELECTOR_TAB)
      end
    end
  end
end

function AIEditorSelectorMainView:SetCurrentLeftNodeID(nodeID)
  self.curInputNodeID = nodeID
end

function AIEditorSelectorMainView:OnCustomVarChange(bcreate, vardata)
  if self.curInputNodeID and self.curInputNodeID == AIDefine.selectorEnum.VarLib then
    local newNode = self.leftNodeList[AIDefine.selectorEnum.VarLib]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnCustomVarChange(bcreate, vardata)
    end
  end
end

function AIEditorSelectorMainView:OnCustomVarDel(param)
  if self.curInputNodeID and self.curInputNodeID == AIDefine.selectorEnum.VarLib then
    local newNode = self.leftNodeList[AIDefine.selectorEnum.VarLib]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnCustomVarDel(param)
    end
  end
end

function AIEditorSelectorMainView:MoveLayer(blockUINode, selectorUINode, isAddMode)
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
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.MOVE_LAYER, {
      deltaX = deltaPos.x,
      deltaY = deltaPos.y
    })
    ret = true
  end
  return ret
end

function AIEditorSelectorMainView:OpenMouseWheelEvent(enable)
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script and curNode.script.SetMouseWheelEnable then
    curNode.script:SetMouseWheelEnable(enable)
  end
end

function AIEditorSelectorMainView:ShowSearchView(ctrl, itype, lib)
  self.leftNodeList[AIDefine.selectorEnum.Search].script:OnShow(ctrl, itype, lib)
end

function AIEditorSelectorMainView:OnBroadcastRename(param)
  if self.curInputNodeID and self.curInputNodeID == AIDefine.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[AIDefine.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastRename(param)
    end
  end
end

function AIEditorSelectorMainView:OnBroadcastEditClick(param)
  if self.curInputNodeID and self.curInputNodeID == AIDefine.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[AIDefine.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastEditClick(param)
    end
  end
end

function AIEditorSelectorMainView:OnBroadcastEdit(param)
  if self.curInputNodeID and self.curInputNodeID == AIDefine.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[AIDefine.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastEdit(param)
    end
  end
end

function AIEditorSelectorMainView:OnBroadcastCreate(param)
  if self.curInputNodeID and self.curInputNodeID == AIDefine.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[AIDefine.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastCreate(param)
    end
  end
end

function AIEditorSelectorMainView:OnBroadcastDelete(param)
  if self.curInputNodeID and self.curInputNodeID == AIDefine.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[AIDefine.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastDelete(param)
    end
  end
end
