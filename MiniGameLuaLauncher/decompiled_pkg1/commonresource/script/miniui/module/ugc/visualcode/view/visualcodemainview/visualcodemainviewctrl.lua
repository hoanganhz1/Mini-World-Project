local VisualCodeMainViewCtrl = Class("VisualCodeMainViewCtrl", ClassList.UIBaseCtrl)

function VisualCodeMainViewCtrl:Create(param)
  return ClassList.VisualCodeMainViewCtrl.new(param)
end

function VisualCodeMainViewCtrl:Init(param)
  self.super:Init(param)
  self._backTouchScheduler = nil
  self._forwardSchedyler = nil
  self._KeyCodeZTouchScheduler = nil
  self._keyCodeYTouchScheduler = nil
end

function VisualCodeMainViewCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self._childNode = {}
  self:InitChild()
  GetInst("VisualCodeCmdManager"):ClearBlockCmd()
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self:RegisetEvent()
  
  local function callBack()
    GetInst("VCActorMgr"):Save()
    GetInst("VisualCodeUIHelper"):WorkSapceEventAndBlockCount()
    GetInst("CodeActorMgr"):Save()
    GetInst("CodeAnswerMgr"):Save()
    self.view.widgets.saveTips:setVisible(true)
    GetInst("MiniUIScheduler"):reg(self.view.widgets.saveTips, function()
      self.view.widgets.saveTips:setVisible(false)
    end, 3, 1, 0, false)
  end
  
  GetInst("MiniUIScheduler"):reg(self.view.root, callBack, 300, 100000000, 0, false)
  GetInst("UGCCommon"):AddGootKeyCodeEvent()
  GetInst("CommentsCreator"):onStart()
  GetInst("VisualCodeArrangeWorkSpace"):OnStart()
end

function VisualCodeMainViewCtrl:Refresh()
  self.super:Refresh()
  self:SetScreenSize(true)
  self.view:UpdateCmdBtn(0, 0)
  if GetInst("VisualCodeInterface"):IsDebugMode() then
    self.view.widgets.leftBg:setVisible(false)
  else
    self.view.widgets.leftBg:setVisible(true)
    self._childNode.cfglist.ctrl:OnRefresh()
  end
  self._childNode.eventList.ctrl:OnRefresh()
  self._touchNode:OnRefresh()
  self:OnShow()
  GetInst("VisualCodeArrangeWorkSpace"):OnRefresh()
  local b = GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode()
  self.view:SetArrangeModeSelect(b)
end

function VisualCodeMainViewCtrl:Reset()
  self.super:Reset()
  self._childNode.cfglist.ctrl:OnReset()
  self._childNode.eventList.ctrl:OnReset()
  self._touchNode:OnReset()
  self:OnHide()
  GetInst("VisualCodeArrangeWorkSpace"):OnReset()
end

function VisualCodeMainViewCtrl:OnRemove()
  self._childNode.cfglist.ctrl:OnRemove()
  self._childNode.eventList.ctrl:OnRemove()
  self._childNode.blockTempList.ctrl:OnRemove()
  self._childNode.saveTempPreview.ctrl:OnRemove()
  if self._childNode.selectorMain then
    self._childNode.selectorMain.ctrl:OnRemove()
  end
  if self._childNode.searchMain then
    self._childNode.searchMain.main:OnRemove()
  end
  self._touchNode:OnRemove()
  self._stageLayer:OnRemove()
  self._blockWiki:OnRemove()
  if self._workspacemgrview then
    self._workspacemgrview:OnRemove()
  end
  self._childNode = {}
  self._msgHandler:unregByEventTab(self._EventList)
  if self.keyCodeEvent then
    GetInst("UGCCommon"):unRegKeyboradEvent(self.keyCodeEvent)
    self.keyCodeEvent = nil
  end
  GetInst("CommentsCreator"):OnRemove()
  GetInst("VisualCodeArrangeWorkSpace"):OnRemove()
end

function VisualCodeMainViewCtrl:HasCmdScheduler()
  return self._backTouchScheduler or self._forwardSchedyler or self._KeyCodeZTouchScheduler or self._keyCodeYTouchScheduler
end

function VisualCodeMainViewCtrl:CloseScheduler(key)
  if self[key] then
    GetInst("MiniUIScheduler"):unreg(self[key])
    self[key] = nil
  end
end

