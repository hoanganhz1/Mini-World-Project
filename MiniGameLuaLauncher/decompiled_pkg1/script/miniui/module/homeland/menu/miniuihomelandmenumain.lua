local MiniUIHomelandMenuMain = Class("MiniUIHomelandMenuMain", ClassList.MiniUICommonNodeClass)

function MiniUIHomelandMenuMain:init(param)
  if not self.rootNode then
    return
  end
  self.view:init(param)
  self.model:init(param)
end

function MiniUIHomelandMenuMain:onLoad()
  if not self.rootNode then
    return
  end
  self.view = ClassList.MiniUIHomelandMenuMainView.new()
  self.model = ClassList.MiniUIHomelandMenuMainModel.new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  local def = MonsterCsv:get(GetOpenDialogueByItemID())
  if def and def.Icon then
    self.view:UpdateNpcIcon(def.Icon)
  end
  self:registerEventCallbacks()
end

function MiniUIHomelandMenuMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    standReportEvent("636", "MINI_MY_HOMELAND_COOKING_DAILYMENU_TOP", "Close", "click")
    GetInst("MiniUIManager"):CloseUI("MiniUIHomelandMenuMain")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.buyBtn, UIEventType_Click, function(obj, context)
    self:BuyBtnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.miniCoinBtn, UIEventType_Click, function(obj, context)
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.recharge)
    local params = {}
    params.standby1 = AccountManager:getAccountData():getMiniCoin()
    standReportEvent("636", "MINI_MY_HOMELAND_COOKING_DAILYMENU_TOP", "MiniCoin", "click", params)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.materialList, "GList.itemRenderer", function(comp, idx, obj)
    self:renderMaterialListItem(comp, idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.materialList, UIEventType_ClickItem, function(obj, context)
    self:onClickMaterialItem(obj, context)
  end)
end

function MiniUIHomelandMenuMain:onShow()
  self:setOperateUI(true)
  self:Refresh()
end

function MiniUIHomelandMenuMain:Refresh()
  self:ReqMenu()
  self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  local params = {}
  standReportEvent("636", "MINI_MY_HOMELAND_COOKING_DAILYMENU_TOP", "-", "view")
  params.standby1 = AccountManager:getAccountData():getMiniCoin()
  standReportEvent("636", "MINI_MY_HOMELAND_COOKING_DAILYMENU_TOP", "MiniCoin", "view", params)
  params.standby1 = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
  standReportEvent("636", "MINI_MY_HOMELAND_COOKING_DAILYMENU_TOP", "HomelandCoin", "view", params)
  standReportEvent("636", "MINI_MY_HOMELAND_COOKING_DAILYMENU_TOP", "Close", "view")
end

function MiniUIHomelandMenuMain:onHide()
  self:setOperateUI(false)
  self.view:onHide()
end

function MiniUIHomelandMenuMain:UnRegistEvent()
  GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.rootNode, "GIE_MINICOIN_CHANGE")
  UnsubscribeGameEvent(self.rootNode, GameEventType.MiniCoinChange, self.miniCoinChangeCallback)
end

function MiniUIHomelandMenuMain:RegistEvent()
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GIE_MINICOIN_CHANGE", function(obj, eventName)
    self.view:ShowMiniCoinAnim()
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  end)
  self.miniCoinChangeCallback = SubscribeGameEvent(self.rootNode, GameEventType.MiniCoinChange, function(context)
    self.view:ShowMiniCoinAnim()
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  end)
  self.view:RegistEvent()
end

function MiniUIHomelandMenuMain:UpdateManorCoin()
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
end

function MiniUIHomelandMenuMain:onRemove()
  self:UnRegistEvent()
  self:setOperateUI(false)
  self.view = nil
  self.model = nil
end

function MiniUIHomelandMenuMain:ReqMenu()
  local function callback(subType, listData)
    if listData and next(listData) then
      local data = listData[1]
      
      self.model:SetItemListData(data)
      local homeitemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", data.ItemID, true)
      if homeitemDef then
        local meterialdata = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", homeitemDef.Function1_val1)
        self.model:SetMaterialListData(meterialdata)
      end
      self.view:onShow(data)
    end
  end
  
  local friendUin
  if not IsMyHomeMap() then
    friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
  end
  GetInst("HomeLandService"):ReqFarmShopItemList(0, 0, self.model:GetType(), callback, friendUin, 1)
