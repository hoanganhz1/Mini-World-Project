local ToolModeRegionSelectNode = ClassEx("ToolModeRegionSelectNode")

function ToolModeRegionSelectNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
end

function ToolModeRegionSelectNode:Refresh()
end

function ToolModeRegionSelectNode:InitUI()
  self.widgets = {}
  self.MODE = {
    FILL = 1,
    DELETE = 2,
    COPY = 3,
    PASTE = 4,
    MOVE = 5,
    SWAP = 6,
    PILE = 7
  }
  self.MOVE_TYPE = {
    X = 1,
    Y = 2,
    Z = 3,
    ROTATION = 4
  }
  self.MOVE_PARAM = {
    MIN = -50,
    MAX = 50,
    DEFAULT = 0
  }
  self.data = {}
  self.data.modeIndex = 0
  self.key = {}
  self.data.bButtonEnable = false
  self.data.bHasBeginPoint = false
  self.data.bHasEndPoint = false
  self.data.bCopyed = false
  if self.root then
    self.widgets.mainBtns = {}
    self.key.mainBtns = {}
    self.UI_MAIN_BTN_NAME = {
      "main_btn_fill",
      "main_btn_delete",
      "main_btn_copy",
      "main_btn_paste",
      "main_btn_move",
      "main_btn_swap",
      "main_btn_pile"
    }
    for _, mode in pairs(self.MODE) do
      if self.UI_MAIN_BTN_NAME[mode] then
        self.widgets.mainBtns[mode] = self.root:getChild(self.UI_MAIN_BTN_NAME[mode])
        if self.widgets.mainBtns[mode] then
          self:removeEventListener(self.widgets.mainBtns[mode], self.key.mainBtns[mode])
          self.key.mainBtns[mode] = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainBtns[mode], UIEventType_Click, function(obj, context)
            self:OnButtonMainDown(mode)
            if mode == self.MODE.FILL then
              GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "Filling", "click")
            elseif mode == self.MODE.DELETE then
              GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "Delete", "click")
            elseif mode == self.MODE.COPY then
              GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "Copy", "click")
            elseif mode == self.MODE.PASTE then
              GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "Paste", "click")
            elseif mode == self.MODE.MOVE then
              GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "Move", "click")
            elseif mode == self.MODE.SWAP then
              GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "Replace", "click")
            elseif mode == self.MODE.PILE then
              GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "Overlay", "click")
            end
          end)
        end
      end
    end
    self.widgets.mainBoard1 = self.root:getChild("main_board1")
    if self.widgets.mainBoard1 then
      self.widgets.mainBoard1Value1 = self.widgets.mainBoard1:getChild("value1")
      self.widgets.mainBoard1Value2 = self.widgets.mainBoard1:getChild("value2")
      self.widgets.mainBoard1Value3 = self.widgets.mainBoard1:getChild("value3")
    end
    self.widgets.mainBoard2 = self.root:getChild("main_board2")
    if self.widgets.mainBoard2 then
      self.widgets.btnCancelArea = self.widgets.mainBoard2:getChild("btn_cancel_area")
      self:removeEventListener(self.widgets.btnCancelArea, self.key.btnCancelArea)
      self.key.btnCancelArea = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnCancelArea, UIEventType_Click, function(obj, context)
        self:OnButtonCancelArea()
        GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "Cancelarea", "click")
      end)
      self.widgets.btnCancelAreaKey = self.widgets.btnCancelArea:getChild("keyText")
      if self.widgets.btnCancelAreaKey then
        self.widgets.btnCancelAreaKey:setText("Q")
        if GetClientInfo():isMobile() then
          self.widgets.btnCancelAreaKey:setVisible(false)
        end
      end
      self.widgets.btnCancelEndpoint = self.widgets.mainBoard2:getChild("btn_cancel_endpoint")
      self:removeEventListener(self.widgets.btnCancelEndpoint, self.key.btnCancelEndpoint)
      self.key.btnCancelEndpoint = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnCancelEndpoint, UIEventType_Click, function(obj, context)
        self:OnButtonCancelEndpoint()
        GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "Cancelendpoint", "click")
      end)
      self.widgets.btnCancelEndpointKey = self.widgets.btnCancelEndpoint:getChild("keyText")
      if self.widgets.btnCancelEndpointKey then
        self.widgets.btnCancelEndpointKey:setText("E")
        if GetClientInfo():isMobile() then
          self.widgets.btnCancelEndpointKey:setVisible(false)
        end
      end
    end
    self.widgets.mainBoard3 = self.root:getChild("main_board3")
    if self.widgets.mainBoard3 then
      self:InitSlider(self.widgets.mainBoard3, "x_slider", self.key.sliderX, self.MOVE_TYPE.X)
      self:InitSlider(self.widgets.mainBoard3, "y_slider", self.key.sliderY, self.MOVE_TYPE.Y)
      self:InitSlider(self.widgets.mainBoard3, "z_slider", self.key.sliderZ, self.MOVE_TYPE.Z)
      self:InitInput(self.widgets.mainBoard3, "x_slider", self.key.sliderX, self.MOVE_TYPE.X)
      self:InitInput(self.widgets.mainBoard3, "y_slider", self.key.sliderY, self.MOVE_TYPE.Y)
      self:InitInput(self.widgets.mainBoard3, "z_slider", self.key.sliderZ, self.MOVE_TYPE.Z)
      local buttonSure = self.widgets.mainBoard3:getChild("button_sure")
      self:removeEventListener(buttonSure, self.key.buttonSure)
      self.key.buttonSure = GetInst("MiniUIEventDispatcher"):addEventListener(buttonSure, UIEventType_Click, function(obj, context)
        self:OnButtonMoveSure()
      end)
      if buttonSure then
        local title = buttonSure:getChild("title")
        if title then
          title:setPosition(48, 10)
        end
      end
      local buttonCancel = self.widgets.mainBoard3:getChild("button_cancel")
      self:removeEventListener(buttonCancel, self.key.buttonCancel)
      self.key.buttonCancel = GetInst("MiniUIEventDispatcher"):addEventListener(buttonCancel, UIEventType_Click, function(obj, context)
        self:OnButtonMoveCancel()
      end)
      if buttonCancel then
        local title = buttonCancel:getChild("title")
        if title then
          title:setPosition(48, 10)
        end
      end
      local buttonRotate = self.widgets.mainBoard3:getChild("button_rotate")
      self:removeEventListener(buttonRotate, self.key.buttonRotate)
      self.key.buttonRotate = GetInst("MiniUIEventDispatcher"):addEventListener(buttonRotate, UIEventType_Click, function(obj, context)
        self:OnButtonRotate()
      end)
      if buttonRotate then
        local title = buttonRotate:getChild("title")
        if title then
          title:setPosition(48, 10)
        end
      end
    end
    self.widgets.boardController = self.root:getController("board")
    self.widgets.main_tip = self.root:getChild("main_tip")
    self.widgets.buttonRevoke = self.root:getChild("button_revoke")
    self:removeEventListener(self.widgets.buttonRevoke, self.key.buttonRevoke)
    self.key.buttonRevoke = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRevoke, UIEventType_Click, function(obj, context)
      self:OnRevoke()
    end)
    self.widgets.buttonRecovery = self.root:getChild("button_recovery")
    self:removeEventListener(self.widgets.buttonRecovery, self.key.buttonRecovery)
    self.key.buttonRecovery = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRecovery, UIEventType_Click, function(obj, context)
      self:OnRecovery()
    end)
    self:EnableAllButtons(false)
    self:RefreshTip(GetS(14532))
    self:RefreshPasteButton()
  end