function VisualCodeMainViewCtrl:OnShow()
  FuiRegEventAutoRecycle(self.view.widgets.backBtn, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    this:RevokeClick()
    if not this:HasCmdScheduler() then
      this._backTouchScheduler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(this, this.RevokeClick), 0.2, 0.1)
    end
    if self._workspacemgrview then
      self._workspacemgrview:SetVisible(false)
    end
    context:stopPropagation()
  end), 1)
  FuiRegEventAutoRecycle(self.view.widgets.backBtn, UIEventType_TouchEnd, cc.handler(self, function(this)
    this:CloseScheduler("_backTouchScheduler")
  end), 1)
  FuiRegEventAutoRecycle(self.view.widgets.forwardBtn, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    this:RecoveryClick()
    if not this:HasCmdScheduler() then
      this._forwardSchedyler = SceneEditorUIInterface:RegTouchLongCallBack(cc.handler(this, this.RecoveryClick), 0.2, 0.1)
    end
    if self._workspacemgrview then
      self._workspacemgrview:SetVisible(false)
    end
    context:stopPropagation()
  end), 1)
  FuiRegEventAutoRecycle(self.view.widgets.forwardBtn, UIEventType_TouchEnd, cc.handler(self, function(this)
    this:CloseScheduler("_forwardSchedyler")
  end), 1)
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
        this._msgHandler:dispatcher(VisualCodeDef.msg.DELETE_CURRENT_SELECT_BLOCK)
      end
    elseif keyCode >= InputKeyCode.SDLK_1 and keyCode <= InputKeyCode.SDLK_7 then
      if isDown and not self:IsSelectorVisible() then
        this._msgHandler:dispatcher(VisualCodeDef.msg.OPEN_BLOCK_TEMPLETE_LIST, {
          type = keyCode - InputKeyCode.SDLK_1 + 1
        })
      end
    elseif InputKeyCode.SDLK_c == keyCode then
      if ctrlIsDown and isDown then
        this._msgHandler:dispatcher(VisualCodeDef.msg.COPY_FROM_CURRENT_SELECT_BLOCK)
      end
    elseif InputKeyCode.SDLK_v == keyCode then
      if ctrlIsDown and isDown then
        this._msgHandler:dispatcher(VisualCodeDef.msg.MENU_BTN_PASTE_BLOCK, {useOldPos = true, copyNewBlock = true})
      end
    elseif InputKeyCode.SDLK_l == keyCode and isDown and GetInst("VisualCodeInterface"):IsDebugMode() then
      GameVM.Debug:__Resume()
    end
    return true
  end))
  self:RefreshActorNameVisible()
  self:RefreshReadMode()
end

function VisualCodeMainViewCtrl:OnHide()
  if self.keyCodeEventKey then
    GetInst("UGCCommon"):unRegKeyboradEvent(self.keyCodeEventKey)
    self.keyCodeEventKey = nil
  end
end

