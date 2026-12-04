local ShopItemCtrl = Class("ShopItemCtrl", ClassList.UIBaseCtrl)

function ShopItemCtrl:Create(param)
  return ClassList.ShopItemCtrl.new(param)
end

function ShopItemCtrl:Init(param)
  self.define.propBoxMaxNum = 50
end

function ShopItemCtrl:Start()
end

function ShopItemCtrl:Refresh()
  standReportEvent("22", "SHOP_PREFERENCE_PRON", "-", "view")
  standReportEvent("22", "SHOP_PREFERENCE_PRONDETAIL", "GiftToFriend", "view")
  self.view:UpdateShopItemUIShowInfo()
  self.view:UpdateShopItemPropBox(self.model:PropList())
  if ns_shop_config2.open_itemgift and check_apiid_ver_conditions(ns_shop_config2.open_itemgift) then
    self.view:UpdateSendBtnFrame(true)
  else
    self.view:UpdateSendBtnFrame(false)
  end
end

function ShopItemCtrl:ShopItemBoxTemplateClicked()
  local index = this:GetClientUserData(0)
  if index == 0 then
    return
  end
  local propDef = self.model:PropDef(index)
  if not propDef then
    return
  end
  self.view:ShowBuyItemFrame(true)
  self.view:UpdateBuyItemFrame(propDef)
  self.model:SetBuyItemIndex(index)
  standReportEvent("22", "SHOP_PREFERENCE_PRON", "PronShow", "click", {
    standby1 = propDef.ID
  })
end

function ShopItemCtrl:ShopItemBuyItemFrameCloseBtnClicked()
  self.view:ShowBuyItemFrame(false)
  self.model:SetBuyItemIndex(0)
end

function ShopItemCtrl:BuyItemFrameBuyBtnClicked()
  print("onclick Buy Prop")
  local BuyItemIndex = self.model:GetBuyItemIndex()
  local t_PropList = self.model:PropList()
  local curCtrlName = GetInst("UIManager"):GetCurCtrl().className
  if BuyItemIndex <= #t_PropList then
    local propDef = t_PropList[BuyItemIndex]
    local needNum = propDef.Cost
    standReportEvent("22", "SHOP_PREFERENCE_PRONDETAIL", "BuyNow", "click", {
      standby1 = propDef.ID
    })
    if propDef.CurrencyType == "JEWEL" then
      local hasNum = AccountManager:getAccountData():getMiniCoin()
      if needNum <= hasNum then
        if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
          ItemDefCsv:get(propDef.ID).ID
        }) then
          self:StashIsFullTips()
          return
        end
        ShowNoTransparentLoadLoop()
        local code = AccountManager:getAccountData():notifyServerBuyItem(propDef.ProductID)
        if code == ErrorCode.OK then
          local itemDef = ItemDefCsv:get(propDef.ID)
          local name = "\232\180\173\228\185\176" .. itemDef.Name
          StatisticsTools:expenseMiniCoin(name, 1, needNum)
          standReportEvent("22", "SHOP_PREFERENCE_PRONDETAIL", "BuyNow", "purchase_succeed", {
            standby1 = propDef.ID
          })
          if propDef.ID == 24601 and AccountManager.data_update and AccountManager:data_update() == 0 then
            GetInst("ShopDataManager"):InitAvatarVIP()
            if GetInst("UIManager"):GetCtrl("ShopCustomSkinLib") then
              GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):Refresh()
            end
          end
          if propDef.StringID then
            ShowGameTips(GetS(propDef.StringID), 3)
          else
            ShowGameTips(GetS(131), 3)
          end
          if 0 < propDef.PurchaseLimitID then
            local aleadayNum = AccountManager:getAccountData():getAlreadyBuyNum(propDef.PurchaseLimitID)
            if curCtrlName == "ShopItemCtrl" then
              self.model:LoadPropList()
              self.view:UpdateShopItemPropBox(self.model:PropList())
            end
            if aleadayNum >= propDef.BuyNum then
              self.view:ShowBuyItemFrame(false)
            end
          end
        else
          ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
        end
        HideNoTransparentLoadLoop()
      else
        local lackNum = needNum - hasNum
        local cost, buyNum = GetPayRealCost(lackNum)
        local text = GetS(453, cost, buyNum)
        
        local function callback(btnName, cost)
          print("buyActivityTicketCtrl:Btn_buyClick btnName,cost = ", btnName, cost)
          if btnName == "right" then
            NotEnoughMiniCoinCharge(btnName, cost)
          end
        end
        
        StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, callback, cost)
        standReportEvent("22", "SHOP_PREFERENCE_PRONDETAIL", "BuyNow", "purchase_failed", {
          standby1 = propDef.ID
        })
      end
    elseif propDef.CurrencyType == "STAR" then
      local hasNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
      if needNum <= hasNum then
        if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
          ItemDefCsv:get(propDef.ID).ID
        }) then
          self:StashIsFullTips()
          return
        end
        AccountManager:getAccountData():addAccountItem(propDef.ID, propDef.Num)
        ShowGameTips(GetS(627), 3)
        if 0 < propDef.PurchaseLimitID then
          AccountManager:getAccountData():addAlreadyBuyNum(propDef.PurchaseLimitID, 1)
          local aleadayNum = AccountManager:getAccountData():getAlreadyBuyNum(propDef.PurchaseLimitID)
          if curCtrlName == "ShopItemCtrl" then
            self.model:LoadPropList()
            self.view:UpdateShopItemPropBox(self.model:PropList())
          end
          if aleadayNum >= propDef.BuyNum then
            self.view:ShowBuyItemFrame(false)
          end
        else
        end
      end
    end
  end
