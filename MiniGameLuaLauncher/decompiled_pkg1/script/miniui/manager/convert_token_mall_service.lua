local convertTokenMallService = Class("convertTokenMallService")
local act_id = 13

local function getCallerWhitMyFunc(actId, func)
  return function(...)
    func(convertTokenMallService, (...), actId)
  end
end

function convertTokenMallService:Init()
  self.convertKey = IModuleConf:getString("", "MarketActivity.TokenMallConvertKey")
  self.convertUrl = UrlPath:GetAddress(UrlPathConf.TokenMallConvert)
  self.eventMgr = GetInst("eventMgr")
  RegistMsgCode(SystemEnum.ConvertTokenService, nil, convertErrorCode)
end

function convertTokenMallService:CreateConvertSendMsg(actId)
  act_id = actId
  local scene_info = {
    scene_id = "",
    card_id = "",
    comp_id = "",
    event_code = "",
    cid_type = "",
    cid = ""
  }
  self.convertMsg = {
    common_param = g_generateCommonParamForServer(scene_info, "", ""),
    actions = {}
  }
end

function convertTokenMallService:SetConvertReq(preId, num)
  local convert_reward = {}
  convert_reward.shop_id = tonumber(act_id)
  convert_reward.pre_id = tonumber(preId)
  convert_reward.pre_cnt = num
  self.convertMsg.actions.mall_convert_reward = convert_reward
end

function convertTokenMallService:SetConvertShoppingReq(_buyCfg, _buyNum)
  local _mallId, _goodIdx, _goodId, _goodsPrice, _moneyType, _moneyId, _goodKey
  _mallId = _buyCfg.mallId
  _goodIdx = _buyCfg.goodCfg.orderNum
  _goodId = _buyCfg.goodCfg.name
  _goodsPrice = _buyCfg.goodCfg.unitPrice
  _moneyType = _buyCfg.coinType
  _moneyId = _buyCfg.coinId
  _goodKey = _buyCfg.goodCfg.index
  local convert_shopping = {}
  convert_shopping.mall_id = _mallId
  convert_shopping.goods_idx = _goodIdx
  convert_shopping.goods_id = _goodKey
  convert_shopping.goods_price = _goodsPrice
  convert_shopping.money_type = _moneyType
  convert_shopping.money_id = _moneyId
  convert_shopping.buy_num = _buyNum
  self.convertMsg.actions.mall_buy_goods = convert_shopping
end

function convertTokenMallService:SetGiftReq(give_uin, mail_title, mail_body)
  local convert_reward = self.convertMsg.actions.mall_convert_reward
  convert_reward.give_uin = tonumber(give_uin)
  convert_reward.mail_title = mail_title
  convert_reward.mail_body = mail_body
end

function convertTokenMallService:SetConvertItemRecord(pre_ids)
  local reqMsg = {}
  reqMsg.pre_ids = pre_ids
  reqMsg.shop_id = {
    tonumber(act_id)
  }
  self.convertMsg.actions.mall_items_record_get = reqMsg
end

function convertTokenMallService:SetRecordReq(pageSize, page)
  local reqMsg = {}
  reqMsg.page_size = tonumber(pageSize)
  reqMsg.page = tonumber(page)
  self.convertMsg.actions.mall_convert_info_get = reqMsg
end

function convertTokenMallService:SetGiveInfoReq(give_type, give_uin)
  local reqMsg = {}
  reqMsg.give_type = tonumber(give_type)
  reqMsg.give_uin = tonumber(give_uin)
  self.convertMsg.actions.mall_give_info_get = reqMsg
end

function convertTokenMallService:SetConvertCountRecord()
  local mall_convert_cnt_get = {}
  mall_convert_cnt_get.shop_id = tonumber(act_id)
  mall_convert_cnt_get.pre_ids = nil
  self.convertMsg.actions.mall_convert_cnt_get = mall_convert_cnt_get
end

function convertTokenMallService:SendTreasureMsg()
  if not self.convertMsg or not next(self.convertMsg.actions) then
    print("ERROR: \232\175\183\229\133\136\232\174\190\231\189\174\232\166\129\229\143\145\233\128\129\231\154\132\230\182\136\230\129\175")
    return
  end
  local loopTag = "file:RoomService - func:ReqRoomCloudServerAuthority"
  ShowLoadLoopFrame2(true, loopTag, 3)
  MiniLog("Send convert msg ", table2json(self.convertMsg))
  ns_http.func.rpc_sort_md5_do_post(self.convertUrl, getCallerWhitMyFunc(act_id, self.OnGetTreasureExchangeMsg), self.convertKey, table2json(self.convertMsg), true)
  self.convertMsg = nil
