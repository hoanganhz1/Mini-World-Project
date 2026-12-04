local activity_douluo_shopCtrl = Class("activity_douluo_shopCtrl", ClassList.UIBaseCtrl)

function activity_douluo_shopCtrl:Create(param)
  return ClassList.activity_douluo_shopCtrl.new(param)
end

local serverMsg

function activity_douluo_shopCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_shopCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_shopCtrl:Refresh()
  self.super:Refresh()
  self:setConfigView()
  self:showAvatarView()
  if not serverMsg then
    self:getServerData()
  else
    self:setServerMsgView()
  end
  standReportEvent("9814", "MINI_DOULUO_EXCHANGE_SHOP", "-", "view")
end

function activity_douluo_shopCtrl:Reset()
  serverMsg = nil
  if self.bodyData then
    self.view.widgets.avatarLoader:getOrInitModelView():detachActorBody(self.bodyData, 0)
    self.bodyData = nil
  end
  self.super:Reset()
end

function activity_douluo_shopCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_shopCtrl:Btn_buy_dressClick(obj, context)
  local itemConfig = GetInst("ActivityDouluoManager").configDressList[1]
  self:tryBuy(itemConfig)
end

function activity_douluo_shopCtrl:Btn_cancle_dressClick(obj, context)
  threadpool:work(function()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_shop")
    if ctrl then
      ctrl.view.widgets.ctrl_dress:setSelectedIndex(1)
      local itemConfig = GetInst("ActivityDouluoManager").configDressList[1]
      local itemId = itemConfig.items[1].id
      local itemDef = DefMgr:getItemDef(itemId)
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(itemDef.ShowId)
      ctrl:UseNormalSkin({isUsed = true, skinDef = skinDef})
      local mainCtrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_main")
      if mainCtrl and mainCtrl.view then
        mainCtrl.view:ShowBodyView()
      end
    end
  end)
end

function activity_douluo_shopCtrl:Btn_use_dressClick(obj, context)
  threadpool:work(function()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_shop")
    if ctrl then
      ctrl.view.widgets.ctrl_dress:setSelectedIndex(2)
      local itemConfig = GetInst("ActivityDouluoManager").configDressList[1]
      local itemId = itemConfig.items[1].id
      local itemDef = DefMgr:getItemDef(itemId)
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(itemDef.ShowId)
      ctrl:UseNormalSkin({isUsed = false, skinDef = skinDef})
      local mainCtrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_main")
      if mainCtrl and mainCtrl.view then
        mainCtrl.view:ShowBodyView()
      end
    end
  end)
end

function activity_douluo_shopCtrl:Btn_dressClick(obj, context)
  self.view.widgets.ctrl_tap:setSelectedIndex(0)
end

function activity_douluo_shopCtrl:Btn_fragmentClick(obj, context)
  self.view.widgets.ctrl_tap:setSelectedIndex(1)
end

function activity_douluo_shopCtrl:Btn_itemClick(obj, context)
  self.view.widgets.ctrl_tap:setSelectedIndex(2)
end

function activity_douluo_shopCtrl:getServerData()
  GetInst("ActivityDouluoManager"):reqMission("share_exchange_status", "douluodalu", nil, self:handler(self, self.taskDataCalBack))
end

function activity_douluo_shopCtrl:showAvatarView()
  local itemConfig = GetInst("ActivityDouluoManager").configDressList[1]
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
  local itemConfig = GetInst("ActivityDouluoManager").configDressList[1]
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

function activity_douluo_shopCtrl:avatarLoaderTouchBegin(obj, context)
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  yawAngle = modelView:getCameraYaw()
  start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function activity_douluo_shopCtrl:avatarLoaderTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  local deltaX = cur_pos.x - start_pos.x
  local angleX = yawAngle + deltaX
  modelView:setRotateAngle(-angleX)
end

