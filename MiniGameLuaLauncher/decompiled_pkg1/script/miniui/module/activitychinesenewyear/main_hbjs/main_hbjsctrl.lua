local main_hbjsCtrl = Class("main_hbjsCtrl", ClassList.UIBaseCtrl)
local isSendedReport = false
local isByMonster = false

function main_hbjsCtrl:Create(param)
  return ClassList.main_hbjsCtrl.new(param)
end

local serverMsg

function main_hbjsCtrl:setServerMsg(msg)
  serverMsg = msg
end

function main_hbjsCtrl:getServerMsg()
  return serverMsg
end

function main_hbjsCtrl:Init(param)
  self.super:Init(param)
end

function main_hbjsCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_hbjsCtrl:Refresh()
  self.super:Refresh()
  self:setConfigView()
  self:showAvatarView()
  if not serverMsg then
    self:getServerData()
  else
    self:setServerMsgView()
  end
end

function main_hbjsCtrl:Reset()
  isSendedReport = false
  serverMsg = nil
  if self.bodyData then
    self.view.widgets.avatarLoader:getOrInitModelView():detachActorBody(self.bodyData, 0)
    self.view.widgets.avatarLoader:getOrInitModelView():setActorPosition(0, -150, 390)
    self.bodyData = nil
  end
  self.super:Reset()
end

function main_hbjsCtrl:FGUIHandleEvent(eventName)
end

function main_hbjsCtrl:Btn_buy_dressClick(obj, context)
  local itemConfig = GetInst("chinesenewyearMgr").configDressList[1]
  self:tryBuy(itemConfig)
end

function main_hbjsCtrl:Btn_cancle_dressClick(obj, context)
end

function main_hbjsCtrl:Btn_use_dressClick(obj, context)
end

function main_hbjsCtrl:Btn_dressClick(obj, context)
  standReportEvent("9806", "GIFT_BAZAAR", "MarketPageNav", "click", {standby1 = 1})
  self.view.widgets.ctrl_tap:setSelectedIndex(0)
end

function main_hbjsCtrl:Btn_fragmentClick(obj, context)
  standReportEvent("9806", "GIFT_BAZAAR", "MarketPageNav", "click", {standby1 = 2})
  self.view.widgets.ctrl_tap:setSelectedIndex(1)
end

function main_hbjsCtrl:Btn_itemClick(obj, context)
  standReportEvent("9806", "GIFT_BAZAAR", "MarketPageNav", "click", {standby1 = 3})
  self.view.widgets.ctrl_tap:setSelectedIndex(2)
end

function main_hbjsCtrl:getServerData()
  GetInst("chinesenewyearMgr"):reqMission(5, 5, nil, self:handler(self, self.taskDataCalBack))
end

function main_hbjsCtrl:showAvatarView()
  local itemConfig = GetInst("chinesenewyearMgr").configDressList[1]
  local monsterId = GetInst("chinesenewyearMgr").configMonsterId
  self.bodyData = UIActorBodyManager:getHorseBody(monsterId, false)
  if not self.view.widgets.avatarLoader.getOrInitModelView then
    return
  end
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  if modelView then
    modelView:setActorPosition(0, -150, 390)
    modelView:attachActorBody(self.bodyData, 0, false)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchBegin, function(obj, context)
    self:avatarLoaderTouchBegin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.avatarLoader, UIEventType_TouchMove, function(obj, context)
    self:avatarLoaderTouchMove(obj, context)
  end)
  local itemId = itemConfig.items[1].id
  local itemCount = itemConfig.items[1].num
  local isHaveItem = itemCount <= AccountManager:getAccountData():getAccountItemNum(itemId)
  local isHaveMonster = AccountManager:getAccountData():getHorseLevel(monsterId - 1) > -1
  if isHaveMonster == true or isHaveItem == true then
    self.view.widgets.ctrl_dress:setSelectedIndex(2)
  else
    self.view.widgets.ctrl_dress:setSelectedIndex(0)
  end
end

local start_pos = {x = 0, y = 0}
local yawAngle = 0

function main_hbjsCtrl:avatarLoaderTouchBegin(obj, context)
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  yawAngle = modelView:getCameraYaw()
  start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function main_hbjsCtrl:avatarLoaderTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  local deltaX = cur_pos.x - start_pos.x
  local angleX = yawAngle + deltaX
  modelView:setRotateAngle(-angleX)
end

