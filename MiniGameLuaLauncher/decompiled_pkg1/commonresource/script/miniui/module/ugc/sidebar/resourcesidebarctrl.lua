local ResourceSidebarCtrl = Class("ResourceSidebarCtrl", ClassList.UIBaseCtrl)

function ResourceSidebarCtrl:Create(param)
  return ClassList.ResourceSidebarCtrl.new(param)
end

function ResourceSidebarCtrl:Init(param)
  self.super:Init(param)
end

function ResourceSidebarCtrl:Start()
  self:RegisterEvents()
end

function ResourceSidebarCtrl:Refresh()
  GetInst("ResourceLibDataManager"):LoadData()
  self.model:DisSelecting()
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.view.widgets.resFrame
  if not self.resComponent then
    self.resComponent = ClassList.ResourceSidebarResListNode.new(param)
  end
  param.root = self.view.widgets.objFrame
  if not self.objComponent then
    self.objComponent = ClassList.ResourceSidebarObjListNode.new(param)
    self.objComponent:SetObjFilterPanel(self.view.widgets.objFilterPanel)
  end
  param.root = self.view.widgets.moreFrame
  if not self.moreComponent then
    self.moreComponent = ClassList.ResourceSidebarMoreFrameNode.new(param)
  end
  param.root = self.view.widgets.playFrame
  if not self.playComponent then
    self.playComponent = ClassList.ResourceSidebarPlayFrameNode.new(param)
  end
  param.root = self.view.widgets.addModel
  if not self.addModelComponent then
    self.addModelComponent = ClassList.ResourceSidebarAddModel.new(param)
  end
  if self.addModelComponent then
    self.addModelComponent:Refresh()
  end
  GetInst("UGCCommon"):HotFixMvcClass("ObjectComponentList")
  GetInst("UGCCommon"):HotFixMvcClass("PrefabOperateListDialog")
  param.root = self.view.widgets.paramFrame
  if not self.paramFrame then
    self.paramFrame = ClassList.ObjectComponentList.new(self.view.widgets.paramFrame)
    self.paramFrame:Start()
  end
  self.paramFrame:Refresh()
  local searchParam = {
    ctrl = self,
    view = self.view,
    mask = self.view.widgets.mask,
    model = self.model
  }
  if not self.searchPanelNode then
    self.searchPanelNode = ClassList.ResourceSidebarSearch.new(searchParam)
  else
    self.searchPanelNode:Init(searchParam)
  end
  param.root = self.view.widgets.componentSelector
  if not self.componentSelector then
    self.componentSelector = ClassList.ResourceSidebarComponentSelector.new(param)
  end
  param.root = self.view.widgets.componentSearch
  if not self.componentSearch then
    self.componentSearch = ClassList.ResourceSidebarComponentSearch.new(param)
  end
  param.root = self.view.widgets.paramSelector
  self.view.widgets.paramSelector:setVisible(false)
  if not self.paramSelector then
    self.paramSelector = {}
    self.paramSelector.ctrl = ClassList.RSParamSelectorMainCtrl.new(param)
    self.paramSelector.view = ClassList.RSParamSelectorMainView.new(param)
    self.paramSelector.model = ClassList.RSParamSelectorMainModel.new(param)
    self.paramSelector.ctrl.model = self.paramSelector.model
    self.paramSelector.ctrl.view = self.paramSelector.view
    self.paramSelector.ctrl:Start()
  end
  local inPlayView = GetInst("SceneEditorUIDataCenter"):GetInPlayView()
  local inComingParam = self.model:GetIncomingParam()
  if inPlayView then
    self:RefreshCurTabUI(SceneEditorUIDef.MAIN_TAB.TYPE_PLAY)
  elseif inComingParam and inComingParam.blockState then
    local state = inComingParam.blockState
    GetInst("ResourceLibDataManager"):ChangeCheckBlockState(state)
    self.mode:SetSelectingCallBack(inComingParam.callback)
  elseif inComingParam and inComingParam.fromCode then
    GetInst("WorldObjDataManager"):SetGotoView(inComingParam.type)
    self.model:SetCurTypeId(inComingParam.type)
    self:RefreshCurTabUI(SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT)
  else
    GetInst("ResourceLibDataManager"):ChangeCheckBlockState(false)
    GetInst("WorldObjDataManager"):SetGotoView(nil)
  end
end

