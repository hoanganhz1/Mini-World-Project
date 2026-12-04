local VisualCodeSelectorLeftCodeBlock = ClassEx("VisualCodeSelectorLeftCodeBlock", ClassList.VisualCodeSelectorLeftCommon)

function VisualCodeSelectorLeftCodeBlock:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.view = param.view
  self.ctrl = param.ctrl
  self:LinkUI()
  self.curBlockListType = nil
  self.SceneFilterFlag = {
    GLOBAL = 1,
    LOCAL = 2,
    ITEMTYPE = 3,
    TEMPLATE_MAP = 4,
    CUSTOM_UI = 5,
    SELECTOR = 6
  }
  self.functionBlockLayer2Index = 10002
  self.m_SecondMaxIx = 29
  self:RegisterEvent()
end

function VisualCodeSelectorLeftCodeBlock:OnShow(paramData, isInit, vtBlock)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self.vtBlockUINode = vtBlock
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self.isType2ClickScrolling = false
  self.type2BtnList = {}
  if paramData then
    self.paramData = paramData
    self:InitBlockList(self.paramData)
  end
end

function VisualCodeSelectorLeftCodeBlock:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function VisualCodeSelectorLeftCodeBlock:OnRemove()
  self:UnRegisterEvent()
end

function VisualCodeSelectorLeftCodeBlock:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.blockListPanel = self.mainPanel:getChild("blockList")
  self.widgets.typeListPanel = self.mainPanel:getChild("type2List")
  self.widgets.blockListScrollPane = self.widgets.blockListPanel:getScrollPane()
  self.widgets.searchBtn = self.mainPanel:getChild("searchBtn")
  self:ListMobileAdjust(self.widgets.blockListPanel)
  self:ListMobileAdjust(self.widgets.typeListPanel)
end

function VisualCodeSelectorLeftCodeBlock:GetResult()
  return self.result
end

function VisualCodeSelectorLeftCodeBlock:RegisterEvent()
  self.evKeyBlockListPanelClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.blockListPanel, UIEventType_ClickItem, function(obj, context)
    self:OnBlockListPanelItemClicked(obj, context)
  end)
  FuiRegCallBack(self.widgets.blockListPanel, "GList.itemRenderer", function(comp, idx, obj)
    self:OnBlockListPanelRenderer(comp, idx, obj)
  end)
  FuiRegCallBack(self.widgets.blockListPanel, "GList.itemProvider", function(comp, index)
    return self:OnBlockListPanelProvider(comp, index)
  end)
  self.evKeyTypeListPanelClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeListPanel, UIEventType_ClickItem, function(obj, context)
    self:OnTypeListPanelItemClicked(obj, context)
  end)
  self.evKeyBlockListPanelScroll = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.blockListPanel, UIEventType_Scroll, function(obj, context)
    self:OnBlockListScroll(obj, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.searchBtn, UIEventType_Click, function()
    local param = {
      searchType = VisualCodeDef.VCSearchResultType.CodeBlockSelector,
      blockTypeID = self.blockFCID,
      model = self,
      paramId = self.paramData.paramId
    }
    param.pos = self:GetRightTopPos()
    param.size = self.mainPanel:getSize()
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_SEARCH_CBSELECTOR, param)
  end)
  FuiRegCallBack(self.widgets.typeListPanel, "GList.itemRenderer", function(comp, idx, obj)
    self:OnTypeListPanelPanelRenderer(comp, idx, obj)
  end)
end

function VisualCodeSelectorLeftCodeBlock:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.blockListPanel, self.evKeyBlockListPanelClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.typeListPanel, self.evKeyTypeListPanelClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.blockListPanel, self.evKeyBlockListPanelScroll)
end

