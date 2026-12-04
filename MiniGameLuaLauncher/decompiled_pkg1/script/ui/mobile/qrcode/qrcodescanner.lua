local tonumber = _G.tonumber
local tostring = _G.tostring
local PARSE_TO_NEXT = false
local DIGESTED = true
_G.ITEM_ID_TO_SKIN_ID = {
  [13021] = 1,
  [13022] = 2,
  [13023] = 3,
  [13024] = 4,
  [13025] = 5,
  [13026] = 6,
  [13027] = 7,
  [13028] = 8,
  [13029] = 9,
  [13030] = 10,
  [13031] = 11,
  [13032] = 12,
  [13033] = 13,
  [13034] = 14,
  [13035] = 15,
  [13036] = 16,
  [13037] = 17,
  [13038] = 18,
  [13039] = 19,
  [13040] = 20,
  [13041] = 21,
  [13042] = 22,
  [13043] = 23,
  [20401] = 24,
  [20402] = 25,
  [20403] = 26,
  [20404] = 27,
  [20405] = 28,
  [20406] = 29,
  [20407] = 30,
  [20408] = 31,
  [20409] = 32,
  [20410] = 33,
  [20411] = 34,
  [20412] = 35,
  [20413] = 36,
  [20414] = 37,
  [20415] = 38,
  [20416] = 39,
  [20417] = 40,
  [20418] = 41,
  [20419] = 42,
  [20420] = 43,
  [20421] = 44,
  [20422] = 45,
  [20423] = 46,
  [20424] = 47
}
local AbsRedeemCodeParser = {
  m_szCDKey = nil,
  m_tBindRedeemCodeResult = nil,
  m_aPropIds = {},
  m_aPropNums = {},
  ON_RESPONSE_RECEIVE_TIPS = {
    [-2] = 20304,
    [-1] = 4908,
    [0] = 758,
    [1] = 4921,
    [3] = 4914,
    [2] = 20303,
    [4] = 20303,
    [7] = 20303,
    [8] = 9918,
    [9] = 20303,
    [5] = 4908,
    [11] = 20301,
    [12] = 4910,
    [17] = 31028
  },
  ShowQRActiveNewSkin = 0
}
local AbsECommercialMiniCoinParser = {
  m_szCDKey = "",
  m_bHasReceived = false,
  m_bReceivedStartTick = 99999,
  m_aShowList = {},
  MAP_MSG_TO_TIPS_ID = {
    success = 9912,
    try_again_later = 9913,
    already_received = 9914,
    maximum_number_of_errors = 9915,
    cdk_non_existent = 9916,
    config_non_existent = 9916,
    probability_anomaly = 9917,
    cdk_anomaly = 9918,
    cdk_expired = 4912,
    version_environment = 9919,
    uin_limit_day = 9920,
    uin_limit_config = 9921,
    sign_error = 9922,
    sign_timeout = 9922,
    contact_customer_service = 9923,
    service_error = 9924,
    db_server_error = 9924
  }
}
local AbsECommercialYinXiangCardParser = {
  YXC_MSG_TO_TIPS_ID = {
    CARD_USED = 9912,
    INVALID_CARD = 9913,
    MAX_TIMES_LIMIT = 9914,
    USE_CARD_FAILED = 9915,
    NO_ACTIVE_CARD = 9916,
    REPEAT_ACTIVE_CARD = 9916,
    CALC_TIMES_FAILED = 9917,
    ADD_FRAME_FAILED = 9918,
    ADD_MEDAL_FAILED = 4912,
    SAVE_DATA_FAILED = 9919
  }
}
local QRCodeScanner = {
  FUNC_NAME_PARSE_QR_CODE = "parseQRCode"
}
_G.QRCodeScanner = QRCodeScanner

function QRCodeScanner:derive()
  local clsChild = {}
  self.__index = self
  setmetatable(clsChild, self)
  return clsChild
end

function QRCodeScanner:init()
  self.m_szQRCode = ""
  self[self.FUNC_NAME_PARSE_QR_CODE] = function(self, qrCode)
    self.EntranceParser[self.FUNC_NAME_PARSE_QR_CODE](self.EntranceParser, qrCode)
  end
  self:registerResponsibilityChainFunctions()
end

function QRCodeScanner:registerResponsibilityChainFunctions()
  local EntranceParser = self:createParser()
  local AddFriendParser = self:createParser()
  local JoinRoomParser = self:createParser()
  local ECommercialMiniCoinParser = self:createParser(AbsECommercialMiniCoinParser)
  local ECommercialYinXiangCardParser = self:createParser(AbsECommercialYinXiangCardParser)
  local RedeemCodeParser = self:createParser(AbsRedeemCodeParser)
  local SkinParser = self:createParser()
  local UnknownParser = self:createParser()
  self.EntranceParser = EntranceParser
  self.AddFriendParser = AddFriendParser
  self.JoinRoomParser = JoinRoomParser
  self.ECommercialMiniCoinParser = ECommercialMiniCoinParser
  self.ECommercialYinXiangCardParser = ECommercialYinXiangCardParser
  self.RedeemCodeParser = RedeemCodeParser
  self.SkinParser = SkinParser
  self.UnknownParser = UnknownParser
  self.m_clsCurrentParser = EntranceParser
  self:linkParser(EntranceParser, AddFriendParser)
  self:linkParser(AddFriendParser, JoinRoomParser)
  self:linkParser(JoinRoomParser, ECommercialMiniCoinParser)
  self:linkParser(ECommercialMiniCoinParser, ECommercialYinXiangCardParser)
  self:linkParser(ECommercialYinXiangCardParser, RedeemCodeParser)
  self:linkParser(RedeemCodeParser, SkinParser)
  self:linkParser(SkinParser, UnknownParser)
  self:registerChainFunction(self.parseQRCodeEntrance, EntranceParser)
  self:registerChainFunction(self.parseAddFriendCode, AddFriendParser)
  self:registerChainFunction(self.parseJoinRoomCode, JoinRoomParser)
  self:registerChainFunction(self.parseECommercialMiniCoin, ECommercialMiniCoinParser)
  self:registerChainFunction(self.parseRedeemCode, RedeemCodeParser)
  self:registerChainFunction(self.parseSkinCode, SkinParser)
  self:registerChainFunction(self.parseUnknownCode, UnknownParser)
  self:registerChainFunction(self.parseECommercialYinXiangCard, ECommercialYinXiangCardParser)
