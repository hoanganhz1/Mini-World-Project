SceneEditorUIInterface = {}

function SceneEditorUIInterface:Init()
  self._hasInitUI = false
end

function SceneEditorUIInterface:CreateNode()
  print("SceneEditorUIInterface:ShowNode")
  self._hasInitUI = true
  GetInst("SceneEditorMsgHandler"):InitHandlers()
  GetInst("SceneEditorCmdManager"):InitData()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common"
  })
  self:OpenUI("TopTipLayer", "miniui/miniworld/ugc_sceneeditor", "TopTipLayerAutoGen", {disableOperateUI = true})
  self:OpenUI("SceneEditorMainframe", "miniui/miniworld/ugc_sceneeditor", "SceneEditorMainframeAutoGen", {disableOperateUI = true})
  self:OpenUI("ResourceBagMain", "miniui/miniworld/ugc_resourcebag", "ResourceBagMainAutoGen", {disableOperateUI = true})
  if GetInst("UGCCommon"):SceneEditorProjectOpen() then
    self:OpenUI("SceneEditorTreeList", "miniui/miniworld/ugc_sceneeditor", "SceneEditorTreeListAutoGen", {disableOperateUI = true})
    self:OpenUI("SceneEditorTreeMenus", "miniui/miniworld/ugc_sceneeditor", "SceneEditorTreeMenusAutoGen", {disableOperateUI = true})
    self:OpenUI("InspectorMain", "miniui/miniworld/ugc_inspector", "InspectorMainAutoGen", {disableOperateUI = true})
    self:OpenUI("SceneEditorPanel", "miniui/miniworld/ugc_sceneeditor", "SceneEditorPanelAutoGen", {disableOperateUI = true})
    GetInst("MiniUIManager"):HideUI("InspectorMainAutoGen")
    GetInst("MiniUIManager"):HideUI("SceneEditorPanelAutoGen")
  end
  self:OpenUI("ObjOperateFrame", "miniui/miniworld/ugc_sceneeditor", "ObjOperateFrameAutoGen", {
    type = 0,
    id = 0,
    disableOperateUI = true
  })
  GetInst("MiniUIManager"):HideUI("ObjOperateFrameAutoGen")
  self:OpenUI("SceneShotFrame", "miniui/miniworld/ugc_sceneeditor", "SceneShotFrameAutoGen", {disableOperateUI = true})
  GetInst("MiniUIManager"):HideUI("SceneShotFrameAutoGen")
  if CurMainPlayer then
    CurMainPlayer:setItem(100, SHORTCUT_SINGLE_INDEX_EDIT)
  end
end

function SceneEditorUIInterface:HideNode()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame)
  GetInst("MiniUIManager"):CloseUI("TeachingAutoGen")
  GetInst("MiniUIManager"):HideUI("SceneEditorMainframeAutoGen")
  GetInst("MiniUIManager"):HideUI("ResourceBagMainAutoGen")
  GetInst("MiniUIManager"):HideUI("SceneEditorTreeListAutoGen")
  GetInst("MiniUIManager"):HideUI("SceneEditorTreeMenusAutoGen")
  GetInst("MiniUIManager"):HideUI("InspectorMainAutoGen")
  GetInst("MiniUIManager"):HideUI("SceneEditorPanelAutoGen")
  GetInst("MiniUIManager"):HideUI("SceneEditorResourceMainFrameAutoGen")
  UGCToolConfimityVisible(false)
  SceneEditorHideCenterTip()
end

function SceneEditorUIInterface:ShowNode()
  GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
  if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    if not GetInst("MiniUIManager"):IsShown("VisualCodeMainViewAutoGen") then
      GetInst("MiniUIManager"):ShowUI("ResourceBagMainAutoGen")
    else
      GetInst("MiniUIManager"):HideUI("ResourceBagMainAutoGen")
    end
  end
  GetInst("MiniUIManager"):ShowUI("SceneEditorTreeListAutoGen")
  GetInst("MiniUIManager"):ShowUI("SceneEditorTreeMenusAutoGen")
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame)
end

