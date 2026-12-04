local GiftDirectBuyProductId = {
  "minicoin_15"
}
EnableShopSkinPartDownload = true
EnableShopCustomSkinLibClearARPic = true
local ShopIsInited = false

function GetShopIsInited()
  return ShopIsInited
end

function SetShopIsInited(enable)
  ShopIsInited = enable
  if not enable then
    GetInst("ShopDataManager"):onInit()
  end
end

function ShopInit()
  if not GetShopIsInited() then
    setkv("Lobby_ReqConfig", true)
    SetShopIsInited(true)
    GetInst("ShopConfig"):InitCfg()
    GetInst("ShopDataManager"):InitData()
    GetInst("ShopService"):DownloadSkinProductShopPic()
    GetInst("ShopService"):DownloadCommendRollingPic()
    GetInst("ShopService"):DownloadSkinPartRes(true)
    GetInst("ShopService"):ReqOwnedPartInfo()
    GetInst("ShopService"):ReqUserLuckyVal()
    GetInst("ShopService"):ReqAllWeaponSkin()
    threadpool:work(function()
      GetInst("ShopService"):UpARTextureInfo(AccountManager:getUin())
      if if_show_shop_subTabGashapon() then
        threadpool:wait(5)
        GetInst("ShopService"):DownloadGashaponExchengeShopPic()
      end
    end)
    if if_show_shop_subTabGashapon() then
      GetInst("GashponManger"):ReqWealFareLotteryInfo()
    end
    _G.ShopInterface_miniCoinBuying = false
    _G.ShopInterface_googlePayParam = {}
    if ShopInterface_AddGameEvent then
      ShopInterface_AddGameEvent()
    end
  end
  print("ShopInit haiwai ext")
end

function ShopInterface_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PayResult, function(context)
    NewEventBridgeOldEvent(GameEventType.PayResult, context)
    arg1 = GameEventType.PayResult
    threadpool:work(function()
      ShopInterface_OnEvent()
    end)
  end)
  GetInst("eventMgr"):register(EnumGameEvent.Player_Seat_Info_Refresh, function()
    ClientGetRoleAvatarInfo(AccountManager:getUin(), gb_currentWearSeatId)
  end)
end

local enableRechargeTips = false

local function ShowGameTips(...)
  local bpViewCanShowTips = false
  local NewBattlePassCtrl = GetInst("UIManager"):GetCtrl("NewBattlePass")
  if NewBattlePassCtrl and NewBattlePassCtrl.view.root:IsShown() then
    bpViewCanShowTips = true
  end
  if GetNewBpABResult() and GetInst("MiniUIManager"):IsShown("MiniUIBattlePassCtrl") then
    bpViewCanShowTips = true
  end
  if not enableRechargeTips and not bpViewCanShowTips then
    return
  end
  _G.ShowGameTips(...)
end

local function MessageBox(showType, ...)
  if not enableRechargeTips and showType ~= 22 then
    return
  end
  _G.MessageBox(showType, ...)
end

function ShopInterface_OnEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if arg1 == "GIE_PAY_RESULT" then
    local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
    DebugRechargePrint("ShopInterface_OnEvent shopRechargeCtrl", shopRechargeCtrl)
    if shopRechargeCtrl and shopRechargeCtrl.activeBuyMiniCoinOnce then
      enableRechargeTips = true
      shopRechargeCtrl:SetWaitShowPayMessageBox(0)
    end
    local MessageBoxFrame = getglobal("MessageBoxFrame")
    if MessageBoxFrame:IsShown() and (MessageBoxFrame:GetClientString() == "\229\133\133\229\128\188\229\174\162\230\136\183\231\171\175\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131" or MessageBoxFrame:GetClientString() == "\229\186\148\231\148\168\229\174\157\230\148\175\228\187\152\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131") then
      MessageBoxFrame:Hide()
    end
    local ge = GameEventQue:getCurEvent()
    local result = ge.body.paydata.result
    payProductId = ge.body.paydata.productId
    payTradeId = ge.body.paydata.tradeId
    payDetail = ge.body.paydata.detail
    DebugRechargePrint("testGooglePay shopinterfaceext result,payProductId,payTradeId,payDetail = ", result, payProductId, payTradeId, payDetail)
    local account = SdkManager.account
    local internalOrderID = account and account.order_info and account.order_info.order and account.order_info.order.OrderID
    local techReportTable = {
      payProductId = payProductId,
      payTradeId = payTradeId,
      payDetail = payDetail,
      internalOrderID = internalOrderID,
      resultCode = result
    }
    GetInst("blackboardMgr"):write_update(GameEnum.eBlackboardKey.eShopPurchaseInfo, {cid = internalOrderID})
    DebugRechargePrint("ShopInterface_OnEvent paydata ==", result, payProductId, payTradeId)
    if GetInst("ShopDataManager"):FindMiniCoinSubscriptionProductID(payProductId) then
      DebugRechargePrint("ShopInterface_OnEvent MiniCoinSubs path ")
      techReportTable.detail = "FindMiniCoinSubscriptionProductID"
      local isOK = result == 1 and ETechRecordCode.OK or ETechRecordCode.SDK_ERROR
      TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_SDK_Process, isOK, techReportTable)
      if getglobal("ShopRecharge"):IsShown() then
        local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
        if result == 1 then
          standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Buy", "purchase_succeed")
          StoreMsgBox(9, GetS(70638), GetS(70637), -4)
          if shopRechargeCtrl then
            shopRechargeCtrl:ReqSubscriptionStatus()
            local standReportData = GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eShopPurchaseInfo)
            standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "purchase_succeed", {
              standby1 = shopRechargeCtrl.define.miniCoinSubscribeAmount,
              standby2 = 1,
              standby3 = standReportData.standby3,
              cid = standReportData.cid
            })
            GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eShopPurchaseInfo)
          end
        else
          standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Buy", "purchase_failed")
          MessageBox(4, GetS(266) .. "(" .. tostring(result) .. ")", nil, nil, true)
          if shopRechargeCtrl then
            standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "purchase_failed", {
              standby1 = shopRechargeCtrl.define.miniCoinSubscribeAmount,
              standby2 = 1
            })
          end
        end
      end
    else
      DebugRechargePrint("ShopInterface_OnEvent not MiniCoinSubs path ")
      if result == 0 or result == 2 or result == 3 or result == 4 then
        TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_SDK_Process, ETechRecordCode.SDK_ERROR, techReportTable)
        g_payMiniCoinNum = 0
        payProductId = "0"
        payTradeId = "0"
        curPayMode = 0
        if result == 2 then
          ShowGameTips(GetS(727), 3)
          SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
        elseif result == 3 then
          local apiId = GetClientInfo():getApiId()
          if apiId == 310 or apiId == 410 or apiId == 411 then
            local cur_lang = get_game_lang()
            if cur_lang == 3 or cur_lang == 10 then
            elseif cur_lang == 0 then
            end
          else
            ShowGameTips(GetS(6569), 3)
          end
        elseif result == 4 then
          ShowGameTips(GetS(6568), 3)
        else
          DebugRechargePrint("ShopInterface_OnEvent sdk pay error code == " .. tostring(result))
          ShowGameTips(GetS(266) .. "(" .. tostring(result) .. ")", 3)
        end
        DebugRechargePrint("ShopInterface_OnEvent try notifyserverclearcharge ")
        AccountManager:getAccountData():notifyServerClearCharge()
      elseif result == 1 then
        DebugRechargePrint("ShopInterface_OnEvent try notifyservercharge g_payMiniCoinNum = ", g_payMiniCoinNum)
        techReportTable.payMiniCoinNum = g_payMiniCoinNum
        techReportTable.miniCoinBuying = tostring(miniCoinBuying)
        TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_SDK_Process, ETechRecordCode.OK, techReportTable)
        if not ShopInterface_miniCoinBuying then
          g_payMiniCoinNum = 10
        end
        if GetIsGiftProductId(payProductId) then
          local isInShopGiftFrame = getglobal("ShopGiftLotteryGiftFrame"):IsShown()
          DebugRechargePrint("testGooglePay pay result success isInShopGiftFrame:", isInShopGiftFrame)
          if not isInShopGiftFrame then
            local function callback(ret_data)
              DebugRechargePrint("testGooglePay ShopInterfaceExt NotifyGiftServerCharge ret_data = ", ret_data)
              
              local isLimitPurcharse = ret_data.limitation
              if isLimitPurcharse then
                GetInst("ShopService"):UpdateLimigGiftIds(ret_data.gift_id)
              end
              local param = {
                isShow = true,
                awardData = ret_data.items
              }
              GetInst("UIManager"):Open("ShopLotteryGift", param)
            end
            
            NotifyGiftServerCharge(payProductId, callback)
          end
        else
          local apiId = GetClientInfo():getApiId()
          if 0 < g_payMiniCoinNum or IsIosPlatform() then
            NotifyServerCharge()
          end
        end
      elseif result == 5 then
        DebugRechargePrint("ShopInterface_OnEvent GoogleOrderQuery finish, No unconsume", ShopInterface_miniCoinBuying)
        TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_SDK_Process, ETechRecordCode.GOOGLE_SUPPLEMENT, techReportTable)
        if ShopInterface_miniCoinBuying then
          DebugRechargePrint("ShopInterface_OnEvent try SdkPay", ShopInterface_googlePayParam)
          DebugRechargePrint("ShopInterface_OnEvent try SdkPay", ShopInterface_googlePayParam.name, ShopInterface_googlePayParam.money, ShopInterface_googlePayParam.tradeid, ShopInterface_googlePayParam.payType)
          if ShopInterface_googlePayParam.isBuyingGift then
            GiftDirectBuy(ShopInterface_googlePayParam.name, ShopInterface_googlePayParam.money, ShopInterface_googlePayParam.tradeid, ShopInterface_googlePayParam.payType, ShopInterface_googlePayParam.realId, ShopInterface_googlePayParam.giftId)
            ShopInterface_googlePayParam.isBuyingGift = false
          else
            SdkPay(ShopInterface_googlePayParam.name, ShopInterface_googlePayParam.money, ShopInterface_googlePayParam.tradeid, ShopInterface_googlePayParam.payType)
          end
          ShopInterface_miniCoinBuying = false
        else
          AccountManager:getAccountData():notifyServerClearCharge()
        end
      elseif result == 6 then
        DebugRechargePrint("ShopInterface_OnEvent GoogleOrderQuery finish, No unconsume && order not your.")
        TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_SDK_Process, ETechRecordCode.GOOGLE_SUPPLEMENT, techReportTable)
        AccountManager:getAccountData():notifyServerClearCharge()
        local tipsStr = GetS(50588)
        MessageBox(4, tipsStr, nil, nil, true)
      elseif result == 7 then
        ShowGameTips(GetS(55083))
        TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_SDK_Process, ETechRecordCode.Undifined_Error, techReportTable)
      else
        TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_SDK_Process, ETechRecordCode.SDK_ERROR, techReportTable)
        MessageBox(4, GetS(266) .. "(" .. tostring(result) .. ")", nil, nil, true)
      end
    end
  end
end

