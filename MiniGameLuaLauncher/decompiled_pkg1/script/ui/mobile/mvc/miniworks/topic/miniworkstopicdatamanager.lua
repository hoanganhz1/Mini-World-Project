local MiniWorksTopicDataManager = Class("MiniWorksTopicDataManager")
local instance

function MiniWorksTopicDataManager:GetInst()
  if instance == nil then
    instance = ClassList.MiniWorksTopicDataManager.instance()
  end
  return instance
end

function MiniWorksTopicDataManager:Init()
  self.data = {}
  self.data.topicCache = {}
  self.define = {}
  self.define.keyPrefix = "miniworks_topic_attention"
end

function MiniWorksTopicDataManager:InitData()
  local uin = AccountManager:getUin()
  if uin <= 0 then
    return
  end
  local myUinFileName = "attention_u_" + uin
  self.data.topicCache[myUinFileName] = getkv(self.define.keyPrefix)
end

function MiniWorksTopicDataManager:SaveAttentionTopic(topicObj)
  if type(topicObj) ~= "table" then
    return false
  end
  local uin = AccountManager:getUin()
  if uin <= 0 then
    return false
  end
  local myUinFileName = "attention_u_" + uin
  local cache = self.data.topicCache[myUinFileName]
  if cache == nil then
    cache = {}
    self.data.topicCache[myUinFileName] = cache
  end
  for _, topicIdTemp in ipairs(cache) do
    if topicIdTemp.id == topicObj.id then
      return false
    end
  end
  table.insert(cache, topicObj)
  setkv(self.define.keyPrefix, cache)
  SandboxLua.eventDispatcher:Emit(nil, "GameHall_TopicAttendChange", MNSandbox.SandboxContext())
  return true
end

function MiniWorksTopicDataManager:UpdateAttentionTopic(topicList)
  if type(topicList) ~= "table" or #topicList <= 0 then
    return false
  end
  local uin = AccountManager:getUin()
  if uin <= 0 then
    return false
  end
  local myUinFileName = "attention_u_" + uin
  local cache = self.data.topicCache[myUinFileName]
  local isUpdateLocal = false
  if "table" ~= type(cache) or #cache <= 0 then
    return
  end
  for _, topicTemp in ipairs(cache) do
    for _, topicObj in ipairs(topicList) do
      local isUpdate = topicTemp.thumb_url ~= topicObj.thumb_url or topicTemp.map_count ~= topicObj.map_count or topicTemp.download_count ~= topicObj.download_count or topicTemp.status ~= topicObj.status
      if topicTemp.id == topicObj.id and isUpdate then
        topicTemp.thumb_url = topicObj.thumb_url
        topicTemp.map_count = topicObj.map_count
        topicTemp.download_count = topicObj.download_count
        topicTemp.status = topicObj.status
        isUpdateLocal = true
      end
    end
  end
  if isUpdateLocal then
    setkv(self.define.keyPrefix, cache)
  end
  return true
end

function MiniWorksTopicDataManager:GetAttentionTopic()
  local uin = AccountManager:getUin()
  if uin <= 0 then
    return {}
  end
  local myUinFileName = "attention_u_" + uin
  local cache = self.data.topicCache[myUinFileName]
  if not cache or #cache == 0 then
    return {}
  end
  return cache
end

function MiniWorksTopicDataManager:CancelAttentionById(topicId)
  if type(topicId) ~= "number" then
    return false
  end
  local isAttention = self:IsAttentionTopic(topicId)
  if not isAttention then
    return false
  end
  local uin = AccountManager:getUin()
  if uin <= 0 then
    return false
  end
  local myUinFileName = "attention_u_" + uin
  local cache = self.data.topicCache[myUinFileName]
  if type(cache) ~= "table" or #cache == 0 then
    return false
  end
  local indexTemp
  for index, topicObjTemp in ipairs(cache) do
    if topicObjTemp.id == topicId then
      indexTemp = index
      break
    end
  end
  if indexTemp then
    table.remove(cache, indexTemp)
    setkv(self.define.keyPrefix, cache)
  end
  SandboxLua.eventDispatcher:Emit(nil, "GameHall_TopicAttendChange", MNSandbox.SandboxContext())
