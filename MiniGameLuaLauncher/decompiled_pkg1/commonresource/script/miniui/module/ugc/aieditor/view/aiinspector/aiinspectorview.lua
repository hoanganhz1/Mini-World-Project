local AIInspectorView = ClassEx("AIInspectorView")

function AIInspectorView:Create(param)
  return ClassList.AIInspectorView.new(param)
end

function AIInspectorView:Init(param)
  self.root = param.root
  self:InitUI()
end

function AIInspectorView:InitUI()
  self.widgets = {}
  self.widgets.main = self.root
  self.widgets.nodeInspector = self.root:getChild("NodeInspector")
  self.widgets.btnEmpty = self.root:getChild("btnEmpty")
  self.widgets.bgComboBox = self.root:getChild("bgCombobox")
  self.widgets.btnDesc = self.widgets.nodeInspector:getChild("nameEdit1")
  self.widgets.textDesc = self.widgets.btnDesc:getChild("title")
  self.widgets.NecessaryTitle = self.widgets.nodeInspector:getChild("text2")
  self.widgets.listParams = self.widgets.nodeInspector:getChild("listParams")
  self.widgets.listEnum = self.widgets.bgComboBox:getChild("combobox")
  self.widgets.textDesc:setText(GetS(305052))
end

function AIInspectorView:FreshEditDesc(desc)
  desc = desc or ""
  self.widgets.textDesc:setText(desc)
end

function AIInspectorView:FreshView(param)
end

function AIInspectorView:ShowView()
  self.root:setVisible(true)
end

function AIInspectorView:CloseView()
  self.root:setVisible(false)
end

function AIInspectorView:ShowCombox(pos, num)
  self.widgets.btnEmpty:setVisible(true)
  self.widgets.bgComboBox:setVisible(true)
  local comboboxItemSize = {width = 240, height = 64}
  self.widgets.bgComboBox:setSize(comboboxItemSize.width + 13, comboboxItemSize.height * num + 14)
  local pos1 = self.widgets.nodeInspector:getPosition()
  local pos2 = self.widgets.listParams:getPosition()
  local offsetPos = {x = 0, y = 0}
  local realPos = pos
  self.widgets.bgComboBox:setPosition(realPos.x, realPos.y)
end

function AIInspectorView:CloseCombox()
  self.widgets.btnEmpty:setVisible(false)
  self.widgets.bgComboBox:setVisible(false)
end