function SceneEditorUIInterface:HideRootNode()
  GRoot:getInstance():setVisible(false)
end

function SceneEditorUIInterface:ShowRootNode()
  GRoot:getInstance():setVisible(true)
end

function SceneEditorUIInterface:ReloadNode()
  if self._hasInitUI then
    self:ShowNode()
  else
    self:CreateNode()
  end
end

function SceneEditorUIInterface:RemoveNode()
  print("SceneEditorUIInterface:RemoveNode")
  if not self._hasInitUI then
    return
  end
  GetInst("MiniUIManager"):CloseUI("ResourceSidebarAutoGen")
  GetInst("MiniUIManager"):CloseUI("SceneEditorMainframeAutoGen")
  GetInst("MiniUIManager"):CloseUI("ResourceBagMainAutoGen")
  GetInst("MiniUIManager"):CloseUI("SceneEditorTreeListAutoGen")
  GetInst("MiniUIManager"):CloseUI("SceneEditorTreeMenusAutoGen")
  GetInst("MiniUIManager"):CloseUI("InspectorMainAutoGen")
  GetInst("MiniUIManager"):CloseUI("SceneEditorPanelAutoGen")
  GetInst("MiniUIManager"):CloseUI("SceneEditorToolModeAutoGen")
  GetInst("MiniUIManager"):CloseUI("SceneEditorResourceMainFrameAutoGen")
  GetInst("MiniUIManager"):CloseUI("ObjOperateFrameAutoGen")
  GetInst("MiniUIManager"):CloseUI("SceneShotFrameAutoGen")
  GetInst("MiniUIManager"):CloseUI("TopTipLayerAutoGen")
  GetInst("MiniUIManager"):CloseUI("TeachingMessageAutoGen")
  GetInst("SceneEditorUIDataCenter"):SaveProject()
  GetInst("SceneEditorCmdManager"):ClearUp()
  GetInst("SceneEditorUIDataCenter"):ClearUp()
  GetInst("SceneEditorResourceUIHelp"):ClearUp()
  GetInst("ResourceLibDataManager"):ClearData()
  GetInst("SceneEditorMsgHandler"):ClearUp()
  SceneEditorRemoveUploadPicMask()
  SceneEditorRemoveCenterTip()
  SceneEditorRemovePreviewTip()
  SceneEditorRemovePlaymodeDescription()
  GetInst("SceneEditorUIDataCenter"):IntoUGCScene(0)
  UGCToolConfimityVisible(false, true)
  self._hasInitUI = false
end

function SceneEditorUIInterface:HotFixMvcClass(pClassName, pOnlyFunction)
  GetInst("UGCCommon"):HotFixMvcClass(pClassName, pOnlyFunction)
end

function SceneEditorUIInterface:OpenUI(...)
  local args = {
    ...
  }
  local name = args[1]
  pcall(self.HotFixMvcClass, self, name .. "Ctrl", true)
  pcall(self.HotFixMvcClass, self, name .. "Model", true)
  pcall(self.HotFixMvcClass, self, name .. "View", true)
  pcall(self.HotFixMvcClass, self, name .. "AutoGen", true)
  GetInst("MiniUIManager"):OpenUI(unpack(args))
end

function SceneEditorUIInterface:EscKeyClick()
end

function SceneEditorUIInterface:SetCurProject(project)
  GetInst("SceneEditorUIDataCenter"):SetProject(project)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.tree_node.ui_refresh)
end

function SceneEditorUIInterface:GameExit()
  self:RemoveNode()
  SceneEditorCenterTipUnRegisterUpdate()
end

function SceneEditorUIInterface:FreshInspector()
end

function SceneEditorUIInterface:ShowInspector()
  GetInst("MiniUIManager"):ShowUI("InspectorMainAutoGen")
end

function SceneEditorUIInterface:HideInspector()
  GetInst("MiniUIManager"):HideUI("InspectorMainAutoGen")
end

