local ShopAskForGiftModel = Class("ShopAskForGiftModel", ClassList.UIBaseModel)

function ShopAskForGiftModel:Create(param)
  return ClassList.ShopAskForGiftModel.new(param)
end

local function WebUrlHttpReq(requrl, func)
  ns_http.func.rpc_string(requrl, function(retstr)
    local ret, data = pcall(JSON.decode, JSON, retstr)
    if not ret or type(data) ~= "table" then
      print("[MakePayUrl_error] retstr=" .. tostring(retstr) .. ", error=" .. tostring(data))
      func()
      return
    end
    if data.msg == "Success" then
      local url = data.data and data.data.url
      print("[MakePayUrl_2] url=" .. tostring(url))
      func(url)
      return
    end
    if data.msg == "Overspending_error" or data.msg == "Overnumber_error" then
      ShowGameTips(GetS(9904))
    elseif type(data.msg) == "string" then
      ShowGameTips("Error Code:" .. tostring(data.msg))
    end
    print("[MakePayUrl_error] errorcode=" .. tostring(data.msg))
    func()
  end)
end

local function AddHttpCommonParams(url)
  local nickname = AccountManager:getNickName()
  local avatarUrl = HeadCtrl.headUrl or ""
  local uin = AccountManager:getUin() or get_default_uin()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local ostime = os.time()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  local headidx = GetHeadIconIndex()
  url = url .. "&nickname=" .. gFunc_urlEscape(nickname)
  url = url .. "&avatarUrl=" .. (avatarUrl or "")
  url = url .. "&auth=" .. md5
  url = url .. "&headIndex=" .. (headidx and tostring(headidx))
  url = url .. "&" .. http_getS1()
  return url
end

function ShopAskForGiftModel:Init()
  self._AskForMiniCoinList = {}
  self._AskForSkinID = 0
  self.data.orderData = {}
  self._AskForShareUrl = nil
  self.strLimitTips = nil
  self.miniCoinDayAskForLimit = 999
  self.skinDayAskForLimit = 999
  self._MiniCoinData = nil
  if ns_shop_config2 and ns_shop_config2.demand_minicoin_conf then
    self.miniCoinDayAskForLimit = ns_shop_config2.demand_minicoin_conf.demand_limit
  end
  if ns_shop_config2 and ns_shop_config2.demand_skin_conf2 then
    self.skinDayAskForLimit = ns_shop_config2.demand_skin_conf2.demand_limit
  end
  if ns_shop_config2 and ns_shop_config2.demand_battlepass_conf then
    self.bpCardDayLimitNum = ns_shop_config2.demand_battlepass_conf.demand_limit
  end
  self.report = {}
  self.curAskForType = self.define.askForType.unknown
  self.curCost = 0
end

function ShopAskForGiftModel:GetAskForSkinName()
  if not self._AskForSkinID then
    return "unknown"
  end
  local skinDef = DefMgr:getRoleSkinDef(self._AskForSkinID)
  if not skinDef then
    return "unknown"
  end
  return skinDef.Name
end

function ShopAskForGiftModel:RefreshParamsData(params)
  self._AskForSkinID = nil
  self.report = nil
  self.curAskForType = self.define.askForType.unknown
  if params.miniCoinList then
    self.curAskForType = self.define.askForType.miniCoin
    self:SetMiniCoinList(params.miniCoinList)
  elseif params.skinId then
    self.curAskForType = self.define.askForType.skin
    self._AskForSkinID = params.skinId
    params.Cost = self:GetSkinPrice()
    self.curCost = self:GetSkinPrice()
    self.report = {
      standby1 = self.curAskForType,
      standby2 = params.skinId,
      standby3 = params.Cost
    }
  elseif params.itemId then
    self.curAskForType = self.define.askForType.bpCard
    self.curCost = params.Cost
    self:InitItemInfo(params)
    self.report = {
      standby1 = self.curAskForType,
      standby2 = params.itemId,
      standby3 = params.Cost
    }
  end
end

function ShopAskForGiftModel:GetCurAskForType()
  return self.curAskForType
end

function ShopAskForGiftModel:SetAskForShareUrl(url)
  self._AskForShareUrl = url
end

function ShopAskForGiftModel:GetAskForShareUrl()
  return self._AskForShareUrl
end

function ShopAskForGiftModel:SetCurMiniCoinData(data)
  self.curCost = data.Cost
  self._MiniCoinData = data
end

function ShopAskForGiftModel:GetCurMiniCoinData()
  return self._MiniCoinData
end

