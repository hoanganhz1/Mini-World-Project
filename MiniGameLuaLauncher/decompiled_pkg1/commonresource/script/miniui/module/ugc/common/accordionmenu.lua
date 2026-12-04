local AccordionMenu = ClassEx("AccordionMenu")

function AccordionMenu:Init(list)
  if not list then
    return
  end
  self.list = list
  self.dataNum = 0
  self.menuIsHaveSelectState = true
  self.supportMultiSelect = false
  self.eventKeys = {}
  self.nowSelected = {}
  if list then
    list:setVirtual()
    GetInst("UGCCommon"):SetScrollPaneAndroidParam(list)
    GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
      self:OnItemRenderer(comp, idx, obj)
    end)
    GetInst("MiniUIComponents"):setCallback(list, "GList.itemProvider", function(comp, idx)
      return self:OnItemProvider(comp, idx)
    end)
    self.itemClickItemKey = FuiRegisterEvent(list, UIEventType_ClickItem, cc.handler(self, function(this, obj, context)
      self:OnItemClick(obj, context)
    end))
  end
end

function AccordionMenu:OnItemRenderer(comp, idx, obj)
  local btn = tolua.cast(obj, "miniui.GButton")
  local menuIndex, itemIndex = self:IndexToAccordionIndex(idx)
  local itemObj, url
  if itemIndex < 0 then
    if self.getMenuUrlFn then
      url = self.getMenuUrlFn(menuIndex)
    else
      url = self.menuUrl
    end
  elseif self.getItemUrlFn then
    url = self.getItemUrlFn(menuIndex, itemIndex)
  else
    url = self.itemUrl
  end
  btn:removeChildren()
  if url then
    itemObj = UIPackage:createObjectFromURL(url)
    itemObj:setName("item")
  end
  local data = self.data[menuIndex + 1]
  if data and 0 <= itemIndex then
    if data.itemData then
      data = data.itemData[itemIndex + 1]
    else
      data = nil
    end
  end
  obj:setCustomData({
    menuIndex = menuIndex,
    itemIndex = itemIndex,
    data = data
  })
  if itemObj then
    local size = itemObj:getSize()
    obj:setSize(size.width, size.height)
    btn:addChild(itemObj)
    if itemIndex < 0 then
      if self.menuRenderFn then
        self.menuRenderFn(itemObj, data, menuIndex)
      end
    elseif self.itemRenderFn then
      self.itemRenderFn(itemObj, data, menuIndex, itemIndex)
    end
  end
  if data and self.nowSelected and 0 < #self.nowSelected then
    for i = #self.nowSelected, 1, -1 do
      local selectData = self.nowSelected[i]
      if selectData.menuIndex == menuIndex and selectData.itemIndex == itemIndex then
        if selectData.data == data then
          self.nowSelected[i] = {
            obj = itemObj,
            menuIndex = menuIndex,
            itemIndex = itemIndex,
            data = data
          }
          if self.onSelect then
            self.onSelect(itemObj, true, data, itemIndex < 0)
          end
        else
          table.remove(self.nowSelected, i)
        end
      end
    end
  end
end

function AccordionMenu:OnItemProvider(comp, idx)
  return "ui://ugc_common/itemEmpty"
end

function AccordionMenu:OnItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local itemObj = item:getChild("item")
  if item then
    local curData = item:getCustomData()
    if curData then
      local isEnableMulti = self:IsEnableMultiSelect()
      if (not (curData.itemIndex < 0) or not not self.menuIsHaveSelectState) and not isEnableMulti then
        if self.nowSelected and 0 < #self.nowSelected and self.onSelect and curData.itemIndex >= 0 then
          self:CancelSelect()
        end
        self.nowSelected = {}
        table.insert(self.nowSelected, {
          obj = itemObj,
          menuIndex = curData.menuIndex,
          itemIndex = curData.itemIndex,
          data = self:GetData(curData.menuIndex, curData.itemIndex)
        })
      end
      if curData.itemIndex < 0 then
        local data = self:GetData(curData.menuIndex)
        if data.isExpand == true then
          data.isExpand = false
        else
          data.isExpand = true
        end
        curData.data.isExpand = data.isExpand
        if self.onMenuClick then
          self.onMenuClick(itemObj, curData.data, curData.menuIndex)
        end
        self:Refresh()
      else
        if self.onItemClick then
          self.onItemClick(itemObj, curData.data, curData.menuIndex, curData.itemIndex, isEnableMulti)
        end
        if self.nowSelected and 0 < #self.nowSelected and self.onSelect then
          for index, value in ipairs(self.nowSelected) do
            if value.obj and not tolua.isnull(value.obj) then
              self.onSelect(value.obj, true, value.data, value.itemIndex < 0)
            end
          end
        end
      end
    end
  end
end

function AccordionMenu:IndexToAccordionIndex(index)
  if self.data and index ~= nil and 0 <= index then
    local n = 0
    local m = 0
    for i = 1, #self.data do
      if self.data[i].isExpand and self.data[i].itemData then
        m = #self.data[i].itemData
      else
        m = 0
      end
      if index < n + 1 + m then
        return i - 1, index - n - 1
      else
        n = n + 1 + m
      end
    end
  end
end

function AccordionMenu:AccordionIndexToListIndex(menuIndex, itemIndex)
  if menuIndex and 0 <= menuIndex then
    local index = -1
    if 0 < menuIndex and menuIndex < #self.data then
      for i = 1, menuIndex do
        index = index + 1
        if self.data[i].isExpand and self.data[i].itemData then
          index = index + #self.data[i].itemData
        end
      end
    end
    if self.data[menuIndex + 1] then
      index = index + 1
      if itemIndex and 0 <= itemIndex then
        index = index + itemIndex + 1
      end
    end
    return index
  end