function VisualCodeMainViewCtrl:InitChild()
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeDataManager", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeMenuTips", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCfgListCtrl", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCfgListView", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCfgListModel", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeDragNode", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeStageLayer", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCreater", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeScriptNode", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeBlock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeBranchBlock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCustomVarBlock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeBlockFunction", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeTriggerBlock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeContainer", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeInput", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeInputBoolean", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeInputVec3", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeInputDropDown", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeInputColor", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeInputAlpha", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeField", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeFieldFnParam", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeDropDown", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeInterface", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeUIHelper", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeEventListCtrl", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeEventListModel", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeEventListView", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCmdManager", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCustomViewView", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCustomViewCtrl", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VCCustomBlock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VCCustomMessage", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeWSMgrView", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeTempleteCtrl", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeTempleteModel", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeTempleteView", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeSelectorLeftGoTo", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCenterInfoTips", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeItemMenuTips", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("CommentsCreator", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("CommentsNode", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VCWorkSpace", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeArrangeWorkSpace", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCmdArrangePlaceBlock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCmdRemoveBlock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCmdArrangeCopyBlock", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VCBlockCfgMgr", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("VisualCodeCmdArrangeWorkSpace", true)
  GetInst("VisualCodeInterface"):HotFixMvcClass("BlockWikiTip", true)
  self:InitTempleteCfgList()
  self:InitEventList()
  self:InitBlockTempList()
  self:InitSaveTempPreview()
  self.hasCustomView = false
  self.hasInitSelectorMain = false
  self.hasInitSearchMain = false
  self:InitSelectorMain()
  local touchNode = ClassList.VisualCodeDragNode.new({
    parent = self.view.root
  })
  self._touchNode = touchNode
  local stageLayer = ClassList.VisualCodeStageLayer.new({
    root = self.view.root:getChild("stageLayer"),
    touchNode = self._touchNode._fuiNode
  })
  self._stageLayer = stageLayer
  self._workspacemgrview = ClassList.VisualCodeWSMgrView.new({
    root = self.view.root:getChild("workspacemgr")
  })
  self.view.widgets.eventList:getParent():setChildIndex(self.view.widgets.eventList, 100)
  self.view.root:getChild("workspacemgr"):getParent():setChildIndex(self.view.root:getChild("workspacemgr"), 100)
  GetInst("VisualCodeArrangeWorkSpace"):SetOperationUI(self._stageLayer, self.view)
  self._blockWiki = ClassList.BlockWikiTip.new({})
end

function VisualCodeMainViewCtrl:FGUIHandleEvent(eventName)
end

function VisualCodeMainViewCtrl:RevokeClick()
  if getglobal("LoadLoopFrame2"):IsShown() then
    return
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
  local ret, str = pcall(function()
    GetInst("VisualCodeCmdManager"):Back()
  end)
  if not ret then
    print("OnGoToBtnClicked goto error ", str)
  end
end

function VisualCodeMainViewCtrl:RecoveryClick()
  if getglobal("LoadLoopFrame2"):IsShown() then
    return
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
  local ret, str = pcall(function()
    GetInst("VisualCodeCmdManager"):Forward()
  end)
  if not ret then
    print("OnGoToBtnClicked goto error ", str)
  end
end

function VisualCodeMainViewCtrl:RegisetEvent()
  FuiRegEventAutoRecycle(self.view.widgets.saveTipBtn, UIEventType_Click, cc.handler(self, function(this, context)
    this:JumpCutomTemplateView()
    context:stopPropagation()
  end), 1)
  FuiRegEventAutoRecycle(self.view.widgets.closeBtn, UIEventType_Click, cc.handler(self, function(this)
    this:BackBtnCallBack()
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.showBtn, UIEventType_Click, cc.handler(self, function(this)
    if this._workspacemgrview then
      if this._workspacemgrview:IsVisible() then
        this._workspacemgrview:SetVisible(false)
      else
        GetInst("VisualCodeUIHelper"):WorkSapceEventAndBlockCount()
        GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
        this._workspacemgrview:SetVisible(true)
      end
    end
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SEARCH)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SELECTOR)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_EVENT_LIST)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
    self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_BEGIN_GUIDE_VISIBILITY)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CHANGE_GUIDE_POS, {pos3 = true})
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.playBtn, UIEventType_Click, cc.handler(self, function(this)
    this._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
    this:PlayBtnCallBack()
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.debugBtn, UIEventType_Click, function()
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_EVENT_LIST)
    if self._workspacemgrview then
      self._workspacemgrview:SetVisible(false)
    end
    self:OpenDebugView()
  end)
  FuiRegEventAutoRecycle(self.view.widgets.questionBtn, UIEventType_Click, function()
    self.view:OpenTeachingList()
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end)
  FuiRegEventAutoRecycle(self.view.widgets.actorName, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(self.view.widgets.actorName, UIEventType_Click, function()
    self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_HIDE_TRIGER_LIST)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end)
  FuiRegEventAutoRecycle(self.view.widgets.ArrangeMode, UIEventType_Click, function()
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
    local b = GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode()
    GetInst("VisualCodeArrangeWorkSpace"):SetArrangeMode(not b)
    local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    GetInst("VisualCodeCmdManager"):ClearBlockCmd()
    if not b then
      local init = mainWorkspace:IsAlreadyArrange()
      if init then
        local x, y = mainWorkspace:GetArrangePosition()
        local oldBlockX, oldBlockY = mainWorkspace:GetArrangeBlockRootPos()
        oldBlockX = oldBlockX or 0
        oldBlockY = oldBlockY or 0
        local scale = mainWorkspace:GetArrangeScale() or 1
        self._stageLayer:SetRootScale(scale, nil)
        local eventTopBlocks = mainWorkspace:GetEventTopBlock() or {}
        local oldEventCount = #eventTopBlocks
        GetInst("VisualCodeArrangeWorkSpace"):InitWorkSpace()
        local eventTopBlocks = mainWorkspace:GetEventTopBlock() or {}
        local curEventCount = #eventTopBlocks
        local curBlockX, curBlockY = self._stageLayer:GetBlockRootPos()
        local diffX = (curBlockX - oldBlockX) * scale
        local diffY = (curBlockY - oldBlockY) * scale
        if oldEventCount == 0 and 0 < curEventCount then
        else
          x = x or 0
          y = y or 0
          self._stageLayer:SetRootPos(x - diffX, y - diffY)
        end
      else
        local scale = mainWorkspace:GetArrangeScale() or 1
        self._stageLayer:SetRootScale(scale, nil)
        GetInst("VisualCodeArrangeWorkSpace"):InitWorkSpace()
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.HIDE_BEGIN_GUIDE)
      ShowGameTips(GetS(305086))
    else
      local x, y = mainWorkspace:GetPosition()
      local oldBlockX, oldBlockY = mainWorkspace:GetBlockRootPos()
      local scale = mainWorkspace:GetScale() or 1
      self._stageLayer:SetRootScale(scale, nil)
      GetInst("VisualCodeArrangeWorkSpace"):ConvertToFreeMode()
      if oldBlockX and oldBlockY then
        local curBlockX, curBlockY = self._stageLayer:GetBlockRootPos()
        local diffX = (curBlockX - oldBlockX) * scale
        local diffY = (curBlockY - oldBlockY) * scale
        self._stageLayer:SetRootPos(x - diffX, y - diffY)
      elseif x and y then
        self._stageLayer:SetRootPos(x, y)
      else
        local arrangeX, arrangeY = mainWorkspace:GetArrangePosition()
        local oldArrangeBlockX, oldArrangeBlockY = mainWorkspace:GetArrangeBlockRootPos()
        if arrangeX and arrangeY and oldArrangeBlockX and oldArrangeBlockY then
          local scale = mainWorkspace:GetArrangeScale() or 1
          self._stageLayer:SetRootScale(scale)
          self._stageLayer:GetMidRect()
          local curBlockX, curBlockY = self._stageLayer:GetBlockRootPos()
          local diffX = curBlockX - oldArrangeBlockX
          local diffY = curBlockY - oldArrangeBlockY
          self._stageLayer:SetRootPos(arrangeX - diffX, arrangeY - diffY)
        end
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BEGIN_GUIDE)
    end
    self._stageLayer:SetBlockVisibleAtMoveStage()
    GetInst("VisualCodeArrangeWorkSpace"):RefreshBlockNumber()
    GetInst("VisualCodeArrangeWorkSpace"):RefreshAddBlockAndTemplateBtn()
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end)
  FuiRegEventAutoRecycle(self.view.widgets.ReadModeBtn, UIEventType_Click, cc.handler(self, function(this)
    local flg = GetInst("VisualCodeArrangeWorkSpace"):IsReadMode()
    GetInst("VisualCodeArrangeWorkSpace"):SetReadMode(not flg)
    this:RefreshReadMode()
    if not flg then
      ShowGameTips(GetS(305087))
    end
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.blockMask, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    if GetInst("VisualCodeArrangeWorkSpace"):IsReadMode() then
      self._msgHandler:dispatcher(VisualCodeDef.msg.BLOCK_MASK_TOUCH_BEGIN, context)
      context:stopPropagation()
    end
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.blockMask, UIEventType_TouchMove, cc.handler(self, function(this, context)
    if GetInst("VisualCodeArrangeWorkSpace"):IsReadMode() then
      self._msgHandler:dispatcher(VisualCodeDef.msg.BLOCK_MASK_TOUCH_MOVE, context)
      context:stopPropagation()
    end
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.blockMask, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    if GetInst("VisualCodeArrangeWorkSpace"):IsReadMode() then
      self._msgHandler:dispatcher(VisualCodeDef.msg.BLOCK_MASK_TOUCH_END, context)
      context:stopPropagation()
    end
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.blockMask, UIEventType_MouseWheel, cc.handler(self, function(this, context)
    if GetInst("VisualCodeArrangeWorkSpace"):IsReadMode() then
      self._msgHandler:dispatcher(VisualCodeDef.msg.BLOCK_MASK_MOUSE_WHEEL, context)
      context:stopPropagation()
    end
  end), 101)
end

function VisualCodeMainViewCtrl:BackBtnCallBack()
  GetInst("VisualCodeUIHelper"):WorkSapceEventAndBlockCount()
  GetInst("VCActorMgr"):ExitSelect()
  GetInst("VisualCodeInterface"):ExitVisualCode()
  GetInst("CodeActorMgr"):ExitVisualCode()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.recover_resource_shortcut)
end

function VisualCodeMainViewCtrl:PlayBtnCallBack()
  if not GetInst("UGCCommon"):CanTurnModel(1) then
    return
  end
  GetInst("VisualCodeUIHelper"):WorkSapceEventAndBlockCount()
  GetInst("VCActorMgr"):ExitSelect()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.change_game_to_run, {visualCodeHasExit = true})
  GetInst("VisualCodeInterface"):ExitVisualCode(true)
  GetInst("CodeActorMgr"):ExitVisualCode()
