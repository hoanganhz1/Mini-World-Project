local NewBattlePassPay = Class("NewBattlePassPay")
local instance

function NewBattlePassPay:GetInst()
  if instance == nil then
    instance = ClassList.NewBattlePassPay.instance()
  end
  return instance
end

function NewBattlePassPay:Init()
  self.define = {}
  self.define.str_owned = GetS(70457)
  self.bpCardIndex = {
    BASE_BP_CARD = 1,
    BP_AND_LEVEL_UP = 2,
    BP_LEVEL_UP = 3
  }
  self.tradeId = {
    card1 = 20,
    card2 = 201,
    card3 = 202
  }
  self.itemIds = {
    [self.tradeId.card1] = 10014,
    [self.tradeId.card2] = 10015,
    [self.tradeId.card3] = 10016
  }
  
  local function InitPBCardCfg(cfg, tradeID, _price)
    cfg[tradeID] = {
      name = ItemDefCsv:get(self.itemIds[tradeID]).Name,
      itemId = self.itemIds[tradeID],
      price = _price,
      code = "battlepass_" .. self.itemIds[tradeID],
      tradeId = tradeID
    }
  end
  
  self.pbCardCfg = {}
  InitPBCardCfg(self.pbCardCfg, self.tradeId.card1, 18)
  InitPBCardCfg(self.pbCardCfg, self.tradeId.card2, 68)
  InitPBCardCfg(self.pbCardCfg, self.tradeId.card3, 50)
  self.curOrderID = nil
  self.purchaseItemState = {}
  IsBattlePassPay = -1
  self.ReqBattlePassStatusTime = 60
  self.chargeMiniCoinPath = true
end

function NewBattlePassPay:BuyPBCardOnly()
  if self.purchaseItemState[self.itemIds[self.tradeId.card1]] then
    ShowGameTips(self.define.str_owned)
    return
  end
  self:BattlePassPayNew(self.tradeId.card1)
end

function NewBattlePassPay:BuyPBCardAndLvPkg()
  if self.purchaseItemState[self.itemIds[self.tradeId.card2]] then
    ShowGameTips(self.define.str_owned)
    return
  end
  self:BattlePassPayNew(self.tradeId.card2)
end

function NewBattlePassPay:BuyPBLvPkg()
  if self.purchaseItemState[self.itemIds[self.tradeId.card3]] then
    ShowGameTips(self.define.str_owned)
    return
  end
  threadpool:work(function()
    self:BattlePassPayNew(self.tradeId.card3)
  end)
end

function NewBattlePassPay:GetBPCardCfg()
  return self.pbCardCfg[self.tradeId.card1]
end

function NewBattlePassPay:GetBPCardAndLvPkgCfg()
  return self.pbCardCfg[self.tradeId.card2]
end

function NewBattlePassPay:GetBPLvPkgCfg()
  return self.pbCardCfg[self.tradeId.card3]
end

function NewBattlePassPay:SetChargeCallback(succCallback, failure)
  self.chargeSuccCallBack = succCallback
  self.chargefailCallBack = failure
end

function NewBattlePassPay:isAlreadyOwned(itemId)
  return self.purchaseItemState[itemId]
end

function NewBattlePassPay:isOwnBPCard()
  if self.purchaseItemState[self.itemIds[self.tradeId.card1]] or self.purchaseItemState[self.itemIds[self.tradeId.card2]] then
    return true
  end
  return false
end

function NewBattlePassPay:isOwnLevelPkg()
  if self.purchaseItemState[self.itemIds[self.tradeId.card2]] or self.purchaseItemState[self.itemIds[self.tradeId.card3]] then
    return true
  end
  return false
end

function NewBattlePassPay:GetBeforeStatusBuyBPCard()
  local buyBPCardStatus = self.purchaseItemState[self.itemIds[self.tradeId.card1]] or false
  local buyCardAndLevelStatus = self.purchaseItemState[self.itemIds[self.tradeId.card2]] or false
  local buyLevelStatus = self.purchaseItemState[self.itemIds[self.tradeId.card3]] or false
  return buyBPCardStatus, buyCardAndLevelStatus, buyLevelStatus
