local SceneEditorMainFrameToolNode = ClassEx("SceneEditorMainFrameToolNode")

function SceneEditorMainFrameToolNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
  self.backBtnNeedCall = nil
end

function SceneEditorMainFrameToolNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
  self.backBtnNeedCall = nil
end

function SceneEditorMainFrameToolNode:InitData()
  self.click_modelList_keys = {}
  self.isSpread = false
  self.modelListData = {
    [1] = {
      name = GetS(300206),
      iconN = "ui://ugc_sceneeditor/icon_build_model_off",
      iconC = "ui://ugc_sceneeditor/icon_build_model_on"
    },
    [2] = {
      name = GetS(589),
      iconN = "ui://ugc_sceneeditor/icon_high_model_off",
      iconC = "ui://ugc_sceneeditor/icon_high_model_on"
    },
    [3] = {
      name = GetS(14517),
      iconN = "ui://ugc_sceneeditor/icon_choose_model_off",
      iconC = "ui://ugc_sceneeditor/icon_choose_model_on"
    }
  }
  self.selectedColor = {
    r = 111,
    g = 75,
    b = 53
  }
  self.normalColor = {
    r = 255,
    g = 255,
    b = 255
  }
  self.selectedIdx = nil
  self.isShowBackFrame = false
end

function SceneEditorMainFrameToolNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.toolBtn = self.root:getChild("btn_editorTool")
    self.widgets.rightFrame = self.root:getChild("rightFrame")
    if self.widgets.rightFrame then
      self.widgets.vscodeBtn = self.widgets.rightFrame:getChild("btn_vscode")
      self.widgets.reslibBtn = self.widgets.rightFrame:getChild("btn_reslib")
      self.widgets.uiBtn = self.widgets.rightFrame:getChild("btn_ui")
      self.widgets.playwayBtn = self.widgets.rightFrame:getChild("btn_playway")
    end
    self.widgets.underFrame = self.root:getChild("underFrame")
    if self.widgets.underFrame then
      self.widgets.modelList = self.widgets.underFrame:getChild("list_model")
    end
    self.widgets.setBtn = self.root:getChild("btn_set")
    self.widgets.helpBtn = self.root:getChild("btn_help")
    self.widgets.backFrame = self.root:getChild("backFrame")
    if self.widgets.backFrame then
      self.widgets.backBtn = self.widgets.backFrame:getChild("btn_back")
      self.widgets.helpBtn2 = self.widgets.backFrame:getChild("btn_help")
    end
  end
  self:RegisterEvents()
  self:RefreshModelList()
  self:ShowToolFrame(false)
end

function SceneEditorMainFrameToolNode:OnRemove()
  self:UnRegisterEvents()
  self:UnRegisterDelayedSchedulerEvent()
  self.inited = false
  self.widgets = {}
  self.isSpread = false
  self.isShowBackFrame = false
end

function SceneEditorMainFrameToolNode:RegisterEvents()
  if self.widgets.toolBtn then
    self.click_toolBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.toolBtn, UIEventType_Click, function(obj, context)
      self:OnToolBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.vscodeBtn then
    self.click_vscodeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.vscodeBtn, UIEventType_Click, function(obj, context)
      self:OnVSCodeBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.reslibBtn then
    self.click_reslibBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.reslibBtn, UIEventType_Click, function(obj, context)
      self:OnReslibBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.uiBtn then
    self.click_uiBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.uiBtn, UIEventType_Click, function(obj, context)
      self:OnUIEditorBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.playwayBtn then
    self.click_playwayBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.playwayBtn, UIEventType_Click, function(obj, context)
      self:OnPlaywayBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.setBtn then
    self.click_setBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.setBtn, UIEventType_Click, function(obj, context)
      self:OnSetBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.helpBtn then
    self.click_helpBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.helpBtn, UIEventType_Click, function(obj, context)
      self:OnHelpBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.backBtn then
    self.click_backBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.backBtn, UIEventType_Click, function(obj, context)
      self:OnBackBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.helpBtn2 then
    self.click_helpBtn2_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.helpBtn2, UIEventType_Click, function(obj, context)
      self:OnHelpBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.modelList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.modelList, "GList.itemRenderer", function(comp, idx, obj)
      if self.ListItemRenderer then
        self:ListItemRenderer(comp, idx, obj)
      end
    end)
    self.click_modelList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.modelList, UIEventType_ClickItem, function(obj, context)
      if self.ModelListClickItem then
        self:ModelListClickItem(obj, context)
      end
    end)
  end
end