function activity_douluo_shopCtrl:setConfigView()
  local configShop = GetInst("ActivityDouluoManager").configShop
  local _, _, _, m, d = string.find(configShop.startTime, "(%d+)-(%d+)-(%d+)")
  local _, _, _, m1, d1 = string.find(configShop.endTime, "(%d+)-(%d+)-(%d+)")
  local time = string.format("%s/%s-%s/%s", m, d, m1, d1)
  local dateReverse = "10,11,13,14,16,18"
  local finder_ = "," .. get_game_lang() .. ","
  local ret = string.find("," .. dateReverse .. ",", finder_)
  if ret then
    time = string.format("%s/%s-%s/%s", d, m, d1, m1)
  end
  self.view.widgets.label_time:setText(string.format("%s%s", GetS(103324), time))
  self.view.widgets.content_dress:setText(GetS(103429))
  local itemConfig = GetInst("ActivityDouluoManager").configDressList[1]
  local itemId = itemConfig.items[1].id
  self.view.widgets.name_dress:setText(ItemDefCsv:get(itemId).Name)
  self.view.widgets.label_price_dress:setText(tostring(itemConfig.price))
  self.view.widgets.label_tap_dress1:setText(GetS(6074))
  self.view.widgets.label_tap_fragment1:setText(GetS(30105))
  self.view.widgets.label_tap_item1:setText(GetS(3128))
  self.view.widgets.label_tap_dress2:setText(GetS(6074))
  self.view.widgets.label_tap_fragment2:setText(GetS(30105))
  self.view.widgets.label_tap_item2:setText(GetS(3128))
end

function activity_douluo_shopCtrl:tryBuy(itemConfig)
  if serverMsg and serverMsg.t_remain then
    for key, value in pairs(serverMsg.t_remain) do
      if value.id == itemConfig.shopId then
        if itemConfig.price > (serverMsg.exchange_num and serverMsg.exchange_num or 0) then
          GetInst("MiniUIManager"):OpenUI("activity_douluo_shop_tip", "miniui/miniworld/activity_douluo_shop", "activity_douluo_shop_tipAutoGen")
          break
        end
        if 0 < value.num then
          GetInst("ActivityDouluoManager"):reqMission("share_mission_exchange", "douluodalu", {
            itemId = itemConfig.shopId,
            itemNum = 1
          }, self:handler(self, self.taskDataCalBack))
          value.num = value.num - 1
        else
          ShowGameTips(GetS(609))
        end
      end
    end
  end
end

function activity_douluo_shopCtrl:setListItemView(nodeItem, itemConfig)
  local itemId = itemConfig.items[1].id
  local num = itemConfig.items[1].num
  local btn_buy = nodeItem:getChild("btn_buy")
  local label_name = nodeItem:getChild("label_name")
  local icon_loader = nodeItem:getChild("icon_loader")
  local label_count = nodeItem:getChild("label_count")
  local label_left = nodeItem:getChild("label_left")
  local label_price = nodeItem:getChildByPath("btn_buy.title")
  local ctrlC1 = nodeItem:getController("c1")
  local fname = ItemDefCsv:get(itemId).Name
  local strlen, bdef = getStringLength(fname, 18)
  if bdef then
    fname = string.sub(fname, 1, strlen) .. "..."
  end
  label_name:setText(fname)
  icon_loader:setTexture(MiniuiGetItemIconTexture(itemId))
  label_count:setText(tostring(num))
  label_price:setText(tostring(itemConfig.price))
  if serverMsg and serverMsg.t_remain then
    for key, value in pairs(serverMsg.t_remain) do
      if value.id == itemConfig.shopId then
        label_left:setText(GetS(70670) .. ":" .. tostring(value.num))
        if value.num > 0 then
          local srcSkinPartDefs = GetInst("ShopDataManager"):GetSkinPartDefs()
          local skinPartDefs
          for k, item in pairs(srcSkinPartDefs) do
            if item.AstringID == itemId then
              skinPartDefs = item
              break
            end
          end
          if skinPartDefs and skinPartDefs.ownedTime ~= 0 then
            if GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(skinPartDefs.ModelID) == 0 then
              ctrlC1:setSelectedIndex(1)
            else
              ctrlC1:setSelectedIndex(0)
            end
          else
            ctrlC1:setSelectedIndex(0)
          end
        else
          ctrlC1:setSelectedIndex(1)
        end
      end
    end
  end
end