function SceneEditorUIInterface:OpenResourcePool(param)
  if GetInst("MiniUIManager"):GetUI("SceneEditorResourceMainFrameAutoGen") then
    GetInst("MiniUIManager"):ShowUI("SceneEditorResourceMainFrameAutoGen")
  else
    self:OpenUI("SceneEditorResourceMainFrame", "miniui/miniworld/ugc_sceneeditor", "SceneEditorResourceMainFrameAutoGen")
  end
  if param and param.lib and param.pageIndex and param.firstClassifyID then
    param.pageIndex = 1
    local resMainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorResourceMainFrame")
    if resMainFrame and resMainFrame.ShowItemListByParam then
      resMainFrame:ShowItemListByParam(param.lib, param.pageIndex, param.firstClassifyID, param.id)
    end
  end
  if param and param.hideResourceBag then
    local resMainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorResourceMainFrame")
    if resMainFrame then
      resMainFrame:SetHideResourceBag(param.hideResourceBag)
    end
  end
  if getglobal("RoleAttrFrame"):IsShown() then
    getglobal("RoleAttrFrame"):Hide()
  elseif GetInst("MiniUIManager"):IsShown("RoleAttrFrame") then
    GetInst("MiniUIManager"):CloseUI("RoleAttrFrameAutoGen")
  end
  SceneEditorSetMousePickItemTextShadow(0, 0, 0, true)
  getglobal("GongNengFrameMenuArrow"):Hide()
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_MANAGEMENTBAR", "-", "view", {
      standby1 = GetInst("ResourceLibDataManager"):GetLibrary()
    })
  end
end

function SceneEditorUIInterface:CloseResourcePool()
  UIEndDrag("MousePickItem")
  getglobal("MItemTipsFrame"):Hide()
  GetInst("MiniUIManager"):CloseUI("SceneEditorResourceMainFrameAutoGen")
  SceneEditorSetMousePickItemTextShadow(0, 0, 0, false)
  GetInst("SceneEditorResourceUIHelp"):StopManage()
  getglobal("GongNengFrameMenuArrow"):Show()
end

function SceneEditorUIInterface:HideResourcePool()
  UIEndDrag("MousePickItem")
  getglobal("MItemTipsFrame"):Hide()
  GetInst("MiniUIManager"):HideUI("SceneEditorResourceMainFrameAutoGen")
  SceneEditorSetMousePickItemTextShadow(0, 0, 0, false)
  GetInst("SceneEditorResourceUIHelp"):StopManage()
  getglobal("GongNengFrameMenuArrow"):Show()
end

function SceneEditorUIInterface:OpenModelIntroduction(param)
  if param and param.id then
    local canOpen = true
    local now = os.time()
    local time = getkv("oepn_model_introduction_time" .. tostring(param.id))
    if time == nil or time == 0 then
      canOpen = true
    else
      local cha = now - time
      if 604800 < cha then
        canOpen = true
      else
        canOpen = false
      end
    end
    if canOpen then
      param.disableOperateUI = true
      GetInst("MiniUIManager"):OpenUI("SceneEditorModelIntroduction", "miniui/miniworld/ugc_sceneeditor", "SceneEditorModelIntroductionAutoGen", param)
    else
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_model_introduction, {
        id = param.id
      })
    end
  end
end

function SceneEditorUIInterface:CloseModelIntroduction()
  GetInst("MiniUIManager"):CloseUI("SceneEditorModelIntroductionAutoGen")
end

function SceneEditorUIInterface:SceneEditorChangeTreePosBegin(componentId, key)
  self._changeObjectPosBegin = nil
  local dataCenter = GetInst("SceneEditorUIDataCenter")
  local curNode = dataCenter:GetCurNode()
  if curNode then
    local component = curNode:GetComponentById(componentId)
    self._changeObjectPosBegin = component.ScriptParam[key]
  else
    assert(false)
  end
end

function SceneEditorUIInterface:SceneEditorChangeTreePosEnd(componentId, key)
  if not self._changeObjectPosBegin then
    return
  end
  local dataCenter = GetInst("SceneEditorUIDataCenter")
  local curNode = dataCenter:GetCurNode()
  if curNode then
    local component = curNode:GetComponentById(componentId)
    local param = {
      id = componentId,
      key = key,
      oldValue = self._changeObjectPosBegin,
      newValue = component.ScriptParam[key]
    }
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.inspector.data_modify, param)
  else
    assert(false)
  end
