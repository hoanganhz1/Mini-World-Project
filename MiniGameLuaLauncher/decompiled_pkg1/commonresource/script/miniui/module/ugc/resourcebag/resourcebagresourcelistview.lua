local ResourceBagResourceListView = ClassEx("ResourceBagResourceListView")

function ResourceBagResourceListView:Create(param)
  return ClassList.ResourceBagResourceListView.new(param)
end

function ResourceBagResourceListView:Init(param)
  self.root = param.root
  self.secondClassifyID = {}
  self.secondClassifyID = 1
  self.secondClassifyIcon = {}
  self.singleCheckList = {}
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  self:InitUI()
end

function ResourceBagResourceListView:SetModel(model)
  self.model = model
end

function ResourceBagResourceListView:InitUI()
  self.widgets = {}
  self.key = {}
  self.widgets.typeList = self.root:getChild("typeList")
  self.key.typeListItemClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeList, UIEventType_ClickItem, function(obj, context)
    self:TypeListItemClick(obj, context)
  end)
  self.key.typeListItemRightClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeList, UIEventType_RightClickItem, function(obj, context)
    self:TypeListItemClick(obj, context)
  end)
  self.key.typeListTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeList, UIEventType_TouchBegin, function(obj, context)
    self:DropMousePickItem()
  end)
  self.widgets.styleList = self.root:getChild("styleList")
  self.key.styleListItemClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.styleList, UIEventType_ClickItem, function(obj, context)
    self:StyleListItemClick(obj, context)
  end)
  self.key.styleListItemRightClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.styleList, UIEventType_RightClickItem, function(obj, context)
    self:StyleListItemClick(obj, context)
  end)
  self.key.styleListTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.styleList, UIEventType_TouchBegin, function(obj, context)
    self:DropMousePickItem()
  end)
  self.styleListIndex = {}
  self.widgets.list = self.root:getChild("list")
  self.widgets.list:setVirtual()
  self.widgets.list:setMovePass(true)
  self.bScrolling = false
  GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemProvider", function(comp, index)
    return self:ListItemProvider(comp, index)
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:ListItemRenderer(comp, idx, obj)
  end)
  self.key.listClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ClickItem, function(obj, context)
    if self.ItemListClickItem then
      self:ItemListClickItem(obj, context)
    end
  end)
  self.key.listRightClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_RightClickItem, function(obj, context)
    if self.ItemListClickItem then
      self:ItemListClickItem(obj, context)
    end
  end)
  self.key.listScroll = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_Scroll, cc.handler(self, self.OnListScroll))
  self.key.listScrollEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ScrollEnd, cc.handler(self, self.OnListScrollEnd))
  self.key.listTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_TouchBegin, cc.handler(self, self.OnListTouchBegin))
  self.key.listTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_TouchEnd, cc.handler(self, self.OnListTouchEnd))
  self.key.listMouseWheel = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_MouseWheel, cc.handler(self, self.OnListMouseWheel))
  self.LIST_INTERVAL = 35
  self.widgets.scrollPane = self.widgets.list:getScrollPane()
  if self.widgets.scrollPane then
    self.widgets.scrollPane:setScrollStep(self.LIST_INTERVAL)
    GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widgets.list, 2.5)
  end
  if GetClientInfo():isMobile() then
    local scrollPane = self.widgets.list:getScrollPane()
    if scrollPane then
      local scrollBar = scrollPane:getVtScrollBar()
      if scrollBar then
        GetInst("MiniUIEventDispatcher"):addEventListener(scrollBar, UIEventType_TouchBegin, cc.handler(self, function()
          GetClientInfo():vibrate(10)
        end))
      end
    end
  end
  self.widgets.addBtn = self.root:getChild("addBtn")
  self.key.addBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.addBtn, UIEventType_Click, function(obj, context)
    local data = {}
    data.firstClassify = self.model:GetCurFirstClassifyID()
    self:AddSelectItem(data)
    self:DropMousePickItem()
    GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_BACKPACK", "BackPackAddRes", "click", {
      standby1 = data.firstClassify,
      standby2 = 1
    })
  end)
  local addIcon = self.widgets.addBtn:getChild("add")
  if addIcon then
    addIcon:setVisible(true)
  end
  local title = self.widgets.addBtn:getChild("title")
  if title then
    title:setText("  " .. title:getText())
  end
  self.widgets.libBtn = self.root:getChild("libBtn")
  self.key.libBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.libBtn, UIEventType_Click, function(obj, context)
    local firstClassify = self.model:GetCurFirstClassifyID()
    self.msgHandler:dispatcher(SceneEditorUIDef.common.hide_resource_bag)
    self.msgHandler:dispatcher(SceneEditorUIDef.common.hide_resource_shortcut)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool, {
      lib = 1,
      pageIndex = 1,
      firstClassifyID = firstClassify,
      hideResourceBag = true
    })
    self:DropMousePickItem()
    GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_BACKPACK", "BackPackResLib", "click")
  end)
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.key.closeBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.msgHandler then
      self.msgHandler:dispatcher(SceneEditorUIDef.common.hide_resource_bag)
    end
    self:DropMousePickItem(true)
  end)
  self.widgets.searchBtn = self.root:getChild("searchBtn")
  self.key.searchBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchBtn, UIEventType_Click, function(obj, context)
    if self.msgHandler then
      self.msgHandler:dispatcher(SceneEditorUIDef.common.open_resource_bag_search)
    end
    self:DropMousePickItem()
  end)
  self.widgets.searchText = self.root:getChild("searchText")
  self.widgets.search = self.root:getChild("search")
  self.widgets.searchCancelBtn = self.widgets.search:getChild("searchCancelBtn")
  self.key.searchCancelBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchCancelBtn, UIEventType_Click, function(obj, context)
    if self.msgHandler then
      self.msgHandler:dispatcher(SceneEditorUIDef.common.hide_resource_bag_search)
    end
  end)
  self.widgets.bgMask = self.root:getChild("bgMask")
  self.key.bgMask = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.bgMask, UIEventType_Click, function(obj, context)
    self:DropMousePickItem()
  end)
  self.widgets.listTitle = self.root:getChild("listTitle")
  self:ProcessMultiPlayer()
