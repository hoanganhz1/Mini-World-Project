local AICustomViewView = ClassEx("AICustomViewView")

function AICustomViewView:Create(param)
  return ClassList.AICustomViewView.new(param)
end

function AICustomViewView:Init(param)
  self.root = param.root
end

function AICustomViewView:InitView(param)
  self.widgets = {}
  self.widgets.dotLineBG = self.root:getChildByPath("moveNode.dotLineBG")
  self.widgets.nameEditBtn = self.root:getChildByPath("editBtn")
  self.widgets.nameInput = self.root:getChildByPath("nameInput")
  self.widgets.cancelBtn = self.root:getChildByPath("cancelBtn")
  self.widgets.okBtn = self.root:getChildByPath("okBtn")
  self.widgets.moveNode = self.root:getChildByPath("moveNode")
  self.widgets.blueBG = self.root:getChildByPath("blueBG")
  self.widgets.varEditPanel = self.root:getChildByPath("varEditPanel")
  self.widgets.varEditPanel:setVisible(false)
  self.curCustomNodeID = nil
  self.oriDotBGSize = self.widgets.dotLineBG:getSize()
end

function AICustomViewView:OnShow()
  self.root:setVisible(true)
  self.widgets.blueBG:setVisible(true)
  self.oriMoveNodeX = self.widgets.moveNode:getX()
end

function AICustomViewView:OnHide()
  self.root:setVisible(false)
  if self.oriMoveNodeX then
    self.widgets.moveNode:setX(self.oriMoveNodeX)
  end
end

function AICustomViewView:loadCustomNode()
  if not self.root then
    return
  end
  self.customNodeList = {}
  self.customNodeList[AIDefine.customType.VAR] = {}
  self.customNodeList[AIDefine.customType.VAR].uiNode = UIPackage:createObject("ugc_aieditor", "customCodeVar")
  self.widgets.moveNode:addChild(self.customNodeList[AIDefine.customType.VAR].uiNode)
  local newPos = self:CalcCenterPos(self.customNodeList[AIDefine.customType.VAR].uiNode:getSize())
  self.customNodeList[AIDefine.customType.VAR].uiNode:setPosition(newPos.x, newPos.y)
  self.customNodeList[AIDefine.customType.VAR].uiNode:addRelation(self.widgets.dotLineBG, Center_Center_RelationType)
  self.customNodeList[AIDefine.customType.VAR].uiNode:addRelation(self.widgets.dotLineBG, Middle_Middle_RelationType)
  self.customNodeList[AIDefine.customType.VAR].uiNode:setPivot(0.5, 0.5)
  self.customNodeList[AIDefine.customType.VAR].uiNode:setVisible(false)
  self.customNodeList[AIDefine.customType.MESSAGE] = {}
  self.customNodeList[AIDefine.customType.MESSAGE].uiNode = UIPackage:createObject("ugc_aieditor", "customCodeBlock")
  self.widgets.moveNode:addChild(self.customNodeList[AIDefine.customType.MESSAGE].uiNode)
  local pos = self:CalcCenterPos(self.customNodeList[AIDefine.customType.MESSAGE].uiNode:getSize())
  self.customNodeList[AIDefine.customType.MESSAGE].uiNode:setPosition(pos.x, pos.y)
  self.customNodeList[AIDefine.customType.MESSAGE].uiNode:addRelation(self.widgets.dotLineBG, Center_Center_RelationType)
  self.customNodeList[AIDefine.customType.MESSAGE].uiNode:addRelation(self.widgets.dotLineBG, Middle_Middle_RelationType)
  self.customNodeList[AIDefine.customType.MESSAGE].uiNode:setPivot(0.5, 0.5)
  self.customNodeList[AIDefine.customType.MESSAGE].uiNode:setVisible(false)
  local msgbg = self.customNodeList[AIDefine.customType.MESSAGE].uiNode:getChild("bg")
  msgbg:setColor(cc.c3b(60, 131, 237))
  self.customNodeList[AIDefine.customType.VAR].script = ClassList.AICustomVar.new({
    root = self.customNodeList[AIDefine.customType.VAR].uiNode,
    editPanel = self.widgets.varEditPanel
  })
  self.customNodeList[AIDefine.customType.MESSAGE].script = ClassList.AICustomMessage.new({
    root = self.customNodeList[AIDefine.customType.MESSAGE].uiNode,
    editPanel = self.widgets.varEditPanel
  })
end

function AICustomViewView:GetCurrentCustomNode()
  if self.curCustomNodeID then
    return self.customNodeList[self.curCustomNodeID]
  end
  return nil
end

function AICustomViewView:GetCurrentCustomScript()
  if self.curCustomNodeID and self.customNodeList[self.curCustomNodeID] then
    return self.customNodeList[self.curCustomNodeID].script
  end
  return nil
end

function AICustomViewView:SetCurrentCustomNode(nodeID, param)
  if nodeID then
    if self.curCustomNodeID ~= nodeID and self.curCustomNodeID then
      self.customNodeList[self.curCustomNodeID].script:OnHide()
      self.widgets.dotLineBG:setSize(self.oriDotBGSize.width, self.oriDotBGSize.height)
    end
    local newNode = self.customNodeList[nodeID]
    if newNode then
      self.curCustomNodeID = nodeID
      if not newNode.script:IsVisible() then
        newNode.script:OnShow(param)
      end
    end
    if param.name then
      self:ChangeName(param.name)
    end
  end
end

function AICustomViewView:GetCurrentCustomNodeID()
  if self.curCustomNodeID then
    return self.curCustomNodeID
  end
end

function AICustomViewView:CalcCenterPos(uiSize)
  local newPos = self.widgets.dotLineBG:getPosition()
  local cNodeSize = uiSize
  newPos.x = newPos.x + self.widgets.dotLineBG:getWidth() / 2 - cNodeSize.width / 2
  newPos.y = newPos.y + self.widgets.dotLineBG:getHeight() / 2 - cNodeSize.height / 2
  return newPos
end

function AICustomViewView:ChangeDotBGSize(nodeSize)
  if not nodeSize then
    return
  end
  local num = math.ceil(nodeSize.width / 16)
  local width = num * 16 + 16
  self.widgets.dotLineBG:setSize(width, 108)
end

function AICustomViewView:ChangeName(text)
  self.widgets.nameInput:setTitle(text)
end
