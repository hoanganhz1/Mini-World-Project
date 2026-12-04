local AIEditorMainCtrl = Class("AIEditorMainCtrl", ClassList.UIBaseCtrl)

function AIEditorMainCtrl:Create(param)
  return ClassList.AIEditorMainCtrl.new(param)
end

function AIEditorMainCtrl:Init(param)
  self.super:Init(param)
end

function AIEditorMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self._childNode = {}
  self:InitChild()
  GetInst("AIEditorCmdManager"):ClearBlockCmd()
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self:RegisetEvent()
  
  local function callBack()
    GetInst("AIEditorUIHelper"):SaveEditor()
    GetInst("MiniUIScheduler"):reg(self.view.widgets.saveTips, function()
      self.view.widgets.saveTips:setVisible(false)
    end, 3, 1, 0, false)
  end
  
  GetInst("MiniUIScheduler"):reg(self.view.root, callBack, 300, 100000000, 0, false)
  GetInst("UGCCommon"):AddGootKeyCodeEvent()
  GetInst("AIEditorCommentsCreator"):onStart()
end

function AIEditorMainCtrl:Refresh()
  self.super:Refresh()
  self.view:UpdateCmdBtn(0, 0)
  self.view:UpdateDebugBtnState()
  self._touchNode:OnRefresh()
  self._stageLayer:OnRefresh()
  self._childNode.cfglist.ctrl:OnRefresh()
  self._childNode.treeList.ctrl:OnRefresh()
  self:RefreshReadMode()
end

function AIEditorMainCtrl:Reset()
  self.super:Reset()
  self._childNode.cfglist.ctrl:OnReset()
  self._childNode.treeList.ctrl:OnReset()
  self._childNode.selectorMain.ctrl:OnReset()
  if self.keyCodeEventKey then
    GetInst("UGCCommon"):unRegKeyboradEvent(self.keyCodeEventKey)
    self.keyCodeEventKey = nil
  end
end

function AIEditorMainCtrl:Remove()
  self.super:Reset()
  self._childNode.cfglist.ctrl:OnRemove()
  self._childNode.treeList.ctrl:OnRemove()
  self._childNode.selectorMain.ctrl:OnRemove()
  self._deleteProjectTip:OnRemove()
  self._blockWiki:OnRemove()
  GetInst("AIProjectManager"):CloseProject()
  GetInst("AIEditorCommentsCreator"):OnRemove()
  if self.keyCodeEventKey then
    GetInst("UGCCommon"):unRegKeyboradEvent(self.keyCodeEventKey)
    self.keyCodeEventKey = nil
  end
end

function AIEditorMainCtrl:FGUIHandleEvent(eventName)
end

function AIEditorMainCtrl:InitChild()
  self:InitTempleteCfgList()
  self:InitSearchMain()
  self:InitInspector()
  self:InitTreeList()
  self:InitSelectorMain()
  local touchNode = ClassList.AIEditorDragNode.new({
    parent = self.view.root
  })
  self._touchNode = touchNode
  local stageLayer = ClassList.AIEditorStageLayer.new({
    root = self.view.root:getChild("stageLayer"),
    touchNode = self._touchNode._fuiNode
  })
  self._stageLayer = stageLayer
  local tipsNode = ClassList.AIEditorTipsNode.new({
    parent = self.view.root
  })
  self._tipsNode = tipsNode
  local deleteProjectTip = ClassList.AIEditorDeleteProjectTip.new({
    root = self.view.root:getChild("deleteTip")
  })
  self._deleteProjectTip = deleteProjectTip
  self._blockWiki = ClassList.AIBlockWikiTip.new({})
end

function AIEditorMainCtrl:InitTempleteCfgList()
  local param = {
    root = self.view.widgets.rightList
  }
  local ctrl = ClassList.AIEditorCfgListCtrl.new(param)
  local view = ClassList.AIEditorCfgListView.new(param)
  local model = ClassList.AIEditorCfgListModel.new(param)
  ctrl.model = model
  ctrl.view = view
  self._childNode.cfglist = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
end