end

function ToolModeRegionSelectNode:Reset()
  GetInst("UGCToolInterface"):ClearAreaModePasteState()
  self:OnButtonCancelArea()
end

function ToolModeRegionSelectNode:SetVisible(v)
  if self.root then
    self._visible = v
    self.root:setVisible(v)
    if v then
      GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_AREA_SHORTCUTBAR", "-", "view")
    end
  end
end

function ToolModeRegionSelectNode:OnKeyDown(keyCode)
end

function ToolModeRegionSelectNode:OnKeyUp(keyCode)
  if not self._visible then
    return
  end
  local index = 0
  if InputKeyCode.SDLK_1 == keyCode then
    index = 1
  elseif InputKeyCode.SDLK_2 == keyCode then
    index = 2
  elseif InputKeyCode.SDLK_3 == keyCode then
    index = 3
  elseif InputKeyCode.SDLK_4 == keyCode then
    index = 4
  elseif InputKeyCode.SDLK_5 == keyCode then
    index = 5
  elseif InputKeyCode.SDLK_6 == keyCode then
    index = 6
  elseif InputKeyCode.SDLK_7 == keyCode then
    index = 7
  elseif InputKeyCode.SDLK_q == keyCode then
    if self.data.bHasBeginPoint then
      self:OnButtonCancelArea()
    end
  elseif InputKeyCode.SDLK_e == keyCode then
    if self.data.bHasEndPoint then
      self:OnButtonCancelEndpoint()
    end
  elseif InputKeyCode.SDLK_z == keyCode then
  elseif InputKeyCode.SDLK_b == keyCode then
  end
  if 0 < index then
    self:OnButtonMainDown(index)
  end