end

function SceneEditorTreeNodeDataModify(componentId, key, touchTag, oldValue, offset)
  if touchTag == "begin" then
    print("SceneEditorTreeNodeDataModify: nodeId = ", componentId, ",key = ", key)
    SceneEditorUIInterface:SceneEditorChangeTreePosBegin(componentId, key)
    return
  elseif touchTag == "end" then
    print("SceneEditorTreeNodeDataModify: nodeId = ", componentId, ",key = ", key)
    SceneEditorUIInterface:SceneEditorChangeTreePosEnd(componentId, key)
    return
  end
  local newValue = oldValue + offset
  oldValue = oldValue / 100
  newValue = newValue / 100
  print("SceneEditorTreeNodeDataModify oldValue = ", oldValue, ", newValue = ", newValue, ", key = ", key)
  local param = {
    id = componentId,
    key = key,
    oldValue = oldValue,
    newValue = newValue,
    notAddCmdList = true
  }
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.inspector.data_modify, param)
end

function SceneEditorUIInterface:ShowObjOperateFrame(editBtnVisible, choiceType, choiceId, objId)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_common"
  })
  GetInst("MiniUIManager"):OpenUI("ObjOperateFrame", "miniui/miniworld/ugc_sceneeditor", "ObjOperateFrameAutoGen", {
    type = choiceType,
    id = choiceId,
    disableOperateUI = true,
    objId = objId
  })
  local objOperateFrame = GetInst("MiniUIManager"):GetUI("ObjOperateFrameAutoGen")
  if not (objOperateFrame and objOperateFrame.ctrl) or not objOperateFrame.ctrl.view then
    return
  end
  objOperateFrame.ctrl.view:SetEditBtnVisible(editBtnVisible)
end

function SceneEditorUIInterface:ShowEditFrame(editBtnVisible)
  local objOperateFrame = GetInst("MiniUIManager"):GetUI("ObjOperateFrameAutoGen")
  if not (objOperateFrame and objOperateFrame.ctrl) or not objOperateFrame.ctrl.view then
    return
  end
  objOperateFrame.ctrl.view:SetEditBtnVisible(editBtnVisible)
end

function SceneEditorUIInterface:HideObjOperateFrame()
  GetInst("MiniUIManager"):HideUI("ObjOperateFrameAutoGen")
end

function SceneEditorUIInterface:RegTouchLongCallBack(callBack, interval, touchDelay)
  interval = interval or 0.01
  touchDelay = touchDelay or 0.02
  
  local function tickTime(tmpCallBack)
    local step = 0.3
    local baseStep = 0.3
    local minStep = 0.08
    local preTime = 0
    local totalTime = 0
    local timeSub = 0
    local endFlg = false
    return function()
      totalTime = totalTime + interval
      if not endFlg then
        timeSub = 1 - math.cos(totalTime / 2 * math.pi * 0.5)
        step = baseStep * (1 - timeSub)
      end
      if step < minStep then
        endFlg = true
        step = minStep
      end
      if totalTime - preTime < step then
        return
      end
      preTime = totalTime
      tmpCallBack()
    end
  end
  
  return GetInst("MiniUIScheduler"):regGloabel(tickTime(callBack), interval, 8600000, touchDelay)
end

function SceneEditorUIInterface:ChangeUGCGameModel()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.change_game_to_run)
  elseif UGCModeMgr and UGCModeMgr:IsRunning() then
    EditorBackBtn_OnClick()
  end
end

function SceneEditorUIInterface:IsSceneEditorDevelopMode()
  local mainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
  if mainFrame and mainFrame.IsDevelopMode then
    return mainFrame:IsDevelopMode()
  end
end

