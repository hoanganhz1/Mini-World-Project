local NoticeModeByExchange = Class("NoticeModeByExchange", ClassList.NoticeMode)
local noticeResponseCodeTab = {OK = 200}
local lastReqTime, lastGetTime, lastReqUin

function NoticeModeByExchange:InitUrl()
  self.noticeType = IModuleConf:getString(NoticeType.LuaConfigNotice, "Notice.noticeType")
  self.reqAddress = UrlPath:GetAddress(UrlPathConf.CanViewNoticeTreasureExchange)
end

NoticeModeByExchange.ItemType = {
  skinPart = 1,
  avatarType = 3,
  rider = 2,
  skinPart1 = 4,
  riderType1 = 5,
  weaponType = 6,
  weaponType1 = 7
}
NoticeExchangeType = {baoKu = 1, worldCub = 5}
ExchangeTypeToTaskType = {
  [NoticeExchangeType.baoKu] = TaskType.baoku,
  [NoticeExchangeType.worldCub] = TaskType.worldCub
}
TaskGiftIds = {
  [TaskType.baoku] = {},
  [TaskType.worldCub] = {}
}
NoticeExchangeParam = {
  [NoticeExchangeType.baoKu] = {
    type = NoticeExchangeType.baoKu,
    gift_ids = {}
  },
  [NoticeExchangeType.worldCub] = {
    type = NoticeExchangeType.worldCub,
    gift_ids = {}
  }
}

function NoticeModeByExchange:GetInst()
  return _G.NoticeModeByExchange
end

function NoticeModeByExchange:ReqNoticeInfo(sceneID)
  if sceneID == TechRecordSceneIDs.Login then
    return
  end
  if lastReqUin and lastReqUin == AccountManager:getUin() then
    if lastReqTime and os.time() < lastReqTime + 3 then
      return
    end
    if lastGetTime and os.time() < lastGetTime + 600 then
      return
    end
  end
  lastReqTime = os.time()
  local exchangeConfig = ConfigLoaderMgr:GetConfig(DynamicConfigName.exchange_list)
  if exchangeConfig then
    local ret = {
      code = noticeResponseCodeTab.OK,
      success = true,
      data = {}
    }
    local retList = {}
    ret.data.list = retList
    MiniLog("check exchange start")
    for i, v in ipairs(exchangeConfig) do
      if CanViewNoticeService:checkCanAdd(v) then
        table.insert(retList, v)
      end
    end
    MiniLog("notice mode exchange list is", table2json(retList))
    self:onReqNoticeCallback(ret)
  else
  end
end

function NoticeModeByExchange:InitData()
  self.data = {}
end

function NoticeModeByExchange:onReqNoticeCallback(ret)
  if ret and ret.code == noticeResponseCodeTab.OK and ret.success then
    if ret.data == nil or ret.data.list == nil then
      return
    end
    self.data = ret.data.list
  end
  lastReqUin = AccountManager:getUin()
  lastGetTime = os.time()
  self:SaveCommonParam()
  local treasureMgr = activityTreasureMgr
  local worldCubMgr = CompetitionLotteryMgr
  if treasureMgr and self.data and self.data[1] then
    treasureMgr:setNoticeModeExchangeInfo(self.data)
  end
  if worldCubMgr then
    worldCubMgr:setNoticeModeExchangeInfo(self.data)
  end
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.TreasureActivity_GetNoticeModeExchange, self.data)
end

function NoticeModeByExchange:GetGroupExchange(groupId)
  local retTable = {}
  for i, v in ipairs(self.data) do
    if tonumber(v.id) == tonumber(groupId) then
      table.insert(retTable, v)
    end
  end
  return retTable
end

function NoticeModeByExchange:SaveCommonParam()
  for _, v in ipairs(self.data) do
    local basicCondition = v.basicCondition
    local redeemType = basicCondition.redeemType
    local TaskType = ExchangeTypeToTaskType[redeemType]
    if TaskType ~= nil then
      local gift_ids = {}
      for _, consumeInfo in ipairs(v.consumes) do
        table.insert(gift_ids, tonumber(consumeInfo.id))
      end
      TaskGiftIds[TaskType] = gift_ids
    end
  end
end

if not _G.NoticeModeByExchange then
  _G.NoticeModeByExchange = ClassList.NoticeModeByExchange.instance()
  _G.NoticeModeByExchange:InitParam()
end