end

function ToolModeRegionSelectNode:removeEventListener(obj, key)
  if key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, key)
    key = nil
  end
end

function ToolModeRegionSelectNode:InitSlider(parentUI, name, key, type)
  if parentUI then
    local child = parentUI:getChild(name)
    if child then
      local slider = child:getChild("slider")
      if slider then
        self:removeEventListener(slider, key)
        key = GetInst("MiniUIEventDispatcher"):addEventListener(slider, UIEventType_Changed, function(obj, context)
          self:OnSliderChange(obj, context, slider, type)
        end)
        slider:setMin(0)
        slider:setMax(self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN)
        slider:setValue((self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN) / 2)
        self:SetInputValueBySlider(slider, 0)
      end
    end
  end
end

function ToolModeRegionSelectNode:UpdateSlider(parentUI, name, value)
  if parentUI then
    local child = parentUI:getChild(name)
    if child then
      local slider = child:getChild("slider")
      if slider then
        slider:setValue(value)
        self:SetInputValueBySlider(slider, value - (self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN) / 2)
      end
    end
  end
end

function ToolModeRegionSelectNode:InitInput(parentUI, name, key, type)
  if parentUI then
    local child = parentUI:getChild(name)
    if child then
      local input = child:getChild("input")
      if input then
        input:setKeyboardType(2)
        self:removeEventListener(input, key)
        key = GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_LostFocus, function(obj, context)
          self:OnInputChange(obj, context, input, type)
        end)
      end
    end
  end
end

function ToolModeRegionSelectNode:OnSliderChange(obj, context, slider, type)
  local value = obj:getValue()
  value = math.floor(value)
  value = value - (self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN) / 2
  self:MoveParamChanged(type, value, nil)
  self:SetInputValueBySlider(slider, value)
end

function ToolModeRegionSelectNode:OnInputChange(obj, context, input, type)
  local text = input:getText()
  local value = tonumber(text)
  if value == nil then
    local parentUI = input:getParent()
    if parentUI then
      local slider = parentUI:getChild("slider")
      if slider then
        value = slider:getValue()
        value = slider:getValue() - (self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN) / 2
        input:setText(tostring(math.floor(value)))
      end
    end
    return
  end
  local newValue = value + (self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN) / 2
  if value < self.MOVE_PARAM.MIN then
    value = self.MOVE_PARAM.MIN
    input:setText(tostring(value))
  elseif value > self.MOVE_PARAM.MAX then
    value = self.MOVE_PARAM.MAX
    input:setText(tostring(value))
  end
  self:MoveParamChanged(type, value, nil)
  self:SetSliderByInputValue(input, newValue)
end

