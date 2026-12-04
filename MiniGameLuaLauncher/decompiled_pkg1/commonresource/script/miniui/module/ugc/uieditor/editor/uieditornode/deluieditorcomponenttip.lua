local UIEditorComponentTip = ClassEx("UIEditorComponentTip", ClassList.UIEditorBaseNode)

function UIEditorComponentTip:Init(param)
  self:initData(param)
  self:initUI()
end

function UIEditorComponentTip:initData(param)
  if not param then
    Log("[UIEditorComponentTip:initData]: param is null")
    return
  end
  self.parent = param.parent
  self.model = param.model
  self._visible = true
  self.interval = 14
end

function UIEditorComponentTip:initUI()
  if not self.rootNode then
    self.rootNode = UIPackage:createObject("UIEditor", "ComponentTip")
    self:registerMsg()
    self.parent:addChild(self.rootNode)
    if not self.rootNode then
      Log("[UIEditorComponentTip:initUI]: self.rootNode is null")
      return
    end
    self.button_copy = self.rootNode:getChild("button_copy")
    self.button_delete = self.rootNode:getChild("button_delete")
    self.button_edit = self.rootNode:getChild("button_edit")
    self.button_trigger = self.rootNode:getChild("button_trigger")
    self:AddEventListener(self.button_copy, UIEventType_Click, function(eventData)
      self:OnCopyDown()
    end)
    self:AddEventListener(self.button_delete, UIEventType_Click, function(eventData)
      self:OnDeletDown()
    end)
    self:AddEventListener(self.button_edit, UIEventType_Click, function(eventData)
      self:OnEditDown()
    end)
    self:AddEventListener(self.button_trigger, UIEventType_Click, function(eventData)
      self:OnTriggerDown()
    end)
    self.arrow = self.rootNode:getChild("arrow")
    self.controller = self.rootNode:getController("component_tip")
    self.controller2 = self.rootNode:getController("component_type")
    self:Hide()
  end
end

function UIEditorComponentTip:RefreshUI(param)
  if self.model then
    local data = self.model:getCurrentNodeData()
    if data and data.uiType then
      self:ResetTrigger(data)
    end
    if data and data.pComponentNode and not param.noTip then
      if data and data.uiType then
        self.uiType = data.uiType
        local param = {
          standby1 = data.uiType
        }
        g_developerUI:StandReportEvent("UIEDIT_COMPONENTEDITMENU", "-", "view", param)
      end
      self:Show()
      self:ResetPos(data)
    else
      self:Hide()
    end
  end
end

function UIEditorComponentTip:ResetTrigger(data)
  local index = 0
  if UICOMPONENT_BUTTON == data.uiType then
    index = 1
  end
  if self.controller2 then
    self.controller2:setSelectedIndex(index)
  end
  self:ResetArrow(true)
end

function UIEditorComponentTip:ResetArrow(_b)
  if self.arrow then
    local pos = self.arrow:getPosition()
    local width = self.rootNode:getViewWidth() / 2
    local selfWidth = self.arrow:getHeight() / 2
    if _b then
      pos.x = width + selfWidth
    else
      pos.x = width - selfWidth
    end
    self.arrow:setPosition(pos.x, pos.y)
  end
end

function UIEditorComponentTip:Show()
  self._visible = true
  self.rootNode:setVisible(true)
end

function UIEditorComponentTip:Hide()
  self._visible = false
  self.rootNode:setVisible(false)
end