end

function VisualCodeMainViewCtrl:SetScreenSize(init)
  if self.setScreenIng then
    return
  end
  self.setScreenIng = true
  if GetClientInfo():isPC() and self.view and not tolua.isnull(self.view.root) then
    local fullScreenSize = GRoot:getInstance():getSize()
    MiniLog("VisualCodeMainViewCtrl fullScreenSize", fullScreenSize.width, fullScreenSize.height)
    local windowWidth, windowHeight = GetClientInfo():getClientWindowSize(0, 0)
    MiniLog("VisualCodeMainViewCtrl fullScreenSize", windowWidth, windowHeight)
    local widthScale = fullScreenSize.width / windowWidth
    local heightScale = fullScreenSize.height / windowHeight
    self.view.root:setScale(fullScreenSize.width / windowWidth, fullScreenSize.height / windowHeight)
    self.view.root:setSize(windowWidth, windowHeight)
    self.view.root:setPosition(0, 0)
    GetInst("VisualCodeInterface"):SetRootScale(self.view.root:getScaleX(), self.view.root:getScaleY())
  end
  if init then
    self._stageLayer:OnRefresh(self.model:GetIncomingParam())
  elseif not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    self._stageLayer:SetScreenSize()
  end
  self.setScreenIng = false
end

function VisualCodeMainViewCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.CMD_LEFT_UPDATE] = function(eventName, param)
      self.view:UpdateCmdBtn(param.back, param.forward)
    end,
    [VisualCodeDef.msg.SHOW_BLOCKTEMP_LIST] = function(eventName, param)
      self.view.widgets.blockCode:setVisible(false)
    end,
    [VisualCodeDef.msg.CLOSE_BLOCKTEMP_LIST] = function()
      self.view.widgets.blockCode:setVisible(true)
    end,
    [VisualCodeDef.msg.SHOW_SAVETEMP_PREIVIEW] = function(eventName, param)
      self.view.widgets.blockCode:setVisible(false)
    end,
    [VisualCodeDef.msg.CLOSE_SAVETEMP_PREIVIEW] = function()
      self.view.widgets.blockCode:setVisible(true)
    end,
    [VisualCodeDef.msg.NEW_BLOCK] = function(eventName, param)
      self.view:CtrlDeleteRange(true)
      self.deletePos = self.view.root:localToGlobal(self.view.widgets.deleteRange:getPosition())
    end,
    [VisualCodeDef.msg.PICK_UP_BLOCK] = function(eventName, param)
      self.view:CtrlDeleteRange(true)
      self.deletePos = self.view.root:localToGlobal(self.view.widgets.deleteRange:getPosition())
    end,
    [VisualCodeDef.msg.DRAG_BLOCK_MOVING] = function(eventName, param)
      local gPos = param.gPos
      local dragInfo = param.dragInfo
      if gPos.x > self.deletePos.x then
        self.view:CtrlDeleteRange(true, true)
        if not dragInfo.mergeType or dragInfo.mergeType == VisualCodeDef.merge.NONE then
          dragInfo.mergeType = VisualCodeDef.merge.BE_DELETE
        end
      else
        self.view:CtrlDeleteRange(true, false)
        if dragInfo.mergeType and dragInfo.mergeType == VisualCodeDef.merge.BE_DELETE then
          dragInfo.mergeType = VisualCodeDef.merge.NONE
        end
      end
    end,
    [VisualCodeDef.msg.PLACE_BLOCK_DATA] = function()
      self.view:CtrlDeleteRange(false)
    end,
    [VisualCodeDef.msg.SHOW_CUSTOM_VIEW] = function(eventName, param)
      if GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
        GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_recover, true)
      end
      self:InitCustomView()
      self:SetCustomViewVisible(true, param)
    end,
    [VisualCodeDef.msg.CLOSE_CUSTOM_VIEW] = function()
      self:SetCustomViewVisible(false)
      local select = GetInst("VisualCodeUIHelper"):GetSelectedNode()
      if select and select.IsValid and select:IsValid() then
        select:OnClick()
      end
    end,
    [VisualCodeDef.msg.VAREDIT_SHOW_SELECTOR] = function(eventName, param)
      self:InitSelectorMain()
      self._msgHandler:dispatcher(VisualCodeDef.msg.VAREDIT_SHOW_SELECTOR2, param)
    end,
    [VisualCodeDef.msg.CLICK_BLOCK_PARAMS] = function(eventName, param)
      if GetInst("VisualCodeInterface"):IsDebugMode() then
        return
      end
      if param.paramid == 1050 then
        local function callback(scriptData)
          scriptData.content = GetInst("VisualCodeDataManager"):GenValueByTitleContent(scriptData.title, scriptData.content)
          
          local paramList = {
            paramid = param.paramid,
            valuetype = param.valuetype or VisualCodeDef.ParamType.Input,
            value = scriptData.content
          }
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
        end
        
        local data = {title = "", content = ""}
        if param then
          data.content = param.value or ""
          if data.content ~= "" then
            data.title, data.content = GetInst("VisualCodeDataManager"):GetScriptTitleContentByValue(param.paramid, data.content)
          end
        end
        local dataParam = {}
        dataParam.scriptType = "action"
        dataParam.scriptData = data
        dataParam.callback = callback
        dataParam.curType = GetInst("VisualCodeUIHelper"):GetSStype()
        GetInst("MiniUIManager"):OpenUI("developerScriptEditor", "miniui/miniworld/ugc_developerScriptEdtior", "DeveloperScriptEditorAutoGen", dataParam)
      else
        self:InitSelectorMain()
        self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_BLOCK_PARAMS2, param)
      end
    end,
    [VisualCodeDef.msg.CLICK_TRIGGER_BLOCK_PARAMS] = function(eventName, param)
      self:InitSelectorMain()
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_TRIGGER_BLOCK_PARAMS2, param)
    end,
    [VisualCodeDef.msg.CLICK_SEARCH_TEMPLATE] = function(eventName, param)
      self:InitSearchMain()
      if param then
        param.pos = self.view.widgets.searchMainAnchor:getPosition()
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_SEARCH_TEMPLATE2, param)
    end,
    [VisualCodeDef.msg.CLICK_SEARCH_CBSELECTOR] = function(eventName, param)
      if GetInst("VisualCodeInterface"):IsDebugMode() then
        return
      end
      self:InitSearchMain()
      if self._childNode.selectorMain and self._childNode.selectorMain.ctrl then
        param.selectorCtrl = self._childNode.selectorMain.ctrl
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_SEARCH_CBSELECTOR2, param)
    end,
    [VisualCodeDef.msg.PLAY_FROM_VISUALCODE_VIEW] = function(eventName, param)
      self:PlayBtnCallBack()
    end,
    [VisualCodeDef.msg.DRAG_COMMENTS_MOVING] = function(eventName, param)
      if param.show then
        local gPos = param.gPos
        local deletePos = self.view.root:localToGlobal(self.view.widgets.deleteRange:getPosition())
        GetInst("CommentsCreator"):SetDeleteRangeX(deletePos.x)
        if gPos.x > deletePos.x then
          self.view:CtrlDeleteRange(true, true)
        else
          self.view:CtrlDeleteRange(true, false)
        end
      else
        self.view:CtrlDeleteRange(false)
      end
    end,
    [VisualCodeDef.msg.RESET_WORKSPACE] = function(eventName, param)
      self:ResetWorkSpace(param)
    end,
    [VisualCodeDef.msg.SELECT_ACTOR] = function(eventName, param)
      if param.actorId and self._workspacemgrview then
        self._workspacemgrview:SelectActorByActorId(param.actorId, param.workSpaceId)
      end
    end,
    [VisualCodeDef.msg.SCREEN_SIZE_CHANGE] = function(eventName, param)
      self:SetScreenSize()
    end,
    [VisualCodeDef.msg.REFRESH_WORKSPACE_NAME] = function(eventName, param)
      local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      self.view:SetActioName(mainWorkspace:GetName())
    end,
    [VisualCodeDef.msg.SHOW_BEGIN_GUIDE] = function(eventName, param)
      self:RefreshActorNameVisible()
    end,
    [VisualCodeDef.msg.SHOW_SAVETEMP_TIP] = function(eventName, param)
      self:ShowSaveTempTip()
    end
  }
  return switch
