local SceneNodeInspectorView = ClassEx("SceneNodeInspectorView")

function SceneNodeInspectorView:Create(param)
  return ClassList.SceneNodeInspectorView.new(param)
end

function SceneNodeInspectorView:Init(param)
  self.root = param.root
  self:InitUI()
end

function SceneNodeInspectorView:InitUI()
  self.widgets = {}
  self.widgets.main = self.root
  self.widgets.inputModel = self.root:getChild("input_1")
  self.widgets.btnChangeModel = self.root:getChild("btn1")
  self.widgets.btnSetPlatform = self.root:getChild("btn2")
  self.widgets.inputComponentName = self.root:getChild("input_2")
  self.widgets.btnAddComponent = self.root:getChild("btn3")
  self.widgets.btnDelComponent = self.root:getChild("btn4")
  self.widgets.btnAddChild = self.root:getChild("btn5")
  self.widgets.btnTest = self.root:getChild("btn6")
  self.widgets.btnCancelPlatform = self.root:getChild("btnCancel")
end

function SceneNodeInspectorView:ShowView()
  self.root:setVisible(true)
end

function SceneNodeInspectorView:CloseView()
  self.root:setVisible(false)
end

function SceneNodeInspectorView:GetModelPath()
  local modelPath = self.widgets.inputModel:getText()
  return modelPath
end

function SceneNodeInspectorView:GetComponentName()
  local name = self.widgets.inputComponentName:getText()
  return name
end
