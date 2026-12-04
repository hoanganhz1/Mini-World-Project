local UGCSelectorMainView = Class("UGCSelectorMainView", ClassList.UIBaseView)

function UGCSelectorMainView:Create(param)
  return ClassList.UGCSelectorMainView.new(param)
end

function UGCSelectorMainView:Init(param)
  self.root = param.root
  if self.root then
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(4)
  end
end

function UGCSelectorMainView:InitView(ctrl)
  self.widgets = {}
  self.widgets.selectlist = self.root:getChildByPath("selecttypelist")
  self.widgets.rightBG = self.root:getChildByPath("rightBG")
  self.widgets.closeBtn = self.root:getChildByPath("closeBtn")
  self.define.rigthBGWidth = self.widgets.rightBG:getWidth()
  self.curInputNodeID = nil
  self.ctrl = ctrl
end

function UGCSelectorMainView:RefreshUI()
  if self.define.size then
    self.root:setViewWidth(self.define.size.width)
    self.root:setViewHeight(self.define.size.height)
  end
  if self.define.pos then
    self.root:setPosition(self.define.pos.x, self.define.pos.y)
  end
end

function UGCSelectorMainView:OnShow()
  self.root:setVisible(true)
  self.initFlagList = {}
end

function UGCSelectorMainView:OnHide()
  self.root:setVisible(false)
end

function UGCSelectorMainView:OnRemove()
  for key, value in pairs(self.leftNodeList) do
    if value and value.script then
      value.script:OnRemove()
    end
  end
end

function UGCSelectorMainView:loadLeftInputNode()
  if not self.root then
    return
  end
  self.leftNodeList = {}
  local leftNodeWidth = self.define.size.width - self.define.rigthBGWidth
  local leftNodeHeight = self.define.size.height
  self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect] = {}
  self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode = UIPackage:createObject("ugc_propertiesSelector", "sourceMaterialFrame")
  self.root:addChild(self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode)
  local contentWidth = self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode:getWidth()
  if leftNodeWidth >= contentWidth then
    self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode:setPosition(0, 0)
    self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode:setViewWidth(leftNodeWidth)
  else
    self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode:setPosition(leftNodeWidth - contentWidth, 0)
  end
  self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode:setViewHeight(leftNodeHeight)
  self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode:setVisible(false)
  self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode:setName("selectMatSelect")
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast] = {}
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode = UIPackage:createObject("ugc_propertiesSelector", "boardlistFrame")
  self.root:addChild(self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode)
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode:setPosition(0, 0)
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode:setViewWidth(leftNodeWidth)
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode:setViewHeight(leftNodeHeight)
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode:setVisible(false)
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode:addRelation(self.root, Height_RelationType)
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode:addRelation(self.root, Right_Right_RelationType)
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode:setName("selectBroadcast")
  self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].script = ClassList.UGCSelectorLeftResource.new({
    root = self.leftNodeList[UGCSelectorDef.selectorEnum.MatSelect].uiNode,
    view = self
  })
  self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].script = ClassList.UGCSelectorLeftBoardList.new({
    root = self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast].uiNode,
    view = self
  })
end

function UGCSelectorMainView:GetCurrentLeftNode()
  if self.curInputNodeID then
    return self.leftNodeList[self.curInputNodeID]
  end
  return nil
end

function UGCSelectorMainView:GetCurrentLeftNodeID()
  return self.curInputNodeID
end

function UGCSelectorMainView:SetCurrentLeftNode(nodeID, paramData, curClickedBlock, forceUpdate)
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
        GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.CHANGE_SELECTOR_TAB)
      end
    end
  end
end

function UGCSelectorMainView:SetCurrentLeftNodeID(nodeID)
  self.curInputNodeID = nodeID
end

function UGCSelectorMainView:OnCustomVarChange(bcreate, vardata)
  if self.curInputNodeID and self.curInputNodeID == UGCSelectorDef.selectorEnum.VarLib then
    local newNode = self.leftNodeList[UGCSelectorDef.selectorEnum.VarLib]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnCustomVarChange(bcreate, vardata)
    end
  end
end

function UGCSelectorMainView:OnCustomVarDel(param)
  if self.curInputNodeID and self.curInputNodeID == UGCSelectorDef.selectorEnum.VarLib then
    local newNode = self.leftNodeList[UGCSelectorDef.selectorEnum.VarLib]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnCustomVarDel(param)
    end
  end
end

function UGCSelectorMainView:OnBroadcastRename(param)
  if self.curInputNodeID and self.curInputNodeID == UGCSelectorDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastRename(param)
    end
  end
end

function UGCSelectorMainView:OnBroadcastEditClick(param)
  if self.curInputNodeID and self.curInputNodeID == UGCSelectorDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastEditClick(param)
    end
  end
end

function UGCSelectorMainView:OnBroadcastEdit(param)
  if self.curInputNodeID and self.curInputNodeID == UGCSelectorDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastEdit(param)
    end
  end
end

function UGCSelectorMainView:OnBroadcastCreate(param)
  if self.curInputNodeID and self.curInputNodeID == UGCSelectorDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastCreate(param)
    end
  end
end

function UGCSelectorMainView:OnBroadcastDelete(param)
  if self.curInputNodeID and self.curInputNodeID == UGCSelectorDef.selectorEnum.Broadcast then
    local newNode = self.leftNodeList[UGCSelectorDef.selectorEnum.Broadcast]
    if newNode and newNode.script:IsVisible() then
      newNode.script:OnBroadcastDelete(param)
    end
  end
end

function UGCSelectorMainView:MoveLayer(blockUINode, selectorUINode, isAddMode)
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
    GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.MOVE_LAYER, {
      deltaX = deltaPos.x,
      deltaY = deltaPos.y
    })
    ret = true
  end
  return ret
end

function UGCSelectorMainView:AfterUploadCustomPic()
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script and curNode.script.OnAfterUploadCustomPic then
    curNode.script:OnAfterUploadCustomPic()
  end
end

function UGCSelectorMainView:OnRefreshCurrentCustomPlugin()
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script and curNode.script.OnRefreshCurrentCustomPlugin then
    curNode.script:OnRefreshCurrentCustomPlugin()
  end
end

function UGCSelectorMainView:OpenMouseWheelEvent(enable)
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script and curNode.script.SetMouseWheelEnable then
    curNode.script:SetMouseWheelEnable(enable)
  end
end
