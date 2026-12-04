local UIEditorNode = ClassEx("UIEditorNode", ClassList.UIEditorBaseNode)

function UIEditorNode:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorNode:initData(param)
  param = param or {}
  self.isNewUI = false
  self.quickBtns = nil
  self.uiRoot = nil
  self.setNodes = nil
  self.uiid = nil
  self.editCtr = nil
  self.editorType = UIEditorDef.UIEDITOR_STATUS.normal
  self.uiNode = {}
  self.param = param
  self.parent = param.parent
  self.uiid = param.uiid
  self.isNewUI = param.isNew
  self.editCtr = ClassList.UIEditorCtrl.new({
    uiEditorNode = self,
    uiid = self.uiid
  })
  self.hasSaveProject = false
  self._editorInfo = GetInst("UIEditorInfo")
  self.arrowBtnDown = {}
  GetInst("UIEditorFunction"):EnterEditor()
end

function UIEditorNode:initUI()
  self.rootNode = GComponent:create()
  self.rootNode:makeFullScreen()
  self.parent:addChild(self.rootNode)
  self:registerMsg()
  self.editCtr:registerMsg()
  self.rootNode:SetFrameStrata(FrameLevelDef.HIGH.Strata)
  self.rootNode:SetFrameLevel(FrameLevelDef.HIGH.uiEditorNode)
  self.rootNode:setName("UIEditorNode")
  self.eventNode = GComponent:create()
  self.rootNode:addChild(self.eventNode)
  self:loadUI()
end

function UIEditorNode:loadUI()
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self.bg = ClassList.UIEditorBrawingBoard.new({
    parent = self.rootNode,
    model = model
  })
  self.uiRoot = self.bg.rootNode:getChild("n10")
  self.selectNode = ClassList.UIEditorMultSelectNode.new({
    parent = self.bg.rootNode:getChild("n13")
  })
  self.comNodes = ClassList.UIEditorComponentNode.new({
    parent = self.uiRoot,
    nodeData = model:getUINodeData()
  })
  self.comNodes:CalGlobalRect()
  self.editCtr:SyncRelation(model:getUINodeData())
  self.quickBtns = ClassList.UIEditorQuickBtns.new({
    parent = self.rootNode,
    model = model
  })
  local tipsRoot2 = GComponent:create()
  tipsRoot2:setName("tipsRoot2")
  self.rootNode:addChild(tipsRoot2)
  self.setNodes = ClassList.UIEditorSetNode.new({
    parent = self.rootNode,
    model = model,
    recordParent = self
  })
  self.tipRoot = ClassList.UIEditorTipsRoot.new({
    parent = self.rootNode,
    root2 = tipsRoot2
  })
  self.keyDownListener = GetInst("UGCCommon"):RegKeyboardEvents(nil, function(keyCode, isDown, param)
    return self:keyCodeCallBack(keyCode, isDown)
  end)
  MiniLog("[UIEditorNode:loadUI] end", ClientCurGame:getOperateUICount())
  local eventTb = {
    from_scene = getLastRptsID()
  }
  self.enterEventTab = eventTb
  self.enterTime = os.time()
  GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "-", "mode_enter", eventTb)
  threadpool:work(function()
    threadpool:wait(0.2)
    if ClientCurGame:getOperateUICount() == 0 then
      UIEditorDef.hasResumeUI = true
      ClientCurGame:setOperateUI(true)
    end
  end)
end

function UIEditorNode:makeFullBgScreen()
  if self.bg and not tolua.isnull(self.bg.rootNode) then
    self.bg:ScreenSizeChange()
  end
end

function UIEditorNode:popAddNode(param)
  local data = {}
  data.openType = 1
  data.model = GetInst("UIEditorModelManager"):getCurOpenModel()
  
  function data.callbackSelectItem(_type, _content, isaddchild, resId)
    if resId ~= nil then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step1, {
        uiType = _type,
        content = _content,
        baddchild = isaddchild,
        resId = resId
      })
    end
  end
  
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.open_pic_selector, data)
end

