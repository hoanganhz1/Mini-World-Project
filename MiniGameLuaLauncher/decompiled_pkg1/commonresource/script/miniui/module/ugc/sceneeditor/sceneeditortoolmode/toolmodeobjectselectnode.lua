local ToolModeObjectSelectNode = ClassEx("ToolModeObjectSelectNode")

function ToolModeObjectSelectNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
end

function ToolModeObjectSelectNode:Refresh()
end

function ToolModeObjectSelectNode:InitUI()
  self.widgets = {}
  self.MODE = {
    NONE = 0,
    REGION = 1,
    POSITION = 2,
    CREATURE = 3,
    DISPLAYBOARD = 4
  }
  self.data = {}
  self.data.modeIndex = self.MODE.NONE
  self.data.selecting = false
  self.key = {}
  self.m_CreatureSelect = false
  self.m_ShowObj = true
  self.TEXT_BOARDTITLE = {
    {
      GetS(14506),
      GetS(14507),
      GetS(14508)
    },
    {
      GetS(14509),
      GetS(14510),
      GetS(14511)
    },
    {
      GetS(14509),
      GetS(14510),
      GetS(14511)
    },
    {
      "",
      GetS(14507),
      GetS(14508)
    }
  }
  self.TEXT_TIPS = {
    {
      GenerateUBBStr(GetS(14512)),
      GenerateUBBStr(GetS(14513))
    },
    {
      GenerateUBBStr(GetS(14514))
    },
    {
      GenerateUBBStr(GetS(14516)),
      GenerateUBBStr(GetS(14515))
    },
    {
      GenerateUBBStr(GetS(14512)),
      GenerateUBBStr(GetS(14513))
    }
  }
  if self.root then
    self.widgets.mainBtns = {}
    self.widgets.mainBtns[self.MODE.REGION] = self.root:getChild("main_btn_region")
    self.widgets.mainBtns[self.MODE.POSITION] = self.root:getChild("main_btn_position")
    self.widgets.mainBtns[self.MODE.CREATURE] = self.root:getChild("main_btn_creature")
    self.widgets.mainBtns[self.MODE.DISPLAYBOARD] = self.root:getChild("main_btn_displayboard")
    self.key.mainBtns = {}
    for index, btn in ipairs(self.widgets.mainBtns) do
      self:removeEventListener(btn, self.key.mainBtns[index])
      self.key.mainBtns[index] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
        self:OnButtonMainDown(index)
        if index == self.MODE.REGION then
          GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_TOOL_SHORTCUTBAR", "AreaButton", "click")
        elseif index == self.MODE.POSITION then
          GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_TOOL_SHORTCUTBAR", "LocationButton", "click")
        elseif index == self.MODE.CREATURE then
          GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_TOOL_SHORTCUTBAR", "ActorButton", "click")
        elseif index == self.MODE.DISPLAYBOARD then
          GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_TOOL_SHORTCUTBAR", "DisplayBoardButton", "click")
        end
      end)
    end
    self.widgets.mainBoard1 = self.root:getChild("main_board1")
    self.widgets.mainBoard2 = self.root:getChild("main_board2")
    if self.widgets.mainBoard2 then
      self.widgets.mainBoard2Controller = self.widgets.mainBoard2:getController("controller1")
      self.widgets.mainBoardBtnSelect = self.widgets.mainBoard2:getChild("button_select")
      self:removeEventListener(self.widgets.mainBoardBtnSelect, self.key.mainBoardBtnSelect)
      self.key.mainBoardBtnSelect = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainBoardBtnSelect, UIEventType_Click, function(obj, context)
        self:OnButtonMainBoardSelectDown()
      end)
      self.widgets.mainBoardBtnSelectKey = self.widgets.mainBoardBtnSelect:getChild("keyText")
      if self.widgets.mainBoardBtnSelectKey then
        self.widgets.mainBoardBtnSelectKey:setText("Q")
        if GetClientInfo():isMobile() then
          self.widgets.mainBoardBtnSelectKey:setVisible(false)
        end
      end
      self.widgets.mainBoardBtnNew = self.widgets.mainBoard2:getChild("button_new")
      self:removeEventListener(self.widgets.mainBoardBtnNew, self.key.mainBoardBtnNew)
      self.key.mainBoardBtnNew = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainBoardBtnNew, UIEventType_Click, function(obj, context)
        self:OnButtonMainBoardNewDown()
      end)
      self.widgets.mainBoardBtnNewKey = self.widgets.mainBoardBtnNew:getChild("keyText")
      if self.widgets.mainBoardBtnNewKey then
        self.widgets.mainBoardBtnNewKey:setText("E")
        if GetClientInfo():isMobile() then
          self.widgets.mainBoardBtnNewKey:setVisible(false)
        end
      end
      self.widgets.mainBoardBtnReset = self.widgets.mainBoard2:getChild("button_reset")
      self:removeEventListener(self.widgets.mainBoardBtnReset, self.key.mainBoardBtnReset)
      self.key.mainBoardBtnReset = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainBoardBtnReset, UIEventType_Click, function(obj, context)
        self:OnButtonMainBoardResetDown()
      end)
      self.widgets.mainBoardBtnResetey = self.widgets.mainBoardBtnReset:getChild("keyText")
      if self.widgets.mainBoardBtnResetey then
        self.widgets.mainBoardBtnResetey:setText("E")
        if GetClientInfo():isMobile() then
          self.widgets.mainBoardBtnResetey:setVisible(false)
        end
      end
    end
    self.widgets.mainBoard1.vTxts = {}
    self.widgets.mainBoard1.vTxts[1] = self.widgets.mainBoard1:getChild("value1")
    self.widgets.mainBoard1.vTxts[2] = self.widgets.mainBoard1:getChild("value2")
    self.widgets.mainBoard1.vTxts[3] = self.widgets.mainBoard1:getChild("value3")
    self.controller = {}
    self.controller.mainBoard1 = self.widgets.mainBoard1:getController("status")
    self.widgets.main_tip = self.root:getChild("main_tip")
    self.widgets.mainBtnLeft = self.root:getChild("main_btn_left")
    self:removeEventListener(self.widgets.mainBtnLeft, self.key.mainBtnLeft)
    self.key.mainBtnLeft = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainBtnLeft, UIEventType_Click, function(obj, context)
      self:OnButtonMainLeftDown()
      GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_TOOL_SHORTCUTBAR", "Show", "click")
    end)
    self.m_ShowObj = true
    TriggerObjLibMgr:setShowEffectState(true)
    LivingToolMgr:showAllPreviewLives(true)
    self:UpdateShowBtnState(self.m_ShowObj)
    self.widgets.mainBtnRight = self.root:getChild("main_btn_right")
    self:removeEventListener(self.widgets.mainBtnRight, self.key.mainBtnRight)
    self.key.mainBtnRight = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainBtnRight, UIEventType_Click, function(obj, context)
      self:OnButtonMainRightDown()
      GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_TOOL_SHORTCUTBAR", "ObjectButton", "click")
    end)
  end
  self:OnButtonMainDown(self.MODE.REGION, true)
  self:AddGameEvent()