function SceneEditorMainFrameToolNode:UnRegisterEvents()
  if self.widgets.modelList and self.click_modelList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.modelList, self.click_modelList_key)
    self.click_modelList_key = nil
  end
  if self.widgets.toolBtn and self.click_toolBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.toolBtn, self.click_toolBtn_key)
    self.click_toolBtn_key = nil
  end
  if self.widgets.vscodeBtn and self.click_vscodeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.vscodeBtn, self.click_vscodeBtn_key)
    self.click_vscodeBtn_key = nil
  end
  if self.widgets.reslibBtn and self.click_reslibBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.reslibBtn, self.click_reslibBtn_key)
    self.click_reslibBtn_key = nil
  end
  if self.widgets.uiBtn and self.click_uiBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.uiBtn, self.click_uiBtn_key)
    self.click_uiBtn_key = nil
  end
  if self.widgets.playwayBtn and self.click_playwayBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.playwayBtn, self.click_playwayBtn_key)
    self.click_playwayBtn_key = nil
  end
  if self.widgets.setBtn and self.click_setBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.setBtn, self.click_setBtn_key)
    self.click_setBtn_key = nil
  end
  if self.widgets.helpBtn and self.click_helpBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.helpBtn, self.click_helpBtn_key)
    self.click_helpBtn_key = nil
  end
  if self.widgets.backBtn and self.click_backBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.backBtn, self.click_backBtn_key)
    self.click_backBtn_key = nil
  end
  if self.widgets.helpBtn2 and self.click_helpBtn2_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.helpBtn2, self.click_helpBtn2_key)
    self.click_helpBtn2_key = nil
  end
  for k, v in pairs(self.click_modelList_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_modelList_keys = {}
end

function SceneEditorMainFrameToolNode:RefreshModelList()
  if self.widgets.modelList then
    if self.selectedIdx then
      self.widgets.modelList:setSelectedIndex(self.selectedIdx - 1)
    else
      self.widgets.modelList:setSelectedIndex(0)
      self.selectedIdx = 1
    end
    self.widgets.modelList:setNumItems(#self.modelListData)
  end
end

function SceneEditorMainFrameToolNode:SetListTouchable(bEnable)
  if self.widgets.modelList then
    local srollpane = self.widgets.modelList:getScrollPane()
    if srollpane and srollpane.setTouchable then
      srollpane:setTouchable(bEnable)
      srollpane:setMouseWheelEnabled(bEnable)
    end
  end
end

function SceneEditorMainFrameToolNode:ListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local data = self.modelListData[index]
  if not data then
    return
  end
  local item = tolua.cast(obj, "miniui.GComponent")
  if self.selectedIdx and index == self.selectedIdx then
    self:SetModelItemSelected(true, item, data)
  else
    self:SetModelItemSelected(false, item, data)
  end
end

function SceneEditorMainFrameToolNode:SetModelItemSelected(isSelected, item, data)
  if item and data then
    local icon = item:getChild("icon")
    local name = item:getChild("lbl_name")
    if icon and name then
      name:setText(data.name)
      if isSelected then
        icon:setURL(data.iconC)
        name:setColor(self.selectedColor)
      else
        icon:setURL(data.iconN)
        name:setColor(self.normalColor)
      end
    end
  end
end

function SceneEditorMainFrameToolNode:ModelListClickItem(obj, context)
  if self.widgets.modelList then
    local newGameType = self.widgets.modelList:getSelectedIndex() + 1
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, {gameType = newGameType, isKeyDown = true})
  end
end

function SceneEditorMainFrameToolNode:ChangeGameType()
  self.selectedIdx = GetInst("SceneEditorUIDataCenter"):GetGameType()
  self:ChangeModel(self.selectedIdx)
  self:RefreshModelList()
end

function SceneEditorMainFrameToolNode:OnToolBtnClick()
  if self.isSpread then
    self:PickupTool()
  else
    self:SpreadTool()
  end
  if GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
    GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_recover, true)
    
    local function callBackFunc()
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
    end
    
    self:RegisterDelayedSchedulerEvent(callBackFunc)
  end
end

function SceneEditorMainFrameToolNode:SpreadTool()
  if self.root then
    local msg_controler = self.root:getController("c1")
    if msg_controler then
      msg_controler:setSelectedIndex(1)
    end
    if self.widgets.rightFrame then
      self.widgets.rightFrame:setVisible(true)
    end
    if self.widgets.underFrame then
      self.widgets.underFrame:setVisible(true)
    end
    if self.widgets.helpBtn then
      local nameHelp = self.widgets.helpBtn:getChild("lbl_name")
      if nameHelp then
        nameHelp:setVisible(true)
      end
    end
    if self.widgets.setBtn then
      local nameSet = self.widgets.setBtn:getChild("lbl_name")
      if nameSet then
        nameSet:setVisible(true)
      end
    end
    if self.widgets.toolBtn then
      local icon = self.widgets.toolBtn:getChild("icon")
      icon:setURL("ui://ugc_sceneeditor/icon_tool_on")
    end
    self.isSpread = true
  end