function ToolModeRegionSelectNode:InitButtonMove(parentUI, name, sliderName, key, type, bAdd)
  if parentUI then
    local slider
    local child = parentUI:getChild(sliderName)
    if child then
      slider = child:getChild("slider")
    end
    local button = parentUI:getChild(name)
    if button then
      self:removeEventListener(button, key)
      key = GetInst("MiniUIEventDispatcher"):addEventListener(button, UIEventType_Click, function(obj, context)
        self:OnButtonMoveDown(type, bAdd, slider)
      end)
    end
  end
end

function ToolModeRegionSelectNode:OnButtonMoveDown(type, bAdd, slider)
  local value = self:MoveParamChanged(type, nil, bAdd)
  if slider then
    slider:setValue(value + (self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN) / 2)
    self:SetInputValueBySlider(slider, value)
  end
end

function ToolModeRegionSelectNode:SuccessCallback(type, isSuccess, param)
  if type == MAP_EDIT_HANDLE_TYPE_FILL then
    if isSuccess then
      ShowGameTips(GetS(25051))
    end
  elseif type == MAP_EDIT_HANDLE_TYPE_CLEAR then
    if isSuccess then
      ShowGameTips(GetS(25050))
    end
  elseif type == MAP_EDIT_HANDLE_TYPE_COPY then
    if isSuccess then
      ShowGameTips(GetS(25054))
      if MapEditManager:GetIsCopyedArea() then
        self.data.bCopyed = true
        self:EnableAllButtons(true)
      else
        self.data.bCopyed = false
        self:EnableAllButtons(false)
      end
    end
  elseif type == MAP_EDIT_HANDLE_TYPE_PASTE then
  elseif type == MAP_EDIT_HANDLE_TYPE_MOVE then
    if isSuccess and param.isMove then
      ShowGameTips(GetS(25047))
    end
    self:HideTip()
  elseif type == MAP_EDIT_HANDLE_TYPE_REPLACE then
    if isSuccess and param then
      local curBlockName = param.curBlockName
      local replaceBlockName = param.replaceBlockName
      ShowGameTips(GetS(25048, curBlockName, replaceBlockName))
    end
  else
    if type == MAP_EDIT_HANDLE_TYPE_STACK then
      self:RefreshTip(GenerateUBBStr(GetS(25044)))
    else
    end
  end
end