end

function NewBattlePassPay:ReqBPCardPurchaseState(callBack)
  self.purchaseItemState = {}
  local nickname = AccountManager:getNickName()
  local avatarUrl = HeadCtrl.headUrl or ""
  local uin = AccountManager:getUin() or get_default_uin()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local ostime = os.time()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  local headidx = GetHeadIconIndex()
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "battlepass_query_info",
    nickname = gFunc_urlEscape(nickname),
    avatarUrl = avatarUrl,
    auth = md5,
    headIndex = headidx and tostring(headidx)
  }
  local paramStr, MD5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    MD5
  })
  print("qiwi temp GetBPCardPurchaseState")
  ns_http.func.rpc(url, function(ret)
    if ret and ret.ret == 0 then
      if type(ret.data) == "table" and 0 < #ret.data then
        for i = 1, #ret.data do
          local itemId = ret.data[i]
          self.purchaseItemState[itemId] = true
        end
        if callBack then
          callBack()
        end
      end
    elseif not ret then
      Log("error:ret or ret[1] is nil!")
    end
  end, nil, nil, true, true)
end

function NewBattlePassPay:BattlePassPayNew(tradeID)
  DebugRechargePrint("NewBattlePassPay:BattlePassPayNew start tradeID =", tradeID)
  self.chargeMiniCoinPath = false
  if GetClientInfo():isHarmony() then
    ShowGameTips(GetS(100511))
    return
  end
  if AccountManager:getAccountData():isPaying() then
    ShowGameTips(GetS(534), 3)
    return
  end
  ShowGameTipsWithoutFilter(GetS(789))
  local bpBuySet = self.pbCardCfg[tradeID] or {}
  local apiId = GetClientInfo():GetAppId()
  local payType = 0
  local amount = bpBuySet.price
  local payItemName = bpBuySet.name
  local tradeId = bpBuySet.tradeId
  local itemId = bpBuySet.itemId
  IsBattlePassPay = amount
  if SdkManager:hasTPPay() then
    if apiId == 1 or IsMiniCps(apiId) or apiId == 310 then
      SetPayInfo(payItemName, amount, tradeId, 1)
      getglobal("ChoosePayTypeFrame"):Show()
      return
    end
    payType = 1
  elseif apiId ~= 4 and apiId ~= 5 and apiId ~= 6 and not IsIosPlatform() then
    if GetClientInfo():getImsi() == 0 then
      ShowGameTips(GetS(967), 3)
      return
    elseif GetClientInfo():getImsi() == 1 then
      ShowGameTips(GetS(885), 3)
      return
    end
  end
  if apiId == 126 then
    AccountManager:data_update()
    local default = "2983030041"
    local qid = GetClientInfo():getEnterParam("uid")
    qid = qid or default
    local sign = gFunc_getmd5(itemId .. amount .. qid)
    local exts = {
      amount = amount,
      item_id = itemId,
      sign = sign
    }
    local _, json = pcall(JSON.encode, JSON, exts)
    local encode_exts = ns_http.func.base64_encode(json)
    local url = "http://pay.wan.360.cn/mg_order.html?gkey=mnsj&skey=S1" .. "&exts=" .. encode_exts
    GetClientInfo():go360PayUrl(url)
    self:ReqNewBattlePassRechargeStatus()
    return
  elseif apiId == 122 then
    AccountManager:data_update()
    http_openBrowserUrl(ClientUrl:GetUrlString("HttpPayOrder7k7k", "s=1&uid=") .. GetClientInfo():getEnterParam("userid") .. "&item_pay=" .. amount .. "&item_id=" .. itemId .. "&goodsName=" .. payItemName)
    self:ReqNewBattlePassRechargeStatus()
    return
  elseif apiId == 102 then
    AccountManager:data_update()
    GetClientInfo():SendProductPayInfoToWeGameSDK(tradeId, payItemName, amount)
    local orderstring = GetClientInfo():getEnterParam("order_new")
    ShowLoadingIndicator()
    if orderstring ~= "" then
      AccountManager:wegame_order_new(orderstring)
      for i = 1, 15 do
        if GetClientInfo():WeGamePayWindowShow() then
          while true do
            if GetClientInfo():WeGamePayWindowShow() == false then
              HideLoadingIndicator()
              return
            end
            threadpool:wait(0.1)
          end
        end
        threadpool:wait(1)
      end
      HideLoadingIndicator()
    else
      ShowGameTips("orderstring is nil", 3)
    end
    HideLoadingIndicator()
    return
  elseif apiId == 402 then
    AccountManager:data_update()
    GetClientInfo():SendProductPayInfoToSteam(tradeId, payItemName, amount)
    local orderstring = GetClientInfo():getEnterParam("steam_order_new")
    ShowLoadingIndicator()
    if orderstring ~= "" then
      if AccountManager:steam_order_new(orderstring) then
        for i = 1, 15 do
          if GetClientInfo():SteamTranWindowClose() == true then
            HideLoadingIndicator()
            return
          end
          threadpool:wait(1)
        end
        ShowGameTips(GetS(724), 3)
        SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
      else
        ShowGameTips(GetS(727), 3)
        SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
      end
    else
      ShowGameTips("orderstring is nil", 3)
    end
    HideLoadingIndicator()
    return
  end
  if AccountManager.recharge_retry then
    local ret, miniCoin = AccountManager:recharge_retry()
    if ret ~= 0 then
      Log("AccountManager:recharge_retry() ret code:" .. ret)
      ShowGameTips(GetS(1019))
      return
    elseif miniCoin ~= 0 then
      Log("AccountManager:recharge_retry() miniCoin:" .. miniCoin)
      ShowGameTips(GetS(1018, miniCoin))
      return
    end
  end
  DebugRechargePrint("NewBattlePassPay:BattlePassPayNew start ", payItemName, amount, tradeId, payType, itemId, apiId)
  local ret = self:BattlePassSdkPay(payItemName, amount, tradeId, payType, itemId)
  DebugRechargePrint("NewBattlePassPay:BattlePassPayNew ret =", ret)
  if ret == 0 and apiId == 109 then
    self:ReqNewBattlePassRechargeStatus()
  end
  Log("SdkManager:pay return:" .. tostring(ret))
  if ret == -999 then
    ShowGameTips(GetS(534), 3)
  elseif ret == 0 then
    WaitShowPayMessageBox = 1
  elseif ret == 1001 then
  else
    ShowGameTips(GetS(631), 3)
  end