function ResourceSidebarCtrl:Reset()
  self:CancelTubesState()
  self.model:ResetData()
  if self.searchPanelNode then
    self.searchPanelNode:OnRemove()
  end
  if self.addModelComponent then
    self.addModelComponent:Reset()
  end
  if self.playComponent then
    self.playComponent:Reset()
  end
  if self.componentSelector then
    self.componentSelector:Reset()
  end
  if self.componentSearch then
    self.componentSearch:Reset()
  end
  if self.paramSelector and self.paramSelector.ctrl then
    self.paramSelector.ctrl:OnReset()
  end
  self:OnMaskBtnClick()
  if self.paramFrame and self.paramFrame.Reset then
    self.paramFrame:Reset()
  end
  GetInst("ComDiaLogMgr"):CloseUI(param)
end

function ResourceSidebarCtrl:onRemove()
  self:UnRegisterEvents()
  if self.objComponent then
    self.objComponent:OnRemove()
  end
  if self.playComponent then
    self.playComponent:OnRemove()
  end
  if self.componentSelector then
    self.componentSelector:OnRemove()
  end
  if self.componentSearch then
    self.componentSearch:OnRemove()
  end
  if self.paramSelector and self.paramSelector.ctrl then
    self.paramSelector.ctrl:OnRemove()
  end
  if self.paramFrame then
    self.paramFrame:OnRemove()
  end
end

function ResourceSidebarCtrl:TubesBtnClickItem()
  local tubesStatus = not self.model:GetTubesStatus()
  self:SetTubesState(tubesStatus)
  local m_CurGame = ClientGameMgr:getCurGame()
  if m_CurGame then
    m_CurGame:setTubesEnable(tubesStatus)
  end
  if tubesStatus then
    if self.resComponent then
      self.resComponent:RefreshController(1)
    end
  elseif self.resComponent then
    self.resComponent:RefreshController(0)
  end
  if self.model:IsSelectingMode() then
    if tubesStatus then
      self.view:HideBGMask()
    else
      self.view:ShowBGMask()
    end
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_LIBRARY", "Sucker", "click")
end

function ResourceSidebarCtrl:SetResListShrink(bShrink)
  if bShrink == true then
    if self.resComponent then
      self.resComponent:RefreshController(1)
    end
  elseif bShrink == false and self.resComponent then
    self.resComponent:RefreshController(0)
  end
end

function ResourceSidebarCtrl:SearchBtnClickItem(obj, context)
  GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_LIBRARY", "SearchButton", "click")
  self:OnShowSearchFrame()
end

function ResourceSidebarCtrl:BagBtnBtnClickItem(obj, context)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool)
  GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_LIBRARY", "Repository", "click")
end

function ResourceSidebarCtrl:OpenTriggerObjMenu(param)
  self.view:ShowObjMenu(param)
  self.view:ShowMask()
  GetInst("WorldObjDataManager"):SetCurMenuSelectObj(param.data)
end

function ResourceSidebarCtrl:OpenTriggerComponentMenu(param)
  self.view:ShowComponentMenu(param)
  self.view:ShowMask()
  GetInst("WorldObjDataManager"):SetComponentMenuData(param.data)
end

function ResourceSidebarCtrl:DeleteComponent()
  self.view:CloseComponentMenu()
  self.view:HideMask()
  local componentData = GetInst("WorldObjDataManager"):GetComponentMenuData()
  if componentData and componentData.objId and componentData.componentId then
    local curCmd = ClassList.SceneTreeCmdComponentRemove.new({
      objId = componentData.objId,
      componentId = componentData.componentId
    })
    GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
    GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_CARD", "DelComp", "click", {
      standby1 = componentData.componentId
    })
  end
  GetInst("WorldObjDataManager"):SetComponentMenuData(nil)
end

function ResourceSidebarCtrl:MenuRenameTriggerObj()
  local selectNode = self.model:GetObjSelectNode()
  if selectNode then
    self.model:SetObjOptionNode(selectNode)
  end
  self.view:CloseObjMenu()
  self.view:HideMask()
  local param = {
    midCallback = function(str)
      str = string.gsub(str, "^%s*(.-)%s*$", "%1")
      if str and type(str) == "string" and str ~= "" then
        local data = GetInst("WorldObjDataManager"):TriggerObjRename(str)
        if data then
          self.model:RefreshTriggerObjName(data)
          if self.objComponent then
            self.objComponent:ObjRename(data)
            if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
              local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
              msgHandler:dispatcher(SceneTreeDefine.common.rename_node)
            end
          end
        end
      end
    end,
    showText = ""
  }
  local objNode = GetInst("WorldObjDataManager"):GetCurMenuSelectObj()
  if objNode and objNode.resourceName then
    param.showText = objNode.resourceName
  end
  GetInst("ComDiaLogMgr"):ShowInputDialog(param)
end

function ResourceSidebarCtrl:MenuModifyTriggerObj()
  self.model:SetObjSelectNode(nil)
  GetInst("WorldObjDataManager"):TriggerObjModify()
  self.view:CloseObjMenu()
