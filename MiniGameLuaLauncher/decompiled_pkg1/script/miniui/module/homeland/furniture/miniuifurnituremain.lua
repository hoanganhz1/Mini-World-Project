local MiniUIFurnitureMain = Class("MiniUIFurnitureMain", ClassList.MiniUICommonNodeClass)

function MiniUIFurnitureMain:init(param)
end

function MiniUIFurnitureMain:initCtrl()
  self.frametitle = tolua.cast(self.rootNode:getChild("title"), "miniui.GComponent")
  self.tp_currency1 = tolua.cast(self.rootNode:getChild("tp_currency1"), "miniui.GComponent")
  self.tp_currency2 = tolua.cast(self.rootNode:getChild("tp_currency2"), "miniui.GComponent")
  self.MiniCoinNum = tolua.cast(self.tp_currency1:getChild("num"), "miniui.GTextField")
  self.ManorCoinNum = tolua.cast(self.tp_currency2:getChild("num"), "miniui.GTextField")
  self.ManorCoinNumIcon = tolua.cast(self.tp_currency2:getChild("icon_currency"), "miniui.GLoader")
  self.list_normal = tolua.cast(self.rootNode:getChild("list_normal"), "miniui.GList")
  self.dismantleBtn = tolua.cast(self.rootNode:getChild("btn3"), "miniui.GButton")
  self.tab1Btn = tolua.cast(self.rootNode:getChild("tab1"), "miniui.GButton")
  self.tab2Btn = tolua.cast(self.rootNode:getChild("tab2"), "miniui.GButton")
  self.headicon = tolua.cast(self.rootNode:getChild("icon_head"):getChild("headicon"), "miniui.GLoader")
  self.text_talkbubble = tolua.cast(self.rootNode:getChild("text_talkbubble"), "miniui.GTextField")
  self.text_nothing = tolua.cast(self.rootNode:getChild("text_nothing"), "miniui.GTextField")
  self.text_none = tolua.cast(self.rootNode:getChild("text_none"), "miniui.GTextField")
  self.pic_none = tolua.cast(self.rootNode:getChild("pic_none"), "miniui.GLoader")
  local def = MonsterCsv:get(GetOpenDialogueByItemID())
  if def and def.Icon then
    local iconPath = "ui/roleicons/" .. def.Icon .. ".png"
    self.headicon:setIcon(iconPath)
  end
  self.selItem_title_menuname = tolua.cast(self.rootNode:getChild("title_menuname"), "miniui.GTextField")
  self.selItem_text_own = tolua.cast(self.rootNode:getChild("text_own"), "miniui.GTextField")
  self.sel_details = tolua.cast(self.rootNode:getChild("sel_details"), "miniui.GComponent")
  self.sel_details_item = tolua.cast(self.sel_details:getChild("n38"), "miniui.GComponent")
  self.sel_details_describe = tolua.cast(self.sel_details:getChild("text_describe"), "miniui.GTextField")
  self.sel_details_text_1 = tolua.cast(self.sel_details:getChild("text_1"), "miniui.GTextField")
  self.sel_details_quality = tolua.cast(self.sel_details:getChild("text_quality"), "miniui.GTextField")
  self.sel_details_series = tolua.cast(self.sel_details:getChild("text_series"), "miniui.GTextField")
  self.list_materials = tolua.cast(self.rootNode:getChild("list_materials"), "miniui.GList")
  self.editctrl = tolua.cast(self.rootNode:getChild("numcontrol"):getChild("n26"), "miniui.GComponent")
  self.editleftBtn = tolua.cast(self.editctrl:getChild("n49"), "miniui.GButton")
  self.editrightBtn = tolua.cast(self.editctrl:getChild("n48"), "miniui.GButton")
  self.edittopBtn = tolua.cast(self.editctrl:getChild("n52"), "miniui.GButton")
  self.editinput = self.editctrl:getChild("n51")
  local toptitle = tolua.cast(self.frametitle:getChild("title"), "miniui.GLabel")
  toptitle:setText(GetS(41905))
  self.MiniCoinNum:setText(AccountManager:getAccountData():getMiniCoin())
  self.ManorCoinNum:setText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  self.tp_currency1:getController("tpCoin"):setSelectedIndex(1)
  self.tp_currency2:getController("tpCoin"):setSelectedIndex(3)
  self.text_talkbubble:setText(GetS(43032))
  self.list_normal:setNumItems(0)
  self.list_materials:setNumItems(0)
  self.data = {}
  self.data.dataLockCache = {}
  self.data.curSelectTabIndex = 1
  self.data.curSelectSubIndex = 1
  self.data.listSortData = {}
  self.selectCreateItemId = 0
  self.selectlistItemIndex = {}
  self.data.MaterialNum = 4
  self.data.dismantleres = {}
  self.data.listItemNode = {}
  self.rootNode:getController("c2"):setSelectedIndex(1)
  local subIndex = self:GetSelectSubIndex()
  local ret = GetInst("HomeLandConfig"):GetSubTypeLabelInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.GoodsProducer, self:GetSelectTabIndex())
  if 0 < #ret then
    GetInst("HomeLandService"):ReqProducerInfo(ret[subIndex].id, "disassemble")
  end
  local params = {}
  standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_TOP", "-", "view")
  params.standby1 = AccountManager:getAccountData():getMiniCoin()
  standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_TOP", "MiniCoin", "view", params)
  params.standby1 = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
  standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_TOP", "HomelandCoin", "view", params)
  standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_TOP", "Close", "view")
  standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE", "FurnitureTab", "view")
  standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE", "BuildingMaterialsTab", "view")
  standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_FURNITURE", "-", "view")
  standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_FURNITURE", "FurnitureDismantle", "view")
