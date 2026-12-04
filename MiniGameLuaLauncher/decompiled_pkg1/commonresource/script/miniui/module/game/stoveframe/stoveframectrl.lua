local StoveFrameCtrl = Class("StoveFrameCtrl", ClassList.UIBaseCtrl)

function StoveFrameCtrl:Create(param)
  return ClassList.StoveFrameCtrl.new(param)
end

function StoveFrameCtrl:Init(param)
  self.super:Init(param)
end

function StoveFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:Init()
  self:RigisterEvent()
end

function StoveFrameCtrl:Refresh()
  self.currentgroupid = 0
  self.currentcrafid = 0
  self.super:Refresh()
  self.view:SetView(self.model:GetBlockDef())
  self:RefreshStove()
  self:StarTime()
end

function StoveFrameCtrl:RefreshStove()
  self.model:Initmode()
  local num = self.model:GetGroupNum()
  self:SetGroupNum(num)
  self:ReshFurnaceItem()
end

function StoveFrameCtrl:RigisterEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.subFurnaceBtn, UIEventType_Click, function(obj, context)
    if self.SubFurnaceBtnClick then
      self:SubFurnaceBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.numInputtext, UIEventType_LostFocus, function(obj, context)
    local num = self.view.widgets.numInputtext:getText()
    num = tonumber(num)
    if num < 1 then
      num = 1
    end
    self.view:SetStoveCreatNum(num)
  end)
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.view.root, "GE_BACKPACK_CHANGE", function(obj, eventName)
  end)
end

function StoveFrameCtrl:ReshFurnace()
  self.model:ReshFurnaceInfo()
  local num = self.model:GetFurnaceNum()
  if num < 8 then
    num = 8
  end
  self.view.widgets.leftfurnaceList:setNumItems(num)
end

function StoveFrameCtrl:Reset()
  self.super:Reset()
end

function StoveFrameCtrl:Remove()
  self.super:Reset()
end

function StoveFrameCtrl:FGUIHandleEvent(eventName)
end

function StoveFrameCtrl:Btn_maskClick(obj, context)
  self.view:SetFurnaceVisible(false)
end

function StoveFrameCtrl:Gp_HeadBtn_closeClick(obj, context)
  self:StopTime()
  GetInst("MiniUIManager"):CloseUI("StoveFrameAutoGen")
end

function StoveFrameCtrl:RigisterClickEvent(sender, event, call)
  if sender then
    event = event or UIEventType_Click
    local cData = sender:getCustomData() or {}
    if cData.eventKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(sender, cData.eventKey)
      cData.eventKey = nil
      sender:setCustomData(cData)
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, event, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
    cData.eventKey = key
    sender:setCustomData(cData)
  end
end

function StoveFrameCtrl:Btn_CreatClick(obj, context)
  if not self:ableClick() then
    return
  end
  local num = self.view:GetStoveCreatNum()
  local max = self.model:GetMaxNum(self.currentgroupid, self.currentcrafid)
  local item = self.model:GetCookBookItemByGroupidAndCrafid(self.currentgroupid, self.currentcrafid)
  if 0 < num and 0 < max and self.model:HaveFurnace() and item then
    local itemnum = num
    local container = self.model:GetContainer()
    if not container and not container:ableCooking() then
      return
    end
    container:startCooking(CurMainPlayer, item.crafid, itemnum)
    local num = ClientBackpack:updateCookBookContainer(item.crafid, CRAFT_START_INDEX, item.enough, itemnum)
    self:StarTime()
  elseif not self.model:HaveFurnace() then
    ShowGameTipsWithoutFilter(GetS(2160))
  else
    ShowGameTipsWithoutFilter(GetS(2157))
  end
  self.view:SetFurnaceVisible(false)
end

function StoveFrameCtrl:NumLessClick(obj, context)
  if not self:ableClick() then
    return
  end
  local num = self.view:GetStoveCreatNum()
  if 1 < num then
    num = num - 1
    self:SetStoveCreatNum(num)
  end
  self.view:SetFurnaceVisible(false)
end

function StoveFrameCtrl:NumMaxClick(obj, context)
  if not self:ableClick() then
    return
  end
  local num = self.model:GetMaxNum(self.currentgroupid, self.currentcrafid)
  if num < 1 then
    num = 1
  end
  self:SetStoveCreatNum(num)
  self.view:SetFurnaceVisible(false)