function SceneEditorUIInterface:HideBagByModel()
  local gameType = GetInst("SceneEditorUIDataCenter"):GetGameType()
  if gameType == 1 then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_shortcut, true)
  elseif gameType == 2 then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_shortcut, false)
  elseif gameType == 3 then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_resource_shortcut, false)
  end
end

function SceneEditorUIInterface:ShowBagByModel()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.recover_resource_shortcut)
end

function SceneEditorObjOperateFrameVisible(visible, choiceType, choiceId, customScale)
end

function SceneEditorCmdOperate(cmdType, cmdIdx)
  local function func()
    local cmd = ClassList.SceneEditorCmdBlockOp.new({cmdType = cmdType, cmdIdx = cmdIdx})
    
    GetInst("SceneEditorCmdManager"):AddCmd(cmd)
  end
  
  local ok, msg = pcall(func)
  if not ok then
    print("SceneEditorPlaceBlock error:", msg)
  end
end

function SceneEditorToolModeChanged()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.ugc_tool_mode_changed)
end

function SceneEditorSetMousePickItemTextShadow(r, g, b, isShadow)
  local mousePickItem = getglobal("MousePickItemCount")
  if mousePickItem then
    mousePickItem:SetShadowColor(r, g, b)
    if isShadow then
      mousePickItem:SetFontStyle(1)
    else
      mousePickItem:SetFontStyle(0)
    end
  end
end

function SceneEditorClickObject(blockId)
  pcall(function()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_click_scene_object, {blockId = blockId})
  end)
end

function SceneEditorChooseStandReport(cID, oID, event, clickType)
  local sceneID = "5003"
  local owid = G_GetFromMapid()
  local eventTb = {cid = 0}
  if owid then
    eventTb.cid = tostring(owid)
  end
  eventTb.standby1 = clickType
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function SceneEditorClearCmd()
  GetInst("SceneEditorCmdManager"):ClearBlockCmd()
end

function UpdateObjInspectorFrame(choiceType, choiceId, mapId, frameVisible, needShrink, objId, blockData)
  if GetInst("SceneTreeInterface") then
    GetInst("SceneTreeInterface"):LeaveBindState()
  end
  objId = tonumber(objId)
  if choiceType == "emptyNode" or choiceType == "comboNode" or choiceType == "multiNode" then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_scenenode_inspector, {
      choiceType = choiceType,
      choiceId = choiceId,
      mapId = mapId,
      frameVisible = frameVisible,
      needShrink = needShrink,
      objId = objId,
      blockData = blockData
    })
  elseif GetInst("SceneTreeInterface"):GetComponentUIVisible() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_scenenode_inspector)
    GetInst("SceneTreeInterface"):OnEntityInspectorHide()
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.change_obj_inspector, {
    choiceType = choiceType,
    choiceId = choiceId,
    mapId = mapId,
    frameVisible = frameVisible,
    needShrink = needShrink,
    objId = objId,
    blockData = blockData
  })
  if frameVisible then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_obj_inspector, {
      choiceType = choiceType,
      choiceId = choiceId,
      mapId = mapId,
      needShrink = needShrink,
      objId = objId,
      blockData = blockData
    })
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.hide_obj_inspector)
    if GetInst("MiniUIManager"):IsShown("DisplayBoardMainAutoGen") then
      GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
    end
  end
  if choiceType ~= "none" and choiceType ~= "" then
    SceneEditorUIInterface:ShowObjOperateFrame(false, choiceType, choiceId, tonumber(objId))
  else
    SceneEditorUIInterface:HideObjOperateFrame()
  end
  local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
  msgHandler:dispatcher(SceneTreeDefine.common.select_changed, {objId = objId, choiceType = choiceType})
end

function SceneEditorGameTypeChanged(gameType)
  if gameType == UGCGAMETYPE_BUILD then
    if ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().setToolMode then
      ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_NULL)
    end
    if MapEditBrushMgr and MapEditBrushMgr.SetIsStartEdit then
      MapEditBrushMgr:SetIsStartEdit(false)
    end
  else
    local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
    if ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().setToolMode then
      if tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES then
        ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_PLACEBLOCK)
      elseif tabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
        ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_SELECTSINGLE)
      end
    end
    CloseSpecailItemView(UGCSPECIALITEM_TREE)
  end