end

function convertTokenMallService:SendShoppingMsg(callback)
  if not self.convertMsg or not next(self.convertMsg.actions) then
    print("ERROR: \232\175\183\229\133\136\232\174\190\231\189\174\232\166\129\229\143\145\233\128\129\231\154\132\230\182\136\230\129\175")
    return
  end
  local loopTag = "file:RoomService - func:SendShoppingMsg"
  ShowLoadLoopFrame2(true, loopTag, 3)
  MiniLog("Send convert shopping msg ", table2json(self.convertMsg))
  
  local function func(_self, _msgJson, _actId)
    local ret, dataInfo = _self.OnShoppingCallback(_self, _msgJson, _actId)
    if callback then
      callback(ret, dataInfo)
      callback = nil
    end
  end
  
  ns_http.func.rpc_sort_md5_do_post(self.convertUrl, getCallerWhitMyFunc(act_id, func), self.convertKey, table2json(self.convertMsg), true)
  self.convertMsg = nil
end

function convertTokenMallService:OnShoppingCallback(_msgJson, _actId)
  local function _DebugLog(txt, ...)
    print("[convertTokenMallMgr-OnShoppingCallback]", txt, _actId, ...)
  end
  
  _DebugLog("_msgJson=", _msgJson)
  local _msgTable = JSON:decode(_msgJson)
  if not _msgTable then
    ShowGameTips(GetS(9286), 3)
    _DebugLog("invalid format")
    return false
  end
  if _msgTable.code ~= 0 then
    ShowGameTips(GetS(9286), 3)
    _DebugLog("invalid code=", code)
    return false
  end
  if _msgTable and _msgTable.data.mall_buy_goods and _msgTable.data.mall_buy_goods then
    local _code = _msgTable.data.mall_buy_goods.code
    local msg = _msgTable.data.mall_buy_goods.msg
    if _code == 0 then
      if act_id == _actId then
        ShowGameTips(GetS(44002), 3)
        _DebugLog("operation success update-ready")
        threadpool:work(function()
          if AccountManager.data_update then
            AccountManager:data_update()
          end
          _DebugLog("operation success update-finish")
          if _msgTable.data.mall_buy_goods.data and _msgTable.data.mall_buy_goods.data.items then
            local items = string.split(_msgTable.data.mall_buy_goods.data.items, ",")
            print("zzzz++++: OgcSkinDefaultUse items ", items)
            if items[2] then
              local itemData = ItemDefCsv:get(tonumber(items[2]))
              if itemData.ShowId and itemData.ShowId > 0 and itemData.ShowType == 1 then
                print("zzzz++++: OgcSkinDefaultUse skinId ", itemData.ShowId)
                NotifyInMapMgr:PostEvent("notify_ogc_buy_skin_action", itemData.ShowId)
              end
            end
          end
        end)
        return true, _msgTable.data.mall_buy_goods.data
      end
    else
      if convertErrorCode[_code] then
        ShowGameTips(GetS(convertErrorCode[_code].msgId), 3)
      else
        ShowGameTips(GetS(9286), 3)
      end
      _DebugLog("operation failed code=", _code)
      return false
    end
  else
    ShowGameTips(GetS(9286), 3)
    _DebugLog("operation failed")
  end
  return false
end

function convertTokenMallService:OnGetTreasureExchangeMsg(msgJson, actId)
  MiniLog("OnGetTreasureExchangeMsg", msgJson)
  act_id = actId
  local loopTag = "file:RoomService - func:ReqRoomCloudServerAuthority"
  HideLoadLoopFrameByTag(loopTag)
  local msgTable = json2table(msgJson)
  if msgTable.code == ErrorCode.OK then
    if msgTable.data.mall_convert_cnt_get then
      self:OnGetConvertCount(msgTable.data.universal_cnt_get)
    end
    if msgTable.data.mall_convert_info_get then
      self:OnGetConvertRecord(msgTable.data.convert_info_get)
    end
    if msgTable.data.mall_convert_reward then
      self:OnGetConvertReward(msgTable.data.mall_convert_reward)
    end
    if msgTable.data.mall_items_record_get then
      self:OnGetConvertItemRecord(msgTable.data.convert_items_record_get)
    end
    if msgTable.data.mall_give_info_get then
      self:OnGetGivenInfo(msgTable.data.mall_give_info_get)
    end
  end
end

