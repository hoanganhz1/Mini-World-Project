local ShopRechargeCtrl = Class("ShopRechargeCtrl", ClassList.UIBaseCtrl)
local chargeIndex = 0
local WaitShowPayMessageBox = 0
local ServerChargeWait = false
local ServerChargeWaitTime = 0
local chargeMiniCoinNum = 0
local chargeMoney = 0
local HWRechargeRate
local ShopInterface_PayParam = {}
StorePayInfo = {OnePayInfo = nil}
g_payMiniCoinNum = 0
payProductId = "0"
payTradeId = "0"
curPayMode = 0

function ShopRechargeCtrl:Create(param)
  return ClassList.ShopRechargeCtrl.new(param)
end

function ShopRechargeCtrl:Init(param)
  self.define.isFirstEnter = param and param.isFirstEnter
  self.define.miniCoinBoxMaxNum = 10
  self.define.ns_ma = _G.ns_ma
  self.define.firstRechargeData = {}
  self.define.isHaveFirstCharge = false
  self.define.bShowRechargeGuide = false
  self.define.renewAmountlimit = 0
  self.define.miniCoinSubscribeAmount = 0
  self.define.curfee_id = 0
  self.define.buyItemTag = {
    default = 0,
    recommand = 1,
    discount = 2,
    subscription = 3,
    askfor = 4,
    unlimited = 5
  }
  self.define.cellSize = {
    width = 487,
    height = 133,
    interval = 10
  }
  self.define.listvSize = {w = 994, h = 432}
  self.define.firstRechargeReqTime = 180
  self.define.UseGPCommodityInfo = false
end

function ShopRechargeCtrl:configFirstRecharge()
  if ActivityMainCtrl and ActivityMainCtrl.RequestWelfareRewardData then
    ActivityMainCtrl:RequestWelfareRewardData("loop=1")
  end
  self.define.firstRechargeData.id = self.define.ns_ma.firstRechargeTaskId
  self.define.firstRechargeData.index = 51
  self.define.ns_ma.func.resetMAUI(self.define.firstRechargeData.index)
  if self.define.ns_ma.reward_list[self.define.firstRechargeData.id] ~= nil then
    self.define.firstRechargeData.stat = self.define.ns_ma.reward_list[self.define.firstRechargeData.id].stat or 0
  else
    self.define.firstRechargeData.stat = 0
  end
  if self.define.ns_ma.server_config[self.define.firstRechargeData.index] ~= nil then
    self.define.isHaveFirstCharge = true
    self.define.firstRechargeData.giftId = self.define.ns_ma.server_config[self.define.firstRechargeData.index][1].gift[1].id
  else
    self.define.isHaveFirstCharge = false
    self.define.firstRechargeData.giftId = 0
  end
end

function ShopRecharge_OnLoad()
end

function ShopRechargeCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PayResult, function(context)
    NewEventBridgeOldEvent(GameEventType.PayResult, context)
    arg1 = GameEventType.PayResult
    threadpool:work(function()
      ShopRecharge_OnEvent()
    end)
  end)
end

function ShopRechargeCtrl:Start()
end

function ShopRechargeCtrl:Refresh()
  self.model:LoadMiniCoinList()
  self.model:CheckRechargeGuide()
  self.model:GetRechargeLimitAndTotal()
  self.view:RationalConsumptionMessageBox()
  self.view:UpdateShopRechargeUIShowInfo(self.model:GetMonthRechargeData())
  if if_show_first_pay() then
    if ns_shop_config2.recharge_reward and ns_shop_config2.recharge_reward.second and ns_shop_config2.recharge_reward.second.limit then
      self.define.renewAmountlimit = ns_shop_config2.recharge_reward.second.limit
    end
    self.view:ShowNewRecharge()
  else
    self:configFirstRecharge()
    self.view:UpdateFirstRechargeFrame()
  end
  self.view:InitRechargeListView(self.model:GetMiniCoinListNum())
  standReportEvent("22", "SHOP_RECHARGE", "-", "view")
  standReportEvent("22", "SHOP_RECHARGE", "RechargeNote", "view")
  local apiId = GetClientInfo():getApiId()
  if apiId == 110 then
    gFunc_deleteStdioFile("QrTarget.png")
    gFunc_deleteStdioFile("QrTarget2.png")
  end
end

function ShopRechargeCtrl:Hide()
  if statisticID ~= nil and statisticStr ~= nil then
    statisticsGameEvent(statisticID, "%s", "NotCharge", "%s", statisticStr)
    statisticID = nil
    statisticStr = nil
  end
  activityRechargeRewardMgr:HideRechargeShopView()
end

function ShopRechargeCtrl:Show()
  self.define.isFirstEnter = false
  self:Refresh()
end

function ShopRechargeCtrl:ShowByRefresh()
  activityRechargeRewardMgr:ShowShopRecharge()
end

function ShopRechargeCtrl:Reset()
  if self.reqSubscriptionStatusThread then
    threadpool:kick(self.reqSubscriptionStatusThread)
    self.reqSubscriptionStatusThread = nil
  end
  self.define.curfee_id = 0
  if self.reqFirstRechargeThread then
    threadpool:kick(self.reqFirstRechargeThread)
    self.reqFirstRechargeThread = nil
  end
end