end

function ResourceBagResourceListView:OnRefresh()
  self:RefreshTypeList()
end

function ResourceBagResourceListView:OnRemove()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.typeList, self.key.typeListItemClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.typeList, self.key.typeListItemRightClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.typeList, self.key.typeListTouchBegin)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.styleList, self.key.styleListItemClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.styleList, self.key.styleListItemRightClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.styleList, self.key.styleListTouchBegin)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listScroll)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listScrollEnd)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listTouchBegin)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listTouchEnd)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listClickItem)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listRightClickItem)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listMouseWheel)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.addBtn, self.key.addBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.libBtn, self.key.libBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.key.closeBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchBtn, self.key.searchBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchCancelBtn, self.key.searchCancelBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.bgMask, self.key.bgMask)
  self.key = {}
end

function ResourceBagResourceListView:RefreshTypeList(modEditNew)
  if not self.model then
    return
  end
  local count = self.model:GetResTypeConfigNum()
  if not self.widgets.typeList then
    return
  end
  local children = self.widgets.typeList:getChildren()
  if count > #children then
    for index = 1, count - #children do
      local item = self.widgets.typeList:addItemFromPool()
    end
  elseif count < #children then
    for index = 1, #children - count do
      self.widgets.typeList:removeChildAt(#children - index)
    end
  end
  children = self.widgets.typeList:getChildren()
  for index = 1, #children do
    local item = children[index]
    if index <= count then
      local data = self.model:GetResTypeConfigByIndex(index)
      self:RefreshFirstClassify(item, data)
      item:setCustomData(data.classifyID)
      local newNum = GetInst("ResourceLibDataManager"):GetFirstClassifyNewCount(self.model:GetPageIndex(), data.classifyID)
      local redTag = item:getChild("redTag")
      if redTag then
        if 0 < newNum then
          redTag:setVisible(true)
        else
          redTag:setVisible(false)
        end
      end
    end
  end
  local typeListIndex = self.model:GetCurTypeIndex()
  self.widgets.typeList:setSelectedIndex(typeListIndex - 1)
  self:SetTypeListSelectedItem(modEditNew)
  self:RefreshItemList()
end

function ResourceBagResourceListView:RefreshFirstClassify(item, data)
  item:setIcon(string.format("ui://ugc_resourcebag/list_type_%d", data.classifyID))
end

function ResourceBagResourceListView:TypeListItemClick(obj, context)
  self:SetTypeListSelectedItem()
  self.msgHandler:dispatcher(SceneEditorUIDef.common.hide_resource_bag_search)
end

function ResourceBagResourceListView:SetTypeListSelectedItem(modEditNew)
  if not self.model then
    return
  end
  local children = self.widgets.typeList:getChildren()
  local typeListIndex = self.widgets.typeList:getSelectedIndex() + 1
  self.model:SetCurTypeIndex(typeListIndex)
  for i = 1, #children do
    local item = children[i]
    if item then
      local firstClassifyID = item:getCustomData()
      if i == typeListIndex then
        self.model:SetCurFirstClassifyID(firstClassifyID)
        item:setIcon("ui://ugc_resourcebag/list_type_" .. tostring(firstClassifyID) .. "_selected")
        if AccountManager and AccountManager:getMultiPlayer() <= 0 then
          self.widgets.addBtn:setVisible(typeListIndex ~= 4)
        end
      else
        item:setIcon("ui://ugc_resourcebag/list_type_" .. tostring(firstClassifyID))
      end
    end
  end
  local firstClassifyID = self.model:GetCurFirstClassifyID()
  self:RefreshStyleList(firstClassifyID, modEditNew)
  self:RefreshItemList()
end

function ResourceBagResourceListView:RefreshStyleList(firstClassifyID, modEditNew)
  if not self.model then
    return
  end
  local pageIndex = self.model:GetPageIndex()
  local dataList = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(pageIndex, firstClassifyID)
  dataList = self:DeleteFO(dataList)
  local count = #dataList
  if not self.widgets.styleList then
    return
  end
  local children = self.widgets.styleList:getChildren()
  if count > #children then
    for index = 1, count - #children do
      local item = self.widgets.styleList:addItemFromPool()
    end
  elseif count < #children then
    for index = 1, #children - count do
      self.widgets.styleList:removeChildAt(#children - index)
    end
  end
  children = self.widgets.styleList:getChildren()
  for index = 1, #children do
    local item = children[index]
    if index <= count then
      local data = dataList[index]
      self:RefreshStyleUI(item, data)
      item:setCustomData(data.classifyID)
      local redTag = item:getChild("redTag")
      if redTag then
        local has = GetInst("ResourceLibDataManager"):GetSecondClassifyHasNew(pageIndex, firstClassifyID, data.classifyID)
        redTag:setVisible(has)
      end
    end
  end
  local secondClassifyID = self.model:GetCurSecondClassifyID()
  if modEditNew then
    for index = #dataList, 1, -1 do
      if dataList[index].classifyID % 10 == 9 then
        secondClassifyID = dataList[index].classifyID
        self.model:SetCurSecondClassifyID(secondClassifyID)
        break
      end
    end
  end
  if not secondClassifyID then
    local styleListIndex = self.model:GetCurStyleIndex()
    if dataList[styleListIndex] then
      secondClassifyID = dataList[styleListIndex].classifyID
      self.model:SetCurSecondClassifyID(secondClassifyID)
    end
  end
  if secondClassifyID then
    self:RefreshStyleListItemSelect(secondClassifyID)
  end
end

function ResourceBagResourceListView:DeleteFO(dataList)
  local list = {}
  if list and "table" == type(dataList) then
    for i = 1, #dataList do
      if dataList[i].classifyID ~= 43 then
        table.insert(list, dataList[i])
      end
    end
  end
  return list
end

function ResourceBagResourceListView:RefreshStyleUI(item, data)
  self:UpdateStyleIcon(item, data)
end

function ResourceBagResourceListView:UpdateStyleIcon(item, data)
  if item and data then
    item:setIcon(string.format("ui://ugc_common/icon/icon_style_%d", data.classifyID))
    local icon = item:getChild("icon")
    icon:setColor({
      r = 113,
      g = 159,
      b = 170
    })
  end
end

function ResourceBagResourceListView:StyleListItemClick(obj, context)
  if not self.model then
    return
  end
  local styleListIndex = self.widgets.styleList:getSelectedIndex() + 1
  self.model:SetCurStyleIndex(styleListIndex)
  local children = self.widgets.styleList:getChildren()
  local item = children[styleListIndex]
  if item then
    local secondClassifyID = item:getCustomData()
    self.model:SetCurSecondClassifyID(secondClassifyID)
    local distance = self.model:GetCurScrollPoint(secondClassifyID)
    if distance and 0 ~= distance then
      self.widgets.list:scrollToView(distance, false)
      self.bTouchList = false
    end
    local pageIndex, firstClassifyID, curSecondClassifyID = self.model:GetPageIndexAndFirstClassifyAndSecondClassify()
    local tx1 = GetInst("ResourceLibDataManager"):GetFirstClassifyString(pageIndex, firstClassifyID)
    local tx2 = GetInst("ResourceLibDataManager"):GetSecondClassifyString(pageIndex, firstClassifyID, secondClassifyID)
    if tx1 and tx2 then
      self:ChangeListTitle(tx1 .. " > " .. tx2)
    end
  end
end

function ResourceBagResourceListView:RefreshStyleListItemSelect(secondClassifyID)
  local children = self.widgets.styleList:getChildren()
  local selectedIndex
  for index, child in ipairs(children) do
    local curClassifyID = child:getCustomData()
    if curClassifyID == secondClassifyID then
      selectedIndex = index
      break
    end
  end
  if selectedIndex then
    self.widgets.styleList:setSelectedIndex(selectedIndex - 1)
  end
  local pageIndex, firstClassifyID, curSecondClassifyID = self.model:GetPageIndexAndFirstClassifyAndSecondClassify()
  local tx1 = GetInst("ResourceLibDataManager"):GetFirstClassifyString(pageIndex, firstClassifyID)
  local tx2 = GetInst("ResourceLibDataManager"):GetSecondClassifyString(pageIndex, firstClassifyID, secondClassifyID)
  if tx1 and tx2 then
    self:ChangeListTitle(tx1 .. " > " .. tx2)
  end
end

function ResourceBagResourceListView:RefreshItemList()
  if not self.model then
    return
  end
  self.model:RefreshItemData()
  local isEmpty = self.model:GetItemDataNum() <= 0
  local num = self.model:GetItemDataNum()
  self.widgets.list:setNumItems(num)
  local secondClassifyID = self.model:GetCurSecondClassifyID()
  if secondClassifyID then
    local distance = self.model:GetCurScrollPoint(secondClassifyID)
    if distance and 0 ~= distance then
      self.widgets.list:scrollToView(distance, false)
    end
  end
end

function ResourceBagResourceListView:ListItemProvider(comp, index)
  if not self.model then
    return "ui://ugc_resourcebag/ListItem"
  end
  local data = self.model:GetItemDataByIndex(index + 1)
  if not data then
    return "ui://ugc_resourcebag/ListItem"
  end
  if data.type == 1 then
    return "ui://ugc_resourcebag/ListTitle"
  elseif data.type == 2 then
    return "ui://ugc_resourcebag/ListItem"
  elseif data.type == 3 then
    return "ui://ugc_resourcebag/ListItem"
  elseif data.type == 4 then
    if data.data.isTitle then
      return "ui://ugc_resourcebag/ListTitle"
    else
      return "ui://ugc_resourcebag/ListItem"
    end
  elseif data.type == 5 then
    return "ui://ugc_resourcebag/ListItem"
  end
  return "ui://ugc_resourcebag/ListItem"
end

function ResourceBagResourceListView:ListItemRenderer(comp, index, obj)
  if not self.model then
    return ""
  end
  local data = self.model:GetItemDataByIndex(index + 1)
  if not data then
    return
  end
  local itemNode = tolua.cast(obj, "miniui.GButton")
  if not itemNode then
    return
  end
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
      disable = true
    })
  end
  itemNode:setName(string.format("midList_%d_%d", data.type, index))
  if data.type == 1 then
    self:RefreshMidListTitle(itemNode, data.data, data.type)
  elseif data.type == 2 then
    self:RefreshMidListItemShortcut(itemNode, data.data, data.type, index)
  elseif data.type == 3 then
    self:RefreshMidListItemShortcutNew(itemNode, data.data, data.type)
  elseif data.type == 4 then
    self:RefreshEmptyItem(itemNode, data.data, data.type)
  elseif data.type == 5 then
  end