end

function QRCodeScanner:createParser(clsParent)
  local clsChild = {}
  if clsParent then
    clsParent.__index = clsParent
    setmetatable(clsChild, clsParent)
  end
  clsChild.m_clsHolder = self
  
  function clsChild:toString()
    return tostring(self)
  end
  
  return clsChild
end

function QRCodeScanner:linkParser(clsParser, clsNextParser)
  clsParser.m_clsNextParser = clsNextParser
end

function QRCodeScanner:registerChainFunction(funcParseQRCode, clsParser)
  clsParser[self.FUNC_NAME_PARSE_QR_CODE] = function(self, qrCode)
    self.m_szQRCode = qrCode
    local clsHolder = self.m_clsHolder
    clsHolder.m_clsCurrentParser = self
    if funcParseQRCode(clsHolder, qrCode) then
      return true
    end
    local clsNextParser = self.m_clsNextParser
    return clsNextParser and clsNextParser[clsHolder.FUNC_NAME_PARSE_QR_CODE] and clsNextParser[clsHolder.FUNC_NAME_PARSE_QR_CODE](clsNextParser, clsHolder.m_szQRCode)
  end
  return self
end

function QRCodeScanner:onAsyncFailedResponseToNextParser()
  local clsNextParser = self.m_clsCurrentParser.m_clsNextParser
  return clsNextParser and clsNextParser[self.FUNC_NAME_PARSE_QR_CODE] and clsNextParser[self.FUNC_NAME_PARSE_QR_CODE](clsNextParser, self.m_szQRCode)
end