end

function StoveFrameCtrl:NumMoreClick(obj, context)
  if not self:ableClick() then
    return
  end
  local num = self.view:GetStoveCreatNum()
  local max = self.model:GetMaxNum(self.currentgroupid, self.currentcrafid)
  if num < max then
    num = num + 1
    self:SetStoveCreatNum(num)
  end
  self.view:SetFurnaceVisible(false)
end

function StoveFrameCtrl:SetStoveCreatNum(num)
  local maxnum = self.model:GetMaxNum(self.currentgroupid, self.currentcrafid)
  local curnum = num
  if num > maxnum then
    curnum = maxnum
  end
  if curnum < 1 then
    curnum = 1
  end
  self.view:SetStoveCreatNum(curnum)
end

function StoveFrameCtrl:UpframeList_UpListClickItem(obj, context)
  self.view:SetFurnaceVisible(false)
end

function StoveFrameCtrl:UpframeList_UpListItemRenderer(comp, idx, obj)
  local item
  if not self:IsAbleShowCook() then
    item = self.model:GetMakingitebyindex(idx + 1)
    self.view:SetUpListItem(item, comp, idx, obj, true)
  else
    item = self.model:getCookBookItemByCrafidAndIndex(self.currentcrafid, idx + 1)
    self.view:SetUpListItem(item, comp, idx, obj)
  end
  if item then
    self:RegitemEvent(obj, item.itemid)
  else
    self:RegitemEvent(obj, nil)
  end
end

function StoveFrameCtrl:LeftfurnaceListClickItem(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local clickIndex = itemNode:getCustomData() or -1
  local data = context:getDataValue()
  if -1 < clickIndex then
    local count = ClientBackpack:getGridNum(self.model:GetFurnaceGridindex())
    if count < 1 then
      local movecount = ClientBackpack:getGridNum(clickIndex)
      local container = self.model:GetContainer()
      if container then
        container:addFurnace(CurMainPlayer, clickIndex)
        CurMainPlayer:moveItem(clickIndex, self.model:GetFurnaceGridindex(), movecount)
      end
      if not self.reshFurnace then
        self.reshFurnace = GetInst("MiniUIScheduler"):regGloabel(function()
          local reshtype = self:ReshFurnaceItem()
          if reshtype and self.reshFurnace then
            GetInst("MiniUIScheduler"):unreg(self.reshFurnace)
            self.reshFurnace = nil
          end
        end, 0.3, 5)
      end
      self.view:SetFurnaceVisible(false)
      self:ReshFurnaceItem()
    end
  end
  self:RollOut()
end

function StoveFrameCtrl:LeftfurnaceListItemRenderer(comp, idx, obj)
  local iteminfo = self.model:GetFurnaceInfoByIndex(idx + 1)
  self.view:FurnaceListItemRenderer(iteminfo, comp, idx, obj)
  if iteminfo then
    self:RegitemEvent(obj, iteminfo.itemId)
  else
    self:RegitemEvent(obj, nil)
  end
end

function StoveFrameCtrl:CraftTipListClickItem(obj, context)
  if not self:ableClick() then
    return
  end
  self.view:SetFurnaceVisible(false)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local crafid = itemNode:getCustomData()
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(itemNode)
  tablist:setSelectedIndex(index)
  tablist:scrollToView(index)
  local item = self.model:GetCookBookItemByGroupidAndCrafid(self.currentgroupid, crafid)
  if item then
    local info = self.model:getCookBookItem(crafid, item.materials)
    if info then
      self.currentcrafid = crafid
      local num = self.model:getCookBookItemNumByCrafid(crafid)
      self.view.widgets.upframeList_UpList:setNumItems(num)
      self:ReshMainItem()
      self:SetStoveCreatNum(1)
    end
  end
  self:RollOut()
end

function StoveFrameCtrl:CraftTipListTouchBeginItem(obj, context)
  if not self:ableClick() then
    return
  end
  self.view:SetFurnaceVisible(false)
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getSelectedIndex()
  local itemNode
  if 0 < index then
    itemNode = tablist:getChildAt(index)
  end
  if index < 0 or not itemNode then
    return
  end
  itemNode = tolua.cast(itemNode, "miniui.GObject")
  local crafid = itemNode:getCustomData()
  tablist:setSelectedIndex(index)
  tablist:scrollToView(index)
  local item = self.model:GetCookBookItemByGroupidAndCrafid(self.currentgroupid, crafid)
  if item then
    local info = self.model:getCookBookItem(crafid, item.materials)
    if info then
      self.currentcrafid = crafid
      local num = self.model:getCookBookItemNumByCrafid(crafid)
      self.view.widgets.upframeList_UpList:setNumItems(num)
      self:ReshMainItem()
      self:SetStoveCreatNum(1)
    end
  end
  self:RollOut()
end

function StoveFrameCtrl:CraftTipListItemRenderer(comp, idx, obj)
  local item = self.model:GetGroupItemByIndex(self.currentgroupid, idx + 1)
  self.view:SetTipItemInfo(item, comp, idx, obj)
  if item then
    self:RegitemEvent(obj, item.itemid)
  else
    self:RegitemEvent(obj, nil)
  end
end

function StoveFrameCtrl:IsAbleShowCook()
  local container = self.model:GetContainer()
  if container then
    if container:isCooking() then
      return false
    else
      local info = self.model:GetStoveResultItemInfo()
      if info and info.count and info.count > 0 then
        return false
      end
    end
  end
  return true
end

function StoveFrameCtrl:ableClick()
  local container = self.model:GetContainer()
  if container then
    if container:isCooking() then
      ShowGameTipsWithoutFilter(GetS(2158))
      return false
    else
      local info = self.model:GetStoveResultItemInfo()
      if info and info.count and info.count > 0 then
        ShowGameTipsWithoutFilter(GetS(2159))
        return false
      end
    end
  end
  return true
end

function StoveFrameCtrl:RegitemEvent(obj, id)
  if self.events and self.events[obj] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, self.events[obj].key1)
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, self.events[obj].key2)
    self.events[obj] = nil
  end
  if not id then
    return
  end
  local key1, key2
  if GetClientInfo():isPC() then
    key1 = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function()
      self:RollOver(id)
    end)
    key2 = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function()
      self:RollOut()
    end)
  else
    key1 = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_TouchBegin, function()
      self:RollOver(id)
    end)
    key2 = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_TouchEnd, function()
      self:RollOut()
    end)
  end
  if not self.events then
    self.events = {}
  end
  self.events[obj] = {key1 = key1, key2 = key2}