end

function ResourceBagResourceListView:RefreshMidListTitle(item, data, type)
  item:setVisible(true)
  local tx = data.titleText or ""
  item:setTitle(tx)
  self:SetItemCustomData(item, data, type)
  local line = item:getChild("line")
  if line then
    line:setWidth(self.widgets.list:getWidth() - 20)
  end
end

function ResourceBagResourceListView:RefreshEmptyItem(item, data, type)
  item:setVisible(false)
  local itemLuaScript = item.luaScript
  if itemLuaScript and itemLuaScript.SetCustomData then
    itemLuaScript:SetCustomData({itemData = data})
  end
  self:SetItemCustomData(item, data, type)
end

function ResourceBagResourceListView:RefreshMidListItemShortcut(item, data, type, index)
  if data then
    item:setVisible(true)
    local icon = item:getChild("icon_item")
    icon:setVisible(true)
    if icon and data.resourceID then
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.ResourceBagItem.new({
          node = item,
          parentNode = self.widgets.list
        })
        itemLuaScript = item.luaScript
      end
      self:SetItemCustomData(item, data, type)
      itemLuaScript:SetCustomData({itemData = data, isSearch = false})
      itemLuaScript:Refresh(item)
    end
  end
end

function ResourceBagResourceListView:RefreshMidListItemShortcutNew(item, data, type)
  item:setVisible(true)
  local children = item:getChildren()
  for i = 1, #children do
    local child = children[i]
    if child and child.setVisible then
      child:setVisible(false)
    end
  end
  local img_bkg = item:getChild("img_bkg")
  if img_bkg then
    img_bkg:setVisible(true)
  end
  local icon = item:getChild("icon_item")
  if icon then
    icon:setVisible(true)
    icon:setIcon("ui://ugc_resourcebag/list_item_add")
    if item.luaScript then
      item.luaScript:SetCustomData({itemData = nil, isSearch = false})
    end
  end
  self:SetItemCustomData(item, data, type)
