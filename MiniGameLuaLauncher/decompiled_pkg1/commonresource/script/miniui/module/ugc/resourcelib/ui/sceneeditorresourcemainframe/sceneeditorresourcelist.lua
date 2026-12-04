local SceneEditorResourceList = ClassEx("SceneEditorResourceList")

function SceneEditorResourceList:Create(param)
  return ClassList.SceneEditorResourceList.new(param)
end

function SceneEditorResourceList:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
  if self.widgets and self.widgets.list then
    self.widgets.list:setNumItems(0)
  end
end

function SceneEditorResourceList:OnRemove()
end

function SceneEditorResourceList:EventTab()
  local switch = {
    [SceneEditorResourceDef.event.show_map_lib] = function()
      if self.curLibrary == self.LIBRARY.MAP then
        return
      end
      self.curLibrary = self.LIBRARY.MAP
      self:ReqAllLibraryModPkg(false)
      GetInst("ResourceLibDataManager"):ChangeLibrary(self.curLibrary)
      self:RefreshLeftData()
    end,
    [SceneEditorResourceDef.event.show_res_lib] = function()
      if self.curLibrary == self.LIBRARY.RES then
        return
      end
      self.curLibrary = self.LIBRARY.RES
      self:ReqAllLibraryModPkg(true)
      GetInst("ResourceLibDataManager"):ChangeLibrary(self.curLibrary)
      self:RefreshLeftData()
    end,
    [SceneEditorResourceDef.event.open_shop] = function()
      GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromMap)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_import_view)
      GetInst("UIManager"):Open("ResourceShop")
    end,
    [SceneEditorResourceDef.event.open_manager_model] = function()
      if not self.data then
        self.data = {}
      end
      self.isOpenManager = true
      local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
      self:RefreshCustomize(pageIndex, firstClassifyID)
    end,
    [SceneEditorResourceDef.event.close_manager_model] = function()
      if not self.data then
        self.data = {}
      end
      self.isOpenManager = false
      local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
      self:RefreshCustomize(pageIndex, firstClassifyID)
    end,
    [SceneEditorResourceDef.event.list_recode_history] = function()
      local param = {
        pageIndex = self.pageIndex,
        firstClassifyID = self.firstClassifyID,
        secondClassifyID = self.secondClassifyID,
        scrollToPoints = self.scrollToPoints
      }
      GetInst("SceneEditorResourceUIHelp"):RecodeListHistory(param)
    end,
    [SceneEditorResourceDef.event.single_check_item_data] = function(eventName, param)
      if self.parent and not self.parent.model:GetIsSearching() then
        for index = 1, #self.allListData do
          if self.allListData[index].data.firstClassifyID ~= param.data.firstClassifyID or self.allListData[index].data.secondClassifyID ~= param.data.secondClassifyID or self.allListData[index].data.resourceID ~= param.data.resourceID then
            self.allListData[index].data.isSingleSelect = false
          end
        end
        self:UpdateSingleCheckList(param.data)
        self.msgHandler:dispatcher(SceneEditorResourceDef.event.single_check_item, {
          data = param.data,
          isSearch = false
        })
      end
    end,
    [SceneEditorUIDef.common.second_classify_rename] = function()
      local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
      self:RefreshMidlistWithoutParam()
      self:RefreshRight(pageIndex, firstClassifyID)
    end,
    [SceneEditorUIDef.common.second_classify_new] = function()
      local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
      self:RefreshMidlistWithoutParam()
      self:RefreshRight(pageIndex, firstClassifyID)
    end,
    [SceneEditorUIDef.common.second_classify_delete] = function()
      local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
      self:RefreshMidlistWithoutParam()
      self:RefreshRight(pageIndex, firstClassifyID)
    end,
    [SceneEditorUIDef.common.update_resource_list] = function()
      local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
      self:RefreshLeftData()
    end,
    [SceneEditorUIDef.common.update_resource_rightlist] = function(eventName, param)
      local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
      self:RefreshRight(pageIndex, firstClassifyID)
    end,
    [SceneEditorResourceDef.event.refresh_listview_data] = function(eventName, param)
      if param and param.data then
        local resData = param.data
        local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
        self:RefreshMidlist(resData, pageIndex, firstClassifyID, true)
      end
    end,
    [SceneEditorResourceDef.event.refresh_listview_red] = function(eventName, param)
      self:RefreshPageListRedTag()
      self:RefreshRightListRedTag()
    end
  }
  return switch
end

function SceneEditorResourceList:Init(param)
  local view = param.view
  self.parent = param.ctrl
  self.root = param.view.root
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  self:InitData()
  self:InitUI()
end

function SceneEditorResourceList:ReqAllLibraryModPkg(bload)
  if bload then
    local uuid = ModMgr:getUserDefaultModUUID()
    local modData = ModMgr:findModFromLibrary(uuid)
    local modDesc = ModMgr:getModDescByUUID(uuid)
    if modData and modDesc then
      ModEditorMgr:requestEditMod(modDesc, modData)
    end
  else
    ModEditorMgr:onleaveEditCurrentMod()
  end
end

function SceneEditorResourceList:InitData()
  self.data = {}
  self.isShowPreview = false
  self.isShowPreview2 = true
  self.LIBRARY = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  self.curLibrary = GetInst("ResourceLibDataManager"):GetLibrary()
  self.pageIndex = {}
  self.pageIndex[self.LIBRARY.MAP] = 1
  self.pageIndex[self.LIBRARY.RES] = 1
  self.pageIndex[self.LIBRARY.STORE] = 1
  self.firstClassifyID = {}
  self.firstClassifyID[self.LIBRARY.MAP] = {}
  self.firstClassifyID[self.LIBRARY.RES] = {}
  self.firstClassifyID[self.LIBRARY.STORE] = {}
  self.secondClassifyID = {}
  self.secondClassifyID[self.LIBRARY.MAP] = {}
  self.secondClassifyID[self.LIBRARY.RES] = {}
  self.secondClassifyID[self.LIBRARY.STORE] = {}
  self.scrollToPoints = {}
  self.scrollToPoints[self.LIBRARY.MAP] = {}
  self.scrollToPoints[self.LIBRARY.RES] = {}
  self.scrollToPoints[self.LIBRARY.STORE] = {}
  self.singleCheckList = {}
  self.singleCheckList[self.LIBRARY.MAP] = {}
  self.singleCheckList[self.LIBRARY.RES] = {}
  self.singleCheckList[self.LIBRARY.STORE] = {}
  self.singleCheckEmptyID = -999
  local data = GetInst("SceneEditorResourceUIHelp"):GetListHistory()
  if data then
    self.pageIndex = data.pageIndex
    self.firstClassifyID = data.firstClassifyID
    self.secondClassifyID = data.secondClassifyID
    self.scrollToPoints = data.scrollToPoints
    GetInst("SceneEditorResourceUIHelp"):RecodeListHistory(nil)
  end
  self.isOpenManager = false
end