function AIEditorMainCtrl:InitSearchMain()
  local param = {
    root = self.view.widgets.searchMain,
    searchMainPos = self.view.widgets.searchMainAnchor:getPosition(),
    selectorMainPos = self.view.widgets.selectorMainAnchor:getPosition()
  }
  local ctrl = ClassList.AISearchMainCtrl.new(param)
  local view = ClassList.AISearchMainView.new(param)
  local model = ClassList.AISearchMainModel.new(param)
  ctrl.model = model
  ctrl.view = view
  self._childNode.searChMain = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
end

function AIEditorMainCtrl:InitInspector()
  local param = {
    root = self.view.widgets.inspector
  }
  local ctrl = ClassList.AIInspectorCtrl.new(param)
  local view = ClassList.AIInspectorView.new(param)
  local model = ClassList.AIInspectorModel.new(param)
  ctrl.model = model
  ctrl.view = view
  self._childNode.inspector = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
end

function AIEditorMainCtrl:InitTreeList()
  local param = {
    root = self.view.widgets.treeList
  }
  local ctrl = ClassList.AIEditorTreeListCtrl.new(param)
  local view = ClassList.AIEditorTreeListView.new(param)
  local model = ClassList.AIEditorTreeListModel.new(param)
  ctrl.model = model
  ctrl.view = view
  self._childNode.treeList = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
end

function AIEditorMainCtrl:InitSelectorMain()
  if not self._childNode.selectorMain then
    local selectorMain = self.view.root:getChild("selectorMain")
    selectorMain:setName("selectorMain")
    self.view.widgets.selectorMain = selectorMain
    local param = {
      root = self.view.widgets.selectorMain,
      posAnchor = self.view.widgets.selectorMainAnchor
    }
    local ctrl = ClassList.AIEditorSelectorMainCtrl.new(param)
    local view = ClassList.AIEditorSelectorMainView.new(param)
    local model = ClassList.AIEditorSelectorMainModel.new(param)
    ctrl.model = model
    ctrl.view = view
    self._childNode.selectorMain = {
      ctrl = ctrl,
      view = view,
      model = model
    }
    ctrl:Start()
  end
end

function AIEditorMainCtrl:RefreshReadMode()
  if GetInst("AIEditorUIHelper"):IsReadMode() or GetInst("AIEditorUIHelper"):IsBatchMoveMode() then
    self.view.widgets.backBtn:setVisible(false)
    self.view.widgets.forwardBtn:setVisible(false)
    self.view.widgets.rightList:setVisible(false)
    self.view.widgets.blockMask:setVisible(false)
    self.view.widgets.blockMask:setTouchable(false)
    self.view:SetBatchMoveModeSelect(false)
    self.view:SetReadModeSelect(false)
    if GetInst("AIEditorUIHelper"):IsBatchMoveMode() then
      self.view:SetBatchMoveModeSelect(true)
    else
      self.view:SetReadModeSelect(true)
      self.view.widgets.blockMask:setVisible(true)
      self.view.widgets.blockMask:setTouchable(true)
    end
  else
    self.view.widgets.backBtn:setVisible(true)
    self.view.widgets.forwardBtn:setVisible(true)
    self.view.widgets.rightList:setVisible(true)
    self.view.widgets.blockMask:setVisible(false)
    self.view.widgets.blockMask:setTouchable(false)
    self.view:SetReadModeSelect(false)
    self.view:SetBatchMoveModeSelect(false)
  end
end

function AIEditorMainCtrl:RevokeClick()
  if getglobal("LoadLoopFrame2"):IsShown() then
    return
  end
  self._msgHandler:dispatcher(AIDefine.msg.CLOSE_BLOCK_TEMPLETE_LIST)
  local ret, str = pcall(function()
    GetInst("AIEditorCmdManager"):Back()
  end)
  if not ret then
    print("OnGoToBtnClicked goto error ", str)
  end
end

function AIEditorMainCtrl:RecoveryClick()
  if getglobal("LoadLoopFrame2"):IsShown() then
    return
  end
  self._msgHandler:dispatcher(AIDefine.msg.CLOSE_BLOCK_TEMPLETE_LIST)
  local ret, str = pcall(function()
    GetInst("AIEditorCmdManager"):Forward()
  end)
  if not ret then
    print("OnGoToBtnClicked goto error ", str)
  end
end

