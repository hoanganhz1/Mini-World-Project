local ShopCustomSkinSaveCtrl = Class("ShopCustomSkinSaveCtrl", ClassList.UIBaseCtrl)

function ShopCustomSkinSaveCtrl:Create(param)
  return ClassList.ShopCustomSkinSaveCtrl.new(param)
end

function ShopCustomSkinSaveCtrl:Init(param)
  self.define.parts = {
    {
      title = GetS(30256)
    },
    {
      title = GetS(9205)
    },
    {
      title = GetS(9206)
    }
  }
  self.define.sliding = {
    x = 0,
    y = 0,
    row = 1,
    col = 1,
    width = 190,
    height = 190,
    totalY = 30,
    topOffset = 46,
    leftOffset = 40,
    groupWidth = 800,
    rowCount = 4
  }
  self.define.saveBtn = {
    save = 9178,
    seatFull = 9183,
    sure = 9187
  }
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5,
    point = 8,
    advert = 9
  }
  self.define.maxItemNum = 9
  self.define.wishListFullTips = 9272
  self.define.wishListExist = 9281
  self.define.wishListAdded = 9282
end

function ShopCustomSkinSaveCtrl:Start()
  self:Register()
end

function ShopCustomSkinSaveCtrl:Refresh()
  self.view:SetCoinAndBean()
  self.model:SkinPartsGrouped()
  local skinParts = self.model:GetSkinParts()
  self.view:SetSkinParts(skinParts)
  self.view:SetTotalPrice(self.model:GetTotalSkinPartCost(self.define))
  self:ReportViewEvent()
end

function ShopCustomSkinSaveCtrl:getReportEventStandByData(type)
  local skinParts = self.model:GetSkinParts()
  if not skinParts[type] then
    return ""
  end
  local standby1 = ""
  if skinParts[type] then
    for key, value in pairs(skinParts[type]) do
      if standby1 ~= "" then
        standby1 = standby1 .. ","
      end
      standby1 = standby1 .. value.ModelID
    end
  end
  return standby1
end

function ShopCustomSkinSaveCtrl:ReportViewEvent()
  local avatarVIP = GetInst("ShopDataManager"):GetAvatarVIP()
  local day = 0
  if avatarVIP then
    day = GetInst("ShopDataManager"):GetAvatarVIPLeftDay()
  end
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "-", "view", {standby1 = day})
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "MiniBean", "view")
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "MiniCoin", "view")
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "JoinWishList", "view")
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "Purchase", "view")
  local t_skinPartsType = {
    "VipSave",
    "NotOwnedAvatar",
    "OwnedAvatar"
  }
  for i = 1, #t_skinPartsType do
    local standby1 = self:getReportEventStandByData(i)
    if standby1 ~= "" then
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", t_skinPartsType[i], "view", {standby1 = standby1})
    end
  end
  local eventTb = self:ReportNotOwnedEvent("-", "view")
  standReportEvent("22", "AVATAR_RECOMMEND_POPUP", "-", "view", eventTb)
end

function ShopCustomSkinSaveCtrl:ReportNotOwnedEvent()
  local skinParts = self.model:GetUnOwnedSkinParts()
  local standby = ""
  local costtotal = 0
  local cost = ""
  if skinParts then
    for key, value in pairs(skinParts) do
      if standby ~= "" then
        standby = standby .. ","
      end
      costtotal = costtotal + value.Num
      standby = standby .. value.ModelID
      if cost ~= "" then
        cost = cost .. ","
      end
      cost = cost .. value.Num
    end
  end
  return {
    extra_id = self.model:GetIncomingParam().skinid or "",
    extra_id_type = "avatar_group",
    standby1 = costtotal,
    standby2 = standby,
    standby3 = cost,
    standby4 = AccountManager:getAccountData():getMiniBean(),
    standby5 = AccountManager:getAccountData():getMiniCoin()
  }
end

function ShopCustomSkinSaveCtrl:Reset()
end

function ShopCustomSkinSaveCtrl:Register()
  self:AddGameEvent()
end

function ShopCustomSkinSaveCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    self:HandleEvent()
  end)
end

function ShopCustomSkinSaveCtrl:HandleEvent()
  if arg1 == "GIE_MINICOIN_CHANGE" then
    self.view:SetCoinAndBean()
  elseif arg1 == "GIE_MINIBEAN_CHANGE" then
    self.view:SetCoinAndBean()
  end
