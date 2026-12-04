local convertTokenMallMgr = Class("convertTokenMallMgr")

function convertTokenMallMgr:RegisterEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.MiniLobby_OnShowPushTask, self.ReqInfo, self)
end

local convertCfgIndexList = {}
local convertGoodInfoCacheList = {}
local convertCfgList = {}
convert_mall_wait_type = {convert = "convert", gift = "gift"}
print("test")

function convertTokenMallMgr:OnReqCfgCallBack(info)
  print("\228\187\163\229\184\129\229\149\134\229\159\142-\232\191\148\229\155\158\233\133\141\231\189\174 info=", info)
  convertCfgList = {}
  convertCfgIndexList = {}
  convertGoodInfoCacheList = {}
  for i, v in ipairs(info) do
    if not convertCfgList[v.basicCondition.mallType] then
      convertCfgList[v.basicCondition.mallType] = v
    end
    print("\228\187\163\229\184\129\229\149\134\229\159\142-\230\143\146\229\133\165\229\149\134\229\159\142 Id=", v.id)
    convertCfgIndexList[v.id] = v
    self:InitGoodInfoCacheList(v.id, v)
  end
  self:SortBuyConfig(convertCfgList)
end

local function _getBuyConfigByIndex(index, oldCfg)
  for _, buyConfig in ipairs(oldCfg.goodsConfig.buyConfig) do
    if buyConfig.index == index then
      return buyConfig
    end
  end
end

local function _setGroup(groupConfig, indexArray, oldCfg)
  for i, v in ipairs(indexArray) do
    local config = _getBuyConfigByIndex(v, oldCfg)
    table.insert(groupConfig, config)
  end
end

function convertTokenMallMgr:SetGroupInfo(groupType)
  local groupInfo = {}
  local cfg = convertCfgList[groupType]
  if not cfg then
    MiniLog("convertTokenMallMgr:SetGroupInfo cfg is nil")
    return
  end
  local useCfg = true
  if useCfg then
    for _, groupListInfo in ipairs(cfg.groupConfig.goodsGroupList) do
      local groupConfig = deep_copy_table(cfg)
      groupConfig.goodsConfig.buyConfig = {}
      _setGroup(groupConfig.goodsConfig.buyConfig, groupListInfo.goodsArray, cfg)
      table.insert(groupInfo, groupConfig)
    end
  end
  convertCfgList[groupType] = groupInfo
end

function convertTokenMallMgr:SetConvertItem(itemCfg, typeId)
  self.waitType = convert_mall_wait_type.convert
  convertTokenMallService:CreateConvertSendMsg(typeId)
  convertTokenMallService:SetConvertReq(itemCfg.index, 1)
  convertTokenMallService:SendTreasureMsg()
end

function convertTokenMallMgr:SetConvertBuyGood(buyCfg)
  self.waitType = convert_mall_wait_type.convert
  local key = "buyGood_" .. buyCfg.goodInfo.goodCfg.index
  convertTokenMallService:CreateConvertSendMsg(key)
  convertTokenMallService:SetConvertShoppingReq(buyCfg.goodInfo, buyCfg.buyNum)
  convertTokenMallService:SendShoppingMsg(buyCfg.callback)
end

function convertTokenMallMgr:SetConvertBuyGood2(mall_buy_goods, buy_mall_id, callBack)
  self.waitType = convert_mall_wait_type.convert
  local key = "buyGood_" .. buy_mall_id
  convertTokenMallService:CreateConvertSendMsg(key)
  convertTokenMallService.convertMsg.actions.mall_buy_goods = mall_buy_goods
  convertTokenMallService:SendShoppingMsg(callBack)
end

function convertTokenMallMgr:CreateGiftInfo(itemCfg, typeId)
  convertTokenMallService:CreateConvertSendMsg(typeId)
  convertTokenMallService:SetConvertReq(itemCfg.index, 1)
end

function convertTokenMallMgr:SetGiftToUser(uin, giftTxt, giftName)
  local emailTitle = GetS(30168)
  local emailContent = GetS(30169)
  local userName = AccountManager:getNickName()
  local userUin = AccountManager:getUin() or get_default_uin()
  emailContent = string.gsub(emailContent, "@1", userName)
  emailContent = string.gsub(emailContent, "@2", userUin)
  emailContent = string.gsub(emailContent, "@3", giftName)
  emailContent = string.gsub(emailContent, "@4", giftTxt)
  convertTokenMallService:SetGiftReq(uin, emailTitle, emailContent)
  self.waitType = convert_mall_wait_type.gift
end