end

function ToolModeObjectSelectNode:AddGameEvent()
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.root, GameEventType.ToolModeAreaPreviewPos, function(context)
    local eventData = GameEventQue:getCurEvent()
    local ToolType = eventData.body.toolmodePreviewPosInfo.nToolType
    local x = eventData.body.toolmodePreviewPosInfo.x
    local y = eventData.body.toolmodePreviewPosInfo.y
    local z = eventData.body.toolmodePreviewPosInfo.z
    if ToolType == 5 then
      ToolType = self.MODE.DISPLAYBOARD
      local width = x + 100
      local height = y + 100
      x = ""
      y = string.format("%.2f", width / 100)
      z = string.format("%.2f", height / 100)
    end
    self:UpdateBoardValue(x, y, z)
  end)
  self.eventKey = GetInst("MiniUIEventDispatcher"):addGameEventListener(self.root, GameEventType.ToolModeCommon, function(context)
    print("GameEventType.ToolModeCommon func", self.eventKey)
    local eventData = GameEventQue:getCurEvent()
    local ToolType = eventData.body.toolmodeCommonInfo.nToolType
    local nHandleType = eventData.body.toolmodeCommonInfo.nHandleType
    local nRet = eventData.body.toolmodeCommonInfo.nRet
    local nameIndex = eventData.body.toolmodeCommonInfo.nameIndex
    local nState = eventData.body.toolmodeCommonInfo.nState
    local name = eventData.body.toolmodeCommonInfo.name
    print("ToolModeObjectSelectNode:OnEvent ToolType = ", ToolType, ", nHandleType = ", nHandleType)
    if nRet == 1 and nHandleType == 1 then
      local bCreate = false
      if ToolType == self.MODE.REGION then
        if nState == 0 then
          ShowGameTipsWithoutFilter(GetS(14519, nameIndex), 3)
          bCreate = true
          standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_regiontool")
          self:SetMainBoard2Visible(false)
          self:UpdateTipText(self.TEXT_TIPS[self.data.modeIndex][1])
          self:StandReportEvent("MAIN_EDITING_OBJECT_BASE", "NewComplete", "view", {standby1 = ToolType})
        else
          self:SetMainBoard2Visible(true)
          self:UpdateTipText(self.TEXT_TIPS[self.data.modeIndex][2])
        end
      elseif ToolType == self.MODE.POSITION then
        ShowGameTipsWithoutFilter(GetS(14520, nameIndex), 3)
        bCreate = true
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_locationtool")
        self:StandReportEvent("MAIN_EDITING_OBJECT_BASE", "NewComplete", "view", {standby1 = ToolType})
      elseif ToolType == self.MODE.CREATURE then
        if 0 < nState then
          ShowGameTipsWithoutFilter(GetS(14521, name), 3)
          bCreate = true
          standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_biologytool")
          self.m_CreatureSelect = false
          self:SelectActorModelStatus(false)
          self:StandReportEvent("MAIN_EDITING_OBJECT_BASE", "NewComplete", "view", {standby1 = ToolType})
          self:UpdateTipText(self.TEXT_TIPS[self.data.modeIndex][1])
        else
          self:SelectActorModelStatus(true)
          self:UpdateTipText(self.TEXT_TIPS[self.data.modeIndex][2])
        end
      elseif ToolType == 5 then
        if nState == 0 then
          ShowGameTipsWithoutFilter(GetS(14541, nameIndex), 3)
          bCreate = true
          self:SetMainBoard2Visible(false)
          self:UpdateTipText(self.TEXT_TIPS[self.data.modeIndex][1])
          self:StandReportEvent("MAIN_EDITING_OBJECT_BASE", "NewComplete", "view", {standby1 = ToolType})
        else
          self:SetMainBoard2Visible(true)
          self:UpdateTipText(self.TEXT_TIPS[self.data.modeIndex][2])
        end
      end
      if bCreate then
        if self.bLock then
          SceneEditorUIInterface:HideNode()
          local objLibParam = self.data.objLibParam or {}
          if self.data.modeIndex == self.MODE.CREATURE then
            LivingToolMgr:cancelSelect()
          end
          objLibParam.NewToolModeOperate = true
          GetInst("UIManager"):Open("ToolObjLib", objLibParam)
          self.data.objLibParam = nil
        elseif GetInst("MiniClubInterface"):IsMiniClub() then
          if self.data.modeIndex == self.MODE.CREATURE then
            LivingToolMgr:cancelSelect()
          end
          GetInst("UIManager"):Open("ToolObjLib")
        end
      end
    elseif nRet == 1 and nHandleType == 2 then
      if ToolType == 1 and nState == 2 then
        local tips = GetS(14531, name)
        ShowGameTipsWithoutFilter(tips, 3)
        self:StandReportEvent("MAIN_EDITING_OBJECT_BASE_MENU", "ResetComplete", "view", {standby1 = ToolType})
      end
      if ToolType == 5 and nState == 0 then
        local tips = GetS(14531, name)
        ShowGameTipsWithoutFilter(tips, 3)
        self:StandReportEvent("MAIN_EDITING_OBJECT_BASE_MENU", "ResetComplete", "view", {standby1 = ToolType})
      end
    elseif nHandleType == 5 and ToolType == 5 then
      local tips
      if nRet == 0 then
        tips = GetS(14545)
      elseif nRet == 1 then
        tips = GetS(14544)
      end
      if tips then
        ShowGameTipsWithoutFilter(tips, 3)
      end
    elseif nHandleType == 3 then
    end
  end)
  print("GameEventType.ToolModeCommon addGameEventListener", self.eventKey)
