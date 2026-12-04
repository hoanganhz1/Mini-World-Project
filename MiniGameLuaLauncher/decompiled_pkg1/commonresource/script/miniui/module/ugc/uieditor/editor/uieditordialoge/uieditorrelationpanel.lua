local UIEditorRelationPanel = ClassEx("UIEditorRelationPanel", ClassList.UIEditorBaseNode)

function UIEditorRelationPanel:Init(param)
  self:InitData(param)
  self:InitUI()
end

function UIEditorRelationPanel:InitData(param)
  param = param or {}
  self.parent = param.parent
  self.model = param.model
  self.ui = param.ui
  self.mask = param.mask
  self.widget = {}
  self.pos = {x = 0, y = 0}
  self._visible = false
  self.titleH = {
    "",
    GetS(100987),
    GetS(100988),
    GetS(100989)
  }
  self.titleV = {
    "",
    GetS(100990),
    GetS(100991),
    GetS(100992)
  }
  self.widget.lefts = {}
  self.widget.lefts[1] = self.ui:getChild("left1")
  self.widget.lefts[2] = self.ui:getChild("left2")
  self.widget.lefts[3] = self.ui:getChild("left3")
  self.widget.rights = {}
  self.widget.rights[1] = self.ui:getChild("right1")
  self.widget.rights[2] = self.ui:getChild("right2")
  self.widget.rights[3] = self.ui:getChild("right3")
  self.widget.tops = {}
  self.widget.tops[1] = self.ui:getChild("top1")
  self.widget.tops[2] = self.ui:getChild("top2")
  self.widget.tops[3] = self.ui:getChild("top3")
  self.widget.bottoms = {}
  self.widget.bottoms[1] = self.ui:getChild("bottom1")
  self.widget.bottoms[2] = self.ui:getChild("bottom2")
  self.widget.bottoms[3] = self.ui:getChild("bottom3")
  self.widget.button_left = self.ui:getChild("button_left")
  self:AddEventListener(self.widget.button_left, UIEventType_Click, function(context)
    self:OnButtonLeftDown(self.widget.button_left, context, self)
  end)
  self.widget.button_right = self.ui:getChild("button_right")
  self:AddEventListener(self.widget.button_right, UIEventType_Click, function(context)
    self:OnButtonRightDown(self.widget.button_right, context, self)
  end)
  self.widget.button_top = self.ui:getChild("button_top")
  self:AddEventListener(self.widget.button_top, UIEventType_Click, function(context)
    self:OnButtonTopDown(self.widget.button_top, context, self)
  end)
  self.widget.button_bottom = self.ui:getChild("button_bottom")
  self:AddEventListener(self.widget.button_bottom, UIEventType_Click, function(context)
    self:OnButtonBottomDown(self.widget.button_bottom, context, self)
  end)
  self.widget.titleH = self.ui:getChild("title1")
  self.widget.titleV = self.ui:getChild("title2")
  self.rootNode = self.ui
  self:registerMsg()
end

function UIEditorRelationPanel:OnExit()
  self.parent = nil
end

function UIEditorRelationPanel:Show(param)
  self._param = param
  if self.ui and self.mask then
    self.ui:setVisible(true)
    self.mask:setVisible(true)
    self._visible = true
  end
  self:ShowRelation()
  self:UpdatePos()
  if self.tick_key then
    GetInst("MiniUIScheduler"):unreg(self.tick_key)
    self.tick_key = nil
  end
  self.tick_key = GetInst("MiniUIScheduler"):regGloabel(function()
    self:OnTick()
  end, 0.03, -1, 0, false)
end

function UIEditorRelationPanel:ShowRelation()
  if self.model and self.model.data and self.model.data.currentNodeData then
    local data = self.model.data.currentNodeData
    if data and data.attrs then
      local relation = data.attrs.relation or {0, 0}
      if relation[1] then
        self:ShowRelationHorizontal(relation[1])
      end
      if relation[2] then
        self:ShowRelationVertical(relation[2])
      end
    end
  end
end

