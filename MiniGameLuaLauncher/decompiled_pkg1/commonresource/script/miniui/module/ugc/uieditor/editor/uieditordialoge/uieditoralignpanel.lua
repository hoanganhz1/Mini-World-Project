local UIEditorAlignPanel = ClassEx("UIEditorAlignPanel", ClassList.UIEditorBaseNode)

function UIEditorAlignPanel:Init(param)
  self:InitData(param)
  self:InitUI()
end

function UIEditorAlignPanel:InitData(param)
  param = param or {}
  self.parent = param.parent
  self.model = param.model
  self.ui = param.ui
  self.mask = param.mask
  self.widget = {}
  self.pos = {x = 0, y = 0}
  self._visible = false
  self.widget.buttons = {}
  self.widget.buttons[1] = self.ui:getChild("1")
  self.widget.buttons[2] = self.ui:getChild("2")
  self.widget.buttons[3] = self.ui:getChild("3")
  self.widget.buttons[4] = self.ui:getChild("4")
  self.widget.buttons[5] = self.ui:getChild("5")
  self.widget.buttons[6] = self.ui:getChild("6")
  self.widget.buttons[7] = self.ui:getChild("7")
  self.widget.buttons[8] = self.ui:getChild("8")
  self.widget.buttons[9] = self.ui:getChild("9")
  self.alignMsgIdnex = {}
  self.alignMsgIdnex[1] = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top_left
  self.alignMsgIdnex[2] = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top
  self.alignMsgIdnex[3] = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_top_right
  self.alignMsgIdnex[4] = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_left
  self.alignMsgIdnex[5] = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_center
  self.alignMsgIdnex[6] = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_right
  self.alignMsgIdnex[7] = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom_left
  self.alignMsgIdnex[8] = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom
  self.alignMsgIdnex[9] = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_bottom_right
  for i = 1, 9 do
    if self.widget.buttons[i] then
      self:AddEventListener(self.widget.buttons[i], UIEventType_Click, function(context)
        self:OnButtonDown(self.widget.buttons[i], context, self, i)
      end)
    end
  end
  self.rootNode = self.ui
  self:registerMsg()
end

function UIEditorAlignPanel:OnExit()
  self.parent = nil
end

function UIEditorAlignPanel:Show(param)
  self._param = param
  if self.ui and self.mask then
    self.ui:setVisible(true)
    self.mask:setVisible(true)
    self._visible = true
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

function UIEditorAlignPanel:Hide()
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

function UIEditorAlignPanel:InitUI()
  if self.mask then
    self:AddEventListener(self.mask, UIEventType_TouchBegin, function(context)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_alignpanel_popup)
    end)
  end
  if self.ui then
  end
end

function UIEditorAlignPanel:OnTick()
  if self._visible then
    self:UpdatePos()
  end
end

function UIEditorAlignPanel:UpdatePos()
  if self.ui then
    if self._param and self._param.item then
      local node = self._param.item
      local nodePos = node:localToGlobal({x = 0, y = 0})
      self.pos.x = nodePos.x
      self.pos.y = nodePos.y
      local height = self.ui:getHeight()
      self.pos.y = self.pos.y - height
    end
    if self.pos and self.pos.x and self.pos.y then
      self.ui:setPosition(self.pos.x, self.pos.y)
    end
  end
end

function UIEditorAlignPanel:OnButtonDown(obj, context, node, index)
  if 1 <= index and index <= 9 then
    node:dispatcher(node.alignMsgIdnex[index])
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_alignpanel_popup)
  end
end