function convertTokenMallMgr:SendConvertMsg()
  convertTokenMallService:SendTreasureMsg()
end

function convertTokenMallMgr:SortBuyConfig(cfgList)
  for i, mallTypeCfg in pairs(cfgList) do
    table.sort(mallTypeCfg.goodsConfig.buyConfig, function(a, b)
      return a.orderNum < b.orderNum
    end)
  end
end

function convertTokenMallMgr:GetCfgByType(convertType)
  return convertCfgList[convertType]
end

function convertTokenMallMgr:GetLangCfg(convertType, curGroupIndex)
  local cfgItem = convertCfgList[convertType][curGroupIndex]
  local currentLang = CanViewNotice_lang[get_game_lang()]
  local defaultKey = "defalut"
  local defaultLang
  for _, langCfg in ipairs(cfgItem.groupConfig.goodsGroupList[curGroupIndex].groupLangConfig) do
    if langCfg.lang == currentLang then
      return langCfg.desc
    end
    if langCfg.lang == defaultKey then
      defaultLang = langCfg.desc
    end
  end
  return defaultLang
end

function convertTokenMallMgr:GetSkinCfg(convertType, groupIndex)
  MiniLog("convertTokenMallMgr:GetSkinCfg", convertType, groupIndex)
  local cfgItem = convertCfgList[convertType][groupIndex]
  return cfgItem.goodsConfig.buyConfig
end

function convertTokenMallMgr:GetCfgByType(convertType)
  return convertCfgList[convertType]
end

function convertTokenMallMgr:GetGroupCfg(convertType, groupIndex)
  return convertCfgList[convertType][groupIndex]
end

function convertTokenMallMgr:GetCostId(convertType, groupIndex)
  local cfgItem = convertCfgList[convertType][groupIndex]
  return cfgItem.goodsConfig.coinId
end

function convertTokenMallMgr:BuySkin(buyCfg, groupCfg)
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  local needNum = buyCfg.unitPrice
  local itemID = 10002
  if tonumber(needNum) <= tonumber(hasNum) then
    local costName = GetS(74)
    local itemCfg = ItemDefCsv:get(buyCfg.name)
    local skinName = itemCfg.Name
    local text = GetS(3801, costName, needNum, skinName)
    StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, itemID)
    self.currentBuyCfg = buyCfg
    self.currentGroup = groupCfg
    getglobal("StoreMsgboxFrame"):SetClientString("\228\187\163\229\184\129\229\149\134\229\159\142\232\180\173\228\185\176\231\154\174\232\130\164")
  else
    local lackMiniNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackMiniNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -1, lackMiniNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
  end
end

