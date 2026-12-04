local NewDeveloperStoreSkinDataHelper = Class("NewDeveloperStoreSkinDataHelper")
local instance

function NewDeveloperStoreSkinDataHelper:GetInst()
  if instance == nil then
    instance = ClassList.NewDeveloperStoreSkinDataHelper.instance()
  end
  return instance
end

local function GetSelfUin()
  if not AccountManager or not AccountManager.getUin then
    return 0
  end
  return AccountManager:getUin()
end

function NewDeveloperStoreSkinDataHelper:Init()
  self.skinCfgList = {}
  self.skinCfgMap = {}
  self.skinSellList = {}
  self.productCfgMap = {}
  self.studioCfgList = {}
  self.curClickSkinItem = nil
  self.curCliskSwapItem = nil
  self.define = {}
  self.define.costId = {
    coin = 10002,
    bean = 10000,
    point = 10009
  }
  self.define.costName = {
    coin = GetS(74),
    bean = GetS(372),
    point = GetS(23042)
  }
  self.define.UPLOAD_STATE = {ON = 1, OFF = 2}
  self.define.ACT_USESKIN_OPTYPE = {USE_SKIN = 1, UN_USE_SKIN = 2}
  self.define.SALE_TYPE = {
    NONE = 1,
    HOT = 2,
    NEW = 3,
    RECOMMEND = 4,
    HOTSELL = 5,
    TIME_LIMIT = 6,
    DISCOUNT = 7
  }
  self.define.SALE_STRING = {
    [self.define.SALE_TYPE.NONE] = nil,
    [self.define.SALE_TYPE.HOT] = 21670,
    [self.define.SALE_TYPE.NEW] = 21671,
    [self.define.SALE_TYPE.RECOMMEND] = 21629,
    [self.define.SALE_TYPE.HOTSELL] = 21630,
    [self.define.SALE_TYPE.TIME_LIMIT] = 23186,
    [self.define.SALE_TYPE.DISCOUNT] = 23188
  }
  self.define.CENSOR_STATE = {
    UNCENSOR = 0,
    CENSOR = 1,
    PASS = 2,
    UNPASS = 3
  }
  self.define.VIEW_STATE = {HIDE = 1, SHOW = 0}
  self.userSkinInfos = {}
  self.strUrl = ClientUrl:GetUrlString("HttpDevelopStore")
  self.studioStrUrl = ClientUrl:GetUrlString("HttpStudioDevelopStore")
  self:CreatPBNetEvent()
end

local function getFromOwid(fromid)
  if fromid == nil or fromid == "" then
    return 0
  else
    return tonumber(fromid) % math.pow(2, 32)
  end
end

local function GetMapIdAndUin()
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      mapId = wdesc.fromowid
      authorUin = getFromOwid(wdesc.fromowid)
      if wdesc.fromowid == 0 then
        mapId = wdesc.worldid
        authorUin = AccountManager:getUin()
      end
    end
  else
    mapId = DeveloperFromOwid
    if WorldMgr and WorldMgr.getFromWorldID then
      mapId = WorldMgr:getFromWorldID()
    end
    authorUin = getFromOwid(mapId)
  end
  return mapId, authorUin
end

function NewDeveloperStoreSkinDataHelper:getReqURL(action, params)
  print("NewDeveloperStoreSkinDataHelper=====>>>", "act=" .. action)
  local url = self.strUrl .. "miniw/kfz_shop?act=" .. action
  local ostime = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local uin = AccountManager:getUin() or get_default_uin()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  url = url .. "&s2t=" .. tostring(pure_s2t_) .. "&ct=" .. tostring(ostime) .. "&from=2&auth=" .. md5
  local param_s = ""
  for key, value in pairs(params) do
    if type(value) == "string" then
      value = gFunc_urlEscape(value)
    end
    local ptemp = string.format("%s=%s", key, tostring(value))
    param_s = param_s .. "&" .. ptemp
  end
  url = url .. ("&uin=" .. uin) .. param_s
  local lang_ = get_game_lang() or "nil"
  url = url .. "&language=" .. lang_
  return url
end

function NewDeveloperStoreSkinDataHelper:CreatPBNetEvent()
  self.PB_EVENT = {
    PB_USE_SKIN_CH = "PB_USE_SKIN_CH",
    PB_USE_SKIN_HC = "PB_USE_SKIN_HC"
  }
  SandboxLuaMsg:SubscibeMsgHandle(self.PB_EVENT.PB_USE_SKIN_CH, function(content)
    local uin = content.uin
    if not uin then
      return
    end
    print("dev_store_skin \230\148\182\229\136\176\229\174\162\230\156\186\230\182\136\230\129\175\239\188\140\232\175\183\230\177\130\229\174\162\230\156\186\231\154\174\232\130\164\228\191\161\230\129\175")
    
    local function RefreshSkin()
      self:ReqSkinInfos(uin, function(ret)
        GetInst("NewDeveloperStoreSkinUIHelper"):RefreshUsingSkin(uin)
      end)
    end
    
    if self:GetSkinCfgNum() == 0 then
      self:ReqGetSkinProductCfg(RefreshSkin)
    else
      RefreshSkin()
    end
  end)
end