end

function MiniWorksTopicDataManager:IsAttentionTopic(topicId)
  if type(topicId) ~= "number" then
    return false
  end
  local uin = AccountManager:getUin()
  if uin <= 0 then
    return false
  end
  local myUinFileName = "attention_u_" + uin
  local cache = self.data.topicCache[myUinFileName]
  if type(cache) ~= "table" or #cache == 0 then
    return false
  end
  for _, topicObjTemp in ipairs(cache) do
    if topicObjTemp.id == topicId then
      return true
    end
  end
  return false
end

function MiniWorksTopicDataManager:GetTopicMapList(sortId, topicId, _pageIndex, _direction)
  ShowLoadLoopFrame(true, "file:MiniWorksTopicDataManager -- func:RespGetTopicMapList")
  local order = 1
  if 1 == sortId then
    order = 1
  elseif 2 == sortId then
    order = 2
  elseif 3 == sortId then
    order = 3
  end
  if not _pageIndex or type(_pageIndex) ~= "number" then
    _pageIndex = 1
  end
  local url = mapservice.getserver() .. "/miniw/talk_topic?&act=getMapListById&order=" .. order .. "&ttid=" .. topicId .. "&page=" .. _pageIndex
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, RespGetTopicMapList, {pageIndex = _pageIndex, direction = _direction}, nil, true)
end

function RespGetTopicMapList(ret, userdata)
  local list = ret
  GetInst("MiniWorksTopicDataManager"):GetMapsInfoByList(list, userdata)
end

function MiniWorksTopicDataManager:GetMapsInfoByList(list, userdata)
  if list == nil or 0 == #list then
    GetInst("UIManager"):GetCtrl("MiniWorksTopicDetail"):OnGetTopicMapListBack(nil, userdata.pageIndex, userdata.direction)
    ShowLoadLoopFrame(false)
    return
  end
  local owidStr = ""
  for i = 1, #list do
    if i ~= #list then
      owidStr = owidStr .. list[i].wid .. "-"
    else
      owidStr = owidStr .. list[i].wid
    end
  end
  local uin = AccountManager:getUin()
  local url = mapservice.getserver() .. "/miniw/map/?act=search_maps_list&fn_list=" .. owidStr .. "&get_memo2=1" .. "&op_uin=" .. uin
  url = UrlAddAuth(url)
  local _userdata = {
    _list = list,
    pageIndex = userdata.pageIndex,
    direction = userdata.direction
  }
  ns_http.func.rpc(url, RespGetTopicMapInfoList, _userdata, nil, true)
end

function RespGetTopicMapInfoList(ret, userdata)
  ShowLoadLoopFrame(false)
  local list = ret.map_info_list
  local oldlist = userdata._list
  local out_list = {}
  if list then
    local index = 1
    for i = 1, #oldlist do
      if oldlist[i] then
        local value = oldlist[i]
        if value.wid then
          local num_wid = tonumber(value.wid)
          if list[num_wid] then
            local src = list[num_wid]
            local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, num_wid)
            map.owid = num_wid
            map.download_count = value.download_count
            out_list[index] = map
            index = index + 1
          end
        end
      end
    end
  end
  GetInst("UIManager"):GetCtrl("MiniWorksTopicDetail"):OnGetTopicMapListBack(out_list, userdata.pageIndex, userdata.direction)
end

function MiniWorksTopicDataManager:GetTopicState(topicName, topicId)
  if type(topicName) ~= "string" or type(topicId) ~= "number" or topicName == "" then
    return
  end
  
  local function GetTopicStateCb(ret, userdata)
    if ret and 0 == ret.ret and ret.data and type(ret.data) == "table" and type(userdata) == "table" and #userdata == 2 and ret.data.content and ret.data.content == userdata[1] and ret.data.id and ret.data.id == userdata[2] then
      local status = ret.data.status
      if type(status) ~= "number" then
        return
      end
      if status == 4 then
        MessageBox(4, GetS(25257))
      end
    end
  end
  
  local url = mapservice.getserver() .. "/miniw/talk_topic?act=getTalkTopicStatus&tt_content=" .. topicName
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, GetTopicStateCb, {topicName, topicId}, nil, true)
end
