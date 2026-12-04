local UIEditorTipsRoot = ClassEx("UIEditorTipsRoot", ClassList.UIEditorBaseNode)

function UIEditorTipsRoot:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorTipsRoot:initData(param)
  self.parent = param.parent
  self._editorInfo = GetInst("UIEditorInfo")
  self._model = GetInst("UIEditorModelManager"):getCurOpenModel()
end

function UIEditorTipsRoot:initUI(param)
  local rootNode = GComponent:create()
  rootNode:setPosition(0, 0)
  rootNode:setName("tipsRoot")
  self.parent:addChild(rootNode)
  rootNode:makeFullScreen()
  rootNode:addRelation(self.parent, Width_RelationType)
  rootNode:addRelation(self.parent, Height_RelationType)
  self.rootNode = rootNode
  self:registerMsg()
  self.root2 = param.root2
  self._uiList = {}
  local treeMenu = ClassList.UIEditorLayerTreeMenus.new({
    parent = self.rootNode
  })
  self._uiList.treeMenu = treeMenu
  local template = ClassList.UIEditorSaveAsTemplate.new({
    parent = self.rootNode
  })
  self._uiList.template = template
  local tips = ClassList.UIEComponentMenuTips.new({
    parent = self.root2
  })
  self._uiList.tips = tips
  local statusMenus = ClassList.UIEditorStatusMenus.new({
    parent = self.rootNode
  })
  self._uiList.statusMenus = statusMenus
  local combobox = ClassList.UIEditorCombobox.new({
    parent = self.rootNode
  })
  self._uiList.combobox = combobox
  local pivotSelect = ClassList.UIEditorPivotSelect.new({
    parent = self.rootNode
  })
  self._uiList.pivotSelect = pivotSelect
  local helpTip = ClassList.UIEditorHelpPlane.new({
    parent = self.rootNode
  })
  self._uiList.helpTip = helpTip
  self:SetVisible(false)
end

function UIEditorTipsRoot:ShowUIByName(tKey, param)
  for key, ui in pairs(self._uiList) do
    if key == tKey then
      ui:Show(param)
    else
      ui:Hide()
    end
  end
  self:SetVisible(true)
end

function UIEditorTipsRoot:HideUIByName(tKey)
  local ui = self._uiList[tKey]
  if ui then
    ui:Hide()
  end
end

function UIEditorTipsRoot:SetVisible(flg)
  self.rootNode:setVisible(flg)
end

function UIEditorTipsRoot:ShowUI()
  self.rootNode:setVisible(true)
end

function UIEditorTipsRoot:HideAllUI()
  for key, ui in pairs(self._uiList) do
    ui:Hide()
  end
end

function UIEditorTipsRoot:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.show_treeproperty_popup] = function(eventName, param)
      self:ShowUIByName("treeMenu", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.show_save_as_template] = function(eventName, param)
      self:ShowUIByName("template", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok] = function(eventName, param)
      local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
      local isEditorMod = UIEditorDef.UIEDITOR_STATUS.choose ~= curEditorModel and UIEditorDef.UIEDITOR_STATUS.stateChoose ~= curEditorModel
      if isEditorMod and #self._editorInfo:GetMultNode():GetSelectIds() > 0 and (not param or not param.noTip) and not self._editorInfo:GetIsMultCheck() then
        self:ShowUIByName("tips", param)
      else
        self:HideUIByName("tips")
        self:SetVisible(false)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_mult_check_state_change] = function(eventName, param)
      if not self._editorInfo:GetIsMultCheck() then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_status_menu] = function(eventName, param)
      self:ShowUIByName("statusMenus", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_platform_set] = function(eventName, param)
      param = param or {}
      param.isPlatform = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_inputlimite_set] = function(eventName, param)
      param = param or {}
      param.isInputLimite = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_outline_set] = function(eventName, param)
      param = param or {}
      param.isEnableOutline = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_shadow_set] = function(eventName, param)
      param = param or {}
      param.isEnableShadow = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_combobox] = function(eventName, param)
      self:HideUIByName("combobox")
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_size_type] = function(eventName, param)
      param = param or {}
      param.isSizeType = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_size_relation] = function(eventName, param)
      param = param or {}
      param.isSizeRelation = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_pos_type] = function(eventName, param)
      param = param or {}
      param.isPosType = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_horizontal_relation] = function(eventName, param)
      param = param or {}
      param.isHorizontalRelation = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_vertical_relation] = function(eventName, param)
      param = param or {}
      param.isVerticalRelation = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_bg_color] = function(eventName, param)
      param = param or {}
      param.isBgColor = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_help_tip] = function(eventName, param)
      param = param or {}
      param.isBgColor = true
      self:ShowUIByName("helpTip", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_set_pivot] = function(eventName, param)
      self:HideAllUI()
      self:ShowUIByName("pivotSelect", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_set_pivot] = function(eventName, param)
      self:HideUIByName("pivotSelect")
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_set_scale9Grid_type] = function(eventName, param)
      param = param or {}
      param.isScale9Grid = true
      self:ShowUIByName("combobox", param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup] = function(eventName, param)
      self:HideAllUI()
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_edit] = function(eventName, param)
      self:HideAllUI()
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.add_element_script] = function(eventName, param)
      self:HideAllUI()
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.add_custompic_ui] = function(eventName, param)
      self:HideAllUI()
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_copy] = function(eventName, param)
      self:HideAllUI()
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_copy_end] = function(eventName, param)
      self:HideAllUI()
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_delete] = function(eventName, param)
      self:HideAllUI()
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start] = function(eventName, param)
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      self:SetVisible(true)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_start] = function(eventName, param)
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin] = function(eventName, param)
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end] = function(eventName, param)
      self:SetVisible(true)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      self:SetVisible(true)
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_begin] = function(eventName, param)
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_drag_begin] = function(eventName, param)
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_drag_end] = function(eventName, param)
      self:SetVisible(true)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_ctrl_begin] = function(eventName, param)
      self:HideUIByName("tips")
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_ctrl_end] = function(eventName, param)
      self:ShowUIByName("tips")
      self:SetVisible(true)
    end
  }
  return switch
end