end

function AccordionMenu:GetDataAllItemNums()
  local num = 0
  for i = 1, #self.data do
    num = num + 1
    if self.data[i].isExpand and self.data[i].itemData then
      num = num + #self.data[i].itemData
    end
  end
  return num
end

function AccordionMenu:ScrollToByIndex(index, ani)
  if index < self.dataNum then
    if ani == nil then
      ani = false
    end
    self.list:scrollToView(index, ani)
  end
end

function AccordionMenu:SetResUrl(menuUrl, itemUrl)
  self.menuUrl = menuUrl
  self.itemUrl = itemUrl
end

function AccordionMenu:SetGetMenuUrlFn(fn)
  self.getMenuUrlFn = fn
end

function AccordionMenu:SetGetItemUrlFn(fn)
  self.getItemUrlFn = fn
end

function AccordionMenu:SetMenuRender(fn)
  self.menuRenderFn = fn
end

function AccordionMenu:SetItemRender(fn)
  self.itemRenderFn = fn
end

function AccordionMenu:SetOnMenuClick(fn)
  self.onMenuClick = fn
end

function AccordionMenu:SetOnItemClick(fn)
  self.onItemClick = fn
end

function AccordionMenu:SetOnSelect(fn)
  self.onSelect = fn
end

function AccordionMenu:GetData(menuIndex, itemIndex)
  if self.data[menuIndex + 1] then
    if itemIndex and 0 <= itemIndex then
      return self.data[menuIndex + 1].itemData[itemIndex + 1]
    end
    return self.data[menuIndex + 1]
  end
end

function AccordionMenu:SetData(data)
  self.data = data
end

function AccordionMenu:ClearSelect()
  self.nowSelected = {}
end

function AccordionMenu:InsertItem(Data, menuIndex, itemIndex)
end

function AccordionMenu:RemoveItem(menuIndex, itemIndex)
end

function AccordionMenu:AddMenu(data, menuIndex)
end

function AccordionMenu:RemoveMenu(menuIndex)
end

function AccordionMenu:SetMenuIsHaveSelectState(flag)
  self.menuIsHaveSelectState = flag
end

function AccordionMenu:ScrollToIndex(menuIndex, itemIndex, ani)
  local index = self:AccordionIndexToListIndex(menuIndex, itemIndex)
  self:ScrollToByIndex(index, ani)
end

function AccordionMenu:Refresh(data)
  if data then
    self:SetData(data)
  end
  if self.list then
    self.dataNum = self:GetDataAllItemNums()
    self.list:setNumItems(self.dataNum)
  end
end

function AccordionMenu:GetItemIsInView(menuIndex, itemIndex)
  local index = self:AccordionIndexToListIndex(menuIndex, itemIndex)
  if 0 <= index then
    local childIndex = self.list:itemIndexToChildIndex(index)
    if 0 < childIndex and self.list:numChildren() > childIndex + 1 then
      return true
    end
  end
  return false
end

function AccordionMenu:SetSelect(menuIndex, itemIndex, isTriggerEvent, isScrollTo, ani, isMulti)
  self:SetIsExpandMenu(menuIndex, true)
  local index = self:AccordionIndexToListIndex(menuIndex, itemIndex)
  if index < 0 then
    return
  end
  if isScrollTo and not self:GetItemIsInView(menuIndex, itemIndex) then
    self:ScrollToByIndex(index, ani)
  end
  local childIndex = self.list:itemIndexToChildIndex(index)
  local child
  if 0 <= childIndex and childIndex < self.list:numChildren() then
    child = self.list:getChildAt(childIndex)
    child = child:getChild("item")
  end
  if self.nowSelected and self.onSelect and not isMulti then
    self:CancelSelect()
  end
  local data = self:GetData(menuIndex, itemIndex)
  table.insert(self.nowSelected, {
    obj = child,
    menuIndex = menuIndex,
    itemIndex = itemIndex,
    data = data
  })
  if self.onSelect and child and not tolua.isnull(child) then
    self.onSelect(child, true, data, itemIndex < 0)
  end
  if isTriggerEvent then
    if itemIndex < 0 then
      if self.onMenuClick then
        self.onMenuClick(child, data, menuIndex)
      end
    elseif self.onItemClick then
      self.onItemClick(child, data, menuIndex, itemIndex, isMulti)
    end
  end
end

function AccordionMenu:CancelSelect()
  for index, value in ipairs(self.nowSelected) do
    if value.obj and not tolua.isnull(value.obj) then
      self.onSelect(value.obj, false, value.data, value.itemIndex < 0)
    end
  end
  self.nowSelected = {}
end

function AccordionMenu:SetIsExpandMenu(index, isExpand)
  if self.data[index + 1] and self.data[index + 1].isExpand ~= isExpand then
    self.data[index + 1].isExpand = isExpand
    self:Refresh()
  end
end

function AccordionMenu:OnRemove()
  local dispatcher = GetInst("MiniUIEventDispatcher")
  if dispatcher then
    dispatcher:clearCallback(self.itemClickItemKey)
    self.itemClickItemKey = nil
  end
end

function AccordionMenu:SetMultiSelect(isMulti)
  self.supportMultiSelect = isMulti
end

function AccordionMenu:IsEnableMultiSelect()
  local lCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
  local rCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
  local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
  if not self.supportMultiSelect or not ctrlIsDown then
    return false
  end
  if #self.nowSelected == 0 then
    return true
  end
  for index, value in ipairs(self.nowSelected) do
    local data = value.data
    if data.menuType == 7 then
      return true
    end
  end
  return false
end