function SceneEditorResourceList:InitUI()
  print("SceneEditorResourceList:InitUI 2")
  self.widgets = {}
  self.url = {}
  self.key = {}
  self.widgets.main = self.root:getChildByPath("main.list")
  self._controler = self.widgets.main:getController("c1")
  self.widgets.list = self.widgets.main:getChild("midlist")
  self.widgets.list:setVirtual()
  self.widgets.list:setMovePass(true)
  self.bScrolling = false
  GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemProvider", function(comp, index)
    return self:MidListItemProvider(comp, index)
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:MidlistItemRenderer(comp, idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_Scroll, cc.handler(self, self.OnMidListScroll))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ScrollEnd, cc.handler(self, self.OnMidListScrollEnd))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_TouchBegin, cc.handler(self, self.OnMidListTouchBegin))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_TouchEnd, cc.handler(self, self.OnMidListTouchEnd))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_MouseWheel, cc.handler(self, self.OnMidListMouseWheel))
  self.LIST_INTERVAL = 35
  self.scrollPane = self.widgets.list:getScrollPane()
  if self.scrollPane then
    self.scrollPane:setScrollStep(self.LIST_INTERVAL)
    GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widgets.list, 2.5)
  end
  self.widgets.pageList = self.widgets.main:getChild("leftlist")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.pageList, UIEventType_Scroll, cc.handler(self, self.OnPageListScroll))
  self.widgets.degreeBar = self.widgets.main:getChild("degreeBar")
  if self.widgets.degreeBar then
    self.widgets.degreeBarList = self.widgets.degreeBar:getChild("list")
  end
  self.widgets.rightList = self.widgets.main:getChild("rightlist")
  self.widgets.itemTitle = self.widgets.main:getChild("itemTitle")
  if self.widgets.itemTitle and self.widgets.itemTitle.getResourceURL then
    self.url.itemTitle = self.widgets.itemTitle:getResourceURL()
  end
  self.widgets.itemShortcut = self.widgets.main:getChild("itemShortcut")
  if self.widgets.itemShortcut and self.widgets.itemShortcut.getResourceURL then
    self.url.itemShortcut = self.widgets.itemShortcut:getResourceURL()
  end
  self.widgets.itemThumbnail = self.widgets.main:getChild("itemThumbnail")
  if self.widgets.itemThumbnail and self.widgets.itemThumbnail.getResourceURL then
    self.url.itemThumbnail = self.widgets.itemThumbnail:getResourceURL()
  end
  self.widgets.itemShortcutNew = self.widgets.main:getChild("itemShortcutNew")
  if self.widgets.itemShortcutNew and self.widgets.itemShortcutNew.getResourceURL then
    self.url.itemShortcutNew = self.widgets.itemShortcutNew:getResourceURL()
  end
  self.widgets.itemThumbnailNew = self.widgets.main:getChild("itemThumbnailNew")
  if self.widgets.itemThumbnailNew and self.widgets.itemThumbnailNew.getResourceURL then
    self.url.itemThumbnailNew = self.widgets.itemThumbnailNew:getResourceURL()
  end
  self.widgets.empty = self.widgets.main:getChild("empty")
  self.widgets.emptyBkg = self.widgets.main:getChild("emptyBkg")
  self.widgets.emptyText = self.widgets.main:getChild("emptyText")
end

function SceneEditorResourceList:Refresh()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  self.curLibrary = GetInst("ResourceLibDataManager"):GetLibrary()
  self:RefreshLeftData()
end

function SceneEditorResourceList:ChangeListControlStatus(index)
  self._controler:setSelectedIndex(index)
end

function SceneEditorResourceList:GetListControlStatus()
  return self._controler:getSelectedIndex()
end

function SceneEditorResourceList:GetIsShowPreview()
  local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
  if firstClassifyID == 11 or firstClassifyID == 12 then
    return self.isShowPreview2
  else
    return self.isShowPreview
  end
end

function SceneEditorResourceList:SetIsShowPreview(isShow)
  local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
  if firstClassifyID == 11 or firstClassifyID == 12 then
    self.isShowPreview2 = isShow
  else
    self.isShowPreview = isShow
  end
end

function SceneEditorResourceList:GetPageIndexAndFirstClassifyAndSecondClassify()
  local pageIndex = self.pageIndex[self.curLibrary]
  local firstClassifyID = self.firstClassifyID[self.curLibrary][pageIndex]
  local secondClassifyID = self.secondClassifyID[self.curLibrary][pageIndex][firstClassifyID]
  return pageIndex, firstClassifyID, secondClassifyID
end

function SceneEditorResourceList:RefreshLeftData()
  local pageCount = GetInst("ResourceLibDataManager"):GetPageCount()
  for pageIdx = 1, pageCount do
    local dataList = GetInst("ResourceLibDataManager"):GetFirstClassifyConfig(pageIdx)
    if not self.firstClassifyID[self.curLibrary][pageIdx] then
      for key, value in pairs(dataList) do
        self.firstClassifyID[self.curLibrary][pageIdx] = value.classifyID
        break
      end
    end
    if not self.secondClassifyID[self.curLibrary][pageIdx] then
      self.secondClassifyID[self.curLibrary][pageIdx] = {}
    end
    for _, value in pairs(dataList) do
      local dataList2 = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(pageIdx, value.classifyID)
      if not self.secondClassifyID[self.curLibrary][pageIdx][value.classifyID] then
        for _, value2 in ipairs(dataList2) do
          self.secondClassifyID[self.curLibrary][pageIdx][value.classifyID] = value2.classifyID
          break
        end
      end
    end
  end
  self:RefreshPageList(pageCount)
  self:PageTo(self.pageIndex[self.curLibrary], false)
  local pageIndex, firstClassifyID, secondClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
  local dataList = GetInst("ResourceLibDataManager"):GetFirstClassifyData(pageIndex, firstClassifyID)
  self:RefreshMidlist(dataList, pageIndex, firstClassifyID)
  self:RefreshRight(pageIndex, firstClassifyID)
  self:OnRightListItemDown(secondClassifyID, false)
  self.widgets.degreeBar:setVisible(1 < pageCount)
  self.widgets.degreeBarList:removeChildren()
  for pageIdx = 1, pageCount do
    local point = self.widgets.degreeBarList:addItemFromPool()
    if point then
      point:setCustomData(pageIdx)
      local _self = self
      GetInst("MiniUIEventDispatcher"):addEventListener(point, UIEventType_Click, function(obj, context)
        if _self and _self.PageTo and _self.RefreshDegreeBar then
          _self:PageTo(pageIdx, false)
          _self:RefreshDegreeBar(pageIdx)
        end
      end)
    end
  end
  self:RefreshDegreeBar(pageIndex)
end

function SceneEditorResourceList:RefreshDegreeBar(pageIndex)
  local children = self.widgets.degreeBarList:getChildren()
  for index, value in ipairs(children) do
    local pageIdx = value:getCustomData()
    local controller = value:getController("status")
    if controller then
      controller:setSelectedIndex(pageIdx == pageIndex and 1 or 0)
    end
  end
end

function SceneEditorResourceList:RefreshPageList(count)
  if not self.widgets.pageList then
    return
  end
  local children = self.widgets.pageList:getChildren()
  if count > #children then
    for index = 1, count - #children do
      local item = self.widgets.pageList:addItemFromPool()
    end
  elseif count < #children then
    for index = 1, #children - count do
      self.widgets.pageList:removeChildAt(#children - index)
    end
  end
  children = self.widgets.pageList:getChildren()
  for index = 1, #children do
    local item = children[index]
    self:RefreshFirstClassify(item, index)
    item:setCustomData(index)
  end
end

function SceneEditorResourceList:RefreshFirstClassify(pageItem, pageIndex)
  local dataList = GetInst("ResourceLibDataManager"):GetFirstClassifyConfig(pageIndex)
  pageItem = tolua.cast(pageItem, "miniui.GButton")
  local itemNode = pageItem or tolua.cast(arg2, "miniui.GButton")
  local switch = G_CheckObjectUIShowEnable()
  local list = itemNode:getChild("list")
  if list then
    local count = table.num_pairs(dataList)
    local children = list:getChildren()
    if count > #children then
      for index = 1, count - #children do
        list:addItemFromPool()
      end
    elseif count < #children then
      for index = 1, #children - count do
        list:removeChildAt(#children - index)
      end
    end
    for index, data in pairs(dataList) do
      local item
      if data.classifyID ~= 16 or switch then
        item = list:getChildAt(index - 1)
      end
      if item and data then
        local curClassifyID = self.firstClassifyID[self.curLibrary][pageIndex]
        local select = item:getChild("select")
        if select then
          select:setVisible(data.classifyID == curClassifyID)
        end
        item:setTitle(data.classifyString)
        local _self = self
        if item.clickKey then
          GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.clickKey)
          item.clickKey = nil
        end
        item.clickKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
          local pageIndex = self.pageIndex[self.curLibrary]
          local sameFcID = self.firstClassifyID[self.curLibrary][pageIndex] == data.classifyID
          if _self and _self.OnLeftListItemDown and not sameFcID then
            _self:OnLeftListItemDown(data.classifyID, item)
          end
        end)
        local newNum = GetInst("ResourceLibDataManager"):GetFirstClassifyNewCount(pageIndex, data.classifyID)
        local redTag = item:getChild("redTag")
        local redTagNum = item:getChild("redTagNum")
        if redTag and redTagNum then
          if 0 < newNum then
            redTag:setVisible(true)
            redTagNum:setVisible(true)
            redTagNum:setText(tostring(newNum))
          else
            redTag:setVisible(false)
            redTagNum:setVisible(false)
          end
        end
        item:setCustomData(data.classifyID)
      end
    end
  end