function ShopAskForGiftModel:GetNeedCostNum()
  return self.curCost
end

function ShopAskForGiftModel:GetSkinPrice()
  local gInfo = GetInst("ShopDataManager"):GetSkinDefById(self._AskForSkinID)
  if not gInfo then
    return 0
  end
  return gInfo.Price and gInfo.Price[2] and gInfo.Price[2] / 10 or 0
end

function ShopAskForGiftModel:SetMiniCoinList(miniCoinList)
  self._AskForMiniCoinList = copy_table(miniCoinList)
end

function ShopAskForGiftModel:GetMiniCoinList()
  return self._AskForMiniCoinList
end

function ShopAskForGiftModel:GetMiniCoinData(index)
  return self._AskForMiniCoinList[index]
end

function ShopAskForGiftModel:ReqAskForSkinUrl(callfunc)
  self._AskForShareUrl = nil
  local skinId = self._AskForSkinID
  local skinDef = RoleSkinCsv:get(skinId)
  local itemId = skinDef.UnlockItem
  local itemDef = DefMgr:getItemDef(itemId)
  local money = self:GetSkinPrice()
  if skinDef and itemDef then
    local url = ClientUrl:GetUrl("FriendPay").url .. "api/getUrlAdder?"
    url = url .. "money_amount=" .. money
    url = url .. "&skinid=" .. skinId
    url = url .. "&itemid=" .. itemDef.ID
    url = url .. "&skinUnlockItem=" .. ns_http.func.url_encode(skinDef.Name or skinId, true)
    url = url .. "&hash=" .. gFunc_getmd5(money .. itemDef.ID .. os.time() .. self.define.web_key)
    url = url .. "&type=" .. self.define.askForType.skin
    url = AddHttpCommonParams(url)
    WebUrlHttpReq(url, function(newUrl)
      if not newUrl then
        return
      end
      self._AskForShareUrl = newUrl
      if callfunc then
        callfunc(newUrl)
      end
    end)
  elseif not skinDef then
    ShowGameTips("\230\143\144\231\164\186:\230\178\161\230\156\137\230\137\190\229\136\176\229\175\185\229\186\148\231\154\132\231\154\174\232\130\164:" .. skinId)
  elseif not itemDef then
    ShowGameTips("\230\143\144\231\164\186:\230\178\161\230\156\137\230\137\190\229\136\176\229\175\185\229\186\148\231\154\132\231\154\174\232\130\164\233\129\147\229\133\183:" .. itemId)
  end
end

function ShopAskForGiftModel:UdateAskForCount(shareType)
  if self.curAskForType == self.define.askForType.skin then
    self:ReqUpdateSkinAskForCount(shareType)
  elseif self.curAskForType == self.define.askForType.miniCoin then
    self:ReqUpdateMiniCoinAskForCount(shareType)
  elseif self.curAskForType == self.define.askForType.bpCard then
    self:ReqUpdateBPAskForCount(shareType)
  end
end

function ShopAskForGiftModel:ReqUpdateSkinAskForCount(shareType)
  if self._AskForSkinID then
    local skinID = self._AskForSkinID
    local skinDef = DefMgr:getRoleSkinDef(self._AskForSkinID)
    if not skinDef or not skinID then
      return
    end
    local url = g_http_common .. "miniw/business?act=update_demand_number"
    url = url .. "&skinid=" .. skinID or 0
    url = url .. "&itemid=" .. skinDef.UnlockItem
    url = url .. "&price=" .. self:GetSkinPrice()
    url = url .. "&orderid=" .. "OID_00000000"
    url = url .. "&stype=" .. shareType or 0
    url = url .. "&" .. http_getS1()
    print("qiwi test ReqUpdateAskForCount:", shareType)
    ns_http.func.rpc(url, function(ret)
      if not ret or not ret[1] then
        Log("error:ret or ret[1] is nil!")
        return
      end
      if not (ret and ret[1]) or ret[1].ret == 0 then
      end
    end)
  end
end

function ShopAskForGiftModel:ReqUpdateBPAskForCount(itemId)
  local url = g_http_common .. "miniw/business?act=battlepass_update_demand_number"
  url = url .. "&itemid=" .. itemId
  url = AddHttpCommonParams(url)
  print("qiwi test ReqUpdateBPAskForCount")
  ns_http.func.rpc(url, function(ret)
    if not ret or not ret[1] then
      Log("error:ret or ret[1] is nil!")
      return
    end
    if not (ret and ret[1]) or ret[1].ret == 0 then
    end
  end)
end