end

function SceneEditorGoToObj(uuid)
  GetInst("WorldObjDataManager"):SetCuritemSelectObj({uuid = uuid}, false)
end

function SceneEditorMultipleModeChanged(isMultiple)
  if isMultiple then
    SceneEditorShowCenterTip(GetS(300307), false, nil, true)
  end
end

local _centerTip, _centerTipCallback, _updateHandle

function SceneEditorShowCenterTip(content, bShowQtn, callback, bFadeOut)
  if not _centerTip then
    _centerTip = Window:create()
    _centerTip:retain()
    UIPackage:addPackage("miniui/miniworld/ugc_sceneeditor")
    _centerTip:setContentPane(UIPackage:createObject("ugc_sceneeditor", "TipFrame"))
    _centerTip:center()
    _centerTip:SetFrameLevel(FrameLevelDef.HIGH.ugcConfirmTip)
    _centerTip:SetFrameStrata(FrameLevelDef.HIGH.Strata)
    local pane = _centerTip:getContentPane()
    if pane then
      local tipBtn = pane:getChild("btn")
      GetInst("MiniUIEventDispatcher"):addEventListener(tipBtn, UIEventType_Click, function(obj, content)
        if _centerTipCallback then
          _centerTipCallback()
          _centerTipCallback = nil
        end
      end)
    end
    GetInst("MiniUIEventDispatcher"):addEventListener(_centerTip, UIEventType_Exit, function(obj, context)
      SceneEditorCenterTipUnRegisterUpdate()
    end)
  end
  if _centerTip then
    _centerTip:center()
    local pane = _centerTip:getContentPane()
    if pane then
      pane:setPosition(0, -GRoot:getInstance():getSize().height / 2 + _centerTip:getHeight() / 2 + 112)
      local tipTxt = pane:getChild("txt")
      tipTxt:setText(content or "")
      local controller = pane:getController("c1")
      if controller then
        if bShowQtn then
          controller:setSelectedIndex(1)
          _centerTipCallback = callback
        else
          controller:setSelectedIndex(0)
          _centerTipCallback = nil
        end
      end
      if bFadeOut == true then
        SceneEditorCenterTipRegisterUpdate(pane)
      else
        SceneEditorCenterTipUnRegisterUpdate()
        pane:setVisible(true)
        pane:setAlpha(1)
      end
      GRoot:getInstance():showWindow(_centerTip)
    end
  end
end

function SceneEditorShowCenterCancelMultiTip()
  SceneEditorShowCenterTip(GetS(307076), false, nil, true)
end

function SceneEditorHideCenterTip()
  if _centerTip then
    GRoot:getInstance():hideWindow(_centerTip)
  end
end

function SceneEditorRemoveCenterTip()
  if _centerTip then
    GRoot:getInstance():hideWindowImmediately(_centerTip)
    _centerTip:release()
    _centerTip = nil
  end
end

function SceneEditorShowUploadPicMask()
  local _uploadMask = GRoot:getInstance():getChild("uploadMask")
  if not _uploadMask then
    UIPackage:addPackage("miniui/miniworld/UIEditor")
    _uploadMask = UIPackage:createObject("UIEditor", "uploadMaskComp")
    _uploadMask:setName("uploadMask")
    _uploadMask:SetFrameLevel(9100)
    _uploadMask:SetFrameStrata(FS_HIGH)
    local grootInst = GRoot:getInstance()
    grootInst:addChild(_uploadMask)
    _uploadMask:makeFullScreen()
  end
  if _uploadMask then
    _uploadMask:setVisible(true)
  end
end

function SceneEditorHideUploadPicMask()
  local _uploadMask = GRoot:getInstance():getChild("uploadMask")
  if _uploadMask then
    _uploadMask:setVisible(false)
  end
end

function SceneEditorRemoveUploadPicMask()
  local _uploadMask = GRoot:getInstance():getChild("uploadMask")
  if _uploadMask then
    _uploadMask:setVisible(false)
    GRoot:getInstance():removeChild(_uploadMask)
    _uploadMask = nil
  end