end

function NewBattlePassPay:BattlePassPayByMiniCoin(itemIndex)
  local titleStr = ""
  local contentStr = ""
  if itemIndex == self.bpCardIndex.BASE_BP_CARD then
    titleStr = GetS(50223)
    contentStr = GetS(50224)
  elseif itemIndex == self.bpCardIndex.BP_AND_LEVEL_UP then
    titleStr = GetS(50225)
    contentStr = GetS(50226)
  elseif itemIndex == self.bpCardIndex.BP_LEVEL_UP then
    titleStr = GetS(50227)
    contentStr = GetS(50228)
  end
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  local needNum = ns_shop_config2.battle_pass_sell.price[itemIndex]
  if needNum == nil then
    DebugRechargePrint("miss config")
    return -1
  end
  DebugRechargePrint("NewBattlePassPay:BattlePassPayByMiniCoin hasNum >= needNum?", hasNum, needNum)
  if hasNum >= needNum then
    if self.buyInProcess then
      DebugRechargePrint("NewBattlePassPay:BattlePassPayByMiniCoin self.buyInProcess:", self.buyInProcess)
      return
    end
    DebugRechargePrint("NewBattlePassPay:BattlePassPayByMiniCoin MessageBoxFrame2:Open", titleStr, contentStr)
    MessageBoxFrame2:Open(6, titleStr, contentStr, function(btn)
      if "right" == btn then
        DebugRechargePrint("MessageBoxFrame2 BattlePassPayByMiniCoin confirm")
        self:DoBattlePassPayByMiniCoin(itemIndex)
      else
        DebugRechargePrint("MessageBoxFrame2 BattlePassPayByMiniCoin cancel")
      end
    end)
  else
    local lackNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    
    local function callback(btnName, cost)
      DebugRechargePrint("NewBattlePassPay:BattlePassPayByMiniCoin NotEnoughMiniCoinCharge", btnName, cost)
      self.chargeMiniCoinPath = true
      NotEnoughMiniCoinCharge(btnName, cost)
    end
    
    DebugRechargePrint("NewBattlePassPay:BattlePassPayByMiniCoin coin not enough", text, GetS(456), lackNum, needNum)
    StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, callback, cost)
    return -1
  end