function UIEditorRelationPanel:ShowRelationHorizontal(relation)
  for i = 1, 3 do
    if self.widget.lefts[i] then
      if relation == 1 or relation == 2 then
        self.widget.lefts[i]:setAlpha(1)
        self.widget.lefts[i]:setColor({
          r = 255,
          g = 137,
          b = 32
        })
      else
        self.widget.lefts[i]:setAlpha(0.5)
        self.widget.lefts[i]:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
    if self.widget.rights[i] then
      if relation == 1 or relation == 3 then
        self.widget.rights[i]:setAlpha(1)
        self.widget.rights[i]:setColor({
          r = 255,
          g = 137,
          b = 32
        })
      else
        self.widget.rights[i]:setAlpha(0.5)
        self.widget.rights[i]:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
  end
  if self.widget.titleH and 0 <= relation and relation <= 3 then
    self.widget.titleH:setText(self.titleH[relation + 1])
  end
end

function UIEditorRelationPanel:ShowRelationVertical(relation)
  for i = 1, 3 do
    if self.widget.tops[i] then
      if relation == 1 or relation == 2 then
        self.widget.tops[i]:setAlpha(1)
        self.widget.tops[i]:setColor({
          r = 255,
          g = 137,
          b = 32
        })
      else
        self.widget.tops[i]:setAlpha(0.5)
        self.widget.tops[i]:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
    if self.widget.bottoms[i] then
      if relation == 1 or relation == 3 then
        self.widget.bottoms[i]:setAlpha(1)
        self.widget.bottoms[i]:setColor({
          r = 255,
          g = 137,
          b = 32
        })
      else
        self.widget.bottoms[i]:setAlpha(0.5)
        self.widget.bottoms[i]:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
  end
  if self.widget.titleV and 0 <= relation and relation <= 3 then
    self.widget.titleV:setText(self.titleV[relation + 1])
  end
end

function UIEditorRelationPanel:Hide()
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

function UIEditorRelationPanel:InitUI()
  if self.mask then
    self:AddEventListener(self.mask, UIEventType_TouchBegin, function(context)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_relationpanel_popup)
    end)
  end
  if self.ui then
  end
end

function UIEditorRelationPanel:OnTick()
  if self._visible then
    self:UpdatePos()
  end
end

function UIEditorRelationPanel:UpdatePos()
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

function UIEditorRelationPanel:OnButtonLeftDown(obj, context, node)
  if self.model and self.model.data and self.model.data.currentNodeData then
    local data = self.model.data.currentNodeData
    if data and data.attrs then
      local relation = data.attrs.relation or {0, 0}
      local index = relation[1]
      if relation[1] == 0 then
        index = 2
      elseif relation[1] == 1 then
        index = 3
      elseif relation[1] == 2 then
        index = 0
      elseif relation[1] == 3 then
        index = 1
      end
      node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_horizontal_ctl, index)
      self:ShowRelationHorizontal(index)
    end
  end
end

function UIEditorRelationPanel:OnButtonRightDown(obj, context, node)
  if self.model and self.model.data and self.model.data.currentNodeData then
    local data = self.model.data.currentNodeData
    if data and data.attrs then
      local relation = data.attrs.relation or {0, 0}
      local index = relation[1]
      if relation[1] == 0 then
        index = 3
      elseif relation[1] == 1 then
        index = 2
      elseif relation[1] == 2 then
        index = 1
      elseif relation[1] == 3 then
        index = 0
      end
      node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_horizontal_ctl, index)
      self:ShowRelationHorizontal(index)
    end
  end
end

function UIEditorRelationPanel:OnButtonTopDown(obj, context, node)
  if self.model and self.model.data and self.model.data.currentNodeData then
    local data = self.model.data.currentNodeData
    if data and data.attrs then
      local relation = data.attrs.relation or {0, 0}
      local index = relation[2]
      if relation[2] == 0 then
        index = 2
      elseif relation[2] == 1 then
        index = 3
      elseif relation[2] == 2 then
        index = 0
      elseif relation[2] == 3 then
        index = 1
      end
      node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_vertical_ctl, index)
      self:ShowRelationVertical(index)
    end
  end
end

function UIEditorRelationPanel:OnButtonBottomDown(obj, context, node)
  if self.model and self.model.data and self.model.data.currentNodeData then
    local data = self.model.data.currentNodeData
    if data and data.attrs then
      local relation = data.attrs.relation or {0, 0}
      local index = relation[2]
      if relation[2] == 0 then
        index = 3
      elseif relation[2] == 1 then
        index = 2
      elseif relation[2] == 2 then
        index = 1
      elseif relation[2] == 3 then
        index = 0
      end
      node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_vertical_ctl, index)
      self:ShowRelationVertical(index)
    end
  end
end