end

function ResourceSidebarCtrl:MenuCopyTriggerObj()
  local param = GetInst("WorldObjDataManager"):GetCurMenuSelectObj() or {}
  param.type = param.menuType == 7 and "emptyNode" or "none"
  param.fromMenu = true
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_copy, param)
end

function ResourceSidebarCtrl:MenuCopyTriggerObjID()
  local param = GetInst("WorldObjDataManager"):GetCurMenuSelectObj()
  param.type = param.menuType == 7 and "emptyNode" or "none"
  if param and param.uuid then
    local str = tostring(param.uuid)
    if str and str ~= "" then
      GetClientInfo():clickCopy(str)
      ShowGameTipsWithoutFilter(GetS(13061) .. str, 3)
    end
  end
end

function ResourceSidebarCtrl:MenuDeleteTriggerObj()
  self.view:CloseObjMenu()
  local obj = GetInst("WorldObjDataManager"):TriggerObjDelete()
  self.model:SetObjSelectNode(nil)
  self.model:SetObjOptionNode(nil)
  self:OnMaskBtnClick()
  self:RefreshObjList()
end

function ResourceSidebarCtrl:RenameViewClose(sure)
  if sure then
    local str = self.view:GetTextRenameViewEditBox()
    local data = GetInst("WorldObjDataManager"):TriggerObjRename(str)
    self.model:RefreshTriggerObjName(data)
    self.objComponent:ObjRename(data)
    if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
      local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
      msgHandler:dispatcher(SceneTreeDefine.common.rename_node)
    end
  end
  self.view:CloseRenameView()
  self:OnMaskBtnClick()
end

function ResourceSidebarCtrl:TriggerObjNewClick()
  local type = self.model:GetCurTypeId()
  if type == 3 then
    LivingToolMgr:setSelectType(TOOL_SELECT_TYPE_MOD)
    
    local function callback(ID)
      LivingToolMgr:setSelectObjIDFromMod(ID)
      LivingToolMgr:ClearPreviewMobVisible()
      SceneEditorShowCenterTip(GetS(300309), false, nil, true)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_show_gesture, SceneEditorUIDef.GESTURE.OBJCREATURE)
    end
    
    local param = {}
    local useLibrary = 4
    param.useLibrary = useLibrary
    param.callback = callback
    param.sstype = {modpacketid = "", modlib = false}
    GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
    LivingToolMgr:cancelSelect()
  end
  GetInst("WorldObjDataManager"):CreateTriggerObj(type)
  self:RefreshObjList()
  SceneEditorShowCenterTip(GetS(300309), false, nil, false)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_show_gesture, SceneEditorUIDef.GESTURE.OBJPOSITION)
end

function ResourceSidebarCtrl:ShowCenterTip(data)
  SceneEditorShowCenterTip(data.resourceName, true, function()
    SetMTipsInfo(-1, "", false, data.resourceID)
    getglobal("MItemTipsFrameCloseBtn"):Show()
  end, true)
end

function ResourceSidebarCtrl:JumpToTubesRes(firstClassify, secondClassify, resourceID, bShowTip)
  if self.model:IsSelectingMode() then
    self.model:SetSelectingId(resourceID)
    self.isSelectingTubes = true
  end
  if self.model:IsNewSelectingMode() then
    self.model:SetSelectingId(resourceID)
    local callback = self.model:GetSelectingCallback()
    if callback and resourceID then
      callback(resourceID)
    end
  end
  if self.resComponent then
    self.resComponent:JumpToTubesRes(firstClassify, secondClassify, resourceID, bShowTip)
  end
end

function ResourceSidebarCtrl:OnTubesClickUp()
  if self.model:IsSelectingMode() and self.isSelectingTubes then
    self.view:ShowBGMask()
    self.isSelectingTubes = false
  end
end

function ResourceSidebarCtrl:CancelTubesState()
  local m_CurGame = ClientGameMgr:getCurGame()
  if m_CurGame then
    self:SetTubesState(false)
    m_CurGame:setTubesEnable(false)
  end
end

function ResourceSidebarCtrl:SetTubesState(state)
  self.model:SetTubesStatus(state)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_tubesstate_changed, state)
  if state then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_show_gesture, SceneEditorUIDef.GESTURE.TUBES)
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_hide_gesture)
  end
end