end

function MiniUIFurnitureMain:onLoad()
  if not self.rootNode then
    return
  end
  self:initCtrl()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.list_normal, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GButton")
    local itemid = tonumber(item:getName())
    if self:GetBackpackItemTotalNum(itemid) > 0 then
      self:HideCreateBoxItemBoxTexture(itemid)
      self:ShowListItemInfoDetail(itemid)
      local id = self:GetCurSubLableInfoID()
      self.selectlistItemIndex[id] = self.list_normal:getChildIndex(item) + 1
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.tab1Btn, UIEventType_Click, function(obj, context)
    if self:GetSelectSubIndex() == 1 then
      return
    end
    self:SetSelectSubIndex(1)
    self:ReqItemInfo()
    self.rootNode:getController("tab"):setSelectedIndex(0)
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE", "FurnitureTab", "click")
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_FURNITURE", "-", "view")
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_FURNITURE", "FurnitureDismantle", "view")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.tab2Btn, UIEventType_Click, function(obj, context)
    if self:GetSelectSubIndex() == 2 then
      return
    end
    self:SetSelectSubIndex(2)
    self:ReqItemInfo()
    self.rootNode:getController("tab"):setSelectedIndex(1)
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE", "BuildingMaterialsTab", "click")
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_BUILDINGMATERIALS", "-", "view")
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_BUILDINGMATERIALS", "BuildingMaterialsDismantle", "view")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.frametitle:getChild("btn"), UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIFurnitureMain")
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_TOP", "Close", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.editleftBtn, UIEventType_Click, function(obj, context)
    if self.selectCreateItemId == 0 then
      return
    end
    local nowNum = tonumber(self.editinput:getText())
    if 1 < nowNum then
      nowNum = nowNum - 1
      self.editinput:setText(nowNum)
      self:UpdateDismantleItem(self.selectCreateItemId, nowNum)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.editrightBtn, UIEventType_Click, function(obj, context)
    if self.selectCreateItemId == 0 then
      return
    end
    local nowNum = tonumber(self.editinput:getText())
    local ProducerMaxNum = self:GetBackpackItemTotalNum(self.selectCreateItemId)
    if nowNum < ProducerMaxNum then
      nowNum = nowNum + 1
      self.editinput:setText(nowNum)
      self:UpdateDismantleItem(self.selectCreateItemId, nowNum)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.edittopBtn, UIEventType_Click, function(obj, context)
    if self.selectCreateItemId == 0 then
      return
    end
    local nowNum = self:GetBackpackItemTotalNum(self.selectCreateItemId)
    self.editinput:setText(nowNum)
    self:UpdateDismantleItem(self.selectCreateItemId, nowNum)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.editinput, UIEventType_LostFocus, function(obj, context)
    if self.selectCreateItemId == 0 then
      return
    end
    local nowNum = tonumber(self.editinput:getText())
    if not nowNum or nowNum <= 0 or nowNum > self:GetBackpackItemTotalNum(self.selectCreateItemId) then
      nowNum = 1
    end
    self.editinput:setText(nowNum)
    self:UpdateDismantleItem(self.selectCreateItemId, nowNum)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.dismantleBtn, UIEventType_Click, function(obj, context)
    if self.selectCreateItemId == 0 then
      return
    end
    local nowNum = tonumber(self.editinput:getText())
    if nowNum <= 0 or nowNum > self:GetBackpackItemTotalNum(self.selectCreateItemId) then
      return
    end
    if self.data.dismantleres[self.selectCreateItemId] == false then
      return
    end
    local costitems_list = ""
    local removeItems = {}
    local ok, list = GetInst("HomeLandDataManager"):GetBackpackCostList(self.selectCreateItemId, nowNum)
    if 0 < #list then
      local backpackType = GetInst("HomeLandDataManager"):GetBackpackTypeInByItemId(self.selectCreateItemId)
      for k, v in pairs(list or {}) do
        if backpackType == GetInst("HomeLandDataManager").define.backpackType.CreateType then
          table.insert(removeItems, {
            id = v.itemid,
            num = v.num,
            sid = v.sid
          })
        else
          table.insert(removeItems, {
            item_id = v.itemid,
            goods_num = v.num,
            goods_id = v.sid
          })
        end
        if costitems_list == "" then
          costitems_list = v.sid .. "," .. v.itemid .. "," .. v.num
        else
          costitems_list = costitems_list .. "," .. v.sid .. "," .. v.itemid .. "," .. v.num
        end
      end
    end
    GetInst("HomeLandService"):ReqDismantleAsk(self.selectCreateItemId, costitems_list, removeItems, "disassemble", 0, 0, nowNum)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.tp_currency1, UIEventType_Click, function(obj, context)
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.recharge)
    local params = {}
    params.standby1 = AccountManager:getAccountData():getMiniCoin()
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_TOP", "MiniCoin", "click", params)
  end)