end

function StoveFrameCtrl:FurnaceClick(obj, context)
  local count = ClientBackpack:getGridNum(self.model:GetFurnaceGridindex())
  if 0 < count then
    if not self:ableClick() then
      return
    end
    self.view:FurnaceSubVisible(true)
  else
    self.view:SetFurnaceVisible(true)
    self:ReshFurnace()
  end
end

function StoveFrameCtrl:SubFurnaceBtnClick(obj, context)
  self.model:FurnaceMoveToBackPack()
  self.view:FurnaceSubVisible(false)
  self:ReshFurnaceItem()
end

function StoveFrameCtrl:ReshFurnaceItem()
  local info = self.model:GetFurnaceItemInfo()
  self.view:SetFurnaceItemInfo(info)
  if next(info) == nil then
    return false
  end
  return true
end

function StoveFrameCtrl:ReshMainItem()
  if self:IsAbleShowCook() then
    local item = self.model:GetMainItem(self.currentgroupid, self.currentcrafid)
    self.view:SetMakeItem(item)
  else
    local resultinfo = self.model:GetStoveResultItemInfo()
    self.view:SetMakeItem(resultinfo)
  end
end

function StoveFrameCtrl:ReshProcess()
  local container = self.model:GetContainer()
  if not container then
    return
  end
  if self:IsAbleShowCook() and not self.model:isBonFire() then
    self.view:SetProcessVisible(false)
    ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
    self.view:SetProcess(0)
    self.view:SetHeatProcess(0)
    self:StopTime()
    self.currentgroupid = 0
    local num = self.model:getCookBookItemNumByCrafid(self.currentcrafid)
    if 0 < num then
      self.view.widgets.upframeList_UpList:setNumItems(num)
      self.currentgroupid = self.model:GetCookBookItemGroupidByCrafid(self.currentcrafid)
      self:ReshMainItem()
    end
  else
    self.view:SetProcessVisible(true)
    local proces = container:GetProces()
    local heatproces = container:GetHeatProces()
    self.view:SetHeatProcess(heatproces)
    if container:isCooking() then
      self.view:SetProcess(proces)
      self.currentcrafid = container:GetCurrentCraftID()
    else
      self.view:SetProcessVisible(false)
      self.view:SetProcess(0)
    end
    self.view:SetCreateButtonType(false)
    local num = self.model:GetMakingCount()
    self.view.widgets.upframeList_UpList:setNumItems(num)
    self:ReshFurnaceItem()
  end
