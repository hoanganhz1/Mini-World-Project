local ShopAskForPay = Class("ShopAskForPay")
local instance
local web_key = "35773e6ce7c2aebd39a0ef70b84a93ae"

function ShopAskForPay:GetInst()
  if instance == nil then
    instance = ClassList.ShopAskForPay.instance()
  end
  return instance
end

function ShopAskForPay:Init()
  self.define = {}
  self.define.askForType = {
    unknown = 0,
    skin = 2,
    miniCoin = 1,
    bpCard = 3
  }
  self._shareUrl = nil
  self._payItemID = 0
  self._payItemType = 0
  self._payItemCost = 0
  self._miniCoinList = {}
  self.strLimitTips = nil
  self.skinDayAskForLimit = 999
  self.bpCardDayLimitNum = 999
  self.miniCoinDayAskForLimit = 999
  if ns_shop_config2 and ns_shop_config2.demand_skin_conf2 then
    self.skinDayAskForLimit = ns_shop_config2.demand_skin_conf2.demand_limit
  end
  if ns_shop_config2 and ns_shop_config2.demand_battlepass_conf then
    self.bpCardDayLimitNum = ns_shop_config2.demand_battlepass_conf.demand_limit
  end
  if ns_shop_config2 and ns_shop_config2.demand_minicoin_conf then
    self.miniCoinDayAskForLimit = ns_shop_config2.demand_minicoin_conf.demand_limit
  end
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

function ShopAskForPay:ReqAskForSkinUrl(callfunc)
  self:SetShareUrl(nil)
  local skinId = self:GetPayItemID()
  local skinDef = RoleSkinCsv:get(skinId)
  local itemDef = DefMgr:getItemDef(skinDef and skinDef.UnlockItem or 0)
  local money = self:GetPayItemCost()
  if skinDef and itemDef then
    local url = ClientUrl:GetUrl("FriendPay").url .. "api/getUrlAdder?"
    url = url .. "money_amount=" .. money
    url = url .. "&skinid=" .. skinId
    url = url .. "&itemid=" .. itemDef.ID
    url = url .. "&skinUnlockItem=" .. ns_http.func.url_encode(skinDef.Name or skinId, true)
    url = url .. "&hash=" .. gFunc_getmd5(money .. itemDef.ID .. os.time() .. web_key)
    url = url .. "&type=" .. self:GetPayItemType()
    url = AddHttpCommonParams(url)
    WebUrlHttpReq(url, function(newUrl)
      if not newUrl then
        return
      end
      if callfunc then
        callfunc(newUrl)
      end
      self:SetShareUrl(newUrl)
    end)
  elseif not skinDef then
    print("\230\143\144\231\164\186:\230\178\161\230\156\137\230\137\190\229\136\176\229\175\185\229\186\148\231\154\132\231\154\174\232\130\164:" .. skinId)
  elseif not itemDef then
    print("\230\143\144\231\164\186:\230\178\161\230\156\137\230\137\190\229\136\176\229\175\185\229\186\148\231\154\132\231\154\174\232\130\164\233\129\147\229\133\183:" .. itemId)
  end
end

function ShopAskForPay:ReqMiniCoinAskForUrl(cost, askForType, callback)
  if not cost or not askForType then
    return
  end
  self:SetShareUrl(nil)
  local url = ClientUrl:GetUrl("FriendPay").url .. "api/getUrlAdder?"
  url = url .. "money_amount=" .. cost
  url = url .. "&type=" .. askForType
  url = AddHttpCommonParams(url)
  WebUrlHttpReq(url, function(newUrl)
    if not newUrl then
      return
    end
    if callback then
      callback(newUrl)
    end
    self:SetShareUrl(newUrl)
  end)
end

function ShopAskForPay:ReqItemAskForUrl(callback)
  local cost = self:GetPayItemCost()
  local itemid = self:GetPayItemID()
  local itemName = ItemDefCsv:get(itemid) and ItemDefCsv:get(itemid).Name
  local url = ClientUrl:GetUrl("FriendPay").url .. "api/getUrlAdder?"
  url = url .. "money_amount=" .. cost
  url = url .. "&itemid=" .. itemid
  url = url .. "&skinUnlockItem=" .. gFunc_urlEscape(itemName)
  url = url .. "&hash=" .. gFunc_getmd5(cost .. itemid .. os.time() .. web_key)
  url = url .. "&type=" .. self:GetPayItemType()
  url = AddHttpCommonParams(url)
  WebUrlHttpReq(url, function(newUrl)
    if not newUrl then
      return
    end
    self:SetShareUrl(newUrl)
    if callback then
      callback(newUrl)
    end
  end)
end

function ShopAskForPay:ReqUpdateBPAskForCount(shareType)
  local url = g_http_common .. "miniw/business?act=battlepass_update_demand_number"
  url = url .. "&itemid=" .. self:GetPayItemID()
  url = AddHttpCommonParams(url)
  ns_http.func.rpc(url, function(ret)
    if not ret or not ret[1] then
      Log("error:ret or ret[1] is nil!")
      return
    end
    if ret and ret[1] and ret[1].ret == 0 then
      print("\230\136\144\229\138\159\230\155\180\230\150\176\230\130\166\228\186\171\229\141\161\229\136\134\228\186\171\230\172\161\230\149\176")
    end
  end)
end