function ShopAskForGiftModel:ReqUpdateMiniCoinAskForCount()
  local miniCoin = self:GetCurMiniCoinData()
  local url = g_http_common .. "miniw/business?act=update_minicoin_limitstatus"
  url = url .. "&amount=" .. miniCoin.Cost
  url = AddHttpCommonParams(url)
  print("qiwi test ReqUpdateMiniCoinAskForCount")
  ns_http.func.rpc(url, function(ret)
    if not ret then
      Log("error:ret or ret[1] is nil!")
      return
    end
    if not ret or ret.ret == 0 then
    else
    end
  end)
end

function ShopAskForGiftModel:QueryBPCard_Unlock(callback)
  local url = g_http_common .. "miniw/business?"
  local nickname = AccountManager:getNickName()
  local avatarUrl = HeadCtrl.headUrl or ""
  local uin = AccountManager:getUin() or get_default_uin()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local ostime = os.time()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  local headidx = GetHeadIconIndex()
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
  print("qiwi test QueryBPOpen")
  ns_http.func.rpc(url, function(ret)
    if not ret then
      Log("error:ret or ret[1] is nil!")
      return
    end
    if ret and ret.ret == 0 then
      if callback then
        callback(ret.data)
      end
    else
      ShowGameTipsWithoutFilter(ret.msg)
    end
  end, nil, nil, true, true)
end

function ShopAskForGiftModel:GetLimitErrorTips()
  return self.strLimitTips
end

function ShopAskForGiftModel:QueryAskForSkinLimit(callback)
  local url = g_http_common .. "miniw/business?act=query_behalf_limitstatus" .. "&" .. http_getS1(true)
  ns_http.func.rpc(url, function(ret)
    if not ret then
      Log("error:ret or ret[1] is nil!")
      return
    end
    if ret and ret[1] and ret[1].ret == 0 then
      self.strLimitTips = nil
      if callback then
        callback()
      end
    elseif ret and ret[1] and ret[1].ret == -13 then
      self.strLimitTips = GetS(30289, self.skinDayAskForLimit)
    elseif ret and ret[1] and ret[1].ret == -15 then
      self.strLimitTips = GetS(30292)
    elseif ret and ret[1] then
      print(ret[1].msg)
    elseif not ret or not ret[1] then
      print("error: ReqFriendPayOrderID ret or ret[1] is nil")
    end
  end)
end

function ShopAskForGiftModel:QueryMiniCoinAskForLimit(callback)
  local url = g_http_common .. "miniw/business?act=query_minicoin_limitstatus" .. "&" .. http_getS1()
  ns_http.func.rpc(url, function(data)
    if not data then
      Log("error:ret or ret[1] is nil!")
      return
    end
    if data.ret == 0 then
      self.strLimitTips = nil
    elseif data.ret == -42 then
      self.strLimitTips = GetS(30289, self.miniCoinDayAskForLimit)
    elseif data.ret == -43 then
      self.strLimitTips = GetS(30292)
    else
      self.strLimitTips = data.msg
    end
    if callback then
      callback(self.strLimitTips)
    end
  end)
end

function ShopAskForGiftModel:QueryAskForPBCardLimit(callback)
  local url = g_http_common .. "miniw/business?act=battlepass_query_limitstatus" .. "&" .. http_getS1()
  ns_http.func.rpc(url, function(ret)
    if not ret then
      Log("error:ret or ret[1] is nil!")
      return
    end
    if ret and ret.ret == 0 then
      self.strLimitTips = nil
      if callback then
        callback()
      end
    elseif ret and ret.ret == -13 then
      self.strLimitTips = GetS(30289, self.bpCardDayLimitNum)
    elseif ret then
    elseif not ret then
      print("error: QueryAskForPBCardLimit ret is nil")
    end
  end)
end

function ShopAskForGiftModel:ReqMakeMiniCoinAskForUrl(miniCoinData, callback)
  local url = ClientUrl:GetUrl("FriendPay").url .. "api/getUrlAdder?"
  url = url .. "money_amount=" .. miniCoinData.Cost
  url = url .. "&type=" .. self.define.askForType.miniCoin
  url = AddHttpCommonParams(url)
  print("qiwi copyurl req:", url)
  WebUrlHttpReq(url, function(newUrl)
    if not newUrl then
      return
    end
    self:SetCurMiniCoinData(miniCoinData)
    self:SetAskForShareUrl(newUrl)
    if callback then
      callback(newUrl)
    end
  end)
end

function ShopAskForGiftModel:InitItemInfo(params)
  self.params = params
end