function ShopRechargeCtrl:ShopRechargeBoxBtnClicked()
  GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eShopPurchaseInfo)
  local apiId = GetClientInfo():getApiId()
  if apiId ~= 1 and not FunctionLimitCtrl:IsNormalBtnClick(FunctionType.PAY) then
    return
  end
  local index = this:GetClientUserData(0)
  if index == 0 then
    return
  end
  if apiId == 5 then
    ShowGameTips(GetS(100511, 3))
    return
  end
  if 0 < index then
    local miniCoinTab = self.model:GetMiniCoinTabByIndex(index)
    if miniCoinTab.Tag == self.define.buyItemTag.subscription then
      GetInst("blackboardMgr"):write_update(GameEnum.eBlackboardKey.eShopPurchaseInfo, {standby2 = 1})
      self:MiniCoinSubscribeBtn_OnClick(miniCoinTab)
    elseif miniCoinTab.Tag == self.define.buyItemTag.askfor then
      self:MiniCoinAskFor_OnClicked(miniCoinTab)
      standReportEvent("22", "SHOP_RECHARGE", "MinicoinAsk", "click")
    elseif miniCoinTab.Tag == self.define.buyItemTag.unlimited then
      GetInst("blackboardMgr"):write_update(GameEnum.eBlackboardKey.eShopPurchaseInfo, {standby2 = 2})
      if miniCoinTab.url then
        open_http_link(miniCoinTab.url)
        standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "click", {standby1 = 0, standby2 = 2})
        ReportEventToAppsFlyerByCharge("22", "SHOP_RECHARGE", "RechargeGear", "click", 0)
      end
    else
      GetInst("blackboardMgr"):write_update(GameEnum.eBlackboardKey.eShopPurchaseInfo, {standby2 = 0})
      self:BuyMiniCoin(index)
    end
  end
end

function ShopRechargeCtrl:UpPayInfo()
  self.define.GPCommodityInfoUsable = false
  self.model.data.GPCommodityInfo = nil
  self.model:LoadMiniCoinList()
  if IsUIFrameShown("ShopRecharge") then
    self.view:InitRechargeListView(self.model:GetMiniCoinListNum())
  end
end

function ShopRechargeCtrl:BuyMiniCoin(index)
  self.activeBuyMiniCoinOnce = true
  if AccountManager:getAccountData():isPaying() then
    ShowGameTips(GetS(534), 3)
    return
  end
  if 0 < index then
    SetChargeIndex(index)
    local miniCoinTab = self.model:GetMiniCoinTabByIndex(index)
    if not miniCoinTab then
      Log("MiniCoinTab is nil")
      return
    end
    if miniCoinTab and miniCoinTab.Num then
      chargeMiniCoinNum = miniCoinTab.Num
    end
    GetInst("blackboardMgr"):write_update(GameEnum.eBlackboardKey.eShopPurchaseInfo, {
      standby1 = miniCoinTab.Num,
      standby3 = miniCoinTab.Cost
    })
    self:BuyMiniCoinTipsFrame_OnShow()
    standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "click", {
      standby1 = miniCoinTab.Num,
      standby2 = 0
    })
    ReportEventToAppsFlyerByCharge("22", "SHOP_RECHARGE", "RechargeGear", "click", miniCoinTab.Num)
  end
end

function ShopRechargeCtrl:Register()
end

function ShopRechargeCtrl:SetWaitShowPayMessageBox(value)
  WaitShowPayMessageBox = value
end

function ShopRecharge_OnEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if arg1 == "GIE_PAY_RESULT" then
    DebugRechargePrint("GIE_PAY_RESULT callback start")
    local MessageBoxFrame = getglobal("MessageBoxFrame")
    WaitShowPayMessageBox = 0
    if MessageBoxFrame:IsShown() and (MessageBoxFrame:GetClientString() == "\229\133\133\229\128\188\229\174\162\230\136\183\231\171\175\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131" or MessageBoxFrame:GetClientString() == "\229\186\148\231\148\168\229\174\157\230\148\175\228\187\152\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131") then
      MessageBoxFrame:Hide()
    end
    local ge = GameEventQue:getCurEvent()
    local result = ge.body.paydata.result
    payProductId = ge.body.paydata.productId
    payTradeId = ge.body.paydata.tradeId
    DebugRechargePrint("GIE_PAY_RESULT paydata ==", result, payProductId, payTradeId)
    if GetInst("ShopDataManager"):FindMiniCoinSubscriptionProductID(payProductId) then
      DebugRechargePrint("GIE_PAY_RESULT MiniCoinSubs path ")
      if getglobal("ShopRecharge"):IsShown() then
        local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
        if result == 1 then
          standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Buy", "purchase_succeed")
          StoreMsgBox(9, GetS(70638), GetS(70637), -4)
          if shopRechargeCtrl then
            shopRechargeCtrl:ReqSubscriptionStatus()
            standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "purchase_succeed", {
              standby1 = shopRechargeCtrl.define.miniCoinSubscribeAmount,
              standby2 = 1
            })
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
      DebugRechargePrint("GIE_PAY_RESULT not MiniCoinSubs path ")
      if result == 0 or result == 2 or result == 3 or result == 4 then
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
              self:ShopRechargeBlockarkVetThaiPayBtnClicked()
            elseif cur_lang == 0 then
            end
          else
            ShowGameTips(GetS(6569), 3)
          end
        elseif result == 4 then
          ShowGameTips(GetS(6568), 3)
        else
          DebugRechargePrint("GIE_PAY_RESULT sdk pay error code == " .. tostring(result))
          ShowGameTips(GetS(266) .. "(" .. tostring(result) .. ")", 3)
        end
        DebugRechargePrint("GIE_PAY_RESULT try notifyserverclearcharge ")
        AccountManager:getAccountData():notifyServerClearCharge()
      elseif result == 1 then
        DebugRechargePrint("GIE_PAY_RESULT try notifyservercharge g_payMiniCoinNum = ", g_payMiniCoinNum)
        local apiId = GetClientInfo():getApiId()
        if 0 < g_payMiniCoinNum or IsIosPlatform() then
          NotifyServerCharge()
        end
      elseif result == 5 then
        DebugRechargePrint("GIE_PAY_RESULT GoogleOrderQuery finish, No unconsume")
        ShowGameTips(GetS(55083), 3)
      elseif result == 6 then
        DebugRechargePrint("ShopInterface_OnEvent GoogleOrderQuery finish, No unconsume && order not your")
        MessageBox(4, "\230\138\177\230\173\137\239\188\140\229\189\147\229\137\141\229\149\134\229\147\129\230\156\137\228\184\128\231\172\148\232\174\162\229\141\149\229\176\154\230\156\170\229\174\140\230\136\144\239\188\140\228\189\134\228\184\141\230\152\175\228\189\160\231\154\132\n\t\t\t\txxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx(" .. tostring(result) .. ")", nil, nil, true)
      elseif result == 7 then
        ShowGameTips(GetS(55083), 3)
      else
        MessageBox(4, GetS(266) .. "(" .. tostring(result) .. ")", nil, nil, true)
      end
    end
  end
