local MiniUICraftMainView = Class("MiniUICraftMainView")

function MiniUICraftMainView:onLoad()
  self.craftDescs = {
    [11000] = {strID = 2101, controllIndex = 1},
    [11613] = {strID = 2102, controllIndex = 2},
    [11614] = {strID = 2103, controllIndex = 3},
    [11615] = {strID = 2104, controllIndex = 4},
    [11616] = {strID = 2105, controllIndex = 5},
    [794] = {strID = 2106, controllIndex = 6},
    [795] = {strID = 2107, controllIndex = 7}
  }
  self.tabList = {
    {
      title = GetS(2135),
      baseIndex = COMMON_PRODUCT_LIST_INDEX,
      nodeCnt = 0,
      canCompoundCnt = 0,
      newCnt = 0
    },
    {
      title = GetS(2136),
      baseIndex = EQUIP_PRODUCT_LIST_INDEX,
      nodeCnt = 0,
      canCompoundCnt = 0,
      newCnt = 0
    },
    {
      title = GetS(2137),
      baseIndex = PROPS_PRODUCT_LIST_INDEX,
      nodeCnt = 0,
      canCompoundCnt = 0,
      newCnt = 0
    },
    {
      title = GetS(2138),
      baseIndex = MATERIAL_PRODUCT_LIST_INDEX,
      nodeCnt = 0,
      canCompoundCnt = 0,
      newCnt = 0
    },
    {
      title = GetS(2139),
      baseIndex = BUILD_PRODUCT_LIST_INDEX,
      nodeCnt = 0,
      canCompoundCnt = 0,
      newCnt = 0
    },
    {
      title = GetS(2140),
      baseIndex = DECORATE_PRODUCT_LIST_INDEX,
      nodeCnt = 0,
      canCompoundCnt = 0,
      newCnt = 0
    },
    {
      title = GetS(2141),
      baseIndex = MACHINE_PRODUCT_LIST_INDEX,
      nodeCnt = 0,
      canCompoundCnt = 0,
      newCnt = 0
    }
  }
  self.searchItemIndexList = {}
  self.emptyCount = 42
  self.rollOverKeys = {}
  self.rollOutKeys = {}
  self.selectIndex = -1
  self.curRolloverItem = -1
  self.isAltKeyDown = false
  self.isIncomplete = false
  self.curItemData = {}
  self.tabBtnArrowControllerList = {}
  self.materialGridItems = {}
  self.leftMainList = self.rootNode:getChild("n85")
  self.leftMainList:setNumItems(#self.tabList)
  for index, value in ipairs(self.tabList) do
    value.node = self.leftMainList:getChildAt(index - 1)
    value.node:getChild("n93"):setText(value.title)
    value.node:getChild("n95"):setText(value.title)
    self.tabBtnArrowControllerList[index] = value.node:getController("c1")
  end
  self.searchController = self.rootNode:getController("search")
  self.tabTitle = self.rootNode:getChild("tab_title")
  self.itemList = self.rootNode:getChild("mainlist_01")
  self.itemList:setVirtual()
  self.rootNode:setClickPass(false)
  self.notFoundImg = self.rootNode:getChild("n96")
  self.notFoundImg:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
  self.notFoundText = self.rootNode:getChild("n97")
  self.notFoundImg:setVisible(false)
  self.notFoundText:setVisible(false)
  self.notFoundText:setText(GetS(21738))
  self.materialGrids = {
    self.rootNode:getChild("list_item0"),
    self.rootNode:getChild("list_item1"),
    self.rootNode:getChild("list_item2"),
    self.rootNode:getChild("list_item3"),
    self.rootNode:getChild("list_item4"),
    self.rootNode:getChild("list_item5")
  }
  self.materialTitle = self.rootNode:getChild("text02")
  self.materialTitle:setText(GenerateUBBStr(GetS(1233)))
  self.itemResult = self.rootNode:getChild("item_fomula00")
  self.itemResultName = self.rootNode:getChild("result_name")
  self.itemResultDesc = self.rootNode:getChildByPath("result_desc.title")
  self.num_controller = self.rootNode:getChild("num_controller")
  self.btnLess = self.num_controller:getChild("btn_less")
  self.btnMore = self.num_controller:getChild("btn_more")
  self.btnMax = self.num_controller:getChild("n53")
  self.textNum = self.num_controller:getChild("inputtext")
  self.btnCompound = self.rootNode:getChild("btn_comp")
  self.btnCompound:setTitle(GetS(41355))
  self.replaceItemIndex = {}
  for index, _ in ipairs(self.materialGrids) do
    self.replaceItemIndex[index] = 1
  end
  self.schIndex = -1
  self.schId = GetInst("MiniUIScheduler"):regGloabel(function()
    if self.schIndex == -1 then
      return
    elseif self.schIndex < 1 then
      self.schIndex = self.schIndex + 1
      return
    end
    self.schIndex = -1
    local obj = self.curRolloverItem
    if obj and not tolua.isnull(obj) and not self.isAltKeyDown and self:checkOldFrameIsShow() then
      local item = tolua.cast(obj, "miniui.GObject")
      if not obj:isVisible() then
        return
      end
      local index = item:getName()
      index = tonumber(index)
      local itemData = self:getCurCraftItem(index)
      if not itemData then
        return
      end
      local craftData = DefMgr:getCraftingDef(itemData.craftID)
      local param = {
        id = itemData.resultID,
        index = 0,
        isOutSideCall = false,
        mousePx = 0,
        mousePy = 0
      }
      if not GetClientInfo():isPC() then
        param.isOutSideCall = true
      end
      SetNewTips(param)
      getglobal("TipsBkgFrame"):Hide()
      if GetClientInfo():isPC() then
        UpdateMTipsPosForMiniUINode(obj)
      else
        local MItemTipsFrame = getglobal("MItemTipsFrame")
        MItemTipsFrame:SetPoint("center", "$parent", "center", 0, 0)
      end
    end
  end, 0.5, -1)
  self:initRollOverCell()
end

function MiniUICraftMainView:onRemove()
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  if self.TimeId then
    GetInst("MiniUIScheduler"):unreg(self.TimeId)
    self.TimeId = nil
  end
end

function MiniUICraftMainView:initRollOverCell()
  for index, value in ipairs(self.materialGrids) do
    local obj = value:getChild("n40")
    if not self.rollOverKeys[obj] then
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
        self.TimeId = GetInst("MiniUIScheduler"):regGloabel(function()
          if obj and not self.isAltKeyDown and self:checkOldFrameIsShow() then
            local item = self:getCurCraftItem(self.selectIndex)
            if item and item.materials and item.materials[index] then
              local id = item.materials[index].id
              local param = {
                id = id,
                index = 0,
                isOutSideCall = false,
                mousePx = 0,
                mousePy = 0
              }
              if not GetClientInfo():isPC() then
                param.isOutSideCall = true
              end
              SetNewTips(param)
            end
          end
        end, 0.5, 0)
      end)
      self.rollOverKeys[obj] = key
    end
    if not self.rollOutKeys[obj] then
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
        end
        if self.TimeId then
          GetInst("MiniUIScheduler"):unreg(self.TimeId)
          self.TimeId = nil
        end
      end)
      self.rollOutKeys[obj] = key
    end
  end
  local obj = self.itemResult:getChild("loader_item")
  if not self.rollOverKeys[obj] then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
      self.TimeId = GetInst("MiniUIScheduler"):regGloabel(function()
        if obj and not self.isAltKeyDown and self:checkOldFrameIsShow() then
          local item = self:getCurCraftItem(self.selectIndex)
          if item and item.resultID then
            local id = item.resultID
            local param = {
              id = item.resultID,
              index = 0,
              isOutSideCall = false,
              mousePx = 0,
              mousePy = 0
            }
            if not GetClientInfo():isPC() then
              param.isOutSideCall = true
            end
            SetNewTips(param)
          end
        end
      end, 0.5, 0)
    end)
    self.rollOverKeys[obj] = key
  end
  if not self.rollOutKeys[obj] then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
      if not self.isAltKeyDown then
        HideMTipsInfo()
      end
      if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
        GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
      end
      if self.TimeId then
        GetInst("MiniUIScheduler"):unreg(self.TimeId)
        self.TimeId = nil
      end
    end)
    self.rollOutKeys[obj] = key
  end
