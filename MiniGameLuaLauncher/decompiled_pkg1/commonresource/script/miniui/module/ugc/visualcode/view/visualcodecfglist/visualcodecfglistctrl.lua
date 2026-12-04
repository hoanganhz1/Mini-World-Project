local VisualCodeCfgListCtrl = ClassEx("VisualCodeCfgListCtrl")

function VisualCodeCfgListCtrl:Create(param)
  return ClassList.VisualCodeCfgListCtrl.new(param)
end

function VisualCodeCfgListCtrl:Init(param)
  self.define = {}
  self.incomingParam = param.incomingParam
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self.m_selectvarscope = 1
  self.oldLayer2ScroolPosY = 0
end

function VisualCodeCfgListCtrl:Start()
  self:InitData()
  self:InitView()
  self.view:RenderLayer1(#self.model.data.blockTypeList)
end

function VisualCodeCfgListCtrl:OnRefresh()
end

function VisualCodeCfgListCtrl:OnReset()
end

function VisualCodeCfgListCtrl:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self:UnRegisterEvent()
end

function VisualCodeCfgListCtrl:InitData()
  local ret, str = pcall(self.model.GetConfigTab, self.model)
  if not ret then
    print(str)
  end
end

function VisualCodeCfgListCtrl:InitView()
  self.view:InitView()
  self:RegisetEvent()
end

function VisualCodeCfgListCtrl:ChooseBlockType(typeIdx)
  if typeIdx == 0 then
    self.view.widgets.list:setNumItems(0)
    return
  end
  local data = self.model.data.blockListTab[typeIdx]
  local data2 = self.model.data.blockTypeList[typeIdx].sortList or {}
  local idx = self.model.data.layer2ChooseIdx[typeIdx] or 1
  self.m_selectvarscope = 1
  if self.model.data.curBlockType == VisualCodeDef.ShowBlockType.VARLIB then
    self.model:ReSetVarSortList(self.m_selectvarscope)
    data2 = self.model.data.blockTypeList[VisualCodeDef.ShowBlockType.VARLIB].tmpsortList or {}
    if data2 and not next(data2) then
      data2 = self.model.data.blockTypeList[VisualCodeDef.ShowBlockType.VARLIB].sortList or {}
    end
  end
  self.view:RenderLayer2(#data2)
  self.stopRefreshLayer2 = true
  if typeIdx == VisualCodeDef.ShowBlockType.VARLIB then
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

function VisualCodeCfgListCtrl:SetListPos(typeIdx)
  self.stopRefreshLayer2 = true
  local posY = self.model:GetBlockTypeListPos(typeIdx)
  local curtype = self.model.data.curBlockType
  if curtype == VisualCodeDef.ShowBlockType.VARLIB and type(posY) == "table" then
    posY = posY[self.m_selectvarscope] or 0
  end
  self.view.widgets.scrollPane:setPosY(posY, false)
  self.stopRefreshLayer2 = false
end

function VisualCodeCfgListCtrl:ChooseSortType(idx, notCtrlList)
  local curChooseType = self.model.data.curBlockType
  if not notCtrlList then
    local count = 0
    local list = self.model.data.blockTypeList[curChooseType].sortList
    local numTab
    if curChooseType ~= VisualCodeDef.ShowBlockType.VARLIB then
      numTab = self.model.data.blockTypeList[curChooseType].sortTab
    else
      numTab = self.model.data.varlibsorsortTab[self.m_selectvarscope]
      self:HideVarMenu()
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
    if curChooseType == VisualCodeDef.ShowBlockType.VARLIB then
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

function VisualCodeCfgListCtrl:RegisetEvent()
  FuiRegCallBack(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:BlockListRender(comp, idx, obj)
  end)
  FuiRegEventAutoRecycle(self.view.widgets.list, UIEventType_Scroll, cc.handler(self, function(this, context)
    local posY = self.view.widgets.scrollPane:getPosY()
    local delta = posY - self.oldLayer2ScroolPosY
    if delta ~= 0 then
      self.layer2ScroolIsUp = 0 < delta
      self.oldLayer2ScroolPosY = posY
      self.isScroolListing = true
    end
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.list, UIEventType_ScrollEnd, cc.handler(self, function(this, context)
    self.isScroolListing = false
  end), 101)
  FuiRegCallBack(self.view.widgets.list, "GList.itemProvider", function(comp, index)
    return self:ListProvider(comp, index)
  end)
  FuiRegCallBack(self.view.widgets.typeList, "GList.itemRenderer", function(comp, idx, obj)
    self:Layer1ListRender(comp, idx, obj)
  end)
  FuiRegEventAutoRecycle(self.view.widgets.typeList, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    self._msgHandler:dispatcher(VisualCodeDef.msg.HIDE_BEGIN_GUIDE)
  end))
  FuiRegCallBack(self.view.widgets.type2List, "GList.itemRenderer", function(comp, idx, obj)
    self:Layer2ListRender(comp, idx, obj)
  end)
  self.view.widgets.list:setVirtual()
  self.view.root:setTouchable(true)
  FuiRegEventAutoRecycle(self.view.root, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
    GetInst("VisualCodeUIHelper"):SetTouchSwallow(true)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end))
  FuiRegEventAutoRecycle(self.view.root, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
  end))
  FuiRegEventAutoRecycle(self.view.widgets.searchBtn, UIEventType_Click, function()
    local param = {
      searchType = VisualCodeDef.VCSearchResultType.CodeBlock,
      blockTypeID = self.model.data.curBlockType,
      model = self.model,
      size = self.view.root:getSize()
    }
    self.view:ChooseLayer1idx(-1)
    self:ToggleSearchVisibility(true, param)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end)
  self.evKeyGlobalBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.globalbtn, UIEventType_Click, function(obj, context)
    self:OnVarLibSwitch(1)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end)
  self.evKeyPrivateBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.privatebtn, UIEventType_Click, function(obj, context)
    self:OnVarLibSwitch(2)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end)