function QRCodeScanner:trim(sz)
  if not sz then
    return ""
  end
  local after = {}
  for i = 1, #sz do
    local c = sz:sub(i, i)
    if c ~= " " then
      after[#after + 1] = c
    end
  end
  return table.concat(after)
end

function QRCodeScanner:parseQRCodeEntrance(qrCode)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("parseQRCodeEntrance(): qrCode = " + qrCode)
  if not qrCode or type(qrCode) ~= "string" or #qrCode <= 0 then
    return DIGESTED
  end
  qrCode = self:trim(qrCode)
  if not ClientCurGame:isInGame() then
    ShowMiniLobby()
  end
  if IsUIFrameShown("Shop") then
    local mvcFrame = GetInst("UIManager"):GetCtrl("Shop")
    mvcFrame:CloseBtnClicked()
  end
  self.m_szQRCode = qrCode
  return PARSE_TO_NEXT
end

function QRCodeScanner:parseAddFriendCode(qrCode)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("parseAddFriendCode(): qrCode = " + qrCode)
  local playeruin = string.match(qrCode, "^miniw_player_(%d+)$")
  if not playeruin then
    return PARSE_TO_NEXT
  end
  if ns_version and ns_version.scan_qr_code and not check_apiid_ver_conditions(ns_version.scan_qr_code.add_friends) then
    return DIGESTED
  end
  SearchPlayerByUin(tonumber(playeruin))
  if IsUIFrameShown("Shop") then
    local mvcFrame = GetInst("UIManager"):GetCtrl("Shop")
    mvcFrame:CloseBtnClicked()
  end
  return DIGESTED
end

function QRCodeScanner:parseJoinRoomCode(qrCode)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("parseJoinRoomCode(): qrCode = " + qrCode)
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    return PARSE_TO_NEXT
  end
  local json = JSON:decode(qrCode)
  if not (json and json.Type) or json.Type ~= "joinroom" then
    return PARSE_TO_NEXT
  end
  local curTick = AccountManager:getSvrTime()
  if not json.CollaborationMode then
    if not AccountManager:isSameDay(json.Time, curTick) then
      ShowGameTips(GetS(3579), 3)
      return DIGESTED
    end
  else
    if curTick - json.Time > 60 then
      ShowGameTips("\232\175\165\233\130\128\232\175\183\230\182\136\230\129\175\229\183\178\232\191\135\230\156\159", 3)
      return DIGESTED
    end
    local addTime = GetAddFriendTime(json.RoomUin)
    if not IsMyFriend(json.RoomUin) or not addTime then
      MessageBox(4, GetS(25822))
      return DIGESTED
    end
    local day = 7
    if ns_version and ns_version.mapRoomInviteFriend and ns_version.mapRoomInviteFriend.day then
      day = ns_version.mapRoomInviteFriend.day
    end
    local timeDay = math.floor((curTick - addTime) / 86400)
    if timeDay < 1 then
      timeDay = 1
    end
    if day > timeDay then
      local msg = GetS(25827, day, timeDay)
      MessageBox(4, msg)
      return DIGESTED
    end
  end
  ShowLoadLoopFrame3(true, "file:QRCodeScanner -- func:parseJoinRoomCode")
  ShowGameTips(GetS(1205), 3)
  if IsUIFrameShown("Shop") then
    local mvcFrame = GetInst("UIManager"):GetCtrl("Shop")
    mvcFrame:CloseBtnClicked()
  end
  local worldID = json.WorldID or 1
  local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(json.RoomUin)
  if homeWorldId == worldID then
    EnterFriendHomeMap(json.RoomUin, json.PW)
  else
    local t_autojump_service = _G.t_autojump_service
    t_autojump_service.play_together.anchorUin = json.RoomUin
    t_autojump_service.play_together.password = json.PW
    t_autojump_service.play_together.type = "scanedjoinroom"
    t_autojump_service.play_together.isRoomOwner = json.IsRoomOwner > 0
    t_autojump_service.play_together.worldId = worldID
    t_autojump_service.play_together.GuestInCollaborationModeArr[worldID] = json.CollaborationMode
    t_autojump_service.play_together.LoginRoomServer()
  end
  RoomInteractiveData.curRoomPW = json.PW
  return DIGESTED
end

function QRCodeScanner:parseUnknownCode(qrCode)
  return DIGESTED
end

function QRCodeScanner:parseRedeemCode(qrCode)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("parseRedeemCode(): qrCode = " + qrCode)
  self.m_szQRCode = qrCode
  local cdkey
  if is_https_url(qrCode) then
    local http_url = qrCode
    local index = string.find(http_url, "cdkey=")
    print("parseRedeemCode(): index = " + index)
    if not index then
      return PARSE_TO_NEXT
    end
    cdkey = string.sub(http_url, index + 6)
  else
    cdkey = qrCode
  end
  print("parseRedeemCode(): cdkey = " + cdkey)
  self.RedeemCodeParser.m_szCDKey = cdkey
  local env = GetIWorldConfig():getGameData("game_env")
  local http_request_url = ClientUrl:GetUrlString("CDKExchange")
  http_request_url = http_request_url .. cdkey
  http_request_url = http_request_url .. "&denv=" .. env
  http_request_url = url_addParams(http_request_url)
  print("parseRedeemCode(): http_request_url = " + http_request_url)
  
  local function callback(json)
    self.RedeemCodeParser:onResponseCheckBindingEnabled(json)
  end
  
  ns_http.func.rpc_string(http_request_url, callback)
  return DIGESTED
end

function QRCodeScanner:parseSkinCode(qrCode)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("parseSkinCode(): qrCode = " + qrCode)
  self.RedeemCodeParser:QRConverSkin(qrCode)
  return DIGESTED
end

function AbsRedeemCodeParser:onResponseCheckBindingEnabled(json)
  print("onResponseCheckBindingEnabled(): ")
  print("onResponseCheckBindingEnabled(): json = " + json)
  if type(json) == "string" and #json <= 0 then
    ShowGameTips(GetS(3516) .. "(j)")
    return
  end
  local ret = JSON:decode(json)
  self.m_tBindRedeemCodeResult = ret
  print("onResponseCheckBindingEnabled(): ret = " + ret)
  if not (ret and ret.type) or not ret.data then
    print("onResponseCheckBindingEnabled(): Such a cdkey cannot be parsed.")
    self.m_clsHolder:onAsyncFailedResponseToNextParser()
    return
  end
  print("onResponseCheckBindingEnabled(): ret.type = " + ret.type)
  print("onResponseCheckBindingEnabled(): ret.data.bind = " + ret.data.bind)
  print("onResponseCheckBindingEnabled(): type(ret.data.bind) = " + type(ret.data.bind))
  print("onResponseCheckBindingEnabled(): ret.data.title = " + ret.data.title)
  if ret.type == "new" then
    if ret.data.result ~= 0 then
      if ret.data.result == 5 then
        self.m_clsHolder:onAsyncFailedResponseToNextParser()
      else
        local toast
        print("onResponseCheckBindingEnabled(): type(ret.data.result) = " + type(ret.data.result))
        local errorTipsId = ret.data and ret.data.result and self.ON_RESPONSE_RECEIVE_TIPS[ret.data.result]
        print("onResponseCheckBindingEnabled(): errorTipsId = " + errorTipsId)
        if errorTipsId then
          toast = GetS(errorTipsId)
        else
          toast = GetS(284)
        end
        toast = toast .. "(" .. tostring(ret.data.result) .. ")"
        print("onResponseCheckBindingEnabled(): toast = " + toast)
        ShowGameTips(toast)
        ActivationCodeParseFail(self.m_szQRCode, ret.data.result)
        local eventMgr = GetInst("eventMgr")
        if eventMgr then
          eventMgr:dispatch(EnumGameEvent.CDKEY_FAILED, self.m_szQRCode, ret.data.result)
        end
      end
      return
    end
    if ret.data.result == 0 then
      GetInst("UserTaskInterface"):UserTaskEventReport("ExchangeCDKEY", 1)
    end
    if ret.data.bind == "1" or ret.data.bind == 1 then
      self:onBind()
    else
      self:onReceive()
    end
  else
    self:onReceiveOld()
  end
end

function AbsRedeemCodeParser:onBind()
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  local ret = self.m_tBindRedeemCodeResult
  local cdkey = ret.data.cdk_id or self.m_szCDKey
  print("onBind(): CDKey is enabled to be bound.")
  print("onBind(): cdkey = " + cdkey)
  local open_url = ret.data.redeem and ret.data.redeem or "https://activity.mini1.cn/?type=open_SkinARCamera&cdkey="
  if string.sub(open_url, 1, 4) == "http" then
    open_url = "s4_" .. open_url
  end
  if string.sub(open_url, -6) == "cdkey=" then
    open_url = open_url .. cdkey
  elseif string.find(open_url, "?", 1, true) then
    open_url = open_url .. "&cdkey=" .. cdkey
  else
    open_url = open_url .. "?cdkey=" .. cdkey
  end
  open_url = open_url .. "&env=" .. GetIWorldConfig():getGameData("game_env")
  if not string.find(open_url, "protrait=") then
    open_url = open_url .. "&portrait=1"
  end
  if not string.find(open_url, "openBrowser=") then
    if IsIosPlatform() then
      open_url = open_url .. "&openBrowser=3"
    else
      open_url = open_url .. "&openBrowser=2"
    end
  end
  print("onBind(): open_url = " + open_url)
  local hasItemIds = {}
  local mItemNums = {}
  if ret.data.cdk_prop_m then
    local cdk_prop_m = ret.data.cdk_prop_m
    for i = 1, #cdk_prop_m do
      local itemId = cdk_prop_m[i].prop_id
      if itemId and tonumber(itemId) then
        itemId = tonumber(itemId)
        hasItemIds[itemId] = true
        local itemNum = cdk_prop_m[i].p_number
        if itemNum and tonumber(itemNum) then
          mItemNums[itemId] = tonumber(itemNum)
        end
      end
    end
  end
  if ret.data.cdk_prop_f then
    local cdk_prop_f = ret.data.cdk_prop_f
    for i = 1, #cdk_prop_f do
      local itemId = cdk_prop_f[i].prop_id
      if itemId and tonumber(itemId) then
        itemId = tonumber(itemId)
        hasItemIds[itemId] = true
        local itemNum = cdk_prop_f[i].p_number
        if itemNum and tonumber(itemNum) then
          mItemNums[itemId] = tonumber(itemNum)
        end
      end
    end
  end
  print("onBind(): hasItemIds = " + hasItemIds)
  print("onBind(): mItemNums = " + mItemNums)
  JsBridge:clearRewardList()
  JsBridge:PushFunction(JsBridge.ExtractDefinedItem, hasItemIds, mItemNums)
  open_http_link(open_url)
end

function AbsRedeemCodeParser:onReceiveOld()
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  local ret = self.m_tBindRedeemCodeResult
  local cdkey = ret.data.cdk_id or self.m_szCDKey
  print("onReceiveOld(): old CDKey does not need binding.")
  print("onReceiveOld(): cdkey = " + cdkey)
  print("onReceiveOld(): self.m_szCDKey = " + self.m_szCDKey)
  local bIsSkinCode = false
  if #ret.data <= 0 then
    self:QRConverSkin(cdkey, bIsSkinCode)
    return
  end
  local mItemIdToSkinId = _G.ITEM_ID_TO_SKIN_ID
  for i = 1, #ret.data do
    local data = ret.data[i]
    local json = data.cdkey_content
    local tItemList = JSON:decode(json)
    for j = 1, 15 do
      local propId = tItemList["prop" .. j]
      if propId and mItemIdToSkinId[propId] then
        bIsSkinCode = true
        break
      end
    end
  end
  print("onReceiveOld(): bIsSkinCode = " + bIsSkinCode)
  self:QRConverSkin(cdkey, bIsSkinCode)
end

function AbsRedeemCodeParser:QRConverSkin(cdkey)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("QRConverSkin(): cdkey = " + cdkey)
  threadpool:work(self.onResponseARCDKey, self, cdkey)
end

function AbsRedeemCodeParser:onResponseARCDKey(cdkey)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("onResponseARCDKey(): cdkey = " + cdkey)
  local errorCode, result = AccountManager:ar_cdkey(cdkey)
  print("onResponseARCDKey(): errorCode = ", errorCode)
  print("onResponseARCDKey(): result = ", result)
  local RewardDisplay = self.m_clsRewardDisplay
  if errorCode ~= ErrorCode.OK then
    RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(self, nil)
    RewardDisplay:onFail(errorCode)
    RewardDisplay:recycle()
    self.m_clsRewardDisplay = RewardDisplay
    return
  end
  GetInst("UserTaskInterface"):UserTaskEventReport("ExchangeCDKEY", 1)
  if result.skinlist and #result.skinlist > 0 then
    local skinlist = result.skinlist
    for i = #skinlist, 1, -1 do
      local skinId = skinlist[i]
      if ItemUseSkinDefTools:isChameleonSkin(skinId) then
        RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(self, RewardDisplay, skinId, skinId == 34)
      else
        RewardDisplay = RewardDisplayFactory:newSkinDisplay(self, RewardDisplay, skinId)
      end
    end
  end
  if result.itemlist and 0 < #result.itemlist then
    local itemlist = result.itemlist
    for i = 1, #itemlist do
      local itemId = itemlist[i][1]
      local itemNum = itemlist[i][2]
      if 0 < itemId and 0 < itemNum and ItemUseSkinDefTools:isPermanentSkinItem(itemId) then
        RewardDisplay = RewardDisplayFactory:newSkinDisplay(self, RewardDisplay)
        RewardDisplay:setSkinItemId(itemId)
        print("onResponseARCDKey(): add skin")
      else
        RewardDisplay = RewardDisplayFactory:newItemDisplay(self, RewardDisplay, itemId, itemNum)
      end
    end
  end
  self.m_clsRewardDisplay = RewardDisplay
  RewardDisplay:show()
end

function AbsRedeemCodeParser:onReceive()
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("AbsRedeemCodeParser")
  local ret = self.m_tBindRedeemCodeResult
  local UNAVAILABLE = 0
  local cdkey = ret.data.cdk_id or self.m_szCDKey
  print("onReceive(): new CDKey does not need binding.")
  print("onReceive(): cdkey = " + cdkey)
  print("onReceive(): self.m_szCDKey = " + self.m_szCDKey)
  local env = GetIWorldConfig():getGameData("game_env")
  local apiId = GetClientInfo():GetAppId()
  local strVersion = GetClientInfo():GetClientVersionStr()
  local baseUrl = ClientUrl:GetUrlString("HttpCDK", "")
  baseUrl = baseUrl .. "?cdk_id=" .. cdkey
  baseUrl = baseUrl .. "&channel=" .. apiId
  baseUrl = baseUrl .. "&version=" .. strVersion
  baseUrl = baseUrl .. "&denv=" .. env
  baseUrl = url_addParams(baseUrl)
  print("onReceive(): baseUrl = " + baseUrl)
  local rpc_string = ns_http.func.rpc_string
  self:clearProps()
  
  local function callback(json)
    self:onResponseReceive(json)
  end
  
  local cdk_prop_m = ret.data.cdk_prop_m
  print("onReceive(): cdk_prop_m = " + cdk_prop_m)
  if cdk_prop_m and 0 < #cdk_prop_m then
    for i = 1, #cdk_prop_m do
      local is_receive = cdk_prop_m[i].is_receive
      if is_receive and is_receive ~= UNAVAILABLE then
        local mainPropUrl = baseUrl .. "&cdk_prop_id=" .. cdk_prop_m[i].m_cdk_prop_id
        mainPropUrl = mainPropUrl .. "&central=1"
        self:offerProp(cdk_prop_m[i].prop_id, cdk_prop_m[i].p_number)
        threadpool:work(rpc_string, mainPropUrl, callback)
      else
        print("onReceive(): current prop unavailable")
        ShowGameTips(GetS(20302) .. "(m)")
      end
    end
  end
  local cdk_prop_f = ret.data.cdk_prop_f
  print("onReceive(): cdk_prop_f = " + cdk_prop_f)
  if cdk_prop_f and 0 < #cdk_prop_f then
    for i = 1, #cdk_prop_f do
      local is_receive = cdk_prop_f[i].is_receive
      if is_receive and is_receive ~= UNAVAILABLE then
        local subPropUrl = baseUrl .. "&cdk_prop_id=" .. cdk_prop_f[i].m_cdk_prop_id
        subPropUrl = subPropUrl .. "&central=2"
        self:offerProp(cdk_prop_f[i].prop_id, cdk_prop_f[i].p_number)
        threadpool:work(rpc_string, subPropUrl, callback)
      else
        print("onReceive(): current prop unavailable")
        ShowGameTips(GetS(20302) .. "(f)")
      end
    end
  end
end

function AbsRedeemCodeParser:onResponseReceive(json)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("onResponseReceive(): json = " + json)
  if type(json) == "string" and #json <= 0 then
    ShowGameTips(GetS(146) .. "(j)")
    return
  end
  local ret = JSON:decode(json)
  print("onResponseReceive(): ret = " + ret)
  if not ret or not ret.data then
    print("onResponseReceive(): no return: ret = " + ret)
    print("onResponseReceive(): cannot access prop: ")
    local toast = GetS(3280)
    if ret then
      toast = toast .. "(d)"
    else
      toast = toast .. "(r)"
    end
    ShowGameTips(toast)
    return
  end
  print("onResponseReceive(): ret.data.result = " + ret.data.result)
  print("onResponseReceive(): type(ret.data.result) = " + type(ret.data.result))
  local itemId, itemNum = self:pollProp()
  print("onResponseReceive(): itemId = " + itemId)
  print("onResponseReceive(): itemNum = " + itemNum)
  if ret.data.result ~= 0 then
    print("onResponseReceive(): cannot access prop: ret = " + ret)
    local toast
    if ret.data.result == -2 or ItemUseSkinDefTools:checkSkinOwnedByItemId(itemId) then
      toast = GetS(20304)
    elseif ItemUseSkinDefTools:checkAvatarOwned(itemId) then
      toast = GetS(20304)
    else
      local errorTipsId = self.ON_RESPONSE_RECEIVE_TIPS[ret.data.result]
      if errorTipsId then
        toast = GetS(errorTipsId)
      else
        toast = GetS(3280)
      end
      print("onResponseReceive(): cannot access prop: ")
    end
    toast = toast .. "(" .. tostring(ret.data.result) .. ")"
    print("onResponseReceive(): toast = " + toast)
    ShowGameTips(toast)
    return
  end
  if not itemId or not itemNum then
    print("onResponseReceive(): there are no accessible props in the response queue")
    return
  end
  AccountManager:notify_data_update()
  threadpool:wait(2)
  if IsIosPlatform() then
    self:useAccountItem(itemId, itemNum)
  else
    threadpool:work(self.useAccountItem, self, itemId, itemNum)
  end
  ActivationCodeParseSucc(self.m_szQRCode, itemId)
  local eventMgr = GetInst("eventMgr")
  if eventMgr then
    eventMgr:dispatch(EnumGameEvent.CDKEY_SUCCESS, self.m_szQRCode, itemId)
  end
end

function AbsRedeemCodeParser:useAccountItem(itemId, itemNum)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("useAccountItem(): itemId = " + itemId)
  print("useAccountItem(): itemNum = " + itemNum)
  if not itemId or not itemNum then
    print("useAccountItem(): itemId or itemNum nil")
    return
  end
  local RewardDisplay
  if ItemUseSkinDefTools:isMiniBean(itemId) then
    print("useAccountItem(): mini bean")
    RewardDisplay = RewardDisplayFactory:newItemDisplay(self, nil, itemId, itemNum)
    RewardDisplay:show()
    self.m_clsRewardDisplay = RewardDisplay
    return
  end
  if ItemUseSkinDefTools:isAvatarSkinItem(itemId) then
    print("useAccountItem(): chameleon")
    if ItemUseSkinDefTools:checkChameleonUnlocked() then
      RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(self, RewardDisplay, 34)
    end
    RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(self, RewardDisplay)
    RewardDisplay:setSkinItemId(itemId)
    RewardDisplay:show()
    self.m_clsRewardDisplay = RewardDisplay
    return
  end
  if ItemUseSkinDefTools:isAvatarItem(itemId) then
    print("useAccountItem(): avatar item")
    RewardDisplay = RewardDisplayFactory:newItemDisplay(self, nil, itemId, itemNum)
    RewardDisplay:show()
    self.m_clsRewardDisplay = RewardDisplay
    return
  end
  if ItemUseSkinDefTools:isPermanentSkinItem(itemId) then
    print("useAccountItem(): permanent skin item")
    RewardDisplay = RewardDisplayFactory:newSkinDisplay(self, RewardDisplay)
    RewardDisplay:setSkinItemId(itemId)
    RewardDisplay:show()
    self.m_clsRewardDisplay = RewardDisplay
    print("useAccountItem(): show skin")
    return
  end
  RewardDisplay = RewardDisplayFactory:newItemDisplay(self, RewardDisplay, itemId, itemNum)
  RewardDisplay:show()
  self.m_clsRewardDisplay = RewardDisplay
end

function AbsRedeemCodeParser:clearProps()
  self.m_aPropIds = {}
  self.m_aPropNums = {}
end

function AbsRedeemCodeParser:offerProp(itemId, itemNum)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  if not itemId or not itemNum then
    return
  end
  itemId = tonumber(itemId)
  itemNum = tonumber(itemNum)
  self.m_aPropIds[#self.m_aPropIds + 1] = itemId
  self.m_aPropNums[#self.m_aPropNums + 1] = itemNum
  print("offerProp(): self.m_aPropIds = " + self.m_aPropIds)
  print("offerProp(): self.m_aPropNums = " + self.m_aPropNums)
end

function AbsRedeemCodeParser:pollProp()
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  local propIds = self.m_aPropIds
  local propNums = self.m_aPropNums
  if #propIds <= 0 then
    return nil, nil
  end
  local itemId = propIds[1]
  local itemNum = propNums[1]
  for i = 2, #propIds do
    propIds[i - 1] = propIds[i]
    propNums[i - 1] = propNums[i]
  end
  propIds[#propIds] = nil
  propNums[#propNums] = nil
  print("pollProp(): propIds = " + propIds)
  print("pollProp(): propNums = " + propNums)
  return itemId, itemNum
end

function QRCodeScanner:parseECommercialMiniCoin(qrCode)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("parseECommercialMiniCoin(): qrCode = " + qrCode)
  self.m_szQRCode = qrCode
  local cdkey = qrCode
  if cdkey:sub(1, 3) ~= "CN-" then
    return PARSE_TO_NEXT
  end
  self.ECommercialMiniCoinParser.m_szCDKey = cdkey
  local env = GetIWorldConfig():getGameData("game_env")
  local http_request_url = ClientUrl:GetUrlString("HttpsECommercialMiniCoin", "cdk_id=")
  http_request_url = http_request_url .. cdkey
  http_request_url = http_request_url .. "&version=" .. (GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil")
  http_request_url = http_request_url .. "&denv=" .. env
  http_request_url = http_request_url .. "&apiid=" .. GetClientInfo():GetAppId()
  http_request_url = url_addParams(http_request_url)
  print("parseECommercialMiniCoin(): http_request_url = " + http_request_url)
  
  local function callback(json)
    self.ECommercialMiniCoinParser:onResponse(json)
  end
  
  ns_http.func.rpc_string(http_request_url, callback)
  return DIGESTED
end

function AbsECommercialMiniCoinParser:onResponse(json)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("AbsECommercialMiniCoinParser")
  local ret = JSON:decode(json)
  if not self:checkUnexpectedError(json) or not self:checkResponse(ret) then
    local msg = ret and ret.data and ret.data.msg or "failure"
    local errorTipsId = self.MAP_MSG_TO_TIPS_ID[msg]
    errorTipsId = errorTipsId or 4089
    print("onResponse(): errorTipsId = ", errorTipsId)
    local toast = GetS(errorTipsId) .. "(" .. tostring(msg) .. ")"
    ShowGameTips(toast)
    return
  end
  local RewardDisplay = self.m_clsRewardDisplay
  RewardDisplay = DecoratorUtils:recycleAll(RewardDisplay)
  self.m_clsRewardDisplay = nil
  local itemId
  local objects = ret.data.data
  print("onResponse(): #objects = ", #objects)
  local hasSkinItem = false
  for i = 1, #objects do
    itemId = tonumber(objects[i].prop_id)
    if ItemUseSkinDefTools:isPermanentSkinItem(itemId) then
      hasSkinItem = true
      break
    end
  end
  print("onResponse(): hasSkinItem = ", hasSkinItem)
  if hasSkinItem then
    threadpool:work(AccountManager.notify_data_update, AccountManager)
    threadpool:wait(2)
  end
  local showList = {}
  local itemNum
  local hasWrappedChameleonUnlockDisplay = false
  for i = 1, #objects do
    itemId = tonumber(objects[i].prop_id)
    itemNum = tonumber(objects[i].p_number)
    print("onResponse(): itemId = ", itemId)
    print("onResponse(): itemNum = ", itemNum)
    if ItemUseSkinDefTools:isChameleonSkinItem(itemId) then
      if hasWrappedChameleonUnlockDisplay == false and ItemUseSkinDefTools:checkChameleonUnlocked() then
        hasWrappedChameleonUnlockDisplay = true
        RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(self, RewardDisplay, 34)
        print("onResponse(): chameleon unlocked")
      end
      RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(self, RewardDisplay)
      RewardDisplay:setSkinItemId(itemId)
    elseif ItemUseSkinDefTools:isPermanentSkinItem(itemId) then
      RewardDisplay = RewardDisplayFactory:newSkinDisplay(self, RewardDisplay)
      RewardDisplay:setSkinItemId(itemId)
      print("onResponse(): add skin")
    elseif itemId then
      showList[#showList + 1] = {
        id = itemId,
        num = itemNum or 1
      }
    end
  end
  print("onResponse(): showList = ", showList)
  RewardDisplay = RewardDisplayFactory:newMiniCoinDisplay(self, RewardDisplay, showList)
  self.m_clsRewardDisplay = RewardDisplay
  AccountManager:data_update()
  RewardDisplay:show()
end

function AbsECommercialMiniCoinParser:checkResponse(ret)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  if ret.data.msg ~= "success" then
    print("checkResponse(): unsuccessful : ret.data.msg = " + ret.data.msg)
    return false
  end
  if ret.data.result ~= 0 then
    print("checkResponse(): unsuccessful : ret.data.result = " + ret.data.result)
    return false
  end
  if not ret.data.data then
    print("checkResponse(): ret.data.data nil")
    return false
  end
  if type(ret.data.data) ~= "table" then
    print("checkResponse(): ret.data.data not a table : type(ret.data.data) = " + type(ret.data.data))
    return false
  end
  if not next(ret.data.data) then
    print("checkResponse(): ret.data.data empty")
    return false
  end
  return true
end

function AbsECommercialMiniCoinParser:checkUnexpectedError(json)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("checkUnexpectedError(): ")
  if not json then
    print("checkUnexpectedError(): json nil")
    return false
  end
  if type(json) ~= "string" then
    print("checkUnexpectedError(): json not a string : type(json) = " + type(json))
    return false
  end
  print("checkUnexpectedError(): json = " + json)
  if #json <= 0 then
    print("checkUnexpectedError(): json empty")
    return false
  end
  local ret = JSON:decode(json)
  print("checkUnexpectedError(): ret = " + ret)
  if not ret then
    print("checkUnexpectedError(): JSON decode failed")
    return false
  end
  if not ret.data then
    print("checkUnexpectedError(): ret.data nil")
    return false
  end
  if not ret.data.result then
    print("checkUnexpectedError(): ret.data.result nil")
    return false
  end
  if not ret.data.msg then
    print("checkUnexpectedError(): ret.data.msg nil")
    return false
  end
  if type(ret.data.result) ~= "number" then
    print("checkUnexpectedError(): ret.data.result not a number : type(ret.data.result) = " + type(ret.data.result))
    return false
  end
  if type(ret.data.msg) ~= "string" then
    print("checkUnexpectedError(): ret.msg not a string : type(ret.data.msg) = " + type(ret.data.msg))
    return false
  end
  return true
end

function QRCodeScanner:parseECommercialYinXiangCard(qrCode)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("parseECommercialYinXiangCard(): qrCode = " + qrCode)
  self.m_szQRCode = qrCode
  local cdkey = qrCode
  if cdkey:sub(1, 3) ~= "YX-" then
    return PARSE_TO_NEXT
  end
  
  local function callback(ret)
    self.ECommercialYinXiangCardParser:onResponse(ret)
  end
  
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "welfare_active_yxccard",
    card_id = cdkey
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, callback, nil, nil, false, true)
  return DIGESTED
end

function AbsECommercialYinXiangCardParser:onResponse(ret)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("AbsECommercialYinXiangCardParser")
  if not ret or ret.ret ~= 0 then
    local errorTipsId = ret and ret.ret or 4089
    ShowGameTips(GetS(errorTipsId))
    return
  end
  if not ret.data or next(ret.data) == nil then
    return
  end
  
  local function callback()
    local SiftFrame = getglobal("SiftFrame")
    if IsUIFrameShown("ActivityMainFrame") then
      ActivityMainCtrl:AntiActive()
    end
    if GetInst("MiniUIManager"):IsShown("main_yinxiangCard") then
      GetInst("MiniUIManager"):GetCtrl("main_yinxiangCard"):Refresh()
    end
  end
  
  GetInst("YinxiangCardManager"):RequestYXCardInfo(callback)
  local card_type = ret.data.card_type
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/shop_yinxiangCard"
  })
  GetInst("MiniUIManager"):OpenUI("mian_cardActivate", "miniui/miniworld/shop_yinxiangCard", "mian_cardActivateAutoGen", {activeType = card_type})
end

function QRCodeScanner:FriendFrameSearchFriendFrameScanBtn_OnClick()
  FriendMgr:ReportFriendStandData("FRIEND_ADDFRIENDS_CONTENT", "Scan", "click")
  if not SdkManager:ShowCameraQRScanner() then
    ShowGameTips(GetS(4751), 3)
  end
end

QRCodeScanner:init()

function OnCameraQRScaned(result, scanned_text)
  QRCodeScanner:parseQRCode(scanned_text)
end

function GenerateMyQRCode()
  if friendservice and not friendservice.myqrcode_generated then
    friendservice.myqrcode_generated = true
    local text = "miniw_player_" .. AccountManager:getUin()
    Log("GenerateMyQRCode: '" .. text .. "'")
    local r, g, b, a = SkinConfigCtrl.getQRCodeColorRGBA()
    if QRCode:EncodeStringToPngFile(text, friendservice.myqrcode_path, 8, LuaColorRGBA(r, g, b, a), LuaColorRGBA(0, 0, 0, 0)) then
      getglobal("FriendQRCodeFrameQRCode"):SetTexture(friendservice.myqrcode_path, true)
    end
  end
end

function FriendFrameAddFriendFrameShareBtn_OnClick()
  local str
  str = GetChannelConfig():getVersionParamStrNoCheck("shareF_icon", GetS(3600))
  SnapshotForShare:setParam(SHARE_SHAREURLICON, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("shareF_wechatTitle", GetS(4768))
  SnapshotForShare:setParam(SHARE_WECHATURLTITLE, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("shareF_wechatText", GetS(4768))
  SnapshotForShare:setParam(SHARE_WECHATURLTEXT, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("shareF_qqTitle", GetS(4767))
  SnapshotForShare:setParam(SHARE_QQURLTITLE, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("shareF_qqText", GetS(4768))
  SnapshotForShare:setParam(SHARE_QQURLTEXT, str)
  str = GetChannelConfig():getVersionParamStrNoCheck("shareF_sinaTitle", GetS(4768))
  SnapshotForShare:setParam(SHARE_SINAURLTITLE, str)
  MiniwShare("", ClientUrl:GetUrlString("HttpShare", ""))
end

local CDKeyEditor = QRCodeScanner:derive()
_G.CDKeyEditor = CDKeyEditor

function CDKeyEditor:registerResponsibilityChainFunctions()
  local EntranceParser = self:createParser()
  local ECommercialMiniCoinParser = self:createParser(AbsECommercialMiniCoinParser)
  local ECommercialYinXiangCardParser = self:createParser(AbsECommercialYinXiangCardParser)
  local RedeemCodeParser = self:createParser(AbsRedeemCodeParser)
  local SkinParser = self:createParser()
  local UnknownParser = self:createParser()
  self.EntranceParser = EntranceParser
  self.ECommercialMiniCoinParser = ECommercialMiniCoinParser
  self.RedeemCodeParser = RedeemCodeParser
  self.SkinParser = SkinParser
  self.UnknownParser = UnknownParser
  self.m_clsCurrentParser = EntranceParser
  self.ECommercialYinXiangCardParser = ECommercialYinXiangCardParser
  self:linkParser(EntranceParser, ECommercialMiniCoinParser)
  self:linkParser(ECommercialMiniCoinParser, ECommercialYinXiangCardParser)
  self:linkParser(ECommercialYinXiangCardParser, RedeemCodeParser)
  self:linkParser(RedeemCodeParser, SkinParser)
  self:linkParser(SkinParser, UnknownParser)
  self:registerChainFunction(self.parseQRCodeEntrance, EntranceParser)
  self:registerChainFunction(self.parseECommercialMiniCoin, ECommercialMiniCoinParser)
  self:registerChainFunction(self.parseRedeemCode, RedeemCodeParser)
  self:registerChainFunction(self.parseSkinCode, SkinParser)
  self:registerChainFunction(self.parseUnknownCode, UnknownParser)
  self:registerChainFunction(self.parseECommercialYinXiangCard, ECommercialYinXiangCardParser)
end

CDKeyEditor:init()

function GetAbsRedeemCodeParser()
  return AbsRedeemCodeParser
end
