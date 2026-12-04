local UGCSelectorCustomViewView = ClassEx("UGCSelectorCustomViewView")

function UGCSelectorCustomViewView:Create(param)
  return ClassList.UGCSelectorCustomViewView.new(param)
end

function UGCSelectorCustomViewView:Init(param)
  self.root = param.root
end

function UGCSelectorCustomViewView:InitView(param)
  self.widgets = {}
  self.widgets.dotLineBG = self.root:getChildByPath("moveNode.dotLineBG")
  self.widgets.nameEditBtn = self.root:getChildByPath("editBtn")
  self.widgets.nameInput = self.root:getChildByPath("nameInput")
  self.widgets.cancelBtn = self.root:getChildByPath("cancelBtn")
  self.widgets.okBtn = self.root:getChildByPath("okBtn")
  self.widgets.moveNode = self.root:getChildByPath("moveNode")
  self.widgets.blueBG = self.root:getChildByPath("blueBG")
  self.widgets.textWidthHack = self.root:getChildByPath("textWidthHack")
  self.widgets.textWidthHack:setVisible(false)
  self.widgets.varEditPanel = self.root:getChildByPath("varEditPanel")
  self.widgets.varEditPanel:setVisible(false)
  self.curCustomNodeID = nil
  self.oriDotBGSize = self.widgets.dotLineBG:getSize()
end

function UGCSelectorCustomViewView:OnShow()
  self.root:setVisible(true)
  self.widgets.blueBG:setVisible(true)
  self.oriMoveNodeX = self.widgets.moveNode:getX()
end

function UGCSelectorCustomViewView:OnHide()
  self.root:setVisible(false)
  if self.oriMoveNodeX then
    self.widgets.moveNode:setX(self.oriMoveNodeX)
  end
end

function UGCSelectorCustomViewView:loadCustomNode()
  if not self.root then
    return
  end
  local children = self.widgets.moveNode:getChildren()
  self.customNodeList = {}
  self.customNodeList[UGCSelectorDef.customType.MESSAGE] = {}
  self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode = UIPackage:createObject("ugc_propertiesSelector", "customCodeBlock")
  self.widgets.moveNode:addChild(self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode)
  local pos = self:CalcCenterPos(self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode:getSize())
  self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode:setPosition(pos.x, pos.y)
  self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode:addRelation(self.widgets.dotLineBG, Center_Center_RelationType)
  self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode:addRelation(self.widgets.dotLineBG, Middle_Middle_RelationType)
  self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode:setPivot(0.5, 0.5)
  self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode:setVisible(false)
  local msgbg = self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode:getChild("bg")
  msgbg:setColor(cc.c3b(60, 131, 237))
  self.customNodeList[UGCSelectorDef.customType.MESSAGE].script = ClassList.UGCSelectorCustomMessage.new({
    root = self.customNodeList[UGCSelectorDef.customType.MESSAGE].uiNode
  })
end

function UGCSelectorCustomViewView:GetCurrentCustomNode()
  if self.curCustomNodeID then
    return self.customNodeList[self.curCustomNodeID]
  end
  return nil
end

function UGCSelectorCustomViewView:GetCurrentCustomScript()
  if self.curCustomNodeID and self.customNodeList[self.curCustomNodeID] then
    return self.customNodeList[self.curCustomNodeID].script
  end
  return nil
end

function UGCSelectorCustomViewView:SetCurrentCustomNode(nodeID, param)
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
  end
end

function UGCSelectorCustomViewView:GetCurrentCustomNodeID()
  if self.curCustomNodeID then
    return self.curCustomNodeID
  end
end

function UGCSelectorCustomViewView:CalcCenterPos(uiSize)
  local newPos = self.widgets.dotLineBG:getPosition()
  local cNodeSize = uiSize
  newPos.x = newPos.x + self.widgets.dotLineBG:getWidth() / 2 - cNodeSize.width / 2
  newPos.y = newPos.y + self.widgets.dotLineBG:getHeight() / 2 - cNodeSize.height / 2
  return newPos
end

function UGCSelectorCustomViewView:ChangeDotBGSize(nodeSize)
  if not nodeSize then
    return
  end
  local num = math.ceil(nodeSize.width / 16)
  local width = num * 16 + 16
  self.widgets.dotLineBG:setSize(width, 108)
end

function UGCSelectorCustomViewView:ChangeName(text)
  self.widgets.nameInput:setTitle(text)
end