end

function VisualCodeCfgListCtrl:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.globalbtn, self.evKeyGlobalBtnClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.privatebtn, self.evKeyPrivateBtnClick)
end

function VisualCodeCfgListCtrl:OnMidListScroll()
end

function VisualCodeCfgListCtrl:OnMidListScrollEnd()
end

function VisualCodeCfgListCtrl:ListProvider(comp, index)
  local cellData
  if self.model.data.curBlockType ~= VisualCodeDef.ShowBlockType.VARLIB then
    cellData = self.model.data.blockListTab[self.model.data.curBlockType][index + 1]
  else
    local tdata = self.model:GetVarLibBlock(self.m_selectvarscope)
    cellData = tdata[index + 1]
  end
  if cellData.isTitle then
    return "ui://ugc_visualcode/leftListTitle"
  elseif cellData.isAdd then
    return "ui://ugc_visualcode/varlib_item"
  else
    local blockType = cellData.cfg.blockType
    if blockType then
      if blockType == VSBlockType.ConditionElse then
        if #(cellData.cfg.messages or {}) > 2 then
          return "ui://ugc_visualcode/leftListBlock3"
        else
          return "ui://ugc_visualcode/leftListBlock2"
        end
      elseif blockType == VSBlockType.Condition then
        return "ui://ugc_visualcode/leftListBlock2"
      end
    end
  end
  return "ui://ugc_visualcode/leftListBlock1"
end

function VisualCodeCfgListCtrl:CellHeight(uiUrl)
  local ret = 60
  if uiUrl == "ui://ugc_visualcode/leftListTitle" then
    ret = 60
  elseif uiUrl == "ui://ugc_visualcode/varlib_item" then
    ret = 48
  elseif uiUrl == "ui://ugc_visualcode/leftListBlock1" then
    ret = 70
  elseif uiUrl == "ui://ugc_visualcode/leftListBlock2" then
    ret = 130
  elseif uiUrl == "ui://ugc_visualcode/leftListBlock3" then
    ret = 200
  end
  return ret
end

function VisualCodeCfgListCtrl:BlockListRender(comp, idx, obj)
  local curChooseType = self.model.data.curBlockType
  local data
  if curChooseType ~= VisualCodeDef.ShowBlockType.VARLIB then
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
  local keys = obj:getCustomData()
  if type(keys) ~= "userdata" then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, keys)
  end
  if obj.btn then
    keys = obj.btn:getCustomData()
    if type(keys) ~= "userdata" then
      GetInst("MiniUIEventDispatcher"):removeEventListener(obj.btn, keys)
    end
  end
  if data.isFunction then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj.btn, UIEventType_Click, cc.handler(self, function(this)
      self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_CUSTOM_VIEW, {
        type = VisualCodeDef.customType.BLOCK,
        funcID = nil
      })
    end))
    GetInst("MiniUIEventDispatcher"):addEventListener(obj.btn, UIEventType_Exit, cc.handler(self, function(this)
      obj.btn = nil
    end))
    obj.btn:setCustomData(key)
  elseif data.isAdd then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, cc.handler(self, function(this)
      self:OnCreateVar(data)
    end))
    obj:setCustomData(key)
  end