end

function SceneEditorCenterTipRegisterUpdate(pane)
  SceneEditorCenterTipUnRegisterUpdate()
  local time = 0
  local aphpa = 1
  pane:setVisible(true)
  pane:setAlpha(aphpa)
  _updateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    time = time + 0.05
    if 3 <= time then
      aphpa = aphpa - 0.1
      if aphpa <= 0 then
        pane:setVisible(false)
        _centerTipCallback = nil
        SceneEditorCenterTipUnRegisterUpdate()
      else
        pane:setAlpha(aphpa)
      end
    end
  end, 0.05, 100, 0.05, false)
end

function SceneEditorCenterTipUnRegisterUpdate()
  if _updateHandle then
    GetInst("MiniUIScheduler"):unreg(_updateHandle)
  end
  _updateHandle = nil
end

local _previewTip, _updateHandle2

function SceneEditorShowPreviewTip()
  if not _previewTip then
    _previewTip = Window:create()
    _previewTip:retain()
    _previewTip:setContentPane(UIPackage:createObject("ugc_sceneeditor", "SceneEditorPreviewTip"))
    _previewTip:makeFullScreen()
    _previewTip:SetFrameLevel(1000)
    _previewTip:SetFrameStrata(FS_MEDIUM)
    _previewTip:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    _previewTip:center()
    local pane = _previewTip:getContentPane()
    local tipBtn = pane:getChild("btn")
    GetInst("MiniUIEventDispatcher"):addEventListener(tipBtn, UIEventType_Click, function(obj, content)
      SceneEditorShowPlaymodeDescription()
    end)
    GRoot:getInstance():showWindow(_previewTip)
  end
  if _previewTip then
    local pane = _previewTip:getContentPane()
    pane:setVisible(true)
    pane:setAlpha(1)
    SceneEditorPreviewTipRegisterUpdate(pane)
    local desc = pane:getChild("n2")
    if desc then
      desc:setText(GetS(300337))
      
      local function getRuleOptionID(ruleId)
        if CurWorld ~= nil then
          local opID, value = 0, 0
          opID, value = CurWorld:getRuleOptionID(ruleId, opID, value)
          return opID
        end
        return 0
      end
      
      local value = getRuleOptionID(23)
      if value == 1 then
        desc:setText(GetS(300337))
      elseif value == 2 then
        desc:setText(GetS(300338))
      end
    end
  end
end

function SceneEditorRemovePreviewTip()
  if _previewTip then
    GRoot:getInstance():hideWindowImmediately(_previewTip)
    _previewTip = nil
  end
end

function SceneEditorPreviewTipRegisterUpdate(pane)
  SceneEditorPreviewTipUnRegisterUpdate()
  local time = 0
  local aphpa = 1
  pane:setVisible(true)
  pane:setAlpha(aphpa)
  _updateHandle2 = GetInst("MiniUIScheduler"):regGloabel(function()
    time = time + 0.05
    if 3 <= time then
      aphpa = aphpa - 0.1
      if aphpa <= 0 then
        pane:setVisible(false)
        SceneEditorPreviewTipUnRegisterUpdate()
      else
        pane:setAlpha(aphpa)
      end
    end
  end, 0.05, 100, 0.05, false)
end

function SceneEditorPreviewTipUnRegisterUpdate()
  if _updateHandle2 then
    GetInst("MiniUIScheduler"):unreg(_updateHandle2)
  end
  _updateHandle2 = nil
end

local _description