end

function NewBattlePassPay:DoBattlePassPayByMiniCoin(itemIndex)
  local tradeId = self.tradeId["card" .. tostring(itemIndex)]
  local curItemID = self.itemIds[tradeId]
  local reason = "MiniWorld_BattlePass_buy" .. tostring(itemIndex)
  local apiid = GetClientInfo():getApiId()
  DebugRechargePrint("NewBattlePassPay:DoBattlePassPayByMiniCoin", tradeId, apiid, itemIndex, curItemID, reason)
  self.buyInProcess = true
  self:BuyProcessTimerProtect()
  local code, result, others = AccountManager:requestExchangeBattlePass(apiid, itemIndex, curItemID, reason)
  DebugRechargePrint("NewBattlePassPay:DoBattlePassPayByMiniCoin buy finish:", code, result, others, nil)
  if code == ErrorCode.OK then
    AccountManager:data_update()
    if tradeId == self.tradeId.card1 or tradeId == self.tradeId.card2 or tradeId == self.tradeId.card3 then
      local itemId = self.itemIds[tradeId]
      local itemDef = ItemDefCsv:get(itemId)
      if itemDef then
        ShowGameTipsWithoutFilter(GetS(70013, itemDef.Name))
      else
        ShowGameTipsWithoutFilter(GetS(604))
      end
    end
    GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo(false, true)
    GetInst("NewBattlePassDataManager"):SetPBCardBuySucc(tonumber(tradeId))
    self:ReqBPCardPurchaseState(function()
    end)
    threadpool:wait(1)
    if self.chargeSuccCallBack then
      self.chargeSuccCallBack(tradeId and self.pbCardCfg[tradeId])
      self.chargeSuccCallBack = nil
    end
    SetMiniLobbyMiniCoinNum(AccountManager:getAccountData():getMiniCoin())
  elseif self.chargefailCallBack then
    self.chargefailCallBack(code)
    self.chargefailCallBack = nil
  end
  DebugRechargePrint("NewBattlePassPay:DoBattlePassPayByMiniCoin process finish", code)
  self:BuyProcessTimerProtectStop()
  self.buyInProcess = false
  return code
end