function AIEditorMainCtrl:HasCmdScheduler()
  return self._backTouchScheduler or self._forwardSchedyler or self._KeyCodeZTouchScheduler or self._keyCodeYTouchScheduler
end

function AIEditorMainCtrl:CloseScheduler(key)
  if self[key] then
    GetInst("MiniUIScheduler"):unreg(self[key])
    self[key] = nil
  end
end

function AIEditorMainCtrl:RegisetEvent()
  local widgets = self.view.widgets
  widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    self:BackBtnCallBack()
  end)
  widgets.globalIcon:addEventListener(UIEventType_Click, function(context)
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_BLOCK_TEMPLETE_LIST)
    self._msgHandler:dispatcher(AIDefine.msg.SWITCH_TREE_LIST)
  end)
  widgets.debugBtn:addEventListener(UIEventType_Click, function(context)
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_ITEMMENU)
    local AIEditorInterface = GetInst("AIEditorInterface")
    if not AIEditorInterface then
      return
    end
    local debugModeState = AIEditorInterface:GetDebugModeState()
    AIEditorInterface:SetDebugModeState(not debugModeState)
    self._msgHandler:dispatcher(AIDefine.msg.DEBUG_MODE_SWITCH)
    local eventTb = {}
    if debugModeState then
      ShowGameTips(GetS(9400030))
      eventTb.standby1 = 0
    else
      ShowGameTips(GetS(9400029))
      eventTb.standby1 = 1
    end
    GetInst("AIEditorInterface"):StandReportEventEditor("LEFT_BAR", "DebugButton", "click", eventTb)
  end)
  widgets.runBtn:addEventListener(UIEventType_Click, function(context)
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_ITEMMENU)
    self:RunCallBack()
    GetInst("AIEditorInterface"):StandReportEventEditor("LEFT_BAR", "PlayButton", "click")
    local resMainFrame = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
    if resMainFrame and resMainFrame:IsBagShown() then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_bag)
    end
  end)
  widgets.questionBtn:addEventListener(UIEventType_Click, function()
    self.view:OpenTeachingList()
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_BLOCK_WIKI_VIEW)
    GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "HelpButton", "click")
  end)
  widgets.ReadModeBtn:addEventListener(UIEventType_Click, function()
    local flg = GetInst("AIEditorUIHelper"):IsReadMode()
    GetInst("AIEditorUIHelper"):SetReadMode(not flg)
    GetInst("AIEditorUIHelper"):SetBatchMove(false)
    self:RefreshReadMode()
    if not flg then
      ShowGameTips(GetS(305087))
    end
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_BLOCK_WIKI_VIEW)
    GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "ViewButton", "click")
  end, 101)
  widgets.batchMoveBtn:addEventListener(UIEventType_Click, function()
    local flg = GetInst("AIEditorUIHelper"):IsBatchMoveMode()
    GetInst("AIEditorUIHelper"):SetBatchMove(not flg)
    GetInst("AIEditorUIHelper"):SetReadMode(false)
    self:RefreshReadMode()
    if not flg then
      ShowGameTips(GetS(9400130))
    end
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_BLOCK_WIKI_VIEW)
  end, 101)
  widgets.blockMask:addEventListener(UIEventType_TouchBegin, function(context)
    if GetInst("AIEditorUIHelper"):IsReadMode() then
      self._msgHandler:dispatcher(AIDefine.msg.BLOCK_MASK_TOUCH_BEGIN, context)
      context:stopPropagation()
    end
  end, 101)
  widgets.blockMask:addEventListener(UIEventType_TouchMove, function(context)
    if GetInst("AIEditorUIHelper"):IsReadMode() then
      self._msgHandler:dispatcher(AIDefine.msg.BLOCK_MASK_TOUCH_MOVE, context)
      context:stopPropagation()
    end
  end, 101)
  widgets.blockMask:addEventListener(UIEventType_TouchEnd, function(context)
    if GetInst("AIEditorUIHelper"):IsReadMode() then
      self._msgHandler:dispatcher(AIDefine.msg.BLOCK_MASK_TOUCH_END, context)
      context:stopPropagation()
    end
  end, 101)
  widgets.blockMask:addEventListener(UIEventType_MouseWheel, function(context)
    if GetInst("AIEditorUIHelper"):IsReadMode() then
      self._msgHandler:dispatcher(AIDefine.msg.BLOCK_MASK_MOUSE_WHEEL, context)
      context:stopPropagation()
    end
  end, 101)
  widgets.backBtn:addEventListener(UIEventType_TouchBegin, function(context)
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_ITEMMENU)
    self:RevokeClick()
    if not self:HasCmdScheduler() then
      self._backTouchScheduler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(self, self.RevokeClick), 0.2, 0.1)
    end
    if self._workspacemgrview then
      self._workspacemgrview:SetVisible(false)
    end
    context:stopPropagation()
  end, 1)
  widgets.backBtn:addEventListener(UIEventType_TouchEnd, function()
    self:CloseScheduler("_backTouchScheduler")
  end, 1)
  widgets.forwardBtn:addEventListener(UIEventType_TouchBegin, function(context)
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_ITEMMENU)
    self:RecoveryClick()
    if not self:HasCmdScheduler() then
      self._forwardSchedyler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(self, self.RecoveryClick), 0.2, 0.1)
    end
    if self._workspacemgrview then
      self._workspacemgrview:SetVisible(false)
    end
    context:stopPropagation()
  end, 1)
  widgets.forwardBtn:addEventListener(UIEventType_TouchEnd, function()
    self:CloseScheduler("_forwardSchedyler")
  end, 1)
  self.keyCodeEventKey = GetInst("UGCCommon"):RegKeyboardEvents(nil, cc.handler(self, function(this, keyCode, isDown, param)
    local lCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
    local rCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
    local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
    if InputKeyCode.SDLK_z == keyCode then
      if ctrlIsDown and isDown then
        this:RevokeClick()
        if not this:HasCmdScheduler() then
          this._KeyCodeZTouchScheduler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(this, this.RevokeClick), 0.2, 0.1)
        end
      else
        this:CloseScheduler("_KeyCodeZTouchScheduler")
      end
    elseif InputKeyCode.SDLK_y == keyCode then
      if ctrlIsDown and isDown then
        this:RecoveryClick()
        if not this:HasCmdScheduler() then
          this._keyCodeYTouchScheduler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(this, this.RecoveryClick), 0.2, 0.1)
        end
      else
        this:CloseScheduler("_keyCodeYTouchScheduler")
      end
    elseif InputKeyCode.SDLK_RCTRL == keyCode or InputKeyCode.SDLK_LCTRL == keyCode then
      if not ctrlIsDown then
        this:CloseScheduler("_KeyCodeZTouchScheduler")
        this:CloseScheduler("_keyCodeYTouchScheduler")
      end
    elseif InputKeyCode.SDLK_DELETE == keyCode then
      if isDown then
        this._msgHandler:dispatcher(AIDefine.msg.DELETE_CURRENT_SELECT_BLOCK)
      end
    elseif InputKeyCode.SDLK_c == keyCode then
      if ctrlIsDown and isDown then
        this._msgHandler:dispatcher(AIDefine.msg.COPY_FROM_CURRENT_SELECT_BLOCK)
        this._msgHandler:dispatcher(AIDefine.msg.CLICK_BLOCK_PARAMS)
      end
    elseif InputKeyCode.SDLK_v == keyCode and ctrlIsDown and isDown then
      this._msgHandler:dispatcher(AIDefine.msg.MENU_BTN_PASTE_BLOCK, {useOldPos = true, copyNewBlock = true})
    end
  end))