end

function VisualCodeMainViewCtrl:InitTempleteCfgList()
  local param = {
    root = self.view.widgets.leftBg
  }
  local ctrl = ClassList.VisualCodeCfgListCtrl.new(param)
  local view = ClassList.VisualCodeCfgListView.new(param)
  local model = ClassList.VisualCodeCfgListModel.new(param)
  ctrl.model = model
  ctrl.view = view
  self._childNode.cfglist = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
end

function VisualCodeMainViewCtrl:InitEventList()
  local param = {
    root = self.view.widgets.eventList
  }
  local ctrl = ClassList.VisualCodeEventListCtrl.new(param)
  local view = ClassList.VisualCodeEventListView.new(param)
  local model = ClassList.VisualCodeEventListModel.new(param)
  ctrl.model = model
  ctrl.view = view
  self._childNode.eventList = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
end

function VisualCodeMainViewCtrl:InitBlockTempList()
  local param = {
    root = self.view.widgets.tempList,
    tempPreview = self.view.widgets.tempPreview
  }
  local ctrl = ClassList.VisualCodeTempleteCtrl.new(param)
  local view = ClassList.VisualCodeTempleteView.new(param)
  local model = ClassList.VisualCodeTempleteModel.new(param)
  ctrl.model = model
  ctrl.view = view
  self._childNode.blockTempList = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