function NewDeveloperStoreSkinDataHelper:UseSkin(uin, itemData)
  print("dev_store_skin NewDeveloperStoreSkinDataHelper:UseSkin", uin, itemData)
  
  local function UseSkinCallFunc()
    local isHost = CurWorld and not CurWorld:isRemoteMode()
    if isHost then
      GetInst("NewDeveloperStoreSkinUIHelper"):RefreshUsingSkin(uin)
    else
      SandboxLuaMsg.sendToHost(self.PB_EVENT.PB_USE_SKIN_CH, {uin = uin})
    end
    g_LuaEvent:dispatchEvent(ET.DEVELOPER_STORE_USE_SKIN_SUCC)
    g_LuaEvent:dispatchEvent(ET.DEVELOPER_STORE_REFRESH_SKIN_LIST)
  end
  
  local usingSkinInfo = self:GetUserUsingSkin(uin)
  if itemData and usingSkinInfo and usingSkinInfo.product_id == itemData.product_id then
    self:ReqUseSkin(uin, itemData, self.define.ACT_USESKIN_OPTYPE.UN_USE_SKIN, UseSkinCallFunc)
  else
    self:ReqUseSkin(uin, itemData, self.define.ACT_USESKIN_OPTYPE.USE_SKIN, UseSkinCallFunc)
  end
end

function NewDeveloperStoreSkinDataHelper:ParseRetStr(retstr)
  local code = -1
  local msg = "developerstore skin unknown error:" .. (retstr or "nil")
  local ret
  local errMsg = {
    [1181] = "\231\154\174\232\130\164\229\149\134\229\147\129\230\178\161\230\156\137\228\184\138\230\158\182",
    [1182] = "\230\176\184\228\185\133\231\154\174\232\130\164\228\184\141\232\131\189\233\135\141\229\164\141\232\180\173\228\185\176",
    [1183] = "\231\154\174\232\130\164\233\135\141\229\164\141\228\189\191\231\148\168",
    [1184] = "\228\189\191\231\148\168\228\184\141\229\173\152\229\156\168\231\154\132\231\154\174\232\130\164",
    [1185] = "\230\139\137\229\143\150\229\149\134\229\147\129\233\133\141\231\189\174\229\164\177\232\180\165",
    [1186] = "\232\180\167\229\184\129\228\184\141\229\164\159",
    [1187] = "\230\178\161\230\156\137\229\135\186\229\148\174\232\181\132\230\160\188",
    [1188] = "\230\176\184\228\185\133\231\154\174\232\130\164\228\184\141\232\131\189\233\135\141\229\164\141\232\142\183\229\143\150",
    [1189] = "\231\154\174\232\130\164\229\149\134\229\147\129\230\178\161\230\156\137\228\184\138\230\158\182",
    [1190] = "\229\143\150\230\182\136\230\178\161\230\156\137\228\189\191\231\148\168\231\154\132\231\154\174\232\130\164",
    [1191] = "\231\154\174\232\130\164\229\149\134\229\147\129\229\183\178\233\154\144\232\151\143",
    [1192] = "\231\154\174\232\130\164\229\149\134\229\147\129\233\153\144\229\148\174\232\182\133\230\151\182",
    [1193] = "\229\149\134\229\147\129\229\144\141\231\167\176\229\144\171\232\191\157\232\167\132\229\134\133\229\174\185\239\188\140\232\175\183\228\191\174\230\148\185\229\144\142\229\134\141\230\172\161\230\143\144\228\186\164",
    [1194] = "\229\149\134\229\147\129\230\143\143\232\191\176\229\144\171\232\191\157\232\167\132\229\134\133\229\174\185\239\188\140\232\175\183\228\191\174\230\148\185\229\144\142\229\134\141\230\172\161\230\143\144\228\186\164",
    [1195] = "\229\174\161\230\160\184\228\184\173\230\151\160\230\179\149\228\191\174\230\148\185"
  }
  print("dev_store_skin ParseRetStr:", retstr)
  if retstr then
    ret = safe_string2table(retstr)
    print("dev_store_skin ParseRetStr ret:", ret)
    if ret then
      code = ret.code
      msg = ret.msg
    else
      msg = "\230\149\176\230\141\174\232\167\163\230\158\144\229\135\186\233\148\153\228\186\134"
    end
  end
  if code ~= ErrorCode.OK then
    ShowGameTipsWithoutFilter(code and errMsg[code] or msg)
    return
  end
  return code, msg, ret
end

function NewDeveloperStoreSkinDataHelper:ReqGetSkinProductCfg(callfunc)
  if isAbroadEvn() then
    return
  end
  local mapid, authorUin = GetMapIdAndUin()
  local params = {map_id = mapid}
  local Url = self:getReqURL("get_skin_product_cfg", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code, msg, result = self:ParseRetStr(retstr)
    if not result then
      return
    end
    local data = result.data
    self:SetSkinProducts(data)
    if callfunc then
      callfunc(data, mapid, authorUin)
    end
    g_LuaEvent:dispatchEvent(ET.HTTP_GET_SKIN_PRODUCT_CFG_RESP, {
      code = code,
      msg = msg,
      data = data
    })
    DeveloperStoreDealButtonShow()
  end, nil, nil, 2)
end