function NewBattlePassPay:BattlePassSdkPay(payItemName, amount, tradeId, payType, itemId)
  print("BattlePassSdkPay", payItemName, amount, tradeId, payType, itemId)
  if SdkManager:check_realname_auth(amount) == false then
    return ErrorCode.FAILED
  end
  print("BattlePassSdkPay")
  if not AccountManager:isLogin() then
    ShowGameTips(GetS(1073), 3)
    return
  end
  if not itemId and self.itemIds[tradeId] then
    itemId = self.itemIds[tradeId]
  end
  itemId = itemId or 0
  local buyType = 1
  local apiId = GetClientInfo():GetAppId()
  local serverNotify = GetServerNotify(payType)
  local ext = {ApiID = apiId}
  local account = SdkManager.account
  if apiId == 21 or apiId == 47 then
    local Prepay_id = SdkManager:setPayExtendParamsToSdk(0)
    local Signature = SdkManager:setPayExtendParamsToSdk(1)
    local strext = SdkManager:setPayExtendParamsToSdk(2)
    ext = {
      Prepay_id = Prepay_id,
      Signature = Signature,
      strext = strext,
      ApiID = apiId
    }
  else
    local Prepay_id, Signature, strext, b
    b, Prepay_id, Signature, strext = GetClientInfo():setPayExtendParamsByQQ(Prepay_id, Signature, strext)
    if b then
      ext = {
        Prepay_id = Prepay_id,
        Signature = Signature,
        strext = strext,
        ApiID = apiId
      }
    end
  end
  ext.battlepass = "item" .. itemId
  local businessCode = self.pbCardCfg[tonumber(tradeId)] and self.pbCardCfg[tonumber(tradeId)].code or ""
  local code, info = AccountManager:remote_call("shopsvr", "order_new", amount, serverNotify, businessCode, ext)
  print("BattlePassSdkPay order_new code", code)
  local Account = account and account.Account
  local Uin = Account and Account.Uin or 0
  local sid = string.format("%d_%d", Uin, threadpool:msec())
  if code ~= ErrorCode.OK then
    return code
  end
  account.order_info = info
  local enableQrPay = false
  if type(SdkManager.isQrPayEnabled) == "function" then
    enableQrPay = SdkManager:isQrPayEnabled()
  end
  if account.second_order_info then
    account.second_order_info = nil
  end
  local second_code, second_info
  if enableQrPay then
    second_code, second_info = AccountManager:remote_call("shopsvr", "order_new", amount, serverNotify, businessCode, ext)
    if second_code == ErrorCode.OK then
      account.second_order_info = second_info
    end
  end
  AccountManager:getAccountData():setPayExtendParamsToServer(0, info.ext.Prepay_id)
  AccountManager:getAccountData():setPayExtendParamsToServer(1, info.ext.Signature)
  AccountManager:getAccountData():setPayExtendParamsToServer(2, info.ext.strext)
  local _, sId = pcall(JSON.encode, JSON, {
    uin = AccountManager:getUin(),
    env = GetIWorldConfig():getGameData("game_env"),
    type = buyType,
    id = itemId,
    ts = os.time()
  })
  print("BattlePassSdkPay sId = " .. sId)
  self.curOrderID = info.order.OrderID
  self.curTradeID = tradeId
  g_payMiniCoinNum = 0
  local ret = SdkManager:payToNew2(info.order.OrderID, payItemName, amount, tradeId, payType, sId)
  print("BattlePassSdkPay", ret)
  return code
end

function NewBattlePassPay:AddGameEvent()
  self.payResultCallback = SubscribeGameEvent(nil, GameEventType.PayResult, function(context)
    NewEventBridgeOldEvent(GameEventType.PayResult, context)
    arg1 = GameEventType.PayResult
    threadpool:work(function()
      self:HandleEvent()
    end)
  end)
end

function NewBattlePassPay:RemoveGameEvent()
  if self.PayResultCallback then
    UnsubscribeGameEvent(nil, GameEventType.PayResult, self.payResultCallback)
  end
end