end

function MiniUIFurnitureMain:onShow()
  self:setOperateUI(true)
end

function MiniUIFurnitureMain:onHide()
  if not self.rootNode then
    return
  end
  self:setOperateUI(false)
end

function MiniUIFurnitureMain:onRemove()
  self:setOperateUI(false)
end

function MiniUIFurnitureMain:OnNotifyUnlockDataComplete(data, userdata)
  self:SetLockDataCache(userdata.subType, data)
  local id = self:GetCurSubLableInfoID()
  if userdata.subType == id then
    self:ShowCreateListView()
  end
end

function MiniUIFurnitureMain:OnNotifyDismantleSucceed(data, userdata)
  if self.selectCreateItemId == 0 then
    return
  end
  local t_GetItems = {}
  for k, v in pairs(data.building_bag_items) do
    local def = DefMgr:getHomeItemDef(v.id)
    table.insert(t_GetItems, {
      id = v.id,
      num = v.num,
      color = self:GetQualityColor(def.Quality)
    })
  end
  for k, v in pairs(data.playing_bag_items) do
    local def = DefMgr:getHomeItemDef(v.item_id)
    table.insert(t_GetItems, {
      id = v.item_id,
      num = v.goods_num,
      color = self:GetQualityColor(def.Quality)
    })
  end
  self.selItem_text_own:setText(GetS(459) .. self:GetBackpackItemTotalNum(self.selectCreateItemId))
  local text = tolua.cast(self.data.listItemNode[self.selectCreateItemId]:getChild("text"), "miniui.GLabel")
  text:setText(self:GetBackpackItemTotalNum(self.selectCreateItemId))
  local itemDef
  if 0 < #t_GetItems then
    local dismantlestr = ""
    for i = 1, #t_GetItems do
      itemDef = ItemDefCsv:get(t_GetItems[i].id)
      dismantlestr = dismantlestr .. "\227\128\144" .. itemDef.Name .. "\227\128\145" .. "x" .. t_GetItems[i].num .. " "
    end
    ShowGameTipsWithoutFilter(GetS(43039, dismantlestr))
    local subIndex = self:GetSelectSubIndex()
    local ret = GetInst("HomeLandConfig"):GetSubTypeLabelInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.GoodsProducer, self:GetSelectTabIndex())
    if 0 < #ret then
      GetInst("HomeLandService"):ReqProducerInfo(ret[subIndex].id, "disassemble")
    end
  end
  local params = {}
  params.standby1 = 1
  params.standby2 = self.selectCreateItemId
  params.standby3 = tonumber(self.editinput:getText())
  if self:GetSelectSubIndex() == 1 then
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_FURNITURE", "FurnitureDismantle", "click", params)
  elseif self:GetSelectSubIndex() == 2 then
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_BUILDINGMATERIALS", "BuildingMaterialsDismantle", "click", params)
  end