function VisualCodeSelectorLeftCodeBlock:OnBlockListPanelRenderer(comp, idx, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  obj:setName("blockList" .. idx + 1)
  local url = self:OnBlockListPanelProvider(comp, idx)
  local oldHeight = self:CellHeight(url)
  obj:setHeight(oldHeight)
  local cellData = self.blockListDatas[idx + 1]
  if cellData.isTitle then
    local title = obj:getChild("title")
    if title then
      title:setText(cellData.name)
    end
  elseif cellData.isFunction then
    if obj.btn then
      local oldkey = obj.btn:getCustomData()
      if type(oldkey) ~= "userdata" then
        GetInst("MiniUIEventDispatcher"):removeEventListener(obj.btn, oldkey)
      end
    end
    obj:removeChildren()
    local node = UIPackage:createObject("ugc_visualcode", "functionBtn")
    obj:addChild(node)
    obj.btn = node
    node:setPosition(3, 7)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj.btn, UIEventType_Click, cc.handler(self, function(this)
      self.isClickBlock = false
      self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_CUSTOM_VIEW, {
        type = VisualCodeDef.customType.BLOCK,
        funcID = nil
      })
    end), 101)
    GetInst("MiniUIEventDispatcher"):addEventListener(obj.btn, UIEventType_Exit, cc.handler(self, function(this)
      obj.btn = nil
    end), 103)
    obj.btn:setCustomData(key)
  else
    obj:removeChildren()
    local luaNode = GetInst("VisualCodeCreater"):CreateTemplateBlock(obj, cellData.cfg)
    if luaNode then
      local height = luaNode:GetLinkHeight()
      local size = obj:getSize()
      luaNode:SetPosition(0, size.height / 2 - height / 2)
      luaNode:RefreshLink(0, size.height / 2 - height / 2)
      obj:setCustomData(cellData)
      if cellData.cfg.HeightPx and 0 < cellData.cfg.HeightPx then
        obj:setHeight(cellData.cfg.HeightPx)
      end
    end
  end
  if cellData.titleIndex and not self.isType2ClickScrolling then
    local scrollDelta = cellData.titleIndex - self.curType2Index
    if self.blockListScrollUpOrDown and scrollDelta < 0 or not self.blockListScrollUpOrDown and 0 < scrollDelta then
      self:SyncType2CheckStateForScroll(cellData.titleIndex, false)
    end
  end
end

function VisualCodeSelectorLeftCodeBlock:OnBlockListPanelItemClicked(obj, context)
  if not self.isClickBlock then
    return
  end
  if TriggerEventNameWithParamNum[self.paramData.blockCfgID] then
    return
  end
  local itemObj = tolua.cast(context:getData(), "miniui.GButton")
  local blockData = itemObj:getCustomData()
  if blockData and not blockData.isTitle then
    local paramList = {
      paramid = self.paramData.paramId,
      valuetype = self.paramData.valueType,
      value = nil,
      blockCfg = blockData.cfg
    }
    if self.ctrl then
      self.ctrl:OnCBSelectorClickBlockStart()
    end
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
    if self.ctrl then
      self.ctrl:OnCBSelectorClickBlockEnd()
    end
  end
  if self.isAddMode and self.view and self.ctrl and self.ctrl.curClickedBlock and self.ctrl.curClickedBlock.uiNode then
    self.vtBlockUINode = self.ctrl.curClickedBlock.uiNode
    self.view:MoveLayer(self.vtBlockUINode, self.mainPanel, true)
  end
  self.isClickBlock = false
end

function VisualCodeSelectorLeftCodeBlock:OnBlockListPanelProvider(comp, index)
  local cellData = self.blockListDatas[index + 1]
  if cellData.isTitle then
    return "ui://ugc_visualcode/leftListTitle"
  else
    if not cellData.cfg then
      return "ui://ugc_visualcode/leftListBlock1"
    end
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

function VisualCodeSelectorLeftCodeBlock:CellHeight(uiUrl)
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