function activity_douluo_shopCtrl:SortList(list)
  table.sort(list, function(a, b)
    local leftA = 0
    local leftB = 0
    for key, value in pairs(serverMsg.t_remain) do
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

function activity_douluo_shopCtrl:setServerMsgView()
  if not serverMsg then
    return
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_shop")
  if not ctrl then
    return
  end
  self.view.widgets.label_redBag:setText(tostring(serverMsg.exchange_num and serverMsg.exchange_num or 0))
  local mainCtrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_main")
  if mainCtrl then
    mainCtrl:updateExchangeNum(serverMsg.exchange_num and serverMsg.exchange_num or 0)
  end
  local nodeItem
  local len = #GetInst("ActivityDouluoManager").configFragmentList
  self.view.widgets.list_fragment:setNumItems(len)
  for i = 1, len do
    nodeItem = self.view.widgets.list_fragment:getChildAt(i - 1)
    self:setListItemView(nodeItem, GetInst("ActivityDouluoManager").configFragmentList[i])
  end
  len = #GetInst("ActivityDouluoManager").configItemList
  self.view.widgets.list_item:setNumItems(len)
  for i = 1, len do
    nodeItem = self.view.widgets.list_item:getChildAt(i - 1)
    self:setListItemView(nodeItem, GetInst("ActivityDouluoManager").configItemList[i])
  end
end

function activity_douluo_shopCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_shopAutoGen", true)
end

function activity_douluo_shopCtrl:List_fragmentItemRenderer(comp, idx, obj)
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

function activity_douluo_shopCtrl:ShowTips_fragment_OnClick(obj, context, idx)
  local itemConfig = GetInst("ActivityDouluoManager").configFragmentList[idx + 1]
  local itemId = itemConfig.items[1].id
  if itemId then
    SetMTipsInfo(-1, "", false, itemId)
  end
end

function activity_douluo_shopCtrl:List_fragment_buy_Click(obj, context, idx)
  local itemConfig = GetInst("ActivityDouluoManager").configFragmentList[idx + 1]
  self:tryBuy(itemConfig)
end

function activity_douluo_shopCtrl:List_item_buy_Click(obj, context, idx)
  local itemConfig = GetInst("ActivityDouluoManager").configItemList[idx + 1]
  self:tryBuy(itemConfig)
end

function activity_douluo_shopCtrl:List_itemItemRenderer(comp, idx, obj)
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

function activity_douluo_shopCtrl:ShowTips_item_OnClick(obj, context, idx)
  local itemConfig = GetInst("ActivityDouluoManager").configItemList[idx + 1]
  local itemId = itemConfig.items[1].id
  if itemId then
    SetMTipsInfo(-1, "", false, itemId)
  end
end

function activity_douluo_shopCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function activity_douluo_shopCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function activity_douluo_shopCtrl:taskDataCalBack(ret)
  if ret and ret.ret and ret.ret == 0 then
    if not serverMsg then
      serverMsg = ret.msg
    else
      serverMsg.exchange_num = ret.msg.num or ret.msg.exchange_num or 0
      serverMsg.t_goods = ret.msg.t_goods
      if ret.msg.t_remain then
        serverMsg.t_remain = ret.msg.t_remain
      end
    end
    self:setServerMsgView()
    local itemConfig = GetInst("ActivityDouluoManager").configDressList[1]
    local itemId = itemConfig.items[1].id
    if ret.msg.t_goods then
      for i = 1, #ret.msg.t_goods do
        if itemId == ret.msg.t_goods[i].id then
          self:BuyNormalSkinCallback()
        else
          GetInst("ActivityDouluoManager"):OpenGetUI(ret.msg.t_goods[i].id, ret.msg.t_goods[i].num)
        end
      end
    end
  else
    if not ret or ret.msg then
    end
    if ret and ret.ret == 6000005 then
      ShowGameTips(GetS(30230))
    end
  end
end

function activity_douluo_shopCtrl:BuyNormalSkinCallback(param)
  local itemConfig = GetInst("ActivityDouluoManager").configDressList[1]
  local itemId = itemConfig.items[1].id
  local itemDef = DefMgr:getItemDef(itemId)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(itemDef.ShowId)
  if skinDef then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_shop")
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

function activity_douluo_shopCtrl:UseNormalSkin(param)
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
    GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
    if GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinDef.ID) then
      if skinId == 0 then
        GetInst("ShopService"):UseChangeSkinHeadFrame(1)
      elseif skinDef.HeadFrames then
        GetInst("ShopService"):UseChangeSkinHeadFrame(skinDef.HeadFrames)
      end
    else
      resetHeadIcon()
    end
  end
  
  if isUsed then
    if AccountManager:useRoleSkinModel(0) then
      use(skinDef, 0)
    end
  elseif AccountManager:useRoleSkinModel(skinDef.ID) then
    use(skinDef, skinDef.ID)
  else
    ShowGameTips(GetS(34441))
  end
end