function NewBattlePassPay:HandleEvent()
  if arg1 == "GIE_PAY_RESULT" then
    if self.chargeMiniCoinPath then
      return
    end
    local eventD = GameEventQue:getCurEvent()
    local result = eventD.body.paydata.result
    local productId = eventD.body.paydata.productId
    local signature = eventD.body.paydata.tradeId
    local apiId = GetClientInfo():GetAppId()
    DebugRechargePrint("NewBattlePassPay:HandleEvent param =", eventD, result, productId, signature, apiId)
    DebugRechargePrint("NewBattlePassPay:HandleEvent result =", result)
    if (apiId == 303 or apiId == 21) and result == 1 and self.curOrderID ~= 0 then
      self:RequestServerCharge(productId, signature)
    end
    local MessageBoxFrame = getglobal("MessageBoxFrame")
    WaitShowPayMessageBox = 0
    if MessageBoxFrame:IsShown() and (MessageBoxFrame:GetClientString() == "\229\133\133\229\128\188\229\174\162\230\136\183\231\171\175\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131" or MessageBoxFrame:GetClientString() == "\229\186\148\231\148\168\229\174\157\230\148\175\228\187\152\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131") then
      MessageBoxFrame:Hide()
    end
    if result == 0 or result == 2 or result == 3 or result == 4 then
      if result == 2 then
        ShowGameTips(GetS(727), 3)
        SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
      elseif result == 3 then
        ShowGameTips(GetS(6569), 3)
      elseif result == 4 then
        ShowGameTips(GetS(6568), 3)
        SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
      end
      AccountManager:getAccountData():notifyServerClearCharge()
      if self.chargefailCallBack then
        self.chargefailCallBack()
        self.chargefailCallBack = nil
      end
    elseif result == 1 then
      DebugRechargePrint("newbattlepasspay:handleevent notifyservercharge start", g_payMiniCoinNum, productId, payTradeId, apiId)
      local re = AccountManager:getAccountData():notifyServerCharge(g_payMiniCoinNum, productId, payTradeId, apiId)
      DebugRechargePrint("newbattlepasspay:handleevent notifyservercharge finish code =", re)
      if re ~= 0 and self.chargefailCallBack then
        self.chargefailCallBack()
        self.chargefailCallBack = nil
      end
      DebugRechargePrint("newbattlepasspay:handleevent notifyservercharge chargefailCallBack finish")
      if re == 0 then
        AccountManager:data_update()
        if payTradeId == self.tradeId.card1 or payTradeId == self.tradeId.card2 or payTradeId == self.tradeId.card3 then
          local itemId = self.itemIds[payTradeId]
          local itemDef = ItemDefCsv:get(itemId)
          if itemDef then
            ShowGameTipsWithoutFilter(GetS(70013, itemDef.Name))
          else
            ShowGameTipsWithoutFilter(GetS(604))
          end
        end
        GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo(false, true)
        GetInst("NewBattlePassDataManager"):SetPBCardBuySucc(tonumber(productId))
        self:ReqBPCardPurchaseState()
        threadpool:wait(1)
        if self.chargeSuccCallBack then
          self.chargeSuccCallBack(self.pbCardCfg[payTradeId])
          self.chargeSuccCallBack = nil
        end
      elseif re == 11 then
        ShowGameTips(GetS(722), 3)
      elseif re == 12 then
        MessageBox(4, GetS(721))
        getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\156\141\229\138\161\229\153\168\233\170\140\232\175\129\229\164\177\232\180\165")
      elseif re == 13 then
        MessageBox(4, c)
        getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188MD5\233\170\140\232\175\129\229\164\177\232\180\165")
      elseif re == ErrorCode.PRECHECK_ORDER_CANCEL then
        ShowGameTips(GetS(266), 3)
        SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
        AccountManager:getAccountData():notifyServerClearCharge()
      elseif GetClientInfo():isMobile() then
        local text = GetS(3138)
        MessageBox(12, text)
        getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\136\144\229\138\159\231\189\145\231\187\156\229\142\159\229\155\160\229\164\177\232\180\165")
      else
        ShowGameTips("\230\154\130\228\184\141\229\143\175\229\133\133\229\128\188", 3)
      end
    end
  end
  DebugRechargePrint("NewBattlePassPay:HandleEvent process finish")
end

