local noviceWelfareCtrl = Class("noviceWelfareCtrl", ClassList.UIBaseCtrl)

function noviceWelfareCtrl:Create(param)
  return ClassList.noviceWelfareCtrl.new(param)
end

function noviceWelfareCtrl:Init(param)
  self.define.tabCount = 1
  self.define.tabIndex = 0
  self.define.maxSkinCount = 4
  self.define.actorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      -250
    },
    actorScale = 1.6,
    actorScale1 = 1.2
  }
end

function noviceWelfareCtrl:Start()
  self.view.root:setUpdateTime(1)
end

function noviceWelfareCtrl:Refresh()
  self:ShowUI()
end

function noviceWelfareCtrl:Reset()
  self.define.tabIndex = 0
end

function noviceWelfareCtrl:OnUpdate()
  self:CheckNoviceWelfareIsExpire()
  local welfaredata = self.model:GetWelfareData()
  self.view:ShowTime(welfaredata)
end

function noviceWelfareCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  standReportEvent("2102", "WELFARE_TOP", "Close", "click")
end

function noviceWelfareCtrl:HelpBtn_OnClick()
  getglobal("noviceWelfareHelpFrame"):Show()
  if ns_shop_config2 and ns_shop_config2.newplay_welfare then
    local titleID = ns_shop_config2.newplay_welfare.title_ruler
    local ruleID = ns_shop_config2.newplay_welfare.content_ruler
    if titleID then
      getglobal("noviceWelfareHelpFrameTitleName"):SetText(GetS(titleID))
    end
    if ruleID then
      getglobal("noviceWelfareHelpFrameBoxContent"):SetText(GetS(ruleID), 61, 69, 70)
    end
    standReportEvent("2102", "WELFARE_TOP", "Question", "click")
  end
end

function noviceWelfareCtrl:ShowUI()
  if ns_shop_config2 and ns_shop_config2.newplay_welfare then
    self.view:DetachUIModelView()
    self.model:SetWelfareData(ns_shop_config2.newplay_welfare)
    self.define.tabIndex = 1
    self.view:UpdateTabBtnState(self.define.tabIndex)
    local data = ns_shop_config2.newplay_welfare
    self.view:UpdateContent(self.define.tabIndex, data)
    self.view:ShowTitle(data)
    self.view:IniteTabBtn(data)
    standReportEvent("2102", "WELFARE_TOP", "Close", "view")
    local leftdays = self:ShowDays(data)
    standReportEvent("2102", "WELFARE_TOP", "-", "view", {
      standby1 = tostring(leftdays)
    })
  end
end

function noviceWelfareCtrl:TabBtn_OnClick()
  local index = this:GetClientID()
  if index == self.define.tabIndex then
    return
  end
  self.define.tabIndex = index
  self.view:UpdateTabBtnState(index)
  local data
  if index == 1 then
    data = self.model:GetWelfareData()
    local skinData = data.skin_discount
    if skinData then
      standReportEvent("2102", "LIMITED_DISCOUNT", "WelfarePit", "click", {
        cid = tostring(1),
        ctype = tostring(0)
      })
    end
  end
  self.view:UpdateContent(index, data)
end

function noviceWelfareCtrl:SkinMoreBtnBtn_OnClick()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.skinLib, 9)
  standReportEvent("2102", "LIMITED_DISCOUNT", "More", "click", {cid = "1", ctype = "0"})
end

function noviceWelfareCtrl:BuyBtn_OnClick()
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  local needNum = 0
  local index = this:GetParentFrame():GetClientID()
  local welfaredata = self.model:GetWelfareData()
  if welfaredata.skin_discount then
    needNum = welfaredata.skin_discount[index][2]
  end
  local skinDef = RoleSkinCsv:get(welfaredata.skin_discount[index][1])
  if skinDef then
    standReportEvent("2102", "LIMITED_DISCOUNT", "PayButton", "click", {
      cid = "1",
      ctype = "0",
      slot = tostring(index),
      standby1 = tostring(skinDef.Price[2]),
      standby2 = tostring(needNum)
    })
  end
  if hasNum >= needNum then
    local skinDef = RoleSkinCsv:get(welfaredata.skin_discount[index][1])
    if skinDef ~= nil then
      local text = GetS(3801, GetS(74), needNum, skinDef.Name)
      
      local function callBack(btnName, param)
        self:MiniCoinBuySkin(btnName, param)
      end
      
      local callBackData = {
        skinid = skinDef.ID,
        index = index,
        discountPrice = needNum
      }
      StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, 10002, callBack, callBackData)
    end
  else
    local lackNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
  end
end