end

function VisualCodeCfgListCtrl:Layer1ListRender(comp, idx, obj)
  self.view:Layer1ListRender(self.model.data.blockTypeList[idx + 1], idx, obj)
  FuiRegEventAutoRecycle(obj, UIEventType_Click, cc.handler(self, function(this)
    this:Layer1ItemClick(idx)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
  end), 101)
end

function VisualCodeCfgListCtrl:Layer1ItemClick(idx)
  GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  local tempIsSearch = self.isShowSearch
  self:ToggleSearchVisibility(false)
  if self.model.data.curBlockType == idx + 1 then
    if not tempIsSearch then
      self:ChangeSelectBlockType(0)
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_BEGIN_GUIDE_VISIBILITY)
    else
      self.view:ChooseLayer1idx(self.model.data.curBlockType - 1)
    end
    return
  end
  self:ChangeSelectBlockType(idx + 1)
  local clickIndex = 0
  if idx + 1 == VisualCodeDef.ShowBlockType.VARLIB then
    clickIndex = 32001
  elseif idx + 1 == VisualCodeDef.ShowBlockType.FUNCTION then
    clickIndex = 32002
  elseif idx + 1 == VisualCodeDef.ShowBlockType.CONDITION then
    clickIndex = 32003
  end
  if 0 < clickIndex then
    GetInst("UGCCommon"):SendTeachingCourseMsg(clickIndex)
  end
end

function VisualCodeCfgListCtrl:Layer2ListRender(comp, idx, obj)
  local curChooseType = self.model.data.curBlockType
  local sortIdx = self.model.data.blockTypeList[curChooseType].sortList[idx + 1]
  if self.model.data.blockTypeList[curChooseType].tmpsortList then
    sortIdx = self.model.data.blockTypeList[curChooseType].tmpsortList[idx + 1]
  end
  self.view:Layer2ListRender(sortIdx, idx, obj, curChooseType)
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, cc.handler(self, function(this)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
    this:ChooseSortType(idx + 1)
  end))
end

function VisualCodeCfgListCtrl:ChangeSelectBlockType(idx)
  if self.model.data.curBlockType == idx then
    return
  end
  local oldtype = self.model.data.curBlockType
  if oldtype == VisualCodeDef.ShowBlockType.VARLIB then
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
    self._msgHandler:dispatcher(VisualCodeDef.msg.HIDE_BEGIN_GUIDE)
    self._msgHandler:dispatcher(VisualCodeDef.msg.BLOCK_TEMPLETE_LIST_OPEND)
  else
    self.view:ListVisible(false)
    self.view:ChooseLayer1idx(-1)
  end
  if oldtype == VisualCodeDef.ShowBlockType.VARLIB then
    self:HideVarMenu()
  end
end

function VisualCodeCfgListCtrl:RefreshFunctionList()
  self.model:ClearFunctionCfg()
  self.model:GetCustomFunctions()
  if self.model.data.curBlockType == VisualCodeDef.ShowBlockType.FUNCTION then
    self:ChooseBlockType(self.model.data.curBlockType)
  end
end

function VisualCodeCfgListCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.NEW_BLOCK] = function()
      self:ChangeSelectBlockType(0)
    end,
    [VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST] = function()
      self:ChangeSelectBlockType(0)
    end,
    [VisualCodeDef.msg.ADD_TEMPLETE_BLOCK] = function(eventName, param)
    end,
    [VisualCodeDef.msg.OPEN_BLOCK_TEMPLETE_LIST] = function(eventName, param)
      param = param or {}
      self:ToggleSearchVisibility(false)
      local type = param.type or VisualCodeDef.ShowBlockType.EVENT
      self:ChangeSelectBlockType(type)
    end,
    [VisualCodeDef.msg.CLICK_TEMPLETE_BOX_BLOCK] = function()
      self:ChangeSelectBlockType(0)
    end,
    [VisualCodeDef.msg.REFRESH_FUNCTION_LIST] = function()
      self:RefreshFunctionList()
    end,
    [VisualCodeDef.msg.CLICK_SEARCH_TEMPLATE_CANCEL] = function()
      if self.model.data.curBlockType then
        self.view:ChooseLayer1idx(self.model.data.curBlockType - 1)
        self.isShowSearch = false
      end
    end,
    [VisualCodeDef.msg.CREATE_CUSTOM_VAR] = function(eventName, param)
      self:OnCreateVarFinsh(eventName, param)
    end,
    [VisualCodeDef.msg.SAVE_CUSTOM_VAR] = function(eventName, param)
      self:OnEditVarFinsh(eventName, param)
    end,
    [VisualCodeDef.msg.DELETE_CUSTOM_VAR] = function(eventName, param)
      self:OnDeleteVarFinsh(eventName, param)
    end,
    [VisualCodeDef.msg.OPEN_TEMPLATE_BOX] = function(eventName, param)
      if param and param.idx then
        self:Layer1ItemClick(param.idx)
      end
    end
  }
  return switch
end

function VisualCodeCfgListCtrl:OnVarLibSwitch(scope)
  self:HideVarMenu()
  if self.m_selectvarscope == scope then
    return
  end
  if self.model.data.curBlockType == VisualCodeDef.ShowBlockType.VARLIB then
    local data = self.model:GetBlockTypeListPos(self.model.data.curBlockType)
    if type(data) == "number" then
      data = {}
    end
    data[self.m_selectvarscope] = self.view.widgets.scrollPane:getPosY()
    self.m_selectvarscope = scope
    self.model:SetBlockTypeListPos(self.model.data.curBlockType, data)
    local index = self.model.data.layer2ChooseIdx[VisualCodeDef.ShowBlockType.VARLIB]
    self.model:ReSetVarSortList(scope)
    local data2 = self.model.data.blockTypeList[VisualCodeDef.ShowBlockType.VARLIB].tmpsortList or {}
    if data2 and not next(data2) then
      data2 = self.model.data.blockTypeList[VisualCodeDef.ShowBlockType.VARLIB].sortList or {}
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
    self:SetListPos(VisualCodeDef.ShowBlockType.VARLIB)
  end
end

function VisualCodeCfgListCtrl:OnCreateVar(data)
  local varix = GetInst("VisualCodeSelectorVarlibData"):GetVarEditIndex(data.checktype)
  if not GetInst("VisualCodeSelectorVarlibData"):IsCanNewVar(data.scope, varix) then
  else
    local param = {
      type = VisualCodeDef.customType.VAR,
      allowChangeType = false,
      isEdit = false,
      varType = varix,
      scope = data.scope
    }
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_CUSTOM_VIEW, param)
    self:HideVarMenu()
  end
end

function VisualCodeCfgListCtrl:OnCreateVarFinsh(eventName, param)
  self.model:OnCreateVarFinsh(param)
  if self.model.data.curBlockType == VisualCodeDef.ShowBlockType.VARLIB then
    local data = self.model:GetVarLibBlock(self.m_selectvarscope)
    self.view.widgets.list:setNumItems(#data)
  end
end

function VisualCodeCfgListCtrl:OnEditVarFinsh(eventName, param)
  self.model:OnEditVarFinsh(param)
  if self.model.data.curBlockType == VisualCodeDef.ShowBlockType.VARLIB then
    local data = self.model:GetVarLibBlock(self.m_selectvarscope)
    self.view.widgets.list:setNumItems(#data)
  end
end

function VisualCodeCfgListCtrl:OnDeleteVarFinsh(eventName, param)
  self.model:OnDeleteVarFinsh(param)
  if self.model.data.curBlockType == VisualCodeDef.ShowBlockType.VARLIB then
    local data = self.model:GetVarLibBlock(self.m_selectvarscope)
    self.view.widgets.list:setNumItems(#data)
  end
end

function VisualCodeCfgListCtrl:HideVarMenu()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("VarlibPreview")
  if not ctrl then
    return
  end
  local param = {visible = false}
  self._msgHandler:dispatcher(VisualCodeDef.msg.OPEN_VARLIST_MENU, param)
end

function VisualCodeCfgListCtrl:ToggleSearchVisibility(flag, param)
  if self.isShowSearch == flag then
    return
  end
  self.isShowSearch = flag
  if self.isShowSearch then
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_SEARCH_TEMPLATE, param)
  else
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SEARCH)
  end
end
