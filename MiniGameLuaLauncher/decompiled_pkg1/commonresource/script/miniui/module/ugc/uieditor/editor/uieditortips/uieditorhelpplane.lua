local UIEditorHelpPlane = ClassEx("UIEditorHelpPlane", ClassList.UIEditorBaseNode)

function UIEditorHelpPlane:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorHelpPlane:initData(param)
  self.parent = param.parent
  self._model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self._multNode = self._model:GetMultNode()
  self._editorInfo = GetInst("UIEditorInfo")
end

function UIEditorHelpPlane:initUI(param)
  local tipRoot = UIPackage:createObject("UIEditor", "helpPlane")
  tipRoot:setName("UIEditorHelpPlane")
  tipRoot:makeFullScreen()
  tipRoot:addRelation(self.parent, Size_RelationType)
  tipRoot:setPosition(0, 0)
  self.parent:addChild(tipRoot)
  self.rootNode = tipRoot
  self.content = tipRoot:getChild("n1")
  self.text = self.content:getChild("n3")
  self.rootNode:setTouchable(true)
  self:AddEventListener(self.rootNode, UIEventType_TouchBegin, function(context)
    context:captureTouch()
    context:stopPropagation()
  end)
  self:AddEventListener(self.rootNode, UIEventType_TouchEnd, function(context)
    context:stopPropagation()
  end)
  self:AddEventListener(self.rootNode, UIEventType_Click, function(context)
    self:Hide()
    context:stopPropagation()
  end)
  self:registerMsg()
  self.rootNode:setVisible(false)
  self:Hotfix()
end

function UIEditorHelpPlane:Show(param)
  self.content:setWidth(param.width or 392)
  self.content:setPosition(param.pos.x, param.pos.y + 20)
  self.text:setText(param.text or "")
  self.rootNode:setVisible(true)
end

function UIEditorHelpPlane:Hide()
  self.rootNode:setVisible(false)
end

function UIEditorHelpPlane:DoMsgHandler()
  local switch = {}
  return switch
end