end

function ShopRechargeCtrl:ShopRechargeBoxBuyBtnClicked()
  local index = this:GetParentFrame():GetClientUserData(0)
  if index == 0 then
    return
  end
  self:BuyMiniCoin(index)
end

function ShopRechargeCtrl:ShopRechargeAccountBtnClicked()
  if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
    OpenActivateAccountPanel("Activate")
  else
    SetAccountLoginFrame(1)
  end
end

function ShopRechargeCtrl:ShopRecharge7k7kChargeBtnClicked()
  SdkManager:BrowserShowWebpage("http://pay.web.7k7k.com/gzhy")
end

function ShopRechargeCtrl:ShopRechargeBlockarkVetThaiPayBtnClicked()
  if ns_version.yn_pay_url then
    open_pay_link(ns_version.yn_pay_url, "posting")
  end
end

function ShopRechargeCtrl:ShopRechargeUpdate()
  if 0 < WaitShowPayMessageBox then
    WaitShowPayMessageBox = WaitShowPayMessageBox - arg1
    if WaitShowPayMessageBox <= 0 then
      if GetClientInfo():getApiId() == 21 then
        MessageBox(12, GetS(724))
        SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
        getglobal("MessageBoxFrame"):SetClientString("\229\186\148\231\148\168\229\174\157\230\148\175\228\187\152\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131")
      elseif GetClientInfo():getApiId() == 60 or GetClientInfo():getApiId() == 44 then
      else
        self:PopRechargeWaitPanel()
      end
    end
  end
  if ServerChargeWait then
    ServerChargeWaitTime = ServerChargeWaitTime + arg1
    local time = 5
    if curPayMode == 1 then
      time = 10
    end
    if time <= ServerChargeWaitTime then
      ServerChargeWait = false
      ServerChargeWaitTime = 0
      RequestOneServerCharge()
    end
  end
end

function ShopRechargeCtrl:PopRechargeWaitPanel()
  DebugRechargePrint("ShopRechargeCtrl:ShopRechargeUpdate" .. GetS(789))
  MessageBox(13, GetS(789) .. "(0)")
  SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMiniCoin", MNSandbox.SandboxContext())
  getglobal("MessageBoxFrame"):SetClientString("\229\133\133\229\128\188\229\174\162\230\136\183\231\171\175\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131")
end

function ShopRechargeCtrl:GetMiniCoinList()
  if self.model:GetMiniCoinList() then
    return self.model:GetMiniCoinList()
  else
    self.model:LoadMiniCoinList()
    return self.model:GetMiniCoinList()
  end
end

function ShopRechargeCtrl:GetMiniCoinListFromDef()
  if self.model:GetMiniCoinListFromDef() then
    return self.model:GetMiniCoinListFromDef()
  else
    self.model:LoadMiniCoinList()
    return self.model:GetMiniCoinListFromDef()
  end
end

function ShopRechargeCtrl:FirstRechargeGetBtn_OnClick()
  OldMAFBtnGet_OnClickFunc(self.define.firstRechargeData.index)
  self:configFirstRecharge()
  self.view:UpdateFirstRechargeFrame()
end

function ShopRechargeCtrl:ConsumeTips2_OnClick()
  getglobal("BuyMiniCoinHelpFrame"):Show()
  getglobal("BuyMiniCoinHelpFrameTitleName"):SetText(GetS(30182))
  standReportEvent("22", "SHOP_RECHARGE", "RechargeNote", "click")
end

function ShopRechargeCtrl:GetFirstRechargeMinCoin()
  local minicoinList = self.model:GetMiniCoinList()
  local miniCoinTab
  local index = 0
  for k, j in pairs(minicoinList) do
    if j.Tag == self.define.buyItemTag.recommand or j.Tag == self.define.buyItemTag.discount or j.Tag == self.define.buyItemTag.default then
      if miniCoinTab == nil then
        miniCoinTab = j
        index = k
      end
      if j.Cost < miniCoinTab.Cost then
        miniCoinTab = j
        index = k
      end
    end
  end
  return index, miniCoinTab
end

function ShopRechargeCtrl:NewFirstRechargeGetBtn_OnClick()
  local miniCoinTab
  local index = 0
  index, miniCoinTab = self:GetFirstRechargeMinCoin()
  local apiId = GetClientInfo():getApiId()
  if apiId ~= 1 and not FunctionLimitCtrl:IsNormalBtnClick(FunctionType.PAY) then
    return
  end
  if index == 0 then
    return
  end
  if apiId == 5 then
    ShowGameTips(GetS(100511, 3))
    return
  end
  if 0 < index then
    self:BuyMiniCoin(index)
    standReportEvent("22", "SHOP_RECHARGE", "RechargeImmediately", "click", {
      standby1 = miniCoinTab.Num
    })
  end
end

function ShopRechargeCtrl:HideNewRecharge()
  self.view:HideNewRecharge()
end

function ShopRechargeCtrl:NewFirstGetAward_OnClick()
  GetInst("UIManager"):Open("ShopFirstRecharge")
end