end

function MiniUICraftMainView:setSearchNodeList(list)
  self.searchNodeList = list
  self.btnSearch = list.btn
  self.searchTextInput = list.input
  self.searchTextInput:setPlaceHolder(GetS(21736))
  self.searchResultTitle = self.rootNode:getChild("n93")
  self.btnSearchReturn = self.rootNode:getChild("n94")
  self.searchResultList = self.rootNode:getChild("mainlist_03")
  self.searchResultList:setVirtual()
end

function MiniUICraftMainView:refreshTabFoldShow(index)
  local info = self.tabList[index]
  if info and info.node then
    local child = info.node:getChild("content_item_fomula")
    local childHeight = child:getHeight()
    child:setVisible(not info.foldFlag)
    if info.foldFlag then
      info.node:setHeight(51)
    else
      info.node:setHeight(childHeight + 51)
    end
  end
end

function MiniUICraftMainView:refreshTabChildList(index)
  for i, value in ipairs(self.tabBtnArrowControllerList) do
    value:setSelectedIndex(i ~= index and 1 or 0)
  end
  self:refreshUnfoldItems(index)
end

function MiniUICraftMainView:refreshSearchList()
  self.searchResultList:setNumItems(#self.searchItemIndexList)
  self.notFoundImg:setVisible(#self.searchItemIndexList == 0 and self:isSearchShowing())
  self.notFoundText:setVisible(self.notFoundImg:isVisible())
end

function MiniUICraftMainView:setSearchItemIndexList(list)
  self.searchItemIndexList = list
end

function MiniUICraftMainView:refreshUnfoldItems(index)
  local info = self.tabList[index]
  if info and info.node then
    self.curItemData = self:getCurCraftList()
    local count = #self.curItemData
    if count <= self.emptyCount then
      count = self.emptyCount
      self:refreshSelectFlag(-1)
    end
    self.itemList:setNumItems(count)
  end
end

function MiniUICraftMainView:refreshUnlockItem(itemId)
  local obj = self.itemList:getChild(self.selectIndex)
  if obj then
    obj:getChild("img_new"):setVisible(false)
    obj:getChild("text2"):setVisible(false)
  end
  t_UnlockCraftItemVersionTag[itemId] = 1
  local kvName = "craft_new_item"
  setkv(kvName, t_UnlockCraftItemVersionTag)
end

function MiniUICraftMainView:getBackpackItem(idx)
  local tableData = LuaCraftMgr.saveData[idx]
  return tableData
end

function MiniUICraftMainView:getGridIndexByItemId(itemid)
  for index, value in ipairs(self.curItemData) do
    local itemId = value.resultID
    if itemId == itemid then
      return index - 1
    end
  end
  return -1
end

function MiniUICraftMainView:setAllkeyDown(keyDown)
  self.isAltKeyDown = keyDown
end

function MiniUICraftMainView:renderTabListItem(comp, idx, obj, data, select_grid_index, isSearch)
  obj = tolua.cast(obj, "miniui.GComponent")
  obj:setName(tostring(idx))
  local itemData = self.curItemData[idx + 1]
  if isSearch then
    itemData = self.searchItemIndexList[idx + 1]
  end
  local hasData = false
  if itemData then
    hasData = true
  end
  local hideNode = {
    "pgbar",
    "text1",
    "text0",
    "img_new",
    "text2",
    "img_lock",
    "loader_item",
    "img_cover",
    "mask"
  }
  for index, value in ipairs(hideNode) do
    local node = obj:getChild(value)
    node:setVisible(hasData)
  end
  if not hasData then
    return
  end
  local itemId = itemData.resultID
  local craftingId = itemData.craftID
  local img = obj:getChild("img_cover")
  if img then
    img:setVisible(false)
  end
  local icon = obj:getChild("loader_item")
  if icon then
    local itemDef = ItemDefCsv:get(itemId)
    if itemDef and itemDef.Model ~= "" then
      local str = itemDef.Model
      if string.sub(str, 1, 1) == "*" then
        local numid = tonumber(string.sub(str, 2))
        if numid and 0 < numid then
          itemId = numid
        end
      end
    end
    MiniuiSetItemIconInThread(itemId, icon, self.rootNode)
  end
  local img_mask = obj:getChild("mask")
  local progress_bar = obj:getChild("pgbar")
  local txt_num = obj:getChild("text1")
  local txt_progress = obj:getChild("text0")
  local img_new = obj:getChild("img_new")
  local txt_new = obj:getChild("text2")
  local img_lock = obj:getChild("img_lock")
  img_mask:setVisible(true)
  img_mask:setAlpha(0)
  icon:setGrayed(false)
  progress_bar:setVisible(false)
  txt_num:setVisible(false)
  txt_progress:setVisible(false)
  img_new:setVisible(false)
  txt_new:setVisible(false)
  img_lock:setVisible(false)
  txt_new:setText(GetS(71036))
  local isUnlock, _, strID = isItemUnlockByItemId(itemId, true)
  if not isUnlock then
    img_mask:setAlpha(1)
    img_lock:setVisible(true)
  else
    local num = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
    local crafDef = DefMgr:getCraftingDef(craftingId, false, false)
    num = crafDef.ResultCount * num
    if 0 < num then
      txt_num:setVisible(true)
      txt_num:setText(tostring(num))
    elseif itemData.hasAnyItem == true then
      icon:setGrayed(true)
      img_mask:setAlpha(0)
    else
      img_mask:setAlpha(1)
    end
  end
  if not self.rollOverKeys[obj] then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
      self.rollOverKeys[obj] = key
      self.curRolloverItem = obj
      self.schIndex = 0
    end)
  end
  if not self.rollOutKeys[obj] then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
      self.rollOutKeys[obj] = key
      if self.curRolloverItem ~= -1 and self.curRolloverItem == obj then
        self.curRolloverItem = -1
        self.schIndex = -1
      end
      if not self.isAltKeyDown then
        HideMTipsInfo()
      end
      if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
        GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
      end
    end)
  end
  self:refreshSelectFlag(self.selectIndex)
