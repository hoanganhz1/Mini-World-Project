local UGCSelectorMainCtrl = Class("UGCSelectorMainCtrl", ClassList.UIBaseCtrl)

function UGCSelectorMainCtrl:Create(params)
  return ClassList.UGCSelectorMainCtrl.new(params)
end

function UGCSelectorMainCtrl:Init(params)
  self.incomingParam = params
  self._msgHandler = GetInst("UGCSelectorMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._selectData = {}
  self.posAnchor = params.posAnchor
  self.hasCustomView = false
  self._childNode = {}
end

function UGCSelectorMainCtrl:Start()
  self:InitView()
  self.view:loadLeftInputNode()
  self.view:OnHide()
  self.leftNodeList = self.view.leftNodeList
  self.paramFCIDSelectedList = {}
  self.curShowType = self.model.ShowType.INVALID
  local type = self.incomingParam.type
  self._touchNode = ClassList.UGCSelectorDragNode.new({
    parent = self.view.root
  })
end

function UGCSelectorMainCtrl:Refresh()
  local params = self.model:GetIncomingParam()
  self:OnRefresh(params)
end

function UGCSelectorMainCtrl:OnRefresh(params)
  if not params then
    return
  end
  if not params.leftorright then
    params.leftorright = 1
  end
  local curSelectedId = self:ChangeLeftNode(params)
  self.view:OnShow()
  self:RegisterEvent()
  self.curClickedBlock = params.block
  curSelectedId = self:UpdateParamOPkeyList(params.paramid, curSelectedId)
  self.curShowType = self.model.ShowType.PARAM
  self:AdjustUI(false)
  if curSelectedId and 0 < curSelectedId and curSelectedId <= #self._selectData then
    self.view.widgets.selectlist:setSelectedIndex(curSelectedId - 1)
    local selectData = self._selectData[curSelectedId]
    if params.value then
      selectData.selectedValue = params.value
    end
    self:SwitchView(self._selectData[curSelectedId], true)
  end
  if self._touchNode then
    self._touchNode:OnRefresh()
  end
end

function UGCSelectorMainCtrl:OnRefreshForBlockAddMode(param)
  if GetInst("VisualCodeInterface"):IsDebugMode() then
    return
  end
  if param and param.virtualBlock then
    self.curClickedBlock = {
      uiNode = param.virtualBlock
    }
  else
    self.curClickedBlock = nil
  end
  if self.isCBSelectorAddModeClickBlock then
    return
  end
  self:ChangeLeftNodeForAddMode(param)
  self.view:OnShow()
  self:RegisterEvent()
  self.curShowType = self.model.ShowType.ADDMODE
  self:AdjustUI(false)
  if #self._selectData >= 1 then
    self.view.widgets.selectlist:setSelectedIndex(0)
    self:SwitchView(self._selectData[1], true)
    GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
  end
end

function UGCSelectorMainCtrl:OnRefreshForVarEdit(param)
  self.view:OnShow()
  self.curShowType = self.model.ShowType.VAREIDT
  self:AdjustUI(true, param.pos)
  param.varEdit = true
  self:SetCurrentLeftNode(UGCSelectorDef.selectorEnum.MatSelect, param, nil, true)
end

function UGCSelectorMainCtrl:Reset()
  self:OnReset()
end

function UGCSelectorMainCtrl:OnReset()
  self.view:OnHide()
  local curNode = self:GetCurrentLeftNode()
  if curNode and curNode.script then
    curNode.script:OnHide()
  end
  if self._touchNode then
    self._touchNode:OnReset()
  end
  self.curShowType = self.model.ShowType.INVALID
  GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.AFTER_CLOSE_SELECTOR)
end

function UGCSelectorMainCtrl:OnRemove()
  if self._touchNode then
    self._touchNode:OnRemove()
  end
  self.view:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self.paramFCIDSelectedList = {}
  self:UnRegisterEvent()
  if self._childNode and self._childNode.customView then
    self._childNode.customView.ctrl:OnRemove()
  end
end