end

function ToolModeObjectSelectNode:Reset()
  if CurWorld then
    CurWorld:gotoToolMode(TOOL_MODE_NONE)
  end
  self:removeEventListener(self.widgets.mainBtnLeft, self.key.mainBtnLeft)
  self:removeEventListener(self.widgets.mainBtnRight, self.key.mainBtnRight)
  for index, btn in ipairs(self.widgets.mainBtns) do
    self:removeEventListener(btn, self.key.mainBtns[index])
  end
  GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.root, GameEventType.ToolModeAreaPreviewPos)
  if self.eventKey then
    print("GameEventType.ToolModeCommon removeGameEventListener", self.eventKey)
    GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.root, self.eventKey)
  end
  if IsUIFrameShown("ToolObjLib") then
    GetInst("UIManager"):GetCtrl("ToolObjLib"):CloseBtnClick()
  end
  TriggerObjLibMgr:setShowEffectState(self.m_ShowObj)
  LivingToolMgr:showAllPreviewLives(self.m_ShowObj)
  self:ResetMainBtns()
  local select = self.widgets.mainBoardBtnSelect:getChild("select")
  if select then
    select:setVisible(false)
  end
  select = self.widgets.mainBoardBtnNew:getChild("select")
  if select then
    select:setVisible(false)
  end
  if self.m_CreatureSelect then
    LivingToolMgr:cancelSelect()
  end
  self.m_CreatureSelect = false
  print("GameEventType.ToolModeCommon ToolModeObjectSelectNode")