end

function VisualCodeMainViewCtrl:InitSaveTempPreview()
  local param = {
    root = self.view.widgets.saveTempPreview
  }
  local ctrl = ClassList.VisualCodeSavePreviewCtrl.new(param)
  local view = ClassList.VisualCodeSavePreviewView.new(param)
  local model = ClassList.VisualCodeSavePreviewModel.new(param)
  ctrl.model = model
  ctrl.view = view
  self._childNode.saveTempPreview = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
end

function VisualCodeMainViewCtrl:InitSelectorMain()
  if not self.hasInitSelectorMain then
    local selectorMain = self.view.root:getChild("selectorMain")
    selectorMain:setName("selectorMain")
    self.view.widgets.selectorMain = selectorMain
    selectorMain:addRelation(self.view.root, Right_Right_RelationType)
    selectorMain:addRelation(self.view.root, Top_Top_RelationType)
    selectorMain:addRelation(self.view.root, Height_RelationType)
    local param = {
      root = self.view.widgets.selectorMain,
      posAnchor = self.view.widgets.selectorMainAnchor
    }
    local ctrl = ClassList.VisualCodeSelectorMainCtrl.new(param)
    local view = ClassList.VisualCodeSelectorMainView.new(param)
    local model = ClassList.VisualCodeSelectorMainModel.new(param)
    ctrl.model = model
    ctrl.view = view
    self._childNode.selectorMain = {
      ctrl = ctrl,
      view = view,
      model = model
    }
    ctrl:Start()
    self.hasInitSelectorMain = true
  end