function ToolModeRegionSelectNode:OnButtonMainDown(index)
  if not self.data.bButtonEnable then
    return
  end
  if self.bLock then
    return
  end
  if self.data.modeIndex == self.MODE.PASTE and index ~= self.MODE.PASTE then
    GetInst("UGCToolInterface"):ClearAreaModePasteState()
  end
  self.data.modeIndex = index
  self:CloseAllMainBtnHighlight()
  if index == self.MODE.FILL or index == self.MODE.SWAP then
  else
    self:SetMainBtnHighlight(index)
  end
  self:ShowMoveOperationUI(false)
  if index == self.MODE.FILL then
    local function callback(blockId, replaceIds, isOnlyFillAtmosphere)
      if blockId and 0 < blockId then
        GetInst("UGCToolInterface"):MapEditorSetExtraParam("handleType", MAP_EDIT_HANDLE_TYPE_FILL)
        
        GetInst("UGCToolInterface"):MapEditorSetExtraParam("fillerId", blockId)
        GetInst("UGCToolInterface"):MapEditorSetExtraParam("isOnlyFillAtmosphere", isOnlyFillAtmosphere)
        GetInst("UGCToolInterface"):MapEditorSetHandleType(MAP_EDIT_HANDLE_TYPE_FILL, true, self.SuccessCallback, self)
      end
    end
    
    local param = {}
    param.useLibrary = 1
    param.callback = callback
    param.isReplaceBlock = false
    param.isTick = true
    GetInst("UIManager"):Open("MapEditBlockLib", param)
  elseif index == self.MODE.DELETE then
    GetInst("UGCToolInterface"):MapEditorSetHandleType(MAP_EDIT_HANDLE_TYPE_CLEAR, true, self.SuccessCallback, self)
  elseif index == self.MODE.COPY then
    GetInst("UGCToolInterface"):MapEditorSetHandleType(MAP_EDIT_HANDLE_TYPE_COPY, true, self.SuccessCallback, self)
  elseif index == self.MODE.PASTE then
    GetInst("UGCToolInterface"):MapEditorSetHandleType(MAP_EDIT_HANDLE_TYPE_PASTE, false, self.SuccessCallback, self)
  elseif index == self.MODE.MOVE then
    self:ShowMoveOperationUI(true)
    GetInst("UGCToolInterface"):MapEditorSetExtraParam("rotateAngle", 0)
    GetInst("UGCToolInterface"):MapEditorSetExtraParam("offsetX", 0)
    GetInst("UGCToolInterface"):MapEditorSetExtraParam("offsetY", 0)
    GetInst("UGCToolInterface"):MapEditorSetExtraParam("offsetZ", 0)
    self:UpdateSlider(self.widgets.mainBoard3, "x_slider", (self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN) / 2)
    self:UpdateSlider(self.widgets.mainBoard3, "y_slider", (self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN) / 2)
    self:UpdateSlider(self.widgets.mainBoard3, "z_slider", (self.MOVE_PARAM.MAX - self.MOVE_PARAM.MIN) / 2)
    GetInst("UGCToolInterface"):MapEditorIntoMove()
    self:RefreshTip(GetS(25042))
  elseif index == self.MODE.SWAP then
    local function callback(blockId, replaceIds)
      if blockId and 0 < blockId and replaceIds and 0 < #replaceIds then
        for i = 1, #replaceIds do
          GetInst("UGCToolInterface"):MapEditorSetExtraParam("handleType", MAP_EDIT_HANDLE_TYPE_REPLACE)
          
          GetInst("UGCToolInterface"):MapEditorSetExtraParam("fillerId", blockId)
          GetInst("UGCToolInterface"):MapEditorSetExtraParam("replaceId", replaceIds[i])
          local param = {
            curBlockName = BlockDefCsv:get(replaceIds[i]).Name,
            replaceBlockName = BlockDefCsv:get(blockId).Name
          }
          GetInst("UGCToolInterface"):MapEditorSetHandleType(MAP_EDIT_HANDLE_TYPE_REPLACE, true, self.SuccessCallback, self, param)
        end
      end
    end
    
    local param = {}
    param.useLibrary = 1
    param.callback = callback
    param.isReplaceBlock = true
    GetInst("UIManager"):Open("MapEditBlockLib", param)
  else
    if index == self.MODE.PILE then
      GetInst("UGCToolInterface"):SetMapEditorHandleType(MAP_EDIT_HANDLE_TYPE_STACK)
      GetInst("UGCToolInterface"):TryRefreshEditParam()
    else
    end
  end
end

function ToolModeRegionSelectNode:OnButtonCancelArea()
  local isSuceess = MapEditBrushMgr:CancelSelectArea()
  if isSuceess then
    ShowGameTips(GetS(25049))
    self.widgets.mainBoard2:setVisible(false)
    self:EnableAllButtons(false)
    self:UpdateAreaInfo(0, 0, 0)
    self.data.bHasBeginPoint = false
    self:CloseAllMainBtnHighlight()
  end
end

function ToolModeRegionSelectNode:OnButtonCancelEndpoint()
  MapEditBrushMgr:CancelSelectEndPos()
  self:EnableAllButtons(false)
  self.widgets.btnCancelEndpoint:setVisible(false)
  self.data.bHasEndPoint = false
end

function ToolModeRegionSelectNode:RefreshTip(tip)
  if self.widgets.main_tip then
    self.widgets.main_tip:setVisible(true)
    local title = self.widgets.main_tip:getChild("title")
    if title then
      title:setText(GenerateUBBStr(tip))
    end
  end
end

function ToolModeRegionSelectNode:HideTip()
  if self.widgets.main_tip then
    self.widgets.main_tip:setVisible(false)
  end
end

function ToolModeRegionSelectNode:CloseAllMainBtnHighlight()
  for _, btn in ipairs(self.widgets.mainBtns) do
    local select = btn:getChild("select")
    if select then
      select:setVisible(false)
    end
  end