end

function SceneEditorMainFrameToolNode:PickupTool()
  if self.root then
    local msg_controler = self.root:getController("c1")
    if msg_controler then
      msg_controler:setSelectedIndex(0)
    end
    if self.widgets.toolBtn then
      local icon = self.widgets.toolBtn:getChild("icon")
      icon:setURL("ui://ugc_sceneeditor/icon_tool_off")
    end
    if self.widgets.helpBtn then
      local nameHelp = self.widgets.helpBtn:getChild("lbl_name")
      if nameHelp then
        nameHelp:setVisible(false)
      end
    end
    if self.widgets.setBtn then
      local nameSet = self.widgets.setBtn:getChild("lbl_name")
      if nameSet then
        nameSet:setVisible(false)
      end
    end
    
    local function callBackFunc()
      if self.widgets.rightFrame then
        self.widgets.rightFrame:setVisible(false)
      end
      if self.widgets.underFrame then
        self.widgets.underFrame:setVisible(false)
      end
    end
    
    self:RegisterDelayedSchedulerEvent(callBackFunc)
    self.isSpread = false
  end
end

function SceneEditorMainFrameToolNode:RegisterDelayedSchedulerEvent(callBackFunc)
  self:UnRegisterDelayedSchedulerEvent()
  self.pickSchedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    self:UnRegisterDelayedSchedulerEvent()
    if callBackFunc then
      callBackFunc()
    end
  end, 0.1, 0, 0, false)
end

function SceneEditorMainFrameToolNode:UnRegisterDelayedSchedulerEvent()
  if self.pickSchedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.pickSchedulerKey)
    self.pickSchedulerKey = nil
  end
end

function SceneEditorMainFrameToolNode:ChangeModel(index)
  if index == 1 then
  elseif index == 2 then
    local function callBackFunc()
      GetInst("UGCCommon"):SendTeachingCourseMsg(21002)
    end
    
    self:RegisterDelayedSchedulerEvent(callBackFunc)
    GetInst("SceneEditorUIDataCenter"):SetTabId(SceneEditorUIDef.MAIN_TAB.TYPE_RES)
  elseif index == 3 then
    GetInst("SceneEditorUIDataCenter"):SetTabId(SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT)
    GetInst("UGCCommon"):SendTeachingCourseMsg(21101)
  end
end

function SceneEditorMainFrameToolNode:ReportClickEvent(index)
  if index == 1 then
    GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "CreateBtn", "click")
  elseif index == 2 then
    GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "ConstructBtn", "click")
  elseif index == 3 then
    GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "SelectBtn", "click")
  end
end

function SceneEditorMainFrameToolNode:OnVSCodeBtnClick()
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_visual_code)
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "TriggerBtn", "click")
end

function SceneEditorMainFrameToolNode:OnReslibBtnClick()
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_resource_pool, {reportOpenEvent = true})
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "ResourceBtn", "click")
end

function SceneEditorMainFrameToolNode:OnUIEditorBtnClick()
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_ui_view)
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "InterfaceBtn", "click")
end

function SceneEditorMainFrameToolNode:OnPlaywayBtnClick()
  local needResetHight = false
  GetInst("SceneEditorUIDataCenter"):SetInPlayView(true)
  local gameMode = GetInst("SceneEditorUIDataCenter"):GetMode()
  if gameMode ~= UGCGAMETYPE_HIGH then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, {
      gameType = SceneEditorUIDef.GAME_TYPE.BUILD
    })
  else
    needResetHight = true
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type_ok)
  end
  self:ShowBackFrame()
  
  function self.backBtnNeedCall()
    GetInst("SceneEditorUIDataCenter"):SetInPlayView(false)
    if needResetHight then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type_ok)
    else
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_game_type, {
        gameType = SceneEditorUIDef.GAME_TYPE.CREATE
      })
    end
  end
  
  GetInst("UGCCommon"):SendTeachingCourseMsg(21201)
  GetInst("UGCCommon"):UGCStandReportEvent("5006", "ADV_TOOLS_MENU", "PlayMethodBtn", "click")
end

function SceneEditorMainFrameToolNode:OpenTeachingList()
  if not GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
    self:ShowTeachingMessage(false)
  else
    local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
    if teachingCtrl then
      if teachingCtrl:GetOnShowMessageType() ~= TeachingDef.message_type.page then
        teachingCtrl:CloseTeachingUI()
        self:ShowTeachingMessage(true)
      else
        teachingCtrl:HideMessageFrame()
      end
    end
  end
end