end

function MiniUIHomelandMenuMain:FreshData()
  local data = self.model:GetItemListData()
  data.discount_recipe_limit_num = 0
  data.goods_num = data.goods_num + 1
  self.model:SetItemListData(data)
  self.view:onShow(data)
end

function MiniUIHomelandMenuMain:BuyBtnClick()
  local function callback(data)
    ShowGameTipsWithoutFilter(GetS(41487))
    
    self:UpdateManorCoin()
    HomelandCallModuleScript("HomelandNpcModule", "buyHomeLandMenuSuccess")
    standReportEvent("636", "MINI_MY_HOMELAND_COOKING_DAILYMENU_BUY", "MenuBuySuccessfulTips", "view")
  end
  
  local cellData = self.model:GetItemListData()
  local enough, costName = self:CheckEnoughCoin(cellData)
  local params = {}
  params.standby1 = cellData.ItemID
  standReportEvent("636", "MINI_MY_HOMELAND_COOKING_DAILYMENU_BUY", "MenuBuy", "click", params)
  if enough then
    local friendUin
    if not IsMyHomeMap() then
      friendUin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    end
    if cellData.CostType == GetInst("HomeLandConfig").define.costTypeCfg.MiniCoin then
      local itemDef = cellData.Def or ItemDefCsv:get(cellData.ItemID)
      local itemName = ""
      if itemDef then
        itemName = itemDef.Name
      end
      local costNum = cellData.CostNum
      local msg = GetS(41491, costName, costNum, itemName)
      MessageBox(5, msg, function(btn)
        if btn == "left" then
          if GetClientInfo():getNetworkState() == 0 then
            ShowGameTips(GetS(9287))
            return
          end
          resetLogIdAndSceneId()
          GetInst("HomeLandService"):ReqSpecialShopBuyItem(0, self.model:GetType(), cellData.ItemID, 1, callback, friendUin, 1)
        end
      end)
    else
      if GetClientInfo():getNetworkState() == 0 then
        ShowGameTips(GetS(9287))
        return
      end
      resetLogIdAndSceneId()
      GetInst("HomeLandService"):ReqSpecialShopBuyItem(0, self.model:GetType(), cellData.ItemID, 1, callback, friendUin, 1)
    end
  end
end

function MiniUIHomelandMenuMain:CheckEnoughCoin(cellData, buyNum)
  local costType = cellData.CostType
  local costNum = cellData.CostNum
  buyNum = buyNum or 0
  if costType ~= 0 then
    local preText, curNum = "", 0
    if costType == 1 then
      preText = GetS(74)
      curNum = AccountManager:getAccountData():getMiniCoin()
    elseif costType == 2 then
      preText = GetS(41016)
      curNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    elseif costType == 3 then
      preText = GetS(372)
      curNum = AccountManager:getAccountData():getMiniBean()
    elseif costType == 4 then
      preText = GetS(23042)
      curNum = AccountManager:getAccountData():getADPoint()
    elseif costType == 5 and cellData.CostItemID then
      local def = cellData.Def or ItemDefCsv:get(cellData.CostItemID)
      preText = ""
      if def then
        preText = def.Name
      end
      curNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(cellData.CostItemID)
    end
    if curNum >= costNum * buyNum then
      return true, preText
    else
      standReportEvent("636", "MINI_MY_HOMELAND_COOKING_DAILYMENU_BUY", "DailyMenuHomelandCoinShortageTips", "view")
      ShowGameTipsWithoutFilter(GetS(41486, preText))
      return false, preText
    end
  end
  return true, ""
end

function MiniUIHomelandMenuMain:renderMaterialListItem(comp, idx, obj)
  local data = self.model:GetMaterialListData()
  if data then
    local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data.ItemID)
    self.view:renderMaterialListItem(comp, idx + 1, obj, producerDef)
  end
end

function MiniUIHomelandMenuMain:onClickMaterialItem(obj, content)
  local item = tolua.cast(content:getData(), "miniui.GObject")
  if not GetClientInfo():isPC() then
    SetMTipsInfo(item, "", false)
    getglobal("TipsBkgFrame"):Hide()
    UpdateMTipsPosForMiniUINode(obj)
  end
end
