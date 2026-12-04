local AIEditorCfgListCtrl = ClassEx("AIEditorCfgListCtrl")

function AIEditorCfgListCtrl:Create(param)
  return ClassList.AIEditorCfgListCtrl.new(param)
end

function AIEditorCfgListCtrl:Init(param)
  self.define = {}
  self.incomingParam = param.incomingParam
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self.m_selectvarscope = AIDefine.AIVarlibType.BlackBorad
  self.oldLayer2ScroolPosY = 0
end

function AIEditorCfgListCtrl:Start()
  self:InitData()
  self:InitView()
  self.view:RenderLayer1(#self.model.data.blockTypeList)
end

function AIEditorCfgListCtrl:OnRefresh()
end

function AIEditorCfgListCtrl:OnReset()
  self.model:ResetData()
end

function AIEditorCfgListCtrl:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self:UnRegisterEvent()
end

function AIEditorCfgListCtrl:InitData()
  self.model:GetConfigTab()
end

function AIEditorCfgListCtrl:InitView()
  self.view:InitView()
  self:RegisetEvent()
end

function AIEditorCfgListCtrl:ChooseBlockType(typeIdx)
  if typeIdx == 0 then
    self.view.widgets.list:setNumItems(0)
    return
  end
  local data = self.model.data.blockListTab[typeIdx]
  local data2 = self.model.data.blockTypeList[typeIdx].sortList or {}
  local idx = self.model.data.layer2ChooseIdx[typeIdx] or 1
  self.m_selectvarscope = AIDefine.AIVarlibType.BlackBorad
  if typeIdx == AIDefine.AIBlockType.Variable then
    self.model:ReSetVarSortList(self.m_selectvarscope)
    data2 = self.model.data.blockTypeList[AIDefine.AIBlockType.Variable].tmpsortList or {}
    if data2 and not next(data2) then
      data2 = self.model.data.blockTypeList[AIDefine.AIBlockType.Variable].sortList or {}
    end
  end
  local num = #data2
  self.view:RenderLayer2(num)
  self.view:RenderLayer2(#data2)
  self.stopRefreshLayer2 = true
  if typeIdx == AIDefine.AIBlockType.Variable then
    data = self.model:GetVarLibBlock(self.m_selectvarscope)
    self.view.widgets.titlelist:setSelectedIndex(0)
    self.view.widgets.list:setVirtual()
  end
  self.view.widgets.list:setNumItems(#data)
  if 0 < #data2 then
    self.view.widgets.type2List:scrollToView(0, false)
    self.view.widgets.type2List:scrollToView(idx - 1, false)
  end
  self:ChooseSortType(idx, true)
  self:SetListPos(typeIdx)
  self.stopRefreshLayer2 = false
end

function AIEditorCfgListCtrl:SetListPos(typeIdx)
  self.stopRefreshLayer2 = true
  local posY = self.model:GetBlockTypeListPos(typeIdx)
  local curtype = self.model.data.curBlockType
  if curtype == AIDefine.AIBlockType.Variable and type(posY) == "table" then
    posY = posY[self.m_selectvarscope] or 0
  end
  self.view.widgets.scrollPane:setPosY(posY, false)
  self.stopRefreshLayer2 = false
end

function AIEditorCfgListCtrl:ChooseSortType(idx, notCtrlList)
  local curChooseType = self.model.data.curBlockType
  if not notCtrlList then
    local count = 0
    local list = self.model.data.blockTypeList[curChooseType].sortList
    local numTab
    if curChooseType ~= AIDefine.AIBlockType.Variable then
      numTab = self.model.data.blockTypeList[curChooseType].sortTab
    else
      numTab = self.model.data.varlibsorsortTab[self.m_selectvarscope]
    end
    for i, tmpSortIdx in ipairs(list) do
      if i < idx then
        count = count + (numTab[tmpSortIdx] or 0)
      else
        break
      end
    end
    self.stopRefreshLayer2 = true
    local dataNum = 0
    if curChooseType == AIDefine.AIBlockType.Variable then
      local tdata = self.model:GetVarLibBlock(self.m_selectvarscope)
      dataNum = #tdata
    else
      dataNum = #self.model.data.blockListTab[curChooseType]
    end
    local childNum = #self.view.widgets.list:getChildren()
    if childNum > dataNum - count then
      self.view.widgets.list:scrollToView(dataNum - childNum, false)
    end
    self.view.widgets.list:scrollToView(count, false)
    self.stopRefreshLayer2 = false
  end
  self.view:ChooseLayer2Idx(idx - 1, curChooseType)
  self.model:SetLayer2ChooseIdx(curChooseType, idx)
end

function AIEditorCfgListCtrl:RegisetEvent()
  local widgets = self.view.widgets
  widgets.list:addEventListener(UIEventType_Scroll, function(context)
    local posY = self.view.widgets.scrollPane:getPosY()
    local delta = posY - self.oldLayer2ScroolPosY
    if delta ~= 0 then
      self.layer2ScroolIsUp = 0 < delta
      self.oldLayer2ScroolPosY = posY
      self.isScroolListing = true
    end
  end, 101)
  widgets.list:addEventListener(UIEventType_ScrollEnd, function(context)
    self.isScroolListing = false
  end, 101)
  GetInst("AIEditorFunction"):SetCallBack(widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:BlockListRender(comp, idx, obj)
  end)
  GetInst("AIEditorFunction"):SetCallBack(widgets.list, "GList.itemProvider", function(comp, index)
    return self:ListProvider(comp, index)
  end)
  GetInst("AIEditorFunction"):SetCallBack(widgets.typeList, "GList.itemRenderer", function(comp, idx, obj)
    self:Layer1ListRender(comp, idx, obj)
  end)
  widgets.typeList:addEventListener(UIEventType_TouchBegin, function(context)
  end)
  GetInst("AIEditorFunction"):SetCallBack(widgets.type2List, "GList.itemRenderer", function(comp, idx, obj)
    self:Layer2ListRender(comp, idx, obj)
  end)
  widgets.list:setVirtual()
  self.view.root:setTouchable(true)
  self.view.root:addEventListener(UIEventType_TouchBegin, function(context)
    if GetInst("AIEditorFunction"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
    GetInst("AIEditorUIHelper"):SetTouchSwallow(true)
  end)
  self.view.root:addEventListener(UIEventType_TouchEnd, function(context)
    if GetInst("AIEditorFunction"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
  end)
  widgets.searchBtn:addEventListener(UIEventType_Click, function()
    local param = {
      searchType = AIDefine.AISearchResultType.CodeBlock,
      blockTypeID = self.model.data.curBlockType,
      model = self.model,
      size = self.view.root:getSize()
    }
    self.view:ChooseLayer1idx(-1)
    self:ToggleSearchVisibility(true, param)
  end)
  self.view.widgets.globalbtn:addEventListener(UIEventType_Click, function()
    self:OnVarLibSwitch(AIDefine.AIVarlibType.BlackBorad)
  end)
  self.view.widgets.privatebtn:addEventListener(UIEventType_Click, function()
    self:OnVarLibSwitch(AIDefine.AIVarlibType.GameVarlib)
  end)
end

function AIEditorCfgListCtrl:UnRegisterEvent()
end

function AIEditorCfgListCtrl:OnMidListScroll()
end

function AIEditorCfgListCtrl:OnMidListScrollEnd()
end

function AIEditorCfgListCtrl:ListProvider(comp, index)
  local cellData
  if self.model.data.curBlockType ~= AIDefine.AIBlockType.Variable then
    cellData = self.model.data.blockListTab[self.model.data.curBlockType][index + 1]
  else
    local tdata = self.model:GetVarLibBlock(self.m_selectvarscope)
    cellData = tdata[index + 1]
  end
  if cellData.isTitle then
    return "ui://ugc_aieditor/rightListTitle"
  elseif cellData.isAdd then
    return "ui://ugc_aieditor/varlib_item"
  else
    return "ui://ugc_aieditor/leftListBlock1"
  end
  return "ui://ugc_aieditor/leftListBlock1"
end

function AIEditorCfgListCtrl:CellHeight(uiUrl)
  local ret = 60
  if uiUrl == "ui://ugc_aieditor/rightListTitle" then
    ret = 60
  elseif uiUrl == "ui://ugc_aieditor/baseNode" then
    ret = 264
  elseif uiUrl == "ui://ugc_aieditor/varlib_item" then
    ret = 48
  end
  return ret
end

function AIEditorCfgListCtrl:BlockListRender(comp, idx, obj)
  local curChooseType = self.model.data.curBlockType
  local data
  if curChooseType ~= AIDefine.AIBlockType.Variable then
    data = self.model.data.blockListTab[curChooseType][idx + 1]
  else
    local tdata = self.model:GetVarLibBlock(self.m_selectvarscope)
    data = tdata[idx + 1]
  end
  obj = tolua.cast(obj, "miniui.GComponent")
  if data.titleIdx and not self.stopRefreshLayer2 then
    local oldIdx = self.model.data.layer2ChooseIdx[curChooseType] or 1
    local scrollDelta = data.titleIdx - (self.model.data.layer2ChooseIdx[curChooseType] or 1)
    if self.layer2ScroolIsUp and 0 < scrollDelta or not self.layer2ScroolIsUp and scrollDelta < 0 then
      local newIdx = data.titleIdx
      self.model:SetLayer2ChooseIdx(curChooseType, newIdx)
      local childNum = #self.view.widgets.type2List:getChildren()
      if childNum > newIdx - 1 then
        self.view.widgets.type2List:scrollToView(newIdx - 1, false)
      end
      self.view:ChooseLayer2Idx(newIdx - 1, curChooseType)
    end
  end
  local url = self:ListProvider(comp, idx)
  local oldHeight = self:CellHeight(url)
  self.view:BlockListRender(data, idx, obj, oldHeight)
  if data.isAdd then
    obj:addEventListener(UIEventType_Click, function(this)
      self:OnCreateVar(data)
    end, 101)
  end
end

function AIEditorCfgListCtrl:Layer1ListRender(comp, idx, obj)
  self.view:Layer1ListRender(self.model.data.blockTypeList[idx + 1], idx, obj)
  obj:addEventListener(UIEventType_Click, function()
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
    local tempIsSearch = self.isShowSearch
    self:ToggleSearchVisibility(false)
    if self.model.data.curBlockType == idx + 1 then
      if not tempIsSearch then
        self:ChangeSelectBlockType(0)
      else
        self.view:ChooseLayer1idx(self.model.data.curBlockType - 1)
      end
      return
    end
    self:ChangeSelectBlockType(idx + 1)
  end, 101)
end

function AIEditorCfgListCtrl:Layer2ListRender(comp, idx, obj)
  local curChooseType = self.model.data.curBlockType
  local sortIdx = self.model.data.blockTypeList[curChooseType].sortList[idx + 1]
  if self.model.data.blockTypeList[curChooseType].tmpsortList then
    sortIdx = self.model.data.blockTypeList[curChooseType].tmpsortList[idx + 1]
  end
  self.view:Layer2ListRender(sortIdx, idx, obj, curChooseType)
  obj:addEventListener(UIEventType_Click, function()
    self:ChooseSortType(idx + 1)
  end)
end

function AIEditorCfgListCtrl:ChangeSelectBlockType(idx)
  if self.model.data.curBlockType == idx then
    return
  end
  local oldtype = self.model.data.curBlockType
  if oldtype == AIDefine.AIBlockType.Variable then
    local data = self.model:GetBlockTypeListPos(self.model.data.curBlockType)
    if type(data) == "number" then
      data = {}
    end
    data[self.m_selectvarscope] = self.view.widgets.scrollPane:getPosY()
    self.model:SetBlockTypeListPos(self.model.data.curBlockType, data)
  else
    self.model:SetBlockTypeListPos(self.model.data.curBlockType, self.view.widgets.scrollPane:getPosY())
  end
  self.model.data.curBlockType = idx
  self:ChooseBlockType(idx)
  self.view:ChangeListView(idx)
  if 0 < idx then
    self.view:ReSetListWidth(idx)
    self.view:ListVisible(true)
    self.view:ChooseLayer1idx(idx - 1)
    self._msgHandler:dispatcher(AIDefine.msg.BLOCK_TEMPLETE_LIST_OPEND)
  else
    self.view:ListVisible(false)
    self.view:ChooseLayer1idx(-1)
  end
  if oldtype == AIDefine.AIBlockType.Variable then
    self:HideVarMenu()
  end
end

function AIEditorCfgListCtrl:EventTab()
  local switch = {
    [AIDefine.msg.NEW_BLOCK] = function()
      self:ChangeSelectBlockType(0)
    end,
    [AIDefine.msg.CLOSE_BLOCK_TEMPLETE_LIST] = function()
      self:ChangeSelectBlockType(0)
    end,
    [AIDefine.msg.OPEN_BLOCK_TEMPLETE_LIST] = function(eventName, param)
      param = param or {}
      self:ToggleSearchVisibility(false)
      local type = param.type or AIDefine.AIBlockType.Event
      self:ChangeSelectBlockType(type)
    end,
    [AIDefine.msg.CLICK_TEMPLETE_BOX_BLOCK] = function()
      self:ChangeSelectBlockType(0)
    end,
    [AIDefine.msg.CLICK_SEARCH_TEMPLATE_CANCEL] = function()
      if self.model.data.curBlockType then
        self.view:ChooseLayer1idx(self.model.data.curBlockType - 1)
        self.isShowSearch = false
      end
    end,
    [AIDefine.msg.CREATE_CUSTOM_VAR] = function(eventName, param)
      self:OnCreateVarFinsh(eventName, param)
    end,
    [AIDefine.msg.SAVE_CUSTOM_VAR] = function(eventName, param)
      self:OnEditVarFinsh(eventName, param)
    end,
    [AIDefine.msg.DELETE_CUSTOM_VAR] = function(eventName, param)
      self:OnDeleteVarFinsh(eventName, param)
    end,
    [AIDefine.msg.SHOW_CUSTOMVAR_Detail] = function(eventName, param)
      self:OnShowVarDetail(eventName, param)
    end
  }
  return switch
end

function AIEditorCfgListCtrl:OnVarLibSwitch(scope)
  if self.m_selectvarscope == scope then
    return
  end
  if self.model.data.curBlockType == AIDefine.AIBlockType.Variable then
    local data = self.model:GetBlockTypeListPos(self.model.data.curBlockType)
    if type(data) == "number" then
      data = {}
    end
    data[self.m_selectvarscope] = self.view.widgets.scrollPane:getPosY()
    self.m_selectvarscope = scope
    self.model:SetBlockTypeListPos(self.model.data.curBlockType, data)
    local index = self.model.data.layer2ChooseIdx[AIDefine.AIBlockType.Variable]
    self.model:ReSetVarSortList(scope)
    local data2 = self.model.data.blockTypeList[AIDefine.AIBlockType.Variable].tmpsortList or {}
    if data2 and not next(data2) then
      data2 = self.model.data.blockTypeList[AIDefine.AIBlockType.Variable].sortList or {}
    end
    local num = #data2
    self.view:RenderLayer2(num)
    if index >= num then
      index = num
    end
    self.view.widgets.type2List:scrollToView(index - 1, false)
    self.view:ChooseLayer2Idx(index - 1, self.model.data.curBlockType)
    local data = self.model:GetVarLibBlock(self.m_selectvarscope)
    self.view.widgets.list:setNumItems(#data)
    self:SetListPos(AIDefine.AIBlockType.Variable)
  end
end

function AIEditorCfgListCtrl:OnCreateVar(data)
  local varix = GetInst("AIEditorFactory"):GetVarEditIndex(data.checktype)
  local param = {
    type = AIDefine.customType.VAR,
    allowChangeType = false,
    isEdit = false,
    varType = varix,
    scope = data.scope
  }
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SHOW_CUSTOM_VIEW, param)
end

function AIEditorCfgListCtrl:OnCreateVarFinsh(eventName, param)
  self.model:OnCreateVarFinsh(param)
  if self.model.data.curBlockType == AIDefine.AIBlockType.Variable then
    local data = self.model:GetVarLibBlock(self.m_selectvarscope)
    self.view.widgets.list:setNumItems(#data)
  end
end

function AIEditorCfgListCtrl:OnEditVarFinsh(eventName, param)
  self.model:OnEditVarFinsh(param)
  if self.model.data.curBlockType == AIDefine.AIBlockType.Variable then
    local data = self.model:GetVarLibBlock(self.m_selectvarscope)
    self.view.widgets.list:setNumItems(#data)
  end
end

function AIEditorCfgListCtrl:OnDeleteVarFinsh(eventName, param)
  self.model:OnDeleteVarFinsh(param)
  if self.model.data.curBlockType == AIDefine.AIBlockType.Variable then
    local data = self.model:GetVarLibBlock(self.m_selectvarscope)
    self.view.widgets.list:setNumItems(#data)
  end
end

function AIEditorCfgListCtrl:OnShowVarDetail(eventName, param)
  if not self._varpreview then
    self._varpreview = ClassList.AIEditorVarPreview.new({
      root = self.view.widgets.panelDetail
    })
  end
  self._varpreview:SetPreviewVisible(param)
end

function AIEditorCfgListCtrl:HideVarMenu()
  if not self._varpreview then
    return
  end
  self._varpreview:SetPreviewVisible(false)
end

function AIEditorCfgListCtrl:ToggleSearchVisibility(flag, param)
  self._msgHandler:dispatcher(AIDefine.msg.CLOSE_SELECTOR)
  if self.isShowSearch == flag then
    return
  end
  self.isShowSearch = flag
  if self.isShowSearch then
    self._msgHandler:dispatcher(AIDefine.msg.CLICK_SEARCH_TEMPLATE, param)
  else
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_SEARCH)
  end
end
