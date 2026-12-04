convertService_convertType = {
  TargetConvert = 1,
  LotteryConvert = 2,
  Consume = 3
}
local convertService = Class("convertService")
local act_id = 13
local link_id = 5

local function getCallerWhitMyFunc(actId, func)
  local convertService = convertService
  return function(...)
    func(convertService, (...), actId)
  end
end

function convertService:Init()
  self.convertKey = IModuleConf:getString("", "MarketActivity.ConvertKey")
  self.convertUrl = UrlPath:GetAddress(UrlPathConf.TreasureConvertReward)
  self.eventMgr = GetInst("eventMgr")
  RegistMsgCode(SystemEnum.ConvertService, nil, convertErrorCode)
end

function convertService:CreateConvertSendMsg(actId, linkId)
  act_id = actId
  if linkId then
    link_id = linkId
  else
    link_id = act_id
  end
  local scene_info = {
    scene_id = "",
    card_id = "",
    comp_id = "",
    event_code = "",
    cid_type = "",
    cid = ""
  }
  self.TreasureConvertMsg = {
    common_param = g_generateCommonParamForServer(scene_info, "", ""),
    actions = {}
  }
end

function convertService:SetConvertReq(preId, num, reason, type)
  local convert_reward = {}
  local exchangeType = link_id
  if act_id == NoticeExchangeType.worldCub then
    local cfg = CanViewActivity:GetCfgById(1082)
    local actId = CanViewActivity:GetCfgJumpUrl(cfg)
    exchangeType = actId
  end
  convert_reward.link_id = tonumber(exchangeType)
  convert_reward.pre_id = preId
  convert_reward.pre_cnt = num
  convert_reward.reason = reason
  convert_reward.type = type
  self.TreasureConvertMsg.actions.convert_reward = convert_reward
end

function convertService:SetConvertItemRecord(preIds)
  local reqMsg = {}
  reqMsg.pre_ids = preIds
  reqMsg.act_ids = {link_id}
  self.TreasureConvertMsg.actions.convert_items_record_get = reqMsg
end

function convertService:SetRecordReq()
  local convert_info_get = {}
  convert_info_get.act_ids = {link_id}
  self.TreasureConvertMsg.actions.convert_info_get = convert_info_get
end

function convertService:SetConvertRecord()
  local universal_cnt_get = {}
  universal_cnt_get.act_id = link_id
  universal_cnt_get.pre_ids = nil
  self.TreasureConvertMsg.actions.universal_cnt_get = universal_cnt_get
end

function convertService:SendTreasureMsg()
  if not self.TreasureConvertMsg or not next(self.TreasureConvertMsg.actions) then
    print("ERROR: \232\175\183\229\133\136\232\174\190\231\189\174\232\166\129\229\143\145\233\128\129\231\154\132\230\182\136\230\129\175")
    return
  end
  local loopTag = "file:RoomService - func:ReqRoomCloudServerAuthority"
  ShowLoadLoopFrame2(true, loopTag, 3)
  MiniLog("Send convert msg ", table2json(self.TreasureConvertMsg))
  ns_http.func.rpc_sort_md5_do_post(self.convertUrl, getCallerWhitMyFunc(act_id, self.OnGetTreasureExchangeMsg), self.convertKey, table2json(self.TreasureConvertMsg), true)
  self.TreasureConvertMsg = nil
end

function convertService:OnGetTreasureExchangeMsg(msgJson, actId)
  act_id = actId
  local loopTag = "file:RoomService - func:ReqRoomCloudServerAuthority"
  HideLoadLoopFrameByTag(loopTag)
  local msgTable = json2table(msgJson)
  if msgTable.code == ErrorCode.OK then
    if msgTable.data.universal_cnt_get then
      self:OnGetConvertCount(msgTable.data.universal_cnt_get)
    end
    if msgTable.data.convert_info_get then
      self:OnGetConvertRecord(msgTable.data.convert_info_get)
    end
    if msgTable.data.convert_reward then
      self:OnGetConvertReward(msgTable.data.convert_reward)
    end
    if msgTable.data.convert_items_record_get then
      self:OnGetConvertItemRecord(msgTable.data.convert_items_record_get)
    end
  end
end

function convertService:OnGetConvertReward(msg)
  print("convertService OnGetConvertReward", msg)
  self:checkErrorCode(msg)
  self:dispatchEvent(EnumGameEvent.TreasureActivity_GetOptExchange, msg)
end

function convertService:OnGetConvertItemRecord(msg)
  if self:checkErrorCode(msg) then
    self:dispatchEvent(EnumGameEvent.ConvertService_GetItemCountRecord, msg)
  end
end

function convertService:OnGetConvertRecord(msg)
  print("get record ", msg)
  if self:checkErrorCode(msg) then
    self:dispatchEvent(EnumGameEvent.TreasureActivity_GetRecord, msg)
  end
end

function convertService:OnGetConvertCount(msg)
  print("get convert count ", msg)
  if self:checkErrorCode(msg) then
    self:dispatchEvent(EnumGameEvent.TreasureActivity_GetExchangeCount, msg)
  end
end

function convertService:dispatchEvent(eventName, msg)
  local msgActId = act_id
  local eventMgr = GetInst("eventMgr")
  if msg.data then
    local dispatchEventName = eventName .. "_" .. msgActId
    eventMgr:dispatch(dispatchEventName, msg)
  else
    local dispatchEventName = EnumGameEvent.TaskService_Fail .. "_" .. eventName .. "_" .. msgActId
    eventMgr:dispatch(dispatchEventName, msg)
  end
end

function convertService:checkErrorCode(msg)
  if msg.code == ErrorCode.OK then
    return true
  else
    local errorTip = msg.code
    ShowMsgCodeTips(SystemEnum.ConvertService, errorTip)
    return false
  end
end

function convertService:SetRegisterInfo(exchangeType, caller)
  self.exchangeType = exchangeType
  self.caller = caller
end

function convertService:RegisterEvent(eventName, caller)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. self.exchangeType, caller, self.caller)
end

function convertService:UnRegisterEvent(eventName)
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(eventName .. "_" .. self.exchangeType, nil, self.caller)
end

if not _G.convertService then
  _G.convertService = convertService.new()
end