function UIEditorComponentTip:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok] = function(eventName, param)
      local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
      if UIEditorDef.UIEDITOR_STATUS.normal == curEditorModel then
        self:RefreshUI(param)
        self.reset = false
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_edit] = function(eventName, param)
      self:Hide()
      self.reset = false
    end,
    [UIEditorMsg.UIEDITOR_MSG.add_element_script] = function(eventName, param)
      self:Hide()
      self.reset = false
    end,
    [UIEditorMsg.UIEDITOR_MSG.add_custompic_ui] = function(eventName, param)
      self:Hide()
      self.reset = false
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_copy] = function(eventName, param)
      self:Hide()
      self.reset = false
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_copy_end] = function(eventName, param)
      self:RefreshUI({})
      self.reset = false
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_delete] = function(eventName, param)
      self:Hide()
      self.reset = false
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start] = function(eventName, param)
      if self.rootNode:isVisible() then
        self.reset = true
      end
      self:Hide()
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      if self.reset then
        local data = self.model:getCurrentNodeData()
        if data and data.pComponentNode then
          self:Show()
          self:ResetPos(data)
        end
        self.reset = false
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_start] = function(eventName, param)
      if self.rootNode:isVisible() then
        self.reset = true
      end
      self:Hide()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin] = function(eventName, param)
      if self.rootNode:isVisible() then
        self.reset = true
      end
      self:Hide()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end] = function(eventName, param)
      if self.reset then
        local data = self.model:getCurrentNodeData()
        if data and data.pComponentNode then
          self:Show()
          self:ResetPos(data)
        end
        self.reset = false
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle] = function(eventName, param)
      if self.model and self._visible then
        local data = self.model:getCurrentNodeData()
        if data and data.pComponentNode then
          self:ResetPos(data)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size] = function(eventName, param)
      if self.model and self._visible then
        local data = self.model:getCurrentNodeData()
        if data and data.pComponentNode then
          self:ResetPos(data)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos] = function(eventName, param)
      if self.model and self._visible then
        local data = self.model:getCurrentNodeData()
        if data and data.pComponentNode then
          self:ResetPos(data)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_bg_scale] = function(eventName, param)
      if self.model and self._visible then
        local data = self.model:getCurrentNodeData()
        if data and data.pComponentNode then
          self:ResetPos(data)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_begin] = function(eventName, param)
      if self.rootNode:isVisible() then
        self.reset = true
      end
      self:Hide()
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_end] = function(eventName, param)
    end
  }
  return switch
end

function UIEditorComponentTip:OnCopyDown()
  if self.uiType then
    local param = {
      standby1 = self.uiType
    }
    g_developerUI:StandReportEvent("UIEDIT_COMPONENTEDITMENU", "Copy", "click", param)
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_copy)
end

function UIEditorComponentTip:OnDeletDown()
  if self.uiType then
    local param = {
      standby1 = self.uiType
    }
    g_developerUI:StandReportEvent("UIEDIT_COMPONENTEDITMENU", "Delete", "click", param)
  end
  g_developerUI:StandReportEvent("UIEDIT_DELETEPOPUP", "-", "view")
  local data = self.model:getCurrentNodeData()
  if data then
    g_developerUI:ShowMessageBox(2, nil, GetS(100998), {
      GetS(969),
      GetS(970)
    }, self, {
      self.OnButtonDeleteSure,
      self.OnButtonDeleteCancel
    }, data.id)
  end
end

function UIEditorComponentTip:OnButtonDeleteSure(param)
  g_developerUI:StandReportEvent("UIEDIT_DELETEPOPUP", "Confirm", "click")
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_delete_ctl, param)
  g_developerUI:HideMessageBox()
end

function UIEditorComponentTip:OnButtonDeleteCancel(param)
  g_developerUI:StandReportEvent("UIEDIT_DELETEPOPUP", "Close", "click")
  g_developerUI:HideMessageBox()
end

function UIEditorComponentTip:OnEditDown()
  if self.uiType then
    local param = {
      standby1 = self.uiType
    }
    g_developerUI:StandReportEvent("UIEDIT_COMPONENTEDITMENU", "Attribute", "click", param)
  end
  local data = self.model:getCurrentNodeData()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_edit, data.id)
end