function NotifyChargeStateToChannel(productId)
  if not GetClientInfo():isAndroid() then
    return
  end
  if GetClientInfo():isAndroid() and GetClientInfo():getApiId() == GameEnum.eGameApiId.eHonor then
    local filePath = "org/appplay/lib/ClientMethodCommonApi"
    local method = "notifyChargeStateToChannel"
    local code = InvocationBuilder():setClassName(filePath):setMethodName(method):setSignature("(Ljava/lang/String;)V"):addString(productId):build():invokeStatic()
  end
end

function AnalysisProductID(productId)
  if GetClientInfo():isAndroid() and GetClientInfo():getApiId() == GameEnum.eGameApiId.eHonor then
    local ok, productInfo = pcall(JSON.decode, JSON, productId)
    if productInfo and productInfo.developerPayload then
      local ok, developerStr = pcall(JSON.decode, JSON, productInfo.developerPayload)
      local orderInfo = {
        order = {
          OrderID = developerStr.orderId
        }
      }
      return orderInfo
    end
  end
  return nil
end

function NotifyServerCharge()
  local apiId = GetClientInfo():getApiId()
  DebugRechargePrint("notifyservercharge start ", g_payMiniCoinNum, payProductId, payTradeId, apiId)
  if CheckIsGoogleBilling40Enable() then
    RemakeGPInternalOrderID()
  end
  TechRecordUtils.RecordReq("22", ETechRecordType.App_Pay_Notify_Deliver_Goods)
  local result, reason = AccountManager:getAccountData():notifyServerCharge(g_payMiniCoinNum, payProductId, payTradeId, apiId, AnalysisProductID(payProductId))
  DebugRechargePrint("notifyservercharge result == ", tostring(result))
  local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
  if shopRechargeCtrl then
    shopRechargeCtrl:UpdateFirstRechargeStatus(result)
    DebugRechargePrint("notifyservercharge UpdateFirstRechargeStatus finish ")
  end
  local account = SdkManager.account
  local internalOrderID = account and account.order_info and account.order_info.order and account.order_info.order.OrderID
  local socketState = AccountManager.conn and AccountManager.conn.state
  local techReportDetail = {
    detail = reason,
    payTradeId = payTradeId,
    internalOrderID = internalOrderID,
    socketState = socketState
  }
  if result == 0 then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, ETechRecordCode.OK, techReportDetail)
    AccountManager:data_update()
    ShowGameTips(GetS(604))
    if GetInst("UIManager"):GetCtrl("ShopRecharge") then
      GetInst("UIManager"):GetCtrl("ShopRecharge"):Refresh()
    else
      GetInst("UIManager"):Open("ShopRecharge")
      GetInst("UIManager"):Close("ShopRecharge")
    end
    DebugRechargePrint("NotifyServerCharge OK, try GoogleOrderConsume")
    if CheckIsGoogleBilling40Enable and CheckIsGoogleBilling40Enable() and GoogleOrderConsume then
      local productId = GetGPProductIdBySDKData(payProductId)
      GoogleOrderConsume(productId)
    else
      NotifyChargeStateToChannel(payProductId)
    end
    g_payMiniCoinNum = 0
    payProductId = "0"
    payTradeId = "0"
    curPayMode = 0
    ActivityMainCtrl:RequestWelfareRewardData()
  elseif result == 11 then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    ShowGameTips(GetS(722), 3)
    ServerChargeWait = true
    ServerChargeWaitTime = 0
    ShowLoadLoopFrame(true, "file:ShopRechargeCtrl -- func:NotifyServerCharge")
  elseif result == 12 then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    MessageBox(4, GetS(721))
    getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\156\141\229\138\161\229\153\168\233\170\140\232\175\129\229\164\177\232\180\165")
    g_payMiniCoinNum = 0
    payProductId = "0"
    payTradeId = "0"
    curPayMode = 0
  elseif result == 13 then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    MessageBox(4, GetS(725))
    getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188MD5\233\170\140\232\175\129\229\164\177\232\180\165")
  elseif result == ErrorCode.PRECHECK_ORDER_CANCEL then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    g_payMiniCoinNum = 0
    payProductId = "0"
    payTradeId = "0"
    curPayMode = 0
    ShowGameTips(GetS(266), 3)
    AccountManager:getAccountData():notifyServerClearCharge()
  else
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    if CheckIsGoogleBilling40Enable() and not enableRechargeTips then
      AccountManager:getAccountData():notifyServerClearCharge()
    end
    if GetClientInfo():isMobile() then
      local text = GetS(3138)
      MessageBox(12, text .. "(" .. tostring(result) .. ")")
      getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\136\144\229\138\159\231\189\145\231\187\156\229\142\159\229\155\160\229\164\177\232\180\165")
    else
      ShowGameTips("\230\154\130\228\184\141\229\143\175\229\133\133\229\128\188", 3)
    end
  end
  DebugRechargePrint("notifyservercharge ShowGameTips finish ")
end

function RequestOneServerCharge()
  if getglobal("LoadLoopFrame"):IsShown() then
    ShowLoadLoopFrame(false)
  end
  if not AccountManager:getAccountData():isPaying() then
    return
  end
  TechRecordUtils.RecordReq("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, {
    detail = "retry notifyServerCharge"
  })
  local result, reason = AccountManager:getAccountData():notifyServerCharge(g_payMiniCoinNum, payProductId, payTradeId, GetClientInfo():getApiId())
  local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
  if shopRechargeCtrl then
    shopRechargeCtrl:UpdateFirstRechargeStatus(result)
  end
  local account = SdkManager.account
  local internalOrderID = account and account.order_info and account.order_info.order and account.order_info.order.OrderID
  local techReportDetail = {
    detail = reason,
    payTradeId = payTradeId,
    internalOrderID = internalOrderID,
    socketState = socketState
  }
  GetClientInfo():clientLog("ChongZhi result:" .. result)
  if result == 0 then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, ETechRecordCode.OK, techReportDetail)
    ShowGameTips(GetS(604))
    if GetInst("UIManager"):GetCtrl("ShopRecharge") then
      GetInst("UIManager"):GetCtrl("ShopRecharge"):Refresh()
    else
      GetInst("UIManager"):Open("ShopRecharge")
      GetInst("UIManager"):Close("ShopRecharge")
    end
    DebugRechargePrint("NotifyServerCharge OK, try GoogleOrderConsume")
    if CheckIsGoogleBilling40Enable and CheckIsGoogleBilling40Enable() and GoogleOrderConsume then
      local productId = GetGPProductIdBySDKData(payProductId)
      GoogleOrderConsume(productId)
    end
    g_payMiniCoinNum = 0
    payProductId = "0"
    payTradeId = "0"
    curPayMode = 0
  elseif result == 11 then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    MessageBox(12, GetS(724))
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
    getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\156\141\229\138\161\229\153\168\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131")
  elseif result == 12 then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    MessageBox(4, GetS(721))
    getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\156\141\229\138\161\229\153\168\233\170\140\232\175\129\229\164\177\232\180\165")
    g_payMiniCoinNum = 0
    payProductId = "0"
    payTradeId = "0"
  elseif result == 13 then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    MessageBox(4, GetS(725))
    getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188MD5\233\170\140\232\175\129\229\164\177\232\180\165")
  elseif result == ErrorCode.PRECHECK_ORDER_CANCEL then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    g_payMiniCoinNum = 0
    payProductId = "0"
    payTradeId = "0"
    curPayMode = 0
    ShowGameTips(GetS(266), 3)
    AccountManager:getAccountData():notifyServerClearCharge()
  else
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Notify_Deliver_Goods, result, techReportDetail)
    if result == ErrorCode.PAY_VERIFY_FAILED then
      AccountManager:getAccountData():notifyServerClearCharge()
    end
    local text = GetS(3138)
    if GetClientInfo():getApiId() == 21 then
      text = GetS(724)
      SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
    end
    MessageBox(12, text .. "(" .. tostring(result) .. ")")
    getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\230\136\144\229\138\159\231\189\145\231\187\156\229\142\159\229\155\160\229\164\177\232\180\165")
  end
end

function Recharge_Force_Retry_Btn_Click()
  DebugRechargePrint("Recharge_Force_Retry_Btn_Click")
  local allMiniCoin = ""
  local num = DefMgr:getMiniCoinNum()
  for i = 1, num do
    local miniCoinDef = DefMgr:getMiniCoinDefByIndex(i - 1)
    allMiniCoin = allMiniCoin .. tostring(miniCoinDef.ID)
    if i < num then
      allMiniCoin = allMiniCoin .. "|"
    end
  end
  allMiniCoin = allMiniCoin .. "|20"
  allMiniCoin = allMiniCoin .. "|15"
  DebugRechargePrint("testGooglePay Recharge_Force_Retry_Btn_Click productId = ", allMiniCoin)
  GoogleNewPay(allMiniCoin)
  DebugRechargePrint("Recharge_Force_Retry_Btn_Click finish")
end

function Recharge_Force_Retry_Btn_Click()
  DebugRechargePrint("Recharge_Force_Retry_Btn_Click")
  local allMiniCoin = ""
  local num = DefMgr:getMiniCoinNum()
  for i = 1, num do
    local miniCoinDef = DefMgr:getMiniCoinDefByIndex(i - 1)
    allMiniCoin = allMiniCoin .. tostring(miniCoinDef.ID)
    if i < num then
      allMiniCoin = allMiniCoin .. "|"
    end
  end
  allMiniCoin = allMiniCoin .. "|20"
  allMiniCoin = allMiniCoin .. "|15"
  DebugRechargePrint("testGooglePay Recharge_Force_Retry_Btn_Click productId = ", allMiniCoin)
  GoogleNewPay(allMiniCoin)
  DebugRechargePrint("Recharge_Force_Retry_Btn_Click finish")
end

function GoogleNewPay(productId)
  DebugRechargePrint("GoogleNewPay start productId =", productId)
  if not GetClientInfo():isAndroid() then
    return
  end
  productId = tostring(productId)
  InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("GoogleOrderQuery"):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):addString(productId):addString(tostring(AccountManager:getUin())):build():invokeStatic()
  DebugRechargePrint("GoogleNewPay finish")
end

function GoogleOrderConsume(productId)
  DebugRechargePrint("GoogleOrderConsume start productId =", productId)
  if not productId then
    return
  end
  if not GetClientInfo():isAndroid() then
    return
  end
  productId = tostring(productId)
  InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("GoogleOrderConsume"):setSignature("(Ljava/lang/String;)V"):addString(productId):build():invokeStatic()
  DebugRechargePrint("GoogleOrderConsume finish")
end

function CheckIsGoogleBilling40Enable()
  DebugRechargePrint("CheckIsGoogleBilling40Enable check start")
  if _G.googlePlay40Enable ~= nil then
    DebugRechargePrint("CheckIsGoogleBilling40Enable _G.googlePlay40Enable", _G.googlePlay40Enable)
    return _G.googlePlay40Enable
  end
  local apiId = GetClientInfo():getApiId()
  local isGooglePay = false
  if GetClientInfo():isAndroid() then
    isGooglePay = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("isGooglePay"):setSignature("()Z"):build():invokeStatic():getBoolean()
  end
  if not isGooglePay then
    DebugRechargePrint("CheckIsGoogleBilling40Enable Not Enable 1")
    _G.googlePlay40Enable = false
    return false
  end
  local EnableNewProcess = IModuleConf:getBool(false, "GOOGLE_40_SDK.EnableNewProcess")
  if EnableNewProcess ~= true then
    DebugRechargePrint("CheckIsGoogleBilling40Enable Not Enable 2")
    _G.googlePlay40Enable = false
    return false
  end
  local EnableMinimunVersion = IModuleConf:getString("", "GOOGLE_40_SDK.EnableMinimunVersion")
  if string.len(EnableMinimunVersion) > 0 then
    local version_base_ = GetClientInfo():clientVersionFromStr(EnableMinimunVersion)
    if version_base_ then
      local version_now_ = GetClientInfo():GetClientVersion()
      if version_base_ > version_now_ then
        DebugRechargePrint("CheckIsGoogleBilling40Enable Not Enable 3")
        _G.googlePlay40Enable = false
        return false
      end
    end
  end
  DebugRechargePrint("CheckIsGoogleBilling40Enable OK")
  _G.googlePlay40Enable = true
  return true