function ShopAskForPay:ReqUpdateMiniCoinAskForCount(shareType)
  local url = g_http_common .. "miniw/business?act=update_minicoin_limitstatus"
  url = url .. "&amount=" .. self:GetPayItemCost()
  url = AddHttpCommonParams(url)
  ns_http.func.rpc(url, function(ret)
    if not ret then
      Log("error:ret or ret[1] is nil!")
      return
    end
    if ret and ret.ret == 0 then
      print("\230\136\144\229\138\159\230\155\180\230\150\176\232\191\183\228\189\160\229\184\129\229\136\134\228\186\171\230\172\161\230\149\176")
    else
      print(ret.msg)
    end
  end)
end

function ShopAskForPay:ReqUpdateSkinAskForCount(shareType)
  local skinID = self:GetPayItemID()
  print("ShopAskForPay:ReqUpdateSkinAskForCount:", skinID)
  local skinDef = DefMgr:getRoleSkinDef(self:GetPayItemID())
  if not skinDef then
    return
  end
  local url = g_http_common .. "miniw/business?act=update_demand_number"
  url = url .. "&skinid=" .. skinID or 0
  url = url .. "&itemid=" .. skinDef.UnlockItem
  url = url .. "&price=" .. self:GetPayItemCost()
  url = url .. "&orderid=" .. "OID_00000000"
  url = url .. "&stype=" .. shareType or 0
  url = url .. "&" .. http_getS1()
  print("ReqUpdateAskForCount:", shareType)
  ns_http.func.rpc(url, function(ret)
    if not ret or not ret[1] then
      Log("error:ret or ret[1] is nil!")
      return
    end
    if ret and ret[1] and ret[1].ret == 0 then
      print("\230\136\144\229\138\159\230\155\180\230\150\176\231\154\174\232\130\164\229\136\134\228\186\171\230\172\161\230\149\176")
    end
  end)
end

function ShopAskForPay:QueryBPCardPurchaseState(callback)
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "battlepass_query_info"
  }
  local paramStr, MD5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    MD5
  })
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
      print(ret.msg)
    end
  end, nil, nil, true, true)
end

function ShopAskForPay:QueryAskForPBCardLimit(callback)
  self.strLimitTips = nil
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

function ShopAskForPay:QueryAskForSkinLimit(callback)
  self.strLimitTips = nil
  local url = g_http_common .. "miniw/business?act=query_behalf_limitstatus" .. "&" .. http_getS1(true)
  ns_http.func.rpc(url, function(ret)
    print("kgq query_behalf_limitstatus ret", ret)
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

function ShopAskForPay:QueryMiniCoinAskForLimit(callback)
  self.strLimitTips = nil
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

function ShopAskForPay:CopyShareUrlToClipbrd()
  local url = self:GetShareUrl()
  GetClientInfo():clickCopy(tostring(url))
  ShowGameTips(GetS(739))
  SetShareData("", url, " ", self:GetShareContent())
end

function ShopAskForPay:ShowShareUrlChannel()
  self:CopyShareUrlToClipbrd()
  GetInst("MiniUIManager"):OpenUI("ShareChannel", "miniui/miniworld/UIFriendPayShare", "ShareChannelAutoGen")
end

function ShopAskForPay:GetShareContent()
  local itemID = self:GetPayItemID()
  local itemType = self:GetPayItemType()
  local shareTips = ""
  if itemType == self.define.askForType.skin then
    local skinDef = DefMgr:getRoleSkinDef(itemID)
    local strSkinName = skinDef and skinDef.Name or ""
    shareTips = GetS(math.random(30502, 30504), strSkinName)
  elseif itemType == self.define.askForType.miniCoin then
    shareTips = GetS(math.random(30312, 30314))
  elseif itemType == self.define.askForType.bpCard then
    shareTips = GetS(math.random(30508, 30510))
  end
  return shareTips
end

function ShopAskForPay:UdateAskForCount(shareType)
  local itemType = self:GetPayItemType()
  if itemType == self.define.askForType.skin then
    self:ReqUpdateSkinAskForCount(shareType)
  elseif itemType == self.define.askForType.miniCoin then
    self:ReqUpdateMiniCoinAskForCount(shareType)
  elseif itemType == self.define.askForType.bpCard then
    self:ReqUpdateBPAskForCount(shareType)
  end
end

function ShopAskForPay:OnAskForShare(platformName)
  if isUseNewShare() then
    SdkManager:startMiniwShare(platformName, t_share_data.imgPath, t_share_data.url or "", t_share_data.title or "", t_share_data.text or "")
  else
    SdkManager:startOnlineShare(platformName, t_share_data.imgPath, t_share_data.url or "", t_share_data.title or "", t_share_data.text or "")
  end
end

function ShopAskForPay:SetShareUrl(url)
  self._shareUrl = url
end

function ShopAskForPay:GetShareUrl()
  return self._shareUrl or ""
end

function ShopAskForPay:SetPayItemID(itemID)
  self._payItemID = itemID
end

function ShopAskForPay:GetPayItemID()
  return self._payItemID or 0
end

function ShopAskForPay:SetPayItemType(itemType)
  self._payItemType = itemType
end

function ShopAskForPay:GetPayItemType()
  return self._payItemType or 0
end

function ShopAskForPay:SetPayItemCost(cost)
  self._payItemCost = cost
end

function ShopAskForPay:GetPayItemCost()
  return self._payItemCost or 0
end

function ShopAskForPay:GetLimitErrorTips()
  return self.strLimitTips
end

function ShopAskForPay:SetMiniCoinList(list)
  self._miniCoinList = table.clone(list)
end

function ShopAskForPay:GetMiniCoinDataByIndex(index)
  return self._miniCoinList[index]
end