function ShopRechargeCtrl:UpdateFirstRechargeStatus(result)
  if result == 0 then
    local standReportData = GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eShopPurchaseInfo)
    if standReportData then
      standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "purchase_succeed", {
        standby1 = payMiniCoinNum,
        standby2 = 0,
        cid = standReportData.cid,
        standby3 = standReportData.standby3
      })
    end
    GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eShopPurchaseInfo)
  else
    standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "purchase_failed", {standby1 = payMiniCoinNum, standby2 = 0})
  end
  local showType = newfirstrecharge_status.rechargeType
  if newfirstrecharge_status and showType ~= nil and newfirstrecharge_status.isShowRenew ~= false then
    if showType == 0 and newfirstrecharge_status.first_charge_status ~= 2 then
      if result == 0 then
        self:ReqFirstRechargeStatus(showType)
        standReportEvent("9908", "FIRSTPAYREWARD_TOP", "RechargeImmediately", "purchase_succeed", payMiniCoinNum)
      else
        standReportEvent("9908", "FIRSTPAYREWARD_TOP", "RechargeImmediately", "purchase_failed", payMiniCoinNum)
      end
    elseif showType == 0 and newfirstrecharge_status.first_charge_status == 2 or showType == 1 and newfirstrecharge_status.second_charge_status ~= 2 then
      if result == 0 then
        self:ReqFirstRechargeStatus(showType)
        standReportEvent("9909", "PAYREWARDAGAIN_TOP", "RechargeImmediately", "purchase_succeed", payMiniCoinNum)
      else
        standReportEvent("9909", "PAYREWARDAGAIN_TOP", "RechargeImmediately", "purchase_failed", payMiniCoinNum)
      end
    end
  end
end

function ShopRechargeCtrl:ReqFirstRechargeStatus(showType)
  threadpool:wait(1)
  
  local function func()
    if newfirstrecharge_status.rechargeType == 0 and newfirstrecharge_status.first_charge_status == 1 or newfirstrecharge_status.rechargeType == 1 and newfirstrecharge_status.second_charge_status > self.define.renewAmountlimit then
      if self.reqFirstRechargeThread then
        threadpool:kick(self.reqFirstRechargeThread)
        self.reqFirstRechargeThread = nil
      end
      return
    end
    GetInst("ShopService"):ReqFirstRechargeStatus(function(ret)
      if ret and ret.ret == ErrorCode.OK then
        print("merci ret 2", ret)
        local charge_status = {
          rechargeType = ret.type,
          first_charge_status = ret.first_charge_status,
          second_charge_status = ret.second_charge_status,
          amount = ret.amount,
          isShowRenew = true
        }
        local lastamount = 0
        if newfirstrecharge_status.rechargeType == 1 then
          lastamount = newfirstrecharge_status.amount
        end
        newfirstrecharge_status = charge_status
        if charge_status.rechargeType == 0 and charge_status.first_charge_status == 1 or charge_status.rechargeType == 1 and lastamount <= charge_status.amount then
          if self.reqFirstRechargeThread then
            threadpool:kick(self.reqFirstRechargeThread)
            self.reqFirstRechargeThread = nil
          end
          local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
          if shopRechargeCtrl then
            shopRechargeCtrl.view:ShowNewRecharge()
          end
          local shopFirstRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopFirstRecharge")
          if shopFirstRechargeCtrl then
            shopFirstRechargeCtrl.view:UpdateBtnStatus(showType, charge_status)
          end
          ActivityRoomRefresh()
          MiniLobbyFrame_ShowFirstRechargeBtn(charge_status)
        end
      end
    end)
  end
  
  self.reqFirstRechargeThread = threadpool:timer(self.define.firstRechargeReqTime, 3, func, nil)
end

function ShopRechargeCtrl:BuyMiniCoinHelpFrame_OnShow()
  getglobal("BuyMiniCoinHelpFrameBkg"):SetSize(690, 440)
  getglobal("BuyMiniCoinHelpFrameTitle"):SetSize(690, 56)
  getglobal("BuyMiniCoinHelpFrameBox"):SetSize(650, 360)
  getglobal("BuyMiniCoinHelpFrameBoxPlane"):SetSize(650, 360)
  local rich = getglobal("BuyMiniCoinHelpFrameBoxContent")
  rich:resizeRect(650, 26)
  rich:SetText(GetS(30180), 61, 69, 70)
  rich:ScrollFirst()
  rich:SetWidth(650)
end

function ShopRechargeCtrl:PayMiniCoin(miniTab)
  local cost = miniTab.Cost
  g_payMiniCoinNum = miniTab.Num
  ChargeMiniCoins(miniTab.Name, cost, miniTab.ID)
end

function ShopRechargeCtrl:BuyMiniCoinTipsFrameContinueBtn_Click()
  getglobal("BuyMiniCoinTipsFrame"):Hide()
  local miniCoinTab = self.model:GetMiniCoinTabByIndex(chargeIndex)
  self:PayMiniCoin(miniCoinTab)
end

function ShopRechargeCtrl:BuyMiniCoinTipsFrameBackBtn_OnClick()
  getglobal("BuyMiniCoinTipsFrame"):Hide()
end

function ShopRechargeCtrl:MiniCoinSubscribeBtn_OnClick(miniCoinTab)
  if ns_shop_config2.ProductInfo then
    local data = ns_shop_config2.ProductInfo[miniCoinTab.ID]
    if data then
      local curdata = GetInst("ShopDataManager"):GetRechargeProductInfo()
      local content = ""
      self.define.miniCoinSubscribeAmount = 0
      for i = 1, #curdata do
        if curdata[i].ID == miniCoinTab.ID then
          content = GetS(curdata[i].ProductID, curdata[i].Cost)
          self.define.miniCoinSubscribeAmount = curdata[i].Cost
          break
        end
      end
      local isOpenRealName = GetInst("ShopConfig"):IsOpenRealNameSubscription()
      if isOpenRealName then
        if SdkManager:check_realname_auth(self.define.miniCoinSubscribeAmount) then
          self.define.curfee_id = miniCoinTab.ID
          standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "click", {
            standby1 = self.define.miniCoinSubscribeAmount,
            standby2 = 1
          })
          ReportEventToAppsFlyerByCharge("22", "SHOP_RECHARGE", "RechargeGear", "click", self.define.miniCoinSubscribeAmount)
          GetInst("UIManager"):Open("ShopSubscriptionExplain", {timeSlotData = data, productContent = content})
        end
      else
        self.define.curfee_id = miniCoinTab.ID
        standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "click", {
          standby1 = self.define.miniCoinSubscribeAmount,
          standby2 = 1
        })
        ReportEventToAppsFlyerByCharge("22", "SHOP_RECHARGE", "RechargeGear", "click", self.define.miniCoinSubscribeAmount)
        GetInst("UIManager"):Open("ShopSubscriptionExplain", {timeSlotData = data, productContent = content})
      end
    end
  end
