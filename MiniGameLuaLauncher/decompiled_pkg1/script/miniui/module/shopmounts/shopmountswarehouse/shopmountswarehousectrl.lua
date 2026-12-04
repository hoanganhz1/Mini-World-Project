local shopMountsWarehouseCtrl = Class("shopMountsWarehouseCtrl", ClassList.UIBaseCtrl)

function shopMountsWarehouseCtrl:Create(param)
  return ClassList.shopMountsWarehouseCtrl.new(param)
end

function shopMountsWarehouseCtrl:Init(param)
  self.super:Init(param)
  self.define.sortTypeTbl = {
    none = 1,
    general = 2,
    senior = 3,
    number = 4
  }
  self.define.horseType = {general = 1, senior = 2}
  self.define.HorseFragmetId = {general = 10031, senior = 10032}
  self.selectType = 1
end

function shopMountsWarehouseCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(5100)
  self.view.root:makeFullScreen()
  self.model:SetMountsList()
  local len = #self.model:GetMountsList(self.selectType)
  if 0 < len then
    self.view.widgets.mountsList:setNumItems(len)
    self.view.widgets.buttonJump:setVisible(false)
  else
    self.view.widgets.buttonJump:setVisible(true)
  end
  self.view:ShowSortListChange(self.selectType)
end

function shopMountsWarehouseCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("22", "SHOP_MOUNT_WAREHOUSE", "-", "view")
  standReportEvent("22", "SHOP_MOUNT_WAREHOUSE", "WarehouseInterface", "view")
end

function shopMountsWarehouseCtrl:Reset()
  self.super:Reset()
end

function shopMountsWarehouseCtrl:FGUIHandleEvent(eventName)
end

function shopMountsWarehouseCtrl:ButtonCloseClick()
  GetInst("MiniUIManager"):CloseUI("shopMountsWarehouseAutoGen")
end

function shopMountsWarehouseCtrl:MountsListItemRenderer(comp, idx, obj)
  local HorseIdList = self.model:GetMountsList(self.selectType)
  if not HorseIdList[idx + 1] or next(HorseIdList[idx + 1]) == nil then
    return
  end
  local accountItem = HorseIdList[idx + 1].accountItem
  local isFullHorse = self.model:IsFullHorseFragment(HorseIdList[idx + 1].horseBaseId, accountItem.itemId)
  local canRevert = self.model:CanRevertFragment(accountItem)
  local isShowRedTag = isFullHorse and canRevert
  self.view:MountsItemRenderer(obj, idx + 1, HorseIdList[idx + 1], isShowRedTag)
end

function shopMountsWarehouseCtrl:MountsListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local mountsList = self.view.widgets.mountsList
  local gird_index = mountsList:getChildIndex(item) + 1
  local itemIndex = mountsList:childIndexToItemIndex(gird_index) or 1
  local HorseIdList = self.model:GetMountsList(self.selectType)
  local param = {}
  
  local function callback()
    print("ShopWarehouseCtrl:ItemOnClick:callback:")
    self.model:SetMountsList()
    local len = #self.model:GetMountsList(self.selectType)
    self.view.widgets.mountsList:setNumItems(len)
    self.view:ShowSortListChange(self.selectType)
  end
  
  param.callback = callback
  param.itemData = nil
  param.disableOperateUI = true
  param.itemData = HorseIdList[itemIndex]
  local accountItem = param.itemData and param.itemData.accountItem or {itemId = 0, num = 0}
  param.canConvert = self.model:IsFullHorseFragment(HorseIdList[itemIndex].horseBaseId, accountItem.itemId) or accountItem.itemId == self.define.HorseFragmetId.general
  GetInst("UIManager"):Open("ShopWareInfo", param)
  self.view:ClickMountsListItem(item, accountItem.itemId)
end

function shopMountsWarehouseCtrl:ButtonSortClick()
  local isShow = self.view.widgets.sortList:isVisible()
  self.view.widgets.sortList:setVisible(not isShow)
  local rotation = isShow and 180 or 0
  self.view.widgets.arrow:setRotation(rotation)
end

function shopMountsWarehouseCtrl:sortListBtnNoneClick()
  self:sortBtnClick(self.define.sortTypeTbl.none)
end

function shopMountsWarehouseCtrl:sortListBtnGeneralClick()
  self:sortBtnClick(self.define.sortTypeTbl.general)
end

function shopMountsWarehouseCtrl:sortListBtnSeniorClick()
  self:sortBtnClick(self.define.sortTypeTbl.senior)
end

function shopMountsWarehouseCtrl:sortListBtnNumberClick()
  self:sortBtnClick(self.define.sortTypeTbl.number)
end

function shopMountsWarehouseCtrl:sortBtnClick(clickType)
  if self.selectType == clickType then
    return
  end
  self.selectType = clickType
  local len = #self.model:GetMountsList(self.selectType)
  self.view.widgets.mountsList:setNumItems(len)
  self.view:ShowSortListChange(self.selectType)
end

function shopMountsWarehouseCtrl:ButtonJumpClick()
  GetInst("MiniUIManager"):CloseUI("shopMountsWarehouseAutoGen")
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.gashapon, nil, {
    subTabType = shoptabDta.mountsMall
  })
end