function ResourceSidebarCtrl:GetEvents()
  local events = {
    [SceneEditorUIDef.common.update_sidebar_item] = function(...)
      self:UpdateItemData()
    end,
    [SceneEditorUIDef.common.close_resource_pool] = function(...)
      self.model:SetBagStatus(false)
      if self.resComponent then
        self.resComponent:RefreshBagBtn(false)
      end
    end,
    [SceneEditorUIDef.common.open_model_introduction] = function(eventName, param)
      self:OnJumpToModelTool(param.id)
    end,
    [SceneEditorUIDef.common.sidebar_cancel_tubesstate] = function(...)
      self:CancelTubesState()
    end,
    [SceneEditorUIDef.common.sidebar_click_tubesstate] = function(...)
      self:TubesBtnClickItem()
    end,
    [SceneEditorUIDef.common.sidebar_tubesstate_changed] = function(eventName, param)
      if self.resComponent then
        self.resComponent:RefreshTubesState(param)
      end
    end,
    [SceneEditorUIDef.common.sidebar_click_search] = function(...)
      self:SearchBtnClickItem()
      self.model:SetSearchStatus(true)
      if self.resComponent then
        self.resComponent:RefreshSearchBtn(true)
      end
    end,
    [SceneEditorUIDef.common.sidebar_click_bag] = function(...)
      self:BagBtnBtnClickItem()
      self.model:SetBagStatus(true)
      if self.resComponent then
        self.resComponent:RefreshBagBtn(true)
      end
    end,
    [SceneEditorUIDef.common.switch_scene_ugc_mode] = function(eventName, param)
    end,
    [SceneEditorUIDef.common.switch_game_type_ok] = function(evetName, param)
      self.model:DisSelecting()
      local inPlayView = GetInst("SceneEditorUIDataCenter"):GetInPlayView()
      local gameType = param or GetInst("SceneEditorUIDataCenter"):GetGameType()
      if inPlayView then
        self:RefreshCurTabUI(SceneEditorUIDef.MAIN_TAB.TYPE_PLAY)
      elseif gameType == SceneEditorUIDef.GAME_TYPE.OBJECT then
        if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
          self:HideAllFrame()
        else
          self:RefreshCurTabUI(SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT)
          local mainframeCtrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
          if mainframeCtrl and mainframeCtrl.view and mainframeCtrl.view.SetRevokeBtnVisible then
            mainframeCtrl.view:SetRevokeBtnVisible(false)
          end
        end
      elseif gameType == SceneEditorUIDef.GAME_TYPE.CREATE then
        self:HideAllFrame()
      end
    end,
    [SceneEditorUIDef.common.sidebar_select_typeid] = function(eventName, param)
      if param.isNew then
        if type(param.isFilterItem) == "boolean" and param.isFilterItem then
          GetInst("ResourceLibDataManager"):ChangeCheckBlockState(true)
        else
          GetInst("ResourceLibDataManager"):ChangeCheckBlockState(false)
        end
        self:RefreshFrame(param.type)
        if type(param.callback) == "function" then
          self.model:SetNewSelecting(param.callback)
        end
        if type(param.selectId) == "number" and param.selectId > 0 then
          self.model:SetSelectingId(param.selectId)
          local secondClassify, firstClassify = GetInst("ResourceLibDataManager"):GetSecondClassifyByResourceID(param.selectId, 1)
          if param.firstClassify ~= nil then
            firstClassify = param.firstClassify
          end
          if param.secondClassify ~= nil then
            secondClassify = param.secondClassify
          end
          if self.resComponent then
            self.resComponent:JumpToTubesRes(firstClassify, secondClassify, param.selectId)
          end
        end
        if self.resComponent and type(param.delBtnVisible) == "boolean" then
          self.resComponent:UpdateDeleteBtnVisible(param.delBtnVisible)
        end
        if self.resComponent and type(param.sidebarShrink) == "boolean" then
          self.resComponent:SetSidebarShrink(param.sidebarShrink)
        end
        return
      end
      self.model:DisSelecting()
      if type(param.isFilterItem) == "boolean" and param.isFilterItem then
        GetInst("ResourceLibDataManager"):ChangeCheckBlockState(true)
      end
      if type(param.selectId) == "number" and param.selectId > 0 then
        self.model:SetSelectingId(param.selectId)
        local secondClassify, firstClassify = GetInst("ResourceLibDataManager"):GetSecondClassifyByResourceID(param.selectId, 1)
        if self.resComponent then
          self.resComponent:JumpToTubesRes(firstClassify, secondClassify, param.selectId)
        end
      end
      if param.type == SceneEditorUIDef.FUNCTION_BTN.BUILD then
        self:RefreshFrame(param.type)
      else
        self:HideAllFrame()
      end
      if type(param.delBtnVisible) == "boolean" then
        self.resComponent:UpdateDeleteBtnVisible(param.delBtnVisible)
      end
    end,
    [SceneEditorUIDef.common.sidebar_show_mask] = function(eventName, param)
      self.view:ShowMask()
    end,
    [SceneEditorUIDef.common.sidebar_open_objmenu] = function(eventName, param)
      self:OpenTriggerObjMenu(param)
    end,
    [SceneEditorUIDef.common.Sidebar_Open_Component_Menu] = function(eventName, param)
      self:OpenTriggerComponentMenu(param)
    end,
    [SceneEditorUIDef.common.Notify_Component_Delete] = function(eventName, param)
      self:DeleteComponent()
    end,
    [SceneEditorUIDef.common.sidebar_objmenu_rename] = function(...)
      self:MenuRenameTriggerObj()
    end,
    [SceneEditorUIDef.common.sidebar_objmenu_modify] = function(...)
      self:MenuModifyTriggerObj()
    end,
    [SceneEditorUIDef.common.sidebar_objmenu_copy] = function(...)
      self:MenuCopyTriggerObj()
      self.view:HideMask()
      self.view:CloseObjMenu()
    end,
    [SceneEditorUIDef.common.sidebar_objmenu_copyid] = function(...)
      self:MenuCopyTriggerObjID()
      self.view:HideMask()
      self.view:CloseObjMenu()
    end,
    [SceneEditorUIDef.common.sidebar_objmenu_delete] = function(...)
      self:MenuDeleteTriggerObj()
    end,
    [SceneEditorUIDef.common.sidebar_rename_close] = function(eventName, param)
      self:RenameViewClose(param)
    end,
    [SceneEditorUIDef.common.sidebar_trigger_new] = function(...)
      self:TriggerObjNewClick()
    end,
    [SceneEditorUIDef.common.mainframe_revoke_changed] = function(eventName, param)
      if self.resComponent then
        self.resComponent:SetRevokeBtnEnabled(param)
      end
      if self.objComponent then
        self.objComponent:SetRevokeBtnEnabled(param)
      end
    end,
    [SceneEditorUIDef.common.open_obj_inspector] = function(eventName, params)
      self:ShowObjInpectorBtn(params)
    end,
    [SceneEditorUIDef.common.hide_obj_inspector] = function()
      self:HideObjInpectorView()
    end,
    [SceneEditorUIDef.common.change_obj_inspector] = function(eventName, params)
      self:ChangeObjInpector(params)
    end,
    [SceneEditorUIDef.common.mainframe_bgmask_click] = function()
      self:OnBGMaskBtnClick()
    end,
    [SceneEditorUIDef.common.open_displayboard_view] = function()
      local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
      if curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
        self:HideAllFrame()
      end
    end,
    [SceneEditorUIDef.common.close_displayboard_view] = function()
      local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
      if curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
        self.view:ShowFrame(curTabId)
        self:RefreshObjList()
        self:OnMaskBtnClick()
      end
    end,
    [SceneEditorUIDef.common.sidebar_enter_objplace_mode] = function(eventName, params)
      self.view:ShowFrame(SceneEditorUIDef.MAIN_TAB.TYPE_RES)
      if params and params.from == SceneEditorUIDef.PLAY_OBJMODE_FROM.OBJLIST_SCENETREE then
        GetInst("SceneEditorUIDataCenter"):SetTabId(SceneEditorUIDef.MAIN_TAB.BASE_NODE)
      else
        GetInst("SceneEditorUIDataCenter"):SetTabId(SceneEditorUIDef.MAIN_TAB.OBJ_PLACE)
      end
      if params and params.selectTabIndex then
        self.model:SetCurTypeId(params.selectTabIndex)
        self.model:ClearCurStyleId()
      end
      self:RefreshResList()
    end,
    [SceneEditorUIDef.common.sidebar_enter_objselect_mode] = function(eventName, params)
      if params and not params.isFromObjPlayMode then
        self.model:SaveTmpObjPlaySelectId()
      end
      self.view:ShowFrame(SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT)
      if self.objComponent then
        self.objComponent:Refresh()
      end
    end,
    [SceneEditorUIDef.common.sidebar_quit_objselect_mode] = function(eventName, params)
      self.model:RecoveryObjPlaySelectId()
    end,
    [SceneEditorUIDef.common.SCREEN_SIZE_CHANGE] = function(eventName, params)
      if self.objComponent then
        self.objComponent:ResetPos()
      end
    end,
    [SceneEditorUIDef.common.delete_operate_refresh_view] = function(eventName, params)
      if self.resComponent then
        self.resComponent:OnDeleteBtnDown(true)
      end
    end,
    [SceneEditorUIDef.common.set_sidebar_delete_btn_visible] = function(eventName, params)
      if not params then
        return
      end
      if type(params.visible) ~= "boolean" then
        return
      end
      if self.resComponent and self.resComponent.UpdateDeleteBtnVisible then
        self.resComponent:UpdateDeleteBtnVisible(params.visible)
      end
    end,
    [SceneEditorUIDef.common.mainframe_tool_conformity_shrink_sidebar] = function(eventName, params)
      if self.resComponent and self.resComponent.UpdateShrinkState then
        self.resComponent:UpdateShrinkState()
      end
    end,
    [SceneEditorUIDef.common.show_scenenode_inspector_2] = function(eventName, params)
      self.view:ShowFrame(SceneEditorUIDef.MAIN_TAB.OBJ_COMPONENTLIST)
      local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
      msgHandler:dispatcher(SceneTreeDefine.common.show_inspector)
    end,
    [SceneEditorUIDef.common.enter_scenetree_mode] = function(eventName, params)
      GetInst("SceneEditorUIDataCenter"):SetTabId(SceneEditorUIDef.MAIN_TAB.BASE_NODE)
      self:HideAllFrame()
    end,
    [SceneEditorUIDef.common.leave_scenetree_mode] = function(eventName, params)
      local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
      if curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
        self.view:ShowFrame(curTabId)
        self:RefreshObjList()
        self:OnMaskBtnClick()
      end
    end,
    [SceneEditorUIDef.objectOperate.obj_operate_delete] = function(eventName, param)
      local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
      if curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
        self:RefreshObjList()
      end
    end,
    [SceneEditorUIDef.objectOperate.obj_operate_cmd] = function(eventName, param)
      local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
      if curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
        self:RefreshObjList()
      end
    end,
    [SceneEditorUIDef.common.return_scenetree_mode] = function(eventName, param)
      self:HideAllFrame()
    end,
    [SceneEditorUIDef.common.Enter_AddObj_Mode] = function(eventName, param)
      if self.objComponent then
        self.objComponent:AddObj()
      end
    end
  }
  return events