end

function SceneEditorResourceList:RefreshPageListRedTag()
  if not self.widgets.pageList then
    return
  end
  local children = self.widgets.pageList:getChildren()
  local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
  for index1 = 1, #children do
    local item = children[index1]
    local pidx = item:getCustomData()
    if pidx == pageIndex then
      local list = item:getChild("list")
      local children2 = list:getChildren()
      for index2 = 1, #children2 do
        local item2 = children2[index2]
        local firstID = item2:getCustomData()
        local newNum = GetInst("ResourceLibDataManager"):GetFirstClassifyNewCount(pageIndex, firstID)
        local redTag = item2:getChild("redTag")
        local redTagNum = item2:getChild("redTagNum")
        if redTag and redTagNum then
          if 0 < newNum then
            redTag:setVisible(true)
            redTagNum:setVisible(true)
            redTagNum:setText(tostring(newNum))
          else
            redTag:setVisible(false)
            redTagNum:setVisible(false)
          end
        end
      end
    end
  end
end

function SceneEditorResourceList:GetSecondClassifyTitle(stringID, classId)
  if stringID and "string" == type(stringID) and "" ~= stringID then
    return stringID
  elseif stringID and "number" == type(stringID) and 0 ~= stringID then
    return GetS(stringID)
  end
  return GetS(166) .. tostring(classId)
end

function SceneEditorResourceList:OnLeftListItemDown(firstClassifyID, obj)
  local pageIndex = self.pageIndex[self.curLibrary]
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.show_first_classify)
  self.firstClassifyID[self.curLibrary][pageIndex] = firstClassifyID
  if obj and obj.getParent then
    local parent = obj:getParent()
    local selectIndex = 0
    if parent then
      local children = parent:getChildren()
      for i, child in ipairs(children) do
        local select = child:getChild("select")
        local index = child:getCustomData()
        if select then
          local visible = index == firstClassifyID
          select:setVisible(visible)
          if visible then
            selectIndex = i
          end
        end
      end
      if 0 < selectIndex then
        parent:scrollToView(selectIndex - 1, false)
      end
    end
  end
  GetInst("SceneEditorResourceUIHelp"):StopManage()
  local dataList = GetInst("ResourceLibDataManager"):GetFirstClassifyData(pageIndex, firstClassifyID)
  self:RefreshMidlist(dataList, pageIndex, firstClassifyID, true)
  self:RefreshRight(pageIndex, firstClassifyID)
  local secondClassifyID = self.secondClassifyID[self.curLibrary][pageIndex][firstClassifyID]
  self:OnRightListItemDown(secondClassifyID, false)
  self:RefreshDegreeBar(pageIndex)
  if firstClassifyID == 10 then
    local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
    if not next(skuInfoCache) then
      GetInst("ResourceService"):ReqPlayerSkuData()
    end
  end
end

function SceneEditorResourceList:SelectLeftListItem(pageIndex, firstClassifyID)
  local children = self.widgets.pageList:getChildren()
  local button, child, child2
  for i1 = 1, #children do
    child = children[i1]
    local pIndex = child:getCustomData()
    if pIndex == pageIndex then
      local list = child:getChild("list")
      if list then
        local children2 = list:getChildren()
        for i2 = 1, #children2 do
          child2 = children2[i2]
          local fid = child2:getCustomData()
          if fid == firstClassifyID then
            button = child2
            break
          end
        end
      end
    end
  end
  if button then
    self:OnLeftListItemDown(firstClassifyID, button)
  end
end

function SceneEditorResourceList:OnPageListScroll(context)
  local scrollPane = self.widgets.pageList:getScrollPane()
  local pageIndex = self.pageIndex[self.curLibrary]
  if scrollPane and scrollPane.getPageY then
    local p = scrollPane:getPageY() + 1
    if p ~= pageIndex then
      self.pageIndex[self.curLibrary] = p
      pageIndex = p
      local firstClassifyID = self.firstClassifyID[self.curLibrary][pageIndex]
      local secondClassifyID = self.secondClassifyID[self.curLibrary][pageIndex][firstClassifyID]
      local dataList = GetInst("ResourceLibDataManager"):GetFirstClassifyData(pageIndex, firstClassifyID)
      self:RefreshMidlist(dataList, pageIndex, firstClassifyID, true)
      self:RefreshRight(pageIndex, firstClassifyID)
      self:OnRightListItemDown(secondClassifyID, false)
      self:RefreshDegreeBar(pageIndex)
      GetInst("SceneEditorResourceUIHelp"):StopManage()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.show_list_page)
    end
  end
end

function SceneEditorResourceList:PageTo(pageIndex, isAni)
  if pageIndex ~= self.pageIndex[self.curLibrary] then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.show_list_page)
  end
  local pageCount = GetInst("ResourceLibDataManager"):GetPageCount()
  if pageIndex <= pageCount and 0 < pageIndex then
    self.widgets.pageList:scrollToView(pageIndex - 1, isAni)
    self.pageIndex[self.curLibrary] = pageIndex
  end
end

function SceneEditorResourceList:RefreshRight(pageIndex, firstClassifyID)
  local listData = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(pageIndex, firstClassifyID)
  local keys = {}
  for sid, _ in pairs(self.secondNum or {}) do
    table.insert(keys, sid)
  end
  table.sort(keys, function(a, b)
    return a < b
  end)
  local findNoZero = false
  local findTheCur = false
  local tmpCurSecondClassifyID = self.secondClassifyID[self.curLibrary][pageIndex][firstClassifyID]
  local curSecondClassifyID = tmpCurSecondClassifyID
  for _, sid in ipairs(keys) do
    if self.secondNum[sid] and self.secondNum[sid].num and self.secondNum[sid].num > 0 then
      curSecondClassifyID = sid
      findNoZero = true
    elseif self.secondNum[sid].num == 0 and self.secondNum[sid].addButton == 1 and self:CanShowAddButton(firstClassifyID) then
      curSecondClassifyID = sid
      findNoZero = true
    elseif self.secondNum[sid].num == 0 and self.secondNum[sid].addButton == 2 and self:CanShowUploadButton(firstClassifyID) then
      curSecondClassifyID = sid
      findNoZero = true
    end
    if tmpCurSecondClassifyID == sid then
      findTheCur = true
    end
    if findTheCur and findNoZero then
      break
    end
  end
  self.secondClassifyID[self.curLibrary][pageIndex][firstClassifyID] = curSecondClassifyID
  print("tmpCurSecondClassifyID", tmpCurSecondClassifyID, curSecondClassifyID)
  local isCustomize = false
  if firstClassifyID == 11 or firstClassifyID == 12 or firstClassifyID == 13 then
    isCustomize = true
  elseif firstClassifyID == 14 and self.curLibrary == self.LIBRARY.MAP then
    isCustomize = true
  end
  self.widgets.rightList:removeChildren()
  for index, data in ipairs(listData) do
    local item = self.widgets.rightList:addItemFromPool()
    if item then
      self:RefreshRightItem(item, data, pageIndex, firstClassifyID, data.classifyID, curSecondClassifyID, isCustomize)
    end
  end
  if isCustomize then
    local item = self.widgets.rightList:addItemFromPool()
    if item then
      local controller = item:getController("status")
      if controller then
        controller:setSelectedIndex(2)
      end
      item:setTitle(GetS(300046))
      local _self = self
      GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
        if _self and _self.OnRightListAddDown then
          _self:OnRightListAddDown()
        end
      end)
      item:setCustomData(-1)
    end
  end