end

function MiniUICraftMainView:checkOldFrameIsShow()
  local frameName = {
    "Shop",
    "DeveloperModeSet",
    "MoreRewardExhibitionBkg"
  }
  for index, value in ipairs(frameName) do
    if getglobal(value) and getglobal(value):IsShown() then
      return false
    end
  end
  local new_frame_names = {
    "StoreMsgboxFrame"
  }
  for index, value in ipairs(new_frame_names) do
    if GetInst("MiniUIManager"):IsShown(value .. "AutoGen") then
      return false
    end
  end
  return true
end

function MiniUICraftMainView:getCurCraftList()
  return LuaCraftMgr:getCurCraftList(self.isIncomplete)
end

function MiniUICraftMainView:isSearchShowing()
  return self.searchController:getSelectedIndex() == 1
end

function MiniUICraftMainView:getCurCraftItem(idx)
  if self:isSearchShowing() then
    if self.searchItemIndexList and idx and self.searchItemIndexList[idx + 1] then
      return self.searchItemIndexList[idx + 1]
    end
    return nil
  elseif self.curItemData and idx and self.curItemData[idx + 1] then
    return self.curItemData[idx + 1]
  else
    return nil
  end
end

local nodeName = {
  "n40.text",
  "n40.text_count",
  "n41",
  "n40.icon"
}