function NewDeveloperStoreSkinDataHelper:ReqSaveSkinProducts()
  local mapid, authorUin = GetMapIdAndUin()
  local itemList = self:GetSkinCfgList()
  if not self:IsCensorAccess() then
    for k, v in pairs(itemList) do
      v.judge_pass_time = v.judge_pass_time or getServerNow()
    end
  end
  if itemList then
    local haveShowOnce = false
    for k, v in pairs(itemList) do
      if v.isNeedTip then
        if not haveShowOnce then
          ShowGameTipsWithoutFilter(GetS(23235))
        end
        haveShowOnce = true
        v.isNeedTip = nil
      end
    end
  end
  local ret, result = pcall(JSON.encode, JSON, itemList)
  local params = {
    map_id = mapid,
    cfg = ret and result or "[]"
  }
  local Url = self:getReqURL("set_skin_product_cfg", params)
  ns_http.func.rpc_do_http_post(Url, function(retstr)
    local code, msg, result = self:ParseRetStr(retstr)
    if not result then
      return
    end
    self:ReqGetSkinProductCfg()
  end, nil, nil, "Content-Type: application/json;charset:utf-8")
end

function NewDeveloperStoreSkinDataHelper:ReqSendSkinProductsCheck(mapId)
  if not mapId or mapId == 0 then
    return
  end
  local url = g_http_root_map .. "/miniw/kfz_shop?"
  local act = "check_report"
  url = url .. "act=" .. act
  url = url .. "&map_id=" .. mapId
  local uin_ = AccountManager:getUin() or get_default_uin()
  local lang_ = get_game_lang() or "nil"
  local s2tpure, now_, auth_ = GetCommonReqParams()
  local param_pub = string.format("&s2t=%s&auth=%s&from=%s&language=%s&ct=%s", s2tpure, auth_, 2, lang_, now_)
  url = url .. param_pub
  ns_http.func.rpc(url, function(ret)
    if not CheckHttpRpcRet(ret) then
      return
    end
    if not ret or not next(ret) then
      return
    end
    if ret.code and ret.code ~= 0 and ret.msg then
      ns_error_msg.show(ret.msg, 3)
    else
      MiniLog("-NewDeveloperStoreSkinDataHelper:ReqSendSkinProductsCheck--", ret)
    end
  end, nil, nil, true)
end

function NewDeveloperStoreSkinDataHelper:BuySkin(itemData, isForever, buyStatusCall)
  local mapid, authorUin = GetMapIdAndUin()
  if not DeveloperStoreMapIsUpload(mapid) then
    ShowGameTipsWithoutFilter(GetS(23048))
    return
  end
  if not GetInst("NewDeveloperStoreSkinUIHelper"):IsSkinResExist(itemData) then
    ShowGameTipsWithoutFilter(GetS(23005))
    return
  end
  local hasNum = 0
  local needNum = isForever and itemData.prize_ or itemData.prize2_
  if isForever and self:IsOnDiscount(itemData) then
    needNum = itemData.prize_discount
  end
  local costType = isForever and itemData.currency_type_client or itemData.currency_type2_client
  local costId = self.define.costId.coin
  local costName = self.define.costName.coin
  if costType == g_DeveloperConfig.Developer.CurrencyType.Money then
    hasNum = AccountManager:getAccountData():getMiniCoin()
    costId = self.define.costId.coin
    costName = self.define.costName.coin
  elseif costType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    hasNum = AccountManager:getAccountData():getMiniBean()
    costId = self.define.costId.bean
    costName = self.define.costName.bean
  elseif costType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    hasNum = AccountManager:getAccountData():getADPoint()
    costId = self.define.costId.point
    costName = self.define.costName.point
  end
  if needNum > hasNum then
    if costType == g_DeveloperConfig.Developer.CurrencyType.Money then
      DeveloperStoreBuyItemForMoneyNotEnough(needNum, hasNum, itemData.modelInfo.modelID)
    elseif costType == g_DeveloperConfig.Developer.CurrencyType.Coin then
      NotEnoughMiniBeanToConvert(needNum - hasNum)
    elseif costType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
      if ClientMgr:isPC() then
        ShowGameTipsWithoutFilter(GetS(23045))
      else
        ShowGameTipsWithoutFilter(GetS(30113))
      end
    end
    if buyStatusCall then
      buyStatusCall(-1)
    end
    return
  end
  local id = itemData.product_id or ""
  local name = itemData.name or ""
  costType = costType or ""
  needNum = needNum or ""
  local standby1 = id .. "-" .. name .. "-" .. costType .. "-" .. needNum
  local standby2 = gOpenDeveloperStoreFrom
  local standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(3)
  local reportParam = {
    cid = GetMapIdAndUin() or 0,
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  }
  local content = GetS(23223, costName, needNum, itemData.name)
  GetInst("SkinDiscountManager"):SetSkinDiscountData(nil)
  GetInst("SkinDiscountManager"):OpenSkinBuyMsgBox(5, content, GetS(3802), -4, needNum, needNum, costId, function(btnName)
    if btnName == "right" then
      self:ReqBuySkinProducts(mapid, itemData, isForever, buyStatusCall, reportParam)
    elseif btnName == "left" then
      standReportEvent("6001", "PROP_AVATAT_CONFIRM", "Cancel", "click", reportParam)
    end
  end)
  standReportEvent("6001", "PROP_AVATAT_CONFIRM", "-", "view", reportParam)
end