end

function ToolModeObjectSelectNode:SetVisible(v)
  if self.root then
    self._visible = v
    self.root:setVisible(v)
    if v then
      GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_TOOL_SHORTCUTBAR", "-", "view")
    end
  end
end

function ToolModeObjectSelectNode:OnKeyDown(keyCode)
end

function ToolModeObjectSelectNode:OnKeyUp(keyCode)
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
  elseif InputKeyCode.SDLK_q == keyCode then
    if self.data.modeIndex == self.MODE.CREATURE then
      self:OnButtonMainBoardSelectDown()
      return
    end
  elseif InputKeyCode.SDLK_e == keyCode then
    if self.data.modeIndex == self.MODE.CREATURE then
      if self.m_CreatureSelect then
        self:OnButtonMainBoardResetDown()
      else
        self:OnButtonMainBoardNewDown()
      end
    else
      self:OnButtonMainBoardResetDown()
    end
  elseif InputKeyCode.SDLK_5 == keyCode then
    self:OnButtonMainLeftDown()
  elseif InputKeyCode.SDLK_b == keyCode then
    self:OnButtonMainRightDown()
  end
  if 0 < index then
    self:OnButtonMainDown(index)
  end
end

function ToolModeObjectSelectNode:removeEventListener(obj, key)
  if key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, key)
    key = nil
  end
end

function ToolModeObjectSelectNode:UpdateBoardTitle(index)
  if self.TEXT_BOARDTITLE[index] then
    local valueTexts = self.TEXT_BOARDTITLE[index]
    local title1 = self.widgets.mainBoard1:getChild("title1")
    if title1 and valueTexts[1] then
      title1:setText(valueTexts[1])
    end
    local title2 = self.widgets.mainBoard1:getChild("title2")
    if title2 and valueTexts[2] then
      title2:setText(valueTexts[2])
    end
    local title3 = self.widgets.mainBoard1:getChild("title3")
    if title3 and valueTexts[3] then
      title3:setText(valueTexts[3])
    end
  end
end

function ToolModeObjectSelectNode:UpdateBoardValue(v1, v2, v3)
  if v1 then
    self.widgets.mainBoard1.vTxts[1]:setText(tostring(v1))
  end
  if v2 then
    self.widgets.mainBoard1.vTxts[2]:setText(tostring(v2))
  end
  if v3 then
    self.widgets.mainBoard1.vTxts[3]:setText(tostring(v3))
  end
end