end

function ResourceBagResourceListView:ItemListClickItem(obj, context)
  local index = self.widgets.list:getSelectedIndex() + 1
  local item = context:getData()
  local btn = tolua.cast(item, "miniui.GButton")
  local data = btn:getCustomData()
  if not data then
    return
  end
  if data.type == 3 then
    self:AddSelectItem(data.data)
    self.widgets.list:setSelectedIndex(-1)
    GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_BACKPACK", "BackPackAddRes", "click", {
      standby1 = data.data.firstClassify,
      standby2 = 2
    })
  end
end

function ResourceBagResourceListView:SetItemCustomData(item, itemData, dataType)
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
end

function ResourceBagResourceListView:OnListScroll(obj, context)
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
  elseif not self.bScrolling and isTouchValid then
    self.bScrolling = true
  end
  if getglobal("MItemTipsFrame"):IsShown() then
    if 0 < getglobal("MItemTipsFrame"):GetClientID() then
      return
    end
    CurSelectGridIndex = -1
    HideMTipsInfo()
  end
  local panePosY = 0
  if self.widgets.scrollPane then
    panePosY = self.widgets.scrollPane:getPosY()
  end
  local paneHeight = self.widgets.scrollPane:getContentSize().height
  local listHeight = self.widgets.list:getHeight()
  local bRefresh = false
  if panePosY < 10 or math.abs(panePosY + listHeight - paneHeight) < 10 then
    bRefresh = true
  elseif self.startPosY == nil then
    self.startPosY = panePosY
  else
    local cha = math.abs(panePosY - self.startPosY)
    if 50 < cha then
      self.startPosY = nil
      bRefresh = true
    end
  end
  if bRefresh and self.bTouchList then
    self:SyncScrollToStyleList()
  end