function UIEditorNode:popPicSelectorView(param)
  UIEditorDef:openUI(1, param)
end

function UIEditorNode:changeMode(status)
  if self.editorType ~= status then
    self.editorType = status
    self:refreshChildVisible()
  end
end

function UIEditorNode:refreshChildVisible()
  local normal = self.editorType == UIEditorDef.UIEDITOR_STATUS.normal
  local choose = self.editorType == UIEditorDef.UIEDITOR_STATUS.choose
  local stateChoose = self.editorType == UIEditorDef.UIEDITOR_STATUS.stateChoose
  local snap = self.editorType == UIEditorDef.UIEDITOR_STATUS.snapShoot
  if self.templates then
    self.templates:setVisible(normal or choose or stateChoose)
  end
  if self.quickBtns then
    self.quickBtns:setVisible(normal or choose or stateChoose)
  end
  if self.setNodes then
    self.setNodes:setVisible(normal or choose or stateChoose or self.isSnapNode)
  end
  GetInst("MiniUIManager"):HideUI("PicSelectorController")
end

function UIEditorNode:setVisible(flg)
  self.super:setVisible(flg)
  self:changeMode(UIEditorDef.UIEDITOR_STATUS.normal)
end

function UIEditorNode:snapShoot(params)
  MiniLog("UIEditorNode:snapShoot begin ... ")
  local nodeData = self.editCtr:getEModel():getCurrentNodeData()
  local targetEditorModel = params and params.editorModel or self.editCtr:getEModel()
  local snapNode = params and params.snapNode
  self.isSnapNode = snapNode
  GetInst("UIEditorInfo"):changeEditorModel(UIEditorDef.UIEDITOR_STATUS.snapShoot)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_editor_mode, UIEditorDef.UIEDITOR_STATUS.snapShoot, {snapNode = snapNode})
  if not snapNode then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui)
    self.bg:setPosForSnapShoot()
  end
  local waitSeq = gen_gid()
  local url = targetEditorModel:getPicPath()
  self:waiteSnapShootEnd(waitSeq, url)
  local code, ret = threadpool:wait(waitSeq, 1)
  if ret == "notOk" then
    MiniLog("\230\136\170\229\155\190\229\164\177\232\180\165")
  end
  GetInst("UIEditorInfo"):changeEditorModel(UIEditorDef.UIEDITOR_STATUS.normal)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_editor_mode, UIEditorDef.UIEDITOR_STATUS.normal)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.choose_ui_object, {
    id = nodeData and nodeData.id,
    noBeChoose = true
  })
  if targetEditorModel.data.pUIProject then
    targetEditorModel.data.pUIProject:OnCutPic()
  end
  MiniLog("UIEditorNode:snapShoot end ... ")
end

function UIEditorNode:waiteSnapShootEnd(waitSeq, url)
  local dir = self.editCtr:getEModel():getFilePath() .. "/"
  if not gFunc_isStdioDirExist(dir) then
    gFunc_makeStdioDir(dir)
  end
  Snapshot:doSnapshotWithCompress(url, -1, -1, 256, 140)
  threadpool:work(function()
    while true do
      threadpool:wait(0)
      if gFunc_isFileExist(url) then
        GetInst("UIEditorInfo"):RecodeSnapshotTime(self.uiid)
        threadpool:notify(waitSeq, ErrorCode.OK, "Ok")
        break
      end
    end
  end)
end

function UIEditorNode:waitSaveProject()
  local waitSeq = gen_gid()
  ShowLoadLoopFrame2(true, "UIEditorNode::waitSaveProject", 8)
  threadpool:work(function()
    while true do
      threadpool:wait(0.02)
      if not UIEditorMgr.GetIsSaving or not UIEditorMgr:GetIsSaving() then
        threadpool:notify(waitSeq, ErrorCode.OK, "Ok")
        break
      end
    end
  end)
  local code, ret = threadpool:wait(waitSeq, 8)
  if ret == "notOk" then
    MiniLog("\228\191\157\229\173\152\229\183\165\231\168\139\229\164\177\232\180\165")
  end
  HideLoadLoopFrame2()