end

function MiniUIFurnitureMain:OnNotifyDismantleFailed(data, userdata)
  if self.selectCreateItemId == 0 then
    return
  end
  local params = {}
  params.standby1 = 0
  params.standby2 = self.selectCreateItemId
  params.standby3 = tonumber(self.editinput:getText())
  if self:GetSelectSubIndex() == 1 then
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_FURNITURE", "FurnitureDismantle", "click", params)
  elseif self:GetSelectSubIndex() == 2 then
    standReportEvent("634", "MINI_MY_HOMELAND_CRAFTMAN_DISMANTLE_STAGE_BUILDINGMATERIALS", "BuildingMaterialsDismantle", "click", params)
  end
end

function MiniUIFurnitureMain:GetCurSubLableInfoID()
  local tabIndex = self:GetSelectTabIndex()
  local subIndex = self:GetSelectSubIndex()
  local id, icon, nameid = GetInst("HomeLandConfig"):GetSubTypeItemInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.GoodsProducer, tabIndex, subIndex)
  return id
end

function MiniUIFurnitureMain:ShowCreateListView()
  self:SetListData(self:GetItemDefTableInfo())
  local infoData = self:GetListData()
  if self.data.listSortData and next(self.data.listSortData) and 0 < #infoData then
    self.rootNode:getController("c2"):setSelectedIndex(0)
    self.data.listItemNode = {}
    local numItems = #infoData
    if numItems < 25 then
      numItems = 25
    end
    self.list_normal:setNumItems(numItems)
    local id = self:GetCurSubLableInfoID()
    local itemRefresh = false
    for i = 1, #infoData do
      local itemid = infoData[i].ItemID
      local listviewitem = tolua.cast(self.list_normal:getChildAt(i - 1), "miniui.GButton")
      listviewitem:setName(itemid)
      self.data.listItemNode[itemid] = listviewitem
      local loader_icon = tolua.cast(listviewitem:getChild("loader_icon"), "miniui.GLoader")
      local text = tolua.cast(listviewitem:getChild("text"), "miniui.GLabel")
      local tex = MiniuiGetItemIconTexture(itemid)
      loader_icon:setVisible(true)
      loader_icon:setTexture(tex)
      if 0 < itemid then
        text:setText(self:GetBackpackItemTotalNum(itemid))
      end
      if not self.selectlistItemIndex[id] and i == 1 then
        itemRefresh = true
        self.selectCreateItemId = itemid
        self.selectlistItemIndex[id] = i
      end
      if self.selectCreateItemId == itemid then
        listviewitem:getController("c1"):setSelectedIndex(1)
        self:ShowListItemInfoDetail(self.selectCreateItemId)
      else
        listviewitem:getController("c1"):setSelectedIndex(0)
      end
      local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemid)
      listviewitem:getController("tpQuality"):setSelectedIndex(homeItemDef.Quality)
    end
    if itemRefresh == false then
      local sellistviewitem = tolua.cast(self.list_normal:getChildAt(self.selectlistItemIndex[id] - 1), "miniui.GButton")
      self.selectCreateItemId = tonumber(sellistviewitem:getName())
      self:HideCreateBoxItemBoxTexture(self.selectCreateItemId)
      self:ShowListItemInfoDetail(self.selectCreateItemId)
      self.list_normal:scrollToView(self.selectlistItemIndex[id] - 1)
    end
    if numItems > #infoData then
      for i = #infoData + 1, numItems do
        local listviewitem = tolua.cast(self.list_normal:getChildAt(i - 1), "miniui.GButton")
        local loader_icon = tolua.cast(listviewitem:getChild("loader_icon"), "miniui.GLoader")
        local text = tolua.cast(listviewitem:getChild("text"), "miniui.GLabel")
        loader_icon:setVisible(false)
        text:setText("")
        listviewitem:getController("c1"):setSelectedIndex(0)
        listviewitem:getController("tpQuality"):setSelectedIndex(0)
        listviewitem:setName(0)
      end
    end
    self.pic_none:setIcon("")
    self.text_none:setText("")
    local nNumCount = self.list_normal:getNumItems()
    if 0 < self.selectCreateItemId and 0 < self.selectlistItemIndex[id] and nNumCount <= self.selectlistItemIndex[id] then
      self.selectlistItemIndex[id] = self.list_normal:getNumItems()
      local listitem = tolua.cast(self.list_normal:getChildAt(self.selectlistItemIndex[id] - 1), "miniui.GButton")
      if self.selectCreateItemId ~= tonumber(listitem:getName()) then
        self.selectCreateItemId = tonumber(listitem:getName())
        self:HideCreateBoxItemBoxTexture(self.selectCreateItemId)
        self:ShowListItemInfoDetail(self.selectCreateItemId)
      end
    elseif 0 < self.selectCreateItemId and 0 < self.selectlistItemIndex[id] and nNumCount > self.selectlistItemIndex[id] then
      local listitem = tolua.cast(self.list_normal:getChildAt(self.selectlistItemIndex[id] - 1), "miniui.GButton")
      if self.selectCreateItemId ~= tonumber(listitem:getName()) then
        self.selectCreateItemId = tonumber(listitem:getName())
        self:HideCreateBoxItemBoxTexture(self.selectCreateItemId)
        self:ShowListItemInfoDetail(self.selectCreateItemId)
      end
    elseif self.selectCreateItemId == 0 and 0 < self.selectlistItemIndex[id] then
      local listitem = tolua.cast(self.list_normal:getChildAt(self.selectlistItemIndex[id] - 2), "miniui.GButton")
      if self.selectCreateItemId ~= tonumber(listitem:getName()) then
        self.selectCreateItemId = tonumber(listitem:getName())
        self:HideCreateBoxItemBoxTexture(self.selectCreateItemId)
        self:ShowListItemInfoDetail(self.selectCreateItemId)
      end
    end
  else
    self.rootNode:getController("c2"):setSelectedIndex(1)
    self.list_normal:setNumItems(25)
    for i = 1, 25 do
      local listviewitem = tolua.cast(self.list_normal:getChildAt(i - 1), "miniui.GButton")
      local loader_icon = tolua.cast(listviewitem:getChild("loader_icon"), "miniui.GLoader")
      local text = tolua.cast(listviewitem:getChild("text"), "miniui.GLabel")
      loader_icon:setVisible(false)
      text:setText("")
      listviewitem:getController("c1"):setSelectedIndex(0)
      listviewitem:getController("tpQuality"):setSelectedIndex(0)
      listviewitem:setName(0)
    end
    local uiskin = SkinConfigCtrl.getCurUseSkinId()
    local iconpath = "ui/mobile/texture" .. uiskin .. "/bigtex/img_noreview.png"
    self.pic_none:setIcon(iconpath)
    self.text_none:setText(GetS(41588))
  end