end

function ResourceBagResourceListView:OnListScrollEnd(obj, context)
  self.bScrolling = false
end

function ResourceBagResourceListView:OnListTouchBegin(obj, context)
  self.bTouchList = true
end

function ResourceBagResourceListView:OnListTouchEnd()
  if self.ClickItem then
    self.ClickItem = false
  else
    self:DropMousePickItem()
  end
end

function ResourceBagResourceListView:OnListMouseWheel()
  self.bTouchList = true
end

function ResourceBagResourceListView:SyncScrollToStyleList()
  if self.model and self.widgets.list then
    local children = self.widgets.list:getChildren()
    local panePosY = {x = 0, y = 0}
    local scrollPane = self.widgets.list:getScrollPane()
    if scrollPane then
      panePosY = scrollPane:getPosY()
    end
    local listHeight = self.widgets.list:getHeight()
    local paneHeight = self.widgets.scrollPane:getContentSize().height
    local min, secondClassifyID
    local secondNum = 0
    local pageIndex, firstClassifyID, curSecondClassifyID = self.model:GetPageIndexAndFirstClassifyAndSecondClassify()
    local minClassify, maxClassify
    local secondConfig = GetInst("ResourceLibDataManager"):GetSecondClassifyConfig(pageIndex, firstClassifyID)
    secondConfig = self.model:DeleteFO(secondConfig, "classifyID")
    for index = 1, #children do
      local child = children[index]
      if child then
        local data = child:getCustomData()
        if data and (data.type == 1 or data.type == 2) then
          local pos = child:getPosition()
          local height = child:getHeight()
          local cha = math.abs(pos.y + height / 2 - panePosY)
          if not min then
            min = cha
            secondClassifyID = data.data.secondClassify
          end
          if cha < min then
            min = cha
            secondClassifyID = data.data.secondClassify
          end
          if panePosY < 30 and secondConfig and secondConfig[1] then
            secondClassifyID = minClassify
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
    if secondConfig and secondNum >= #secondConfig then
      return
    end
    if secondClassifyID and curSecondClassifyID ~= secondClassifyID then
      self.model:SetCurSecondClassifyID(secondClassifyID)
      self:RefreshStyleListItemSelect(secondClassifyID)
    end
  end