end

function ToolModeRegionSelectNode:SetMainBtnHighlight(index)
  if self.widgets.mainBtns[index] then
    local select = self.widgets.mainBtns[index]:getChild("select")
    if select then
      select:setVisible(true)
    end
  end
end

function ToolModeRegionSelectNode:EnableAllButtons(enabled)
  self.data.bButtonEnable = enabled
  for _, btn in ipairs(self.widgets.mainBtns) do
    btn:setTouchable(enabled)
    btn:setAlpha(enabled and 1 or 0.5)
  end
  self:RefreshPasteButton()
end

function ToolModeRegionSelectNode:RefreshPasteButton()
  local btn = self.widgets.mainBtns[self.MODE.PASTE]
  if btn then
    btn:setTouchable(self.data.bCopyed)
    btn:setAlpha(self.data.bCopyed and 1 or 0.5)
  end
end

function ToolModeRegionSelectNode:UpdateAreaInfo(length, width, height)
  if self.widgets.mainBoard1Value1 then
    self.widgets.mainBoard1Value1:setText(length)
  end
  if self.widgets.mainBoard1Value2 then
    self.widgets.mainBoard1Value2:setText(width)
  end
  if self.widgets.mainBoard1Value3 then
    self.widgets.mainBoard1Value3:setText(height)
  end
end

function ToolModeRegionSelectNode:OnMapEditMessage()
  if self.data.modeIndex == self.MODE.PASTE then
    self.widgets.mainBoard2:setVisible(false)
  else
    self.data.bCopyed = false
    if MapEditBrushMgr:GetIsSelectArea() then
      self:EnableAllButtons(true)
      self:HideTip()
    else
      self:EnableAllButtons(false)
    end
  end
  local beginPoint = MapEditBrushMgr:GetBeginPos()
  if 0 == beginPoint.x and 0 == beginPoint.y and 0 == beginPoint.z then
    self.data.bHasBeginPoint = false
  else
    self.data.bHasBeginPoint = true
    self.widgets.mainBoard2:setVisible(true)
    self.widgets.btnCancelArea:setVisible(true)
  end
  local endPoint = MapEditBrushMgr:GetEndPos()
  if 0 == endPoint.x and 0 == endPoint.y and 0 == endPoint.z then
    self.data.bHasEndPoint = false
    self.widgets.btnCancelEndpoint:setVisible(false)
  else
    self.data.bHasEndPoint = true
    self.widgets.mainBoard2:setVisible(true)
    self.widgets.btnCancelArea:setVisible(true)
    self.widgets.btnCancelEndpoint:setVisible(true)
  end
end

function ToolModeRegionSelectNode:OnMapEditParam(editParam)
  if editParam and editParam.editMode == MAP_EDIT_MODE_AREA and (self.lastLenght ~= editParam.extraParam.length or self.lastWidth ~= editParam.extraParam.width or self.lastHeight ~= editParam.extraParam.height) then
    self.lastLenght = editParam.extraParam.length
    self.lastWidth = editParam.extraParam.width
    self.lastHeight = editParam.extraParam.height
    self:UpdateAreaInfo(editParam.extraParam.length, editParam.extraParam.width, editParam.extraParam.height)
  end
  self.editParam = editParam
end

function ToolModeRegionSelectNode:ShowMoveOperationUI(bShow)
  if self.widgets.boardController then
    self.widgets.boardController:setSelectedIndex(bShow and 1 or 0)
  end
end

function ToolModeRegionSelectNode:OnButtonMoveSure()
  GetInst("UGCToolInterface"):MapEditorSetMove(self.SuccessCallback, self, {isMove = true}, self.data.offsetX or 0, self.data.offsetY or 0, self.data.offsetZ or 0, self.data.rotateAngle or 0)
  self:ShowMoveOperationUI(false)
  self.data.modeIndex = 0
  self.data.offsetX = 0
  self.data.offsetY = 0
  self.data.offsetZ = 0
  self.data.rotateAngle = 0
  self:CloseAllMainBtnHighlight()
