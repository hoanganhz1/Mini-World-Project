local main_birthday_shopCtrl = Class("main_birthday_shopCtrl", ClassList.UIBaseCtrl)

function main_birthday_shopCtrl:Create(param)
  return ClassList.main_birthday_shopCtrl.new(param)
end

function main_birthday_shopCtrl:Init(param)
  self.super:Init(param)
  self.serverMsg = nil
end

function main_birthday_shopCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_birthday_shopCtrl:Refresh()
  self.super:Refresh()
  self:setConfigView()
  self:showAvatarView()
  if not self.serverMsg then
    self:getServerData()
  else
    self:setServerMsgView()
  end
  standReportEvent("9808", "ACTIVITY_SHOP", "-", "view")
end

function main_birthday_shopCtrl:Reset()
  self.serverMsg = nil
  if self.bodyData then
    self.view.widgets.avatarLoader:getOrInitModelView():detachActorBody(self.bodyData, 0)
    self.bodyData = nil
  end
  self.super:Reset()
end

function main_birthday_shopCtrl:FGUIHandleEvent(eventName)
end

function main_birthday_shopCtrl:Btn_buy_dressClick(obj, context)
  local itemConfig = GetInst("ActivityAnniversaryManager").configDressList[1]
  self:tryBuy(itemConfig)
end

function main_birthday_shopCtrl:Btn_cancel_dressClick(obj, context)
  threadpool:work(function()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_birthday_shop")
    if ctrl then
      local itemConfig = GetInst("ActivityAnniversaryManager").configDressList[1]
      local itemId = itemConfig.items[1].id
      local itemDef = DefMgr:getItemDef(itemId)
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(itemDef.ShowId)
      ctrl:UseNormalSkin({isUsed = true, skinDef = skinDef})
      ctrl.view.widgets.ctrl_dress:setSelectedIndex(1)
    end
  end)
end

function main_birthday_shopCtrl:Btn_use_dressClick(obj, context)
  threadpool:work(function()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_birthday_shop")
    if ctrl then
      local itemConfig = GetInst("ActivityAnniversaryManager").configDressList[1]
      local itemId = itemConfig.items[1].id
      local itemDef = DefMgr:getItemDef(itemId)
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(itemDef.ShowId)
      ctrl:UseNormalSkin({isUsed = false, skinDef = skinDef})
      ctrl.view.widgets.ctrl_dress:setSelectedIndex(2)
    end
  end)
end

function main_birthday_shopCtrl:Btn_dressClick(obj, context)
  self.view.widgets.ctrl_tap:setSelectedIndex(0)
end

function main_birthday_shopCtrl:Btn_fragmentClick(obj, context)
  self.view.widgets.ctrl_tap:setSelectedIndex(1)
end

function main_birthday_shopCtrl:Btn_itemClick(obj, context)
  self.view.widgets.ctrl_tap:setSelectedIndex(2)
end

function main_birthday_shopCtrl:getServerData()
  GetInst("ActivityAnniversaryManager"):reqMission(5, 5, nil, self:handler(self, self.taskDataCalBack))
end

function main_birthday_shopCtrl:showAvatarView()
  local itemConfig = GetInst("ActivityAnniversaryManager").configDressList[1]
  local itemId = itemConfig.items[1].id
  local itemDef = DefMgr:getItemDef(itemId)
  self.bodyData = UIActorBodyManager:getSkinBodyWithoutCache(itemDef.ShowId)
  if not self.view.widgets.avatarLoader.getOrInitModelView then
    return
  end
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  if modelView then
    modelView:attachActorBody(self.bodyData, 0, false)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchBegin, function(obj, context)
    self:avatarLoaderTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchMove, function(obj, context)
    self:avatarLoaderTouchMove(obj, context)
  end)
  local itemConfig = GetInst("ActivityAnniversaryManager").configDressList[1]
  local itemId = itemConfig.items[1].id
  local itemDef = DefMgr:getItemDef(itemId)
  local skinTime = AccountManager:getAccountData():getSkinTime(itemDef.ShowId)
  local curUseSkinId = AccountManager:getRoleSkinModel()
  if skinTime == 0 then
    self.view.widgets.ctrl_dress:setSelectedIndex(0)
  elseif curUseSkinId == itemDef.ShowId then
    self.view.widgets.ctrl_dress:setSelectedIndex(2)
  else
    self.view.widgets.ctrl_dress:setSelectedIndex(1)
  end