end

function ResourceBagResourceListView:RefreshItemIcon(gloaderComponent, itemData)
  if not gloaderComponent or tolua.type(gloaderComponent) ~= "miniui.GLoader" or type(itemData) ~= "table" then
    return
  end
  if not itemData.firstClassify or not itemData.secondClassify then
    return
  end
  local firstClassifyID = itemData.firstClassify
  gloaderComponent:setCustomData("")
  if firstClassifyID == SceneEditorResourceDef.firstClassType.block or firstClassifyID == SceneEditorResourceDef.firstClassType.item or firstClassifyID == SceneEditorResourceDef.firstClassType.play or firstClassifyID == SceneEditorResourceDef.firstClassType.actor then
    if not itemData.resourceID then
      return
    end
    if itemData.uuid and itemData.InvolvedID and firstClassifyID == SceneEditorResourceDef.firstClassType.actor then
      MiniuiSetActorIcon(gloaderComponent, itemData.InvolvedID)
    elseif firstClassifyID == SceneEditorResourceDef.firstClassType.actor and GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
      MiniuiSetActorIcon(gloaderComponent, itemData.resourceID)
    else
      local def = ItemDefCsv:get(itemData.resourceID)
      if def == nil then
        return
      end
      if IsDyeableBlockLua(def.ID) then
        local defaultid = GetDefaultBlockId(def.ID)
        MiniuiSetItemIcon(defaultid or def.ID, gloaderComponent, true)
        local tempr = 255
        local tempg = 255
        local tempb = 255
        local color = itemData.colorValue or 0
        if color ~= -1 or color ~= 0 then
          tempb = color % 256
          tempg = color / 256 % 256
          tempr = color / 65536 % 256
        end
        gloaderComponent:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      else
        MiniuiSetItemIcon(def.ID, gloaderComponent, true)
        gloaderComponent:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.buff then
    if not itemData.resourceIcon then
      return
    end
    local iconLibDef = DefMgr:getIconLibDef(itemData.resourceIcon)
    if iconLibDef then
      local bufIconPath = ""
      local buffFilePath = SceneEditorResourceDef.statusIconFilePath[iconLibDef.Type]
      if buffFilePath then
        bufIconPath = "ui/" .. buffFilePath .. "/" .. iconLibDef.IconName .. ".png"
      end
      if bufIconPath then
        gloaderComponent:setIcon(bufIconPath)
      end
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.craft or firstClassifyID == SceneEditorResourceDef.firstClassType.furnace then
    if not itemData.resourceIcon then
      return
    end
    local furnaceIconName = itemData.resourceIcon
    if furnaceIconName then
      MiniuiSetItemIcon(furnaceIconName, gloaderComponent, true)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.npcPlot then
    if not itemData.resourceIcon then
      return
    end
    local plotIconName = itemData.resourceIcon
    local delimiterIndex = string.find(plotIconName, "_")
    if delimiterIndex == nil then
      MiniuiSetItemIcon(200, gloaderComponent)
      return
    end
    local plotId = string.sub(plotIconName, delimiterIndex + 1, -1)
    if plotId == nil then
      return
    end
    if string.find(plotIconName, "mob") then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLOT_ACTOR_ICON_PATH .. plotId .. SceneEditorResourceDef.defaultResPath.PICTURE_SUFFIX)
    else
      MiniuiSetItemIcon(plotId, gloaderComponent, true)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.UI then
    if itemData.resourceIcon and gFunc_isStdioFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLUGIN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.music then
    if not itemData.resType then
      return
    end
    local audioType = itemData.resType
    if audioType == CUSTOM_SOUND_TYPE then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_COMMON_DEFAULT_PIC)
    elseif audioType == CUSTOM_MIDI_TYPE then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_MIDI_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.modPackage then
    if itemData.resourceIcon and gFunc_isStdioFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    elseif itemData.resourceIcon and gFunc_isFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLUGIN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.motion then
    if not (itemData.fileName and ARMotionCapture) or not ARMotionCapture.GetSingleMotionData then
      return
    end
    local motionData = ARMotionCapture:GetSingleMotionData(itemData.fileName)
    if motionData and motionData.DataType == MotionDataType.GROUP then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.MODEL_MOTION_GROUP_DEFAULT_PIC)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.MODEL_MOTION_SINGLE_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.pic then
    if not itemData.resId then
      return
    end
    local customPictureId = itemData.resId
    if customPictureId then
      MiniuiSetCustomPicIcon(gloaderComponent, customPictureId)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.UNKOWN_DEFAULT_PIC)
    end
  end