end

function ShopCustomSkinSaveCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShopCustomSkinSaveCtrl:MiniCoinBtnClicked()
  GetInst("UIManager"):GetCtrl("Shop"):MiniCoinBtnClicked(self)
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "MiniCoin", "click")
  standReportEvent("22", "AVATAR_RECOMMEND_POPUP", "MiniCoin", "click")
end

function ShopCustomSkinSaveCtrl:MiniBeanBtnClicked()
  GetInst("UIManager"):GetCtrl("Shop"):MiniBeanBtnClicked(self)
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "MiniBean", "click")
  standReportEvent("22", "AVATAR_RECOMMEND_POPUP", "MiniBean", "click")
end

function ShopCustomSkinSaveCtrl:AddWishListBtnClicked()
  local unOwnedSkinParts = self.model:GetUnOwnedSkinParts()
  local flag = false
  if 0 < #unOwnedSkinParts then
    local addNum = 0
    for i = 1, #unOwnedSkinParts do
      local partId = unOwnedSkinParts[i].ModelID
      if not GetInst("ShopDataManager"):GetIsPartInWishList(partId) then
        addNum = addNum + 1
      end
    end
    local maxNum = GetInst("ShopDataManager"):GetWishListMaxNum()
    local curNum = GetInst("ShopDataManager"):GetWishListCurNum()
    if addNum > maxNum - curNum then
      ShowGameTips(GetS(self.define.wishListFullTips))
    else
      local standby1 = ""
      for i = 1, #unOwnedSkinParts do
        local partId = unOwnedSkinParts[i].ModelID
        if not GetInst("ShopDataManager"):GetIsPartInWishList(partId) then
          GetInst("ShopDataManager"):AddPartToWishList(partId)
          flag = true
        end
        if standby1 ~= "" then
          standby1 = standby1 .. ","
        end
        standby1 = standby1 .. partId
      end
      if not flag then
        ShowGameTips(GetS(self.define.wishListExist))
      else
        self:CloseBtnClicked()
        ShowGameTips(GetS(self.define.wishListAdded))
      end
      local eventTb = self:ReportNotOwnedEvent("-", "view")
      standReportEvent("22", "AVATAR_RECOMMEND_POPUP", "AddToWishList", "click", eventTb)
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "JoinWishList", "click", {standby1 = standby1})
    end
    statisticsInGameToStr(42042, -1, get_userset_lang())
  end
end

function ShopCustomSkinSaveCtrl:OneKeyBuyBtnClicked()
  local unOwnedSkinParts = self.model:GetUnOwnedSkinParts()
  local unOwnedSkinPartIds = {}
  local standby1 = ""
  for i = 1, #unOwnedSkinParts do
    table.insert(unOwnedSkinPartIds, unOwnedSkinParts[i].ModelID)
    if standby1 ~= "" then
      standby1 = standby1 .. ","
    end
    standby1 = standby1 .. unOwnedSkinParts[i].ModelID
  end
  local eventTb = self:ReportNotOwnedEvent()
  GetInst("UIManager"):GetCtrl("Shop"):BuySkin(2, unOwnedSkinPartIds, nil, nil, eventTb)
  standReportEvent("22", "AVATAR_RECOMMEND_POPUP", "PurchaseAll", "click", eventTb)
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "Purchase", "click", {standby1 = standby1})
end