function ShopAskForGiftModel:ReqMakeItemAskForUrl(callback)
  if not self.params then
    return
  end
  local url = ClientUrl:GetUrl("FriendPay").url .. "api/getUrlAdder?"
  url = url .. "money_amount=" .. self.params.Cost
  url = url .. "&itemid=" .. self.params.itemId
  url = url .. "&skinUnlockItem=" .. gFunc_urlEscape(self.params.itemName)
  url = url .. "&hash=" .. gFunc_getmd5(self.params.Cost .. self.params.itemId .. os.time() .. self.define.web_key)
  url = url .. "&type=" .. self.define.askForType.bpCard
  url = AddHttpCommonParams(url)
  WebUrlHttpReq(url, function(newUrl)
    if not newUrl then
      return
    end
    self:SetAskForShareUrl(newUrl)
    if callback then
      callback(newUrl)
    end
  end)
end

function ShopAskForGiftModel:GetShareContent()
  local shareTips = ""
  if self:GetCurAskForType() == self.define.askForType.skin then
    shareTips = GetS(math.random(30502, 30504), self:GetAskForSkinName())
  elseif self:GetCurAskForType() == self.define.askForType.miniCoin then
    shareTips = GetS(math.random(30312, 30314))
  elseif self:GetCurAskForType() == self.define.askForType.bpCard then
    shareTips = GetS(math.random(30508, 30510))
  end
  return shareTips
end

function ShopAskForGiftModel:CheckHasTriggerRealNameLimit(num)
  local isRealNameOpen = GetInst("ShopConfig"):IsOpenRealNameAskFor(self.define.RealNameCfgName[self:GetCurAskForType()])
  if isRealNameOpen and not SdkManager:check_realname_auth(num) then
    return true
  end
  return false
end

function ShopAskForGiftModel:ReportMainPayCloseClick()
  standReportEvent("9913", "FRIEND_PAY__CODE", "Close", "click", self.report)
end

function ShopAskForGiftModel:ReportShareWayView()
  local params = {
    standby1 = self.curAskForType
  }
  standReportEvent("9913", "FRIEND_PAY_SHARE", "-", "view", params)
  standReportEvent("9913", "FRIEND_PAY_SHARE", "Wechat", "view", params)
  standReportEvent("9913", "FRIEND_PAY_SHARE", "QQ", "view", params)
  standReportEvent("9913", "FRIEND_PAY_SHARE", "Close", "view", params)
end

function ShopAskForGiftModel:ReportWeChatShareClickData()
  standReportEvent("9913", "FRIEND_PAY_SHARE", "Wechat", "click", {
    standby1 = self.curAskForType
  })
end

function ShopAskForGiftModel:ReportQQShareClickData()
  standReportEvent("9913", "FRIEND_PAY_SHARE", "QQ", "click", {
    standby1 = self.curAskForType
  })
end

function ShopAskForGiftModel:ReportShareWayPanelCloseClick()
  standReportEvent("9913", "FRIEND_PAY_SHARE", "Close", "click", {
    standby1 = self.curAskForType
  })
end

function ShopAskForGiftModel:ReportCopyUrlClick()
  standReportEvent("9913", "FRIEND_PAY__CODE", "Share", "click", self.report)
end

function ShopAskForGiftModel:ReportSaveSnapShootClick()
  standReportEvent("9913", "FRIEND_PAY__CODE", "Save", "click", self.report)
end

function ShopAskForGiftModel:ReportMainPayViewData()
  standReportEvent("9913", "FRIEND_PAY__CODE", "-", "view", self.report)
  standReportEvent("9913", "FRIEND_PAY__CODE", "Close", "view", self.report)
  standReportEvent("9913", "FRIEND_PAY__CODE", "Share", "view", self.report)
  standReportEvent("9913", "FRIEND_PAY__CODE", "Save", "view", self.report)
end

function ShopAskForGiftModel:ReportMiniCoinSelectPanelView(miniCoinData)
  standReportEvent("22", "SHOP_MINICOINASK_POPUP", "-", "view", {
    standby1 = miniCoinData.Num
  })
  standReportEvent("22", "SHOP_MINICOINASK_POPUP", "AskGear", "view", {
    standby1 = miniCoinData.Num
  })
end

function ShopAskForGiftModel:ReportPriceSelectClick(miniCoinData)
  standReportEvent("22", "SHOP_MINICOINASK_POPUP", "AskGear", "click", {
    standby1 = miniCoinData.Num
  })
  self.report = {
    standby1 = self.curAskForType,
    standby2 = miniCoinData.ID,
    standby3 = miniCoinData.Cost
  }
end