function UGCSelectorMainCtrl:InitView()
  self.view:InitView(self)
  local param = self.model:GetIncomingParam()
  if param then
    if param.pos then
      self.define.pos = {
        x = param.pos.x + (param.width or 0),
        y = param.pos.y
      }
    end
    self.define.onSelected = param.onSelected
    self.define.onDeleted = param.onDeleted
    self.define.onClosed = param.onClosed
    self.define.size = param.size
    self.define.type = param.type
    self.define.parentView = param.parentView
  end
  self.view:RefreshUI()
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.selectlist, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnTabRenderer then
      self:OnTabRenderer(comp, idx, obj)
    end
  end)
  self.evKeySelectListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.selectlist, UIEventType_ClickItem, function(obj, context)
    if self.OnTabClick then
      self:OnTabClick(obj, context)
    end
  end)
  self.evKeyCloseBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClick then
      self:OnCloseBtnClick(obj, context)
    end
  end)
  self.view.root:setTouchable(true)
  self.evKeyTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_TouchBegin, cc.handler(self, function(this, com, context)
    if GetInst("UGCSelectorInterface"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
    GetInst("UGCSelectorUIHelper"):SetTouchSwallow(true)
    GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.CLOSE_ITEMMENU)
  end))
  self.evKeyTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_TouchEnd, cc.handler(self, function(this, com, context)
    if GetInst("UGCSelectorInterface"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
  end))
end

function UGCSelectorMainCtrl:RegisterEvent()
end

function UGCSelectorMainCtrl:UnRegisterEvent()
  GetInst("MiniUIComponents"):clearCallback(self.view.widgets.selectlist, "GList.itemRenderer", nil)
  if self.evKeySelectListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.selectlist, self.evKeySelectListClickItem)
    self.evKeySelectListClickItem = nil
  end
  if self.evKeyCloseBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.closeBtn, self.evKeyCloseBtnClick)
    self.evKeyCloseBtnClick = nil
  end
  if self.evKeyTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.root, self.evKeyTouchBegin)
    self.evKeyTouchBegin = nil
  end
  if self.evKeyTouchEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.root, self.evKeyTouchEnd)
    self.evKeyTouchEnd = nil
  end
end

function UGCSelectorMainCtrl:EventTab()
  local switch = {
    [UGCSelectorDef.msg.CLICK_EMPTY] = function(eventName, param)
      self:OnReset()
    end,
    [UGCSelectorDef.msg.CLICK_BLOCK] = function(eventName, param)
      if not self.isCBSelectorAddModeClickBlock then
        self:OnReset()
      end
    end,
    [UGCSelectorDef.msg.NEW_BLOCK] = function(eventName, param)
      self:OnReset()
    end,
    [UGCSelectorDef.msg.CLOSE_SELECTOR] = function(eventName, param)
      self:OnReset()
    end,
    [UGCSelectorDef.msg.CLICK_BLOCK_PARAMS2] = function(eventName, param)
      self:OnRefresh(param, false)
    end,
    [UGCSelectorDef.msg.CLICK_TRIGGER_BLOCK_PARAMS2] = function(eventName, param)
      self:OnRefreshForBlockAddMode(param)
    end,
    [UGCSelectorDef.msg.VAREDIT_SHOW_SELECTOR2] = function(eventName, param)
      self:OnRefreshForVarEdit(param)
    end,
    [UGCSelectorDef.msg.VAREDIT_CLICK_RESOURCE] = function(eventName, param)
    end,
    [UGCSelectorDef.msg.CREATE_CUSTOM_VAR] = function(eventName, param)
      self.view:OnCustomVarChange(true, param)
    end,
    [UGCSelectorDef.msg.SAVE_CUSTOM_VAR] = function(eventName, param)
      self.view:OnCustomVarChange(false, param)
    end,
    [UGCSelectorDef.msg.DELETE_CUSTOM_VAR] = function(eventName, param)
      self.view:OnCustomVarChange(false, param)
    end,
    [UGCSelectorDef.msg.EDIT_BROADCAST_CLICK] = function(eventName, param)
      self.view:OnBroadcastEditClick(param)
    end,
    [UGCSelectorDef.msg.EDIT_BROADCAST] = function(eventName, param)
      self.view:OnBroadcastEdit(param)
    end,
    [UGCSelectorDef.msg.CREATE_BROADCAST] = function(eventName, param)
      self.view:OnBroadcastCreate(param)
    end,
    [UGCSelectorDef.msg.ITEM_MENU_BTN_RENAME_BROADCAST] = function(eventName, param)
      self.view:OnBroadcastRename(param)
    end,
    [UGCSelectorDef.msg.ITEM_MENU_BTN_DELETE_BROADCAST] = function(eventName, param)
      self.view:OnBroadcastDelete(param)
    end,
    [UGCSelectorDef.msg.CLOSE_CUSTOM_VIEW] = function(eventName, param)
      self:OnRefreshForCustomViewReturn()
      self:SetCustomViewVisible(false)
    end,
    [UGCSelectorDef.msg.AFTER_SELECTOR_UPLOAD_CUSTOMPIC] = function(eventName, param)
      self:AfterUploadCustomPic()
    end,
    [UGCSelectorDef.msg.UPDATE_CURRENT_MODIFY_PAGE_PLUGIN] = function(eventName, param)
      self:RefreshCurrentCustomPlugin()
    end,
    [UGCSelectorDef.msg.OPEN_MOUSE_WHEEL_EVENT] = function(eventName, enable)
      self:OpenMouseWheelEvent(enable)
    end,
    [UGCSelectorDef.msg.SHOW_CUSTOM_VIEW] = function(eventName, param)
      self:InitCustomView()
      self:SetCustomViewVisible(true, param)
    end,
    [UGCSelectorDef.msg.SCREEN_SIZE_CHANGE] = function(eventName, param)
      self:SetScreenSize()
    end,
    [UGCSelectorDef.msg.ON_ITEM_SELECTED] = function(eventName, param)
      if self.define and self.define.onSelected then
        self.define.onSelected(param)
      end
    end,
    [UGCSelectorDef.msg.ON_ITEM_DELETED] = function(eventName, param)
      if self.define and self.define.onDeleted then
        self.define.onDeleted(param)
      end
    end
  }
  return switch