function MiniUICraftMainView:refreshSingleMaterialGrid(itemData, grid, idx)
  self.materialGridItems = {}
  for index, value in ipairs(nodeName) do
    grid:getChildByPath(value):setVisible(false)
  end
  if not itemData or not itemData.materials[idx] then
    return
  end
  for index, value in ipairs(nodeName) do
    grid:getChildByPath(value):setVisible(true)
  end
  local itemId = itemData.resultID
  local list = itemData.materials[idx]
  local itemDef = ItemDefCsv:get(list.id)
  self.materialGridItems = itemData
  local icon = grid:getChildByPath("n40.icon")
  local iconBan = grid:getChildByPath("n40.img_ban")
  local txtNum = grid:getChildByPath("n40.text")
  local txtCount = grid:getChildByPath("n40.text_count")
  local iconMask = grid:getChildByPath("n40.mask")
  local iconBg = grid:getChildByPath("n40.bg")
  local txtName = grid:getChild("n41")
  icon:setVisible(false)
  txtNum:setText("")
  txtCount:setText("")
  iconMask:setVisible(false)
  iconBg:setAlpha(0.5)
  iconBan:setVisible(false)
  txtName:setText("")
  if itemDef then
    local id = itemDef.ID
    if itemDef and itemDef.Model ~= "" then
      local str = itemDef.Model
      if string.sub(str, 1, 1) == "*" then
        local numid = tonumber(string.sub(str, 2))
        if numid and 0 < numid then
          id = numid
        end
      end
    end
    local tex = GetItemIconMgr():getItemIcon(id)
    icon:setTexture(tex)
    icon:setVisible(true)
    iconBg:setAlpha(1)
    txtName:setText(GenerateUBBStr(itemDef.Name))
    local num_text = tonumber(self.textNum:getText()) or 1
    local needCount = list.count * num_text
    txtCount:setText("/" .. needCount)
    local isGroup = false
    local craftingId = itemData.craftID
    if 0 < craftingId then
      local def = DefMgr:getCraftingDef(craftingId)
      if def and def.IsGroup then
        isGroup = true
      end
    end
    local count = ClientBackpack:getItemCountInNormalPack(itemDef.ID)
    txtNum:setText(tostring(count))
    local enough = needCount <= count
    if not enough then
      if isGroup then
        local start = self.replaceItemIndex[idx]
        if itemDef then
          local groupNum = LuaCraftMgr and LuaCraftMgr:getSameGroupItemNum(itemDef.ItemGroup) or CraftHelper:GetSameGroupItemNum(itemDef.ItemGroup)
          local replaceItemID
          for i = start + 1, groupNum do
            local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
            count = ClientBackpack:getItemCountInNormalPack(tempId) + count
            if 0 < count then
              start = i
              replaceItemID = tempId
            end
          end
          if not replaceItemID then
            for i = 1, start do
              local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
              count = ClientBackpack:getItemCountInNormalPack(tempId) + count
              if 0 < count then
                start = i
                replaceItemID = tempId
              end
            end
          end
          if replaceItemID then
            txtNum:setText(tostring(count))
            txtNum:setColor(needCount <= count and {
              r = 0,
              g = 186,
              b = 29
            } or {
              r = 255,
              g = 61,
              b = 43
            })
            return
          end
        end
      end
      txtNum:setColor({
        r = 255,
        g = 61,
        b = 43
      })
    else
      txtNum:setColor({
        r = 0,
        g = 186,
        b = 29
      })
    end
  end