end

function ResourceSidebarCtrl:RegisterEvents()
  self.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mask, UIEventType_TouchEnd, function()
    self:OnMaskBtnClick()
  end)
  self.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bgmask, UIEventType_Click, function()
    self:OnBGMaskBtnClick()
  end)
  self.renameEditComfirmKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.triggerobjRenameView_editbox, UIEventType_LostFocus, function(obj, context)
    self:OnRenameEditLostFocus()
  end)
  self.eventData = self:GetEvents()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self.eventData)
  if GetClientInfo():isPC() then
    local keys = {
      InputKeyCode.SDLK_DELETE,
      InputKeyCode.SDLK_b,
      InputKeyCode.SDLK_c,
      InputKeyCode.SDLK_f,
      InputKeyCode.SDLK_i,
      InputKeyCode.SDLK_RCTRL,
      InputKeyCode.SDLK_LCTRL
    }
    if self.keyCodeEvent then
      GetInst("SceneEditorUIDataCenter"):unRegKeyboradEvent(self.keyCodeEvent)
    end
    self.keyCodeEvent = GetInst("SceneEditorUIDataCenter"):AutoRegKeyboardEvents(self.view.root, keys, function(keyCode, isDown, param)
      local curMode = GetInst("SceneEditorUIDataCenter"):GetMode()
      if curMode == UGCGAMETYPE_BUILD then
        return
      end
      local lCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
      local rCtrlIsDown = GetInst("SceneEditorUIDataCenter"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
      local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
      local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
      if self.view:IsFrameVisible(curTabId) then
        self:OnKeyDown(curTabId, keyCode, ctrlIsDown, isDown)
      end
    end)
  end
end

function ResourceSidebarCtrl:UnRegisterEvents()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self.eventData)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.mask, self.click_cb_key)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.triggerobjRenameView_editbox, self.renameEditComfirmKey)
end

