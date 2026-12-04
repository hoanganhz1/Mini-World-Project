local VisualCodeEventListCtrl = ClassEx("VisualCodeEventListCtrl")

function VisualCodeEventListCtrl:Create(param)
  return ClassList.VisualCodeEventListCtrl.new(param)
end

function VisualCodeEventListCtrl:Init(param)
  self.define = {}
  self.incomingParam = param.incomingParam
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function VisualCodeEventListCtrl:Start()
  self:InitData()
  self:InitView()
end

function VisualCodeEventListCtrl:OnRefresh()
  self.model:LoadActorWorkSpaces()
  self:RefreshName()
  local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
  if mainWorkspace and actor then
    local workspace = actor:GetWorkspaceById(mainWorkspace:GetId())
    self.view:SwitchStatus(workspace.activate)
  end
end

function VisualCodeEventListCtrl:OnReset()
end

function VisualCodeEventListCtrl:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self:UnRegisetEvent()
end

function VisualCodeEventListCtrl:InitData()
  self.model:InitActorData()
end

function VisualCodeEventListCtrl:InitView()
  self.view:InitView(self.model)
  self.view:updateStatus(self.model.data.curStatus)
  self:RegisetEvent()
  self:CheckNeedHide()
end

function VisualCodeEventListCtrl:RegisetEvent()
  self.eventKey = {}
  self.eventKey.listRender = FuiRegCallBack(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:EventListRender(comp, idx, obj)
  end)
  self.eventKey.addBtn = FuiRegEventAutoRecycle(self.view.widgets.addBtn, UIEventType_Click, cc.handler(self, function(this)
    if UGCGetInst("UGCRemoteConfig"):GetIsOpenBlockTemplete() then
      this._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BLOCKTEMP_LIST, {isCreateNewGroup = true})
    else
      local newWorkSpaceId
      local curWorkSpaceId = GetInst("VCWorkSpaceMgr"):GetMainWorkspace():GetId()
      local cmdMG = GetInst("VisualCodeCmdManager")
      local cmdList = cmdMG:NewCmdBranch()
      local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
      cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
        executeFunc = function()
          self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
          newWorkSpaceId = GetInst("VisualCodeUIHelper"):CreateWorkSpaceAndChoose()
          self.model:LoadActorWorkSpaces()
          self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_BEGIN_GUIDE_VISIBILITY)
          self._msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
          self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
        end,
        revokeFunc = function()
          self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
          GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(curWorkSpaceId)
          self.model:LoadActorWorkSpaces()
          if not actor:DeleteWorkspace(newWorkSpaceId) then
            print("DeleteActorWorkSapce not ok!" .. newWorkSpaceId)
          else
            GetInst("VisualCodeInfoManager"):SetActorEventAndBlockCount(actor:GetId(), newWorkSpaceId, nil)
            print("DeleteActorWorkSapce ok!" .. newWorkSpaceId)
          end
          GetInst("VCWorkSpaceMgr"):ClearWorkSpaceString(newWorkSpaceId)
          self._msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
          self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
        end
      }))
      cmdList:Commit()
    end
  end))
  FuiRegEventAutoRecycle(self.view.widgets.bgMask, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(self.view.widgets.list, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(self.view.widgets.eventMask, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(self.view.widgets.addBtn, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(self.view.widgets.opBtnRename, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(self.view.widgets.opBtnCopy, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(self.view.widgets.opBtnShow, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(self.view.widgets.opBtnDelete, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(self.view.widgets.opBtnSave, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  self.eventKey.eventMask = FuiRegEventAutoRecycle(self.view.widgets.eventMask, UIEventType_Click, cc.handler(self, function(this, context)
    self.view:HideMenuList()
  end))
  self.eventKey.eventMask = FuiRegEventAutoRecycle(self.view.widgets.eventMask, UIEventType_RightClick, cc.handler(self, function(this, context)
    self.view:HideMenuList()
  end))
  self.eventKey.opBtnRename = FuiRegEventAutoRecycle(self.view.widgets.opBtnRename, UIEventType_Click, cc.handler(self, function(this, context)
    if self.view.widgets.eventMenu and self.view.widgets.eventMenu.data then
      local isWorkspace = self.view.widgets.eventMenu.data.isWorkspace
      local id = self.view.widgets.eventMenu.data.id
      local oldName = self.view.widgets.eventMenu.data.name
      if isWorkspace ~= nil and id ~= nil then
        self.view:RenameClick(id, isWorkspace, oldName)
      end
    end
  end))
  self.eventKey.opBtnCopy = FuiRegEventAutoRecycle(self.view.widgets.opBtnCopy, UIEventType_Click, cc.handler(self, function(this, context)
    if self.view.widgets.eventMenu and self.view.widgets.eventMenu.data then
      local data = self.view.widgets.eventMenu.data
      self.view:CopyClick(data)
    end
  end))
  self.eventKey.opBtnShow = FuiRegEventAutoRecycle(self.view.widgets.opBtnShow, UIEventType_Click, cc.handler(self, function(this, context)
    if self.view.widgets.eventMenu and self.view.widgets.eventMenu.data then
      local data = self.view.widgets.eventMenu.data
      if data.isWorkspace then
        self.view:VisibleClick(data)
      end
    end
  end))
  self.eventKey.opBtnDelete = FuiRegEventAutoRecycle(self.view.widgets.opBtnDelete, UIEventType_Click, cc.handler(self, function(this, context)
    if self.view.widgets.eventMenu and self.view.widgets.eventMenu.data then
      local data = self.view.widgets.eventMenu.data
      self.view:DeleteClick(data)
    end
  end))
  self.eventKey.opBtnSave = FuiRegEventAutoRecycle(self.view.widgets.opBtnSave, UIEventType_Click, cc.handler(self, function(this, context)
    if self.view.widgets.eventMenu and self.view.widgets.eventMenu.data then
      local data = self.view.widgets.eventMenu.data
      self.view:SaveClick(data)
    end
  end))
end

function VisualCodeEventListCtrl:UnRegisetEvent()
  if self.view.widgets.list and self.eventKey.listRender then
    FuiUnRegCallBack(self.view.widgets.list, self.eventKey.listRender)
    self.eventKey.listRender = nil
  end
  if self.view.widgets.addBtn and self.eventKey.addBtn then
    FuiUnRegCallBack(self.view.widgets.addBtn, self.eventKey.addBtn)
    self.eventKey.addBtn = nil
  end
  if self.view.widgets.eventMask and self.eventKey.eventMask then
    FuiUnRegCallBack(self.view.widgets.eventMask, self.eventKey.eventMask)
    self.eventKey.eventMask = nil
  end
  if self.view.widgets.opBtnRename and self.eventKey.opBtnRename then
    FuiUnRegCallBack(self.view.widgets.opBtnRename, self.eventKey.opBtnRename)
    self.eventKey.opBtnRename = nil
  end
  if self.view.widgets.opBtnCopy and self.eventKey.opBtnCopy then
    FuiUnRegCallBack(self.view.widgets.opBtnCopy, self.eventKey.opBtnCopy)
    self.eventKey.opBtnCopy = nil
  end
  if self.view.widgets.opBtnShow and self.eventKey.opBtnShow then
    FuiUnRegCallBack(self.view.widgets.opBtnShow, self.eventKey.opBtnShow)
    self.eventKey.opBtnShow = nil
  end
  if self.view.widgets.opBtnDelete and self.eventKey.opBtnDelete then
    FuiUnRegCallBack(self.view.widgets.opBtnDelete, self.eventKey.opBtnDelete)
    self.eventKey.opBtnDelete = nil
  end
  if self.view.widgets.opBtnSave and self.eventKey.opBtnSave then
    FuiUnRegCallBack(self.view.widgets.opBtnSave, self.eventKey.opBtnSave)
    self.eventKey.opBtnSave = nil
  end
end

function VisualCodeEventListCtrl:EventListRender(comp, idx, obj)
  local dataList = self.model:GetTreeData()
  idx = idx + 1
  local nodeData = dataList[idx]
  if nodeData then
    local curWorkSpaceId = self.model:GetCurWorkSpaceId()
    local isCurWrokSpace = false
    if nodeData.isWorkspace and curWorkSpaceId == nodeData.id then
      isCurWrokSpace = true
    end
    self.view:EventListRender(nodeData, obj, isCurWrokSpace)
  end
end

function VisualCodeEventListCtrl:RefreshName()
  self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE_NAME)
end

function VisualCodeEventListCtrl:RefreshChoose(forceId)
  local chooseId
  local luaBlock = GetInst("VisualCodeUIHelper"):GetSelectedNode()
  if luaBlock then
    chooseId = luaBlock:GetId()
  end
  self.view:RefreshChoose(forceId or chooseId)
end

function VisualCodeEventListCtrl:CheckNeedHide()
  local vcActor = GetInst("VisualCodeUIHelper"):GetVCActor()
  local num = vcActor:GetWorkspaceCount()
  local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlockDB = mainWorkspace:GetTopBlockDB()
  if 1 < num or next(topBlockDB or {}) then
    self.view:Visible(true)
  else
    self.view:Visible(false)
  end
end

function VisualCodeEventListCtrl:HideList()
  self.model:SetStatus(1)
  self.view:updateStatus(self.model.data.curStatus)
  if self.view.widgets.list then
    self.view.widgets.list:setVisible(false)
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.CHANGE_GUIDE_POS, {pos1 = true})
  if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    self._msgHandler:dispatcher(VisualCodeDef.msg.REVERT_BLOCK_ROOT_POSITION)
  end
end

function VisualCodeEventListCtrl:ShowList()
  self:RefreshList()
  self.model:SetStatus(0)
  self.view:updateStatus(self.model.data.curStatus)
  if self.view.widgets.list then
    self.view.widgets.list:setVisible(true)
  end
end

function VisualCodeEventListCtrl:RefreshList(noScroll)
  self.model:SyncTopBlocks()
  local dataList = self.model:GetTreeData()
  self.view:ShowTreeList(dataList, noScroll)
  self:RefreshName()
end

function VisualCodeEventListCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.HIDE_BEGIN_GUIDE] = function()
      self:CheckNeedHide()
    end,
    [VisualCodeDef.msg.SHOW_BEGIN_GUIDE] = function()
      self:CheckNeedHide()
    end,
    [VisualCodeDef.msg.CLICK_BEGIN] = function()
      self:HideList()
    end,
    [VisualCodeDef.msg.BLOCK_TEMPLETE_LIST_OPEND] = function()
      self:HideList()
    end,
    [VisualCodeDef.msg.CLICK_BLOCK] = function()
      self:HideList()
    end,
    [VisualCodeDef.msg.CLICK_BLOCK_PARAMS] = function()
      self:HideList()
    end,
    [VisualCodeDef.msg.CLICK_TRIGGER_BLOCK_PARAMS] = function()
      self:HideList()
    end,
    [VisualCodeDef.msg.NEW_BLOCK] = function()
      self:HideList()
    end,
    [VisualCodeDef.msg.PICK_UP_BLOCK] = function()
      self:HideList()
    end,
    [VisualCodeDef.msg.CLOSE_EVENT_LIST] = function()
      self:HideList()
    end,
    [VisualCodeDef.msg.SHOW_EVENT_LIST] = function()
      self:ShowList()
    end,
    [VisualCodeDef.msg.REFRESH_EVENT_LIST] = function(eventName, param)
      if param and param.blockId then
        local data = self.model:UpdateBlockData(param.blockId)
        if data then
          self.view:RefreshCell(data)
        end
      else
        self:RefreshList()
      end
    end,
    [VisualCodeDef.msg.REFRESH_WORKSPACE] = function(eventName, param)
      self.model:LoadActorWorkSpaces()
      if param and param.noScroll then
        self:RefreshList(param.noScroll)
      else
        self:RefreshList()
      end
    end,
    [VisualCodeDef.msg.VISIBLE_WORKSPACE] = function(eventName, param)
      local id = param.workSpaceId
      local visible = param.visible
      self.model:SetWorkSpaceVisible(id, visible)
    end,
    [VisualCodeDef.msg.CLICK_EMPTY] = function(eventName, param)
      if param and param.from and param.from == "eventList" then
      else
        self:HideList()
      end
    end,
    [VisualCodeDef.msg.SHOW_HIDE_TRIGER_LIST] = function(eventName, param)
      if GetInst("MiniUIManager"):IsShown("TeachingMessageAutoGen") then
        GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_recover, true)
      end
      if self.model.data.curStatus == 0 then
        self:HideList()
        return
      end
      self:ShowList()
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SEARCH)
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SELECTOR)
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_BEGIN_GUIDE_VISIBILITY)
      self._msgHandler:dispatcher(VisualCodeDef.msg.CHANGE_GUIDE_POS, {pos2 = true})
    end
  }
  return switch
end