end

function RemakeGPInternalOrderID()
  local remakeOK = false
  local GP_OrderInfo = json2table(payProductId)
  DebugRechargePrint("RemakeGPInternalOrderID type ", type(GP_OrderInfo))
  if type(GP_OrderInfo) == "table" then
    local account = AccountManager.account
    account.order_info = {
      order = {
        OrderID = GP_OrderInfo.obfuscatedProfileId
      }
    }
    DebugRechargePrint("RemakeGPInternalOrderID obfuscatedProfileId ", GP_OrderInfo.obfuscatedProfileId)
    if GP_OrderInfo.obfuscatedProfileId ~= nil then
      remakeOK = true
    end
  end
  DebugRechargePrint("RemakeGPInternalOrderID remakeOK ", remakeOK)
  if not remakeOK and type(GP_OrderInfo) == "table" then
    local account = AccountManager.account
    local developerPayload = GP_OrderInfo.developerPayload
    DebugRechargePrint("RemakeGPInternalOrderID developerPayload ", developerPayload)
    if developerPayload then
      local dataTable = string.split(developerPayload, ":")
      DebugRechargePrint("RemakeGPInternalOrderID #dataTable", #dataTable)
      if #dataTable == 4 then
        account.order_info = {
          order = {
            OrderID = dataTable[4]
          }
        }
        DebugRechargePrint("notifyservercharge developerPayload data[4] ", dataTable[4])
        if dataTable[4] then
          remakeOK = true
        end
      end
    end
  end
  return remakeOK
end

function GetGPProductIdBySDKData(payProductData)
  local GP_OrderInfo = json2table(payProductData)
  DebugRechargePrint("GetGPProductIdBySDKData type ", type(GP_OrderInfo))
  if type(GP_OrderInfo) == "table" then
    DebugRechargePrint("GetGPProductIdBySDKData obfuscatedProfileId ", GP_OrderInfo.obfuscatedProfileId)
    return GP_OrderInfo.productId
  end
  return nil
end

function DebugRechargePrint(text, ...)
  do return end
  if get_game_env() ~= 11 then
    return
  end
  local m = ""
  local paramCount = select("#", ...)
  for i = 1, paramCount do
    local v = select(i, ...)
    if type(v) == "table" then
      local ss = table.tostring and table.tostring(v) or tostring(v)
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    else
      local ss = tostring(v)
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    end
  end
  print("debug_recharge>> " .. text, m)
  if GetClientInfo():isAndroid() then
    MiniLog("testGooglePay debug_recharge>> " .. text, m)
  end
end

function GetIsGiftProductId(productData)
  local productId = 0
  if type(productData) == "string" then
    local ok, ret = pcall(JSON.decode, JSON, productData)
    if ok and ret then
      if type(ret) == "table" then
        productId = ret.productId
      else
        print("[GetIsGiftProductId]invlaid ret=", ret)
      end
    end
  end
  if type(productData) == "table" then
    productId = productData.productId
  end
  for k, v in pairs(GiftDirectBuyProductId) do
    if v == productId then
      return true
    end
  end
  return false
end

function NotifyGiftServerCharge(productData, callback)
  DebugRechargePrint("testGooglePay NotifyGiftServerCharge productData = ", productData)
  if not productData then
    return
  end
  productData = json2table(productData)
  print("NotifyGiftServerCharge productData table = ", productData)
  local googleOrderId = productData.orderId
  local productId = productData.productId
  local gift_Id = ""
  local uin = productData.obfuscatedAccountId
  local order_id = productData.obfuscatedProfileId
  DebugRechargePrint("NotifyGiftServerCharge,order_id,uin = ", order_id, uin)
  
  local function buySuccCallback(ret)
    if not ret then
      return
    end
    DebugRechargePrint("testGooglePay NotifyGiftServerCharge succ data = ", ret)
    if CheckIsGoogleBilling40Enable and CheckIsGoogleBilling40Enable() and GoogleOrderConsume then
      GoogleOrderConsume(productId)
      DebugRechargePrint("NotifyGiftServerCharge GoogleOrderConsume productId:", productId)
    else
      NotifyChargeStateToChannel(productId)
    end
    if ret.gift_id and ret.lucky_value then
      GetInst("ShopDataManager"):UpdateUserLotteryGiftLucky(ret.gift_id, ret.lucky_value)
      DebugRechargePrint("NotifyGiftServerCharge UpdateUserLotteryGiftLucky giftID,luckValue:", ret.gift_id, ret.lucky_value)
    end
    if callback then
      callback(ret)
    end
  end
  
  local function buyFailCallback(code, msg)
    DebugRechargePrint("testGooglePay NotifyGiftServerCharge fail code,msg = ", code, msg)
  end
  
  DebugRechargePrint("testGooglePay todo request gift server to send gift.")
  DebugRechargePrint("testGooglePay ReqShopDirectBuySendProp order_id = ", order_id)
  DebugRechargePrint("testGooglePay ReqShopDirectBuySendProp googleOrderId = ", googleOrderId)
  GetInst("ShopService"):ReqShopDirectBuySendProp(order_id, googleOrderId, productData, buySuccCallback, buyFailCallback)
  ShopInterface_googlePayParam.innerOrderId = nil
end

function GiftDirectBuy(payItemName, money, tradeid, type, realId, giftId)
  DebugRechargePrint("testGooglePay GiftDirectBuy param = ", payItemName, money, tradeid, type)
  if not AccountManager:isLogin() then
    ShowGameTips(GetS(1073), 3)
    return
  end
  
  local function succCallback(data)
    DebugRechargePrint("GiftDirectBuy succCallback data = ", data)
    local sId = AccountManager:getUin()
    DebugRechargePrint("giftDirectBuy sId = ", sId)
    ShopInterface_googlePayParam.innerOrderId = data.order_id
    local ret = SdkManager:payToNew2(data.order_id, payItemName, money, data.product_id, type, sId)
    DebugRechargePrint("shopinterfaceExt payToNew2 ret = ", ret)
    return ret
  end
  
  local function failCallback(code, msg)
    DebugRechargePrint("GiftDirectBuy - failCallback code, msg = ", code, msg)
  end
  
  GetInst("ShopService"):ReqShopDirectBuyGiftOrder(giftId, succCallback, failCallback)
end

function ShopReset()
  GetInst("ShopDataManager"):InitSkinSeatInfos()
  GetInst("ShopDataManager"):InitSkinPartDefs()
  GetInst("ShopDataManager"):ClearSkinPartServerData()
  GetInst("ShopDataManager"):InitAvatarVIP()
  local ShopServiceInst = GetInst("ShopService")
  ShopServiceInst:ReqOwnedPartInfo()
  EnableShopCustomSkinLibClearARPic = true
  ShopServiceInst:UpARTextureInfo(AccountManager:getUin())
  ShopServiceInst:ReSetFirstUpLoadArCount()
  ShopServiceInst:ReqAllWeaponSkin()
  GetInst("ShopService"):ReqUserLuckyVal()
  GetInst("ShopConfig"):ResetCfg()
  local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  if shopCtrl then
    shopCtrl:ClearCache()
  end
  GetInst("ShopDataManager"):SetSubscriptionStatus()
end

function ShopClear()
  GetInst("ShopDataManager"):ClearWishList()
  GetInst("ShopDataManager"):ClearSkinPartServerData()
  EnableShopCustomSkinLibClearARPic = true
  local ShopServiceInst = GetInst("ShopService")
  ShopServiceInst:ReSetFirstUpLoadArCount()
  local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  if shopCtrl then
    shopCtrl:ClearCache()
  end
  GetInst("ShopDataManager"):SetSubscriptionStatus()
  GetInst("GashponManger"):ReqWealFareLotteryInfo()
end

function ShopSkinLibListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopSkinLib"):UpdateSkinCell(index)
end

function ShopSkinLibListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopSkinLib"):GetSkinCellCount()
end

function ShopSkinLibListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopSkinLib"):GetSkinCellSize(index)
end

function ShopSkinLibListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopCustomSkinLibPage1PartListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):UpdatePartCell(index)
end

function ShopCustomSkinLibPage1PartListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):GetPartCellCount()
end

function ShopCustomSkinLibPage1PartListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):GetPartCellSize(index)
end

function ShopCustomSkinLibPage1PartListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopCustomSkinLibPage2SkinListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):UpdateSkinCell(index)
end

function ShopCustomSkinLibPage2SkinListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):GetSkinCellCount()
end

function ShopCustomSkinLibPage2SkinListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):GetSkinCellSize(index)
end

function ShopCustomSkinLibPage2SkinListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopMountsRightBoxListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopMounts"):UpdateMountsCell(index)
end

function ShopMountsRightBoxListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopMounts"):GetMountsCellCount()
end

function ShopMountsRightBoxListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopMounts"):GetMountsCellSize(index)
end

function ShopMountsRightBoxListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopWarehouseBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopWarehouse"):UpdateWarehouseCell(index)
end

function ShopWarehouseBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopWarehouse"):GetWarehouseCellCount()
end

function ShopWarehouseBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopWarehouse"):GetWarehouseCellSize(index)
end

function ShopWarehouseBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopRoleRightBoxListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopRole"):UpdateRoleCell(index)
end

function ShopRoleRightBoxListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopRole"):GetRoleCellCount()
end

function ShopRoleRightBoxListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopRole"):GetRoleCellSize(index)
end

function ShopRoleRightBoxListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopCustomSkinEditRightPanelPage1PartListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit"):UpdatePartCell(index)
end

function ShopCustomSkinEditRightPanelPage1PartListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit"):GetPartCellCount()
end

function ShopCustomSkinEditRightPanelPage1PartListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit"):GetPartCellSize(index)
end

function ShopCustomSkinEditRightPanelPage1PartListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopFragMentListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopFragMent"):UpdatePartCell(tableView, index)
end

function ShopFragMentListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopFragMent"):GetPartCellCount()
end

function ShopFragMentListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopFragMent"):GetPartCellSize(index)
end

function ShopFragMentListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopAwardPreviewListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopPrizeDraw"):tableCellAtIndex(tableView, index)
end

function ShopAwardPreviewListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopPrizeDraw"):numberOfCellsInTableView(tableView)
end

function ShopAwardPreviewListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopPrizeDraw"):tableCellSizeForIndex(tableView, index)
end

function ShopAwardPreviewListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopPrizeDrawAvatarDescFrameList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopPrizeDraw"):UpdateAvatarCell(tableView, index)
end

function ShopPrizeDrawAvatarDescFrameList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopPrizeDraw"):GetAvatarCellCount()
end

