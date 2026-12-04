local NpcTradeStoreCtrl = Class("NpcTradeStoreCtrl", ClassList.UIBaseCtrl)

function NpcTradeStoreCtrl:Create(param)
  return ClassList.NpcTradeStoreCtrl.new(param)
end

function NpcTradeStoreCtrl:Init(param)
  self.super:Init(param)
  self.curSelectItem = 1
  self.npcMessageMap = {
    [1] = 86064,
    [2] = 86065,
    [3] = 86066,
    [4] = 86067,
    [5] = 86068
  }
end

function NpcTradeStoreCtrl:Start()
  self.super:Start()
  self.inputParam = {}
end

function NpcTradeStoreCtrl:RefreshGoodsData(data)
  self.model:setNpcTradeData(data)
  self.inputParam.goodsData = data
  self.view.widgets.shopList:refreshVirtualList()
end

function NpcTradeStoreCtrl:Refresh()
  self.super:Refresh()
  self.view:initView()
  local terrainID = 1
  self.inputParam = self.model:GetIncomingParam()
  if self.inputParam then
    terrainID = self.inputParam.terrainID
    if self.inputParam.actorItemID then
      self.view.widgets.headIconLoader:setIcon("ui/roleicons/" .. tostring(self.inputParam.actorItemID) .. ".png")
    else
      self.view.widgets.headIconLoader:setIcon("ui/roleicons/3022.png")
    end
    if self.inputParam.goodsData then
      self.model:setNpcTradeData(self.inputParam.goodsData)
    end
    self.objID = self.inputParam.objID
  end
  self.view.widgets.msgMsgLabel:setText(GetS(self.npcMessageMap[G_TerrainID2GroupId(terrainID)]))
  local total = self.model:GetGoodsNum()
  self.view.widgets.shopList:setVirtual()
  self.view.widgets.shopList:setNumItems(total)
end

function NpcTradeStoreCtrl:Reset()
  self.super:Reset()
end

function NpcTradeStoreCtrl:FGUIHandleEvent(eventName)
end

function NpcTradeStoreCtrl:HeadBtn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("NpcTradeStoreAutoGen")
end

function NpcTradeStoreCtrl:BuyBtnClick(obj, context)
  if CurWorld == nil or ClientBackpack == nil or CurMainPlayer == nil then
    return
  end
  if not self:NpcTradeIsGodModeShortcutHasSpace() then
    if CurWorld:isCreativeMode() then
      ShowGameTips(GetS(8045), 3)
    elseif CurWorld:isGameMakerMode() then
      ShowGameTips(GetS(6995), 3)
    end
    return
  end
  local def = self.model:GetGoodsInfoByIndex(self.curSelectItem)
  if not def then
    return
  end
  if def.leftcount <= 0 then
    return
  end
  local itemdef = DefMgr:getItemDef(def.itemId)
  if not itemdef then
    return
  end
  local ownNum = self.model:GetCurExpValue()
  if def.payItemId ~= 14001 then
    ownNum = GetItemNum2Id(def.payItemId)
  end
  local tradeItem = {
    objID = self.objID,
    index = self.curSelectItem,
    itemID = def.itemId,
    payItemID = def.payItemId,
    num = def.num,
    price = def.price,
    userData = dataStr
  }
  if def.itemId == NPC_TRADE_DEFINE.TERRAINID then
    tradeItem.userData = JSON:encode({
      x = self.inputParam.x,
      z = self.inputParam.z,
      t = self.inputParam.terrainID
    })
  end
  if 0 <= ownNum and 0 <= def.price and ownNum >= def.price then
    self:Trade(tradeItem)
  elseif def.payItemId == NPC_TRADE_DEFINE.STARID then
    local lackNum = math.ceil((def.price - ownNum) / MiniCoin_Star_Ratio)
    local text = GetS(466, def.price - ownNum, lackNum)
    local needMini = math.ceil(lackNum / MiniCoin_Star_Ratio)
    local hasMini = AccountManager:getAccountData():getMiniCoin()
    
    local function callBack(btnName, userData)
      if btnName == "right" then
        if needMini <= hasMini then
          local function convertcallback(success)
            if not success then
              return
            end
            self:Trade(tradeItem)
          end
          
          AccountManager:getAccountData():coinConvertStar(lackNum, convertcallback)
        else
          local cost, buyNum = GetPayRealCost(needMini - hasMini)
          local text = GetS(453, cost, buyNum)
          StoreMsgBox(6, text, GetS(456), -1, lackNum, needMini, nil, NotEnoughMiniCoinCharge, cost)
        end
      end
    end
    
    StoreMsgBox(5, text, GetS(469), -2, lackNum, def.price, nil, callBack)
  else
    ShowGameTips(GetS(544), 3)
  end