function NewDeveloperStoreSkinDataHelper:ReqBuySkinProducts(mapid, itemData, isForever, buyStatusCall, reportParam)
  local params = {
    map_id = mapid,
    product_id = itemData.product_id,
    is_try = isForever and 0 or 1
  }
  local Url = self:getReqURL("buy_skin_product", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr)
    local code, msg, result = self:ParseRetStr(retstr)
    if buyStatusCall then
      buyStatusCall(code)
    end
    if not result then
      return
    end
    threadpool:work(function()
      threadpool:wait(2)
      reportParam.standby3 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(3)
      standReportEvent("6001", "PROP_AVATAT_CONFIRM", "Push", "click", reportParam)
    end)
    ShowGameTips(GetS(23230))
    self:ReqGetSkinProductCfg(function()
      g_LuaEvent:dispatchEvent(ET.DEVELOPER_STORE_BUY_SKIN_SUCC)
      GetInst("NewDeveloperStoreSkinDataHelper"):UseSkin(AccountManager:getUin(), itemData)
    end)
  end, nil, nil, 2)
end

function NewDeveloperStoreSkinDataHelper:ReqSkinInfos(uin, callfunc)
  local mapid, authorUin = GetMapIdAndUin()
  local params = {map_id = mapid, op_uin = uin}
  local Url = self:getReqURL("get_skin_info", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr)
    local code, msg, result = self:ParseRetStr(retstr)
    if not result then
      return
    end
    if result.data and result.data.skin_list then
      self:SetOwndSkinInfos(uin, result.data.skin_list)
    end
    if callfunc then
      callfunc(result)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreSkinDataHelper:SetUserSkinUsed(uin, itemData, op_type)
  if not itemData then
    return
  end
  if not self.userSkinInfos[uin] or not self.userSkinInfos[uin].skinMap then
    return
  end
  local map = self.userSkinInfos[uin].skinMap
  for k, v in pairs(map) do
    if v.product_id == itemData.product_id then
      if op_type == self.define.ACT_USESKIN_OPTYPE.USE_SKIN then
        v.is_using = true
        self.userSkinInfos[uin].usingSkinInfo = v
      elseif op_type == self.define.ACT_USESKIN_OPTYPE.UN_USE_SKIN then
        v.is_using = false
        self.userSkinInfos[uin].usingSkinInfo = nil
      end
    else
      v.is_using = false
    end
  end
end

function NewDeveloperStoreSkinDataHelper:ReqUseSkin(uin, itemData, op_type, callfunc)
  local mapid, authorUin = GetMapIdAndUin()
  local params = {
    map_id = mapid,
    op_uin = uin,
    product_id = itemData.product_id,
    op_type = op_type
  }
  local Url = self:getReqURL("use_skin", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr)
    local code, msg, result = self:ParseRetStr(retstr)
    if not result then
      return
    end
    self:SetUserSkinUsed(uin, itemData, op_type)
    if callfunc then
      callfunc(result)
    end
    g_LuaEvent:dispatchEvent(ET.DEVELOPER_STORE_REFRESH_SKIN_LIST, {
      result = {code = code, msg = msg}
    })
  end, nil, nil, 2)
end