function ShopCustomSkinSaveCtrl:SaveUseBtnClicked()
  local tryOnSkinParts = self.model:GetIncomingParam().tryOnSkinParts
  local avatarVIP = GetInst("ShopDataManager"):GetAvatarVIP()
  if avatarVIP then
    local standby1 = ""
    local isOwnedAll = true
    for k, v in pairs(tryOnSkinParts) do
      if standby1 ~= "" then
        standby1 = standby1 .. ","
      end
      standby1 = standby1 .. v.ModelID
      if not GetInst("ShopDataManager"):IsBasePart(v.ModelID) and (not avatarVIP or not GetInst("ShopConfig"):IsAvatarVIPUse(v.Tag, v.ModelID, v.CostType)) then
        if v.ownedTime == 0 then
          isOwnedAll = false
        elseif GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(v.ModelID) ~= 0 then
          isOwnedAll = false
        end
      end
    end
    standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "SaveTryOn", "click", {standby1 = standby1})
    local useNum, openNum, maxNum = GetInst("ShopDataManager"):GetSkinSeatNum(1)
    if openNum <= useNum then
      local function callback(btnName)
        if btnName == "right" then
          self:CloseBtnClicked()
          
          GetInst("UIManager"):Close("ShopCustomSkinEdit")
          GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):ChangeTab(2)
        end
      end
      
      StoreMsgBox(6, GetS(self.define.saveBtn.seatFull), GetS(self.define.saveBtn.save), -4, -1, 0, 0, callback)
    elseif isOwnedAll then
      local function callback(btnName)
        if btnName == "right" then
          GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):SaveSkin()
        end
      end
      
      MessageBox(24, GetS(self.define.saveBtn.sure), callback)
    else
      local skinParts = self.model:GetSkinParts()
      local unOwnedSkinParts = skinParts[2]
      local unOwnedSkinPartIds = {}
      for i = 1, #unOwnedSkinParts do
        table.insert(unOwnedSkinPartIds, unOwnedSkinParts[i].ModelID)
      end
      GetInst("UIManager"):GetCtrl("Shop"):BuySkin(2, unOwnedSkinPartIds)
    end
  else
    self:CloseBtnClicked()
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):Refresh()
  end
end

function ShopCustomSkinSaveCtrl:RefreshForBuySkin()
  local skinParts = self.model:GetSkinParts()
  local curPartIndex, curGroupIndex = self.model:GetCurPartIndex()
  if curPartIndex and curGroupIndex then
    self.model:DeleteSkinPart(curPartIndex, curGroupIndex)
    self.model:SetCurPartIndex(nil, nil)
  else
    self.model:ClearUnOwnedSkinParts()
  end
  if #skinParts[1] == 0 and #skinParts[2] == 0 then
    self:CloseBtnClicked()
    if GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit", "uiCtrlOpenList") then
      GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit"):SaveBtnClicked()
    else
      GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):SaveBtnClicked()
    end
  else
    self.view:SetSkinParts(skinParts)
    self.view:SetTotalPrice(self.model:GetTotalSkinPartCost(self.define))
  end
end

function ShopCustomSkinSaveCtrl:DeleteSkinPart(partIndex, parentIndex, callback)
  local skinParts = self.model:GetSkinParts()
  local unOwnedSkinParts = skinParts[parentIndex]
  local unOwnedSkinPart = unOwnedSkinParts[partIndex]
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "DeleteAvatar", "click", {
    standby1 = unOwnedSkinPart.ModelID
  })
  local eventTb = self:ReportNotOwnedEvent("-", "view")
  eventTb.standby6 = unOwnedSkinPart.ModelID
  eventTb.standby7 = unOwnedSkinPart.Num
  standReportEvent("22", "AVATAR_RECOMMEND_POPUP", "RemoveAvatar", "click", eventTb)
  self.model:DeleteSkinPart(partIndex, parentIndex)
  if callback then
    if #self.model:GetUnOwnedSkinParts() == 0 then
      self:CloseBtnClicked()
    end
    callback(unOwnedSkinPart, #unOwnedSkinParts)
  end
  self.view:SetSkinParts(skinParts)
  self.view:SetTotalPrice(self.model:GetTotalSkinPartCost(self.define))
end

function ShopCustomSkinSaveCtrl:BuySkinPart(partIndex, parentIndex)
  self.model:SetCurPartIndex(partIndex, parentIndex)
  local skinParts = self.model:GetSkinParts()
  local unOwnedSkinParts = skinParts[parentIndex]
  local unOwnedSkinPartIds = {
    unOwnedSkinParts[partIndex].ModelID
  }
  GetInst("UIManager"):GetCtrl("Shop"):BuySkin(2, unOwnedSkinPartIds)
  standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "BuyOne", "click", {
    standby1 = unOwnedSkinParts[partIndex].ModelID
  })
end

function ShopCustomSkinSaveCtrl:GetPartDefByIndex(uiIndex, parentIndex)
  local skinParts = self.model:GetSkinParts()
  local unOwnedSkinParts = skinParts[parentIndex]
  return unOwnedSkinParts[uiIndex]
end