function convertTokenMallService:OnGetConvertReward(msg)
  self:checkErrorCode(msg)
  self:dispatchEvent(EnumGameEvent.ConvertTokenMall_OnGetConvert, msg)
end

function convertTokenMallService:OnGetConvertItemRecord(msg)
  if self:checkErrorCode(msg) then
    self:dispatchEvent(EnumGameEvent.ConvertService_GetItemCountRecord, msg)
  end
end

function convertTokenMallService:OnGetGivenInfo(msg)
  if self:checkErrorCode(msg) then
    self:dispatchEvent(EnumGameEvent.ConvertService_GetGivenInfo, msg)
  end
end

function convertTokenMallService:OnGetConvertRecord(msg)
  print("get record ", msg)
  if self:checkErrorCode(msg) then
    self:dispatchEvent(EnumGameEvent.TreasureActivity_GetRecord, msg)
  end
end

function convertTokenMallService:OnGetConvertCount(msg)
  print("get convert count ", msg)
  if self:checkErrorCode(msg) then
    self:dispatchEvent(EnumGameEvent.TreasureActivity_GetExchangeCount, msg)
  end
end

function convertTokenMallService:dispatchEvent(eventName, msg)
  local msgActId = act_id
  local eventMgr = GetInst("eventMgr")
  if msg.data then
    local dispatchEventName = eventName .. "_" .. msgActId
    eventMgr:dispatch(dispatchEventName, msg)
  end
end

function convertTokenMallService:checkErrorCode(msg)
  if not msg or msg.code == ErrorCode.OK then
    return true
  else
    local errorTip = msg.code
    ShowMsgCodeTips(SystemEnum.ConvertTokenService, errorTip)
    return false
  end
end

function convertTokenMallService:SetRegisterInfo(exchangeType, caller)
  self.exchangeType = exchangeType
  self.caller = caller
end

function convertTokenMallService:RegisterEvent(eventName, caller)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. self.exchangeType, caller, self.caller)
end

function convertTokenMallService:UnRegisterEvent(eventName)
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(eventName .. "_" .. self.exchangeType, nil, self.caller)
end

if not _G.convertTokenMallService then
  _G.convertTokenMallService = convertTokenMallService.new()
end

function convertTokenMallService:OgcSkinDefaultUse(skinId)
  local skinDef = RoleSkinCsv:get(skinId)
  print("zzzz++++: OgcSkinDefaultUse skinid ", skinId)
  if skinId and skinDef then
    local curUseSkinId = AccountManager:getRoleSkinModel()
    local isUsed = curUseSkinId == skinId and true or flase
    
    local function resetHeadIcon()
      local headPath = getkv("head_pic_cache")
      if headPath and 0 < #headPath and gFunc_isStdioFileExist(headPath) then
        SetMiniLobbyRoleInfoIcon(headPath)
        HeadCtrl:UseNewHead(1, headPath)
      else
        local index = GetHeadIconIndex()
        SetMiniLobbyRoleInfoIcon("ui/roleicons/" .. index .. ".png")
        ns_playercenter.headIndexFile = "ui/roleicons/" .. index .. ".png"
        t_exhibition.playerinfo.headIndexFile = "ui/roleicons/" .. index .. ".png"
        HeadCtrl:UseNewHead(1, "ui/roleicons/" .. index .. ".png")
      end
    end
    
    local function use(skinDef, skinId)
      if ClientCurGame and ClientCurGame:isInGame() then
        local model = AccountManager:getRoleModel()
        local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinId)
        local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
        if player then
          uploadSkinInfo()
          CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
        end
        UpdataActionShow()
      end
      if skinId == 0 then
        ShowGameTips(GetS(614))
      else
        ShowGameTipsWithoutFilter(GetS(9284, skinDef.Name))
      end
      GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
      if GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinDef.ID) then
        if skinId == 0 then
          GetInst("ShopService"):UseChangeSkinHeadFrame(1)
        elseif skinDef.HeadFrames then
          GetInst("ShopService"):UseChangeSkinHeadFrame(skinDef.HeadFrames)
        end
      else
        resetHeadIcon()
      end
    end
    
    if isUsed then
      if AccountManager:useRoleSkinModel(0) then
        use(skinDef, 0)
      end
    elseif AccountManager:useRoleSkinModel(skinDef.ID) then
      print("zzzz++++: OgcSkinDefaultUse use skin success ", skinDef.ID)
      use(skinDef, skinDef.ID)
    else
      print("zzzz++++: OgcSkinDefaultUse use skin failed ", skinDef.ID)
      ShowGameTips(GetS(3865))
    end
  end
end