function ResourceSidebarCtrl:RevokeClick()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.cmd.back)
end

function ResourceSidebarCtrl:RecoveryClick()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.cmd.forward)
end

function ResourceSidebarCtrl:CloseScheduler(key)
  if self[key] then
    GetInst("MiniUIScheduler"):unreg(self[key])
    self[key] = nil
  end
end

function ResourceSidebarCtrl:UpdateItemData()
  if GetInst("SceneEditorUIDataCenter"):GetTabId() == SceneEditorUIDef.MAIN_TAB.TYPE_RES and self.resComponent then
    self.resComponent:UpdateItemData()
    if self.searchPanelNode then
      self.searchPanelNode:OnSearch()
    end
  end
  if GetInst("SceneEditorUIDataCenter"):GetTabId() == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT and self.objComponent then
    self.objComponent:Refresh()
  end
  if GetInst("SceneEditorUIDataCenter"):GetTabId() == SceneEditorUIDef.MAIN_TAB.OBJ_PLACE and self.resComponent then
    self.resComponent:UpdateItemData()
    if self.searchPanelNode then
      self.searchPanelNode:OnSearch()
    end
  end
end

function ResourceSidebarCtrl:OnJumpToModelTool(itemId)
  local secondClassify, firstClassify = GetInst("ResourceLibDataManager"):GetSecondClassifyByResourceID(itemId, 1)
  if secondClassify and firstClassify then
    self:JumpToTubesRes(firstClassify, secondClassify, itemId)
  end