function ToolModeObjectSelectNode:UpdateTipText(text)
  if self.widgets.main_tip then
    self.widgets.main_tip:setVisible(true)
    local title = self.widgets.main_tip:getChild("title")
    if title then
      title:setText(GenerateUBBStr(text))
    end
  end
end

function ToolModeObjectSelectNode:UpdatBoardShortcutKey(index)
  if self.widgets.mainBoard2Controller then
    self.widgets.mainBoard2Controller:setSelectedIndex(index)
  end
end

function ToolModeObjectSelectNode:CloseAllMainBtnHighlight()
  for _, btn in ipairs(self.widgets.mainBtns) do
    local select = btn:getChild("select")
    if select then
      select:setVisible(false)
    end
  end
end

function ToolModeObjectSelectNode:SetMainBtnHighlight(index)
  if self.widgets.mainBtns[index] then
    local select = self.widgets.mainBtns[index]:getChild("select")
    if select then
      select:setVisible(true)
    end
  end
end

function ToolModeObjectSelectNode:OnButtonMainDown(index, bRefresh)
  if not bRefresh and (not index or index == self.data.modeIndex) then
    return
  end
  if self.bLock then
    return
  end
  if self.m_CreatureSelect then
    return
  end
  self:OnButtonMainBoardResetDown()
  self.data.modeIndex = index
  self:UpdateBoardTitle(index)
  if index == self.MODE.DISPLAYBOARD then
    self:UpdateBoardValue("", 0, 0)
  else
    self:UpdateBoardValue(0, 0, 0)
  end
  self:CloseAllMainBtnHighlight()
  self:SetMainBtnHighlight(index)
  if self.TEXT_TIPS[index] and self.TEXT_TIPS[index][1] then
    self:UpdateTipText(self.TEXT_TIPS[index][1])
  end
  local bBoard2Visible = false
  local shortCutKey = 1
  self.controller.mainBoard1:setSelectedIndex(0)
  if index == self.MODE.REGION then
    self:SelectArea()
  elseif index == self.MODE.POSITION then
    self:SelectPos()
  elseif index == self.MODE.CREATURE then
    self:SelectCreature()
    bBoard2Visible = true
    shortCutKey = 0
  elseif index == self.MODE.DISPLAYBOARD then
    self:SelectDisplayboard()
    self.controller.mainBoard1:setSelectedIndex(1)
  end
  self:UpdatBoardShortcutKey(shortCutKey)
  self:SetMainBoard2Visible(bBoard2Visible)
  if index ~= self.MODE.DISPLAYBOARD then
    GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
  end
  local toolObjLibCls = GetInst("UIManager"):GetCtrl("ToolObjLib")
  if getglobal("ToolObjLib"):IsShown() and toolObjLibCls ~= nil and toolObjLibCls.TopTabBtnClick ~= nil then
    toolObjLibCls:TopTabBtnClick(index)
  end
end

function ToolModeObjectSelectNode:UpdateShowBtnState(bOpen)
  if self.widgets.mainBtnLeft then
    local icon = self.widgets.mainBtnLeft:getChild("icon")
    if icon then
      if bOpen then
        icon:setURL("ui://ugc_sceneeditor/icon_model_xianshi")
      else
        icon:setURL("ui://ugc_sceneeditor/icon_model_yincang")
      end
    end
    local title = self.widgets.mainBtnLeft:getChild("title")
    if title then
      title:setText(bOpen and GetS(300127) or GetS(300126))
    end
  end
end

function ToolModeObjectSelectNode:OnButtonMainLeftDown()
  if self.m_CreatureSelect then
    return
  end
  if self.m_ShowObj then
    self.m_ShowObj = false
    TriggerObjLibMgr:setShowEffectState(false)
    LivingToolMgr:showAllPreviewLives(false)
    self:UpdateShowBtnState(self.m_ShowObj)
    ShowGameTipsWithoutFilter(GetS(14537), 3)
  else
    self.m_ShowObj = true
    TriggerObjLibMgr:setShowEffectState(true)
    LivingToolMgr:showAllPreviewLives(true)
    self:UpdateShowBtnState(self.m_ShowObj)
    ShowGameTipsWithoutFilter(GetS(14538), 3)
  end
end