end

function MiniUIFurnitureMain:SetSelectTabIndex(index)
  self.data.curSelectTabIndex = index
end

function MiniUIFurnitureMain:GetSelectTabIndex()
  return self.data.curSelectTabIndex
end

function MiniUIFurnitureMain:SetSelectSubIndex(index)
  self.data.curSelectSubIndex = index
end

function MiniUIFurnitureMain:GetSelectSubIndex()
  return self.data.curSelectSubIndex
end

function MiniUIFurnitureMain:SetLockDataCache(subIndex, data)
  self.data.dataLockCache[subIndex] = data or {}
end

function MiniUIFurnitureMain:GetLockDataCache(subIndex)
  return self.data.dataLockCache[subIndex] or nil
end

function MiniUIFurnitureMain:GetItemDefTableInfo()
  local ret = {}
  local id = self:GetCurSubLableInfoID()
  local lockData = self:GetLockDataCache(id)
  if 0 < id then
    local data = GetInst("HomeLandConfig"):GetHomeProducerItemDef(id)
    for k, v in pairs(data) do
      if self:GetBackpackItemTotalNum(v.ItemID) >= 1 then
        table.insert(ret, v)
      end
    end
  end
  table.sort(ret, function(a, b)
    local adef = DefMgr:getHomeItemDef(a.ItemID)
    local bdef = DefMgr:getHomeItemDef(b.ItemID)
    if adef.Quality > bdef.Quality then
      return true
    elseif adef.Quality < bdef.Quality then
      return false
    end
    return adef.ItemID < bdef.ItemID
  end)
  return ret