function NewBattlePassPay:notifyChargeFinishHandle(re)
  if re ~= 0 and self.chargefailCallBack then
    self.chargefailCallBack()
    self.chargefailCallBack = nil
  end
  DebugRechargePrint("newbattlepasspay:handleevent notifyservercharge chargefailCallBack finish")
  if re == 0 then
    AccountManager:data_update()
    if payTradeId == self.tradeId.card1 or payTradeId == self.tradeId.card2 or payTradeId == self.tradeId.card3 then
      local itemId = self.itemIds[payTradeId]
      local itemDef = ItemDefCsv:get(itemId)
      if itemDef then
        ShowGameTipsWithoutFilter(GetS(70013, itemDef.Name))
      else
        ShowGameTipsWithoutFilter(GetS(604))
      end
    end
    GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo(false, true)
    GetInst("NewBattlePassDataManager"):SetPBCardBuySucc(tonumber(productId))
    self:ReqBPCardPurchaseState()
    threadpool:wait(1)
    if self.chargeSuccCallBack then
      self.chargeSuccCallBack(self.pbCardCfg[payTradeId])
      self.chargeSuccCallBack = nil
    end
  elseif re == 11 then
    ShowGameTips(GetS(722), 3)
  elseif re == 12 then
    MessageBox(4, GetS(721))
    getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\156\141\229\138\161\229\153\168\233\170\140\232\175\129\229\164\177\232\180\165")
  elseif re == 13 then
    MessageBox(4, c)
    getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188MD5\233\170\140\232\175\129\229\164\177\232\180\165")
  elseif re == ErrorCode.PRECHECK_ORDER_CANCEL then
    ShowGameTips(GetS(266), 3)
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
    AccountManager:getAccountData():notifyServerClearCharge()
  elseif GetClientInfo():isMobile() then
    local text = GetS(3138)
    MessageBox(12, text)
    getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\136\144\229\138\159\231\189\145\231\187\156\229\142\159\229\155\160\229\164\177\232\180\165")
  else
    ShowGameTips("\230\154\130\228\184\141\229\143\175\229\133\133\229\128\188", 3)
  end
end

function NewBattlePassPay:RequestServerCharge(responseData, signature)
  local appid = GetClientInfo():GetAppId()
  local url = "http://notice.pay.mini1.cn:802/"
  if appid == 303 then
    url = "http://hwnotice.pay.miniworldgame.com:802/"
  end
  local env = get_game_env()
  local time = os.time()
  local uin = AccountManager:getUin() or get_default_uin()
  local id = self.itemIds[self.curTradeID]
  local token = gFunc_getmd5(env .. id .. self.curOrderID .. time .. "1" .. uin .. "#62608e08adc29a8d6dbc9754e659f125")
  url = url .. "bi_agent_client.php?order=" .. self.curOrderID .. "&uin=" .. uin .. "&id=" .. id .. "&type=1" .. "&ts=" .. time .. "&env=" .. env .. "&token=" .. token .. "&apiid=" .. appid .. "&product_id=" .. gFunc_urlEscape(responseData) .. "&signature=" .. gFunc_urlEscape(signature) .. "&lang=" .. tostring(get_game_lang())
  
  local function BuyCallback(data)
    self.curOrderID = 0
    if data then
      local dataTable = JSON:decode(data)
      if dataTable.ret == "0" then
        ShowGameTips(GetS(604))
      elseif GetClientInfo():isMobile() then
        local text = GetS(3138)
        MessageBox(12, text)
        getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\136\144\229\138\159\231\189\145\231\187\156\229\142\159\229\155\160\229\164\177\232\180\165")
      else
        ShowGameTips("\230\154\130\228\184\141\229\143\175\229\133\133\229\128\188", 3)
      end
    end
  end
  
  ns_http.func.rpc_string_raw(url, BuyCallback, nil, nil, false)
end

function NewBattlePassPay:SetUplevelExp(exp)
  self.upexp = exp or 0
end

function NewBattlePassPay:GetUplevelExp()
  return self.upexp
end