end

function ToolModeRegionSelectNode:OnButtonMoveCancel()
  GetInst("UGCToolInterface"):MapEditorSetExtraParam("rotateAngle", 0)
  GetInst("UGCToolInterface"):MapEditorSetExtraParam("offsetX", 0)
  GetInst("UGCToolInterface"):MapEditorSetExtraParam("offsetY", 0)
  GetInst("UGCToolInterface"):MapEditorSetExtraParam("offsetZ", 0)
  GetInst("UGCToolInterface"):ResetHandleType()
  GetInst("UGCToolInterface"):TryRefreshEditParam()
  MapEditBrushMgr:ClearPreview()
  self:ShowMoveOperationUI(false)
  self.data.modeIndex = 0
  self:CloseAllMainBtnHighlight()
end

function ToolModeRegionSelectNode:OnButtonRotate()
  local param = GetInst("UGCToolInterface"):MapEditorGetExtraParams()
  if param.rotateAngle + 90 > 270 then
    param.rotateAngle = 0
  else
    param.rotateAngle = param.rotateAngle + 90
  end
  self.data.rotateAngle = param.rotateAngle
  GetInst("UGCToolInterface"):MapEditorSetExtraParam("rotateAngle", self.data.rotateAngle)
  GetInst("UGCToolInterface"):TryRefreshEditParam()
end

function ToolModeRegionSelectNode:MoveParamChanged(type, value, bAdd)
  local editParam = GetInst("UGCToolInterface"):MapEditorGetExtraParams()
  local returnValue = 0
  if type == self.MOVE_TYPE.X then
    returnValue = self:ChangeValue(editParam.offsetX, "offsetX", value, bAdd)
    self.data.offsetX = returnValue
  elseif type == self.MOVE_TYPE.Y then
    returnValue = self:ChangeValue(editParam.offsetY, "offsetY", value, bAdd)
    self.data.offsetY = returnValue
  elseif type == self.MOVE_TYPE.Z then
    returnValue = self:ChangeValue(editParam.offsetZ, "offsetZ", value, bAdd)
    self.data.offsetZ = returnValue
  end
  return returnValue
end

function ToolModeRegionSelectNode:ChangeValue(targetValue, targetKey, value, bAdd)
  if targetValue then
    if value then
      targetValue = value
    else
      local cha = 0
      if true == bAdd then
        if targetValue < self.MOVE_PARAM.MAX then
          cha = 1
        end
      elseif false == bAdd and targetValue > self.MOVE_PARAM.MIN then
        cha = -1
      end
      targetValue = targetValue + cha
    end
  end
  GetInst("UGCToolInterface"):MapEditorSetExtraParam(targetKey, targetValue)
  GetInst("UGCToolInterface"):TryRefreshEditParam()
  return targetValue
end

function ToolModeRegionSelectNode:SetInputValueBySlider(slider, value)
  if slider then
    local parentUI = slider:getParent()
    if parentUI then
      local input = parentUI:getChild("input")
      if input then
        input:setText(tostring(value))
      end
    end
  end
end

function ToolModeRegionSelectNode:SetSliderByInputValue(input, value)
  if input then
    local parentUI = input:getParent()
    if parentUI then
      local slider = parentUI:getChild("slider")
      if slider then
        slider:setValue(value)
      end
    end
  end
end

function ToolModeRegionSelectNode:OnRevoke()
end

function ToolModeRegionSelectNode:OnRecovery()
end

function ToolModeRegionSelectNode:Lock()
  self.bLock = true
end

function ToolModeRegionSelectNode:UnLock()
  self.bLock = false
end

function ToolModeRegionSelectNode:ESC_KeyDown()
  if self.data.bHasEndPoint then
    self:OnButtonCancelEndpoint()
    return true
  elseif self.data.bHasBeginPoint then
    self:OnButtonCancelArea()
    return true
  end
  return false
end

function ToolModeRegionSelectNode:ResetHandleType()
  if index ~= self.MODE.PASTE then
    self:CloseAllMainBtnHighlight()
  end
end