end

function ShopItemCtrl:StashIsFullTips()
  MessageBox(22, GetS(7301))
  getglobal("MessageBoxFrame"):SetClientString("\228\187\147\229\186\147\229\183\178\230\187\161")
end

function ShopItemCtrl:BuyItemFrameBuySendClicked()
  print("BuyItemFrameBuySendClicked")
  local BuyItemIndex = self.model:GetBuyItemIndex()
  local t_PropList = self.model:PropList()
  standReportEvent("22", "SHOP_PREFERENCE_PRONDETAIL", "GiftToFriend", "click", {
    standby1 = t_PropList[BuyItemIndex] and t_PropList[BuyItemIndex].ID or ""
  })
  if not AccountSafetyCheck:ShowSafetyBindCheck() then
    ShowGameTipsWithoutFilter(GetS(30174))
    return
  end
  local curCtrlName = GetInst("UIManager"):GetCurCtrl().className
  if BuyItemIndex <= #t_PropList then
    local propDef = t_PropList[BuyItemIndex]
    local needNum = propDef.Cost
    if propDef.CurrencyType == "JEWEL" then
      local hasNum = AccountManager:getAccountData():getMiniCoin()
      if needNum <= hasNum then
        GetInst("UIManager"):Open("ShopFriendGift")
        local sfgCtrl = GetInst("UIManager"):GetCtrl("ShopFriendGift")
        sfgCtrl.model:SetGiftType(g_enum_comm.FriendGiftType.ITEM_SHOP)
        local data = {
          ID = propDef.ID,
          COST = needNum
        }
        sfgCtrl.model:SetGiftData(data)
        sfgCtrl.model:SetFrameType(sfgCtrl.define.FrameType.BESTOWAL)
        sfgCtrl:Refresh()
      else
        local function callBack(btnName, propDef)
          if btnName == "right" then
            local shoptabDta = GetInst("ShopDataManager"):getTabData()
            
            ShopJumpTabView(shoptabDta.recharge)
            self.view:ShowBuyItemFrame(false)
          end
        end
        
        local lackNum = needNum - hasNum
        local text = GetS(3597, lackNum)
        StoreMsgBox(1, text, GetS(456), -1, lackNum, needNum, nil, callBack, propDef)
      end
    end
  end
end

function ShopItemCtrl:ShopItemBuyItemFrame_OnShow()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ShopItemBuyItem", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        self:ShopItemBuyItemFrameCloseBtnClicked()
      end
    }, true, true)
  end
end

function ShopItemCtrl:ShopItemBuyItemFrame_OnHide()
end