function ShopPrizeDrawAvatarDescFrameList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopPrizeDraw"):GatAvatarCellSize(index)
end

function ShopPrizeDrawAvatarDescFrameList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopLotteryGiftList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopLotteryGift"):ShopLotteryGiftAwardUpdateCell(tableView, index)
end

function ShopLotteryGiftList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopLotteryGift"):ShopLotteryGiftAwardCount()
end

function ShopLotteryGiftList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopLotteryGift"):ShopLotteryGiftAwardCellSize(index)
end

function ShopLotteryGiftList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopAdvertLotteryChooseRewardFrameListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):UpdateChooseRewardFrameCell(tableView, index)
end

function ShopAdvertLotteryChooseRewardFrameListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):GetChooseRewardFrameCellCount(tableView)
end

function ShopAdvertLotteryChooseRewardFrameListView_tableCellSizeForIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdvertLottery")
  return ctrl:GetChooseRewardFrameCellSize(tableView, index)
end

function ShopAdvertLotteryChooseRewardFrameListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopAdvertLotteryChooseRewardFrameListView_tableCellTouched(tableview, cell)
  GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):OnChooseRewardFrameItemClicked(cell)
end

function ShopRechargeListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopRecharge"):ShopRecharge_TableCellAtIndex(tableView, index)
end

function ShopRechargeListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopRecharge"):ShopRecharge_NumberOfCellsInTableView(tableView)
end

function ShopRechargeListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopRecharge"):ShopRecharge_TableCellSizeForIndex(tableView, index)
end

function ShopRechargeListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopWeaponPage1PartListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopWeapon"):UpdateWeaponCell(index)
end

function ShopWeaponPage1PartListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopWeapon"):GetWeaponCellCount()
end

function ShopWeaponPage1PartListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopWeapon"):GetWeaponCellSize(index)
end

function ShopWeaponPage1PartListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopWeaponPage2ListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopWeapon"):UpdateOwnedWeaponCell(index)
end

function ShopWeaponPage2ListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopWeapon"):GetOwnedWeaponCellCount()
end

function ShopWeaponPage2ListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopWeapon"):GetOwnedWeaponCellSize(index)
end

function ShopWeaponPage2ListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopJumpTabView(index, type, param, entryframeTableType, giftID)
  CheckLoadingShopToc()
  if IsStandAloneMode() then
    return
  end
  if getglobal("MapFrame"):IsShown() then
    getglobal("MapFrame"):Hide()
  end
  local callback
  if param and callback then
    param.callback = callback
  end
  local uiCtrl = GetInst("UIManager"):GetCtrl("Shop", "uiCtrlOpenList")
  if uiCtrl and uiCtrl.view.root:IsShown() then
    GetInst("UIManager"):GetCtrl("Shop"):ChangeTab(index, nil, param)
  else
    GetInst("UIManager"):Open("Shop", {
      tabType = index,
      entryType = type or 0,
      entryframeTableType = entryframeTableType,
      param = param
    })
  end
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  if index == shoptabDta.gift and giftID then
    GetInst("UIManager"):GetCtrl("ShopGift"):ShowBuyGiftFrameByID(giftID)
  end
end

local TipsFrameData = {mouseX = 0, mouseY = 0}

function SetAvatarTipsFrameParam(mouseX, mouseY)
  TipsFrameData.mouseX = mouseX
  TipsFrameData.mouseY = mouseY
end

function CanUpdataAvatarTipsFrame(mouseX, mouseY)
  if TipsFrameData.mouseX ~= mouseX or TipsFrameData.mouseY ~= mouseY then
    return true
  end
  return false
end

function ShopCustomSkinGetCoinAndBean(partDef)
  local coin, bean = 0, 0
  if partDef.CostType == 2 then
    coin = coin + partDef.Num
  end
  if partDef.CostType2 == 2 then
    coin = coin + partDef.Num2
  end
  if partDef.CostType == 4 then
    bean = bean + partDef.Num
  end
  if partDef.CostType2 == 4 then
    bean = bean + partDef.Num2
  end
  return coin, bean
end

function ShowAvatarTipsFrameEx(relativeTo, Name, CostType, Cost, Desc, ownedTime, BeginTime, EndTime, bShowIcon, offset)
  print("ShowAvatarTipsFrameEx: relativeTo = ", relativeTo, ", Name = ", Name)
  CostType = CostType or 0
  Cost = Cost or ""
  Desc = Desc or ""
  ownedTime = ownedTime or 0
  BeginTime = BeginTime or 0
  EndTime = EndTime or 0
  if Name then
    local name = getglobal("AvatarTipsFrameName")
    local cost = getglobal("AvatarTipsFrameCost")
    local desc = getglobal("AvatarTipsFrameDesc")
    local icon = getglobal("AvatarTipsFrameCostIcon")
    local experience = getglobal("AvatarTipsFrameExperience")
    local limit = getglobal("AvatarTipsFrameLimit")
    local iconId = 10000
    if CostType == 0 then
      Cost = GetS(372)
      icon:Hide()
    elseif CostType == 4 then
      iconId = 10000
      icon:Show()
      icon:SetTexUV("icon_bean")
    elseif CostType == 2 then
      iconId = 10002
      icon:Show()
      icon:SetTexUV("icon_coin")
    elseif CostType == 1 then
      iconId = 10000
      SetItemIcon(icon, iconId)
    end
    name:SetText(Name)
    cost:SetText(Cost)
    desc:SetText(Desc)
    if bShowIcon then
      icon:Show()
      cost:Show()
    else
      icon:Hide()
      cost:Hide()
    end
    local curTime = AccountManager:getSvrTime()
    
    local function getTime(timestamp)
      local day = math.floor(timestamp / 86400)
      local hour = math.floor(timestamp % 86400 / 3600)
      local min = math.floor(timestamp % 3600 / 60)
      return day, hour, min
    end
    
    experience:SetText("")
    if 0 < ownedTime and ownedTime > curTime then
      ownedTime = ownedTime - curTime
      local d, h, m = getTime(ownedTime)
      experience:SetText(GetS(9247, d, h, m))
    end
    limit:SetText("")
    if BeginTime < curTime and EndTime > curTime then
      EndTime = EndTime - curTime
      local d, h, m = getTime(EndTime)
      limit:SetText(GetS(9248, d, h, m))
    end
    local frame = getglobal("AvatarTipsFrame")
    local arrow = getglobal("AvatarTipsFrameArrow")
    local rightarrow = getglobal("AvatarTipsFrameRightArrow")
    if type(relativeTo) == "table" and relativeTo.x and relativeTo.y then
      local fromOldUI = {x = -955, y = 140}
      local tPos = {}
      tPos.x = fromOldUI.x + offset.x
      tPos.y = fromOldUI.y + offset.y
      frame:Show()
      frame:SetPoint("topleft", "ShopCustomSkinLib", "topright", tPos.x, tPos.y)
      arrow:Show()
      rightarrow:Hide()
    else
      local relativeToFrame = getglobal(relativeTo)
      local left = relativeToFrame:GetLeft()
      frame:Show()
      if 400 <= left then
        frame:SetPoint("topright", relativeTo, "topleft", -10, 0)
        arrow:Show()
        rightarrow:Hide()
      else
        frame:SetPoint("topleft", relativeTo, "topright", 10, 0)
        arrow:Hide()
        rightarrow:Show()
      end
    end
  end
end

function AvtCallTable(id, ...)
  print("[avatar log]id=", id, ",params=", ...)
  if id == 1 then
    return GetInst("ShopService"):CheckSkinPartRes(...)
  elseif id == 5 then
    return GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(...)
  else
    return 0
  end
end

EAddAvatarPartStatus = {
  OK = 0,
  Invalid_BodyId = -100,
  Invalid_SeatInfo = -200,
  Failed_AddPartId = -300
}

function SeatInfoSetCustomBody(bodyID, seatInfo, uin)
  MiniLog("--1-->>SeatInfoSetCustomBody-->>1", bodyID, seatInfo, uin)
  if not bodyID or bodyID < 0 then
    return nil, EAddAvatarPartStatus.Invalid_BodyId
  end
  if not seatInfo or seatInfo == {} or seatInfo == "" then
    return nil, EAddAvatarPartStatus.Invalid_SeatInfo
  end
  uin = uin or AccountManager:getUin()
  local seatID = seatInfo.seatid
  if tostring(seatID) == gb_currentWearSeatId and seatInfo.texture and seatInfo.texture.seatid then
    seatID = seatInfo.texture.seatid
  end
  local code, texPath = GetInst("ShopService"):VerifyARTexture(uin, seatID, seatInfo, function()
    GetInst("eventMgr"):dispatch(EnumGameEvent.Player_Seat_Info_Refresh)
  end)
  local errorRet = {}
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo)
  local seatModel
  if 0 < skin_id then
    seatModel = UIActorBodyManager:getSkinBody(skin_id)
  else
    seatModel = UIActorBodyManager:getAvatarBody(bodyID, false)
    seatModel:addAnimModel(2)
  end
  if code == 1 or uin == AccountManager:getUin() and code ~= 2 and code ~= -1 then
    local model1 = seatModel
    model1:setARTexPaht(texPath)
    model1:hideAvatarPartModel(1)
    model1:hideAvatarPartModel(4)
    model1:hideAvatarPartModel(6)
    if seatInfo.texture.Style then
      local style = seatInfo.texture.Style
      local result = true
      if style then
        if style.Solid and style.Solid == 1 then
          result = model1:resetAcotorTexture(true)
        else
          result = model1:resetAcotorTexture(false)
        end
        local reTinting = 0
        if style.Tinting == 0 then
          reTinting = 1
        else
          reTinting = 0
        end
        if reTinting == 1 then
          result = model1:alterAvatarPartColor((style.Hue + 1) / 2, (style.Saturability + 1) / 2, (style.Brightness + 1) / 2, 0, 0, 1)
        else
          result = model1:alterBodyStyle(style.Hue, style.Saturability, style.Brightness, style.Acutance, style.Solid == 1 or false)
        end
      end
      if not result then
      end
    else
      result = model1:resetAcotorTexture(false)
    end
    model1:showSkin("part1", false)
  else
    seatModel:setBodyType(3)
    seatModel, code, errorRet = SetDefaultAvatarModel(seatModel)
  end
  errorRet = errorRet or {}
  if seatInfo and seatInfo.skin then
    local downloadPartDefs = {}
    local shopSvr = GetInst("ShopService")
    for k, v in pairs(seatInfo.skin) do
      if v and v.cfg then
        print("SeatInfoSetCustomBody CheckSkinPartRes v.cfg.ModelID", v.cfg.ModelID)
        if shopSvr:CheckSkinPartRes(v.cfg.ModelID) ~= 0 then
          table.insert(downloadPartDefs, v.cfg)
        end
      end
    end
    
    local function DownloadSkinPartResCallback()
      local model2 = seatModel
      for k, v in pairs(seatInfo.skin) do
        if v and v.cfg then
          local isOK = model2:addAvatarPartModel(v.cfg.ModelID, v.cfg.Part)
          if not isOK then
            table.insert(errorRet, {
              partId = v.cfg.Part,
              modelId = v.cfg.ModelID
            })
          end
          if v.cfg.ShieldID and #v.cfg.ShieldID > 0 then
            local shieldID = loadstring("return " .. v.cfg.ShieldID)()
            for i = 1, #shieldID do
              if shieldID[i] and type(shieldID[i]) == "number" and 0 < shieldID[i] and shieldID[i] <= 10 then
                model2:hideAvatarPartModel(shieldID[i])
              end
            end
          end
          if v.skin and v.skin.Data and v.skin.Data.DyeInfo and next(v.skin.Data.DyeInfo) then
            for p, q in pairs(v.skin.Data.DyeInfo) do
              local blockInfo = q
              if #q == 4 then
                model2:alterAvatarPartColor(q[2], q[3], q[4], v.cfg.Part, v.cfg.ModelID, q[1])
              end
            end
          end
        end
      end
    end
    
    if 0 < #downloadPartDefs then
      local shopSvr = GetInst("ShopService")
      
      local function callback()
        shopSvr:OnceDownloadSkinPartRes(true, downloadPartDefs, DownloadSkinPartResCallback)
      end
      
      shopSvr:GetServerPartResInfo(callback, downloadPartDefs)
    else
      DownloadSkinPartResCallback()
    end
  end
  if 1 <= #errorRet then
    return seatModel, EAddAvatarPartStatus.Failed_AddPartId, errorRet
  end
  return seatModel, EAddAvatarPartStatus.OK