end

function VisualCodeMainViewCtrl:InitSearchMain()
  if not self.hasInitSearchMain then
    local searchMain = UIPackage:createObject("ugc_visualcode", "VisualCodeSearchMain")
    searchMain:setName("searchMain")
    self.view.widgets.searchMain = searchMain
    local children = self.view.root:getChildren()
    self.view.root:addChildAt(searchMain, #children - 3)
    local pos = self.view.widgets.searchMainAnchor:getPosition()
    searchMain:setPosition(pos.x, pos.y)
    searchMain:addRelation(self.view.root, Right_Right_RelationType)
    searchMain:addRelation(self.view.root, Top_Top_RelationType)
    local cfgListModel
    if self._childNode.cfglist then
      cfgListModel = self._childNode.cfglist.model
    end
    local param = {
      root = self.view.widgets.searchMain,
      model = cfgListModel
    }
    local searchMainScript = ClassList.VisualCodeSearchMain.new(param)
    self._childNode.searchMain = {main = searchMainScript}
    self.hasInitSearchMain = true
  end
end

function VisualCodeMainViewCtrl:InitCustomView()
  if not self.hasCustomView then
    local customView = UIPackage:createObject("ugc_visualcode", "customCodePanel")
    customView:setName("customView")
    self.view.widgets.customView = customView
    self:AddChildBefore(customView, "selectorMain")
    local size = self.view.root:getSize()
    local pos = self.view.widgets.selectorMainAnchor:getPosition()
    customView:setSize(size.width, size.height)
    customView:addRelation(self.view.root, Width_RelationType)
    customView:addRelation(self.view.root, Height_RelationType)
    local param = {
      root = self.view.widgets.customView
    }
    local ctrl = ClassList.VisualCodeCustomViewCtrl.new(param)
    local view = ClassList.VisualCodeCustomViewView.new(param)
    local model = ClassList.VisualCodeCustomViewModel.new(param)
    ctrl.model = model
    ctrl.view = view
    self._childNode.customView = {
      ctrl = ctrl,
      view = view,
      model = model
    }
    ctrl:Start()
    self.hasCustomView = true
  end
end

function VisualCodeMainViewCtrl:SetCustomViewVisible(isVisible, param)
  if isVisible then
    self.view.widgets.stageLayer:setVisible(false)
    self.view.widgets.leftBg:setVisible(false)
    self.view.widgets.closeBtn:setVisible(false)
    self.view.widgets.playBtn:setVisible(false)
    self.view.widgets.backBtn:setVisible(false)
    self.view.widgets.forwardBtn:setVisible(false)
    self.view.widgets.eventList:setVisible(false)
    if self:IsSelectorVisible() and self._childNode.selectorMain then
      self._childNode.selectorMain.ctrl:OnShowCustomView()
    end
    if self._childNode.customView then
      self._childNode.customView.ctrl:OnRefresh(param)
    end
  else
    self.view.widgets.stageLayer:setVisible(true)
    self.view.widgets.leftBg:setVisible(true)
    self.view.widgets.closeBtn:setVisible(true)
    self.view.widgets.playBtn:setVisible(true)
    self.view.widgets.backBtn:setVisible(true)
    self.view.widgets.forwardBtn:setVisible(true)
    self.view.widgets.eventList:setVisible(true)
    if self._childNode.customView then
      self._childNode.customView.ctrl:OnReset()
    end
  end
end

function VisualCodeMainViewCtrl:GetChildIndex(childList, name)
  local ret
  for index = 1, #childList do
    if childList[index]:getName() == name then
      ret = index
      break
    end
  end
  return ret
end

function VisualCodeMainViewCtrl:AddChildBefore(uiNode, name)
  local children = self.view.root:getChildren()
  local cIndex = self:GetChildIndex(children, name)
  if cIndex then
    self.view.root:addChildAt(uiNode, cIndex - 1)
  else
    self.view.root:addChildAt(uiNode, #children - 3)
  end
end

function VisualCodeMainViewCtrl:OpenDebugView()
  local owid = CurWorld and CurWorld:getOWID() or 0
  local param = {}
  param.owid = owid
  param.blockedit = true
  GetInst("NewDeveloperRuntimeInfoInterface"):OpenView(param)
  GetInst("UGCCommon"):UGCStandReportEvent("5010", "MINI_CODE_MAININTERFACE", "CodeTestButton", "click")
end

function VisualCodeMainViewCtrl:IsSelectorVisible()
  return self.view.widgets.selectorMain and self.view.widgets.selectorMain:isVisible()
end

function VisualCodeMainViewCtrl:ResetWorkSpace(params)
  if self._stageLayer and self._stageLayer.ResetWorkSpace then
    self._touchNode:RefreshActorInfo()
    self._stageLayer:ResetWorkSpace(params)
    self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_FUNCTION_LIST)
    self._childNode.eventList.ctrl:RefreshList()
    self._childNode.eventList.ctrl:OnRefresh()
  end
end

function VisualCodeMainViewCtrl:RefreshActorNameVisible()
  local controller = self.view.root:getController("status")
  if not controller then
    return
  end
  local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
  local count = actor:GetWorkspaceCount()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local commentsArray = MainWorkspace:GetAllComments() or {}
  local flg = next(MainWorkspace:GetBlockDB()) ~= nil or 0 < #commentsArray or 1 < count
  if flg then
    controller:setSelectedIndex(0)
  else
    controller:setSelectedIndex(1)
  end
end

function VisualCodeMainViewCtrl:RefreshReadMode()
  if GetInst("VisualCodeArrangeWorkSpace"):IsReadMode() then
    self.view.widgets.backBtn:setVisible(false)
    self.view.widgets.forwardBtn:setVisible(false)
    self.view.widgets.leftBg:setVisible(false)
    self.view.widgets.blockMask:setTouchable(true)
    self.view:SetReadModeSelect(true)
  else
    self.view.widgets.backBtn:setVisible(true)
    self.view.widgets.forwardBtn:setVisible(true)
    self.view.widgets.leftBg:setVisible(true)
    self.view.widgets.blockMask:setTouchable(false)
    self.view:SetReadModeSelect(false)
  end
end

function VisualCodeMainViewCtrl:ShowSaveTempTip()
  self.view.widgets.saveTipBtn:setVisible(true)
  GetInst("MiniUIScheduler"):reg(self.view.widgets.saveTipBtn, function()
    self.view.widgets.saveTipBtn:setVisible(false)
  end, 3, 1, 0, false)
end

function VisualCodeMainViewCtrl:JumpCutomTemplateView()
  self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BLOCKTEMP_LIST, {
    isCreateNewGroup = true,
    tabIndex = VisualCodeDef.TemplateType.CUSTOM
  })
end