end

function StoveFrameCtrl:StarTime()
  if self.reshTimer == nil then
    self.reshTimer = GetInst("MiniUIScheduler"):regGloabel(function()
      self:ReshFurnaceItem()
      self:ReshMainItem()
      self:ReshProcess()
    end, 0.3, -1)
  end
end

function StoveFrameCtrl:StopTime()
  if self.reshTimer then
    GetInst("MiniUIScheduler"):unreg(self.reshTimer)
    self.reshTimer = nil
  end
end

function StoveFrameCtrl:PotItemClick(obj, context)
  self.view:SetFurnaceVisible(false)
  local container = self.model:GetContainer()
  if not container then
    return
  end
  if not container:isCooking() and self.model:HaveResult() then
    self.model:ResultMoveToBackPack()
    self:RefreshStove()
    self:ReshMainItem()
    if not self.model:HaveResult() then
      self.view:SetCreateButtonType(true)
    else
      self.view:SetCreateButtonType(false)
    end
  else
  end
end

function StoveFrameCtrl:RollOver(id)
  self.TimeRecipeId = GetInst("MiniUIScheduler"):regGloabel(function()
    if 0 < id then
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
  end, 0.5, 0)
end

function StoveFrameCtrl:RollOut()
  if not self.isAltKeyDown then
    HideMTipsInfo()
  end
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
  if self.TimeRecipeId then
    GetInst("MiniUIScheduler"):unreg(self.TimeRecipeId)
    self.TimeRecipeId = nil
  end
end

function StoveFrameCtrl:CraftBaseClickItem(obj, context)
  self.view:SetFurnaceVisible(false)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local groupid = itemNode:getCustomData()
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(itemNode)
  local line = tablist:getCustomData()
  if not self:ableClick() then
    self:RemoveTip()
    self.currentline = line
    return
  end
  self.currentcrafid = 0
  if groupid then
    local num = self.model:GetGroupItemsNumByGroupId(groupid)
    self.currentgroupid = groupid
    if 0 < num then
      self:setCraftTip(num, line, index)
    else
      self:RemoveTip()
      self.currentline = line
      local item = self.model:GetGroupItems(self.currentgroupid)
      if item then
        local titem = self.model:GetCookBookItemByGroupidAndCrafid(self.currentgroupid, item.crafid)
        if item then
          local info = self.model:getCookBookItem(item.crafid, item.materials)
          if info then
            self.currentcrafid = item.crafid
            local num = self.model:getCookBookItemNumByCrafid(item.crafid)
            self.view.widgets.upframeList_UpList:setNumItems(num)
            self:ReshMainItem()
            self:SetStoveCreatNum(1)
          end
        end
      end
    end
  else
    self:RemoveTip()
  end
  tablist:setSelectedIndex(index)
  tablist:scrollToView(index)
end

function StoveFrameCtrl:CraftBaseTouchBeginItem(obj, context)
  self.view:SetFurnaceVisible(false)
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getSelectedIndex()
  local itemNode = tablist:getChildAt(index)
  if index < 0 or not itemNode then
    return
  end
  itemNode = tolua.cast(itemNode, "miniui.GObject")
  local groupid = itemNode:getCustomData()
  local line = tablist:getCustomData()
  if not self:ableClick() then
    self:RemoveTip()
    self.currentline = line
    return
  end
  self.currentcrafid = 0
  if groupid then
    local num = self.model:GetGroupItemsNumByGroupId(groupid)
    self.currentgroupid = groupid
    if 0 < num then
      self:setCraftTip(num, line, index)
    else
      self:RemoveTip()
      self.currentline = line
      local item = self.model:GetGroupItems(self.currentgroupid)
      if item then
        local titem = self.model:GetCookBookItemByGroupidAndCrafid(self.currentgroupid, item.crafid)
        if item then
          local info = self.model:getCookBookItem(item.crafid, item.materials)
          if info then
            self.currentcrafid = item.crafid
            local num = self.model:getCookBookItemNumByCrafid(item.crafid)
            self.view.widgets.upframeList_UpList:setNumItems(num)
            self:ReshMainItem()
            self:SetStoveCreatNum(1)
          end
        end
      end
    end
  else
    self:RemoveTip()
  end
  tablist:setSelectedIndex(index)
  tablist:scrollToView(index)