function main_hbjsCtrl:setConfigView()
  local configMarket = GetInst("chinesenewyearMgr").configMarket
  local _, _, _, m, d = string.find(configMarket.startTime, "(%d+)-(%d+)-(%d+)")
  local _, _, _, m1, d1 = string.find(configMarket.endTime, "(%d+)-(%d+)-(%d+)")
  local lang = get_game_lang()
  if lang == GameEnum.eLang.eMSA or lang == GameEnum.eLang.eGER or lang == GameEnum.eLang.eITA or lang == GameEnum.eLang.eRUS or lang == GameEnum.eLang.eVIE or lang == GameEnum.eLang.eARA then
    self.view.widgets.label_time:setText(string.format(GetS(50506), d, m, d1, m1))
  else
    self.view.widgets.label_time:setText(string.format(GetS(50506), m, d, m1, d1))
  end
  self.view.widgets.content_dress:setText(GetS(50550))
  local itemConfig = GetInst("chinesenewyearMgr").configDressList[1]
  local monsterId = GetInst("chinesenewyearMgr").configMonsterId
  local monsterData = MonsterCsv:get(monsterId)
  self.view.widgets.name_dress:setText(monsterData.Name)
  self.view.widgets.label_price_dress:setText(tostring(itemConfig.price))
  self.view.widgets.label_tap_dress1:setText(GetS(215))
  self.view.widgets.label_tap_dress2:setText(GetS(215))
  self.view.widgets.label_tap_item1:setText(GetS(7307))
  self.view.widgets.label_tap_item2:setText(GetS(7307))
  self.view.widgets.label_tap_fragment1:setText(GetS(3128))
  self.view.widgets.label_tap_fragment2:setText(GetS(3128))
end

function main_hbjsCtrl:tryBuy(itemConfig)
  local serverMsg = self:getServerMsg()
  if serverMsg and serverMsg.t_remain then
    for key, value in pairs(serverMsg.t_remain) do
      if value.id == itemConfig.shopId then
        standReportEvent("9806", "GIFT_BAZAAR", "ItemExchange", "click", {
          standby1 = self.view.widgets.ctrl_tap:getSelectedIndex() + 1,
          standby2 = itemConfig.items[1].id
        })
        if itemConfig.price > serverMsg.exchange_num then
          ShowGameTips(GetS(50542))
          break
        end
        if value.num > 0 then
          GetInst("chinesenewyearMgr"):reqMission(4, 5, {
            itemId = itemConfig.shopId,
            itemNum = 1
          }, self:handler(self, self.taskDataCalBack))
          value.num = value.num - 1
          if itemConfig.items[1].id == GetInst("chinesenewyearMgr").configDressList[1].items[1].id then
            isByMonster = true
          end
        else
          ShowGameTips(GetS(50542))
        end
      end
    end
  end
end

function main_hbjsCtrl:setListItemView(nodeItem, itemConfig)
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
  local serverMsg = self:getServerMsg()
  if serverMsg and serverMsg.t_remain then
    for key, value in pairs(serverMsg.t_remain) do
      if value.id == itemConfig.shopId then
        label_left:setText(GetS(70670) .. " " .. tostring(value.num))
        if value.num > 0 then
          ctrlC1:setSelectedIndex(0)
        else
          ctrlC1:setSelectedIndex(1)
        end
      end
    end
  end
end

function main_hbjsCtrl:SortList(list)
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

function main_hbjsCtrl:setServerMsgView()
  local serverMsg = self:getServerMsg()
  if not serverMsg then
    return
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_hbjs")
  if not ctrl then
    return
  end
  self.view.widgets.label_redBag:setText(tostring(serverMsg.exchange_num))
  local ctrl = GetInst("MiniUIManager"):GetCtrl("main_map")
  if ctrl then
    ctrl:updateExchangeNum(serverMsg.exchange_num)
  end
  self:SortList(GetInst("chinesenewyearMgr").configFragmentList)
  local nodeItem
  local len = #GetInst("chinesenewyearMgr").configFragmentList
  self.view.widgets.list_fragment:setNumItems(len)
  for i = 1, len do
    nodeItem = self.view.widgets.list_fragment:getChildAt(i - 1)
    self:setListItemView(nodeItem, GetInst("chinesenewyearMgr").configFragmentList[i])
  end
  self:SortList(GetInst("chinesenewyearMgr").configItemList)
  len = #GetInst("chinesenewyearMgr").configItemList
  self.view.widgets.list_item:setNumItems(len)
  for i = 1, len do
    nodeItem = self.view.widgets.list_item:getChildAt(i - 1)
    self:setListItemView(nodeItem, GetInst("chinesenewyearMgr").configItemList[i])
  end
  local itemConfig = GetInst("chinesenewyearMgr").configDressList[1]
  local monsterId = GetInst("chinesenewyearMgr").configMonsterId
  if itemConfig ~= nil and monsterId ~= nil then
    local itemId = itemConfig.items[1].id
    local itemCount = itemConfig.items[1].num
    local isHaveItem = itemCount <= AccountManager:getAccountData():getAccountItemNum(itemId)
    local isHaveMonster = AccountManager:getAccountData():getHorseLevel(monsterId - 1) > -1
    if isHaveMonster == true or isHaveItem == true then
      self.view.widgets.ctrl_dress:setSelectedIndex(2)
    elseif isByMonster == true then
      print("binksTryReq  in not get")
      self.view.widgets.ctrl_dress:setSelectedIndex(0)
      local cdTime = 1
      local repeatCount = 1
      self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
        print("binksTryReq  in schedulerKey")
        GetInst("chinesenewyearMgr"):reqMission(5, 5, nil, self:handler(self, self.taskDataCalBack))
      end, cdTime, repeatCount, nil, false)
    end
  end
