local TopicMapsModel = Class("TopicMapsModel", ClassList.UIBaseModel)

function TopicMapsModel:Create(param)
  return ClassList.TopicMapsModel.new(param)
end

function TopicMapsModel:Init(param)
  self.super:Init(param)
  self.topic = {}
  self.handMapIds = {}
  self.exInfo = {}
  self:ClearCache()
end

function TopicMapsModel:Refresh()
  local param = self:GetIncomingParam()
  self.topic = param.topic
  self.handMapIds = param.handMapIds or {}
  self.exInfo = param.exInfo
  self.handMapIdsHas = {}
  for index, value in ipairs(self.handMapIds) do
    self.handMapIdsHas[tostring(value)] = true
  end
  self:ClearCache()
end

function TopicMapsModel:ClearCache()
  self.page = 0
  self.maps = {}
  self.mapIds = {}
end

function TopicMapsModel:GetOrder()
  if self.mapDataType == 0 then
    return 1, true
  else
    return 2, false
  end
end

function TopicMapsModel:SynReqMapsInfo(clean)
  if self:GetTopicId() then
    if clean then
      self:ClearCache()
    end
    self:_SyncReqMap()
  end
end

function TopicMapsModel:_SyncReqMap()
  local order, handInsert = self:GetOrder()
  local page = self.page
  local url = mapservice.getserver() .. "/miniw/talk_topic?&act=getMapListById&order=" .. order .. "&ttid=" .. self:GetTopicId() .. "&page=" .. page + 1
  url = UrlAddAuth(url)
  local reqRet = GetInst("GameHallDataManager"):SyncRpc(url, nil, true, false) or {}
  if order ~= self:GetOrder() or page ~= self.page then
    return
  end
  local owids = {}
  if handInsert then
    for index, value in ipairs(self.handMapIds) do
      if not self.mapIds[value] then
        table.insert(owids, value)
      end
    end
  end
  for index, value in ipairs(reqRet) do
    if not self.mapIds[value.wid] then
      table.insert(owids, value.wid)
    end
  end
  if 0 < #owids then
    CheckSupportAllCloud_SyncReqWeakCheck(owids, 4, true)
  end
  if 0 < #owids then
    GetInst("NSearchPlatformService"):SyncReqMapInfo(owids, nil, true, true)
  end
  if order ~= self:GetOrder() or page ~= self.page then
    return
  end
  for index, owid in ipairs(owids) do
    owid = tonumber(owid)
    if owid and mapservice.mapInfoCache[owid] and not self.mapIds[owid] then
      self.mapIds[owid] = 1
      table.insert(self.maps, mapservice.mapInfoCache[owid])
    end
  end
  self.page = self.page + 1
end

function TopicMapsModel:RespGetTopicMapList()
end

function TopicMapsModel:GetMaps()
  return self.maps
end

function TopicMapsModel:GetTopicInfo()
  return self.topic, self.exInfo
end

function TopicMapsModel:GetTopicId()
  return self.topic.id
end

function TopicMapsModel:SetMapDataType(value)
  local old = self.mapDataType
  self.mapDataType = value
  return self.mapDataType, self.mapDataType ~= old
end

function TopicMapsModel:IsHandCfgMap(owid)
  if owid then
    return self.handMapIdsHas[tostring(owid)] or false
  else
    return false
  end
end

function TopicMapsModel:GetTraceID()
  local param = self:GetIncomingParam() or {}
  if type(param.appendTraceID) == "string" and param.appendTraceID ~= "" then
    return param.appendTraceID .. "#" .. "lobby_TOPIC_DETAIL"
  else
    return "lobby_TOPIC_DETAIL"
  end
end
