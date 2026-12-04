local UIEditorQuickBtns = ClassEx("UIEditorQuickBtns", ClassList.UIEditorBaseNode)

function UIEditorQuickBtns:Init(param)
  self:initData(param)
  self:initUI()
end

function UIEditorQuickBtns:initData(param)
  param = param or {}
  self.param = param
  self.parent = param.parent
  self.model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self.maxStateNum = 6
  self.creatorNode = nil
end

function UIEditorQuickBtns:initUI()
  local _view = UIPackage:createObject("UIEditor", "quickNodes")
  self.rootNode = _view
  self:registerMsg()
  self.parent:addChild(_view)
  self.rootNode:setName("QuickBtns")
  self.rootNode:makeFullScreen()
  self.rootNode:setPosition(0, 0)
  self.rootNode:addRelation(self.parent, Width_RelationType)
  self.rootNode:addRelation(self.parent, Height_RelationType)
  self.exitBtn = self.rootNode:getChild("n1")
  self.treeBtn = self.rootNode:getChild("n3")
  self.setBtn = self.rootNode:getChild("n2")
  self.newTriggerBtn = self.rootNode:getChild("n4")
  self.triggerBtn = self.rootNode:getChild("n5")
  self.saveTip = self.rootNode:getChild("n12")
  self.setStateBtn = self.rootNode:getChild("button_state_set")
  self.backBtn = self.rootNode:getChild("button_back_cmd")
  self.forwardBtn = self.rootNode:getChild("button_forward_cmd")
  self.bgSmallBtn = self.rootNode:getChild("button_small")
  self.bgBigBtn = self.rootNode:getChild("button_big")
  self.scaleTipNode = self.rootNode:getChild("n28")
  self.scaleText = self.scaleTipNode:getChild("n1")
  self.goToRun = self.rootNode:getChild("toRun")
  self.select_number = self.rootNode:getChild("select_number")
  self.select_number:setVisible(false)
  if not UGCModeMgr or not UGCModeMgr:IsUGCMode() then
    self.goToRun:setVisible(false)
  end
  self:AddEventListener(self.select_number, UIEventType_Click, function(context)
    GetInst("UIEditorInfo"):SetIsMultCheck(false)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_mult_check_state_change)
    GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "ExitMultipleChoice", "click", {standby1 = "2"})
  end)
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    self.triggerBtn:setTitle(GetS(13002))
  else
    local triggerBtnPos = self.triggerBtn:getPosition()
    local pos = self.newTriggerBtn:getPosition()
    self.triggerBtn:setPosition(pos.x, pos.y)
    self.newTriggerBtn:setVisible(false)
    self.triggerBtn:setTitle(GetS(16109))
    local offsetX = pos.x - triggerBtnPos.x
    self.setBtn:setX(self.setBtn:getX() + offsetX)
    self.setStateBtn:setX(self.setStateBtn:getX() + offsetX)
  end
  self:AddEventListener(self.backBtn, UIEventType_Click, function(context)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_revoke)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:AddEventListener(self.forwardBtn, UIEventType_Click, function(context)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_cancelrevoke)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:AddEventListener(self.setStateBtn, UIEventType_Click, function(context)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_status_op, true)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:RefreshStateName()
  self:AddEventListener(self.exitBtn, UIEventType_Click, function(...)
    g_developerUI:StandReportEvent("UIEDIT_MAININTERFACE", "SaveExit", "click")
    self:exitBtnClick()
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:AddEventListener(self.triggerBtn, UIEventType_Click, function(context)
    g_developerUI:StandReportEvent("UIEDIT_MAININTERFACE", "Trigger", "click")
    GetInst("UIEditorInfo"):SetIsMultCheck(false)
    self:OnButtonLogic()
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:AddEventListener(self.treeBtn, UIEventType_Click, function(context)
    g_developerUI:StandReportEvent("UIEDIT_MAININTERFACE", "ParentchildLevel", "click")
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_layers)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:AddEventListener(self.setBtn, UIEventType_Click, function(context)
    g_developerUI:StandReportEvent("UIEDIT_MAININTERFACE", "Setting", "click")
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_setting, false)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:AddEventListener(self.bgSmallBtn, UIEventType_Click, function(context)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_bg_small)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:AddEventListener(self.bgBigBtn, UIEventType_Click, function(context)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_bg_big)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:AddEventListener(self.newTriggerBtn, UIEventType_Click, function(context)
    g_developerUI:StandReportEvent("UIEDIT_MAININTERFACE", "Trigger", "click")
    GetInst("UIEditorInfo"):SetIsMultCheck(false)
    self:OnButtonTrigger()
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:AddEventListener(self.goToRun, UIEventType_Click, function(context)
    self:exitBtnClick(true)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
  end)
  self:RefreshButtonCmd({isCanRevoke = false, isCanCancelRevoke = false})
  local tipCount = 0
  
  local function callBack()
    GetInst("UIEditorModelManager"):AsyncSaveEditorProject()
    tipCount = tipCount + 1
    if 1 <= tipCount then
      tipCount = 0
      self.saveTip:setVisible(true)
      GetInst("MiniUIScheduler"):reg(self.saveTip, function()
        self.saveTip:setVisible(false)
      end, 3, 1, 0, false)
    end
  end
  
  GetInst("MiniUIScheduler"):reg(self.saveTip, callBack, 300, 100000000, 0, false)
  self.creatorNode = ClassList.ComponentCreatorNode.new({
    rootNode = self.rootNode:getChild("componentCreator")
  })
end

function UIEditorQuickBtns:exitBtnClick(clickQuickRun)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_exit_clicked, {ok = false, clickQuickRun = clickQuickRun})
end

function UIEditorQuickBtns:openAddNodes(componentType)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_add_node_clicked, {componentType = componentType})
end

function UIEditorQuickBtns:OnButtonLogic()
  local pageId = self.param.model.data.uiid
  local hideTrigger = false
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    hideTrigger = true
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_element_script, {pid = pageId, hideTrigger = hideTrigger})
end