end

function SeatInfoSetAvatarBody(body, seatInfo, uin)
  print("SeatInfoSetAvatarBody1", uin, body, seatInfo)
  if seatInfo == nil then
    return
  end
  local seatModel = body
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo)
  if skin_id == 0 then
    seatModel:addAnimModel(2)
  end
  local seatType, texPath = GetInst("ShopService"):SeatInfoGetTexture(seatInfo)
  local state = GetInst("ShopService"):GetARTextureState(uin, seatInfo.seatid)
  print("SeatInfoSetAvatarBody2---->", seatType, texPath, state)
  if seatType == 1 then
    seatModel:hideAvatarPartModel(1)
    seatModel:hideAvatarPartModel(4)
    seatModel:hideAvatarPartModel(6)
    seatModel:setARTexPaht(texPath)
    if seatInfo.texture.Style then
      local style = seatInfo.texture.Style
      local result = true
      if style.Solid and style.Solid == 1 then
        result = seatModel:resetAcotorTexture(true)
      else
        result = seatModel:resetAcotorTexture(false)
      end
      if style.Tinting and style.Tinting == 1 then
        result = seatModel:alterAvatarPartColor((style.Hue + 1) / 2, (style.Saturability + 1) / 2, (style.Brightness + 1) / 2, 0, 0, 1)
      else
        result = seatModel:alterBodyStyle(style.Hue, style.Saturability, style.Brightness, style.Acutance, style.Solid == 1 or false)
      end
      if not result then
      end
    else
      seatModel:resetAcotorTexture(false)
    end
    if string.find(texPath, "entity/player/player12") then
      seatModel:setBodyType(3)
      SetDefaultAvatarModel(seatModel)
    else
      seatModel:setBodyType(4)
    end
  else
    seatModel:setBodyType(3)
    SetDefaultAvatarModel(seatModel)
  end
  if seatInfo and seatInfo.skin then
    local downloadPartDefs = {}
    local shopSvr = GetInst("ShopService")
    for k, v in pairs(seatInfo.skin) do
      if v and v.cfg and shopSvr:CheckSkinPartRes(v.cfg.ModelID) ~= 0 then
        table.insert(downloadPartDefs, v.cfg)
      end
    end
    
    local function SelectGroupSkinsCallBack()
      for k, v in pairs(seatInfo.skin) do
        if v and v.cfg then
          if k == 2 then
            if texture then
              seatModel:exchangePartFace(v.cfg.ModelID, v.cfg.Part, true)
            else
              seatModel:exchangePartFace(v.cfg.ModelID, v.cfg.Part, true)
            end
          else
            seatModel:addAvatarPartModel(v.cfg.ModelID, v.cfg.Part)
            if v.cfg.ShieldID and #v.cfg.ShieldID > 0 then
              local shieldID = loadstring("return " .. v.cfg.ShieldID)()
              for i = 1, #shieldID do
                if shieldID[i] and type(shieldID[i]) == "number" and 0 < shieldID[i] and shieldID[i] <= 10 then
                  seatModel:hideAvatarPartModel(shieldID[i])
                end
              end
            end
          end
          if v.skin and v.skin.Data and v.skin.Data.DyeInfo and next(v.skin.Data.DyeInfo) then
            for p, q in pairs(v.skin.Data.DyeInfo) do
              local blockInfo = q
              if #q == 4 then
                seatModel:alterAvatarPartColor(q[2], q[3], q[4], v.cfg.Part, v.cfg.ModelID, q[1])
              end
            end
          end
        end
      end
    end
    
    if 0 < #downloadPartDefs then
      local function callback()
        shopSvr:OnceDownloadSkinPartRes(true, downloadPartDefs, SelectGroupSkinsCallBack)
      end
      
      shopSvr:GetServerPartResInfo(callback, downloadPartDefs)
    else
      SelectGroupSkinsCallBack()
    end
  end
  return seatModel
end

function SetDefaultAvatarModel(model)
  if model == nil then
    return nil, EAddAvatarPartStatus.Invalid_Model
  end
  local isOk1 = model:addAvatarPartModel(2, 1)
  local isOk2 = model:addAvatarPartModel(3, 4)
  local isOk3 = model:addAvatarPartModel(4, 6)
  local errorRet = {}
  if not isOk1 then
    table.insert(errorRet, {partId = 1, modelId = 2})
  end
  if not isOk2 then
    table.insert(errorRet, {partId = 4, modelId = 3})
  end
  if not isOk3 then
    table.insert(errorRet, {partId = 6, modelId = 4})
  end
  if 1 <= #errorRet then
    return model, EAddAvatarPartStatus.Failed_AddPartId, errorRet
  end
  return model, EAddAvatarPartStatus.OK
end

function ClientGetRoleAvatarInfo(uin, seatId)
  if uin == AccountManager:getUin() and seatId and seatId == 0 then
    local skinSeatInfos = deep_copy_table(GetInst("ShopDataManager"):GetCurrentWearSeatInfo())
    if skinSeatInfos and skinSeatInfos.currentWearSeat then
      seatId = gb_currentWearSeatId
    end
    print("ClientGetRoleAvatarInfo \230\155\191\230\141\162avatar seatId\228\184\186\229\189\147\229\137\141\232\163\133\230\137\174 skinSeatInfos=", skinSeatInfos)
  end
  print("ClientGetRoleAvatarInfo", uin, seatId)
  threadpool:work(function()
    local count = 0
    while ClientCurGame and not ClientCurGame:isInGame() do
      count = count + 1
      threadpool:wait(1)
      if 10 <= count then
        return
      end
    end
    local selfInfo
    local seatIdNum = tonumber(seatId)
    if uin == AccountManager:getUin() then
      selfInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
    else
      local t_seatID = seatIdNum
      if seatIdNum == tonumber(gb_currentWearSeatId) then
        t_seatID = 0
      end
      local code, info = AddGetAvatarOtherSeatInfoQueue(uin, t_seatID)
      if code == 0 then
        selfInfo = info
      end
      print("ClientGetRoleAvatarInfo AddGetAvatarOtherSeatInfoQueue", uin, seatId, selfInfo)
    end
    if uin and seatIdNum then
      MpActorAvatarInfo(uin, seatIdNum, selfInfo)
    end
  end)
end

g_GetAvatarOtherSeatInfo_Table = {}
g_GetAvatarOtherSeatInfoState = false

function AddGetAvatarOtherSeatInfoQueue(uin, seatID)
  local error_code = {
    error_ok = 0,
    param_error = 1,
    error = 7
  }
  if not uin or not seatID then
    return error_code.param_error
  end
  g_GetAvatarOtherSeatInfo_Table[uin] = {}
  g_GetAvatarOtherSeatInfo_Table[uin].queue = true
  g_GetAvatarOtherSeatInfo_Table[uin].seatID = seatID
  threadpool:work(function()
    GetAvatarOtherSeatInfo()
  end)
  while true do
    threadpool:wait(0.4)
    print("TAddGetAvatarOtherSeatInfoQueue", uin, g_GetAvatarOtherSeatInfo_Table[uin])
    if g_GetAvatarOtherSeatInfo_Table[uin] then
      if not g_GetAvatarOtherSeatInfo_Table[uin].queue then
        local tinfo = g_GetAvatarOtherSeatInfo_Table[uin].info
        g_GetAvatarOtherSeatInfo_Table[uin] = nil
        return error_code.error_ok, tinfo
      end
    else
      return error_code.error
    end
  end
end

function GetAvatarOtherSeatInfo()
  if g_GetAvatarOtherSeatInfoState then
    return
  end
  if g_GetAvatarOtherSeatInfo_Table then
    while true do
      local index = 0
      for k, v in pairs(g_GetAvatarOtherSeatInfo_Table) do
        if v.queue then
          index = index + 1
          local code, sinfo = AccountManager:avatar_other_seat_info(k, v.seatID)
          if code == 0 then
            if not g_GetAvatarOtherSeatInfo_Table or type(g_GetAvatarOtherSeatInfo_Table) ~= "table" then
              g_GetAvatarOtherSeatInfo_Table = {}
            end
            g_GetAvatarOtherSeatInfo_Table[k] = {}
            g_GetAvatarOtherSeatInfo_Table[k].info = sinfo
            g_GetAvatarOtherSeatInfo_Table[k].queue = false
          end
          break
        end
      end
      if index <= 0 then
        g_GetAvatarOtherSeatInfoState = false
        break
      end
      threadpool:wait(0.7)
    end
  end
end

function MpActorAvatarInfo(uin, seatID, info)
  print("MpActorAvatarInfo1", uin, seatID, info)
  if info then
    ResetDefaultAvatar(uin)
  else
    ResetDefaultAvatarAll(uin)
  end
  if uin and seatID and info and seatID ~= 0 then
    uin = tonumber(uin)
    if info.texture and info.texture.Path then
      if if_open_show_AR_tex() then
        local seatType, texPath = GetInst("ShopService"):SeatInfoGetTexture(info)
        print("MpActorAvatarInfo2", uin, seatID, seatType, texPath)
        if seatType and (seatType == 1 or seatType == 2) then
          local texState = 2
          
          local function callback_load()
            if uin == AccountManager:getUin() and texState ~= 2 or texState == 1 then
            else
              SetPlayARModelTexture(uin, info.texture)
            end
            print("MpActorAvatarInfo3 callback_load", uin, seatID, info)
            MpActorAvatarInfo(uin, seatID, info)
          end
          
          if string.find(texPath, "entity/player/player12") then
            texState = 1
          else
            GetInst("ShopService"):UpARTextureInfo(uin, seatID)
            texState = GetInst("ShopService"):GetARTextureState(uin, seatID)
            if seatType == 1 then
              SetPlayARModelTexture(uin, info.texture)
            elseif seatType == 2 then
              threadpool:work(function()
                ShowNoTransparentLoadLoop()
                GetInst("ShopService"):DownloadTex(uin, seatID, texPath, callback_load)
                HideNoTransparentLoadLoop()
              end)
            end
          end
        else
          print("no seatType")
        end
      else
        print("not if_open_show_AR_tex()")
      end
    else
      print("no info.texture.Path")
    end
    print("MpActorAvatarInfo1-1", uin, seatID, code, info)
    SetMpActorAvatarInfoTatable(uin, info)
    InGameAddAvatarPart(uin)
  end