end

function MiniUICraftMainView:ShowCompoundTips(index, obj, select_grid_index)
end

function MiniUICraftMainView:HideCompoundTips()
  self.compoundTips:setVisible(false)
end

function MiniUICraftMainView:refreshResultNum(num, item)
  local text = self.itemResult:getChild("text1")
  local count = 1
  if item then
    local craftingId = item.craftID
    local crafDef = DefMgr:getCraftingDef(craftingId, false, false)
    local itemNum = crafDef.ResultCount * num
    count = itemNum
  end
  text:setText(count)
  text:setVisible(true)
end

function MiniUICraftMainView:refreshResultGrid(select_grid_index, itemData)
  self.itemResult:setVisible(true)
  local resultIcon = self.itemResult:getChild("loader_item")
  local img = self.itemResult:getChild("img_cover")
  if img then
    img:setVisible(false)
  end
  local img_mask = self.itemResult:getChild("mask")
  local progress_bar = self.itemResult:getChild("pgbar")
  local txt_num = self.itemResult:getChild("text1")
  local txt_progress = self.itemResult:getChild("text0")
  local img_new = self.itemResult:getChild("img_new")
  local txt_new = self.itemResult:getChild("text2")
  local img_lock = self.itemResult:getChild("img_lock")
  resultIcon:setVisible(false)
  img_mask:setVisible(false)
  progress_bar:setVisible(false)
  txt_progress:setVisible(false)
  img_new:setVisible(false)
  txt_new:setVisible(false)
  img_lock:setVisible(false)
  self.itemResult:setVisible(false)
  self.itemResultName:setText("")
  self.itemResultDesc:setText("")
  self.num_controller:setVisible(false)
  if not select_grid_index then
    return
  end
  local item = self:isSearchShowing() and itemData or self:getCurCraftItem(select_grid_index)
  if not item then
    return
  end
  local craftingId = item.craftID
  local num = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  if num <= 0 then
    img_mask:setVisible(true)
  end
  local grid_index = CRAFT_START_INDEX + CRAFT_GRID_MAX - 1
  local itemId = item.resultID
  resultIcon:setVisible(true)
  local id = itemId
  local itemDef = ItemDefCsv:get(id)
  if itemDef and itemDef.Model ~= "" then
    local str = itemDef.Model
    if string.sub(str, 1, 1) == "*" then
      local numid = tonumber(string.sub(str, 2))
      if numid and 0 < numid then
        id = numid
      end
    end
  end
  local tex = GetItemIconMgr():getItemIcon(id)
  resultIcon:setTexture(tex)
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef then
    self.itemResult:setVisible(true)
    self.num_controller:setVisible(true)
    self.itemResultName:setText(GenerateUBBStr(itemDef.Name))
    self.allBtnName = {}
    local repleaseString = self:ReplaceItemIdToItemNameAndIcon(itemDef.Desc .. "\n" .. itemDef.GetWay)
    self.itemResultDesc:setText(GenerateUBBStr(repleaseString))
    self:setAllIconBtn()
  end