end

function MiniUIFurnitureMain:IsShowItemDataLockState(itemId)
  local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", itemId)
  if producerDef then
    if producerDef.UnlockType == 0 or producerDef.UnlockType == 1 or producerDef.UnlockType == 3 then
      return true
    elseif producerDef.UnlockType == 2 then
      if not self.data.dataLockCache then
        return false
      end
      for k, v in pairs(self.data.dataLockCache) do
        for _k, _v in pairs(v) do
          if _v == itemId then
            return true
          end
        end
      end
    end
  end
  return false
end

function MiniUIFurnitureMain:SetListData(data)
  self.data.listSortData = data
end

function MiniUIFurnitureMain:GetListData()
  return self.data.listSortData
end

function MiniUIFurnitureMain:HideCreateBoxItemBoxTexture(id)
  self.selectCreateItemId = 0
  local infoData = self:GetListData()
  for i = 1, #infoData do
    local listviewitem = tolua.cast(self.list_normal:getChildAt(i - 1), "miniui.GButton")
    local itemid = tonumber(listviewitem:getName())
    listviewitem:getController("c1"):setSelectedIndex(0)
    if id and itemid == id then
      self.selectCreateItemId = id
      listviewitem:getController("c1"):setSelectedIndex(1)
    end
  end
end

function MiniUIFurnitureMain:ShowListItemInfoDetail(itemId)
  if itemId <= 0 then
    return
  end
  local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", itemId)
  local itemDef = ItemDefCsv:get(itemId)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not (producerDef and itemDef) or not homeItemDef then
    MessageBox(4, "ShowListItemInfoDetail error = " .. itemId)
    return
  end
  self.selItem_title_menuname:setText(itemDef.Name)
  self.selItem_text_own:setText(GetS(459) .. self:GetBackpackItemTotalNum(itemId))
  local loader_icon = tolua.cast(self.sel_details_item:getChild("loader_icon"), "miniui.GLoader")
  local text = tolua.cast(self.sel_details_item:getChild("text"), "miniui.GLabel")
  loader_icon:setTexture(MiniuiGetItemIconTexture(itemId))
  text:setText("")
  local qualityName = GetInst("HomeLandConfig"):GetQualityName(homeItemDef.Quality)
  self.sel_details_text_1:setText(GetS(41052))
  if get_game_lang() == gb_enumLang.LANGUAGE_VIE then
    self.sel_details_text_1:setFontSize(13)
  end
  if homeItemDef.Quality ~= 0 then
    self.sel_details_quality:setText("[color=" .. self:GetQualityColor(homeItemDef.Quality) .. "]" .. qualityName .. "[/color]")
  else
    self.sel_details_quality:setText(qualityName)
    self.sel_details_quality:setColor(self:GetQualityColor(homeItemDef.Quality))
  end
  self.sel_details_item:getController("tpQuality"):setSelectedIndex(homeItemDef.Quality)
  if homeItemDef.Series == 0 then
    self.sel_details_series:setVisible(false)
  else
    self.sel_details_series:setVisible(true)
    self.sel_details_series:setText(GetS(41053) .. GetS(homeItemDef.Series))
  end
  local ReplaceString = ""
  if homeItemDef and homeItemDef.ReplaceString and type(homeItemDef.ReplaceString) == "string" and 0 < string.len(homeItemDef.ReplaceString) then
    local strId = tonumber(homeItemDef.ReplaceString)
    if strId then
      local text = GetS(strId)
      if text then
        ReplaceString = text
      end
    end
  end
  if ReplaceString == "" then
    ReplaceString = itemDef.Desc
  end
  self.sel_details_describe:setText(GenerateUBBStr(ReplaceString))
  self.editinput:setText(1)
  self:UpdateDismantleItem(itemId, 1)