end

function SceneEditorResourceList:RefreshRightItem(item, data, pageIndex, firstClassifyID, secondClassifyID, curSecondClassifyID, isCustomize)
  local controller = item:getController("status")
  if controller then
    local index = 0
    if self.isOpenManager and isCustomize then
      index = 1
    end
    controller:setSelectedIndex(index)
  end
  local operateBtn = item:getChild("operate")
  if operateBtn then
    local _self = self
    GetInst("MiniUIEventDispatcher"):addEventListener(operateBtn, UIEventType_Click, function(obj, context)
      if _self and _self.OnRightListOperateDown then
        _self:OnRightListOperateDown(secondClassifyID, operateBtn)
      end
    end)
    operateBtn:setCustomData(secondClassifyID)
  end
  local select = item:getChild("select")
  if select then
    select:setVisible(secondClassifyID == curSecondClassifyID)
  end
  local bg = item:getChild("bg")
  if bg then
    bg:setVisible(secondClassifyID ~= curSecondClassifyID)
  end
  item:setTitle(self:GetSecondClassifyTitle(data.classifyString, secondClassifyID))
  local _self = self
  GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
    if _self and _self.OnRightListItemDown then
      _self:OnRightListItemDown(secondClassifyID, true)
    end
  end)
  local redTag = item:getChild("redTag")
  if redTag then
    local has = GetInst("ResourceLibDataManager"):GetSecondClassifyHasNew(pageIndex, firstClassifyID, secondClassifyID)
    redTag:setVisible(has)
  end
  item:setCustomData(secondClassifyID)
  self:RefreshRightItemGray(item, firstClassifyID, secondClassifyID, isCustomize)
end

function SceneEditorResourceList:RefreshCustomize(pageIndex, firstClassifyID)
  local pageIndex = self.pageIndex[self.curLibrary]
  local firstClassifyID = self.firstClassifyID[self.curLibrary][pageIndex]
  local isCustomize = false
  if firstClassifyID == 11 or firstClassifyID == 12 or firstClassifyID == 13 then
    isCustomize = true
  elseif firstClassifyID == 14 and self.curLibrary == self.LIBRARY.MAP then
    isCustomize = true
  end
  if isCustomize then
    local addItem
    local children = self.widgets.rightList:getChildren()
    local child
    for i = 1, #children do
      child = children[i]
      local secondClassifyID = child:getCustomData()
      if secondClassifyID ~= -1 then
        local controller = child:getController("status")
        if controller then
          controller:setSelectedIndex(self.isOpenManager and 1 or 0)
        end
        self:RefreshRightItemGray(child, firstClassifyID, secondClassifyID, isCustomize)
      else
        addItem = child
      end
    end
    if nil == addItem then
      local item = self.widgets.rightList:addItemFromPool()
      if item then
        local controller = item:getController("status")
        if controller then
          controller:setSelectedIndex(2)
        end
        item:setTitle(GetS(300046))
        local _self = self
        GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
          if _self and _self.OnRightListAddDown then
            _self:OnRightListAddDown()
          end
        end)
        item:setCustomData(-1)
      end
    end
  end
end

function SceneEditorResourceList:OnRightListItemDown(secondClassifyID, isAni)
  local pageIndex = self.pageIndex[self.curLibrary]
  local firstClassifyID = self.firstClassifyID[self.curLibrary][pageIndex]
  if self.secondClassifyID[self.curLibrary][pageIndex][firstClassifyID] then
    self.secondClassifyID[self.curLibrary][pageIndex][firstClassifyID] = secondClassifyID
  end
  self:RefreshRightItemSelect(secondClassifyID)
  local secondClassifyList = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(pageIndex, firstClassifyID)
  local tmpSecondClassifyID = 10000 + firstClassifyID
  for _, secondConfig in ipairs(secondClassifyList) do
    if secondConfig.classifyID == secondClassifyID then
      tmpSecondClassifyID = secondClassifyID
      break
    end
  end
  if tmpSecondClassifyID then
    local distance = self.scrollToPoints[self.curLibrary][tmpSecondClassifyID]
    if distance then
      isAni = false
      local distance2 = distance - 1
      if self.allListData and distance2 > #self.allListData then
        distance2 = #self.allListData - 1
      end
      if 0 < distance2 then
        self.widgets.list:scrollToView(distance2, isAni)
      else
        self.widgets.list:scrollToView(distance, isAni)
      end
    end
  end
  self.bTouchMidList = false
end

function SceneEditorResourceList:OnRightListOperateDown(classifyID, btn)
  local btnPos = btn:localToGlobal({x = 0, y = 0})
  local _pageIndex, _firstClassifyID, _secondClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
  local param = {
    pageID = _pageIndex,
    firstClassifyID = _firstClassifyID,
    secondClassifyID = classifyID,
    pos = btnPos
  }
  self.msgHandler:dispatcher(SceneEditorUIDef.common.show_resource_list_popup, param)
end

function SceneEditorResourceList:OnRightListAddDown()
  local _pageIndex, _firstClassifyID, _secondClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
  local param = {
    pageID = _pageIndex,
    firstClassifyID = _firstClassifyID,
    secondClassifyID = _secondClassifyID
  }
  self:OnAddFolder(param)
end

function SceneEditorResourceList:RefreshRightListRedTag()
  local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
  local children = self.widgets.rightList:getChildren()
  for index = 1, #children do
    local item = children[index]
    local secondID = item:getCustomData()
    local redTag = item:getChild("redTag")
    if redTag then
      local has = GetInst("ResourceLibDataManager"):GetSecondClassifyHasNew(pageIndex, firstClassifyID, secondID)
      redTag:setVisible(has)
    end
  end
end

function SceneEditorResourceList:OnAddFolder(param)
  self.m_addParam = param
  GetInst("UIManager"):Open("ResourceCenterAddFolder", {
    opType = "add",
    callback = function(name)
      self:AddFolder(name)
    end,
    name = ""
  })
end

function SceneEditorResourceList:AddFolder(folderName)
  if not self.m_addParam then
    return
  end
  if folderName == "" then
    ShowGameTips(GetS(3949), 3)
    return
  end
  if CheckFilterString(folderName) then
    return
  end
  if FilterMgr.GetFilterScore(folderName) then
    ShowGameTips(GetS(121), 3)
    return
  end
  if GetInst("SceneEditorMsgHandler") then
    self.m_addParam.folderName = folderName
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.create_folder, self.m_addParam)
  end
  if GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr") then
    GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):ReloadReourcesTable(false, self.curLibrary - 1)
  end
end

function SceneEditorResourceList:ShowPopup(pos)
  if self.popup then
    self.popup:setVisible(true)
    self.popup:setPosition(pos.x, pos.y)
  end
end

function SceneEditorResourceList:RefreshRightItemSelect(secondClassifyID)
  local children = self.widgets.rightList:getChildren()
  if children then
    for _, child in ipairs(children) do
      local select = child:getChild("select")
      local curClassifyID = child:getCustomData()
      if select then
        select:setVisible(curClassifyID == secondClassifyID)
      end
      local bg = child:getChild("bg")
      if bg then
        bg:setVisible(curClassifyID ~= secondClassifyID)
      end
    end
  end
end

function SceneEditorResourceList:RefreshRightItemGray(node, firstClassifyID, secondClassifyID, isCustomize)
  if self.secondNum and node then
    for sid, sencondNum in pairs(self.secondNum) do
      if secondClassifyID == sid then
        local bGray = false
        if sencondNum.num <= 0 then
          if self:CanShowAddButton(firstClassifyID) and sencondNum.addButton ~= 0 then
            bGray = false
          elseif firstClassifyID == 13 or firstClassifyID == 14 then
            bGray = false
          elseif self.isOpenManager and isCustomize then
            bGray = false
          else
            bGray = true
          end
        else
          bGray = false
        end
        if bGray then
          node:setTouchable(false)
          node:setAlpha(0.5)
        else
          node:setTouchable(true)
          node:setAlpha(1)
        end
      end
    end
  end