end

function UGCSelectorMainCtrl:GetCurrentLeftNode()
  return self.view:GetCurrentLeftNode()
end

function UGCSelectorMainCtrl:GetCurrentLeftNodeID()
  return self.view:GetCurrentLeftNodeID()
end

function UGCSelectorMainCtrl:SetCurrentLeftNode(nodeID, paramData, curClickedBlock, forceUpdate)
  self.view:SetCurrentLeftNode(nodeID, paramData, curClickedBlock, forceUpdate)
end

function UGCSelectorMainCtrl:ChangeLeftNode(param)
  if not param then
    return nil
  end
  self._selectData = {}
  local curSelectId
  curSelectId, self._selectData = GetInst("UGCSelectorInterface"):GetFirstLevelGroup(param)
  if #self._selectData > 0 then
    self.view.widgets.selectlist:setVirtual()
  end
  self.view.widgets.selectlist:setNumItems(#self._selectData)
  return curSelectId
end

function UGCSelectorMainCtrl:ChangeLeftNodeForAddMode(param)
  self._selectData = {}
  local interface = GetInst("UGCSelectorInterface")
  local blockDataManager = GetInst("VisualCodeDataManager")
  local fcInfo = {}
  if param.isTrigger and param.triggerGroup then
    if param.triggerGroup <= UGCSelectorDef.triggerGroup.action then
      fcInfo = blockDataManager:GetToolBoxListByType(1, param.triggerGroup)
    end
  else
    fcInfo = blockDataManager:GetToolBoxListByType(2, 1)
  end
  for fcID = 1, table.maxn(fcInfo) do
    if fcInfo[fcID] then
      local fcCurData = {
        itype = 1,
        valueType = UGCSelectorDef.ParamType.CodeBlock,
        opkey = UGCSelectorDef.selectorEnum.CodeAdd,
        blockFCID = fcID,
        defname = interface:GetLayer1TypeName(fcID),
        iconpath = selectcfg.UseBlock.geticon and selectcfg.UseBlock.geticon(fcID) or {"", ""},
        addModeBlockEnum = param.triggerGroup,
        isTrigger = param.isTrigger
      }
      table.insert(self._selectData, fcCurData)
    end
  end
  if #self._selectData > 0 then
    self.view.widgets.selectlist:setVirtual()
  end
  self.view.widgets.selectlist:setNumItems(#self._selectData)
end

function UGCSelectorMainCtrl:OnTabRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    if self._selectData[idx] then
      item:setCustomData(self._selectData[idx])
      local tabiconup = item:getChild("iconup")
      local tabicondown = item:getChild("icondown")
      if tabiconup then
        tabiconup:setURL(self._selectData[idx].iconpath[2])
      end
      if tabicondown then
        tabicondown:setURL(self._selectData[idx].iconpath[1])
      end
      local title = item:getChild("title")
      if title then
        title:setText(self._selectData[idx].defname)
      end
    end
  end
end

function UGCSelectorMainCtrl:OnTabClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local def = item:getCustomData()
  if def then
    if self.curShowType == self.model.ShowType.PARAM and def.paramId then
      self.paramFCIDSelectedList[def.paramId] = def.opkey
    end
    self:SwitchView(def, false)
  end
end

function UGCSelectorMainCtrl:OnCloseBtnClick(obj, context)
  GetInst("UGCSelectorInterface"):HideSelecotor()
  if self.define and self.define.onClosed then
    self.define.onClosed()
  end
end

function UGCSelectorMainCtrl:SwitchView(param, forceUpdate)
  local data = {
    itype = param.itype,
    defaultValue = param.defaultValue,
    valueType = param.valueType,
    paramId = param.paramId,
    name = param.paramName,
    leftOrRight = param.leftOrRight,
    blockFCID = param.blockFCID,
    addModeBlockEnum = param.addModeBlockEnum,
    isTrigger = param.isTrigger,
    scriptTitle = param.scriptTitle,
    checktype = param.checktype,
    parentblock = param.parentblock,
    anyValFilterList = param.anyValFilterList,
    projectID = param.projectID,
    blockCfgID = param.blockCfgID,
    selectedValue = param.selectedValue,
    defaultValue = param.selectedValue,
    hidePreview = param.hidePreview,
    scenceType = param.scenceType
  }
  if self.curClickedBlock then
    data.blockId = self.curClickedBlock.id
  end
  self:SetCurrentLeftNode(param.opkey, data, self.curClickedBlock, forceUpdate)
end

function UGCSelectorMainCtrl:AdjustUI(isVarEdit, pos)
  if not isVarEdit then
    if self.posAnchor then
      self.view.root:setPosition(self.posAnchor:getX(), self.posAnchor:getY())
    end
    self.view.widgets.selectlist:setVisible(true)
    self.view.widgets.rightBG:setVisible(true)
  else
    local rightW = self.view.widgets.rightBG:getWidth()
    self.view.root:setPosition(pos.x - 16 + rightW, pos.y)
    self.view.widgets.selectlist:setVisible(false)
    self.view.widgets.rightBG:setVisible(false)
  end
end

function UGCSelectorMainCtrl:UpdateParamOPkeyList(paramid, curSelectedId)
  if not curSelectedId or curSelectedId <= 0 then
    curSelectedId = 1
  end
  if not self._selectData[curSelectedId] or not paramid then
    return curSelectedId
  end
  local ret = curSelectedId
  if self.paramFCIDSelectedList[paramid] then
    ret = self:GetOPKeyIndex(self.paramFCIDSelectedList[paramid])
  else
    self.paramFCIDSelectedList[paramid] = self._selectData[curSelectedId].opkey
  end
  return ret
end

function UGCSelectorMainCtrl:GetOPKeyIndex(opkey)
  local ret = 1
  for index = 1, #self._selectData do
    local curOpkey = self._selectData[index].opkey
    if curOpkey and curOpkey == opkey then
      ret = index
      break
    end
  end
  return ret
end

function UGCSelectorMainCtrl:OnRefreshForCustomViewReturn()
  if not (self.isVarLibEdit and self.curVarLibParam) or not self.curVarLibIdx then
    return
  end
  local curSelectedId = self.curVarLibIdx
  self.view.root:setVisible(true)
  self.curShowType = self.model.ShowType.PARAM
  self:AdjustUI(false)
  self:SwitchView(self.curVarLibParam, true)
  self:ClearVarForCsutomView()
end

function UGCSelectorMainCtrl:OnShowCustomView()
  local curOpKey = self:GetCurrentLeftNodeID()
  if self.view.root:isVisible() and self.curShowType == self.model.ShowType.PARAM and curOpKey == UGCSelectorDef.selectorEnum.VarLib then
    self.isVarLibEdit = true
    local curIdx = self:GetOPKeyIndex(curOpKey)
    self.curVarLibParam = self._selectData[curIdx]
    self.curVarLibIdx = curIdx
  else
    self.isVarLibEdit = false
    self.curVarLibParam = nil
    self.curVarLibIdx = nil
  end
end

function UGCSelectorMainCtrl:ClearVarForCsutomView()
  self.isVarLibEdit = false
  self.curVarLibParam = nil
  self.curVarLibIdx = nil
end

function UGCSelectorMainCtrl:AfterUploadCustomPic()
  local curOpKey = self:GetCurrentLeftNodeID()
  if self.view.root:isVisible() and self.curShowType == self.model.ShowType.PARAM and curOpKey == UGCSelectorDef.selectorEnum.MatSelect then
    self.view:AfterUploadCustomPic()
  end
end

function UGCSelectorMainCtrl:RefreshCurrentCustomPlugin()
  local curOpKey = self:GetCurrentLeftNodeID()
  if self.view.root:isVisible() and self.curShowType == self.model.ShowType.PARAM and curOpKey == UGCSelectorDef.selectorEnum.MatSelect then
    self.view:OnRefreshCurrentCustomPlugin()
  end
end

function UGCSelectorMainCtrl:OpenMouseWheelEvent(enable)
  if self.view then
    self.view:OpenMouseWheelEvent(enable)
  end
end

function UGCSelectorMainCtrl:OnCBSelectorClickBlockStart()
  if self.curShowType == self.model.ShowType.ADDMODE then
    self.isCBSelectorAddModeClickBlock = true
    self.curClickedBlock = nil
  end
end

function UGCSelectorMainCtrl:OnCBSelectorClickBlockEnd()
  self.isCBSelectorAddModeClickBlock = false
  if not self.curClickedBlock then
    self:OnReset()
  end
end

function UGCSelectorMainCtrl:IsAddMode()
  return self.curShowType == self.model.ShowType.ADDMODE
end

function UGCSelectorMainCtrl:MoveLayer(panel, isAddMode)
  if self.view and self.curClickedBlock and self.curClickedBlock.uiNode then
    self.view:MoveLayer(self.curClickedBlock.uiNode, panel, isAddMode)
  end
end

function UGCSelectorMainCtrl:InitCustomView()
  if not self.hasCustomView then
    local customView = UIPackage:createObject("ugc_propertiesSelector", "customCodePanel")
    customView:setName("customView")
    self.view.widgets.customView = customView
    self:AddChildBefore(customView, "topTouchNode")
    local viewSize = self.view.root:getSize()
    local viewRootSize = GetInst("UGCSelectorInterface"):GetBaseSize()
    local pos = self.view.root:getPosition()
    customView:setSize(viewRootSize.width, viewRootSize.height)
    customView:setPosition(viewSize.width - pos.x, -pos.y)
    customView:addRelation(self.view.root, Width_RelationType)
    customView:addRelation(self.view.root, Height_RelationType)
    local param = {
      root = self.view.widgets.customView
    }
    local ctrl = ClassList.UGCSelectorCustomViewCtrl.new(param)
    local view = ClassList.UGCSelectorCustomViewView.new(param)
    local model = ClassList.UGCSelectorCustomViewModel.new(param)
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

function UGCSelectorMainCtrl:SetCustomViewVisible(isVisible, param)
  if isVisible then
    self:OnShowCustomView()
    if self._childNode.customView then
      self._childNode.customView.ctrl:OnRefresh(param)
    end
  elseif self._childNode.customView then
    self._childNode.customView.ctrl:OnReset()
  end
end

function UGCSelectorMainCtrl:GetChildIndex(childList, name)
  local ret
  for index = 1, #childList do
    if childList[index]:getName() == name then
      ret = index
      break
    end
  end
  return ret
end

function UGCSelectorMainCtrl:AddChildBefore(uiNode, name)
  local children = self.view.root:getChildren()
  local cIndex = self:GetChildIndex(children, name)
  if cIndex then
    self.view.root:addChildAt(uiNode, cIndex - 1)
  else
    self.view.root:addChildAt(uiNode, #children - 3)
  end
end

function UGCSelectorMainCtrl:SetScreenSize()
  if not self.view then
    return
  end
  if self.define.parentView then
    local pos = self.define.parentView:localToGlobal({x = 0, y = 0})
    local width = self.define.parentView:getViewWidth()
    local height = self.define.parentView:getViewHeight()
    pos.x = pos.x + width
    self.define.pos = {
      x = pos.x,
      y = pos.y
    }
    self.define.size = {width = width, height = height}
    self.view:RefreshUI()
  end
  local viewSize = self.view.root:getSize()
  local viewRootSize = GetInst("UGCSelectorInterface"):GetBaseSize()
  local pos = self.view.root:getPosition()
  if self.view.widgets and self.view.widgets.customView then
    self.view.widgets.customView:setSize(viewRootSize.width, viewRootSize.height)
    self.view.widgets.customView:setPosition(viewSize.width - pos.x, -pos.y)
  end
end
