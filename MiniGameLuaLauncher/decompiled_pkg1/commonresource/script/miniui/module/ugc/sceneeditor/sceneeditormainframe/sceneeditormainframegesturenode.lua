local SceneEditorMainframeGestureNode = ClassEx("SceneEditorMainframeGestureNode")

function SceneEditorMainframeGestureNode:Init(param)
end

function SceneEditorMainframeGestureNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function SceneEditorMainframeGestureNode:Reset()
  SceneEditorRemoveGesture()
end

function SceneEditorMainframeGestureNode:InitData()
  self.data = {}
  self.data.switch = {}
  self.data.switch.build = true
  self.data.switch.delete = true
  self.data.switch.tubes = true
  self.data.switch.toolPoint = true
  self.data.switch.toolLine = true
  self.data.switch.toolPlane = true
  self.data.switch.toolCube = true
  self.data.switch.toolSphere = true
  self.data.switch.toolCylinder = true
  self.data.switch.toolSlope = true
  self.data.switch.area = true
  self.data.switch.objArea = true
  self.data.switch.objPosition = true
  self.data.switch.objCreature = true
end

function SceneEditorMainframeGestureNode:InitUI()
end

function SceneEditorMainframeGestureNode:ShowGesture(index)
  SceneEditorShowGesture(index)
end

function SceneEditorMainframeGestureNode:HideGesture()
  SceneEditorHideGesture()
end

function SceneEditorMainframeGestureNode:ShowBuildGesture()
  if self.data.switch.build then
    self.data.switch.build = false
    self:ShowGesture(1)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowDeleteGesture()
  if self.data.switch.delete then
    self.data.switch.delete = false
    self:ShowGesture(1)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowTubesGesture()
  if self.data.switch.tubes then
    self.data.switch.tubes = false
    self:ShowGesture(1)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowToolPointGesture()
  if self.data.switch.toolPoint then
    self.data.switch.toolPoint = false
    self:ShowGesture(5)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowToolLineGesture()
  if self.data.switch.toolLine then
    self.data.switch.toolLine = false
    self:ShowGesture(5)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowToolPlaneGesture()
  if self.data.switch.toolPlane then
    self.data.switch.toolPlane = false
    self:ShowGesture(4)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowToolCubeGesture()
  if self.data.switch.toolCube then
    self.data.switch.toolCube = false
    self:ShowGesture(5)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowToolSphereGesture()
  if self.data.switch.toolSphere then
    self.data.switch.toolSphere = false
    self:ShowGesture(5)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowToolCylinderGesture()
  if self.data.switch.toolCylinder then
    self.data.switch.toolCylinder = false
    self:ShowGesture(5)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowToolSlopeGesture()
  if self.data.switch.toolSlope then
    self.data.switch.toolSlope = false
    self:ShowGesture(5)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowAreaGesture()
  if self.data.switch.area then
    self.data.switch.area = false
    self:ShowGesture(5)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowObjAreaGesture()
  if self.data.switch.objArea then
    self.data.switch.objArea = false
    self:ShowGesture(5)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowObjPositionGesture()
  if self.data.switch.objPosition then
    self.data.switch.objPosition = false
    self:ShowGesture(1)
  else
    self:HideGesture()
  end
end

function SceneEditorMainframeGestureNode:ShowObjCreatureGesture()
  if self.data.switch.objCreature then
    self.data.switch.objCreature = false
    self:ShowGesture(1)
  else
    self:HideGesture()
  end
end