end

function MiniUICraftMainView:setAllIconBtn()
  if #self.allBtnName >= 1 then
    for i = 1, #self.allBtnName do
      local btnName = self.allBtnName[i]
      local pos_beg = 1
      local pos_end = string.find(btnName, "_")
      local itemid = 0
      local num = 0
      if pos_end ~= nil then
        pos_beg = pos_end + 1
        pos_end = string.find(btnName, "_", pos_beg)
        itemid = tonumber(string.sub(btnName, pos_beg, pos_end - 1), 10)
        pos_beg = pos_end + 1
        num = tonumber(string.sub(btnName, pos_beg), 10)
      end
      local btnObj = self.itemResultDesc:getHtmlUIObject(btnName)
      local tmpBottom = UIPackage:createObject("adventure", "newItemTipsFrame_itemBtn")
      btnObj:addChild(tmpBottom)
      btnObj:retain()
      local btn_info = btnObj:getChild("")
      GetInst("MiniUIEventDispatcher"):addEventListener(btn_info, UIEventType_Click, function(obj, context)
        local text_id_obj = obj:getChild("text_id")
        local itemid = tonumber(text_id_obj:getText())
        local param = {
          id = itemid,
          index = 0,
          isOutSideCall = true,
          mousePx = 0,
          mousePy = 0
        }
        SetNewTips(param)
      end)
      local icon = btn_info:getChild("icon")
      local text_id = btn_info:getChild("text_id")
      text_id:setText(itemid)
      if icon ~= nil then
        local tex = MiniuiGetModelIconParams(itemid)
        if tex then
          icon:setTexture(tex)
        else
          tex = MiniuiGetItemIconTexture(itemid)
          if tex then
            icon:setTexture(tex)
          end
        end
        icon:setVisible(true)
      end
    end
  end
end

function MiniUICraftMainView:ReplaceItemIdToItemNameAndIcon(InputStr)
  if InputStr ~= nil and InputStr ~= "" then
    local desc = InputStr
    local _, count = desc:gsub("%@item%_", "")
    local resultDesc = desc
    if 0 < count then
      for i = 1, count do
        local _, resultCount = resultDesc:gsub("%@item%_", "")
        if 0 < resultCount then
          local itemIdString = resultDesc:match("%@item%_.-%#")
          if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
            local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
            local itemDef = ItemDefCsv:get(itemId)
            local num = i
            local repleaseName = itemDef and itemDef.Name or ""
            local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />", "DescBtn_" .. itemId .. "_" .. num)
            table.insert(self.allBtnName, "DescBtn_" .. itemId .. "_" .. num)
            repleaseName = " " .. str_tmp .. "%#c0aba1d" .. "  " .. repleaseName .. "%#n"
            local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName, 1)
            resultDesc = repleaseDesc
          end
        end
      end
    end
    return resultDesc
  end
  return ""
end

function MiniUICraftMainView:setIsIncomplete(boolValue)
  self.isIncomplete = boolValue
end

function MiniUICraftMainView:refreshSelectFlag(select_grid_index, isSearch)
  local list = isSearch and self.searchResultList or self.itemList
  local obj = list:getChild(self.selectIndex)
  if obj then
    obj:getChild("img_cover"):setVisible(false)
  end
  self.selectIndex = select_grid_index
  local obj = list:getChild(self.selectIndex)
  if obj then
    obj:getChild("img_cover"):setVisible(true)
  end
end