end

local start_pos = {x = 0, y = 0}
local yawAngle = 0

function main_birthday_shopCtrl:avatarLoaderTouchBegin(obj, context)
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  yawAngle = modelView:getCameraYaw()
  start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function main_birthday_shopCtrl:avatarLoaderTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  local deltaX = cur_pos.x - start_pos.x
  local angleX = yawAngle + deltaX
  modelView:setRotateAngle(-angleX)
end

function main_birthday_shopCtrl:setConfigView()
  local configMarket = GetInst("ActivityAnniversaryManager").storeDate
  local _, _, _, m, d = string.find(configMarket.startTime, "(%d+)-(%d+)-(%d+)")
  local _, _, _, m1, d1 = string.find(configMarket.endTime, "(%d+)-(%d+)-(%d+)")
  self.view.widgets.label_time:setText(string.format(GetS(102026), m, d, m1, d1))
  self.view.widgets.content_dress:setText(GetS(102640))
  local itemConfig = GetInst("ActivityAnniversaryManager").configDressList[1]
  local itemId = itemConfig.items[1].id
  self.view.widgets.name_dress:setText(ItemDefCsv:get(itemId).Name)
  self.view.widgets.label_price_dress:setText(tostring(itemConfig.price))
  self.view.widgets.label_tap_dress1:setText(GetS(102071))
  self.view.widgets.label_tap_fragment1:setText(GetS(102072))
  self.view.widgets.label_tap_item1:setText(GetS(102073))
  self.view.widgets.label_tap_dress2:setText(GetS(102071))
  self.view.widgets.label_tap_fragment2:setText(GetS(102072))
  self.view.widgets.label_tap_item2:setText(GetS(102073))
end

function main_birthday_shopCtrl:tryBuy(itemConfig)
  if self.serverMsg and self.serverMsg.t_remain then
    for key, value in pairs(self.serverMsg.t_remain) do
      if value.id == itemConfig.shopId then
        if itemConfig.price > (self.serverMsg.exchange_num or 0) then
          ShowGameTips(GetS(102645))
          break
        end
        if 0 < value.num then
          GetInst("ActivityAnniversaryManager"):reqMission(4, 5, {
            itemId = itemConfig.shopId,
            itemNum = 1
          }, self:handler(self, self.taskDataCalBack))
          value.num = value.num - 1
        else
          ShowGameTips(GetS(102070))
        end
      end
    end
  end
end

function main_birthday_shopCtrl:setListItemView(nodeItem, itemConfig)
  local itemId = itemConfig.items[1].id
  local num = itemConfig.items[1].num
  local btn_buy = nodeItem:getChild("btn_buy")
  local label_name = nodeItem:getChild("label_name")
  local icon_loader = nodeItem:getChild("icon_loader")
  local label_count = nodeItem:getChild("label_count")
  local label_left = nodeItem:getChild("label_left")
  local label_price = nodeItem:getChildByPath("btn_buy.title")
  local label_price_icon = nodeItem:getChildByPath("btn_buy.n5")
  local ctrlC1 = nodeItem:getController("c1")
  if not ItemDefCsv:get(itemId) then
    return
  end
  local fname = ItemDefCsv:get(itemId).Name
  local strlen, bdef = getStringLength(fname, 18)
  if bdef then
    fname = string.sub(fname, 1, strlen) .. "..."
  end
  label_name:setText(fname)
  icon_loader:setTexture(MiniuiGetItemIconTexture(itemId))
  label_count:setText(tostring(num))
  label_price:setText(tostring(itemConfig.price))
  local itemDef = DefMgr:getItemDef(GetInst("ActivityAnniversaryManager"):GetSpecialItemId())
  local url = "items/" .. itemDef.Icon .. ".png"
  label_price_icon:setURL(url)
  if self.serverMsg and self.serverMsg.t_remain then
    for key, value in pairs(self.serverMsg.t_remain) do
      if value.id == itemConfig.shopId then
        label_left:setText(GetS(102069) .. tostring(value.num))
        if value.num > 0 then
          ctrlC1:setSelectedIndex(0)
        else
          ctrlC1:setSelectedIndex(1)
        end
      end
    end
  end