function SceneEditorShowPlaymodeDescription()
  if not _description then
    _description = Window:create()
    _description:retain()
    _description:setContentPane(UIPackage:createObject("ugc_sceneeditor", "SceneEditorPreviewDesc"))
    _description:makeFullScreen()
    _description:SetFrameLevel(1000)
    _description:SetFrameStrata(FS_MEDIUM)
    _description:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    _description:center()
    local pane = _description:getContentPane()
    local descNode = pane:getChild("n0")
    if descNode then
      local descTitle = descNode:getChild("title")
      if descTitle then
        descTitle:setText(GetS(300316))
      end
      local descRichtext = descNode:getChild("desc")
      if descRichtext then
        descRichtext:setText(GetS(300313))
      end
      local descCloseBtn = descNode:getChild("closeBtn")
      GetInst("MiniUIEventDispatcher"):addEventListener(descCloseBtn, UIEventType_Click, function(obj, content)
        SceneEditorRemovePlaymodeDescription()
      end)
    end
  end
  if _description then
    GRoot:getInstance():showWindow(_description)
  end
end

function SceneEditorRemovePlaymodeDescription()
  if _description then
    GRoot:getInstance():hideWindowImmediately(_description)
    _description = nil
  end
end

local _gesture

function SceneEditorShowGesture(index)
  if not _gesture then
    _gesture = Window:create()
    _gesture:retain()
  end
  if _gesture then
    _gesture:setContentPane(UIPackage:createObject("ugc_sceneeditor", "gesture" .. tostring(index)))
    _gesture:center()
    _gesture:SetFrameLevel(100)
    _gesture:SetFrameStrata(FS_MEDIUM)
    GRoot:getInstance():showWindow(_gesture)
  end
end

function SceneEditorHideGesture()
  if _gesture then
    GRoot:getInstance():hideWindow(_gesture)
  end
end

function SceneEditorRemoveGesture()
  if _gesture then
    GRoot:getInstance():hideWindowImmediately(_gesture)
    _gesture = nil
  end
end

function SceneEditorGetCreatureConfig()
  return 1, 0, 0, false
end

local b_notHide = false

function SetNotHideSceneEditorCenterTip()
  b_notHide = true
end

function NotifyWorldObjCreate(operate, type, uuid, templateid)
  if 2 < type then
    local tType = type - 2
    if tType ~= SceneEditorUIDef.OBJTYPE.DROP then
      if type == 99 then
        tType = type
      end
      if operate == 0 then
        GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Delete", "click", {standby2 = tType})
      elseif operate == 1 then
        if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
          GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJ_NODELIST_CARD", "New", "click", {standby1 = templateid, standby2 = tType})
        else
          GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECTLIST_CARD", "New", "click", {standby1 = templateid, standby2 = tType})
        end
      elseif operate == 3 then
      elseif operate == 2 then
        GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Copy", "click", {standby2 = tType})
      end
    end
  end
  if 1 < type or type == -1 then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
    if ctrl then
      ctrl:RefreshObjList()
    end
    if (GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() or GetInst("SceneEditorUIDataCenter"):GetIsSceneTreeMode()) and operate == 1 then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.quit_objplace_mode, {
        operate = operate,
        type = type,
        uuid = uuid
      })
    end
  end
  if b_notHide then
    b_notHide = false
  else
    SceneEditorHideCenterTip()
  end
end

function SceneEditorGetAreaDefaultSize()
  return 3, 3
end

function SceneEditorIsBlockID(itemid)
  local bit = require("bit")
  if itemid and 0 < itemid and itemid < 4096 or 90001 <= itemid and itemid <= bit.lshift(1, 19) - 1 then
    return true
  end
  return false
end

function SceneEditorNotifyRemoveCmd(cmdType, index)
  GetInst("SceneEditorCmdManager"):NotifyRemoveCmd(cmdType, index)
end

function UGCGameModeChanged(gameMode)
  if gameMode == UGCMODETYPE_RUN then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.rockerbtn_changed_type, SceneEditorUIDef.ROCKER_POS_TYPE.DEFAULT)
  end
end

function GetScaleEqually(objId)
  if not objId then
    return false
  end
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName("Transform")
    if component then
      local property = component:GetProperty("scaleSwitch")
      if property then
        return property.value
      end
    end
  end
  return false
end

function SceneEditorRefreshCoordType()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Refresh_Operate_Type)
end

function SceneEditorTouchCoordBegin(coordType)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Refresh_Operate_Axle_Type, {coordType = coordType})
end