function NewDeveloperStoreSkinDataHelper:SetSkinProducts(data)
  if not data then
    return
  end
  self.skinCfgList = {}
  self.skinCfgMap = {}
  self.productCfgMap = self.productCfgMap or {}
  self.skinSellList = {}
  local skinCfg = data.cfg or {}
  for k, skinCfgInfo in pairs(skinCfg) do
    local refData = skinCfgInfo
    refData.real_pos = tonumber(k)
    refData.currency_type_client = tonumber(skinCfgInfo.currency_type_client) or 1
    refData.currency_type2_client = tonumber(skinCfgInfo.currency_type2_client) or 1
    refData.skin_id = tonumber(skinCfgInfo.skin_id)
    refData.product_id = tonumber(skinCfgInfo.product_id)
    if refData.state == self.define.UPLOAD_STATE.ON then
      local censorStatus = self:GetItemCensorState(refData) == self.define.CENSOR_STATE.PASS
      local hideStatus = refData.is_hide == 0
      local saleType, leftday = NewDeveloperStoreSkinDataHelper:GetTimeLimitProductLeftTime(refData)
      local insertEnable = hideStatus and censorStatus
      if saleType == self.define.SALE_TYPE.TIME_LIMIT then
        insertEnable = insertEnable and 0 < leftday
      end
      if insertEnable then
        self.skinSellList[#self.skinSellList + 1] = refData
      end
    end
    self.skinCfgList[refData.real_pos] = refData
    self.skinCfgMap[skinCfgInfo.skin_id] = skinCfgInfo
    self.productCfgMap[skinCfgInfo.product_id] = skinCfgInfo
  end
  self:SetOwndSkinInfos(GetSelfUin(), data.skin_list or {})
  print("dev_store_skin SetSkinProducts:", AccountManager:getUin(), self.skinCfgList)
  print("dev_store_skin SetSkinProducts:", AccountManager:getUin(), self.skinSellList)
end

function NewDeveloperStoreSkinDataHelper:SetOwndSkinInfos(uin, ownedSkinList)
  self.userSkinInfos[uin] = {}
  print("dev_store_skin SetOwndSkinInfos self.productCfgMap", AccountManager:getUin(), self.productCfgMap)
  local usingSkinInfo
  local skinList = {}
  local skinMap = {}
  for i = 1, #ownedSkinList do
    local skinData = ownedSkinList[i]
    local skinInfo = {
      uin = tonumber(skinData.uin),
      map_id = skinData.map_id,
      product_id = tonumber(skinData.product_id) or 0,
      expire_time = skinData.expire_time,
      is_using = skinData.is_using == 1
    }
    skinInfo.itemData = self.productCfgMap[skinInfo.product_id]
    if skinInfo.is_using then
      usingSkinInfo = skinInfo
    end
    skinList[#skinList + 1] = skinInfo
    skinMap[skinInfo.product_id] = skinInfo
  end
  self.userSkinInfos[uin].usingSkinInfo = usingSkinInfo
  self.userSkinInfos[uin].skinList = skinList
  self.userSkinInfos[uin].skinMap = skinMap
  print("dev_store_skin SetOwndSkinInfos:", uin, self.userSkinInfos)
end

function NewDeveloperStoreSkinDataHelper:GetUserSkinList(uin)
  if not self.userSkinInfos[uin] then
    return {}
  end
  return self.userSkinInfos[uin].skinList or {}
end

function NewDeveloperStoreSkinDataHelper:GetUserUsingSkin(uin)
  if not self.userSkinInfos[uin] then
    return nil
  end
  return self.userSkinInfos[uin].usingSkinInfo
end

function NewDeveloperStoreSkinDataHelper:GetSkinListNum()
  local skinList = self:GetUserSkinList(GetSelfUin())
  return #skinList
end

function NewDeveloperStoreSkinDataHelper:GetSkinCfgList()
  return self.skinCfgList
end

function NewDeveloperStoreSkinDataHelper:GetSkinCfg(modelID)
  for k, v in pairs(self.skinCfgList) do
    if v.modelInfo and v.modelInfo.modelID == modelID then
      return v
    end
  end
  return nil
end

function NewDeveloperStoreSkinDataHelper:GetSkinProductNum()
  local num = 0
  if IsDeveloperStoreModeStash() then
    num = self:GetSkinListNum()
  elseif IsDeveloperStoreModePlay() then
    num = self:GetSkinSellListNum()
  else
    num = self:GetSkinCfgNum()
  end
  return num
end

function NewDeveloperStoreSkinDataHelper:GetSkinCfgNum()
  return #self.skinCfgList
end

function NewDeveloperStoreSkinDataHelper:GetSkinCfgByIdx(idx)
  return self.skinCfgList[idx]
end

function NewDeveloperStoreSkinDataHelper:GetSkinSellListNum()
  return #self.skinSellList
end

function NewDeveloperStoreSkinDataHelper:GetSkinProductByIdx(idx)
  local itemData
  if IsDeveloperStoreModeStash() then
    local skinList = self:GetUserSkinList(GetSelfUin())
    local skinInfo = skinList[idx]
    itemData = skinInfo and skinInfo.itemData
  elseif IsDeveloperStoreModePlay() then
    itemData = self.skinSellList[idx]
  else
    itemData = self.skinCfgList[idx]
  end
  return itemData
end

function NewDeveloperStoreSkinDataHelper:AddSkinProducts(data)
  data.isNeedTip = true
  local index = #self.skinCfgList + 1
  data.real_pos = index
  self.skinCfgList[index] = data
  self.skinCfgMap[tonumber(data.skin_id)] = data
end

function NewDeveloperStoreSkinDataHelper:IsShopSkinExist(itemData)
  for k, v in pairs(self.skinCfgList) do
    if v.product_id == itemData.product_id then
      return true
    end
  end
  return false
end

function NewDeveloperStoreSkinDataHelper:ModifyProduct(data)
  data.isNeedTip = true
  self.skinCfgList[data.real_pos] = data
end

function NewDeveloperStoreSkinDataHelper:SetCurClickItem(item)
  self.curClickSkinItem = item
end

function NewDeveloperStoreSkinDataHelper:GetCurClickSwapItem()
  return self.curCliskSwapItem
end

function NewDeveloperStoreSkinDataHelper:SetCurClickSwapItem(itemData)
  self.curCliskSwapItem = itemData
end

function NewDeveloperStoreSkinDataHelper:SwapItemPos(itemData)
  local pos1 = itemData.real_pos
  local pos0 = self.curCliskSwapItem.real_pos
  self.skinCfgList[pos0], self.skinCfgList[pos1] = self.skinCfgList[pos1], self.skinCfgList[pos0]
  self.skinCfgList[pos0].real_pos = pos0
  self.skinCfgList[pos1].real_pos = pos1
  self.curCliskSwapItem = nil
end

function NewDeveloperStoreSkinDataHelper:RemoveCurSkinItem()
  if not self.curClickSkinItem then
    return
  end
  for k, v in pairs(self.skinCfgList) do
    if v.skin_id == self.curClickSkinItem.skin_id then
      self.skinCfgMap[v.skin_id] = nil
      table.remove(self.skinCfgList, k)
      break
    end
  end
  self.curClickSkinItem = nil
end

function NewDeveloperStoreSkinDataHelper:CheckStoreSkinCondiction(condition_configs)
  local uin = AccountManager:getUin()
  local mapid, authorUin = GetMapIdAndUin()
  if not condition_configs then
    return false
  end
  condition_configs.uin_list = condition_configs.uin_list or {}
  condition_configs.mapid_list = condition_configs.mapid_list or {}
  if #condition_configs.uin_list == 0 then
    return true
  end
  for i = 1, #condition_configs.uin_list do
    local uin = condition_configs.uin_list[i]
    if uin == AccountManager:getUin() then
      return true
    end
  end
  for i = 1, #condition_configs.mapid_list do
    local map_id = condition_configs.mapid_list[i]
    if mapid == map_id then
      return true
    end
  end
  return false
end

function NewDeveloperStoreSkinDataHelper:CheckSkinSwitchOpen(isEdit)
  if not ns_version then
    return false
  end
  if not isEdit and self:GetSkinSellListNum() == 0 then
    return false
  end
  return self:CheckStoreSkinCondiction(ns_version.Wares_avatar)
end

function NewDeveloperStoreSkinDataHelper:CheckStashSwitchOpen()
  if not ns_version then
    return false
  end
  return self:CheckStoreSkinCondiction(ns_version.Warehouse_avatar)
end

function NewDeveloperStoreSkinDataHelper:IsSkinCfgExist(itemData)
  if not itemData then
    return false
  end
  local skinInfo = self.skinCfgMap[itemData.skin_id]
  if not itemData.isEdit and skinInfo then
    return true
  end
  if skinInfo and skinInfo.product_id ~= itemData.product_id then
    return true
  end
  return false
end

function NewDeveloperStoreSkinDataHelper:GetOwnedSkinInfo(uin, product_id)
  if not self.userSkinInfos[uin] or not self.userSkinInfos[uin].skinMap then
    return nil
  end
  return self.userSkinInfos[uin].skinMap[product_id]
end

function NewDeveloperStoreSkinDataHelper:IsSkinOwned(itemData)
  if not itemData then
    return false
  end
  local isOwned = self:GetOwnedSkinInfo(GetSelfUin(), itemData.product_id) ~= nil
  return isOwned
end

function NewDeveloperStoreSkinDataHelper:IsSkinUsing(itemData)
  if not itemData then
    return false
  end
  local skinInfo = self:GetOwnedSkinInfo(GetSelfUin(), itemData.product_id)
  return skinInfo.is_using
end

function NewDeveloperStoreSkinDataHelper:GetSkininfoBymodelID(modelID)
  local list = self.skinCfgList
  for i = 1, #list do
    if list[i].modelInfo.modelID == modelID then
      return copy_table(list[i])
    end
  end
end

function NewDeveloperStoreSkinDataHelper:GetMaxSkinCfgLimit()
  return 99
end

function NewDeveloperStoreSkinDataHelper:GetMakeModeConsorData(itemData)
  local consorData = itemData
  if CurWorld:isGameMakerMode() and self:IsCensorAccess() then
    consorData = itemData.consor_data
    if not consorData or not next(consorData) then
      consorData = itemData
    else
      consorData.consor_state = itemData.consor_state
      consorData.real_pos = itemData.real_pos
    end
  end
  return consorData
end

function NewDeveloperStoreSkinDataHelper:ReqCensorSkinNameDesc(censorData, callfunc)
  local mapid, authorUin = GetMapIdAndUin()
  local params = {
    map_id = mapid,
    name = censorData.name,
    desc = censorData.desc
  }
  local Url = self:getReqURL("check_name_desc", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code, msg, result = self:ParseRetStr(retstr)
    if not result then
      if callfunc then
        callfunc()
      end
      return
    end
    local data = result.data
    if callfunc then
      callfunc(code, data)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreSkinDataHelper:GetDaySec()
  return 86400
end

function NewDeveloperStoreSkinDataHelper:IsOnDiscount(itemData)
  local sale_type = itemData and itemData.sale_type
  if sale_type == self.define.SALE_TYPE.DISCOUNT and itemData.discount_time_limit then
    local currentTime = getServerNow()
    local upLoadTime = itemData.judge_pass_time or currentTime
    if self:GetItemCensorState(itemData) ~= self.define.CENSOR_STATE.PASS then
      upLoadTime = currentTime
    end
    return itemData.discount_time_limit - (currentTime - upLoadTime) / self:GetDaySec() > 0
  end
  return false
end

function NewDeveloperStoreSkinDataHelper:GetTimeLimitProductLeftTime(itemData)
  local sale_type = itemData and itemData.sale_type or self.define.SALE_TYPE.NONE
  local currentTime = getServerNow()
  local upLoadTime = itemData.judge_pass_time or currentTime
  if self:GetItemCensorState(itemData) ~= self.define.CENSOR_STATE.PASS then
    upLoadTime = currentTime
  end
  local leftDay = 0
  if sale_type == self.define.SALE_TYPE.DISCOUNT and itemData.discount_time_limit then
    leftDay = math.ceil(itemData.discount_time_limit - (currentTime - upLoadTime) / self:GetDaySec())
  elseif sale_type == self.define.SALE_TYPE.TIME_LIMIT and itemData.onsale_time_limit then
    leftDay = math.ceil(itemData.onsale_time_limit - (currentTime - upLoadTime) / self:GetDaySec())
  end
  return sale_type, leftDay
end

function NewDeveloperStoreSkinDataHelper:IsCensorAccess()
  return true
end

function NewDeveloperStoreSkinDataHelper:GetItemCensorState(itemData)
  if self:IsCensorAccess() then
    return itemData.consor_state
  else
    return self.define.CENSOR_STATE.PASS
  end
end

function NewDeveloperStoreSkinDataHelper:ReqGetCensorProduct(callfunc)
  local Url = self:getReqURL("get_collect_product", {})
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code, msg, result = self:ParseRetStr(retstr)
    if not result then
      return
    end
    local data = result.data
    if callfunc then
      callfunc(data)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreSkinDataHelper:IsChecker()
  return IsUserOuterChecker(AccountManager:getUin())
end

function NewDeveloperStoreSkinDataHelper:ReqGetSkinProductCfgLeaveWorld(mapid, callfunc, userData)
  local params = {map_id = mapid}
  local Url = self:getReqURL("get_skin_product_cfg", params)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr, userData)
    local code, msg, result = self:ParseRetStr(retstr)
    if not result then
      return
    end
    local data = result.data
    if callfunc then
      callfunc(data, userData)
    end
  end, userData, nil, 2)
end

function NewDeveloperStoreSkinDataHelper:GetMyLeftMoneyReport(style)
  local str = ""
  local miniCoin = AccountManager:getAccountData():getMiniCoin() or ""
  local miniBean = AccountManager:getAccountData():getMiniBean() or ""
  local miniPoint = AccountManager:getAccountData():getADPoint() or ""
  if style == 1 then
    str = str .. miniCoin
  elseif style == 2 then
    str = str .. miniCoin .. "-" .. miniBean
  elseif style == 3 then
    str = str .. miniCoin .. "-" .. miniBean .. "-" .. miniPoint
  end
  return str
end

function NewDeveloperStoreSkinDataHelper:BuyStudioProduct(itemData, isForever, buyStatusCall)
  local mapid, authorUin = GetMapIdAndUin()
  if not DeveloperStoreMapIsUpload(mapid) then
    ShowGameTipsWithoutFilter(GetS(23048))
    MiniLog("Studio BuyStudioProduct...unUpload...mapid=", mapid)
    StudioBuyStudioGoodResultEmit(1001, "The map was not uploaded!", itemData.id, authorUin, itemData.goods_num)
    return
  end
  local hasNum = 0
  local needNum = isForever and itemData.price
  local costType = itemData.ptype
  local costId = self.define.costId.coin
  local costName = self.define.costName.coin
  if costType == g_DeveloperConfig.Developer.CurrencyType.Money then
    hasNum = AccountManager:getAccountData():getMiniCoin()
    costId = self.define.costId.coin
    costName = self.define.costName.coin
  elseif costType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    hasNum = AccountManager:getAccountData():getMiniBean()
    costId = self.define.costId.bean
    costName = self.define.costName.bean
  elseif costType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    hasNum = AccountManager:getAccountData():getADPoint()
    costId = self.define.costId.point
    costName = self.define.costName.point
  end
  MiniLog("Studio BuyStudioProduct...hasNum=" .. hasNum .. " needNum=" .. needNum)
  if needNum > hasNum then
    if costType == g_DeveloperConfig.Developer.CurrencyType.Money then
      MiniLog("Studio BuyStudioProduct...mini coin NotEnough")
      DeveloperStoreBuyItemForMoneyNotEnough(needNum, hasNum, itemData.id)
    elseif costType == g_DeveloperConfig.Developer.CurrencyType.Coin then
      NotEnoughMiniBeanToConvert(needNum - hasNum)
    elseif costType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
      if ClientMgr:isPC() then
        ShowGameTipsWithoutFilter(GetS(23045))
      else
        ShowGameTipsWithoutFilter(GetS(30113))
      end
    end
    if buyStatusCall then
      buyStatusCall(-1)
    end
    StudioBuyStudioGoodResultEmit(1005, "MiniCoin is not enough!", itemData.id, authorUin, itemData.goods_num)
    return
  end
  local content = GetS(23223, costName, needNum, itemData.name)
  if itemData.isStudio == true and itemData.goodsNum ~= nil then
    local count = needNum * itemData.goodsNum
    content = GetS(23223, costName, count, itemData.name)
    needNum = count
  end
  GetInst("SkinDiscountManager"):SetSkinDiscountData(nil)
  GetInst("SkinDiscountManager"):OpenSkinBuyMsgBox(5, content, GetS(3802), -4, needNum, needNum, costId, function(btnName)
    if btnName == "right" then
      self:ReqBuyStudioProduct(mapid, itemData, isForever, buyStatusCall)
    else
      StudioBuyStudioGoodResultEmit(1002, "User cancels purchase!", itemData.id, authorUin, itemData.goods_num)
    end
  end)
end

function NewDeveloperStoreSkinDataHelper:getStudioUrl(act)
  local uin_ = AccountManager:getUin() or get_default_uin()
  local ostime = getServerTime()
  local s2_, s2t, s2tpure = get_login_sign()
  local auth_ = gFunc_getmd5(ostime .. s2_ .. uin_)
  local param_str = string.format("&uin=%s&s2t=%s&ct=%s&from=8&auth=%s", uin_, s2tpure, ostime, auth_)
  local web = self.studioStrUrl .. "/miniw/res"
  local url = string.format("%s?act=%s%s", web, act, param_str)
  MiniLog("Studio getStudioUrl...url=" .. url)
  return url
end

function NewDeveloperStoreSkinDataHelper:getStudioUrl_MiniStudio(act)
  local uin_ = AccountManager:getUin() or get_default_uin()
  local ostime = getServerTime()
  local s2_, s2t, s2tpure = get_login_sign()
  local auth_ = gFunc_getmd5(ostime .. s2_ .. uin_)
  local param_str = string.format("&uin=%s&s2t=%s&ct=%s&from=8&auth=%s", uin_, s2tpure, ostime, auth_)
  local web = self.studioStrUrl .. "/miniw/ministudio_shop"
  local url = string.format("%s?act=%s%s", web, act, param_str)
  MiniLog("Studio getStudioUrl_MiniStudio...url=" .. url)
  return url
end

function NewDeveloperStoreSkinDataHelper:ParseStudioRetStr(retstr)
  local code = -1
  local msg = "studio developerstore unknown error:" .. (retstr or "nil")
  local ret
  print("dev_store_studio ParseStudioRetStr:", retstr)
  if retstr then
    ret = safe_string2table(retstr)
    print("dev_store_studio ParseStudioRetStr ret:", ret)
    if ret then
      code = ret.code
      msg = ret.msg
    else
      msg = "\230\149\176\230\141\174\232\167\163\230\158\144\229\135\186\233\148\153\228\186\134"
    end
  end
end

function NewDeveloperStoreSkinDataHelper:ReqGetDevStoreStudioProducts(callfunc, isStudio, goodsNum, goodsid)
  local mapid, authorUin = GetMapIdAndUin()
  local Url = ""
  if isStudio == true and goodsNum ~= nil then
    Url = self:getStudioUrl_MiniStudio("shop_get_cfg")
  else
    Url = self:getStudioUrl("shop_get_cfg")
  end
  Url = Url .. "&mapid=" .. mapid
  MiniLog("Studio ReqGetDevStoreStudioProducts... Url:" .. tostring(Url))
  ns_http.func.rpc_string_raw_ex(Url, function(retstr)
    local code = -1
    local msg = "studio developerstore unknown error:" .. (retstr or "nil")
    local ret
    if retstr then
      ret = safe_string2table(retstr)
      MiniLog("Studio dev_store_studio shop_get_cfg... ret:", tostring(ret))
      if ret then
        code = ret.code
        msg = ret.msg
      else
        msg = "\230\149\176\230\141\174\232\167\163\230\158\144\229\135\186\233\148\153\228\186\134"
      end
    end
    if code ~= ErrorCode.OK then
      ShowGameTipsWithoutFilter(code and errMsg[code] or msg)
      StudioBuyStudioGoodResultEmit(1003, "The goods query failed!", goodsid, authorUin, goodsNum)
      return
    end
    if not ret then
      StudioBuyStudioGoodResultEmit(1003, "The goods query failed!", goodsid, authorUin, goodsNum)
      return
    end
    self.studioCfgList = ret.data.list
    MiniLog("Studio dev_store_studio shop_get_cfg....studioCfgList=", TableToStr(self.studioCfgList))
    if next(self.studioCfgList) == nil then
      StudioBuyStudioGoodResultEmit(1006, "Developer store goods is empty!", goodsid, authorUin, goodsNum)
      return
    end
    if callfunc then
      MiniLog("Studio dev_store_studio callfunc success....")
      callfunc(ret.data)
    end
  end, nil, nil, 2)
end

function NewDeveloperStoreSkinDataHelper:GetStudioProductInfoByID(product_id)
  local list = self.studioCfgList
  MiniLog("Studio dev_store_studio GetStudioProductInfoByID....studioCfgList=", TableToStr(self.studioCfgList))
  for i = 1, #list do
    if list[i].id == product_id then
      return copy_table(list[i])
    end
  end
end

function NewDeveloperStoreSkinDataHelper:ReqBuyStudioProduct(mapid, itemData, isForever, buyStatusCall)
  local goods_id = itemData.id
  local isStudio = false
  local goods_num = ""
  if itemData.isStudio ~= nil then
    isStudio = itemData.isStudio
  end
  local Url = ""
  if isStudio == true and itemData.goodsNum ~= nil then
    Url = self:getStudioUrl_MiniStudio("shop_buy")
    goods_num = itemData.goodsNum
    Url = Url .. "&mapid=" .. mapid .. "&goods_id=" .. goods_id .. "&goods_num=" .. goods_num
  else
    Url = self:getStudioUrl("shop_buy")
    Url = Url .. "&mapid=" .. mapid .. "&goods_id=" .. goods_id
  end
  MiniLog("Studio ReqBuyStudioProduct...Url=", Url)
  ns_http.func.rpc_string_raw_ex(Url, function(retstr)
    local code = -1
    local msg = "dev_store_studio ReqBuyStudioProduct unknown error:" .. (retstr or "nil")
    local ret
    if retstr then
      ret = safe_string2table(retstr)
      MiniLog("dev_store_studio ReqBuyStudioProduct ret:", TableToStr(ret))
      if ret then
        code = ret.code
        msg = ret.msg
      else
        msg = "\230\149\176\230\141\174\232\167\163\230\158\144\229\135\186\233\148\153\228\186\134"
      end
    end
    if buyStatusCall then
      buyStatusCall(code)
    end
    local uin_ = AccountManager:getUin() or get_default_uin()
    StudioBuyStudioGoodResultEmit(code, msg, goods_id, uin_, goods_num)
    if code ~= ErrorCode.OK then
      local errMsg = "\232\180\173\228\185\176\229\164\177\232\180\165!" .. "code:" .. code .. " error message:" .. msg
      return
    end
  end, nil, nil, 2)
end

NewDeveloperStoreSkinDataHelper:GetInst()