end

function main_birthday_shopCtrl:SortList(list)
  table.sort(list, function(a, b)
    local leftA = 0
    local leftB = 0
    for key, value in pairs(self.serverMsg.t_remain) do
      if value.id == a.shopId then
        leftA = value.num
      elseif value.id == b.shopId then
        leftB = value.num
      end
    end
    if 0 < leftA and leftB <= 0 then
      return true
    elseif 0 < leftA and 0 < leftB then
      return a.shopId < b.shopId
    elseif leftA <= 0 and leftB <= 0 then
      return a.shopId < b.shopId
    end
    return false
  end)
end

function main_birthday_shopCtrl:setServerMsgView()
  if not self.serverMsg then
    return
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_birthday_shop")
  if not ctrl then
    return
  end
  GetInst("ActivityAnniversaryManager"):SetAwardNum(self.serverMsg.exchange_num)
  self.view.widgets.label_redBag:setText(tostring(self.serverMsg.exchange_num or 0))
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_hall")
  if ctrl then
    ctrl:UpdateExchangeNum()
  end
  self:SortList(GetInst("ActivityAnniversaryManager").configFragmentList)
  local nodeItem
  local len = #GetInst("ActivityAnniversaryManager").configFragmentList
  self.view.widgets.list_fragment:setNumItems(len)
  for i = 1, len do
    nodeItem = self.view.widgets.list_fragment:getChildAt(i - 1)
    self:setListItemView(nodeItem, GetInst("ActivityAnniversaryManager").configFragmentList[i])
  end
  self:SortList(GetInst("ActivityAnniversaryManager").configItemList)
  len = #GetInst("ActivityAnniversaryManager").configItemList
  self.view.widgets.list_item:setNumItems(len)
  for i = 1, len do
    nodeItem = self.view.widgets.list_item:getChildAt(i - 1)
    self:setListItemView(nodeItem, GetInst("ActivityAnniversaryManager").configItemList[i])
  end
end

function main_birthday_shopCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_birthday_shopAutoGen", true)
end