end

function UIEditorNode:closeNode(param)
  if self.isCloseing then
    return
  end
  self.isCloseing = true
  GetInst("MiniUIManager"):CloseUI("PicSelectorController")
  if param and param.ok ~= nil then
    self.isChooseExit = param.ok
  end
  if UIEditorDef.hasResumeUI then
    ClientCurGame:setOperateUI(false)
    UIEditorDef.hasResumeUI = false
  end
  MiniLog("UIEditorNode:closeNode save begin")
  self.hasSaveProject = true
  if not UIEditorDef.selectMode then
    self:waitSaveProject()
    GetInst("UIEditorModelManager"):AsyncSaveEditorProject()
    self:waitSaveProject()
    MiniLog("UIEditorNode:closeNode save ok")
  end
  UIEditorDef.selectMode = false
  if self.editorType == UIEditorDef.UIEDITOR_STATUS.stateChoose or self.editorType == UIEditorDef.UIEDITOR_STATUS.choose then
  elseif param and param.isTouchScript then
    if GetInst("UIEditorInfo"):NeedSnapshot(self.uiid) then
      self:snapShoot()
    end
  else
    self:snapShoot()
  end
  self:removeFromParent()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_editor_close)
  if not param.clickQuickRun and not param.fromGameToRunMsg then
    if not GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
      GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
    end
    if IsUGCEditing and IsUGCEditing() and GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") then
      local isRecover = UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_shortcut, isRecover)
    end
  end
  if GetInst("UIManager") and GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr") then
    GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr"):UnlockClick()
  end
  self.enterEventTab.standby1 = (os.time() - (self.enterTime or 0)) * 1000
  self.enterEventTab.standby3 = "0"
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc and wdesc.pwid and 0 < wdesc.pwid then
    self.enterEventTab.standby3 = "" .. wdesc.pwid
  else
    local worldParam = GetInst("UGCCommon"):GetWorldDescExKeyValue("theMapFromWorldParam")
    if worldParam then
      self.enterEventTab.standby3 = "" .. worldParam
    end
  end
  GetInst("UIEditorFunction"):SendNodeStandReportEvent()
  GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "-", "mode_exit", self.enterEventTab)
  if param.clickQuickRun or param.fromGameToRunMsg then
    UIEditorDef:SetResumeFlag(true)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.change_game_to_run, {
      fromGameToRunMsg = param.fromGameToRunMsg
    })
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
    libraryId = MAP_MODEL_CLASS + 1,
    page = 1,
    firstClassify = 5
  })
end

function UIEditorNode:getMidpos()
  return self.bg:getMidpos()
end

function UIEditorNode:getRelationPos(gPos)
  return self.bg:getRelationPos(gPos)
end

function UIEditorNode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_exit_clicked] = function(eventName, param)
      threadpool:work(function()
        self:closeNode(param)
      end)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_add_node_clicked] = function(eventName, param)
      self:popAddNode(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.open_pic_selector] = function(eventName, param)
      self:popPicSelectorView(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.change_editor_mode] = function(eventName, param)
      self:changeMode(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.change_pc_screensize] = function(eventName, param)
      self:makeFullBgScreen()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_layer_color] = function(eventName, param)
      self:changeBgColor(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.snap_shoot] = function(eventName, param)
      self:snapShoot(param)
    end
  }
  return switch
end

