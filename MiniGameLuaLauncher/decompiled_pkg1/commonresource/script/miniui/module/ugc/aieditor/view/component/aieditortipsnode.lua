local AIEditorTipsNode = ClassEx("AIEditorTipsNode")

function AIEditorTipsNode:Create(param)
  return ClassList.AIEditorTipsNode.new(param)
end

function AIEditorTipsNode:Init(param)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = nil
  self:CreateFuiNode()
end

function AIEditorTipsNode:CreateFuiNode()
  local tips = GComponent:create()
  tips:setPosition(0, 0)
  tips:setName("tipsNode")
  local size = GetInst("AIEditorInterface"):GetBaseSize()
  tips:setSize(size.width, size.height)
  local menuTip = ClassList.AIEditorMenuTips.new({parent = tips})
  self.menuTip = menuTip
  local itemMenuTip = ClassList.AIEditorItemMenuTips.new({parent = tips})
  self.itemMenuTip = itemMenuTip
  self._parentNode:addChild(tips)
  tips:addRelation(self._parentNode, Size_RelationType)
  tips:addRelation(self._parentNode, Left_Left_RelationType)
  tips:addRelation(self._parentNode, Top_Top_RelationType)
  self._fuiNode = tips
end

function AIEditorTipsNode:EventTab()
  local switch = {}
  return switch
end