end

function ResetDefaultAvatarAll(uin)
  local player
  if CurMainPlayer ~= nil and CurMainPlayer:getUin() == uin then
    player = CurMainPlayer
  else
    if ClientCurGame and ClientCurGame:isInGame() == false then
      return
    end
    player = ClientCurGame:getPlayerByUin(uin)
    if player == nil then
      return
    end
  end
  local body = player:getBody()
  GetInst("AvatarBodyManager"):DelSkinPart({body = body, isAllEmpty = true})
  body = player:getUIViewBody()
  if body ~= nil then
    GetInst("AvatarBodyManager"):DelSkinPart({body = body, isAllEmpty = true})
  end
end

function AddAvatarInfoByRecord(uin, modelID, index)
  threadpool:work(function()
    local code, res = GetInst("ShopService"):CheckSkinPartRes(modelID, nil, nil, nil)
    if code == 0 then
      local player
      if uin and modelID then
        if CurMainPlayer ~= nil and CurMainPlayer:getUin() == uin then
          player = CurMainPlayer
        else
          print("AddAvatarInfoByRecord", uin, ClientCurGame:isInGame())
          if ClientCurGame and ClientCurGame:isInGame() == false then
            return
          end
          player = ClientCurGame:getPlayerByUin(uin)
          if player == nil then
            return
          end
        end
        local partID
        if GetInst("ShopDataManager"):GetSkinPartDefById(modelID) then
          partID = GetInst("ShopDataManager"):GetSkinPartDefById(modelID).Part
        end
        if partID then
          if partID == 2 then
            if player:getBody() ~= nil then
              player:getBody():setBodyType(3)
              player:getBody():exchangePartFace(modelID, partID, true)
            end
            if player:getUIViewBody() ~= nil then
              player:getUIViewBody():setBodyType(3)
              player:getUIViewBody():exchangePartFace(modelID, partID, true)
            end
          else
            if player:getBody() ~= nil then
              player:getBody():setBodyType(3)
              player:getBody():addAvatarPartModel(modelID, partID)
            end
            if player:getUIViewBody() ~= nil then
              player:getUIViewBody():setBodyType(3)
              player:getUIViewBody():addAvatarPartModel(modelID, partID)
            end
          end
        end
      end
    end
  end)
end

function SetPlayARModelTexture(uin, texture)
  local player
  if CurMainPlayer ~= nil and CurMainPlayer:getUin() == uin then
    player = CurMainPlayer
  else
    if ClientCurGame and ClientCurGame:isInGame() == false then
      return
    end
    player = ClientCurGame:getPlayerByUin(uin)
    if player == nil then
      return
    end
  end
  print("SetPlayARModelTexture", uin, texture)
  if player ~= nil and player:getBody() ~= nil then
    local model = player:getBody()
    model:hideAvatarPartModel(1)
    model:hideAvatarPartModel(4)
    model:hideAvatarPartModel(6)
    model:setARTexPaht(texture.Path)
    model:showSkin("part1", false)
    if texture.Style then
      local style = texture.Style
      if style then
        if style.Solid and style.Solid == 1 then
          model:resetAcotorTexture(true)
        else
          model:resetAcotorTexture(false)
        end
        local reTinting = 0
        if style.Tinting == 0 then
          reTinting = 1
        else
          reTinting = 0
        end
        if reTinting == 1 then
          model:alterAvatarPartColor((style.Hue + 1) / 2, (style.Saturability + 1) / 2, (style.Brightness + 1) / 2, 0, 0, 1)
        else
          model:alterBodyStyle(style.Hue, style.Saturability, style.Brightness, style.Acutance, style.Solid == 1 or false)
        end
      end
    else
      model:resetAcotorTexture(false)
    end
  end
  if player ~= nil and player:getUIViewBody() ~= nil then
    local model = player:getUIViewBody()
    model:hideAvatarPartModel(1)
    model:hideAvatarPartModel(4)
    model:hideAvatarPartModel(6)
    model:setARTexPaht(texture.Path)
    model:showSkin("part1", false)
    if texture.Style then
      local style = texture.Style
      if style.Solid and style.Solid == 1 then
        model:resetAcotorTexture(true)
      else
        model:resetAcotorTexture(false)
      end
      if style.Tinting and style.Tinting == 1 then
        model:alterAvatarPartColor((style.Hue + 1) / 2, (style.Saturability + 1) / 2, (style.Brightness + 1) / 2, 0, 0, 1)
      else
        model:alterBodyStyle(style.Hue, style.Saturability, style.Brightness, style.Acutance, style.Solid == 1 or false)
      end
    else
      model:resetAcotorTexture(false)
    end
  end
end

function InGameAddAvatarPart(uin)
  print("InGameAddAvatarPart1", uin)
  if uin == nil or uin <= 0 then
    return
  end
  if g_MpActorAvatarInfo_Table[uin] then
    local seatSkinDef = g_MpActorAvatarInfo_Table[uin]
    if seatSkinDef.skin then
      for k, v in pairs(seatSkinDef.skin) do
        if v.cfg.ModelID <= 5 or v.skin and v.skin.ExpireTime and not PartIsExpire(v.skin.ExpireTime) then
          local info = {}
          info.ModelID = v.cfg.ModelID
          if GetInst("ShopService"):CheckSkinPartRes(info.ModelID, nil, nil, true) == 0 then
            AddAvatarPart(uin, info.ModelID)
          else
            threadpool:work(function()
              local function dcallback()
                AddAvatarPart(uin, info.ModelID)
              end
              
              local partDefs = {}
              table.insert(partDefs, v.cfg)
              
              local function downback()
                GetInst("ShopService"):OnceDownloadSkinPartRes(true, partDefs, dcallback)
              end
              
              GetInst("ShopService"):GetServerPartResInfo(downback, partDefs)
            end)
          end
        end
      end
    end
    if seatSkinDef.scale and seatSkinDef.scale > 0.8 and seatSkinDef.scale < 1.3 then
      local player
      if CurMainPlayer ~= nil and CurMainPlayer:getUin() == uin then
        player = CurMainPlayer
      else
        if ClientCurGame and ClientCurGame:isInGame() == false then
          return
        end
        player = ClientCurGame:getPlayerByUin(uin)
        if player == nil then
          return
        end
      end
      if player:getBody() ~= nil then
        local scale = player:getBody():getBodyScale()
        if scale == 1 then
          player:getBody():setScale(seatSkinDef.scale)
        end
      end
    end
  end
end

function StretchForzenAddAvatar(uin)
  if uin == nil or uin <= 0 then
    return ""
  end
  local ret = {
    data = {}
  }
  local num = 1
  if g_MpActorAvatarInfo_Table[uin] then
    local seatSkinDef = g_MpActorAvatarInfo_Table[uin]
    if seatSkinDef.skin then
      for k, v in pairs(seatSkinDef.skin) do
        if v.cfg.ModelID <= 5 or v.skin and v.skin.ExpireTime and not PartIsExpire(v.skin.ExpireTime) then
          local info = {}
          info.ModelID = v.cfg.ModelID
          if GetInst("ShopService"):CheckSkinPartRes(info.ModelID, nil, nil, true) == 0 then
            local modelID = info.ModelID
            local part
            if GetInst("ShopDataManager"):GetSkinPartDefById(modelID) then
              part = GetInst("ShopDataManager"):GetSkinPartDefById(modelID).Part
              ret.data[num] = {
                part,
                info.ModelID
              }
              num = num + 1
            end
          end
        end
      end
    end
  end
  local ok, json = pcall(JSON.encode, JSON, ret)
  if not ok then
    return ""
  end
  if string.len(json) > 500 then
    return ""
  end
  return json
end

function CheckSeatInfoIsEqual(seat1, seat2)
  local seat1Md5 = gFunc_getmd5(table.tostring(seat1))
  local seat2Md5 = gFunc_getmd5(table.tostring(seat2))
  print("CheckSeatInfoIsEqual=", seat1Md5, seat2Md5)
  if seat1Md5 == seat2Md5 then
    return true
  end
  return false
end

g_MpActorAvatarInfo_Table = {}

function SetMpActorAvatarInfoTatable(uin, table)
  g_MpActorAvatarInfo_Table[uin] = table
end

function ResetDefaultAvatar(uin)
  local player
  if CurMainPlayer ~= nil and CurMainPlayer:getUin() == uin then
    player = CurMainPlayer
  else
    if ClientCurGame and ClientCurGame:isInGame() == false then
      return
    end
    player = ClientCurGame:getPlayerByUin(uin)
    if player == nil then
      return
    end
  end
  local body = player:getBody()
  if body ~= nil then
    GetInst("AvatarBodyManager"):DelSkinPart({body = body, isAllEmpty = true})
    GetInst("AvatarBodyManager"):AddDefaultSkinPart(body)
    body:showSkin("part1", true)
  end
  body = player:getUIViewBody()
  if body ~= nil then
    GetInst("AvatarBodyManager"):DelSkinPart({body = body, isAllEmpty = true})
    GetInst("AvatarBodyManager"):AddDefaultSkinPart(body)
    body:showSkin("part1", true)
  end
end

function ShopInterface_TakeoffShielf(body, partid)
  local define = GetInst("AvatarBodyManager").define
  local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partid)
  if partDef then
    local partType = partDef.Part
    local partId = partDef.ModelID
    local shieldTypes = loadstring("return " .. partDef.ShieldID)()
    if shieldTypes and 0 < #shieldTypes then
      for j = 1, #shieldTypes do
        local aShieldType = shieldTypes[j]
        if aShieldType == define.skinPartType.face then
          body:exchangePartFace(0, aShieldType, false)
        else
          body:hideAvatarPartModel(aShieldType)
        end
      end
    end
  end
end