end

function AIEditorMainCtrl:BackBtnCallBack()
  GetInst("AIProjectManager"):CloseProject()
  GetInst("AIEditorInterface"):CloseEditorView()
end

function AIEditorMainCtrl:RunCallBack()
  GetInst("AIProjectManager"):CloseProject()
  GetInst("AIEditorInterface"):CloseEditorView()
  GetInst("AIEditorInterface"):SetResumeFlag(true)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.change_game_to_run, {aieditorHasExit = true})
end

function AIEditorMainCtrl:ResetWorkSpace(params)
  self._childNode.cfglist.ctrl:OnReset()
  if self._stageLayer and self._stageLayer.ResetWorkSpace then
    self._stageLayer:ResetWorkSpace(params)
  end
  local aiEditorEntranceCtrl = GetInst("MiniUIManager"):GetCtrl("AIEditorEntrance")
  if aiEditorEntranceCtrl and aiEditorEntranceCtrl.GetAvailableBTTree then
    aiEditorEntranceCtrl:GetAvailableBTTree()
  end
end

function AIEditorMainCtrl:EventTab()
  local retTab = {
    [AIDefine.msg.CMD_LEFT_UPDATE] = function(eventName, param)
      self.view:UpdateCmdBtn(param.back, param.forward)
    end,
    [AIDefine.msg.RESET_WORKSPACE] = function(param)
      self:ResetWorkSpace(param)
    end,
    [AIDefine.msg.NEW_BLOCK] = function(eventName, param)
      self.view:CtrlDeleteRange(true)
      self.deletePos = self.view.root:localToGlobal(self.view.widgets.deleteRange:getPosition())
    end,
    [AIDefine.msg.PICK_UP_BLOCK_OK] = function(eventName, param)
      local dragInfo = param.dragInfo
      if dragInfo.isRoot then
        return
      end
      self.view:CtrlDeleteRange(true)
      self.deletePos = self.view.root:localToGlobal(self.view.widgets.deleteRange:getPosition())
    end,
    [AIDefine.msg.DRAG_BLOCK_MOVING] = function(eventName, param)
      local gPos = param.gPos
      local dragInfo = param.dragInfo
      if dragInfo.isRoot then
        return
      end
      if gPos.x > self.deletePos.x then
        self.view:CtrlDeleteRange(true, true)
        if not dragInfo.mergeType or dragInfo.mergeType == AIDefine.merge.None then
          dragInfo.mergeType = AIDefine.merge.Be_delete
        end
      else
        self.view:CtrlDeleteRange(true, false)
        if dragInfo.mergeType and dragInfo.mergeType == AIDefine.merge.Be_delete then
          dragInfo.mergeType = AIDefine.merge.None
        end
      end
    end,
    [AIDefine.msg.PLACE_BLOCK_DATA] = function()
      self.view:CtrlDeleteRange(false)
    end,
    [AIDefine.msg.SHOW_CUSTOM_VIEW] = function(eventName, param)
      self:InitCustomView()
      self:SetCustomViewVisible(true, param)
    end,
    [AIDefine.msg.CLOSE_CUSTOM_VIEW] = function()
      self:SetCustomViewVisible(false)
    end
  }
  return retTab
