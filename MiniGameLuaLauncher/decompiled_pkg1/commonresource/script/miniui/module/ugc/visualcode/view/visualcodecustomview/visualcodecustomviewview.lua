local VisualCodeCustomViewView = ClassEx("VisualCodeCustomViewView")

function VisualCodeCustomViewView:Create(param)
  return ClassList.VisualCodeCustomViewView.new(param)
end

function VisualCodeCustomViewView:Init(param)
  self.root = param.root
end

function VisualCodeCustomViewView:InitView(param)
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

function VisualCodeCustomViewView:OnShow()
  self.root:setVisible(true)
  self.widgets.blueBG:setVisible(true)
  self.oriMoveNodeX = self.widgets.moveNode:getX()
end

function VisualCodeCustomViewView:OnHide()
  self.root:setVisible(false)
  if self.oriMoveNodeX then
    self.widgets.moveNode:setX(self.oriMoveNodeX)
  end
end

function VisualCodeCustomViewView:loadCustomNode()
  if not self.root then
    return
  end
  local children = self.widgets.moveNode:getChildren()
  self.customNodeList = {}
  self.customNodeList[VisualCodeDef.customType.BLOCK] = {}
  self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode = UIPackage:createObject("ugc_visualcode", "customCodeBlock")
  self.widgets.moveNode:addChild(self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode)
  local newPos = self:CalcCenterPos(self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode:getSize())
  self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode:setPosition(newPos.x, newPos.y)
  self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode:addRelation(self.widgets.dotLineBG, Center_Center_RelationType)
  self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode:addRelation(self.widgets.dotLineBG, Middle_Middle_RelationType)
  self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode:setPivot(0.5, 0.5)
  self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode:setVisible(false)
  local bg = self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode:getChild("bg")
  local color, strokeColor = GetInst("VisualCodeDataManager"):GetToolColor(VisualCodeDef.ShowBlockType.FUNCTION)
  bg:setColor(color)
  self.customNodeList[VisualCodeDef.customType.VAR] = {}
  self.customNodeList[VisualCodeDef.customType.VAR].uiNode = UIPackage:createObject("ugc_visualcode", "customCodeVar")
  self.widgets.moveNode:addChild(self.customNodeList[VisualCodeDef.customType.VAR].uiNode)
  local newPos = self:CalcCenterPos(self.customNodeList[VisualCodeDef.customType.VAR].uiNode:getSize())
  self.customNodeList[VisualCodeDef.customType.VAR].uiNode:setPosition(newPos.x, newPos.y)
  self.customNodeList[VisualCodeDef.customType.VAR].uiNode:addRelation(self.widgets.dotLineBG, Center_Center_RelationType)
  self.customNodeList[VisualCodeDef.customType.VAR].uiNode:addRelation(self.widgets.dotLineBG, Middle_Middle_RelationType)
  self.customNodeList[VisualCodeDef.customType.VAR].uiNode:setPivot(0.5, 0.5)
  self.customNodeList[VisualCodeDef.customType.VAR].uiNode:setVisible(false)
  self.customNodeList[VisualCodeDef.customType.MESSAGE] = {}
  self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode = UIPackage:createObject("ugc_visualcode", "customCodeBlock")
  self.widgets.moveNode:addChild(self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode)
  local pos = self:CalcCenterPos(self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode:getSize())
  self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode:setPosition(pos.x, pos.y)
  self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode:addRelation(self.widgets.dotLineBG, Center_Center_RelationType)
  self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode:addRelation(self.widgets.dotLineBG, Middle_Middle_RelationType)
  self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode:setPivot(0.5, 0.5)
  self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode:setVisible(false)
  local msgbg = self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode:getChild("bg")
  msgbg:setColor(cc.c3b(60, 131, 237))
  self.customNodeList[VisualCodeDef.customType.BLOCK].script = ClassList.VCCustomBlock.new({
    root = self.customNodeList[VisualCodeDef.customType.BLOCK].uiNode,
    view = self
  })
  self.customNodeList[VisualCodeDef.customType.VAR].script = ClassList.VCCustomVar.new({
    root = self.customNodeList[VisualCodeDef.customType.VAR].uiNode,
    editPanel = self.widgets.varEditPanel
  })
  self.customNodeList[VisualCodeDef.customType.MESSAGE].script = ClassList.VCCustomMessage.new({
    root = self.customNodeList[VisualCodeDef.customType.MESSAGE].uiNode
  })
end

function VisualCodeCustomViewView:GetCurrentCustomNode()
  if self.curCustomNodeID then
    return self.customNodeList[self.curCustomNodeID]
  end
  return nil
end

function VisualCodeCustomViewView:GetCurrentCustomScript()
  if self.curCustomNodeID and self.customNodeList[self.curCustomNodeID] then
    return self.customNodeList[self.curCustomNodeID].script
  end
  return nil
end

function VisualCodeCustomViewView:SetCurrentCustomNode(nodeID, param)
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

function VisualCodeCustomViewView:GetCurrentCustomNodeID()
  if self.curCustomNodeID then
    return self.curCustomNodeID
  end
end

function VisualCodeCustomViewView:CalcCenterPos(uiSize)
  local newPos = self.widgets.dotLineBG:getPosition()
  local cNodeSize = uiSize
  newPos.x = newPos.x + self.widgets.dotLineBG:getWidth() / 2 - cNodeSize.width / 2
  newPos.y = newPos.y + self.widgets.dotLineBG:getHeight() / 2 - cNodeSize.height / 2
  return newPos
end

function VisualCodeCustomViewView:ChangeDotBGSize(nodeSize)
  if not nodeSize then
    return
  end
  local num = math.ceil(nodeSize.width / 16)
  local width = num * 16 + 16
  self.widgets.dotLineBG:setSize(width, 108)
end

function VisualCodeCustomViewView:ChangeName(text)
  self.widgets.nameInput:setTitle(text)
end