function NewBattlePassPay:ReqNewBattlePassRechargeStatus()
  local curbuyBPCardStatus, curbuyCardAndLevelStatus, curbuyLevelStatus = self:GetBeforeStatusBuyBPCard()
  threadpool:wait(3)
  
  local function func()
    self:ReqBPCardPurchaseState(function()
      local buyBPCardStatus, buyCardAndLevelStatus, buyLevelStatus = self:GetBeforeStatusBuyBPCard()
      if curbuyBPCardStatus or curbuyCardAndLevelStatus then
        if buyLevelStatus then
          self:CloseBPCardBuyStatusThread()
          print("merci buyLevelStatus")
          local itemId = self.itemIds[self.tradeId.card3]
          local itemDef = ItemDefCsv:get(itemId)
          if itemDef then
            ShowGameTipsWithoutFilter(GetS(70013, itemDef.Name))
          else
            ShowGameTipsWithoutFilter(GetS(604))
          end
          AccountManager:data_update()
          GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo()
          GetInst("NewBattlePassDataManager"):SetPBCardBuySucc(tonumber(self.tradeId.card3))
          local getExp = GetInst("NewBattlePassPay"):GetUplevelExp()
          NewBattlePass_AddExpSuccessCallBack(getExp)
          GetInst("UIManager"):Close("NewBPBuyLevel")
        end
      elseif buyCardAndLevelStatus then
        self:CloseBPCardBuyStatusThread()
        print("merci buyCardAndLevelStatus")
        local itemId = self.itemIds[self.tradeId.card2]
        local itemDef = ItemDefCsv:get(itemId)
        if itemDef then
          ShowGameTipsWithoutFilter(GetS(70013, itemDef.Name))
        else
          ShowGameTipsWithoutFilter(GetS(604))
        end
        AccountManager:data_update()
        GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo()
        GetInst("NewBattlePassDataManager"):SetPBCardBuySucc(tonumber(self.tradeId.card2))
        NewBattlePass_BuyBPCardSuccessCallBack()
        GetInst("UIManager"):Open("NewBPBuyLevel")
        GetInst("UIManager"):Close("NewBPBuyCard")
      elseif buyBPCardStatus then
        self:CloseBPCardBuyStatusThread()
        print("merci buyBPCardStatus")
        local itemId = self.itemIds[self.tradeId.card1]
        local itemDef = ItemDefCsv:get(itemId)
        if itemDef then
          ShowGameTipsWithoutFilter(GetS(70013, itemDef.Name))
        else
          ShowGameTipsWithoutFilter(GetS(604))
        end
        AccountManager:data_update()
        GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo()
        GetInst("NewBattlePassDataManager"):SetPBCardBuySucc(tonumber(self.tradeId.card1))
        NewBattlePass_BuyBPCardSuccessCallBack()
        GetInst("UIManager"):Open("NewBPBuyLevel")
        GetInst("UIManager"):Close("NewBPBuyCard")
      end
    end)
  end
  
  self.reqBPCardBuyStatusThread = threadpool:timer(self.ReqBattlePassStatusTime, 3, func, nil)
end

function NewBattlePassPay:CloseBPCardBuyStatusThread()
  if self.reqBPCardBuyStatusThread then
    threadpool:kick(self.reqBPCardBuyStatusThread)
    self.reqBPCardBuyStatusThread = nil
  end
end

function NewBattlePassPay:BuyProcessTimerProtect()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function(dt)
    self.buyInProcess = false
  end, 0, 0, 10, false)
end

function NewBattlePassPay:BuyProcessTimerProtectStop()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function NewBattlePassPay:EnableCashBuy()
  local baseSwitch = 0
  local versionSwitch = 0
  if ns_shop_config2 and ns_shop_config2.battle_pass_sell and ns_shop_config2.battle_pass_sell.sell_method then
    baseSwitch = 0
  else
    baseSwitch = 1
  end
  local EnableMinimunVersion = ns_shop_config2.battle_pass_sell.sell_method_version_min
  if EnableMinimunVersion and 0 < string.len(EnableMinimunVersion) then
    local version_cfg = GetClientInfo():clientVersionFromStr(EnableMinimunVersion)
    if version_cfg then
      local version_now_ = GetClientInfo():clientVersion()
      if version_cfg <= version_now_ then
        versionSwitch = 1
      end
    end
  end
  if 2 <= baseSwitch + versionSwitch then
    return false
  else
    return true
  end
end
