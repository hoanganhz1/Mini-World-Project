local MiniUISpecialFurnitureMain = Class("MiniUISpecialFurnitureMain", ClassList.MiniUICommonNodeClass)

function MiniUISpecialFurnitureMain:init(param)
end

function MiniUISpecialFurnitureMain:initCtrl()
  self.frametitle = tolua.cast(self.rootNode:getChild("frame"):getChild("title"), "miniui.GComponent")
  self.tp_currency1 = tolua.cast(self.rootNode:getChild("tp_currency1"), "miniui.GComponent")
  self.tp_currency2 = tolua.cast(self.rootNode:getChild("tp_currency2"), "miniui.GComponent")
  self.MiniCoinNum = tolua.cast(self.tp_currency1:getChild("num"), "miniui.GTextField")
  self.ManorCoinNum = tolua.cast(self.tp_currency2:getChild("num"), "miniui.GTextField")
  self.ManorCoinNumIcon = tolua.cast(self.tp_currency2:getChild("icon_currency"), "miniui.GLoader")
  self.headicon = tolua.cast(self.rootNode:getChild("icon_head"):getChild("headicon"), "miniui.GLoader")
  self.text_talkbubble = tolua.cast(self.rootNode:getChild("text_talkbubble"), "miniui.GTextField")
  local toptitle = tolua.cast(self.frametitle:getChild("title"), "miniui.GLabel")
  toptitle:setText(GetS(41907))
  self.MiniCoinNum:setText(AccountManager:getAccountData():getMiniCoin())
  self.ManorCoinNum:setText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  self.tp_currency1:getController("tpCoin"):setSelectedIndex(1)
  self.tp_currency2:getController("tpCoin"):setSelectedIndex(3)
  self.text_talkbubble:setText(GetS(43034))
  local def = MonsterCsv:get(GetOpenDialogueByItemID())
  if def and def.Icon then
    local iconPath = "ui/roleicons/" .. def.Icon .. ".png"
    self.headicon:setIcon(iconPath)
  end
  self.data = {}
  self.data.dataFurniture = {}
  local owneruin = ""
  if not IsMyHomeMap() and EnterHomeLandInfo.roomDesc then
    owneruin = EnterHomeLandInfo.roomDesc.owneruin
    if owneruin == 0 then
      owneruin = EnterHomeLandInfo.uin
    end
  end
  self.specialitem = {}
  for i = 1, 3 do
    self.specialitem[i] = {}
    local itemtext = "item_" .. i - 1
    self.specialitem[i].subitem = tolua.cast(self.rootNode:getChild(itemtext), "miniui.GComponent")
    self.specialitem[i].subitem_loader_icon = tolua.cast(self.specialitem[i].subitem:getChild("loader_icon"), "miniui.GLoader")
    self.specialitem[i].subitem_title_num = tolua.cast(self.specialitem[i].subitem:getChild("title_num"), "miniui.GLabel")
    self.specialitem[i].subitem_title_furniturename = tolua.cast(self.specialitem[i].subitem:getChild("title_furniturename"), "miniui.GLabel")
    self.specialitem[i].subitem_buybtn = tolua.cast(self.specialitem[i].subitem:getChild("btn7"), "miniui.GButton")
    self.specialitem[i].subitem_buybtn_preprice = tolua.cast(self.specialitem[i].subitem_buybtn:getChild("title2"), "miniui.GLabel")
    self.specialitem[i].subitem_buybtn_curprice = tolua.cast(self.specialitem[i].subitem_buybtn:getChild("title_p"), "miniui.GLabel")
    self.specialitem[i].subitem_isSelloutCtrl = self.specialitem[i].subitem:getController("isSellout")
    self.specialitem[i].subitem_tpQualityCtrl = self.specialitem[i].subitem:getController("tpQuality")
    self.specialitem[i].subitem_buybtn:setName(i)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.specialitem[i].subitem_buybtn, UIEventType_Click, function(obj, context)
      local itemIndex = tonumber(self.specialitem[i].subitem_buybtn:getName())
      local itemId = self.data.dataFurniture[itemIndex]
      local num = 1
      
      local function callback(ret, userdata)
        local itemDef = ItemDefCsv:get(itemId)
        if not itemDef then
          return
        end
        ShowGameTips(GetS(41579, num, itemDef.Name))
        self.ManorCoinNum:setText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
        if IsMyHomeMap() then
          GetInst("HomeLandService"):ReqSpecialFurnitureInfo(2, 0, 124, "specialfurniture", owneruin)
          HomelandCallModuleScript("HomelandNpcModule", "buyHomeLandSpecialFurnitureSuccess")
        elseif EnterHomeLandInfo.roomDesc and EnterHomeLandInfo.roomDesc.owneruin == 0 then
          GetInst("HomeLandService"):ReqSpecialFurnitureInfo(2, 0, 124, "specialfurniture", owneruin)
        else
          HomelandCallModuleScript("HomelandNpcModule", "buyHomeLandSpecialFurnitureSuccess")
        end
      end
      
      if GetClientInfo():getNetworkState() == 0 then
        ShowGameTips(GetS(9287))
        return
      end
      local homeTraderDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTraderDef", itemId)
      GetInst("HomeLandService"):ReqSpecialShopBuyItem(2, homeTraderDef.ItemType, itemId, num, callback, owneruin)
      local paramsEx = {}
      paramsEx.standby1 = i
      paramsEx.standby2 = itemId
      standReportEvent("635", "MINI_MY_HOMELAND_CRAFTMAN_GRATIAFURNITURE_STAGE", "FurnitureBuy", "click", paramsEx)
    end)
  end
  GetInst("HomeLandService"):ReqSpecialFurnitureInfo(2, 0, 124, "specialfurniture", owneruin)
  local params = {}
  standReportEvent("635", "MINI_MY_HOMELAND_CRAFTMAN_GRATIAFURNITURE_STAGE_TOP", "-", "view")
  params.standby1 = AccountManager:getAccountData():getMiniCoin()
  standReportEvent("635", "MINI_MY_HOMELAND_CRAFTMAN_GRATIAFURNITURE_STAGE_TOP", "MiniCoin", "view", params)
  params.standby1 = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
  standReportEvent("635", "MINI_MY_HOMELAND_CRAFTMAN_GRATIAFURNITURE_STAGE_TOP", "HomelandCoin", "view", params)
  standReportEvent("635", "MINI_MY_HOMELAND_CRAFTMAN_GRATIAFURNITURE_STAGE_TOP", "Close", "view")
  standReportEvent("635", "MINI_MY_HOMELAND_CRAFTMAN_GRATIAFURNITURE_STAGE", "-", "view")