end

function ShopRechargeCtrl:BuyMiniCoinHelpFrame_OnShow2()
  local rich = getglobal("BuyMiniCoinHelpFrameBoxContent")
  rich:SetText(GetS(30180), 61, 69, 70)
  rich:ScrollFirst()
end

function ShopRechargeCtrl:ReqSubscriptionStatus()
  threadpool:wait(2)
  
  local function func()
    GetInst("ShopService"):ReqPlayerSubscriptionStatus(function(ret)
      if ret and ret[1].ret and ret[1].ret == 0 and ret.data_info and next(ret.data_info) then
        local subscriptionStatus = GetInst("ShopDataManager"):GetOrSubscriptionStatus()
        if not next(subscriptionStatus) then
          if self.reqSubscriptionStatusThread then
            threadpool:kick(self.reqSubscriptionStatusThread)
            self.reqSubscriptionStatusThread = nil
          end
          self.define.curfee_id = 0
          GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
          local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
          if shopRechargeCtrl then
            shopRechargeCtrl:Refresh()
          end
        else
          local count1 = 0
          local count2 = 0
          for k1, v1 in pairs(subscriptionStatus) do
            count1 = count1 + 1
          end
          for k2, v2 in pairs(ret.data_info) do
            count2 = count2 + 1
          end
          if count1 ~= count2 then
            if self.reqSubscriptionStatusThread then
              threadpool:kick(self.reqSubscriptionStatusThread)
              self.reqSubscriptionStatusThread = nil
            end
            self.define.curfee_id = 0
            GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
            local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
            if shopRechargeCtrl then
              shopRechargeCtrl:Refresh()
            end
          else
            local newData = ret.data_info
            if subscriptionStatus[self.define.curfee_id] and newData[self.define.curfee_id] and subscriptionStatus[self.define.curfee_id].VaildTimeStamp ~= newData[self.define.curfee_id].VaildTimeStamp then
              if self.reqSubscriptionStatusThread then
                threadpool:kick(self.reqSubscriptionStatusThread)
                self.reqSubscriptionStatusThread = nil
              end
              self.define.curfee_id = 0
              GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
              local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
              if shopRechargeCtrl then
                shopRechargeCtrl:Refresh()
              end
            end
          end
        end
      end
    end)
  end
  
  self.reqSubscriptionStatusThread = threadpool:timer(10, 2, func, nil)
end

function ShopRechargeCtrl:MiniCoinAskFor_OnClicked(miniCoinData)
  GetInst("UIManager"):Open("ShopAskForGift", {
    miniCoinList = self.model:GetMiniCoinAskForList()
  })
end

function ShopRechargeCtrl:ShopRecharge_TableCellAtIndex(tableView, index)
  return self.view:ShopRecharge_TableCellAtIndex(tableView, index)
end

function ShopRechargeCtrl:ShopRecharge_NumberOfCellsInTableView(tableView)
  return self.model:GetMiniCoinListNum()
end

function ShopRechargeCtrl:ShopRecharge_TableCellSizeForIndex(tableView, index)
  local column = index % 2
  local xOffset = column * (self.define.cellSize.width + self.define.cellSize.interval)
  return xOffset, 10, self.define.cellSize.width, self.define.cellSize.height
end

function ShopRechargeCtrl:BuyMiniCoinTipsFrame_OnShow()
  local miniCoinTab = self.model:GetMiniCoinTabByIndex(chargeIndex)
  if ns_shop_config2 and ns_shop_config2.Recharge_Points_Apiids and miniCoinTab.Tag > 0 then
    local finder_ = "," .. GetClientInfo():getApiId() .. ","
    local ret = string.find("," .. ns_shop_config2.Recharge_Points_Apiids .. ",", finder_)
    if ret ~= nil then
      getglobal("BuyMiniCoinTipsFrame"):Show()
      SetItemIcon(getglobal("BuyMiniCoinTipsFrameIcon"), miniCoinTab.IconId)
      getglobal("BuyMiniCoinTipsFrameTitleText"):SetText(GetS(30178), 55, 54, 47)
    else
      self:PayMiniCoin(miniCoinTab)
    end
  else
    self:PayMiniCoin(miniCoinTab)
  end
end

function ShopRechargeHelpFrame_OnShow()
  if GetClientInfo():getApiId() == 3 or GetClientInfo():getApiId() == 34 then
    getglobal("ShopRechargeHelpFrameBoxDesc"):SetText(GetS(1087), 61, 69, 70)
  elseif GetClientInfo():getApiId() > 300 and GetClientInfo():getApiId() < 500 then
    getglobal("ShopRechargeHelpFrameBoxDesc"):SetText(GetS(3294), 61, 69, 70)
  elseif GetClientInfo():getApiId() == 7 then
    getglobal("ShopRechargeHelpFrameBoxDesc"):SetText(GetS(8047), 61, 69, 70)
  else
    getglobal("ShopRechargeHelpFrameBoxDesc"):SetText(GetS(726), 61, 69, 70)
  end
  local height = getglobal("ShopRechargeHelpFrameBoxDesc"):GetTotalHeight()
  height = 240 < height and height or 240
  getglobal("ShopRechargeHelpFrameBoxPlane"):SetHeight(height)
  getglobal("ShopRechargeHelpFrameBoxDesc"):SetHeight(height)
end