function UIEditorComponentTip:OnTriggerDown()
  if self.uiType then
    local param = {
      standby1 = self.uiType
    }
    g_developerUI:StandReportEvent("UIEDIT_COMPONENTEDITMENU", "AddTriggerItem", "click", param)
  end
  local pageId = self.model.data.uiid
  local data = self.model:getCurrentNodeData()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_element_script, {
    pid = pageId,
    btnid = data.id,
    leftTabBtnIndex = 2
  })
end

function UIEditorComponentTip:GetParentsAngle(angle, data)
  if data then
    angle = angle + data.attrs.angle
    if data.parent then
      return self:GetParentsAngle(angle, data.parent)
    else
      return angle
    end
  end
end

function UIEditorComponentTip:ResetPos(data)
  local pos = data.pComponentNode.rootNode:localToGlobal({x = 0, y = 0})
  local angle = data.attrs.angle
  angle = self:GetParentsAngle(angle, data.parent)
  local width = data.attrs.width
  local height = data.attrs.height
  local pos = data.pComponentNode.rootNode:localToGlobal({x = 0, y = 0})
  local pos1 = data.pComponentNode.rootNode:localToGlobal({x = 0, y = height})
  local pos2 = data.pComponentNode.rootNode:localToGlobal({x = width, y = 0})
  width = pos2.x - pos1.x
  height = pos1.y - pos1.y
  local selfWidth = self.rootNode:getViewWidth()
  local selfHeight = self.rootNode:getViewHeight()
  local posX = pos.x - selfWidth / 2 + width / 2
  local posY = pos.y - selfHeight
  local sita = math.atan(height / width)
  local angle_sita = 180 * sita / math.pi
  local angle_sum = angle_sita + angle
  local diagonal = math.sqrt(width * width + height * height)
  if 0 ~= angle then
    local cos = math.cos(angle_sum * math.pi / 180)
    posX = pos.x - selfWidth / 2 + diagonal * cos / 2
  end
  if 90 < angle and angle < 180 then
    local angle_sita2 = angle - 90
    local sin = math.sin(angle_sita2 * math.pi / 180)
    posY = pos.y - selfHeight - height * sin
  elseif 180 <= angle and angle < 270 then
    local angle_sita3 = angle_sum - 180
    local sin = math.sin(angle_sita3 * math.pi / 180)
    posY = pos.y - selfHeight - diagonal * sin
  elseif 270 <= angle and angle <= 360 then
    local angle_sita2 = angle - 270
    local sin = math.cos(angle_sita2 * math.pi / 180)
    posY = pos.y - selfHeight - width * sin
  end
  posY = posY - self.interval
  if posY < 0 then
    if self.controller then
      self.controller:setSelectedIndex(1)
      self:ResetArrow(false)
    end
    if height < 600 then
      posY = pos.y + height
      if 0 ~= angle then
        if angle < 90 then
          local sin = math.sin(angle_sum * math.pi / 180)
          posY = pos.y + diagonal * sin
        elseif 90 <= angle and angle < 180 then
          local angle_sita2 = 180 - angle
          local sin = math.sin(angle_sita2 * math.pi / 180)
          posY = pos.y + width * sin
        elseif 180 <= angle and angle <= 270 then
          posY = pos.y
        else
          local angle_sita3 = angle - 270
          local sin = math.sin(angle_sita3 * math.pi / 180)
          posY = pos.y + height * sin
        end
      end
      posY = posY + self.interval
    else
      posY = 0
    end
  elseif self.controller then
    self.controller:setSelectedIndex(0)
    self:ResetArrow(true)
  end
  local winsize = UIEditorDef:getRootSize()
  if posX < 0 then
    posX = 0
  end
  if posX > winsize.width - selfWidth then
    posX = winsize.width - selfWidth
  end
  if posY < 0 then
    posY = 0
  end
  if posY > winsize.height - selfHeight then
    posY = winsize.height - selfHeight
  end
  self.rootNode:setPosition(posX, posY)
end