end

function ResourceSidebarCtrl:RefreshItemIcon(gloaderComponent, itemData)
  self.view:RefreshItemIcon(gloaderComponent, itemData)
end

function ResourceSidebarCtrl:OnMaskBtnClick()
  if self.model:IsSelectingMode() then
    local callback = self.model:GetSelectingCallback()
    if callback then
      callback()
    end
    self.model:DisSelecting()
    self.view:ResFrameFadeOut()
  end
  self.view:HideMask()
  self.view:CloseSearch()
  self.view:CloseObjMenu()
  self.view:CloseComponentMenu()
  self.model:SetObjSelectNode(nil)
  self.model:SetObjOptionNode(nil)
  if self.resComponent then
    self.resComponent:RefreshSearchBtn(false)
  end
  if self.objComponent then
    self.objComponent:CloseObjFilterMenu()
  end
  self.isSearching = false
end

function ResourceSidebarCtrl:OnBGMaskBtnClick()
  local curMode = GetInst("SceneEditorUIDataCenter"):GetMode()
  if curMode == UGCGAMETYPE_BUILD then
    return
  end
  if self.model:IsSelectingMode() then
    local callback = self.model:GetSelectingCallback()
    local id = self.model:GetSelectingId()
    if callback then
      if id then
        callback(id)
      else
        callback()
      end
    end
    self.model:DisSelecting()
    self.view:ResFrameFadeOut()
    return
  end
  local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES and self.resComponent and self:IsFrameVisible(SceneEditorUIDef.MAIN_TAB.TYPE_RES) then
    self.resComponent:RefreshController(1)
  end
  if curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_MORE and self.moreComponent then
    self.moreComponent:RefreshController(1)
  end
end

function ResourceSidebarCtrl:OnShowSearchFrame()
  if not self.searchPanelNode then
    local param = {
      ctrl = self,
      view = self.view,
      mask = self.view.widgets.mask,
      model = self.model
    }
    self.searchPanelNode = ClassList.ResourceSidebarSearch.new(param)
  end
  self.searchPanelNode:OnShow()
  self.isSearching = true
end

function ResourceSidebarCtrl:RefreshCurTabUI(tabId)
  if not tabId then
    return
  end
  local isPlay = GetInst("SceneEditorUIDataCenter"):GetInPlayView()
  if isPlay then
    tabId = SceneEditorUIDef.MAIN_TAB.TYPE_PLAY
  end
  GetInst("WorldObjDataManager"):CreateTriggerObj(SceneEditorUIDef.OBJTYPE.NONE)
  self.view:ShowFrame(tabId)
  if tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES then
    self:RefreshResList()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_show_gesture, SceneEditorUIDef.GESTURE.BUILD)
  elseif tabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
    self:RefreshObjList()
    ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_SELECTSINGLE)
    SceneEditorShowCenterTip(GetS(300306), false, nil, true)
  elseif tabId == SceneEditorUIDef.MAIN_TAB.TYPE_PLAY then
    self:RefreshPlayFrame()
    ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_NULL)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_PLAYANDMORE)
  elseif tabId == SceneEditorUIDef.MAIN_TAB.TYPE_MORE then
    self:RefreshMoreFrame()
    ClientGameMgr:getCurGame():setToolMode(UGCTOOLTYPE_NULL)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_PLAYANDMORE)
  end
  if tabId ~= SceneEditorUIDef.MAIN_TAB.TYPE_RES then
    self:OnMaskBtnClick()
    if self.resComponent then
      self.resComponent:RemoveEffects()
    end
  end
end

function ResourceSidebarCtrl:RefreshResList()
  if self.resComponent then
    self.resComponent:Refresh()
  end
end

function ResourceSidebarCtrl:RefreshObjList()
  local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if (curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT or GetInst("SceneEditorUIDataCenter"):GetIsObjSelectMode()) and self.objComponent then
    self.objComponent:Refresh()
  end
end

function ResourceSidebarCtrl:RefreshMoreFrame()
  if self.moreComponent then
    self.moreComponent:Refresh()
  end
end

function ResourceSidebarCtrl:RefreshPlayFrame()
  if self.playComponent then
    self.playComponent:Refresh()
  end
end

function ResourceSidebarCtrl:HideAllFrame()
  self.view:HideAllFrame()