end

function main_hbjsCtrl:Btn_closeClick(obj, context)
  standReportEvent("9806", "GIFT_BAZAAR", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("main_hbjsAutoGen")
end

function main_hbjsCtrl:List_fragmentItemRenderer(comp, idx, obj)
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

function main_hbjsCtrl:ShowTips_fragment_OnClick(obj, context, idx)
  local itemConfig = GetInst("chinesenewyearMgr").configFragmentList[idx + 1]
  local itemId = itemConfig.items[1].id
  if itemId then
    SetMTipsInfo(-1, "", false, itemId)
  end
end

function main_hbjsCtrl:List_fragment_buy_Click(obj, context, idx)
  local itemConfig = GetInst("chinesenewyearMgr").configFragmentList[idx + 1]
  self:tryBuy(itemConfig)
end

function main_hbjsCtrl:List_item_buy_Click(obj, context, idx)
  local itemConfig = GetInst("chinesenewyearMgr").configItemList[idx + 1]
  self:tryBuy(itemConfig)
end

function main_hbjsCtrl:List_itemItemRenderer(comp, idx, obj)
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

function main_hbjsCtrl:ShowTips_item_OnClick(obj, context, idx)
  local itemConfig = GetInst("chinesenewyearMgr").configItemList[idx + 1]
  local itemId = itemConfig.items[1].id
  if itemId then
    SetMTipsInfo(-1, "", false, itemId)
  end
end

function main_hbjsCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function main_hbjsCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function main_hbjsCtrl:taskDataCalBack(retstr)
  if not GetInst("MiniUIManager"):GetCtrl("main_hbjs") then
    return
  end
  local ret = safe_string2table(retstr)
  local serverMsg = self:getServerMsg()
  if ret and ret.ret and ret.ret == 0 then
    if not serverMsg then
      serverMsg = ret.msg
    else
      serverMsg.exchange_num = ret.msg.num or ret.msg.exchange_num
      serverMsg.t_goods = ret.msg.t_goods
      if ret.msg.t_remain then
        serverMsg.t_remain = ret.msg.t_remain
      end
    end
    if isSendedReport == false then
      standReportEvent("9806", "GIFT_BAZAAR", "", "view", {
        stanby1 = serverMsg.exchange_num
      })
      isSendedReport = true
    end
    self:setServerMsg(serverMsg)
    self:setServerMsgView()
    local itemConfig = GetInst("chinesenewyearMgr").configDressList[1]
    local itemId = itemConfig.items[1].id
    if ret.msg.t_goods then
      for i = 1, #ret.msg.t_goods do
        if itemId == ret.msg.t_goods[i].id then
          self:BuyNormalSkinCallback()
        else
          ChineseNewYearRewardUI(ret.msg.t_goods[i].id, ret.msg.t_goods[i].num)
        end
      end
    end
  elseif not ret or ret.msg then
  end
end

function main_hbjsCtrl:BuyNormalSkinCallback(param)
  local itemConfig = GetInst("chinesenewyearMgr").configDressList[1]
  local itemId = itemConfig.items[1].id
  local itemDef = DefMgr:getItemDef(itemId)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(itemDef.ShowId)
  if skinDef then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_hbjs")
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

function main_hbjsCtrl:UseNormalSkin(param)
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

function main_hbjsCtrl:onShow()
  GetInst("timeReqMgr"):on("main_hbjsCtrl", bind(function()
  end, self), nil, 5)
  isByMonster = false
end

function main_hbjsCtrl:onHide()
  GetInst("timeReqMgr"):off()
  isByMonster = false
end

function main_hbjsCtrl:Btn_helpClick(obj, context)
  GetInst("chinesenewyearMgr"):openHelpUI(GetS(50549))
end
