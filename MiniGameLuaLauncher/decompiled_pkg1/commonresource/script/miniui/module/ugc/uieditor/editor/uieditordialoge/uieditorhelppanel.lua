local UIEditorHelpPanel = ClassEx("UIEditorHelpPanel", ClassList.UIEditorBaseNode)

function UIEditorHelpPanel:Init(param)
  self:InitData(param)
  self:InitUI()
end

function UIEditorHelpPanel:InitData(param)
  param = param or {}
  self.parent = param.parent
  self.model = param.model
  self.ui = param.ui
  self.mask = param.mask
  self.widget = {}
  self.pos = {x = 0, y = 0}
  self._visible = false
  self.rootNode = self.ui
  self:registerMsg()
end

function UIEditorHelpPanel:OnExit()
  self.parent = nil
end

function UIEditorHelpPanel:isVisible()
  return self._visible
end

function UIEditorHelpPanel:Show(param)
  self._param = param
  if self.ui and self.mask then
    self.ui:setVisible(true)
    self.mask:setVisible(true)
    self._visible = true
    if self._param.title then
      self.widget.title = self.ui:getChild("title")
      if self.widget.title then
        self.widget.title:setText(self._param.title)
      end
    end
    if self._param.content then
      self.widget.content = self.ui:getChild("content")
      if self.widget.content then
        self.widget.content:setText(self._param.content)
      end
    end
  end
  self:UpdatePos()
  if self.tick_key then
    GetInst("MiniUIScheduler"):unreg(self.tick_key)
    self.tick_key = nil
  end
  self.tick_key = GetInst("MiniUIScheduler"):regGloabel(function()
    self:OnTick()
  end, 0.03, -1, 0, false)
end

function UIEditorHelpPanel:Hide()
  if self.ui and self.mask then
    self.ui:setVisible(false)
    self.mask:setVisible(false)
    self._visible = false
  end
  if self.tick_key then
    GetInst("MiniUIScheduler"):unreg(self.tick_key)
    self.tick_key = nil
  end
end

function UIEditorHelpPanel:InitUI()
  if self.mask then
    self:AddEventListener(self.mask, UIEventType_TouchBegin, function(context)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_helppanel_popup)
    end)
  end
  if self.ui then
    self.widget.button_close = self.ui:getChild("button_close")
    if self.widget.button_close then
      self:AddEventListener(self.widget.button_close, UIEventType_Click, function(context)
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_helppanel_popup)
      end)
    end
  end
end

function UIEditorHelpPanel:OnTick()
  if self._visible then
    self:UpdatePos()
  end
end

function UIEditorHelpPanel:UpdatePos()
  if self.ui then
    if self._param and self._param.item then
      local node = self._param.item
      local node_pos = node:localToGlobal({x = 0, y = 0})
      if self.oldNodePos and self.oldNodePos.x == node_pos.x and self.oldNodePos.y == node_pos.y then
        return
      end
      self.pos.x = node_pos.x
      self.pos.y = node_pos.y
      if node.getViewWidth then
        self.pos.x = self.pos.x + node:getViewWidth() - self.ui:getViewWidth()
      end
      local box = self._param.box
      local height = self.widget.content:getHeight()
      self.widget.bkg = self.ui:getChild("bkg")
      if self.widget.bkg then
        height = self.widget.bkg:getHeight()
      end
      local posY = node_pos.y
      local boxHeight = box:getHeight()
      if boxHeight < posY + height then
        self.pos.y = self.pos.y - height
      end
      self.oldNodePos = node_pos
    end
    if self.pos and self.pos.x and self.pos.y then
      self.ui:setPosition(self.pos.x, self.pos.y)
    end
  end
end