function AddAvatarPart(uin, modelID)
  print("AddAvatarPart2", uin, modelID)
  if uin and modelID and g_MpActorAvatarInfo_Table[uin] then
    local player
    if CurMainPlayer ~= nil and CurMainPlayer:getUin() == uin then
      player = CurMainPlayer
    else
      if ClientCurGame and ClientCurGame:isInGame() == false then
        return
      end
      player = ClientCurGame:getPlayerByUin(uin)
      if player == nil then
        return
      end
    end
    if ChangeModelManager and ChangeModelManager.HasActorModel and ChangeModelManager:HasActorModel(uin) then
      return
    end
    local seatSkinDef = g_MpActorAvatarInfo_Table[uin]
    local modelID = modelID
    local partID
    if GetInst("ShopDataManager"):GetSkinPartDefById(modelID) then
      partID = GetInst("ShopDataManager"):GetSkinPartDefById(modelID).Part
    end
    if partID then
      if partID == 2 then
        if player:getBody() ~= nil then
          player:getBody():setBodyType(3)
          player:getBody():exchangePartFace(modelID, partID, true)
        end
        if player:getUIViewBody() ~= nil then
          player:getUIViewBody():setBodyType(3)
          player:getUIViewBody():exchangePartFace(modelID, partID, true)
        end
      else
        local skinDef = seatSkinDef.skin and seatSkinDef.skin[partID]
        if player:getBody() ~= nil then
          player:getBody():setBodyType(3)
          ShopInterface_TakeoffShielf(player:getBody(), modelID)
          player:getBody():addAvatarPartModel(modelID, partID)
          if skinDef and skinDef.skin and skinDef.skin.Data and skinDef.skin.Data.DyeInfo and next(skinDef.skin.Data.DyeInfo) then
            local dyeInfo = skinDef.skin.Data.DyeInfo
            for k, v in pairs(dyeInfo) do
              if #v == 4 then
                player:getBody():alterAvatarPartColor(v[2], v[3], v[4], partID, modelID, v[1])
              end
            end
          end
          if skinDef and skinDef.cfg.ShieldID and #skinDef.cfg.ShieldID > 0 then
            local shieldID = loadstring("return " .. skinDef.cfg.ShieldID)()
            for i = 1, #shieldID do
              if shieldID[i] and type(shieldID[i]) == "number" and 0 < shieldID[i] and shieldID[i] <= 10 then
                player:getBody():hideAvatarPartModel(shieldID[i])
              end
            end
          end
        end
        if player:getUIViewBody() ~= nil then
          player:getUIViewBody():setBodyType(3)
          ShopInterface_TakeoffShielf(player:getUIViewBody(), modelID)
          player:getUIViewBody():addAvatarPartModel(modelID, partID)
          if skinDef and skinDef.skin and skinDef.skin.Data and skinDef.skin.Data.DyeInfo and next(skinDef.skin.Data.DyeInfo) then
            local dyeInfo = skinDef.skin.Data.DyeInfo
            for k, v in pairs(dyeInfo) do
              if #v == 4 then
                player:getUIViewBody():alterAvatarPartColor(v[2], v[3], v[4], partID, modelID, v[1])
              end
            end
          end
          if skinDef and skinDef.cfg.ShieldID and #skinDef.cfg.ShieldID > 0 then
            local shieldID = loadstring("return " .. skinDef.cfg.ShieldID)()
            for i = 1, #shieldID do
              if shieldID[i] and type(shieldID[i]) == "number" and 0 < shieldID[i] and shieldID[i] <= 10 then
                player:getUIViewBody():hideAvatarPartModel(shieldID[i])
              end
            end
          end
        end
      end
    end
  end
end

function PartIsExpire(time)
  local sevTime = AccountManager:getSvrTime()
  if not time then
    return false
  end
  if time == -1 then
    return false
  end
  if time == 0 then
    return true
  end
  if 0 <= time - sevTime then
    return false
  else
    return true
  end
end

local payqrid = 0

function showPayQrFrame(id)
  local miniCoinList
  if GetInst("UIManager"):GetCtrl("ShopRecharge") then
    miniCoinList = GetInst("UIManager"):GetCtrl("ShopRecharge"):GetMiniCoinList()
  else
    GetInst("UIManager"):Open("ShopRecharge")
    GetInst("UIManager"):Close("ShopRecharge")
    miniCoinList = GetInst("UIManager"):GetCtrl("ShopRecharge"):GetMiniCoinList()
  end
  payqrid = id
  getglobal("PayQrFrameBkg"):SetTexture("QrTarget.png")
  getglobal("PayQrFrameBkg2"):SetTexture("QrTarget2.png")
  getglobal("PayQrFrame"):Show()
  if IsBattlePassPay and IsBattlePassPay > 0 then
    getglobal("PayQrFrameName2"):SetText(IsBattlePassPay)
    getglobal("PayQrFrameName"):SetText(IsBattlePassPay)
    return
  else
    for i = 1, #miniCoinList do
      if miniCoinList[i].ID == id then
        if 410 == GetClientInfo():getApiId() then
          local strCost = string.format("%.2f", tonumber(miniCoinList[i].Cost))
          getglobal("PayQrFrameName2"):SetText(strCost)
          getglobal("PayQrFrameName"):SetText(strCost)
        else
          getglobal("PayQrFrameName2"):SetText(miniCoinList[i].Cost)
          getglobal("PayQrFrameName"):SetText(miniCoinList[i].Cost)
        end
        return
      end
    end
  end
end

function PayQrFrame_OnShow()
  if if_show_friend_pay() then
    getglobal("PayQrFrameFriendPayBtn"):Show()
  else
    getglobal("PayQrFrameFriendPayBtn"):Hide()
  end
  if 410 == GetClientInfo():getApiId() then
    getglobal("PayQrFrameNameUnit2"):SetText(GetS(457))
    getglobal("PayQrFrameNameUnit"):SetText(GetS(457))
  else
    getglobal("PayQrFrameNameUnit2"):SetText(GetS(454))
    getglobal("PayQrFrameNameUnit"):SetText(GetS(454))
  end
end

function ConfirmPayQrFrameCloseBtn_OnClick()
  getglobal("PayQrFrameBkg"):SetTexture("ui/white.png")
  getglobal("PayQrFrameBkg2"):SetTexture("ui/white.png")
  getglobal("PayQrFrame"):Hide()
end

function PayQrFrameFriendPayBtn_OnClick()
  local miniCoinTab = DefMgr:getMiniCoinDef(payqrid)
  local buynum = miniCoinTab and miniCoinTab.BuyNum
  if buynum == 1 then
    ShowGameTipsWithoutFilter(GetS(9909))
  else
    GetInst("UIManager"):Open("PCFriendPayFrame", {minicoinid = payqrid})
    getglobal("PayQrFrame"):Hide()
  end
end

function AvatarGetBodyByIndex(index, body, aAvatarPlugin)
  if aAvatarPlugin == nil then
    local avatarPlugins = AvatarGetPlugins()
    if avatarPlugins and 0 < #avatarPlugins then
      for i = 1, #avatarPlugins do
        if avatarPlugins[i].id == index then
          aAvatarPlugin = avatarPlugins[i]
          break
        end
      end
    end
  end
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(aAvatarPlugin)
  local curBody = body
  if 0 < skin_id then
    curBody = UIActorBodyManager:getSkinBody(skin_id)
  else
    curBody = curBody or UIActorBodyManager:getAvatarBody(2002, true)
  end
  if curBody and skin_id == 0 then
    curBody:addAnimModel(2)
    curBody:setBodyType(3)
    curBody:addAvatarPartModel(2, 1)
    curBody:addAvatarPartModel(3, 4)
    curBody:addAvatarPartModel(4, 6)
  end
  if curBody and aAvatarPlugin then
    local allTryOnSkin = aAvatarPlugin.skin
    local color = {}
    local id = {}
    for k, v in pairs(allTryOnSkin) do
      local partId = v.cfg.ModelID
      if v.skin and v.skin.Data and v.skin.Data.DyeInfo then
        local colorInfo = {}
        colorInfo.color = v.skin.Data.DyeInfo
        colorInfo.partId = v.skin.ModelID
        colorInfo.partType = v.skin.Part
        table.insert(color, colorInfo)
      end
      table.insert(id, partId)
    end
    local colorParam
    if color then
      local param = {}
      param.colorInfo = color
      param.body = curBody
      param.isAsyn = false
      colorParam = param
    end
    GetInst("AvatarBodyManager"):AddSkinPart({
      id = id,
      body = curBody,
      isAsyn = false,
      isUse = true,
      color = colorParam
    })
  end
  return curBody
end

function AvatarSetIconByID(def, icon, id)
  if def and def.gamemod then
    local avatarJson = def.gamemod:getModAvatarInfo(def.ID)
    avatarJson = JSON:decode(avatarJson)
    local tempId
    if id then
      tempId = tonumber(id) - 30000
    else
      tempId = tonumber(def.ID) - 30000
    end
    AvatarSetIconByIDEx(tempId, icon, avatarJson)
  end
end

function AvatarSetIconByIDEx(id, icon, curPlugin, saveiconid)
  if not (id and tonumber(id)) or not icon then
    return
  end
  id = tonumber(id)
  local plugin = curPlugin
  if not plugin then
    local avatarPlugins = AvatarGetPlugins()
    if avatarPlugins then
      for i = 1, #avatarPlugins do
        local aPlugin = avatarPlugins[i]
        if aPlugin.id == id then
          plugin = deep_copy_table(aPlugin)
          break
        end
      end
    end
  end
  if plugin then
    local tempSkin = deep_copy_table(plugin.skin)
    plugin.skin = {}
    if tempSkin then
      for k, v in pairs(tempSkin) do
        table.insert(plugin.skin, v)
      end
    end
    local model = UIActorBodyManager:getAvatarHeadBody()
    for i = 1, 10 do
      if i == 2 then
        model:exchangePartFace(0, i, false)
      elseif i == 9 then
      else
        model:hideAvatarPartModel(i)
      end
    end
    model:addAvatarPartModel(2, 1)
    model:addAvatarPartModel(3, 4)
    model:addAvatarPartModel(4, 6)
    local u = 0
    local v = 0
    local width = 0
    local height = 0
    local r = 255
    local g = 255
    local b = 255
    local avatarJson = JSON:encode(plugin)
    local saveId = saveiconid and saveiconid or "a" .. 30000 + id
    h, u, v, width, height, r, g, b = UIActorBodyManager:GetAvatarIconInfo(u, v, width, height, r, g, b, avatarJson, saveId)
    icon:SetTextureHuires(h)
    icon:SetTexUV(u, v, width, height)
    icon:SetColor(r, g, b)
  else
    icon:SetTexture("ui/roleicons/avatarIconDefault.png", true)
  end
end

function AvatarGetPlugins()
  local miniId = AccountManager:getUin()
  return getkv(miniId .. "AvatarPlugins")
end

function AvatarSetPlugins(plugins)
  local miniId = AccountManager:getUin()
  return setkv(miniId .. "AvatarPlugins", plugins)
end

function StashIsFullTips()
  MessageBox(22, GetS(7301))
  getglobal("MessageBoxFrame"):SetClientString("\228\187\147\229\186\147\229\183\178\230\187\161")
end

function PlayCenterGetAtModel(info)
  print("PlayCenterGetAtModel", info)
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(info)
  local model
  if 0 < skin_id then
    model = UIActorBodyManager:getSkinBody(skin_id)
  else
    model = UIActorBodyManager:getAvatarBody(97, false)
    model:addAnimModel(3)
    model:setBodyType(3)
  end
  SetDefaultAvatarModel(model)
  if info and info.skin then
    for k, v in pairs(info.skin) do
      if v and v.ModelID and v.Part then
        if v.Part == 2 then
          model:exchangePartFace(v.ModelID, v.Part, true)
        else
          model:addAvatarPartModel(v.ModelID, v.Part)
        end
        if v and v.Data and v.Data.DyeInfo and next(v.Data.DyeInfo) then
          for p, q in pairs(v.Data.DyeInfo) do
            local blockInfo = q
            if #q == 4 then
              model:alterAvatarPartColor(q[2], q[3], q[4], v.Part, v.ModelID, q[1])
            end
          end
        end
      end
    end
  end
  return model
end