end

function MiniUIFurnitureMain:ReqItemInfo()
  local id = self:GetCurSubLableInfoID()
  local lockData = self:GetLockDataCache(id)
  if not lockData then
    GetInst("HomeLandService"):ReqProducerInfo(id, "disassemble")
  else
    self:ShowCreateListView()
  end
end

function MiniUIFurnitureMain:GetQualityColor(quality)
  return GetInst("HomeLandConfig"):GetQualityColorEx(quality)
end

function MiniUIFurnitureMain:GetBackpackItemTotalNum(itemId)
  local ownNum = 0
  if 0 < itemId then
    ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemId)
  end
  return ownNum
end

function MiniUIFurnitureMain:UpdateDismantleItem(itemId, dismantleCount)
  local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", itemId)
  local itemDef = ItemDefCsv:get(itemId)
  if not producerDef or not itemDef then
    MessageBox(4, "ShowListItemInfoDetail error = " .. itemId)
    return
  end
  self.data.dismantleres[itemId] = false
  self.list_materials:setNumItems(self.data.MaterialNum)
  local childitem = {}
  for i = 1, self.data.MaterialNum do
    childitem[i] = self.list_materials:getChildAt(i - 1)
  end
  for i = 1, self.data.MaterialNum do
    if producerDef["Material" .. i .. "_ID"] > 0 then
      local id = producerDef["Material" .. i .. "_ID"]
      local materialNum = producerDef["Material" .. i .. "_NUM"]
      materialNum = math.floor(materialNum * 0.6) * dismantleCount
      if 1 <= materialNum then
        local listviewitem = tolua.cast(self.list_materials:getChildAt(i - 1), "miniui.GButton")
        local loader_icon = tolua.cast(listviewitem:getChild("loader_icon"), "miniui.GLoader")
        local text = tolua.cast(listviewitem:getChild("text"), "miniui.GLabel")
        local tex = MiniuiGetItemIconTexture(id)
        loader_icon:setTexture(tex)
        if 0 < id then
          text:setText(materialNum)
        end
        self.data.dismantleres[itemId] = true
        GetInst("MiniUIEventDispatcher"):addEventListener(listviewitem, UIEventType_RollOver, function(obj, context)
          SetMTipsInfo(-1, "", false, id)
          UpdateMTipsPosForMiniUINode(listviewitem)
        end)
        GetInst("MiniUIEventDispatcher"):addEventListener(listviewitem, UIEventType_RollOut, function(obj, context)
          HideMTipsInfo()
        end)
      else
        self.list_materials:removeChild(childitem[i])
      end
    else
      self.list_materials:removeChild(childitem[i])
    end
  end
  if self.data.dismantleres[itemId] then
    self.rootNode:getController("c1"):setSelectedIndex(0)
    self.text_talkbubble:setText(GetS(43032))
    self.text_talkbubble:setFontSize(22)
    self.text_nothing:setText("")
  else
    self.rootNode:getController("c1"):setSelectedIndex(1)
    self.text_talkbubble:setText(GetS(43038))
    self.text_nothing:setText(GetS(41588))
  end
end
