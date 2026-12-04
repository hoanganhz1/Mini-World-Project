local Exchange_ShopCtrl = Class("Exchange_ShopCtrl", ClassList.UIBaseCtrl)

function Exchange_ShopCtrl:Create(param)
  return ClassList.Exchange_ShopCtrl.new(param)
end

function Exchange_ShopCtrl:Init(param)
  self.super:Init(param)
  self.ExchangeType = 1
  self.BuyItemIndex = 1
  self.BuyItemId = 1
  self.BuyItemCostNum = 0
  self.define.ChangeType = {
    cheap = 1,
    expensive = 2,
    fragment = 3
  }
  self.define.ShowSkinSetting = {
    actorAnim = 100108,
    actorEffect = 1038,
    soundPath = "sounds/skin/%s.ogg"
  }
  self.define.itemTag = {
    none = 0,
    new = 1,
    hot = 2
  }
end

function Exchange_ShopCtrl:Start()
  self.super:Start()
  self.model:LoadExchangeList()
  self.view:InitView()
  self.view.widgets.list_commodity:setVirtual()
end

function Exchange_ShopCtrl:Refresh()
  self.super:Refresh()
  self.ExchangeType = self.model:GetIncomingParam().exchangeType or 1
  self.view:ShowTitlePic(self.ExchangeType)
  local shopList = self.model:GetExchangeData(self.ExchangeType)
  self.view.widgets.list_commodity:setNumItems(#shopList)
  self.BuyItemIndex = shopList[1].index
  self.BuyItemId = shopList[1].itemid1
  self.BuyItemCostNum = shopList[1].costnum
  self.view:ShowLeftInfo(shopList[1])
  local exchangeItemId = self.model:GetExchangeItemId(self.ExchangeType)
  self.view:showOwnItemInfo(exchangeItemId)
  if self.ExchangeType == self.define.ChangeType.cheap then
    standReportEvent("22", "SHOP_Dreambox", "Exchangestoredetails", "view")
    standReportEvent("22", "SHOP_Dreambox", "ExchangStoreexchange", "view")
  elseif self.ExchangeType == self.define.ChangeType.expensive then
    standReportEvent("22", "SHOP_Starbox", "Exchangestoredetails", "view")
    standReportEvent("22", "SHOP_Starbox", "ExchangStoreexchange", "view")
  else
    standReportEvent("22", "SHOP_Starbox", "ShardStoredetails", "view")
    standReportEvent("22", "SHOP_Starbox", "ShardStoreexchange", "view")
  end
end

function Exchange_ShopCtrl:Reset()
  self.super:Reset()
  self.view:detachAvatarView()
end

function Exchange_ShopCtrl:FGUIHandleEvent(eventName)
end

function Exchange_ShopCtrl:Btn_backClick()
  GetInst("MiniUIManager"):CloseUI("Exchange_ShopAutoGen")
end

function Exchange_ShopCtrl:Btn_detailsClick()
  local itemDef = _G.ItemUseSkinDef[self.BuyItemId]
  if not itemDef then
    return
  end
  if self.ExchangeType == self.define.ChangeType.cheap then
    standReportEvent("22", "SHOP_Dreambox", "Exchangestoredetails", "click", {
      standby1 = self.BuyItemId
    })
  elseif self.ExchangeType == self.define.ChangeType.expensive then
    standReportEvent("22", "SHOP_Starbox", "Exchangestoredetails", "click", {
      standby1 = self.BuyItemId
    })
  else
    standReportEvent("22", "SHOP_Starbox", "ShardStoredetails", "click", {
      standby1 = self.BuyItemId
    })
  end
  GetInst("MiniUIManager"):CloseUI("Exchange_ShopAutoGen", true)
  GetInst("UIManager"):Open("ShopSkinDisplay", {
    skinId = itemDef.SkinID,
    tabType = 1
  })
end

function Exchange_ShopCtrl:Btn_lottery1Click()
  local isEnough = self:IsChangeEnough()
  if not isEnough then
    ShowGameTipsWithoutFilter(GetS(3284))
    return
  end
  local itemDef = _G.ItemUseSkinDef[self.BuyItemId]
  if not itemDef then
    return
  end
  local skinTime = AccountManager:getAccountData():getSkinTime(itemDef.ShowId)
  
  local function callback(ret)
    HideNoTransparentLoadLoop()
    if ret and ret.ret == 0 then
      local function refreshShopInfo()
        if tolua.isnull(self.view.root) then
          return
        end
        self.view.widgets.list_commodity:refreshVirtualList()
        local exchangeItemId = self.model:GetExchangeItemId(self.ExchangeType)
        self.view:showOwnItemInfo(exchangeItemId)
        local itemDef = DefMgr:getItemDef(self.BuyItemId)
        if not itemDef or itemDef.ShowId <= 0 then
          return
        end
        local skinTime = AccountManager:getAccountData():getSkinTime(itemDef.ShowId)
        self.view:isSkinOwned(skinTime == -1)
      end
      
      GetInst("UIManager"):Open("ShopGain", {
        gainType = 3,
        id = itemDef.SkinID,
        days = itemDef.ExpireTimeType,
        call = function()
          refreshShopInfo()
        end,
        shareCallback = function()
          refreshShopInfo()
        end
      })
    end
  end
  
  local url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "welfare_lottery_exchange",
    index = self.BuyItemIndex
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ShowNoTransparentLoadLoop()
  ns_http.func.rpc(url, callback, nil, nil, true, true)
  if self.ExchangeType == self.define.ChangeType.cheap then
    standReportEvent("22", "SHOP_Dreambox", "ExchangStoreexchange", "click", {
      standby1 = self.BuyItemId
    })
  elseif self.ExchangeType == self.define.ChangeType.expensive then
    standReportEvent("22", "SHOP_Starbox", "ExchangStoreexchange", "click", {
      standby1 = self.BuyItemId
    })
  else
    standReportEvent("22", "SHOP_Starbox", "ShardStoreexchange", "click", {
      standby1 = self.BuyItemId
    })
  end
end

function Exchange_ShopCtrl:List_commodityItemRenderer(comp, idx, obj)
  local shopList = self.model:GetExchangeData(self.ExchangeType)
  if not shopList or next(shopList) == nil then
    return
  end
  self.view:ShopItemRenderer(obj, shopList[idx + 1], self.BuyItemIndex)
end

function Exchange_ShopCtrl:List_commodityClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local shopItemlist = self.view.widgets.list_commodity
  local gird_index = shopItemlist:getChildIndex(item)
  local itemIndex = shopItemlist:childIndexToItemIndex(gird_index) + 1 or 1
  local shopList = self.model:GetExchangeData(self.ExchangeType)
  if not shopList or next(shopList) == nil then
    return
  end
  self.BuyItemIndex = shopList[itemIndex].index
  self.BuyItemId = shopList[itemIndex].itemid1
  self.BuyItemCostNum = shopList[itemIndex].costnum
  self.view:RefreshShopListItem(item, shopList[itemIndex])
end

local start_pos = {x = 0, y = 0}
local yawAngle = 0

function Exchange_ShopCtrl:avatarLoaderTouchBegin(obj, context)
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  if not modelView then
    return
  end
  yawAngle = modelView:getCameraYaw()
  start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function Exchange_ShopCtrl:avatarLoaderTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  if not modelView then
    return
  end
  local deltaX = cur_pos.x - start_pos.x
  local angleX = yawAngle + deltaX
  modelView:setRotateAngle(-angleX)
end

function Exchange_ShopCtrl:IsChangeEnough()
  local isEnough = false
  local exchangeItemId = self.model:GetExchangeItemId(self.ExchangeType)
  local itemNum = AccountManager:getAccountData():getAccountItemNum(exchangeItemId) or 0
  if itemNum >= self.BuyItemCostNum then
    isEnough = true
  end
  return isEnough
end