end

function AIEditorMainCtrl:InitCustomView()
  if not self.view.widgets.customView then
    local customView = UIPackage:createObject("ugc_aieditor", "customCodePanel")
    customView:setName("customView")
    self.view.widgets.customView = customView
    local children = self.view.root:getChildren()
    self.view.root:addChildAt(self.view.widgets.customView, #children - 3)
    local size = self.view.root:getSize()
    customView:setSize(size.width, size.height)
    customView:addRelation(self.view.root, Width_RelationType)
    customView:addRelation(self.view.root, Height_RelationType)
    local param = {
      root = self.view.widgets.customView
    }
    local ctrl = ClassList.AICustomViewCtrl.new(param)
    local view = ClassList.AICustomViewView.new(param)
    local model = ClassList.AICustomViewModel.new(param)
    ctrl.model = model
    ctrl.view = view
    self._childNode.customView = {
      ctrl = ctrl,
      view = view,
      model = model
    }
    ctrl:Start()
  end
end

function AIEditorMainCtrl:SetCustomViewVisible(isVisible, param)
  if isVisible then
    if self._childNode.customView then
      self._childNode.customView.ctrl:OnRefresh(param)
    end
  elseif self._childNode.customView then
    self._childNode.customView.ctrl:OnReset()
  end
end

function AIEditorMainCtrl:AddChildBefore(uiNode, name)
  local children = self.view.root:getChildren()
  local cIndex = self:GetChildIndex(children, name)
  if cIndex then
    self.view.root:addChildAt(uiNode, cIndex - 1)
  else
    self.view.root:addChildAt(uiNode, #children - 3)
  end
end

function AIEditorMainCtrl:GetChildIndex(childList, name)
  local ret
  for index = 1, #childList do
    if childList[index]:getName() == name then
      ret = index
      break
    end
  end
  return ret
end