function convertTokenMallMgr:BuyGift(buyCfg, groupCfg, buyNum)
  local hasNum = 0
  if groupCfg.goodsConfig.coinId and tonumber(groupCfg.goodsConfig.coinId) == 10002 then
    hasNum = AccountManager:getAccountData():getMiniCoin()
    local needNum = buyCfg.unitPrice * buyNum
    if hasNum < needNum then
      local lackMiniNum = needNum - hasNum
      local cost, _buyNum = GetPayRealCost(lackMiniNum)
      local text = GetS(453, cost, _buyNum)
      StoreMsgBox(6, text, GetS(456), -1, lackMiniNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
      return
    end
  end
  if groupCfg.goodsConfig.coinId and tonumber(groupCfg.goodsConfig.coinId) == 10000 then
    hasNum = AccountManager:getAccountData():getMiniBean()
    local needNum = buyCfg.unitPrice
    if hasNum < needNum then
      getglobal("BeanConvertFrame"):Show()
      return
    end
  end
  local convert_shopping = {}
  convert_shopping.mall_id = groupCfg.id
  convert_shopping.goods_idx = buyCfg.index
  convert_shopping.goods_id = buyCfg.name
  convert_shopping.goods_price = buyCfg.unitPrice
  convert_shopping.money_type = groupCfg.goodsConfig.coinType
  convert_shopping.money_id = groupCfg.goodsConfig.coinId
  convert_shopping.buy_num = buyNum
  self:SetConvertBuyGood2(convert_shopping, groupCfg.id)
end

function convertTokenMallMgr:GiftToUser(buyCfg, groupCfg, uin, addText, friendName)
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  local costName = GetS(74)
  local costId = 10002
  local needNum = buyCfg.unitPrice
  local itemCfg = ItemDefCsv:get(buyCfg.name)
  local skinName = itemCfg.Name
  if hasNum >= needNum then
    local tips = GetS(611)
    local skinTipName = skinName .. "(" .. tips .. ")"
    local content = GetS(3801, costName, needNum, skinTipName)
    self.sendFriendName = friendName
    
    local function callback(btnName)
      if "right" == btnName then
        self:CreateGiftInfo(buyCfg, groupCfg.id)
        self:SetGiftToUser(uin, addText, skinName)
        self:SendConvertMsg()
      end
    end
    
    StoreMsgBox(5, content, GetS(3802), -4, needNum, needNum, costId, callback)
  else
    ShowGameTipsWithoutFilter(GetS(self.define.TipsStr.MiniCoinLack), 5)
    standReportEvent("2203", "SHOP_GIVEORASK_BlESS", "GiveOrAsk2", "click", {
      standby1 = uin,
      standby2 = 0,
      standby3 = 0
    })
    return
  end
end

function convertTokenMallMgr:CheckGiftInfo(uin, groupId)
  convertTokenMallService:CreateConvertSendMsg(groupId)
  convertTokenMallService:SetGiveInfoReq(1, uin)
  convertTokenMallService:SendTreasureMsg()
end

function convertTokenMallMgr:BuySkinByTip()
  self:SetConvertItem(self.currentBuyCfg, self.currentGroup.id)
end

function convertTokenMallMgr:OnConfirmBuyGoodById()
  self:SetConvertBuyGood(self.currentBuyCfg)
end

function convertTokenMallMgr:GetCacheGoodInfo(_mallIdKey, _goodIdxKey, _goodIdKey)
  if convertGoodInfoCacheList[_mallIdKey] and convertGoodInfoCacheList[_mallIdKey][_goodIdxKey] then
    local _cacheInfo = convertGoodInfoCacheList[_mallIdKey][_goodIdxKey]
    if tostring(_cacheInfo.goodId) == tostring(_goodIdKey) then
      return _cacheInfo
    end
  end
  return nil
end

function convertTokenMallMgr:InitGoodInfoCacheList(_mallId, _goodInfos)
  local function _DebugLog(txt, ...)
    print("[convertTokenMallMgr-InitGoodInfoCache]", _mallId, ...)
  end
  
  local recommendGoods = _goodInfos
  if not (recommendGoods and recommendGoods.goodsConfig) or not recommendGoods.goodsConfig.buyConfig then
    _DebugLog("invalid goodsConfig")
    return nil
  end
  local _goodCfg
  for _index, _goodCfg in ipairs(recommendGoods.goodsConfig.buyConfig) do
    if _goodCfg.type == TokenMallGoodType.Item then
      local _def = DefMgr:getItemDef(_goodCfg.name)
      if _def then
        local _cacheInfo = {
          goodId = _goodCfg.name,
          goodCfg = _goodCfg,
          def = _def,
          coinId = recommendGoods.goodsConfig.coinId,
          coinType = recommendGoods.goodsConfig.coinType or 0,
          mallId = _mallId
        }
        self:SetCacheGoodInfo(tostring(_mallId), tostring(_goodCfg.orderNum), _cacheInfo)
      end
    elseif _goodCfg.type == TokenMallGoodType.Gift then
    end
  end
end

function convertTokenMallMgr:SetCacheGoodInfo(_mallIdKey, _goodIdxKey, _cacheInfo)
  if not convertGoodInfoCacheList[_mallIdKey] then
    convertGoodInfoCacheList[_mallIdKey] = {}
  end
  convertGoodInfoCacheList[_mallIdKey][_goodIdxKey] = _cacheInfo
end

function convertTokenMallMgr:GetGoodInfoById(_mallId, _goodIdx, _goodId)
  return self:GetCacheGoodInfo(tostring(_mallId), tostring(_goodIdx), tostring(_goodId))
end

function convertTokenMallMgr:GetMoney(_moneyType, _moneyId)
  local function _DebugLog(txt, ...)
    print("[convertTokenMallMgr-GetMoney]", txt, _moneyType, _moneyId, ...)
  end
  
  if _moneyType ~= 0 then
    _DebugLog("invalid _moneyType")
    return 0
  end
  if _moneyId == E_TokenMallCoinId.MiniCoin then
    return AccountManager:getAccountData():getMiniCoin()
  elseif _moneyId == E_TokenMallCoinId.MiniBean then
    return AccountManager:getAccountData():getMiniBean()
  elseif _moneyId == E_TokenMallCoinId.MiniPoint then
    return AccountManager:getAccountData():getADPoint()
  else
    _DebugLog("invalid _moneyId")
  end
  return 0
end

local E_BuyGoodStatus = {
  OK = "OK",
  INVALID_PARAMS = "INVALID_PARAMS",
  NOT_ENOUGH_MONEY = "NOT_ENOUGH_MONEY"
}

function convertTokenMallMgr:CheckCanBuyGoodById(_mallId, _goodIdx, _goodId, _goodsPrice, _moneyType, _moneyId, _buyNum)
  local function _DebugLog(txt, ...)
    print("[convertTokenMallMgr-CheckCanBuy]", txt, _mallId, _goodIdx, _goodId, _goodsPrice, _moneyType, _moneyId, _buyNum, ...)
  end
  
  if not (_mallId and _goodIdx and _goodId and _goodsPrice and _moneyType and _moneyId) or not _buyNum then
    _DebugLog("invalid params")
    return false, E_BuyGoodStatus.INVALID_PARAMS
  end
  local _cacheInfo = self:GetGoodInfoById(_mallId, _goodIdx, _goodId)
  if not _cacheInfo then
    _DebugLog("invalid goodinfo")
    return false, E_BuyGoodStatus.INVALID_PARAMS
  end
  if _cacheInfo.goodCfg.unitPrice ~= _goodsPrice then
    _DebugLog("invalid _goodsPrice")
    return false, E_BuyGoodStatus.INVALID_PARAMS
  end
  if _cacheInfo.coinType ~= _moneyType then
    _DebugLog("invalid _moneyType")
    return false, E_BuyGoodStatus.INVALID_PARAMS
  end
  if _cacheInfo.coinId ~= _moneyId then
    _DebugLog("invalid _moneyId")
    return false, E_BuyGoodStatus.INVALID_PARAMS
  end
  if _buyNum <= 0 or _buyNum > _cacheInfo.goodCfg.onceMaxQuantity then
    _DebugLog("invalid _buyNum")
    return false, E_BuyGoodStatus.INVALID_PARAMS
  end
  local needNum = _cacheInfo.goodCfg.unitPrice * _buyNum
  local hasNum = self:GetMoney(_cacheInfo.coinType, _cacheInfo.coinId)
  if needNum > hasNum then
    _DebugLog("not enougth money")
    return false, E_BuyGoodStatus.NOT_ENOUGH_MONEY, hasNum, needNum
  end
  return true, E_BuyGoodStatus.OK, hasNum, needNum
end

function convertTokenMallMgr:BuyGoodById(_mallId, _goodIdx, _goodId, _goodsPrice, _moneyType, _moneyId, _buyNum, _callback)
  local _cacheInfo = self:GetGoodInfoById(_mallId, _goodIdx, _goodId)
  if not _cacheInfo then
    print("[convertTokenMallMgr-CheckCanBuy] _cacheInfo is nil\227\128\130_mallId, _goodIdx, _goodId=", _mallId, _goodIdx, _goodId)
    ShowGameTipsWithoutFilter(GetS(9286), 3)
    return false
  end
  if _cacheInfo.def.Type == E_TokenMallItemType.Skin then
    local _skinId = _cacheInfo.def.ShowId
    local _skinTime = AccountManager:getAccountData():getSkinTime(_skinId)
    if _skinTime < 0 then
      ShowGameTipsWithoutFilter(GetS(3119), 3)
      return true
    end
  end
  local itemID = _cacheInfo.coinId
  local isOK, reason, hasNum, needNum = self:CheckCanBuyGoodById(_mallId, _goodIdx, _goodId, _goodsPrice, _moneyType, _moneyId, _buyNum)
  if isOK then
    local costName = GetS(74)
    local itemCfg = _cacheInfo.def
    local skinName = itemCfg.Name
    local text = GetS(3801, costName, needNum, skinName)
    StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, itemID)
    self.currentBuyCfg = {
      goodInfo = _cacheInfo,
      buyNum = _buyNum,
      callback = _callback
    }
    getglobal("StoreMsgboxFrame"):SetClientString("\228\187\163\229\184\129\229\149\134\229\159\142\232\180\173\228\185\176\229\149\134\229\147\129")
    return true
  elseif reason == E_BuyGoodStatus.NOT_ENOUGH_MONEY then
    local lackMiniNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackMiniNum)
    local text = GetS(453, cost, buyNum)
    if costId == E_TokenMallCoinId.MiniBean then
      ShowGameTips(GetS(4775), 3)
      getglobal("BeanConvertFrame"):Show()
    else
      StoreMsgBox(6, text, GetS(456), -1, lackMiniNum, needNum, nil, NotEnoughMiniCoinCharge, cost, 1)
    end
  end
  ShowGameTipsWithoutFilter(GetS(9286), 3)
  return false
end

if not _G.convertTokenMallMgr then
  _G.convertTokenMallMgr = convertTokenMallMgr.new()
end