function SeatInfoRecover(tSeatInfo)
  if tSeatInfo == nil or tSeatInfo.skin == nil then
    return nil
  end
  local tNewOutterSkin = {}
  local tNewSeatInfo = {
    status = "used",
    scale = 1,
    name = "",
    seatid = tSeatInfo.seatid,
    texture = tSeatInfo.texture,
    skin = tNewOutterSkin
  }
  local tOutterSkin = tSeatInfo.skin
  for k, v in pairs(tOutterSkin) do
    if v and v.skin and v.skin.ModelID then
      local tNewInnerSkin = {}
      tNewOutterSkin[k] = {}
      local modelID = v.skin.ModelID
      tNewInnerSkin.ModelID = modelID
      local tInnerValueDefault
      if modelID then
        tInnerValueDefault = GetInst("ShopDataManager"):GetSkinPartDefById(tonumber(modelID))
      end
      if tInnerValueDefault then
        tNewOutterSkin[k].cfg = deep_copy_table(tInnerValueDefault)
      end
      if v.skin.Data then
        tNewInnerSkin.Data = deep_copy_table(v.skin.Data)
      end
      tNewOutterSkin[k].skin = tNewInnerSkin
    end
  end
  return tNewSeatInfo
end

function GetUinSeatInfo(uin, seatID)
  local seatInfo
  if uin == AccountManager:getUin() then
    seatInfo = GetInst("ShopDataManager"):GetSkinSeatInfo(seatID)
    if not seatInfo then
      seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
    end
  else
    _, seatInfo = AccountManager:avatar_other_seat_info(uin, seatID)
  end
  return seatInfo
end

function StatisticsStashUseItem(itemId, msg)
  local t_id = {
    12981,
    12989,
    12990,
    12991,
    12992,
    12993,
    12994,
    12995,
    12996,
    12997,
    12998,
    12999,
    13000
  }
  Log("itemId:" .. itemId)
  for i = 1, #t_id do
    if t_id[i] == itemId then
      local itemDef = ItemDefCsv:get(itemId)
      if itemDef ~= nil then
        StatisticsTools:gameEvent("StashUseItem", itemDef.Name, msg)
      end
      return
    end
  end
end

function OpenBeanConvertFrame()
  getglobal("BeanConvertFrame"):Show()
end

function GetAvatarEffectID(uin)
  if not uin or uin <= 0 then
    return 0, 0
  end
  local seatInfo
  if uin == AccountManager:getUin() then
    seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  elseif g_MpActorAvatarInfo_Table[uin] then
    seatInfo = g_MpActorAvatarInfo_Table[uin]
  end
  if seatInfo and seatInfo.skin and seatInfo.skin[9] and seatInfo.skin[9].skin and seatInfo.skin[9].skin.ModelID and 0 < seatInfo.skin[9].skin.ModelID then
    return 9, tonumber(seatInfo.skin[9].skin.ModelID)
  end
  return 0, 0
end

function ShopActorAnimComplete(animID)
  local shopSkinDisplayCtrl = GetInst("UIManager"):GetCtrl("ShopSkinDisplay")
  if shopSkinDisplayCtrl and shopSkinDisplayCtrl.ActorAnimComplete then
    shopSkinDisplayCtrl:ActorAnimComplete()
  end
  local gashaponCheapCtrl = GetInst("MiniUIManager"):GetCtrl("gashaponCheap")
  if gashaponCheapCtrl and gashaponCheapCtrl.setPlayingEnterAnim then
    gashaponCheapCtrl:setPlayingEnterAnim(false)
  end
end

function ShopTimelinePlayEnd()
  local shopSkinDisplayCtrl = GetInst("UIManager"):GetCtrl("ShopSkinDisplay")
  if shopSkinDisplayCtrl and shopSkinDisplayCtrl.ShopTimelinePlayEnd then
    shopSkinDisplayCtrl:ShopTimelinePlayEnd()
  end
end

function ShopOwnedSkins(strLen)
  return GetInst("ShopDataManager"):GetOwnedSkins(strLen)
end

function ShopOwnedSkinParts(strLen)
  return GetInst("ShopDataManager"):GetOwnedSkinParts(strLen)
end

function OpenNewShopAdNpc(sObjid)
  if IsStandAloneMode("") then
    ShowGameTips(GetS(25832), 3)
    return
  end
  GetInst("UIManager"):Open("ShopAdNpc")
  NewBattlePassEventOnTrigger("interactactor", 3020, sObjid)
end

function EnterGameFromShopSkinDisplay()
  if getglobal("ShopSkinDisplay"):IsShown() then
    SetEnterMainMenuBy("ShopSkinDisplay")
    local ctrl = GetInst("UIManager"):GetCtrl("ShopSkinDisplay")
    if ctrl then
      local skinId = ctrl:GetSkinId()
      local tabType = ctrl.model:GetIncomingParam().tabType
      EnterMainMenuInfo.ReOpenShopSkinDisplay = {skinId = skinId, tabType = tabType}
      ctrl:CloseBtnClicked()
    end
    if getglobal("Shop"):IsShown() then
      GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
    end
    if getglobal("ArchiveInfoFrameEx"):IsShown() then
      GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx"):CloseBtnClicked()
    end
  end
end

function GetSkinShopRecommendABResult()
  return ABTestMgr.IsABHitExpAccount("work_new_home_avt_recommend")
end

function GetSkinShopRecommendSortABResult()
  return ABTestMgr.IsABHitExpAccount("work_new_home_avt_recommend_sort")
end

function UpdateMiniPointWithTip(data)
  MiniLog("WatchAdUpdateMiniPointWithTip data = ", data)
  if data then
    if type(data) == "number" then
      if GetInst("MiniUIManager"):IsShown("ActivityTimeLimitRecharge") then
        UpdateMiniPointWithoutTip()
        return
      end
      SetGameRewardFrameInfo(GetS(3403), {
        {id = 10009, num = data}
      }, "")
    elseif type(data) == "table" then
      SetGameRewardFrameInfo(GetS(3403), data, "")
    end
  end
  UpdateMiniPointWithoutTip()
end

function UpdateMiniPointWithoutTip()
  if AccountManager.data_update then
    AccountManager:data_update()
  end
  local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  if shopCtrl then
    local point = shopCtrl.model:GetMiniPoint()
    shopCtrl.view:SetMiniPoint(point)
  end
  if GetInst("UIManager"):GetCtrl("ShopSkinDisplay") then
    GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):UpdateMiniPoint()
  end
  if GetInst("MiniUIManager"):GetCtrl("ShopMountsLibrary") then
    GetInst("MiniUIManager"):GetCtrl("ShopMountsLibrary"):RefreshMiniBeanOrMiniPoint()
  end
  if GetInst("UIManager"):GetCtrl("ShopAdvertLottery") then
    GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):UpdateMiniPoint()
  end
end

ItemTypeDefine = {
  Role = 0,
  Skin = 1,
  Horse = 2,
  Avatar = 3,
  Weapon = 6,
  HeadFrame = 8,
  Spray = 9,
  Bubble = 11,
  EntrySell = 12,
  Head = 16
}

function IsItemOwned(itemId, showId, itemType)
  local showId = showId
  if itemId then
    local itemdef = DefMgr:getItemDef(itemId)
    showId = showId or itemdef and itemdef.ShowId or nil
    itemType = itemType or itemdef and itemdef.ShowType or -1
  end
  if not showId then
    return false
  end
  local isShowOwned = false
  local hasItem = false
  local isOnWareHouse = false
  if itemType == ItemTypeDefine.Head then
    isShowOwned = GetInst("HeadInfoSysMgr"):IsPlayerPortraitHeadOwned(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.HeadFrame then
    local open_, left_ = func_has_opened_head_frames(showId)
    isShowOwned = 0 < open_
    hasItem = true
  elseif itemType == ItemTypeDefine.Skin then
    local skinTime = AccountManager:getAccountData():getSkinTime(showId)
    isShowOwned = skinTime == -1
    hasItem = true
  elseif itemType == ItemTypeDefine.Avatar then
    isShowOwned = GetInst("ShopDataManager"):IsCustomSkinOwned(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.Horse then
    local storeHorseDef = DefMgr:getStoreHorseByID(showId)
    local horseBaseId = storeHorseDef and storeHorseDef.BaseHorseID or nil
    if horseBaseId then
      local level = AccountManager:getAccountData():getHorseLevel(horseBaseId)
      if level ~= -1 and showId <= horseBaseId + level then
        isShowOwned = true
      end
    end
    if not isShowOwned and storeHorseDef then
      local needGoodsNum = storeHorseDef.GoodsNum or 0
      local GoodsID = storeHorseDef.GoodsID or 0
      local hasGoodsNum = 0 < GoodsID and AccountManager:getAccountData():getAccountItemNum(storeHorseDef.GoodsID) or -1
      if needGoodsNum <= hasGoodsNum then
        isOnWareHouse = true
      end
    end
  elseif itemType == ItemTypeDefine.Weapon then
    local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(showId)
    isShowOwned = weaponSkinTime == -1
    hasItem = true
  elseif itemType == ItemTypeDefine.Spray then
    isShowOwned = GetInst("ShopPaintDataManager"):CheckSprayPaintIsOwned(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.EntrySell then
    isShowOwned = GetInst("BroadcastMgr"):IsBroadcastGet(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.Bubble then
    isShowOwned = GetInst("ChatBubbleMgr"):IsBubbleGet(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.Role then
    local geniusLv = AccountManager:getAccountData():getGenuisLv(showId)
    local roleDef = DefMgr:getRoleDef(showId, geniusLv)
    isShowOwned = geniusLv and 0 <= geniusLv
  end
  if not isShowOwned and not isOnWareHouse and itemId then
    isOnWareHouse = hasItem and 0 < AccountManager:getAccountData():getAccountItemNum(itemId) or false
  end
  return isShowOwned, isOnWareHouse
end

g_OtherSeatInfo_Table = {}

function ChangeAvtarBodyModel(uin, seatID)
  seatID = tonumber(seatID)
  local skin_id = 0
  if not seatID then
    return skin_id
  end
  if ChangeModelManager and ChangeModelManager.HasActorModel and ChangeModelManager:HasActorModel(uin) then
    return skin_id
  end
  local seatInfo = {}
  if uin == AccountManager:getUin() then
    seatInfo = GetInst("ShopDataManager"):GetSkinSeatInfo(seatID)
    seatInfo = seatInfo or GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
    local seatInfoDef = next(seatInfo or {}) and seatInfo.def or {}
    skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfoDef)
    if ClientCurGame and ClientCurGame:isInGame() and 0 < skin_id then
      local model = AccountManager:getRoleModel()
      local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skin_id)
      local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
      if player then
        CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
      end
    end
  else
    table.insert(g_OtherSeatInfo_Table, {uin = uin, seatID = seatID})
  end
  return skin_id
end

function SetOtherPlayerAvatarModel()
  if #g_OtherSeatInfo_Table < 1 then
    return
  end
  threadpool:work(function()
    local data = g_OtherSeatInfo_Table[1]
    if ChangeModelManager and ChangeModelManager.HasActorModel and ChangeModelManager:HasActorModel(data.uin) then
      table.remove(g_OtherSeatInfo_Table, 1)
      return
    end
    local code, seatInfo = AccountManager:avatar_other_seat_info(data.uin, data.seatID)
    if CurWorld then
      seatInfo = seatInfo.def or seatInfo
      local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo)
      if 0 < skin_id then
        local model = 1
        local player = CurWorld:getActorMgr():findPlayerByUin(data.uin)
        local index = player:composePlayerIndex(model, 0, skin_id)
        if player then
          player:changePlayerModel(index, player:getBody():getMutateMob())
        end
      end
    end
    table.remove(g_OtherSeatInfo_Table, 1)
  end)
end