end

function StoveFrameCtrl:CraftBaseItemRenderer(comp, idx, obj)
  local line = comp:getCustomData()
  local groupid = self.model:GetGroupIdByIndex(line * 4 + idx + 1)
  local iteminfo = self.model:GetItemInfo(groupid)
  local items = self.model:GetGroupItems(groupid)
  self.view:SetCraftListItem(groupid, iteminfo, items, comp, idx, obj)
  if groupid ~= nil then
    self:RegitemEvent(obj, groupid)
  else
    self:RegitemEvent(obj, nil)
  end
end

function StoveFrameCtrl:SetGroupNum(num)
  local craftlist = self.view:GetCraftlist()
  self:clearList(craftlist)
  local listcont = math.floor(num / 4)
  local needsetLast = false
  local lastcont = num % 4
  if 0 < lastcont then
    listcont = listcont + 1
    needsetLast = true
  end
  for i = 1, listcont do
    local obj = craftlist:getFromPool(self.model:GetStoveTemp())
    local list = obj:getChild("list")
    list:setCustomData(i - 1)
    GetInst("MiniUIEventDispatcher"):addEventListener(list, UIEventType_TouchBegin, function(obj, context)
      self:CraftBaseTouchBeginItem(obj, context)
    end)
    GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
      self:CraftBaseItemRenderer(comp, idx, obj)
    end)
    craftlist:addChildAt(obj, i - 1)
    if i < listcont then
      list:setNumItems(4)
    elseif needsetLast then
      list:setNumItems(lastcont)
    else
      list:setNumItems(4)
    end
  end
end

function StoveFrameCtrl:clearList(list)
  local count = list:getNumItems()
  for i = 1, count do
    local item = list:getChildAt(0)
    if item then
      list:removeChildAt(0)
    end
  end
end

function StoveFrameCtrl:setCraftTip(num, line, index)
  self:RemoveTip()
  self.craftline = line
  local craftlist = self.view:GetCraftlist()
  local obj = craftlist:getFromPool(self.model:GetTipTemp())
  local list = obj:getChild("list")
  local back = obj:getChild("bg_BackGround")
  local topctrl = obj:getController("m2_arrCtrl")
  GetInst("MiniUIEventDispatcher"):addEventListener(list, UIEventType_ClickItem, function(obj, context)
    self:CraftTipListClickItem(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(list, UIEventType_TouchEnd, function(obj, context)
    self:CraftTipListTouchBeginItem(obj, context)
  end)
  GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
    self:CraftTipListItemRenderer(comp, idx, obj)
  end)
  if num <= 4 then
    obj:setHeight(109)
    list:setHeight(98)
    back:setHeight(98)
  elseif 4 < num then
    obj:setHeight(117)
    list:setHeight(107)
    back:setHeight(107)
  end
  craftlist:addChildAt(obj, line + 1)
  list:setNumItems(num)
  topctrl:setSelectedIndex(index)
end

function StoveFrameCtrl:RemoveTip()
  self:RemoveSelect()
  if self.craftline and self.craftline >= 0 then
    local craftlist = self.view:GetCraftlist()
    local numChildren = craftlist:numChildren()
    if numChildren > self.craftline then
      local obj = craftlist:getChildAt(self.craftline)
      if obj then
        local list = obj:getChild("list")
        list:setSelectedIndex(-1)
      end
    end
    if numChildren > self.craftline + 1 then
      local tip = craftlist:getChildAt(self.craftline + 1)
      if tip then
        craftlist:removeChildAt(self.craftline + 1)
      end
    end
    self.craftline = -1
  end
end

function StoveFrameCtrl:RemoveSelect()
  if self.currentline and self.currentline >= 0 then
    local craftlist = self.view:GetCraftlist()
    local obj = craftlist:getChildAt(self.currentline)
    if obj then
      local list = obj:getChild("list")
      list:setSelectedIndex(-1)
    end
    self.currentline = -1
  end
end