function SceneEditorMainFrameToolNode:ShowTeachingMessage(isShowTips)
  local frameParam = {}
  frameParam.strata = FS_MEDIUM
  frameParam.level = 13
  frameParam.disableOperateUI = true
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_teaching"
  })
  GetInst("MiniUIManager"):OpenUI("teachingmessage", "miniui/miniworld/ugc_teaching", "TeachingMessageAutoGen", frameParam)
  local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("TeachingMessage")
  if teachingCtrl then
    if self.isShowBackFrame then
      if self.widgets.helpBtn2 then
        local pos = self.widgets.helpBtn2:getPosition()
        local worldPos = self.widgets.backFrame:localToGlobal(pos)
        local size = self.widgets.helpBtn2:getSize()
        teachingCtrl:SetMessageFramePos(worldPos.x + size.width + 4, worldPos.y - 8)
        teachingCtrl:ShowMessagePage(isShowTips)
      end
    elseif self.widgets.helpBtn then
      local pos = self.widgets.helpBtn:getPosition()
      local worldPos = self.root:localToGlobal(pos)
      local size = self.widgets.helpBtn:getSize()
      teachingCtrl:SetMessageFramePos(worldPos.x + size.width + 4, worldPos.y - 8)
      teachingCtrl:ShowMessagePage(isShowTips)
    end
  end
end

function SceneEditorMainFrameToolNode:GetHelpBtnAndParent()
  if self.isShowBackFrame then
    return self.widgets.backFrame, self.widgets.helpBtn2
  else
    return self.root, self.widgets.helpBtn
  end
end

function SceneEditorMainFrameToolNode:OnHelpBtnClick()
  self:OpenTeachingList()
end

function SceneEditorMainFrameToolNode:OnSetBtnClick()
  local ruleId = GameBaseSettingUtils.RuleId.GameForDev3
  local val = game_setting[ruleId] and game_setting[ruleId].value
  if val then
    UGCBluePrintMgrIns:ConvertObj2Vbp("data/aigcobj", "")
  else
    GongNengFrameSetGNBtn_OnClick()
  end
end

function SceneEditorMainFrameToolNode:OnBackBtnClick()
  local function func()
    if GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_recover, true)
      
      local function callBackFunc()
        GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
      end
      
      self:RegisterDelayedSchedulerEvent(callBackFunc)
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.back_action_call)
    if GetInst("MiniUIManager"):IsShown("ColorBoardAutoGen") then
      GetInst("MiniUIManager"):HideUI("ColorBoardAutoGen")
    end
  end
  
  func()
end

function SceneEditorMainFrameToolNode:BackActionCall()
  if self.isShowBackFrame then
    if self.backBtnNeedCall then
      self.backBtnNeedCall()
      self.backBtnNeedCall = nil
    end
    self:ShowToolFrame()
    return true
  end
end

function SceneEditorMainFrameToolNode:ShowBackFrame()
  self:HideToolFrame()
  self.isShowBackFrame = true
  if GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
    GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_recover, true)
    
    local function callBackFunc()
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
    end
    
    self:RegisterDelayedSchedulerEvent(callBackFunc)
  end
  if self.widgets.backFrame then
    self.widgets.backFrame:setVisible(true)
    if self.widgets.helpBtn2 and self.widgets.backBtn then
      self.widgets.helpBtn2:setPosition(self.widgets.backBtn:getPosition().x + self.widgets.backBtn:getSize().width + 32, self.widgets.helpBtn2:getPosition().y)
    end
  end
end

function SceneEditorMainFrameToolNode:HideBackFrame()
  if self.widgets.backFrame then
    self.widgets.backFrame:setVisible(false)
  end
end

function SceneEditorMainFrameToolNode:ShowToolFrame(isSpread)
  self:HideBackFrame()
  self.isShowBackFrame = false
  if self.widgets.toolBtn then
    self.widgets.toolBtn:setVisible(true)
  end
  if isSpread == nil then
    isSpread = self.isSpread
  end
  if isSpread ~= self.isSpread and GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
    GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_recover, true)
    
    local function callBackFunc()
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
    end
    
    self:RegisterDelayedSchedulerEvent(callBackFunc)
  end
  if isSpread then
    self:SpreadTool()
  else
    self:PickupTool()
  end
  if self.widgets.helpBtn then
    self.widgets.helpBtn:setVisible(true)
  end
  if self.widgets.setBtn then
    self.widgets.setBtn:setVisible(true)
  end
end

function SceneEditorMainFrameToolNode:HideToolFrame()
  if self.widgets.toolBtn then
    self.widgets.toolBtn:setVisible(false)
  end
  if self.widgets.rightFrame then
    self.widgets.rightFrame:setVisible(false)
  end
  if self.widgets.underFrame then
    self.widgets.underFrame:setVisible(false)
  end
  if self.widgets.helpBtn then
    self.widgets.helpBtn:setVisible(false)
  end
  if self.widgets.setBtn then
    self.widgets.setBtn:setVisible(false)
  end
end