function GetHuaweiLoginFlag()
  if GetClientInfo():isAndroid() then
    local flag = InvocationBuilder():setSignature("()Z"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("luaGetLoginFlag"):build():invokeStatic():getBoolean()
    local print = Android:Localize(Android.SITUATION.PAYMENT)
    print("luaGetLoginFlag: " + flag)
    return flag
  end
  return false
end

function GetHuaweiPricesInfo()
  if not GetClientInfo():isAndroid() then
    return {}
  end
  local str = InvocationBuilder():setSignature("()Ljava/lang/String;"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("luaGetProductPrices"):build():invokeStatic():getString()
  print("GetHuaweiPricesInfo", str)
  local split_char = "|"
  local tab = {}
  while true do
    local pos = string.find(str, split_char)
    if not pos then
      local size_t = #tab
      table.insert(tab, size_t + 1, str)
      break
    end
    local sub_str = string.sub(str, 1, pos - 1)
    local size_t = #tab
    table.insert(tab, size_t + 1, sub_str)
    local t = string.len(str)
    str = string.sub(str, pos + 1, t)
  end
  return tab
end

function GetBusinessCode(tradeid)
  if tradeid == 12 then
    return "001"
  elseif tradeid == 14 then
    return "003"
  elseif tradeid == 15 then
    return "004"
  elseif tradeid == 16 then
    return "005"
  elseif tradeid == 20 then
    return "battlepass_10014"
  elseif tradeid == 201 then
    return "battlepass_10015"
  elseif tradeid == 202 then
    return "battlepass_10016"
  elseif tradeid == 10001 then
    return "subscription_10001"
  elseif tradeid == 10004 then
    return "subscription_10004"
  elseif tradeid == 10007 then
    return "subscription_10007"
  else
    return "001"
  end
end

function GetServerNotify(payType)
  local apiId = GetClientInfo():getApiId()
  if apiId == 1 or IsMiniCps(apiId) or apiId == 49 then
    if payType == 0 then
      return 2
    elseif payType == 1 then
      return 14
    elseif payType == 2 then
      return 22
    end
  elseif payType == 0 then
    local imsi = GetClientInfo():getImsi()
    if imsi == 3 then
      curPayMode = 1
      return 8
    elseif imsi == 2 then
      return 7
    else
      return 1
    end
  elseif apiId == 36 then
    return 3
  elseif apiId == 9 then
    return 4
  elseif apiId == 8 or apiId == 17 or apiId == 18 or apiId == 19 then
    return 5
  elseif apiId == 12 then
    return 6
  elseif apiId == 15 then
    return 9
  elseif apiId == 13 then
    return 10
  elseif apiId == 14 then
    return 11
  elseif apiId == 3 or apiId == 34 then
    return 12
  elseif apiId == 11 then
    return 13
  elseif apiId == 10 or apiId == 20 then
    return 15
  elseif apiId == 35 then
    return 16
  elseif apiId == 21 or apiId == 22 or apiId == 24 or apiId == 25 then
    return 17
  elseif apiId == 2 then
    return 18
  elseif apiId == 47 then
    return 19
  elseif apiId == 101 then
    return 20
  elseif apiId == 49 then
    return 21
  elseif apiId == 29 then
    return 22
  elseif apiId == 7 then
    return 23
  elseif apiId == 44 then
    return 24
  elseif 101 < apiId and apiId < 125 then
    return 25
  elseif apiId == 32 then
    return 26
  end
  return 0
end

function SaveRegionCurrencyRate()
  if HWRechargeRate and HWRechargeRate.RateTable then
    return
  end
  if GetClientInfo():getApiId() ~= 336 then
    return
  end
  if not HWRechargeRate then
    HWRechargeRate = loadwwwcache("res.HWRechargeRate")
  end
  if not HWRechargeRate or not HWRechargeRate.RateTable then
    return
  end
  local HWRechargeRate = HWRechargeRate
  for i = 1, #HWRechargeRate.RateTable do
    local rateTable = HWRechargeRate.RateTable[i]
    if GetClientInfo():isAndroid() and rateTable and rateTable.CountryCode and rateTable.Rate then
      InvocationBuilder():setSignature("(Ljava/lang/String;D)V"):setMethodName("saveRegionCurrencyRate"):setClassName("org/appplay/lib/ClientMethodCommonApi"):addString(tostring(rateTable.CountryCode)):addDouble(tonumber(rateTable.Rate)):build():invokeStatic()
    end
  end
end

function NotEnoughMiniCoinCharge(btnName, cost)
  local apiId = GetClientInfo():getApiId()
  local cur_lang = get_game_lang()
  if btnName == "right" then
    if AccountManager:getAccountData():isPaying() then
      ShowGameTips(GetS(534), 3)
    elseif isAbroadEvn() and IsMiniCps(apiId) and cur_lang ~= 0 then
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.recharge)
      return
    elseif apiId == 310 and cur_lang ~= 0 then
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.recharge)
      return
    elseif apiId == 410 then
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.recharge)
      return
    else
      local miniDef = GetCostByTipNum(cost)
      if miniDef ~= nil then
        g_payMiniCoinNum = miniDef.Num
        ChargeMiniCoins(miniDef.Name, miniDef.Cost, miniDef.ID)
      end
    end
  end
end