end

function SceneEditorResourceList:RefreshMidlistWithoutParam()
  local pageIndex = self.pageIndex[self.curLibrary]
  local firstClassifyID = self.firstClassifyID[self.curLibrary][pageIndex]
  local dataList = GetInst("ResourceLibDataManager"):GetFirstClassifyData(pageIndex, firstClassifyID)
  self:RefreshMidlist(dataList, pageIndex, firstClassifyID)
end

function SceneEditorResourceList:RefreshMidlist(dataList, pageIndex, firstClassifyID, returnToTop)
  local secondClassifyList = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(pageIndex, firstClassifyID)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorItem", true)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorBackpackItem", true)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorBackpackNewItem", true)
  GetInst("SceneEditorResourceUIHelp"):SetPage(pageIndex)
  GetInst("SceneEditorResourceUIHelp"):SetFirstClassify(firstClassifyID)
  if self:CanShowMultiGameEmpty(firstClassifyID) then
    self.widgets.list:setNumItems(0)
    self:SetEmptyVisible(true, GetS(300137))
  elseif dataList then
    local message = SceneEditorUIDef.common.close_preview
    if self:GetIsShowPreview() and self:CanShowPreview() then
      if table.num_pairs(secondClassifyList) == 0 then
        self:ChangeListControlStatus(3)
      else
        self:ChangeListControlStatus(2)
      end
      message = SceneEditorUIDef.common.open_preview
    else
      if table.num_pairs(secondClassifyList) == 0 then
        self:ChangeListControlStatus(1)
      else
        self:ChangeListControlStatus(0)
      end
      message = SceneEditorUIDef.common.close_preview
    end
    self.msgHandler:dispatcher(message)
    self.widgets.list:setAlign(0)
    self.widgets.list:setVerticalAlign(0)
    local iconFormat = 0
    if dataList[1] then
      iconFormat = dataList[1].iconFormat
      local columnNum, gap = self:GetColumn(iconFormat)
      self.widgets.list:setColumnCount(columnNum)
      self.widgets.list:setColumnGap(gap)
    else
      local columnNum, gap = self:GetColumn(iconFormat)
      self.widgets.list:setColumnCount(columnNum)
      self.widgets.list:setColumnGap(gap)
    end
    if firstClassifyID ~= 15 then
      dataList = self:ReOrderList(dataList)
    end
    self:FormatAllListData(dataList, secondClassifyList, firstClassifyID)
    local isEmpty = dataList == nil or #dataList <= 0
    self:UpdateSingleCheckListState(self.allListData, isEmpty, firstClassifyID)
    self.widgets.list:setNumItems(#self.allListData)
    self:SetEmptyVisible(0 == #self.allListData)
    if returnToTop then
      self.widgets.list:scrollToView(0, false)
      if self.scrollPane then
        self.scrollPane:setPosY(0)
        if self.allListData[1] and self.allListData[1].type ~= 1 then
          self.scrollPane:setPosY(-100)
        end
      end
    end
  else
    self:UpdateSingleCheckListState(self.allListData, true, firstClassifyID)
    self.widgets.list:setNumItems(0)
    self:SetEmptyVisible(true)
  end
  local param = {}
  param.pageIndex = pageIndex
  param.firstClassifyID = firstClassifyID
  self.msgHandler:dispatcher(SceneEditorUIDef.common.refresh_resource_pool, param)
end

function SceneEditorResourceList:ReOrderList(dataList)
  local list = {}
  for index, value in ipairs(dataList) do
    local reIndex = #dataList + 1 - index
    list[reIndex] = value
  end
  return list
end

function SceneEditorResourceList:FormatAllListData(dataList, secondList, firstClassify)
  local formatDataList = self:FillFormatDataList(dataList, secondList, firstClassify)
  self.allListData = self:FillAllDataList(formatDataList, secondList)
end

function SceneEditorResourceList:FillFormatDataList(dataList, secondList, firstClassify)
  local addItemRecode = {}
  local formatDataList = {}
  local _firstClassify = 0
  local _iconFormat = 0
  self.secondNum = {}
  for index, value in ipairs(secondList) do
    self.secondNum[value.classifyID] = {}
    self.secondNum[value.classifyID].num = 0
    self.secondNum[value.classifyID].addButton = value.addButton
    self.secondNum[value.classifyID].title = value.classifyString
    self.secondNum[value.classifyID].firstClassifyID = value.firstClassifyID or firstClassify
  end
  local isFirstData = true
  for _, value in pairs(dataList) do
    if self.secondNum[value.secondClassify] then
      self.secondNum[value.secondClassify].num = self.secondNum[value.secondClassify].num + 1
      if isFirstData then
        _firstClassify = value.firstClassify
        _iconFormat = value.iconFormat
      end
    end
    if formatDataList[value.secondClassify] or formatDataList.default then
      local list = formatDataList[value.secondClassify] or formatDataList.default
      table.insert(list, {type = 2, data = value})
    else
      local newList
      if value.secondClassify then
        formatDataList[value.secondClassify] = {}
        newList = formatDataList[value.secondClassify]
      else
        formatDataList.default = {}
        newList = formatDataList.default
      end
      if newList then
        local config = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(value.page, value.firstClassify)
        if table.num_pairs(config) == 0 then
        else
          local titleText = GetInst("ResourceLibDataManager"):GetSecondClassifyString(value.page, value.firstClassify, value.secondClassify)
          local data = {
            firstClassify = value.firstClassify,
            secondClassify = value.secondClassify,
            titleText = titleText
          }
          table.insert(newList, {type = 1, data = data})
        end
        if (value.addButton == 1 or value.addButton == 2) and (self:CanShowAddButton(value.firstClassify) or self:CanShowUploadButton(value.firstClassify)) then
          local recode
          if value.secondClassify then
            recode = addItemRecode[value.secondClassify]
          else
            recode = addItemRecode.default
          end
          if not recode then
            recode = true
            local data = {
              firstClassify = value.firstClassify,
              secondClassify = value.secondClassify,
              iconFormat = value.iconFormat
            }
            table.insert(newList, {
              type = 3,
              data = data,
              addButton = value.addButton
            })
          end
        end
        table.insert(newList, {type = 2, data = value})
      end
    end
  end
  for index, value in pairs(self.secondNum) do
    if value.num == 0 and (value.addButton == 1 or value.addButton == 2) and (self:CanShowAddButton(value.firstClassifyID) or self:CanShowUploadButton(value.firstClassifyID)) and not formatDataList[index] then
      formatDataList[index] = {}
      if value.firstClassifyID then
        _firstClassify = value.firstClassifyID
      end
      local data = {
        firstClassify = _firstClassify,
        secondClassify = index,
        titleText = value.title
      }
      table.insert(formatDataList[index], {type = 1, data = data})
      local data = {
        firstClassify = _firstClassify,
        secondClassify = index,
        iconFormat = _iconFormat
      }
      table.insert(formatDataList[index], {type = 3, data = data})
    end
  end
  if 0 == #dataList then
    if self:CanShowAddButton(firstClassify) and (firstClassify == 5 or firstClassify == 10) then
      formatDataList[1] = {}
      local data = {
        firstClassify = firstClassify,
        secondClassify = 0,
        iconFormat = 1
      }
      table.insert(formatDataList[1], {type = 3, data = data})
    end
    if self:CanShowUploadButton(firstClassify) and (firstClassify == 13 or firstClassify == 14) and 0 == table.num_pairs(self.secondNum) then
      formatDataList[1] = {}
      local data = {
        firstClassify = firstClassify,
        secondClassify = 0,
        iconFormat = 0
      }
      table.insert(formatDataList[1], {type = 3, data = data})
    end
    if self:CanShowAddButton(firstClassify) and firstClassify == 7 then
      formatDataList[1] = {}
      local data = {
        firstClassify = firstClassify,
        secondClassify = 0,
        iconFormat = 0
      }
      table.insert(formatDataList[1], {type = 3, data = data})
    end
  end
  return formatDataList
end

function SceneEditorResourceList:CanShowAddButton(firstClassifyID)
  if firstClassifyID then
    if firstClassifyID == SceneEditorResourceDef.firstClassType.model and self.curLibrary == self.LIBRARY.RES then
      if not check_apiid_ver_conditions(ns_version.resource_import_model, false) then
        return false
      end
      return true
    end
    if not GetInst("UGCCommon"):IsSingleGame() and self.curLibrary == self.LIBRARY.MAP and (firstClassifyID == 1 or firstClassifyID == 2 or firstClassifyID == 3) then
      return false
    end
  end
  return self.curLibrary == self.LIBRARY.MAP
end

function SceneEditorResourceList:CanShowUploadButton(firstClassifyID)
  if firstClassifyID and firstClassifyID == SceneEditorResourceDef.firstClassType.pic then
    if RC_CustomPicLibIsOpen() then
      return true
    else
      return false
    end
  end
  if self.curLibrary == self.LIBRARY.RES then
    return true
  end
  return false
end

function SceneEditorResourceList:CanShowPreview()
  local can = false
  if self.parent and self.parent.GetCurViewMenu then
    local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
    local libType = SceneEditorResourceDef.showlib.map
    if self.curLibrary == self.LIBRARY.MAP then
      libType = SceneEditorResourceDef.showlib.map
    else
      libType = SceneEditorResourceDef.showlib.res
    end
    local viewMenu = self.parent:GetCurViewMenu(libType, firstClassifyID)
    if viewMenu and "table" == type(viewMenu) then
      for key, value in pairs(viewMenu) do
        if value == 5 then
          can = true
        end
      end
    end
  end
  return can
end

function SceneEditorResourceList:FillAllDataList(formatDataList, secondList)
  local allListData = {}
  local min = 65536
  local dataIndex = 1
  local lastNum = 0
  local lastIconFormat = 0
  local lastFirstClassify, lastSecondClassify
  local columnNum, gap = self:GetColumn(0)
  local lenght = table.num_pairs(formatDataList)
  for index = 1, lenght do
    if #secondList == 0 then
      for key, _ in pairs(formatDataList) do
        if key < min then
          min = key
        end
      end
    else
      for _, value in ipairs(secondList) do
        if formatDataList[value.classifyID] then
          min = value.classifyID
          break
        end
      end
    end
    local list = formatDataList[min]
    if list then
      if 0 < lastNum and lastFirstClassify and lastSecondClassify then
        local tmpColumnNum = columnNum
        if 0 ~= tmpColumnNum then
          local need = tmpColumnNum - lastNum % tmpColumnNum
          if tmpColumnNum > need then
            for idx = 1, need do
              local data = {
                firstClassify = lastFirstClassify,
                secondClassify = lastSecondClassify,
                isTitle = false,
                iconFormat = lastIconFormat
              }
              allListData[dataIndex] = {type = 4, data = data}
              dataIndex = dataIndex + 1
            end
          end
        end
        lastNum = 0
        lastIconFormat = 0
        lastFirstClassify = nil
        lastSecondClassify = nil
      end
      for _, value in pairs(list) do
        allListData[dataIndex] = value
        if value.type == 1 then
          self.scrollToPoints[self.curLibrary][value.data.secondClassify] = dataIndex
          allListData[dataIndex].data.secondIndex = index
        end
        dataIndex = dataIndex + 1
        if value.type == 1 then
          for idx = 1, columnNum - 1 do
            local data = {
              firstClassify = lastFirstClassify,
              secondClassify = lastSecondClassify,
              isTitle = true
            }
            allListData[dataIndex] = {type = 4, data = data}
            dataIndex = dataIndex + 1
          end
        elseif value.type == 2 or value.type == 3 or value.type == 5 then
          lastNum = lastNum + 1
          lastFirstClassify = value.data.firstClassify
          lastSecondClassify = value.data.secondClassify
          lastIconFormat = value.data.iconFormat
        end
      end
      formatDataList[min] = nil
      min = 65536
    end
  end
  return allListData
end

function SceneEditorResourceList:GetColumn(iconFormat)
  local columnNum = 8
  local gap = 4
  local listWidth = self.widgets.list:getWidth() - 10
  local listItemWidth = self.widgets.itemShortcut:getWidth()
  if iconFormat == 1 then
    listItemWidth = self.widgets.itemThumbnail:getWidth()
  end
  if 0 < listWidth and 0 < listItemWidth then
    columnNum = math.floor(listWidth / listItemWidth)
    if 0 == listWidth % listItemWidth and 1 < columnNum then
      columnNum = columnNum - 1
      gap = listItemWidth / (columnNum - 1)
    else
      local maxGap = listWidth % listItemWidth
      gap = maxGap / (columnNum - 1)
      if iconFormat == 1 then
        gap = maxGap / (columnNum + 1)
      end
    end
  end
  return columnNum, gap
end

function SceneEditorResourceList:AddExtendData(value)
  if value.firstClassify == SceneEditorResourceDef.firstClassType.UI then
    local editorModel
    if self.curLibrary == self.LIBRARY.MAP then
      editorModel = GetInst("UIEditorModelManager"):getMapModel(value.resourceID)
    elseif self.curLibrary == self.LIBRARY.RES then
      editorModel = GetInst("UIEditorModelManager"):getTotalModel(value.resourceID)
    end
    if editorModel then
      value.img = editorModel:getPicPath()
    end
    value.text = editorModel:getName()
  end
  return value
end

function SceneEditorResourceList:MidlistItemRenderer(comp, idx, obj)
  local data = self.allListData[idx + 1]
  local itemNode = tolua.cast(obj, "miniui.GButton")
  if data and itemNode then
    if itemNode.newItemKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(itemNode, itemNode.newItemKey)
      itemNode.newItemKey = nil
    end
    if itemNode.uploadItemKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(itemNode, itemNode.uploadItemKey)
      itemNode.uploadItemKey = nil
    end
    if itemNode.luaScript and itemNode.luaScript.SetCustomData then
      itemNode.luaScript:SetCustomData({
        itemData = data.data,
        libID = self.curLibrary,
        disable = true
      })
    end
    data.data.mainListIdx = idx
    itemNode:setName(string.format("midList_%d_%d", data.type, idx))
    if data.type == 1 then
      self:RefreshMidListTitle(itemNode, data.data, data.type)
    elseif data.type == 2 then
      if data.data.iconFormat == 0 then
        self:RefreshMidListItemShortcut(itemNode, data.data, data.type)
      elseif data.data.iconFormat == 1 then
        self:RefreshMidListItemThumb(itemNode, data.data, data.type)
      end
    elseif data.type == 3 then
      if data.data.iconFormat == 0 then
        self:RefreshMidListItemShortcutNew(itemNode, data.data, data.type)
      elseif data.data.iconFormat == 1 then
        self:RefreshMidListItemThumbNew(itemNode, data.data, data.type)
      end
    elseif data.type == 4 then
      self:RefreshEmptyItem(itemNode, data.data, data.type)
    end
  end
end

function SceneEditorResourceList:MidListItemProvider(comp, index)
  local data = self.allListData[index + 1]
  if not data then
    return "ui://ugc_sceneeditor/ItemTitle"
  end
  if data.type == 1 then
    if self.url.itemTitle then
      return self.url.itemTitle
    else
      return "ui://ugc_sceneeditor/ItemTitle"
    end
  elseif data.type == 2 then
    if data.data.iconFormat == 0 then
      if self.url.itemShortcut then
        return self.url.itemShortcut
      else
        return "ui://ugc_sceneeditor/ItemShortcut"
      end
    elseif data.data.iconFormat == 1 then
      if self.url.itemThumbnail then
        return self.url.itemThumbnail
      else
        return "ui://ugc_sceneeditor/ItemThumbnail"
      end
    end
  elseif data.type == 3 then
    if data.data.iconFormat == 0 then
      if self.url.itemShortcutNew then
        return self.url.itemShortcutNew
      else
        return "ui://ugc_sceneeditor/ItemShortcutNew"
      end
    elseif data.data.iconFormat == 1 then
      if self.url.itemThumbnailNew then
        return self.url.itemThumbnailNew
      else
        return "ui://ugc_sceneeditor/ItemThumbnailNew"
      end
    end
  elseif data.type == 4 then
    if data.data.isTitle then
      if self.url.itemTitle then
        return self.url.itemTitle
      else
        return "ui://ugc_sceneeditor/ItemTitle"
      end
    elseif data.data.iconFormat == 0 then
      if self.url.itemShortcutNew then
        return self.url.itemShortcutNew
      else
        return "ui://ugc_sceneeditor/ItemShortcutNew"
      end
    elseif data.data.iconFormat == 1 then
      if self.url.itemThumbnailNew then
        return self.url.itemThumbnailNew
      else
        return "ui://ugc_sceneeditor/ItemThumbnailNew"
      end
    end
  elseif data.type == 5 then
    if self.url.itemShortcutNew then
      return self.url.itemShortcutNew
    else
      return "ui://ugc_sceneeditor/ItemShortcutNew"
    end
  end
  return "ui://ugc_sceneeditor/ItemTitle"
end

function SceneEditorResourceList:RefreshMidListTitle(item, data, type)
  item:setVisible(true)
  local title = item:getChild("title")
  item:setVisible(true)
  local tx = data.titleText or ""
  title:setText(tx .. ":")
  self:SetItemCustomData(item, data, type)
end

function SceneEditorResourceList:RefreshMidListItemShortcut(item, data, type)
  if data then
    item:setVisible(true)
    local icon = item:getChild("icon_item")
    icon:setVisible(true)
    if icon and data.resourceID then
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.SceneEditorBackpackItem.new({
          node = item,
          parentNode = self.widgets.list
        })
        itemLuaScript = item.luaScript
      end
      self:SetItemCustomData(item, data, type)
      itemLuaScript:SetCustomData({
        itemData = data,
        libID = self.curLibrary,
        isSearch = false
      })
      itemLuaScript:Refresh(item)
    end
  end
end

function SceneEditorResourceList:RefreshMidListItemShortcutNew(item, data, type)
  item:setVisible(true)
  item:getChild("name"):setText(GetS(14518))
  item:removeEventListener(UIEventType_Click, 101)
  if data.firstClassify == 11 then
    local foldIndex = data.secondClassify or 1
    item:addEventListener(UIEventType_Click, function(context)
      if self and self.OnAddModelButtonDown then
        self:OnAddModelButtonDown(foldIndex)
      end
    end, 101)
  elseif data.firstClassify == 12 then
    item:addEventListener(UIEventType_Click, function(context)
      if self and self.OnAddActionButtonDown then
        self:OnAddActionButtonDown()
      end
    end, 101)
  elseif data.firstClassify == 13 then
    local foldIndex = data.secondClassify or 1
    item:addEventListener(UIEventType_Click, function(context)
      threadpool:work(function()
        threadpool:wait(0.02)
        if self and self.OnAddPicButtonDown then
          self:OnAddPicButtonDown(foldIndex)
        end
      end)
    end, 101)
  elseif data.firstClassify == 14 then
    local audioType = -1
    if data.secondClassify == 101 then
      audioType = 1
    elseif data.secondClassify == 102 then
      audioType = 2
    elseif self.curLibrary == self.LIBRARY.MAP then
      audioType = 3
    end
    if audioType ~= -1 then
      local foldIndex = data.secondClassify or 1
      item:addEventListener(UIEventType_Click, function(context)
        threadpool:work(function()
          threadpool:wait(0.02)
          if self and self.OnAddAudioButtonDown then
            self:OnAddAudioButtonDown(audioType, foldIndex)
          end
        end)
      end, 101)
    end
  elseif data.firstClassify == SceneEditorResourceDef.firstClassType.object then
    local foldIndex = data.secondClassify or 1
    item:addEventListener(UIEventType_Click, function(context)
      threadpool:work(function()
        threadpool:wait(0.02)
        if self and self.OnAddObjectButtonDown then
          self:OnAddObjectButtonDown(foldIndex)
        end
      end)
    end, 101)
  elseif data then
    local itemLuaScript = item.luaScript
    if not itemLuaScript then
      item.luaScript = ClassList.SceneEditorBackpackNewItem.new({
        node = item,
        parentNode = self.widgets.list
      })
      itemLuaScript = item.luaScript
    end
    self:SetItemCustomData(item, data, type)
    itemLuaScript:SetCustomData({
      itemData = data,
      libID = self.curLibrary
    })
  end
end

function SceneEditorResourceList:RefreshMidListItemThumb(item, data, type)
  if data then
    item:setVisible(true)
    if data.resourceID then
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.SceneEditorBackpackItem.new({
          node = item,
          parentNode = self.widgets.list
        })
        itemLuaScript = item.luaScript
      end
      itemLuaScript:SetCustomData({
        itemData = data,
        libID = self.curLibrary,
        isSearch = false
      })
      itemLuaScript:Refresh(item)
      self:SetItemCustomData(item, data, type)
    end
  end
end

function SceneEditorResourceList:RefreshMidListItemThumbNew(item, data, type)
  if data then
    item:setVisible(true)
    item:getChild("name"):setText(GetS(14518))
    local itemLuaScript = item.luaScript
    if not itemLuaScript then
      item.luaScript = ClassList.SceneEditorBackpackNewItem.new({
        node = item,
        parentNode = self.widgets.list
      })
      itemLuaScript = item.luaScript
    end
    itemLuaScript:SetCustomData({
      itemData = data,
      libID = self.curLibrary
    })
    self:SetItemCustomData(item, data, type)
  end
end

function SceneEditorResourceList:RefreshEmptyItem(item, data, type)
  item:setVisible(false)
  local itemLuaScript = item.luaScript
  if itemLuaScript and itemLuaScript.SetCustomData then
    itemLuaScript:SetCustomData({itemData = data})
  end
  self:SetItemCustomData(item, data, type)
end

function SceneEditorResourceList:OnAddModelButtonDown(folderIndex)
  local transData = {
    folderIndex = folderIndex,
    firstClassType = SceneEditorResourceDef.firstClassType.model
  }
  UGCGetInst("UGCMapResourceImport"):ImportNewResource(transData)
end

function SceneEditorResourceList:OnAddActionButtonDown()
  self.msgHandler:dispatcher(SceneEditorUIDef.common.show_add_action)
end

function SceneEditorResourceList:OnAddPicButtonDown(folderIndex)
  local libraryVal = math.max(0, self.curLibrary - 1)
  local transData = {
    folderIndex = folderIndex,
    resClass = libraryVal,
    firstClassType = SceneEditorResourceDef.firstClassType.pic
  }
  UGCGetInst("UGCMapResourceImport"):ImportNewResource(transData)
end

function SceneEditorResourceList:OnAddAudioButtonDown(audioType, foldIndex)
  local transData = {
    folderIndex = foldIndex,
    audioType = audioType,
    firstClassType = SceneEditorResourceDef.firstClassType.music
  }
  UGCGetInst("UGCMapResourceImport"):ImportNewResource(transData)
end

function SceneEditorResourceList:OnAddObjectButtonDown(folderIndex)
  local libraryVal = math.max(0, self.curLibrary - 1)
  local transData = {
    folderIndex = folderIndex,
    resClass = libraryVal,
    firstClassType = SceneEditorResourceDef.firstClassType.object
  }
  UGCGetInst("UGCMapResourceImport"):ImportNewResource(transData)
end

function SceneEditorResourceList:SetItemCustomData(item, itemData, dataType)
  if type(itemData.resourceID) == "number" then
    item:setCustomData({
      itemId = itemData.resourceID,
      type = dataType,
      data = itemData
    })
  else
    item:setCustomData({
      itemId = 0,
      type = dataType,
      data = itemData
    })
  end
  if item.EffectFullPath then
    local model = item:getChild("model")
    if model then
      local modelView = model:getOrInitModelView()
      if modelView then
        modelView:deleteBackgroundEffect(item.EffectFullPath)
        item.EffectFullPath = nil
      end
    end
    local bg = item:getChild("img_bkg")
    if bg then
      bg:setColor({
        r = 224,
        g = 233,
        b = 242
      })
    end
  end
end

function SceneEditorResourceList:SetEmptyVisible(bShow, text)
  if self.widgets.empty then
    self.widgets.empty:setVisible(bShow)
  end
  if self.widgets.emptyBkg then
    self.widgets.emptyBkg:setVisible(bShow)
  end
  if self.widgets.emptyText then
    self.widgets.emptyText:setVisible(bShow)
    if nil == text then
      self.widgets.emptyText:setText(GetS(16145))
    else
      self.widgets.emptyText:setText(text)
    end
  end
  if self.widgets.list then
    self.widgets.list:setVisible(not bShow)
  end
end

function SceneEditorResourceList:UpdateSingleCheckListState(dataList, isEmpty, firstClassifyID)
  if isEmpty or dataList == nil or #dataList <= 0 then
    self.singleCheckList[self.curLibrary][firstClassifyID] = nil
    self.msgHandler:delayDispatcher(SceneEditorResourceDef.event.single_check_item_preview, {data = nil})
  end
  local firstData
  local isCheckSuccesss = false
  for key, value in pairs(dataList) do
    if value.type == 2 then
      firstData = firstData or value.data
      if self:UpdateSingleCheckFirstState(value.data) then
        isCheckSuccesss = true
      end
    end
  end
  if not isCheckSuccesss then
    self.singleCheckList[self.curLibrary][firstClassifyID] = nil
    if firstData then
      self:UpdateSingleCheckFirstState(firstData)
    end
  end
end

function SceneEditorResourceList:UpdateSingleCheckFirstState(data)
  local fcVal = self.singleCheckList[self.curLibrary][data.firstClassify]
  if fcVal == nil or type(data.resourceID) == type(fcVal) and fcVal == data.resourceID then
    self.singleCheckList[self.curLibrary][data.firstClassify] = data.resourceID
    data.isSingleSelect = true
    self.msgHandler:delayDispatcher(SceneEditorResourceDef.event.single_check_item_preview, {data = data})
    return true
  else
    data.isSingleSelect = false
    return false
  end
end

function SceneEditorResourceList:UpdateSingleCheckList(data)
  local fcVal = self.singleCheckList[self.curLibrary][data.firstClassify]
  if fcVal == nil or type(data.resourceID) ~= type(fcVal) or fcVal ~= data.resourceID then
    self.singleCheckList[self.curLibrary][data.firstClassify] = data.resourceID
  end
end

function SceneEditorResourceList:OnMidListScroll(obj, context)
  if not context then
    return
  end
  local input = context:getInput()
  local isTouchValid = false
  if input and input:getMouseWheelDelta() <= 0 and input:getTouch() then
    local touch = input:getTouch()
    local delta = touch:getDelta()
    if 0 < math.abs(delta.x) and 0 < math.abs(delta.y) then
      isTouchValid = true
    end
  end
  if not isTouchValid and self.bScrolling then
    self.bScrolling = false
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_list_scroll_end)
  elseif not self.bScrolling and isTouchValid then
    self.bScrolling = true
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_list_scroll_start)
  end
  if getglobal("MItemTipsFrame"):IsShown() then
    if 0 < getglobal("MItemTipsFrame"):GetClientID() then
      return
    end
    CurSelectGridIndex = -1
    HideMTipsInfo()
  end
  local panePosY = 0
  if self.scrollPane then
    panePosY = self.scrollPane:getPosY()
  end
  local paneHeight = self.scrollPane:getContentSize().height
  local listHeight = self.widgets.list:getHeight()
  local bRefresh = false
  if panePosY < 10 or math.abs(panePosY + listHeight - paneHeight) < 10 then
    bRefresh = true
  elseif self.startPosY == nil then
    self.startPosY = panePosY
  else
    local cha = math.abs(panePosY - self.startPosY)
    if 10 < cha then
      self.startPosY = nil
      bRefresh = true
    end
  end
  if bRefresh and self.bTouchMidList then
    self:SyncScrollToRightList()
  end
  self.bTouchMidList = false