function UIEditorNode:OnExit()
  print("[UIEditorNode:OnExit] 1")
  self:unregScheduler()
  GetInst("UGCCommon"):unRegKeyboradEvent(self.keyDownListener)
  self.editCtr:unRegisterMsg()
  GetInst("UIEditorModelManager"):initMapLibrary()
  if self.isNewUI then
    GetInst("UIEditorModelManager"):initTotalLibrary()
  end
  if g_developerUI and g_developerUI.uiEditorNode then
    g_developerUI.uiEditorNode = nil
  end
  self.comNodes = nil
  self.setNodes = nil
  self.bg = nil
  self.quickBtns:onRemove()
  self.quickBtns = nil
  GetInst("UIEditorModelManager"):closeEditorProject()
  GetInst("UIEditorInfo"):leaveEditor()
  local ret = GetInst("UIEditorInfo"):getCallBack()
  if ret then
    local callBack = ret.callback
    if ret.ty == UIEditorDef.UIEDITOR_STATUS.choose then
      local nodeData = self.editCtr:getEModel():getCurrentNodeData()
      if not self.isChooseExit then
        nodeData = nil
      end
      callBack({
        id = nodeData and nodeData.id or "",
        name = nodeData and nodeData.name or ""
      })
    elseif ret.ty == UIEditorDef.UIEDITOR_STATUS.stateChoose then
      local callBackParam = {}
      if self.isChooseExit then
        local stateIndex = self.editCtr:getEModel():GetCurrentState()
        callBackParam = {
          uiid = self.editCtr:getEModel():getUiid(),
          stateIndex = self.editCtr:getEModel():GetStateName(stateIndex)
        }
      end
      callBack(callBackParam)
    else
      callBack()
    end
  end
  self.editCtr:OnExit()
  self.editCtr = nil
  print("[UIEditorNode:OnExit] .... called")
end

function UIEditorNode:removeFromParent()
  self.rootNode:removeFromParent()
end

function UIEditorNode:changeBgColor(param)
  if self.bg then
    self.bg:changeColor(param)
  end
end

function UIEditorNode:unregScheduler()
  if self.touchDelayUpdate then
    GetInst("MiniUIScheduler"):unreg(self.touchDelayUpdate)
    self.touchDelayUpdate = nil
  end
end

function UIEditorNode:touchDelayFunc()
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  local cfg = {
    [InputKeyCode.SDLK_LEFT] = {x = -1, y = 0},
    [InputKeyCode.SDLK_UP] = {x = 0, y = -1},
    [InputKeyCode.SDLK_RIGHT] = {x = 1, y = 0},
    [InputKeyCode.SDLK_DOWN] = {x = 0, y = 1}
  }
  
  local function func(changeVal)
    changeVal = changeVal or 1
    local curNodeData = model:getCurrentNodeData()
    if curNodeData then
      local endCfg = {x = 0, y = 0}
      for _, value in ipairs(self.arrowBtnDown) do
        local tmpCfg = cfg[value]
        endCfg.x = tmpCfg.x + endCfg.x
        endCfg.y = tmpCfg.y + endCfg.y
      end
      if endCfg.x == 0 and endCfg.y == 0 then
        print("touchDelayUpdate is end")
      end
      local pos = {
        x = curNodeData.attrs.x + endCfg.x * changeVal,
        y = curNodeData.attrs.y + endCfg.y * changeVal
      }
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, pos)
    else
      self:unregScheduler()
    end
  end
  
  local times = 1
  self.touchDelayUpdate = GetInst("MiniUIScheduler"):regGloabel(function()
    times = math.pow(times + 0.25, 1.05)
    if 30 < times then
      times = 30
    end
    func(times)
  end, 0.1, 100, 0.5, false)
  func()
end

function UIEditorNode:opArrowKey(arrow)
  if arrow then
    table.insert(self.arrowBtnDown, arrow)
  end
  if #self.arrowBtnDown == 0 then
    self:unregScheduler()
    return
  end
  if not self.touchDelayUpdate then
    self:touchDelayFunc()
  end
end