function main_birthday_shopCtrl:List_fragmentItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local buyBtn = item:getChild("btn_buy")
  self:RemoveListener(buyBtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(buyBtn, UIEventType_Click, function(obj, context)
    if self.List_fragment_buy_Click then
      self:List_fragment_buy_Click(obj, context, idx)
    end
  end)
  buyBtn:setCustomData({
    eventKey = tonumber(key)
  })
  local icon_loader = item:getChild("icon_loader")
  self:RemoveListener(icon_loader)
  key = GetInst("MiniUIEventDispatcher"):addEventListener(icon_loader, UIEventType_Click, function(obj, context)
    self:ShowTips_fragment_OnClick(obj, context, idx)
  end)
  icon_loader:setCustomData({
    eventKey = tonumber(key)
  })
end

function main_birthday_shopCtrl:ShowTips_fragment_OnClick(obj, context, idx)
  local itemConfig = GetInst("ActivityAnniversaryManager").configFragmentList[idx + 1]
  local itemId = itemConfig.items[1].id
  if itemId then
    SetMTipsInfo(-1, "", false, itemId)
  end
end

function main_birthday_shopCtrl:List_fragment_buy_Click(obj, context, idx)
  local itemConfig = GetInst("ActivityAnniversaryManager").configFragmentList[idx + 1]
  self:tryBuy(itemConfig)
end

function main_birthday_shopCtrl:List_item_buy_Click(obj, context, idx)
  local itemConfig = GetInst("ActivityAnniversaryManager").configItemList[idx + 1]
  self:tryBuy(itemConfig)
end

function main_birthday_shopCtrl:List_itemItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local buyBtn = item:getChild("btn_buy")
  self:RemoveListener(buyBtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(buyBtn, UIEventType_Click, function(obj, context)
    if self.List_item_buy_Click then
      self:List_item_buy_Click(obj, context, idx)
    end
  end)
  buyBtn:setCustomData({
    eventKey = tonumber(key)
  })
  local icon_loader = item:getChild("icon_loader")
  self:RemoveListener(icon_loader)
  key = GetInst("MiniUIEventDispatcher"):addEventListener(icon_loader, UIEventType_Click, function(obj, context)
    self:ShowTips_item_OnClick(obj, context, idx)
  end)
  icon_loader:setCustomData({
    eventKey = tonumber(key)
  })
end

function main_birthday_shopCtrl:ShowTips_item_OnClick(obj, context, idx)
  local itemConfig = GetInst("ActivityAnniversaryManager").configItemList[idx + 1]
  local itemId = itemConfig.items[1].id
  if itemId then
    SetMTipsInfo(-1, "", false, itemId)
  end
end

function main_birthday_shopCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function main_birthday_shopCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function main_birthday_shopCtrl:taskDataCalBack(retstr)
  local ret = safe_string2table(retstr)
  if ret and ret.ret and ret.ret == 0 then
    if not self.serverMsg then
      self.serverMsg = ret.msg
    else
      self.serverMsg.exchange_num = ret.msg.num or ret.msg.exchange_num
      self.serverMsg.t_goods = ret.msg.t_goods
      if ret.msg.t_remain then
        self.serverMsg.t_remain = ret.msg.t_remain
      end
    end
    self:setServerMsgView()
    local itemConfig = GetInst("ActivityAnniversaryManager").configDressList[1]
    local itemId = itemConfig.items[1].id
    if ret.msg.t_goods then
      for i = 1, #ret.msg.t_goods do
        if itemId == ret.msg.t_goods[i].id then
          self:BuyNormalSkinCallback()
        else
          local id = ret.msg.t_goods[i].id
          local num = ret.msg.t_goods[i].num
          GetInst("ActivityAnniversaryManager"):OpenAnniversaryReward(id, num)
        end
      end
    end
  elseif ret and ret.msg then
    ShowGameTips(ret.msg)
  end
end

function main_birthday_shopCtrl:BuyNormalSkinCallback(param)
  local itemConfig = GetInst("ActivityAnniversaryManager").configDressList[1]
  local itemId = itemConfig.items[1].id
  local itemDef = DefMgr:getItemDef(itemId)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(itemDef.ShowId)
  if skinDef then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_birthday_shop")
    if ctrl then
      ctrl.view.widgets.ctrl_dress:setSelectedIndex(1)
    end
    GetInst("UIManager"):Open("ShopGain", {
      gainType = 3,
      id = skinDef.ID,
      days = -1,
      num = 1
    })
  end
end

function main_birthday_shopCtrl:UseNormalSkin(param)
  local isUsed = param.isUsed
  local skinDef = param.skinDef
  
  local function resetHeadIcon()
    local headPath = getkv("head_pic_cache")
    if headPath and 0 < #headPath and gFunc_isStdioFileExist(headPath) then
      SetMiniLobbyRoleInfoIcon(headPath)
      HeadCtrl:UseNewHead(1, headPath)
    else
      local index = GetHeadIconIndex()
      SetMiniLobbyRoleInfoIcon("ui/roleicons/" .. index .. ".png")
      ns_playercenter.headIndexFile = "ui/roleicons/" .. index .. ".png"
      t_exhibition.playerinfo.headIndexFile = "ui/roleicons/" .. index .. ".png"
      HeadCtrl:UseNewHead(1, "ui/roleicons/" .. index .. ".png")
    end
  end
  
  local function use(skinDef, skinId)
    if ClientCurGame and ClientCurGame:isInGame() then
      local model = AccountManager:getRoleModel()
      local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinId)
      local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
      if player then
        CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
      end
      UpdataActionShow()
    end
    if skinId == 0 then
      ShowGameTips(GetS(614))
    else
      ShowGameTipsWithoutFilter(GetS(615, skinDef.Name))
    end
    resetHeadIcon()
  end
  
  if isUsed then
    if AccountManager:useRoleSkinModel(0) then
      use(skinDef, 0)
    end
  elseif AccountManager:useRoleSkinModel(skinDef.ID) then
    use(skinDef, skinDef.ID)
  else
    ShowGameTips(GetS(self.define.useSkinFailed))
  end
end