function ChargeMiniCoins(name, money, tradeid)
  ShopInterface_PayParam = {}
  if not GetInst("UIManager"):GetCtrl("ShopRecharge") then
    GetInst("UIManager"):Open("ShopRecharge")
    GetInst("UIManager"):Close("ShopRecharge")
  end
  local apiId = GetClientInfo():getApiId()
  if apiId ~= 1 and not FunctionLimitCtrl:IsNormalBtnClick(FunctionType.PAY) then
    if not AccountSafetyCheck:MiniAutonymCheckState() then
      ShowGameTips(GetS(22033))
    end
    return
  end
  local payType = 0
  if IsBetaEnv() then
    ShowGameTips(GetS(3765), 3)
    return 0
  end
  if ns_version and ns_version.recharge and ns_version.recharge.close_list then
    local apiid_ = "," .. GetClientInfo():getApiId() .. ","
    if string.find("," .. ns_version.recharge.close_list .. ",", apiid_) then
      if IsOverseasVer() then
        ShowGameTips(GetS(4519), 3)
      else
        ShowGameTips(GetS(4849), 3)
      end
      return 0
    end
  end
  if apiId == 122 then
    AccountManager:data_update()
    http_openBrowserUrl(ClientUrl:GetUrlString("HttpCharge7k7k", "s=1&uid=") .. GetClientInfo():getEnterParam("userid"))
    return
  elseif apiId == 123 then
    AccountManager:data_update()
    http_openBrowserUrl(ClientUrl:GetUrlString("HttpCharge2144", ""))
    return
  elseif apiId == 124 then
    AccountManager:data_update()
    return
  elseif apiId == 125 then
    AccountManager:data_update()
    return
  elseif apiId == 126 then
    AccountManager:data_update()
    GetClientInfo():go360PayUrl(ClientUrl:GetUrlString("HttpCharge360", "gkey=mnsj&skey=S1&qid=") .. GetClientInfo():getEnterParam("qid"))
    return
  elseif apiId == 127 then
    AccountManager:data_update()
    http_openBrowserUrl(ClientUrl:GetUrlString("HttpChargeAipai", "code=10100&server=1&uid=") .. GetClientInfo():getEnterParam("username"))
    return
  elseif apiId == 102 then
    AccountManager:data_update()
    GetClientInfo():SendProductPayInfoToWeGameSDK(tradeid, name, money)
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
    GetClientInfo():SendProductPayInfoToSteam(tradeid, name, money)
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
  elseif apiId == 128 then
    AccountManager:data_update()
    return
  end
  if SdkManager:hasTPPay() then
    if apiId == 1 or IsMiniCps(apiId) or apiId == 49 then
      SetPayInfo(name, money, tradeid)
      getglobal("ChoosePayTypeFrame"):Show()
      return
    end
    payType = 1
  else
    if apiId ~= 4 and apiId ~= 5 and apiId ~= 6 and not IsIosPlatform() and not GetClientInfo():isHarmony() then
      if GetClientInfo():getImsi() == 0 then
        ShowGameTips(GetS(967), 3)
        return
      elseif GetClientInfo():getImsi() == 1 then
        ShowGameTips(GetS(885), 3)
        return
      end
    end
    if GetClientInfo():isHarmony() then
      ShowGameTips(GetS(100511, 3))
      return
    end
  end
  TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Launch, ETechRecordCode.OK)
  if CheckIsGoogleBilling40Enable and CheckIsGoogleBilling40Enable() and GoogleNewPay then
    ShopInterface_miniCoinBuying = true
    ShopInterface_googlePayParam = {
      name = name,
      money = money,
      tradeid = tradeid,
      payType = payType
    }
    DebugRechargePrint("ChargeMiniCoins try GoogleNewPay", ShopInterface_miniCoinBuying, name, money, tradeid, payType)
    GoogleNewPay(tradeid)
    return
  elseif not CheckChannelPayOrder() then
    ShopInterface_PayParam = {
      name = name,
      money = money,
      tradeid = tradeid,
      payType = payType
    }
    return
  end
  SdkPay(name, money, tradeid, payType)
end

function SdkPay(name, money, tradeid, type)
  DebugRechargePrint("SdkPay start", name, money, tradeid, type)
  threadpool:work(SaveRegionCurrencyRate)
  if AccountManager.recharge_retry then
    local code, miniCoin = AccountManager:recharge_retry()
    if code ~= 0 then
      print("AccountManager:recharge_retry() code:", code)
      ShowGameTips(GetS(1019))
      return
    elseif miniCoin ~= 0 then
      print("AccountManager:recharge_retry() miniCoin:", miniCoin)
      ShowGameTips(GetS(1018, miniCoin))
      return
    end
  end
  local apiId = GetClientInfo():getApiId()
  if apiId == 2 and not IsTPLogin() then
    StorePayInfo.OnePayInfo = {
      Name = name,
      Money = money,
      TradeId = tradeid,
      Type = type
    }
    TP4399LoginType = 2
    SdkManager:sdkLogin()
  end
  if type == 0 then
    if GetChannelConfig():getVersionParamInt("SmsPay", 1) ~= 1 then
      local text = GetS(781)
      if apiId == 1 or IsMiniCps(apiId) then
        text = GetS(785)
        ShowGameTipsWithoutFilter(text, 3)
      else
        ShowGameTips(text, 3)
      end
      return
    end
  elseif type == 1 then
    if GetChannelConfig():getVersionParamInt("SdkPay", 1) ~= 1 then
      local text = GetS(782)
      if apiId == 1 or IsMiniCps(apiId) then
        text = GetS(786)
      end
      ShowGameTips(text, 3)
      return
    end
  elseif type == 2 and GetChannelConfig():getVersionParamInt("QQWalletPay", 1) ~= 1 and (apiId == 1 or IsMiniCps(apiId)) then
    local text = GetS(3578)
    ShowGameTips(text, 3)
    return
  end
  curPayMode = 0
  local serverNotify = GetServerNotify(type)
  local businessCode = GetBusinessCode(tradeid)
  payProductId = tradeid
  Log("SdkManager:pay")
  if not AccountManager:isLogin() then
    ShowGameTips(GetS(1073), 3)
    return
  end
  local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
  if shopRechargeCtrl and shopRechargeCtrl.define.bShowRechargeGuide then
    local shopRechargeModel = shopRechargeCtrl.model
    local miniCoinList = shopRechargeModel:GetMiniCoinList()
    local rechargeData = shopRechargeModel:GetMonthRechargeData()
    if miniCoinList and rechargeData and 0 < rechargeData.limit and money > rechargeData.limit - rechargeData.total and 0 < rechargeData.limit - rechargeData.total then
      if not getglobal("ShopRechargeGuide"):IsShown() then
        GetInst("UIManager"):Open("ShopRechargeGuide", {monthRechargeData = rechargeData, rechargeItemList = miniCoinList})
        return
      end
    elseif getglobal("ShopRechargeGuide"):IsShown() then
      GetInst("UIManager"):Close("ShopRechargeGuide")
    end
  end
  TechRecordUtils.RecordReq("22", ETechRecordType.App_Pay_Create_Internal_OrderID, ETechRecordCode.OK)
  IsBattlePassPay = -1
  local ret, reason = SdkManager:pay(name, money, tradeid, type, serverNotify, businessCode)
  chargeMoney = money
  DebugRechargePrint("SdkManager:pay return:" .. tostring(ret))
  local socketState = AccountManager.conn and AccountManager.conn.state
  if ret == -999 then
    local account = SdkManager.account
    local orderid = account and account.order_info and account.order_info.order and account.order_info.order.OrderID
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Create_Internal_OrderID, ret, {
      detail = reason,
      orderid = orderid,
      socketState = socketState
    })
    ShowGameTips(GetS(534), 3)
  elseif ret == ErrorCode.OK then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Create_Internal_OrderID, ETechRecordCode.OK, {detail = reason})
    TechRecordUtils.RecordReq("22", ETechRecordType.App_Pay_SDK_Process)
    local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
    if shopRechargeCtrl and shopRechargeCtrl.view.root:IsShown() then
      WaitShowPayMessageBox = 1
    end
    threadpool:delay(2, function()
      activityRechargeRewardMgr:PullMsg()
    end)
    ReqFirstRechargeStatusOnPC()
  elseif ret == 1001 then
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Create_Internal_OrderID, ret, {
      detail = reason,
      socketState = socketState,
      name = name,
      money = money,
      tradeid = tradeid
    })
  else
    TechRecordUtils.RecordResp("22", ETechRecordType.App_Pay_Create_Internal_OrderID, ret, {
      detail = reason,
      socketState = socketState,
      name = name,
      money = money,
      tradeid = tradeid
    })
    ShowGameTips(GetS(631), 3)
  end