function ToolModeObjectSelectNode:OnButtonMainRightDown()
  if self.m_CreatureSelect then
    return
  end
  self:OnButtonMainBoardResetDown()
  local param = {}
  param.useType = 1
  param.tapType = self.data.modeIndex or TOOL_MODE_AREA
  
  function param.callback(...)
    self:OnObjFrameCloseCallBack(...)
  end
  
  function param.tabChange(...)
    self:OnToolObjLibTab(...)
  end
  
  param.NewToolModeOperate = false
  GetInst("UIManager"):Open("ToolObjLib", param)
end

function ToolModeObjectSelectNode:OnToolObjLibTab(itypeid)
  if itypeid ~= self.MODE.DISPLAYBOARD then
    GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
  end
end

function ToolModeObjectSelectNode:OnObjFrameCloseCallBack(strOpType, itypeid, isCreate)
  if 0 == strOpType then
    return
  end
  if itypeid == self.MODE.CREATURE then
    if isCreate then
      self:OnActorCreateClick()
    else
      self:OnActorSelect()
    end
  elseif itypeid ~= self.MODE.DISPLAYBOARD then
    GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
  end
end

function ToolModeObjectSelectNode:SelectArea()
  CurWorld:gotoToolMode(TOOL_MODE_AREA)
end

function ToolModeObjectSelectNode:SelectPos()
  CurWorld:gotoToolMode(TOOL_MODE_POINT)
end

function ToolModeObjectSelectNode:SelectCreature()
  CurWorld:gotoToolMode(TOOL_MODE_ACTOR)
  LivingToolMgr:setSelectType(TOOL_SELECT_TYPE_WORLD)
  local select = self.widgets.mainBoardBtnSelect:getChild("select")
  if select then
    select:setVisible(true)
  end
  select = self.widgets.mainBoardBtnNew:getChild("select")
  if select then
    select:setVisible(false)
  end
end

function ToolModeObjectSelectNode:SelectDisplayboard()
  CurWorld:gotoToolMode(TOOL_MODE_DISPLAYBOARD)
end

function ToolModeObjectSelectNode:OnActorSelect()
  LivingToolMgr:setSelectType(TOOL_SELECT_TYPE_WORLD)
  self:StandReportEvent("MAIN_EDITING_OBJECT_BASE", "SelectActor", "click")
  self:UpdateTipText(self.TEXT_TIPS[self.data.modeIndex][2])
  local select = self.widgets.mainBoardBtnSelect:getChild("select")
  if select then
    select:setVisible(true)
  end
  select = self.widgets.mainBoardBtnNew:getChild("select")
  if select then
    select:setVisible(false)
  end
end

function ToolModeObjectSelectNode:OnActorCreateClick()
  LivingToolMgr:setSelectType(TOOL_SELECT_TYPE_MOD)
  
  local function callback(ID)
    LivingToolMgr:setSelectObjIDFromMod(ID)
    self:UpdateTipText(self.TEXT_TIPS[self.data.modeIndex][1])
  end
  
  local param = {}
  local useLibrary = 4
  param.useLibrary = useLibrary
  param.callback = callback
  param.sstype = {modpacketid = "", modlib = false}
  GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
  LivingToolMgr:cancelSelect()
  local select = self.widgets.mainBoardBtnNew:getChild("select")
  if select then
    select:setVisible(true)
  end
  select = self.widgets.mainBoardBtnSelect:getChild("select")
  if select then
    select:setVisible(false)
  end
  self:StandReportEvent("MAIN_EDITING_OBJECT_BASE", "NewActor", "click")
end

function ToolModeObjectSelectNode:GetCurToolState()
  local curToolMode = self.data.modeIndex
  local state = 0
  if curToolMode == 1 then
    state = TriggerObjLibMgr:getAreaState()
  elseif curToolMode == 2 then
  elseif curToolMode == 3 then
    state = LivingToolMgr:getSelectType()
    if state == 1 then
      state = 0
    else
      state = LivingToolMgr:getState()
    end
  elseif curToolMode == 4 then
    state = TriggerObjLibMgr:GetDisplayBoardMappingState()
  end
  return state
end