end

function ResourceSidebarCtrl:RefreshFrame()
  local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  self:RefreshCurTabUI(curTabId)
end

function ResourceSidebarCtrl:ShowObjInpectorBtn(params)
  local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if (curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT or GetInst("SceneEditorUIDataCenter"):GetIsObjSelectMode()) and self.objComponent then
    self.objComponent:ShowObjInpectorBtn(params)
  end
end

function ResourceSidebarCtrl:HideObjInpectorView()
  local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT and self.objComponent then
    self.objComponent:HideObjInpectorView()
  end
end

function ResourceSidebarCtrl:ChangeObjInpector(params)
  local curTabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if (curTabId == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT or GetInst("SceneEditorUIDataCenter"):GetIsObjSelectMode()) and self.objComponent then
    self.objComponent:ChangeObjInpector(params)
  end
end

function ResourceSidebarCtrl:ShowSelectBlock(id, callback)
  GetInst("ResourceLibDataManager"):ChangeCheckBlockState(true)
  self.model:SetSelectingCallBack(callback)
  self.model:SetSelectingId(id)
  self.view:ResFrameFadeIn()
  self.view:ShowBGMask()
  local secondClassify, firstClassify = GetInst("ResourceLibDataManager"):GetSecondClassifyByResourceID(id, 1)
  if self.resComponent then
    self.resComponent:RefreshSelectingMode()
    self.resComponent:JumpToTubesRes(firstClassify, secondClassify, id)
  end
end

function ResourceSidebarCtrl:OnKeyDown(index, keyCode, ctrlIsDown, isDown)
  if index == SceneEditorUIDef.MAIN_TAB.TYPE_RES then
    if self.resComponent then
      self.resComponent:OnKeyDown(keyCode, ctrlIsDown, isDown)
    end
  elseif index == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
    if self.objComponent then
      self.objComponent:OnKeyDown(keyCode, ctrlIsDown, isDown)
    end
  elseif index == SceneEditorUIDef.MAIN_TAB.TYPE_MORE and self.moreComponent then
    self.moreComponent:OnKeyDown(keyCode, ctrlIsDown, isDown)
  end
end

function ResourceSidebarCtrl:IsFrameVisible(tabId)
  return self.view:IsFrameVisible(tabId)
end

function ResourceSidebarCtrl:ShowAddModel(type)
  if self.addModelComponent then
    self.addModelComponent:ShowUI(type)
  end
end

function ResourceSidebarCtrl:OnRenameEditLostFocus()
  self.view:OnRenameEditLostFocus()
end

function ResourceSidebarCtrl:UpdateDeleteBtnVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if self.resComponent and self.resComponent.UpdateDeleteBtnVisible and type(self.resComponent.UpdateDeleteBtnVisible) == "function" then
    self.resComponent:UpdateDeleteBtnVisible(visible)
  end
end

function ResourceSidebarCtrl:GetSidebarShrinkState()
  if self.resComponent and self.resComponent.GetSidebarShrinkState and type(self.resComponent.GetSidebarShrinkState) == "function" then
    return self.resComponent:GetSidebarShrinkState()
  end
  return -1
end

function ResourceSidebarCtrl:GetOperationX()
  if self.resComponent and self.resComponent.GetOperationX and type(self.resComponent.GetOperationX) == "function" then
    return self.resComponent:GetOperationX()
  end
  return -1
end

function ResourceSidebarCtrl:GetOperationY()
  if self.resComponent and self.resComponent.GetOperationY and type(self.resComponent.GetOperationY) == "function" then
    return self.resComponent:GetOperationY()
  end
  return -1
end

function ResourceSidebarCtrl:GetFirstClassify()
  if not self.model.GetCurTypeId or not self.model.GetResTypeConfigByIndex then
    return nil
  end
  local curTypeId = self.model:GetCurTypeId()
  return self.model:GetResTypeConfigByIndex(curTypeId)
end

function ResourceSidebarCtrl:GetClassifyValue()
  if type(self.model.GetResSelectedItemIndex) ~= "function" then
    return nil
  end
  local selecetdItemIndex = self.model:GetResSelectedItemIndex()
  if type(self.model.GetResStyleDataByIndex) ~= "function" then
    return nil
  end
  local data = self.model:GetResStyleDataByIndex(selecetdItemIndex)
  if not data then
    return nil
  end
  return {
    firstClassify = data.firstClassify,
    secondClassify = data.secondClassify
  }
end

function ResourceSidebarCtrl:GetNodeVisible(nodeName)
  if not self.view or not self.view.root then
    return false
  end
  local node = self.view.root:getChildByPath(nodeName)
  return node:isVisible()
end