function UIEditorNode:escKeyboardTouch()
  local picSel = GetInst("MiniUIManager"):GetUI("PicSelectorController")
  if picSel and picSel:escKeyboardTouch() then
    return true
  end
  if self.setNodes:escKeyboardTouch() then
    return true
  end
end

function UIEditorNode:keyCodeCallBack(keyCode, isDown)
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  if keyCode == InputKeyCode.SDLK_LCTRL then
    self.keyCtrlDown = isDown
  elseif keyCode == InputKeyCode.SDLK_SHIFT then
    self.keyShiftDown = isDown
  end
  local curNum = keyCode
  if keyCode >= InputKeyCode.SDLK_a and keyCode <= InputKeyCode.SDLK_z then
    curNum = curNum + (self.keyCtrlDown and 10000 or 0)
    curNum = curNum + (self.keyShiftDown and 100000 or 0)
  end
  
  local function IsEditorMode()
    local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
    return UIEditorDef.UIEDITOR_STATUS.choose ~= curEditorModel and UIEditorDef.UIEDITOR_STATUS.stateChoose ~= curEditorModel
  end
  
  local switch = {
    [10000 + InputKeyCode.SDLK_z] = function()
      if not IsEditorMode() then
        return
      end
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_revoke)
    end,
    [10000 + InputKeyCode.SDLK_x] = function()
      if not IsEditorMode() then
        return
      end
      if self._editorInfo:GetIsMultSelected() then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_mult_cut)
      elseif model:getCurrentNodeData() then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_cut)
      end
      GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "DeleteElement", "click", {standby1 = "3"})
    end,
    [10000 + InputKeyCode.SDLK_c] = function()
      if not IsEditorMode() then
        return
      end
      if self._editorInfo:GetIsMultSelected() then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_mult_copy)
      elseif model:getCurrentNodeData() then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_copy)
      end
    end,
    [10000 + InputKeyCode.SDLK_y] = function()
      if not IsEditorMode() then
        return
      end
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_cancelrevoke)
    end,
    [10000 + InputKeyCode.SDLK_v] = function()
      if not IsEditorMode() then
        return
      end
      if self._editorInfo:GetIsMultSelected() then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_mult_paste)
      elseif model:getCurrentNodeData() then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_paste)
      end
      GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "ElementCopy", "click")
    end,
    [InputKeyCode.SDLK_ESCAPE] = function()
      self:escKeyboardTouch()
    end,
    [InputKeyCode.SDLK_DELETE] = function()
      if not IsEditorMode() then
        return
      end
      local curNodeData = model:getCurrentNodeData()
      if curNodeData then
        self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_delete_ctl, curNodeData.id)
      else
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_mult_delete)
      end
      GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "DeleteElement", "click", {standby1 = "3"})
    end,
    [InputKeyCode.SDLK_LEFT] = function()
      if not IsEditorMode() then
        return
      end
      self:opArrowKey(InputKeyCode.SDLK_LEFT)
    end,
    [InputKeyCode.SDLK_UP] = function()
      if not IsEditorMode() then
        return
      end
      self:opArrowKey(InputKeyCode.SDLK_UP)
    end,
    [InputKeyCode.SDLK_RIGHT] = function()
      if not IsEditorMode() then
        return
      end
      self:opArrowKey(InputKeyCode.SDLK_RIGHT)
    end,
    [InputKeyCode.SDLK_DOWN] = function()
      if not IsEditorMode() then
        return
      end
      self:opArrowKey(InputKeyCode.SDLK_DOWN)
    end
  }
  if isDown and switch[curNum] then
    switch[curNum]()
  elseif not isDown and curNum >= InputKeyCode.SDLK_UP and curNum <= InputKeyCode.SDLK_LEFT then
    for index, value in ipairs(self.arrowBtnDown) do
      if value == curNum then
        table.remove(self.arrowBtnDown, index)
        break
      end
    end
    self:opArrowKey()
  end
  return true
end