function UIEditorQuickBtns:OnButtonTrigger()
  local pageId = self.param.model.data.uiid
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_element_script, {pid = pageId, leftTabBtnIndex = 2})
end

function UIEditorQuickBtns:RefreshSelectNumber()
  local uiEditorInfo = GetInst("UIEditorInfo")
  local multNode = uiEditorInfo:GetMultNode()
  if uiEditorInfo:GetIsMultCheck() then
    local list = multNode:GetSelectIds()
    local strText = GetS(305013, #list) .. " [color=#0084fa]" .. GetS(3777) .. "[/color]"
    self.select_number:setTitle(strText)
    self.select_number:setVisible(true)
  else
    self.select_number:setVisible(false)
  end
end

function UIEditorQuickBtns:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.toggle_main_ui_side_step2] = function(eventName, param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.change_editor_mode] = function(eventName, param)
      self.editorMode = param
      if UIEditorDef.UIEDITOR_STATUS.normal == self.editorMode then
        self.treeBtn:setVisible(true)
        self.triggerBtn:setVisible(true)
        self.setBtn:setVisible(true)
        self.exitBtn:setTitle(GetS(3934) .. GetS(12611))
        self.backBtn:setVisible(true)
        self.forwardBtn:setVisible(true)
        self.goToRun:setVisible(true)
        self.creatorNode:setVisible(true)
        if UGCModeMgr and UGCModeMgr:IsUGCMode() then
          self.newTriggerBtn:setVisible(true)
        end
      else
        self.treeBtn:setVisible(false)
        self.triggerBtn:setVisible(false)
        self.newTriggerBtn:setVisible(false)
        self.setBtn:setVisible(false)
        self.exitBtn:setTitle(GetS(12611))
        self.backBtn:setVisible(false)
        self.forwardBtn:setVisible(false)
        self.goToRun:setVisible(false)
        self.creatorNode:setVisible(false)
      end
      if UIEditorDef.UIEDITOR_STATUS.choose == self.editorMode or UIEditorDef.UIEDITOR_STATUS.stateChoose == self.editorMode then
        self.setStateBtn:setX(162)
      end
      if UIEditorDef.UIEDITOR_STATUS.choose == self.editorMode then
        self.treeBtn:setVisible(true)
      end
      if not UGCModeMgr or not UGCModeMgr:IsUGCMode() then
        self.goToRun:setVisible(false)
      end
      self:RefreshStateName()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_copy] = function(eventName, param)
      self:RefreshStateName()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_rename] = function(eventName, param)
      self:RefreshStateName()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_delete_complete] = function(eventName, param)
      self:RefreshStateName()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_set] = function(eventName, param)
      self:RefreshStateName(param.stateIndex)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_bg_scale] = function(eventName, param)
      self:showCurScale(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.change_revoke] = function(eventName, param)
      self:RefreshButtonCmd(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_logic_click] = function(eventName, param)
      self:OnButtonLogic()
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_mult_check_state_change] = function(eventName, param)
      self:RefreshSelectNumber()
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok] = function(eventName, param)
      self:RefreshSelectNumber()
    end
  }
  return switch
end

function UIEditorQuickBtns:showCurScale(curScale)
  self.scaleTipNode:setVisible(true)
  self.scaleText:setText(math.floor(curScale * 100) .. "%")
  if self.delayShow then
    GetInst("MiniUIScheduler"):unreg(self.delayShow)
  end
  self.delayShow = GetInst("MiniUIScheduler"):reg(self.rootNode, function()
    self.scaleTipNode:setVisible(false)
    self.delayShow = nil
  end, 1.5, 0, 0, false)
end

function UIEditorQuickBtns:RefreshStateName(stateIndex)
  if self.model.GetAllStates and self.model.GetCurrentState then
    local stateList = self.model:GetAllStates()
    stateIndex = stateIndex or self.model:GetCurrentState()
    if self.setStateBtn and stateList[stateIndex] and stateList[stateIndex].name then
      self.setStateBtn:setTitle(stateList[stateIndex].name)
    end
  end
end

function UIEditorQuickBtns:RefreshButtonCmd(param)
  if param then
    if nil ~= param.isCanRevoke then
      self.backBtn:setTouchable(param.isCanRevoke)
      if param.isCanRevoke then
        self.backBtn:setAlpha(1)
      else
        self.backBtn:setAlpha(0.7)
      end
    end
    if nil ~= param.isCanCancelRevoke then
      self.forwardBtn:setTouchable(param.isCanCancelRevoke)
      if param.isCanCancelRevoke then
        self.forwardBtn:setAlpha(1)
      else
        self.forwardBtn:setAlpha(0.7)
      end
    end
  end
end

function UIEditorQuickBtns:onRemove()
  self.creatorNode = nil
end