function ToolModeObjectSelectNode:StandReportEvent(cID, oID, event, eventTb)
  local sceneID = "5003"
  local owid = G_GetFromMapid()
  if eventTb then
    if not eventTb.cid and owid then
      eventTb.cid = tostring(owid)
    end
  else
    eventTb = {cid = 0}
    if owid then
      eventTb.cid = tostring(owid)
    end
  end
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function ToolModeObjectSelectNode:SetMainBoard2Visible(v)
  self.data.selecting = v
  if self.widgets.mainBoard2 then
    self.widgets.mainBoard2:setVisible(v)
  end
end

function ToolModeObjectSelectNode:SelectActorModelStatus(breset)
  self.m_CreatureSelect = breset
  if breset then
    self:UpdatBoardShortcutKey(1)
    self:DisableMainBtnBut(self.MODE.CREATURE)
  else
    self:UpdatBoardShortcutKey(0)
    self:ResetMainBtns()
  end
end

function ToolModeObjectSelectNode:OnButtonMainBoardSelectDown()
  self:OnActorSelect()
end

function ToolModeObjectSelectNode:OnButtonMainBoardNewDown()
  self:OnActorCreateClick()
end

function ToolModeObjectSelectNode:OnButtonMainBoardResetDown()
  if CurWorld and CurWorld:isGameMakerToolMode() == true then
    if self.data.modeIndex == self.MODE.REGION then
      if TriggerObjLibMgr:AreaRevert() then
      end
      self:SetMainBoard2Visible(false)
    elseif self.data.modeIndex == self.MODE.POSITION then
    elseif self.data.modeIndex == self.MODE.CREATURE then
      self:SelectActorModelStatus(false)
      if LivingToolMgr:cancelSelect() then
      end
    elseif self.data.modeIndex == self.MODE.DISPLAYBOARD then
      local revokeResult = TriggerObjLibMgr:RevokeDisplayBoard()
    end
    if self.data.modeIndex ~= self.MODE.NONE then
      self:UpdateTipText(self.TEXT_TIPS[self.data.modeIndex][1])
    end
  end
end

function ToolModeObjectSelectNode:IsShowObj()
  return self.m_ShowObj
end

function ToolModeObjectSelectNode:SetShowObj()
  if not self.m_ShowObj then
    ShowGameTipsWithoutFilter(GetS(14538), 3)
  end
  self.m_ShowObj = true
  TriggerObjLibMgr:setShowEffectState(true)
  LivingToolMgr:showAllPreviewLives(true)
  self:UpdateShowBtnState(self.m_ShowObj)
end

function ToolModeObjectSelectNode:Lock()
  self.bLock = true
end

function ToolModeObjectSelectNode:UnLock()
  self.bLock = false
end

function ToolModeObjectSelectNode:SetObjLibParam(objLibParam)
  self.data.objLibParam = objLibParam
end

function ToolModeObjectSelectNode:ESC_KeyDown()
  if GetInst("MiniUIManager"):IsShown("DisplayBoardMainAutoGen") then
    GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
    return true
  end
  self:OnButtonMainBoardResetDown()
  return false
end

function ToolModeObjectSelectNode:DisableMainBtnBut(mode)
  for index = 1, #self.widgets.mainBtns do
    if self.widgets.mainBtns[index] and mode ~= index then
      self.widgets.mainBtns[index]:setTouchable(false)
      self.widgets.mainBtns[index]:setAlpha(0.5)
    end
  end
  self.widgets.mainBtnLeft:setTouchable(false)
  self.widgets.mainBtnLeft:setAlpha(0.5)
  self.widgets.mainBtnRight:setTouchable(false)
  self.widgets.mainBtnRight:setAlpha(0.5)
end

function ToolModeObjectSelectNode:ResetMainBtns()
  for index = 1, #self.widgets.mainBtns do
    if self.widgets.mainBtns[index] then
      self.widgets.mainBtns[index]:setTouchable(true)
      self.widgets.mainBtns[index]:setAlpha(1)
    end
  end
  self.widgets.mainBtnLeft:setTouchable(true)
  self.widgets.mainBtnLeft:setAlpha(1)
  self.widgets.mainBtnRight:setTouchable(true)
  self.widgets.mainBtnRight:setAlpha(1)
end