function VisualCodeSelectorLeftCodeBlock:OnTypeListPanelPanelRenderer(comp, idx, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  if obj then
    obj:setTitle(self.typeListDatas[idx + 1].name)
    obj:setCustomData(idx + 1)
    local iconPath
    if self.curType2Index == idx + 1 then
      iconPath = self:GetIconPath(idx + 1, true)
    else
      iconPath = self:GetIconPath(idx + 1, false)
    end
    if iconPath then
      obj:setIcon(iconPath)
    end
    self.type2BtnList[idx + 1] = obj
  end
end

function VisualCodeSelectorLeftCodeBlock:OnTypeListPanelItemClicked(obj, context)
  local obj = tolua.cast(context:getData(), "miniui.GButton")
  if obj then
    local itemIndex = obj:getCustomData()
    if itemIndex == nil then
      return
    end
    self:SyncType2CheckStateForScroll(itemIndex, true)
  end
end

function VisualCodeSelectorLeftCodeBlock:IsVisible(fcID)
  local isVisible = self.mainPanel:isVisible()
  if isVisible and self.paramData and self.paramData.blockFCID and self.paramData.blockFCID == fcID then
    return true
  else
    return false
  end
end

function VisualCodeSelectorLeftCodeBlock:InitBlockList(param)
  self.blockListDatas = {}
  self.typeListDatas = {}
  self.curType2Index = -1
  local blockDatas = {}
  self.blockFCID = param.blockFCID
  if not param.blockFCID then
    self.isAddMode = false
    blockDatas = self:GetBlockParamInfo(param.paramId, param.leftOrRight, param.anyValFilterList)
  else
    self.isAddMode = true
    blockDatas = self:GetBlockParamInfoAdd(param.isTrigger, param.addModeBlockEnum, param.blockFCID)
    if not blockDatas then
      self.widgets.blockListPanel:setNumItems(0)
      self.widgets.typeListPanel:setNumItems(0)
      return
    end
  end
  local isFunction = param.blockFCID and param.blockFCID == VisualCodeDef.ShowBlockType.FUNCTION
  local interface = GetInst("VisualCodeInterface")
  local sortCfg = self:GetTypeListSortCfg()
  self.sortCfg = {}
  if not isFunction then
    for index = 1, #sortCfg do
      local layer2Index = sortCfg[index]
      if blockDatas[layer2Index] and 0 < #blockDatas[layer2Index] then
        local titleData = {}
        titleData.isTitle = true
        if not isFunction then
          titleData.name = interface:GetLayer2Name(layer2Index)
        else
          titleData.name = interface:GetLayer2Name(10002)
        end
        titleData.titleIndex = #self.typeListDatas + 1
        table.insert(self.blockListDatas, titleData)
        table.insert(self.sortCfg, layer2Index)
        if isFunction then
          local codeData = {}
          codeData.isFunction = true
          table.insert(self.blockListDatas, codeData)
        end
        for index = 1, #blockDatas[layer2Index] do
          local codeData = {}
          codeData.isTitle = false
          codeData.cfg = blockDatas[layer2Index][index]
          if isFunction then
            codeData.uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(codeData.cfg)
          end
          codeData.titleIndex = #self.typeListDatas + 1
          table.insert(self.blockListDatas, codeData)
        end
        local type2Data = {}
        type2Data.name = titleData.name
        type2Data.index = #self.sortCfg
        type2Data.blockNum = #blockDatas[layer2Index]
        table.insert(self.typeListDatas, type2Data)
      end
    end
  else
    local layer2Index = self.functionBlockLayer2Index
    if blockDatas[layer2Index] then
      local titleData = {}
      titleData.isTitle = true
      titleData.name = interface:GetLayer2Name(layer2Index)
      titleData.titleIndex = #self.typeListDatas + 1
      table.insert(self.blockListDatas, titleData)
      table.insert(self.sortCfg, layer2Index)
      local codeData = {}
      codeData.isFunction = true
      table.insert(self.blockListDatas, codeData)
      for index = 1, #blockDatas[layer2Index] do
        local codeData = {}
        codeData.isTitle = false
        codeData.cfg = blockDatas[layer2Index][index]
        codeData.uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(codeData.cfg)
        codeData.titleIndex = #self.typeListDatas + 1
        table.insert(self.blockListDatas, codeData)
      end
      local type2Data = {}
      type2Data.name = titleData.name
      type2Data.index = #self.sortCfg
      type2Data.blockNum = #blockDatas[layer2Index]
      table.insert(self.typeListDatas, type2Data)
    end
  end
  self.widgets.blockListPanel:setVirtual()
  self.widgets.blockListPanel:setNumItems(#self.blockListDatas)
  self.curType2Index = 1
  self.widgets.typeListPanel:setVirtual()
  self.widgets.typeListPanel:setNumItems(#self.typeListDatas)
  self.widgets.typeListPanel:setSelectedIndex(0)
  self.widgets.typeListPanel:scrollToView(0, false)
  self.widgets.blockListPanel:scrollToView(0, false)
  self.curBlockScrollPosY = self.widgets.blockListScrollPane:getPosY()
end

function VisualCodeSelectorLeftCodeBlock:EventTab()
  local switch = {
    [VisualCodeDef.msg.CLICK_TEMPLATE_NODE] = function(eventName, param)
      if self.mainPanel and self.mainPanel:isVisible() and param.uiNode then
        local blockData = param.uiNode:getCustomData()
        if blockData and type(blockData) == "table" and not blockData.isTitle then
          self.isClickBlock = true
        end
      end
    end
  }
  return switch
end

function VisualCodeSelectorLeftCodeBlock:CanShowBlock(data, blockListType, returntype, leftorright)
  local ret = false
  if 0 < returntype and data.output ~= returntype then
    return ret
  end
  if not self:CheckEditSceneAndDisplay(data.ID, blockListType, data.SceneFilter, tonumber(data.Sort), data.Display) then
    return ret
  end
  local curLeftRightSign = tonumber(data.LeftRightSign)
  if curLeftRightSign ~= 0 and curLeftRightSign ~= leftorright then
    return ret
  end
  return true
end

function VisualCodeSelectorLeftCodeBlock:CanShowBlockSimple(data, blockListType)
  local ret = false
  if not self:CheckEditSceneAndDisplay(data.ID, blockListType, data.SceneFilter, tonumber(data.Sort), data.Display) then
    return ret
  end
  return true
end

function VisualCodeSelectorLeftCodeBlock:GetBlockParamInfo(paramid, leftorright, anyValFilterList)
  local ret = {}
  if type(paramid) ~= "number" then
    return ret
  end
  local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
  if not paramCsvDef then
    return ret
  end
  local blocksList = GetInst("VisualCodeDataManager"):GetTemplateCfg() or {}
  local isBoolean = VCIsBooleanType(paramCsvDef.CheckType)
  local blocksListIndex = isBoolean and VisualCodeDef.ShowBlockType.CONDITION or VisualCodeDef.ShowBlockType.VALUE
  self.blockFCID = blocksListIndex
  local selectList = blocksList[blocksListIndex].blocklist
  if not selectList then
    return ret
  end
  local hasAnyFilterList = anyValFilterList and 0 < #anyValFilterList
  local isAnyVal = paramCsvDef.CheckType == VisualCodeDef.blockUIDef.ANY_TYPE or paramCsvDef.CheckType == VisualCodeDef.blockUIDef.ANYGROUP_TYPE
  if not isAnyVal or not hasAnyFilterList then
    local color = GetInst("VisualCodeInterface"):GetColorShowblockType(blocksListIndex)
    for k, v in pairs(selectList) do
      local list = selectList[k]
      ret[k] = {}
      for i = 1, #list do
        if self:CanShowBlock(list[i], blocksListIndex, isBoolean and -1 or paramCsvDef.CheckType, leftorright) then
          table.insert(ret[k], list[i])
        end
      end
    end
  else
    if not hasAnyFilterList then
      return ret
    end
    local color = GetInst("VisualCodeInterface"):GetColorShowblockType(blocksListIndex)
    for filterIndex = 1, #anyValFilterList do
      local blockID = anyValFilterList[filterIndex]
      for k, v in pairs(selectList) do
        local isblockIDMatched = false
        local list = selectList[k]
        if not ret[k] then
          ret[k] = {}
        end
        for i = 1, #list do
          if blockID == list[i].ID then
            if self:CanShowBlock(list[i], blocksListIndex, isBoolean and -1 or paramCsvDef.CheckType, leftorright) then
              table.insert(ret[k], list[i])
            end
            isblockIDMatched = true
            break
          end
        end
        if isblockIDMatched then
          break
        end
      end
    end
  end
  return ret
end

function VisualCodeSelectorLeftCodeBlock:GetBlockParamInfoAdd(isTrigger, addModeBlockEnum, fcID)
  local ret = {}
  if not fcID then
    return ret
  end
  local fcInfo = {}
  if isTrigger and addModeBlockEnum then
    fcInfo = GetInst("VisualCodeDataManager"):GetToolBoxListByType(1, addModeBlockEnum)
  else
    fcInfo = GetInst("VisualCodeDataManager"):GetToolBoxListByType(2, 1)
  end
  if fcInfo[VisualCodeDef.ShowBlockType.FUNCTION] ~= nil and fcID == VisualCodeDef.ShowBlockType.FUNCTION then
    local cfgList = GetInst("VCFunctionMgr"):GetFuncDeclareList()
    ret[self.functionBlockLayer2Index] = {}
    for index = 1, #cfgList do
      table.insert(ret[self.functionBlockLayer2Index], cfgList[index])
    end
  else
    for firstClassifyID, blockInfoList in pairs(fcInfo) do
      if firstClassifyID == fcID then
        for secondClassifyID, list in pairs(blockInfoList) do
          ret[secondClassifyID] = {}
          for i = 1, #list do
            if self:CanShowBlockSimple(list[i], fcID) then
              table.insert(ret[secondClassifyID], list[i])
            end
          end
        end
        break
      end
    end
  end
  return ret
end

local function ns_switch_sheet(key)
  local on = false
  if ns_version then
    on = check_apiid_ver_conditions(ns_version[key], false)
  end
  return on
end

local function ns_switch_black_sheet(key)
  local off = false
  if ns_version then
    off = check_apiid_ver_conditions(ns_version[key], false)
  end
  return off
end

function VisualCodeSelectorLeftCodeBlock:CheckEditSceneAndDisplay(ID, blocksListIndex, sceneFilter, sort, display)
  if VisualCodeDef.NS_Sheet[ID] and not ns_switch_sheet(VisualCodeDef.NS_Sheet[ID]) then
    return false
  end
  if VisualCodeDef.NS_BlackSheet[ID] and ns_switch_black_sheet(VisualCodeDef.NS_BlackSheet[ID]) then
    return false
  end
  local ret = true
  local vcHelp = GetInst("VisualCodeUIHelper")
  local actorType = vcHelp.actorType
  if display and 1 <= display then
    if display == 1 and getCreateLevel() <= 0 then
      return false
    elseif display == 2 and GetClientInfo():getApiId() ~= 999 then
      return false
    elseif display == 3 and AccountManager:getUin() >= 10000 then
      return false
    elseif display == 4 and isAbroadEvn() then
      return false
    elseif display == 5 and not isAbroadEvn() then
      return false
    elseif display == 6 and (isAbroadEvn() or not ScriptSupportFunc:checkIsDeveloper()) then
      return false
    elseif display == 7 and (not isAbroadEvn() or not ScriptSupportFunc:checkIsDeveloper()) then
      return false
    end
  end
  if vcHelp.isInTempleteMap and tonumber(sceneFilter[self.SceneFilterFlag.TEMPLATE_MAP]) == 0 then
    return false
  end
  if actorType then
    if actorType == VisualCodeDef.ActorType.Global then
      ret = 0 < tonumber(sceneFilter[self.SceneFilterFlag.GLOBAL])
    elseif actorType == VisualCodeDef.ActorType.UI then
      ret = 0 < tonumber(sceneFilter[self.SceneFilterFlag.CUSTOM_UI])
    else
      local actorFlag = tonumber(sceneFilter[self.SceneFilterFlag.LOCAL])
      ret = 0 < actorFlag
      local actorDefType = vcHelp.actorDefType
      if blocksListIndex == VisualCodeDef.ShowBlockType.EVENT then
        ret = actorFlag == actorType
        local itemFlag = false
        if ret and actorType == VisualCodeDef.ActorType.Item and sort == 6 then
          local itemTypeVar = sceneFilter[self.SceneFilterFlag.ITEMTYPE]
          if type(itemTypeVar) == "string" then
            itemTypeVar = utils.split(sceneFilter[self.SceneFilterFlag.ITEMTYPE], "|")
          end
          if itemTypeVar[1] and tonumber(itemTypeVar[1]) == 0 then
            itemFlag = true
          else
            for index = 1, #itemTypeVar do
              if tonumber(itemTypeVar[index]) == actorDefType then
                itemFlag = true
                break
              end
            end
          end
          ret = itemFlag
        end
      end
    end
  end
  return ret
end

function VisualCodeSelectorLeftCodeBlock:SyncType2CheckStateForScroll(type2Index, scrollBlockOrType2)
  if self.curType2Index == type2Index then
    return
  end
  if self.type2BtnList[self.curType2Index] and self.type2BtnList[type2Index] then
    local prevObj = self.type2BtnList[self.curType2Index]
    local nextObj = self.type2BtnList[type2Index]
    local iconPath
    if prevObj then
      iconPath = self:GetIconPath(self.curType2Index, false)
      if iconPath then
        prevObj:setIcon(iconPath)
      end
    end
    self.widgets.typeListPanel:setSelectedIndex(type2Index - 1)
    iconPath = self:GetIconPath(type2Index, true)
    if iconPath then
      nextObj:setIcon(iconPath)
    end
    self.curType2Index = type2Index
    if scrollBlockOrType2 then
      local num = 0
      for index = 1, #self.typeListDatas do
        if type2Index <= index then
          break
        end
        num = num + self.typeListDatas[index].blockNum + 1
      end
      self.isType2ClickScrolling = true
      self.widgets.blockListPanel:scrollToView(num, false)
      self.isType2ClickScrolling = false
    else
      self.widgets.typeListPanel:scrollToView(type2Index - 1, false)
    end
  end
end

function VisualCodeSelectorLeftCodeBlock:OnBlockListScroll(obj, context)
  if not self.curBlockScrollPosY then
    self.curBlockScrollPosY = self.widgets.blockListScrollPane:getPosY()
    return
  end
  local posY = self.widgets.blockListScrollPane:getPosY()
  local delta = posY - self.curBlockScrollPosY
  if delta ~= 0 then
    self.blockListScrollUpOrDown = delta < 0
  end
  self.curBlockScrollPosY = self.widgets.blockListScrollPane:getPosY()
end

function VisualCodeSelectorLeftCodeBlock:GetSearchData()
  if not self.blockFCID then
    return {}
  end
  self.blockSearchData = {
    titleData = {
      [self.blockFCID] = {}
    },
    searchData = {
      [self.blockFCID] = {}
    }
  }
  if self.blockListDatas then
    local list = self.blockListDatas
    local titleId = 0
    for _, v in ipairs(list) do
      if v.isTitle then
        titleId = titleId + 1
        self.blockSearchData.titleData[self.blockFCID][titleId] = v
      elseif v.cfg and next(v.cfg) then
        local data = copy_table(v)
        data.titleId = titleId
        table.insert(self.blockSearchData.searchData[self.blockFCID], data)
      end
    end
  end
  return self.blockSearchData.searchData
end

function VisualCodeSelectorLeftCodeBlock:ChangeSearchData(resultData)
  if not self.blockFCID then
    return resultData
  end
  if resultData then
    local blockListData = {
      [self.blockFCID] = {}
    }
    if resultData[self.blockFCID] then
      local hasTitleIds = {}
      for index = 1, #resultData[self.blockFCID] do
        local curData = resultData[self.blockFCID][index]
        if curData.titleId and not hasTitleIds[curData.titleId] then
          hasTitleIds[curData.titleId] = true
          if self.blockSearchData.titleData[self.blockFCID][curData.titleId] then
            table.insert(blockListData[self.blockFCID], self.blockSearchData.titleData[self.blockFCID][curData.titleId])
          end
        end
        table.insert(blockListData[self.blockFCID], curData)
      end
    end
    return blockListData
  end
  return resultData
end

function VisualCodeSelectorLeftCodeBlock:GetTypeListSortCfg()
  local ret = {}
  local actorType = GetInst("VisualCodeUIHelper").actorType
  for i = 1, self.m_SecondMaxIx do
    table.insert(ret, i)
  end
  table.remove(ret, 1)
  table.insert(ret, 2, 1)
  table.remove(ret, 10)
  table.insert(ret, 3, 10)
  if actorType == VisualCodeDef.ActorType.UI then
    table.remove(ret, 13)
    table.insert(ret, 1, 13)
  end
  if self.blockFCID and self.blockFCID == VisualCodeDef.ShowBlockType.ACTION then
    table.remove(ret, 18)
    table.insert(ret, 3, 18)
  end
  return ret
end

function VisualCodeSelectorLeftCodeBlock:GetIconPath(typeIndex, isSelected)
  if not self.sortCfg[typeIndex] then
    return nil
  end
  local layer2Index = self.sortCfg[typeIndex]
  if isSelected then
    return "ui://ugc_visualcode/sort_s_" .. layer2Index
  else
    return "ui://ugc_visualcode/sort_n_" .. layer2Index
  end
end