function noviceWelfareCtrl:SkinItemBtn_OnClick()
  local index = this:GetClientID()
  local welfaredata = self.model:GetWelfareData()
  if welfaredata.skin_discount then
    local skinid = welfaredata.skin_discount[index][1]
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.commend, 1)
    standReportEvent("2102", "LIMITED_DISCOUNT", "Exhibition", "click", {
      cid = "1",
      ctype = "0",
      slot = tostring(index),
      standby1 = tostring(skinid)
    })
    GetInst("UIManager"):Open("ShopSkinDisplay", {
      skinId = skinid,
      tabType = 3,
      enterType = 2
    })
  end
end

function noviceWelfareCtrl:MiniCoinBuySkin(btnName, callBackData)
  if btnName == "right" and callBackData then
    local function call_back(ret)
      ShowLoadLoopFrame(false)
      
      if ret and ret.ret == 0 then
        local skinDef = RoleSkinCsv:get(callBackData.skinid)
        if skinDef then
          standReportEvent("2102", "LIMITED_DISCOUNT", "PayButton", "purchase_succeed", {
            cid = "1",
            ctype = "0",
            slot = tostring(callBackData.index),
            standby1 = tostring(skinDef.Price[2]),
            standby2 = tostring(callBackData.discountPrice)
          })
        end
        threadpool:delay(1, function()
          GetInst("UIManager"):Open("ShopGain", {
            gainType = 3,
            id = callBackData.skinid
          })
          self.view:UpdateSkinItemBtnState(callBackData.index, callBackData.skinid)
        end)
      else
        local skinDef = RoleSkinCsv:get(callBackData.skinid)
        if skinDef then
          standReportEvent("2102", "LIMITED_DISCOUNT", "PayButton", "purchase_failed", {
            cid = "1",
            ctype = "0",
            slot = tostring(callBackData.index),
            standby1 = tostring(skinDef.Price[2]),
            standby2 = tostring(callBackData.discountPrice)
          })
        end
        ns_error_msg.show(ret, 3, true)
      end
    end
    
    local url = g_http_common .. "miniw/php_cmd?act=buy_newbie_welfare&itype=skin_discount&itemid=" .. callBackData.skinid .. "&" .. http_getS1()
    threadpool:work(function()
      ShowLoadLoopFrame(true, "file:noviceWelfareCtrl-func:MiniCoinBuySkin")
      ns_http.func.rpc(url, call_back, nil, nil, true)
    end)
  end
end

function noviceWelfareCtrl:RefreshSkinItemState()
  local welfaredata = self.model:GetWelfareData()
  self.view:UpdateContent(self.define.tabIndex, welfaredata)
end

function noviceWelfareCtrl:ShowDays(data)
  local day = 0
  local HOUR24 = 86400
  local endTime = 0
  local startTime = 0
  local isnovice = self.view:IsNovice()
  local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  local cDateCurrectTime = 0
  if isnovice == 1 then
    cDateCurrectTime = os.date("*t", data.start_time)
    startTime = os.time({
      year = cDateCurrectTime.year,
      month = cDateCurrectTime.month,
      day = cDateCurrectTime.day,
      hour = 0,
      min = 0,
      sec = 0
    })
  elseif isnovice == 2 then
    cDateCurrectTime = os.date("*t", createTime)
    startTime = os.time({
      year = cDateCurrectTime.year,
      month = cDateCurrectTime.month,
      day = cDateCurrectTime.day,
      hour = 0,
      min = 0,
      sec = 0
    })
  end
  endTime = startTime + data.days * HOUR24
  local curTime = AccountManager:getSvrTime()
  local leftTime = endTime - curTime
  if HOUR24 < leftTime then
    day = math.floor(leftTime / HOUR24)
  end
  return day
end

function noviceWelfareCtrl:CheckNoviceWelfareIsExpire()
  if getglobal("noviceWelfare"):IsShown() and ns_shop_config2 and ns_shop_config2.newplay_welfare then
    local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
    local now = getServerTime()
    local start_time = 0
    local end_time = 0
    local cDateCurrectTime = 0
    if createTime < MiniLobby_NoviceWelfare_GetStartTime() then
      cDateCurrectTime = os.date("*t", MiniLobby_NoviceWelfare_GetStartTime())
    elseif createTime >= MiniLobby_NoviceWelfare_GetStartTime() then
      cDateCurrectTime = os.date("*t", createTime)
    end
    start_time = os.time({
      year = cDateCurrectTime.year,
      month = cDateCurrectTime.month,
      day = cDateCurrectTime.day,
      hour = 0,
      min = 0,
      sec = 0
    })
    end_time = start_time + MiniLobby_NoviceWelfare_GetDays() * 86400
    if now > end_time then
      GetInst("UIManager"):Close(self.define.uiName)
      if getglobal("StoreMsgboxFrame"):IsShown() then
        getglobal("StoreMsgboxFrame"):Hide()
      end
    end
  end
end