end

function ResourceBagResourceListView:UpdateSingleCheckList(data)
  local fcVal = self.singleCheckList[data.firstClassify]
  if fcVal == nil or type(data.resourceID) ~= type(fcVal) or fcVal ~= data.resourceID then
    self.singleCheckList[data.firstClassify] = data.resourceID
  end
  self.ClickItem = true
end

function ResourceBagResourceListView:UpdateSingleCheckListState(isEmpty, firstClassifyID)
  if isEmpty then
    self.singleCheckList[firstClassifyID] = nil
  end
  local firstData
  local isCheckSuccesss = false
  for index = 1, self.model:GetItemDataNum() do
    local data = self.model:GetItemDataByIndex(index)
    if data.type == 2 then
      firstData = firstData or data.data
      if self:UpdateSingleCheckFirstState(data.data) then
        isCheckSuccesss = true
      end
    end
  end
  if not isCheckSuccesss then
    self.singleCheckList[firstClassifyID] = nil
    if firstData then
      self:UpdateSingleCheckFirstState(firstData)
    end
  end
end

function ResourceBagResourceListView:UpdateSingleCheckFirstState(data)
  local fcVal = self.singleCheckList[data.firstClassify]
  if fcVal == nil or type(data.resourceID) == type(fcVal) and fcVal == data.resourceID then
    self.singleCheckList[data.firstClassify] = data.resourceID
    data.isSingleSelect = true
    return true
  else
    data.isSingleSelect = false
    return false
  end
end

function ResourceBagResourceListView:ClearCurCheckState()
  local fcID = self.model:GetCurFirstClassifyID()
  if fcID and self.singleCheckList[fcID] then
    self.singleCheckList[fcID] = nil
  end
end