end

function SceneEditorResourceList:OnMidListScrollEnd(obj, context)
  self.bScrolling = false
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_list_scroll_end)
end

function SceneEditorResourceList:OnMidListTouchBegin(obj, context)
  self.bTouchMidList = true
end

function SceneEditorResourceList:OnMidListTouchEnd()
end

function SceneEditorResourceList:OnMidListMouseWheel()
  self.bTouchMidList = true
end

function SceneEditorResourceList:SyncScrollToRightList()
  if self.widgets.list then
    local children = self.widgets.list:getChildren()
    local panePosY = {x = 0, y = 0}
    local scrollPane = self.widgets.list:getScrollPane()
    if scrollPane then
      panePosY = scrollPane:getPosY()
    end
    local listHeight = self.widgets.list:getHeight()
    local paneHeight = self.scrollPane:getContentSize().height
    local min, secondClassifyID
    local secondNum = 0
    local pageIndex, firstClassifyID, curSecondClassifyID = self:GetPageIndexAndFirstClassifyAndSecondClassify()
    local secondConfig = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(pageIndex, firstClassifyID)
    for index = 1, #children do
      local child = children[index]
      if child then
        local data = child:getCustomData()
        if data and (data.type == 1 or data.type == 2) then
          local pos = child:getPosition()
          local height = child:getHeight()
          local cha = math.abs(pos.y + height / 2 - panePosY - listHeight / 2)
          if not min then
            min = cha
            secondClassifyID = data.data.secondClassify
          end
          if cha < min then
            min = cha
            secondClassifyID = data.data.secondClassify
          end
          if panePosY < 30 and secondConfig and secondConfig[1] then
            secondClassifyID = secondConfig[1].classifyID
            break
          end
          if math.abs(panePosY + listHeight - paneHeight) < 10 and secondConfig and 0 < #secondConfig then
            secondClassifyID = secondConfig[#secondConfig].classifyID
            break
          end
          if data.type == 1 then
            secondNum = secondNum + 1
          end
        end
      end
    end
    if secondNum >= table.num_pairs(secondConfig) then
      return
    end
    if secondClassifyID and curSecondClassifyID ~= secondClassifyID then
      self:RefreshRightItemSelect(secondClassifyID)
      if self.secondClassifyID[self.curLibrary][pageIndex][firstClassifyID] then
        self.secondClassifyID[self.curLibrary][pageIndex][firstClassifyID] = secondClassifyID
      end
    end
  end
end

function SceneEditorResourceList:SelectMidListModelItem(id)
  for index = 1, #self.allListData do
    if self.allListData[index].data and self.allListData[index].data.resId == id then
      self.widgets.list:scrollToView(index, false)
      break
    end
  end
  local children = self.widgets.list:getChildren()
  for index = 1, #children do
    local child = children[index]
    if child then
      local data = child:getCustomData()
      if data and data.data and data.data.resId == id and child.luaScript then
        if GetClientInfo():isPC() then
          child.luaScript:OnTouchEnd_PC(nil, nil, true)
        else
          child.luaScript:OnClick_Mobile(nil, nil, true)
        end
      end
    end
  end
end

function SceneEditorResourceList:CanShowMultiGameEmpty(firstClassifyID)
  if self.curLibrary == self.LIBRARY.MAP then
    if firstClassifyID == 4 then
      if not GetInst("UGCCommon"):IsHost() then
        return true
      end
    elseif firstClassifyID == 5 or firstClassifyID == 6 or firstClassifyID == 7 or firstClassifyID == 8 or firstClassifyID == 9 or firstClassifyID == 10 then
      if not GetInst("UGCCommon"):IsSingleGame() then
        return true
      end
    elseif firstClassifyID == 12 and not GetInst("UGCCommon"):IsSingleGame() then
      return true
    end
  end
  return false
end