end

function MiniUISpecialFurnitureMain:onLoad()
  if not self.rootNode then
    return
  end
  self:initCtrl()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.frametitle:getChild("btn"), UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUISpecialFurnitureMain")
    standReportEvent("635", "MINI_MY_HOMELAND_CRAFTMAN_GRATIAFURNITURE_STAGE_TOP", "Close", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.tp_currency1, UIEventType_Click, function(obj, context)
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.recharge)
    local params = {}
    params.standby1 = AccountManager:getAccountData():getMiniCoin()
    standReportEvent("635", "MINI_MY_HOMELAND_CRAFTMAN_GRATIAFURNITURE_STAGE_TOP", "MiniCoin", "click", params)
  end)
end

function MiniUISpecialFurnitureMain:onShow()
  self:setOperateUI(true)
end

function MiniUISpecialFurnitureMain:onHide()
  if not self.rootNode then
    return
  end
  self:setOperateUI(false)
end

function MiniUISpecialFurnitureMain:onRemove()
  self:setOperateUI(false)
end

function MiniUISpecialFurnitureMain:OnNotifySpecialFurnitureInfoComplete(data, userdata)
  if #data ~= 3 then
    return
  end
  local ret = data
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
  local params = {}
  local strDesc = ""
  local selloutcount = 0
  for k = 1, #ret do
    local itemid = ret[k].ItemID
    if 0 < itemid then
      local itemDef = ItemDefCsv:get(itemid)
      local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemid)
      self.data.dataFurniture[k] = itemid
      local tex = MiniuiGetItemIconTexture(itemid)
      self.specialitem[k].subitem_loader_icon:setTexture(tex)
      self.specialitem[k].subitem_title_num:setText(GetS(44003, self:GetBackpackItemTotalNum(itemid)))
      self.specialitem[k].subitem_title_furniturename:setText(itemDef.Name)
      self.specialitem[k].subitem_tpQualityCtrl:setSelectedIndex(homeItemDef.Quality)
      self.specialitem[k].subitem_buybtn_preprice:setText(ret[k].CostNum)
      self.specialitem[k].subitem_buybtn_curprice:setText(ret[k].discount_price)
      if ret[k].discount_price_limit_num == 0 then
        selloutcount = selloutcount + 1
        self.specialitem[k].subitem_isSelloutCtrl:setSelectedIndex(1)
        self.specialitem[k].subitem_buybtn:getController("button"):setSelectedIndex(2)
      else
        self.specialitem[k].subitem_isSelloutCtrl:setSelectedIndex(0)
        self.specialitem[k].subitem_buybtn:getController("button"):setSelectedIndex(0)
      end
      strDesc = strDesc + tostring(itemid) + "_"
    end
  end
  if selloutcount == 3 then
    self.text_talkbubble:setText(GetS(43042))
  else
    self.text_talkbubble:setText(GetS(43034))
  end
  strDesc = string.sub(strDesc, 1, string.len(strDesc) - 1)
  params.standby1 = strDesc
  standReportEvent("635", "MINI_MY_HOMELAND_CRAFTMAN_GRATIAFURNITURE_STAGE", "FurnitureDisplayDetail", "view", params)
end

function MiniUISpecialFurnitureMain:GetBackpackItemTotalNum(itemId)
  local ownNum = 0
  if 0 < itemId then
    ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemId)
  end
  return ownNum
end

function MiniUISpecialFurnitureMain:FreshData()
  local owneruin = ""
  if not IsMyHomeMap() and EnterHomeLandInfo.roomDesc then
    owneruin = EnterHomeLandInfo.roomDesc.owneruin
    if owneruin == 0 then
      owneruin = EnterHomeLandInfo.uin
    end
  end
  GetInst("HomeLandService"):ReqSpecialFurnitureInfo(2, 0, 124, "specialfurniture", owneruin)
end
