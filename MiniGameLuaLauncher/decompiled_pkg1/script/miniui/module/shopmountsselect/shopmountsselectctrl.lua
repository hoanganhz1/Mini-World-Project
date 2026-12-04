local shopMountsSelectCtrl = Class("shopMountsSelectCtrl", ClassList.UIBaseCtrl)

function shopMountsSelectCtrl:Create(param)
  return ClassList.shopMountsSelectCtrl.new(param)
end

function shopMountsSelectCtrl:Init(param)
  self.super:Init(param)
  self.selectIdx = 1
end

function shopMountsSelectCtrl:Start()
  self.super:Start()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(2001)
  self.view.root:makeFullScreen()
end

function shopMountsSelectCtrl:Refresh()
  self.super:Refresh()
  self.view:showFream()
  self.view.widgets.fream_selectMountsList:setVirtual()
  self:SetSortRideList()
end

function shopMountsSelectCtrl:Reset()
  self.super:Reset()
end

function shopMountsSelectCtrl:FGUIHandleEvent(eventName)
end

function shopMountsSelectCtrl:SetSortRideList()
  local ShopMountsMallCtr = GetInst("UIManager"):GetCtrl("ShopMountsMall")
  local RideHorseIdList = {}
  local rRideHorseIdList = ShopMountsMallCtr.model:GetRideHorseIdList()
  for k, horseId in pairs(rRideHorseIdList) do
    local level = AccountManager:getAccountData():getHorseLevel(horseId)
    level = level == -1 and 0 or level
    local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level + 1)
    if storeHorseDef then
      local ItemID = storeHorseDef.UnlockItemID
      local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(ItemID)
      table.insert(RideHorseIdList, {mountsId = horseId, mountsNum = hasNum})
    else
      storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
      if storeHorseDef then
        table.insert(RideHorseIdList, {mountsId = horseId, mountsNum = -1})
      end
    end
  end
  self:SortMounts(RideHorseIdList, false)
end

function shopMountsSelectCtrl:SortMounts(mountsList, isByTime)
  table.sort(mountsList, function(a, b)
    if isByTime then
      return a.mountsId > b.mountsId
    elseif a.mountsNum == b.mountsNum then
      return a.mountsId > b.mountsId
    else
      return a.mountsNum > b.mountsNum
    end
  end)
  self.model:SetSortRideList(mountsList)
  local uin = AccountManager and AccountManager:getUin() or 0
  local horseId = getkv("player_mounts_mall_select" .. uin)
  for k, v in ipairs(mountsList) do
    if v.mountsId == horseId then
      self.selectIdx = k
      break
    end
  end
  local len = #self.model:GetSortRideList()
  self.view.widgets.fream_selectMountsList:setNumItems(len)
  self.view.widgets.fream_selectMountsList:scrollToView(self.selectIdx - 1)
  self.model:SetCurSelectRideIndex(self.selectIdx)
end

function shopMountsSelectCtrl:Fream_selectMountsListItemRenderer(comp, idx, obj)
  local selectIndex = self.model:GetCurSelectRideIndex()
  local RideHorseIdList = self.model:GetSortRideList()
  self.view:MountsListItemRenderer(obj, idx + 1, RideHorseIdList[idx + 1].mountsId, self.selectIdx)
end

function shopMountsSelectCtrl:Fream_selectMountsListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local fream_selectMountsList = self.view.widgets.fream_selectMountsList
  local gird_index = fream_selectMountsList:getChildIndex(item) + 1
  local itemIndex = fream_selectMountsList:childIndexToItemIndex(gird_index) or 1
  self.selectIdx = itemIndex
  self.model:SetCurSelectRideIndex(itemIndex)
  self.view:MountsListClickItem(obj, context)
  local ShopMountsMallCtr = GetInst("UIManager"):GetCtrl("ShopMountsMall")
  local RideHorseIdList = self.model:GetSortRideList()
  local horseId = RideHorseIdList[itemIndex] and RideHorseIdList[itemIndex].mountsId or 1
  ShopMountsMallCtr:setSelectRideView(horseId)
  local uin = AccountManager and AccountManager:getUin() or 0
  setkv("player_mounts_mall_select" .. uin, horseId)
end

function shopMountsSelectCtrl:OkBtnClick()
  local ShopMountsMallCtr = GetInst("UIManager"):GetCtrl("ShopMountsMall")
  ShopMountsMallCtr:Hide()
  local selectIndex = self.model:GetCurSelectRideIndex()
  local RideHorseIdList = self.model:GetSortRideList()
  local horseId = RideHorseIdList[selectIndex].mountsId
  local uin = AccountManager and AccountManager:getUin() or 0
  setkv("player_mounts_mall_select" .. uin, horseId)
  ShopMountsMallCtr:Show()
  GetInst("MiniUIManager"):CloseUI("shopMountsSelectAutoGen")
end

function shopMountsSelectCtrl:Fream_selectBtn_showSortClick()
  self.view:showFreamSort()
end

function shopMountsSelectCtrl:Fream_selectFream_sortBtn_selectNumClick()
  self.view:showFreamSort()
  self.view:changeSelectState(true)
  local RideHorseIdList = self.model:GetSortRideList()
  self:SortMounts(RideHorseIdList, false)
end

function shopMountsSelectCtrl:Fream_selectFream_sortBtn_selectTimeClick()
  self.view:showFreamSort()
  self.view:changeSelectState(false)
  local RideHorseIdList = self.model:GetSortRideList()
  self:SortMounts(RideHorseIdList, true)
end