end

function NpcTradeStoreCtrl:Trade(tradeItem)
  if CurWorld:isRemoteMode() then
    SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.Survive.NPC_TRADE_BUY, tradeItem)
  else
    local ret = GetInst("NpcTradeStoreMgr"):GoodsTrade(tradeItem)
    self:BuyResulthandle(ret, tradeItem, GetInst("NpcTradeStoreMgr"):GetNpcTradeData())
    return true
  end
end

function NpcTradeStoreCtrl:BuyResulthandle(code, param, goodsData)
  if goodsData then
    self.model:setNpcTradeData(goodsData)
    self.view.widgets.shopList:refreshVirtualList()
  end
  if code ~= 0 then
    ShowGameTips(GetS(9286), 1)
    return
  end
  local itemdef = DefMgr:getItemDef(param.itemID)
  if not itemdef then
    return
  end
  local text = ""
  text = GetS(3595, itemdef.Name, param.num)
  if param.payItemID == NPC_TRADE_DEFINE.STARID then
    text = GetS(3595, itemdef.Name, param.num)
  else
    local starDef = DefMgr:getItemDef(param.itemID)
    if not starDef then
      return
    end
    text = GetS(3596, starDef.Name, param.num)
  end
  ShowGameTips(text, 1)
end

function NpcTradeStoreCtrl:ShopListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local viewindex = tablist:getChildIndex(item)
  local index = tablist:childIndexToItemIndex(viewindex)
  self.curSelectItem = index + 1
  self.view:ShowItemSelectState(tablist, self.curSelectItem)
  local def = self.model:GetGoodsInfoByIndex(self.curSelectItem)
  if not def then
    return
  end
  if def.leftcount <= 0 then
    self.view:SetBuyBtnGrayed(true)
  else
    self.view:SetBuyBtnGrayed(false)
  end
end

function NpcTradeStoreCtrl:ShopListItemRenderer(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local itemicon = item:getChild("m1_itemIcon")
  local payLoader = item:getChild("m1_payItemIcon")
  local itemName = item:getChild("m1_decs")
  local priceLabel = item:getChild("m1_priceLabel")
  local iconLoader = itemicon:getChild("m1_iconLoader")
  local numLabel = itemicon:getChild("m1_numLabel")
  local titleLabel = itemicon:getChild("m1_title")
  titleLabel:setText(GetS(21720))
  if idx == self.curSelectItem then
    item:getController("m1_status"):setSelectedIndex(1)
  else
    item:getController("m1_status"):setSelectedIndex(0)
  end
  local def = self.model:GetGoodsInfoByIndex(idx)
  if def then
    self.view:SetIconObjIcon(iconLoader, def.itemId)
    self.view:SetIconObjIcon(payLoader, def.payItemId)
    local payId = def.payItemId
    local itemdef = DefMgr:getItemDef(def.itemId)
    if itemdef then
      itemName:setText(itemdef.Name)
    end
    local ownNum = self.model:GetCurExpValue()
    if def.payItemId ~= 14001 then
      ownNum = GetItemNum2Id(def.payItemId)
    end
    local numString = tostring(ownNum)
    if 999 < ownNum then
      numString = "999+"
    end
    local strLabel = "[color=#0AAA1A]" .. numString .. "[/color]/" .. tostring(def.price)
    if ownNum < def.price then
      strLabel = "[color=#EF2D2D]" .. numString .. "[/color]/" .. tostring(def.price)
    end
    numLabel:setText(tostring(def.num))
    priceLabel:setText(strLabel)
    if 0 >= def.leftcount then
      itemicon:getController("m1_status"):setSelectedIndex(1)
      if idx == self.curSelectItem then
        self.view:SetBuyBtnGrayed(true)
      end
    else
      itemicon:getController("m1_status"):setSelectedIndex(0)
    end
  end
end

function NpcTradeStoreCtrl:NpcTradeIsGodModeShortcutHasSpace()
  if CurWorld == nil or ClientBackpack == nil then
    return false
  end
  if CurWorld and CurWorld:isGodMode() then
    if ClientBackpack then
      local emptyNum = ClientBackpack:getShorCutEmptyGridNum()
      if 0 < emptyNum then
        return true
      end
    end
    return false
  end
  return true
end
