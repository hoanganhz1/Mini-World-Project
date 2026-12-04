local UIEditorBaseNode = ClassEx("UIEditorBaseNode", ClassList.MiniUICommonNodeClass)

function UIEditorBaseNode:Init()
  self.msgHandler = GetInst("UgcMsgHandler"):GetUIEditor()
  self.miniUIComponents = GetInst("MiniUIComponents")
  self.eventDispatcher = GetInst("MiniUIEventDispatcher")
  self.modelMG = GetInst("UIEditorModelManager")
  self.evenTab = nil
  self.eventKeys = {}
  self.componentKeys = {}
  self.visible = true
  self.isChangeParent = false
  GetInst("UIEditorFunction"):AddBaseNode(self)
end

function UIEditorBaseNode:init()
end

function UIEditorBaseNode:onLoad()
end

function UIEditorBaseNode:onShow()
end

function UIEditorBaseNode:onHide()
end

function UIEditorBaseNode:onRemove()
end

function UIEditorBaseNode:Hotfix()
  GetInst("UIEditorFunction"):AddHotFixClass(self.className)
end

function UIEditorBaseNode:SetCallBack(...)
  local key = GetInst("UIEditorFunction"):SetCallBack(...)
  table.insert(self.componentKeys, key)
end

function UIEditorBaseNode:AddEventListener(obj, ...)
  if obj then
    local key = GetInst("UIEditorFunction"):RegUIEventAutoRecycle(obj, ...)
    table.insert(self.eventKeys, key)
    return key
  end
end

function UIEditorBaseNode:RemoveEventListener(obj, eventType, key)
  ClassList.MiniUIFunction.clearCallback(GetInst("MiniUIComponents"), key)
end

function UIEditorBaseNode:DoMsgHandler(eventName, param)
  if not self.visible or not self.rootNode then
    return
  end
end

function UIEditorBaseNode:addPackage(packageName)
end

function UIEditorBaseNode:removePackage(packageName)
end

function UIEditorBaseNode:baseOnExit()
  if self.removeEventKey then
    self:RemoveEventListener(self.rootNode, UIEventType_Exit, self.removeEventKey)
    self.removeEventKey = nil
  end
  for _, value in pairs(self.eventKeys) do
    self.eventDispatcher:clearCallback(value)
  end
  for _, value in pairs(self.componentKeys) do
    ClassList.MiniUIFunction.clearCallback(self.miniUIComponents, value)
  end
  if self.OnExit then
    self:OnExit()
  end
  if not self.keepRootNode then
    self.rootNode = nil
  end
end

function UIEditorBaseNode:registerMsg()
  if not self.rootNode then
    return
  end
  self.evenTab = self:DoMsgHandler()
  self.msgHandler:regByEventTab(self.evenTab)
  self.removeEventKey = self:AddEventListener(self.rootNode, UIEventType_Exit, function(context)
    if self.isChangeParent then
      return
    end
    self:baseOnExit()
    if self.evenTab then
      self.msgHandler:unregByEventTab(self.evenTab)
      self.evenTab = nil
    end
  end, -1)
end

function UIEditorBaseNode:dispatcher(eventName, ...)
  self.msgHandler:dispatcher(eventName, ...)
end

function UIEditorBaseNode:delayDispatcher(eventName, ...)
  self.msgHandler:delayDispatcher(eventName, ...)
end

function UIEditorBaseNode:setVisible(visible)
  self.visible = visible
  if self.rootNode then
    self.rootNode:setVisible(visible)
  end
end