function ResourceBagResourceListView:AddSelectItem(data)
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      ShowGameTips(GetS(300138), 3)
      return
    end
  end
  local SelectorType = data.firstClassify
  if SelectorType and SelectorType < 10 then
    local uuid = ModMgr:getMapDefaultModUUID()
    local gamemod = ModMgr:getMapModByUUID(uuid)
    local moddesc = ModMgr:getMapModDescByUUID(uuid)
    if gamemod and moddesc then
      ModEditorMgr:requestEditMod(moddesc, gamemod)
    else
      return
    end
  end
  local NewEditType = {
    [1] = {
      ID = 1,
      DefaultID = 4094,
      key = "block",
      getdef = function(id)
        return BlockDefCsv:get(id, false)
      end
    },
    [2] = {
      ID = 2,
      DefaultID = 4000,
      key = "actor",
      getdef = function(id)
        return MonsterCsv:get(id)
      end
    },
    [3] = {
      ID = 3,
      DefaultID = nil,
      key = "item",
      getdef = function(id)
        return ItemDefCsv:get(id)
      end
    },
    [4] = "",
    [5] = "customui",
    [6] = {
      ID = 7,
      DefaultID = 1001000,
      key = "status",
      getdef = function(id)
        return DefMgr:getStatusDef(id)
      end
    },
    [7] = {
      ID = 6,
      DefaultID = 4000,
      key = "plot",
      getdef = function(id)
        return ModEditorMgr:getNpcPlotDefById(id) or DefMgr:getNpcPlotDef(id)
      end
    },
    [8] = {
      ID = 4,
      DefaultID = 1000,
      key = "craft",
      getdef = function(id)
        return DefMgr:getCraftingDef(id)
      end
    },
    [9] = {
      ID = 5,
      DefaultID = 100,
      key = "furnace",
      getdef = function(id)
        return DefMgr:getFurnaceDef(id)
      end
    },
    [10] = "modpkg"
  }
  
  local function CreatePlugin(id, data)
    local cfg = NewEditType[data.firstClassify]
    if id and 0 < id and cfg then
      local def = cfg.getdef(id)
      if def then
        _G.NewInterfaceEditPlugin = true
        GetInst("PluginDataManager"):SetEditorFlag(2)
        SetSingleEditorFrame(cfg.key, def, 0 < id, true)
      end
    end
  end
  
  local configtype = NewEditType[data.firstClassify]
  if not configtype then
    return
  end
  if configtype == "" then
    return
  end
  GetInst("ResourceLibDataManager"):ChangeLibrary(1)
  self.addBtnModEdit = true
  threadpool:work(function()
    SelectorType = configtype.ID
    local EditID
    local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelectorTemp(SelectorType)
    if strType then
      if strType == "selecttemplate" then
        local function filter(data)
          for i, value in ipairs(data) do
            if value.datalist ~= nil then
              local newList = {}
              
              for index, innerData in ipairs(value.datalist) do
                if innerData.def and innerData.def.CopyID <= 0 then
                  table.insert(newList, innerData)
                end
              end
              value.datalist = newList
            end
          end
          return data
        end
        
        local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(SelectorType, true, nil, filter)
        if "ok" == strType then
          EditID = id
        end
      elseif strType == "new" then
        if SelectorType == 3 then
          local param = {}
          
          function param.OnClose(ItemId)
            if ItemId and 0 < ItemId then
              EditID = ItemId
              CreatePlugin(EditID, data)
            else
            end
          end
          
          ModsLibItemTypeSelect_Open(param)
        else
          EditID = configtype.DefaultID
        end
      elseif strType == "ok" then
        EditID = id
      end
    end
    if EditID then
      CreatePlugin(EditID, data)
    end
  end)
end

function ResourceBagResourceListView:RefreshRedTag()
  self:RefreshTypeListRedTag()
  self:RefreshStyleistRedTag()
end

function ResourceBagResourceListView:RefreshTypeListRedTag()
  if not self.widgets.typeList then
    return
  end
  local children = self.widgets.typeList:getChildren()
  for index = 1, #children do
    local item = children[index]
    local firstID = item:getCustomData()
    local newNum = GetInst("ResourceLibDataManager"):GetFirstClassifyNewCount(self.model:GetPageIndex(), firstID)
    local redTag = item:getChild("redTag")
    if redTag then
      if 0 < newNum then
        redTag:setVisible(true)
      else
        redTag:setVisible(false)
      end
    end
  end
end

function ResourceBagResourceListView:RefreshStyleistRedTag()
  local children = self.widgets.styleList:getChildren()
  for index = 1, #children do
    local item = children[index]
    local secondID = item:getCustomData()
    local redTag = item:getChild("redTag")
    if redTag then
      local has = GetInst("ResourceLibDataManager"):GetSecondClassifyHasNew(self.model:GetPageIndex(), self.model:GetCurFirstClassifyID(), secondID)
      redTag:setVisible(has)
    end
  end
end

function ResourceBagResourceListView:UnSelectAllTypeListItem()
  if self.widgets.typeList then
    self.widgets.typeList:setSelectedIndex(-1)
    local children = self.widgets.typeList:getChildren()
    for i = 1, #children do
      local item = children[i]
      if item then
        local firstClassifyID = item:getCustomData()
        if firstClassifyID then
          item:setIcon("ui://ugc_resourcebag/list_type_" .. tostring(firstClassifyID))
        end
      end
    end
  end
end

function ResourceBagResourceListView:ReSelectAllTypeListItem()
  if self.model and self.widgets.typeList then
    local typeListIndex = self.model:GetCurTypeIndex()
    self.widgets.typeList:setSelectedIndex(typeListIndex - 1)
  end
end

function ResourceBagResourceListView:ChangeListTitle(text)
  if self.widgets.listTitle then
    self.widgets.listTitle:setText(text)
  end
end

function ResourceBagResourceListView:ProcessMultiPlayer()
  if AccountManager and AccountManager:getMultiPlayer() > 0 then
    self.widgets.addBtn:setVisible(false)
    self.widgets.libBtn:setVisible(false)
  end
end

function ResourceBagResourceListView:DropMousePickItem(fromClose)
  UIEndDrag("MousePickItem")
  if not fromClose then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_shortcut_check_item)
  end
end
