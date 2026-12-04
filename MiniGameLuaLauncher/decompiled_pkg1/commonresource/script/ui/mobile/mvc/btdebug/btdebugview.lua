local BTDebugView = Class("BTDebugView", ClassList.UIBaseView)

function BTDebugView:Create(param)
  return ClassList.BTDebugView.new(param)
end

function BTDebugView:Init()
  self.tree = self:GetChild("Tree", self.root)
  self.nodeNum = 0
end

function BTDebugView:CreateTreeNode(parentkey, nodetype, active, tip)
  self.nodeNum = self.nodeNum + 1
  local parentname = "BTDebugTree"
  local frameChildName = "Child" .. tostring(self.nodeNum)
  local frameName = parentname .. frameChildName
  local frame = self:GetChild(frameChildName, self.tree)
  frame = frame or UIFrameMgr:CreateFrameByTemplate("Frame", frameName, "BTDebugItemTemplate", parentname)
  if not frame then
    print("BT ERROR : create frame failed!")
    return
  end
  local coloridx = active and 1 or 0
  local nodewidth = 10
  local paramwidth = 10
  local nodeframe = self:GetChild("Node", frame)
  if nodeframe then
    nodewidth = nodeframe:GetTextExtentWidth(nodetype) + 10
    nodeframe:SetWidth(nodewidth)
    nodeframe:SetText(nodetype)
  else
    print("FAILED ! can not found node frame! ")
  end
  local paramframe = self:GetChild("Param", frame)
  if paramframe then
    if tip then
      paramwidth = nodeframe:GetTextExtentWidth(tip) + 10
      paramframe:SetWidth(paramwidth)
      paramframe:SetText(tip)
    else
      paramframe:SetWidth(paramwidth)
      paramframe:SetText("")
    end
  else
    print("FAILED ! can not found param frame! ")
  end
  local framewidth = math.max(nodewidth, paramwidth)
  frame:SetWidth(framewidth)
  self.tree:AddNode(parentkey, frame, coloridx)
end

function BTDebugView:DestroyTree()
  self.tree:ClearNodes()
  self.nodeNum = 0
end

function BTDebugView:SetNode(key, nodetype, active)
  local coloridx = active and 1 or 0
  self.tree:SetNode(key, coloridx)
end

function BTDebugView:CheckNodeNeedShow(key)
  return self.tree:IsNeedShow(key)
end

function BTDebugView:SetOffsetTree(offsetx, offsety)
  self.tree:SetOffsetTree(offsetx, offsety)
end