end

function CheckChannelPayOrder()
  if GetClientInfo():isAndroid() and GetClientInfo():getApiId() == GameEnum.eGameApiId.eHonor then
    g_ASLog("----CheckChannelPayOrder---->>>1")
    local filePath = "org/appplay/lib/ClientMethodCommonApi"
    local method = "checkPayOrder"
    InvocationBuilder():setClassName(filePath):setMethodName(method):setSignature("()V"):build():invokeStatic()
    g_ASLog("----CheckChannelPayOrder---->>>2", code)
    return false
  end
  return true
end

function ChannelSdkPay()
  g_ASLog("----ChannelSdkPay---->>>1")
  if GetClientInfo():getApiId() == GameEnum.eGameApiId.eHonor then
    g_ASLog("----ChannelSdkPay---->>>2", ShopInterface_PayParam)
    threadpool:work(function()
      SdkPay(ShopInterface_PayParam.name, ShopInterface_PayParam.money, ShopInterface_PayParam.tradeid, ShopInterface_PayParam.payType)
    end)
  end
end

function ReqFirstRechargeStatusOnPC()
  if GetClientInfo():isPC() then
    local showType = newfirstrecharge_status.rechargeType
    if newfirstrecharge_status and showType ~= nil and newfirstrecharge_status.isShowRenew ~= false then
      local shopRechargeCtrl = GetInst("UIManager"):GetCtrl("ShopRecharge")
      if shopRechargeCtrl then
        if showType == 0 and newfirstrecharge_status.first_charge_status ~= 2 then
          shopRechargeCtrl:ReqFirstRechargeStatus(showType)
        elseif showType == 0 and newfirstrecharge_status.first_charge_status == 2 or showType == 1 and newfirstrecharge_status.second_charge_status ~= 2 then
          shopRechargeCtrl:ReqFirstRechargeStatus(showType)
        end
      end
    end
  end
end

function StatisticsOnChargeSuccess(sid)
  Log("kekeke StatisticsOnChargeSuccess sid:" .. sid)
  StatisticsTools:onChargeSuccess(sid)
  local isJumpCharge = GetInst("UIManager"):GetCtrl("ShopRecharge", "uiCtrlOpenList")
  if isJumpCharge then
    if statisticID ~= nil and statisticStr ~= nil then
      statisticsGameEvent(statisticID, "%s", statisticStr, "%d", chargeMoney)
    end
  elseif statisticID ~= nil and statisticStr ~= nil then
    statisticsGameEvent(statisticID, "%s", statisticStr, "%d", chargeMoney)
  end
  if GetClientInfo():getApiId() == 345 or GetClientInfo():getApiId() == 346 or Android:IsBlockArt() then
    if 0 < chargeIndex then
      StatisticsTools:appsFlyer("order_" .. chargeMiniCoinNum, "price", chargeMoney)
    else
      StatisticsTools:appsFlyer("order_xx", "price", chargeMoney)
    end
    if not AccountManager:is_ever_recharge() then
      StatisticsTools:appsFlyer("first_purchase", "price", chargeMoney)
    end
  end
  statisticID = nil
  statisticStr = nil
  chargeMoney = 0
  chargeIndex = 0
end

function vivoGetCurrencyRate()
  local rate = 1
  if GetClientInfo():isAndroid() then
    rate = InvocationBuilder():setSignature("()D"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("luaGetCurrencyRate"):build():invokeStatic():getDouble()
    local print = Android:Localize(Android.SITUATION.PAYMENT)
    print("luaGetCurrencyRate: " + rate)
  end
  return rate
end

function vivoGetCurrencyCode()
  local code = 0
  if GetClientInfo():isAndroid() then
    code = InvocationBuilder():setSignature("()Ljava/lang/String;"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("luaGetCurrencyCode"):build():invokeStatic():getString()
    local print = Android:Localize(Android.SITUATION.PAYMENT)
    print("luaGetCurrencyCode: " + code)
  end
  return code
end

function SetChargeIndex(index)
  chargeIndex = index
end
