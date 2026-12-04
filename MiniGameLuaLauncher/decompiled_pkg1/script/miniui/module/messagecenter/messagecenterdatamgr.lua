local MessageCenterDataMgr = Class("MessageCenterDataMgr")
local TOP_CHANNLE_ID = {
  SYS_MAIL = 1,
  FRIEND_MAIL = 2,
  SYS_MSG = 3,
  INTER_MSG = 4,
  MAIL = 5
}
local channelNameDict = {
  ["1"] = {
    id = 1,
    desc = "\231\179\187\231\187\159\233\130\174\228\187\182"
  },
  ["2"] = {
    id = 2,
    desc = "\229\165\189\229\143\139\233\130\174\228\187\182"
  },
  ["10001"] = {
    id = 10001,
    desc = "\232\175\132\232\174\186\228\186\146\229\138\168"
  },
  ["10002"] = {
    id = 10002,
    desc = "\231\130\185\232\181\158\228\186\146\229\138\168"
  },
  ["10003"] = {
    id = 10003,
    desc = "\232\175\132\232\174\186\231\189\174\233\161\182"
  },
  ["10004"] = {id = 10004, desc = "\232\175\132\232\174\186@\230\136\145"},
  ["20001"] = {
    id = 20001,
    desc = "\229\188\128\229\143\145\232\128\133\230\182\136\230\129\175"
  },
  ["20002"] = {
    id = 20002,
    desc = "\231\179\187\231\187\159\229\133\172\229\145\138"
  },
  ["20003"] = {
    id = 20003,
    desc = "\232\191\144\232\144\165\230\180\187\229\138\168"
  }
}
local readStateDict = {
  ["0"] = "\230\156\170\232\175\187",
  ["1"] = "\229\183\178\232\175\187",
  ["2"] = "\229\183\178\229\136\160\233\153\164",
  ["3"] = "\229\183\178\230\143\144\229\143\150"
}
local instance
local bit = require("bit")

function MessageCenterDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.MessageCenterDataMgr.instance()
  end
  return instance
end

function MessageCenterDataMgr:Init()
  print("\229\136\157\229\167\139\229\140\150 MessageCenterDataMgr", gDebugTraceback())
  self:initData()
  self:initSystem()
  local csvCfg = GetInst("MessageChanelLoader"):GetData()
  self:SetStaticData(csvCfg)
end

function MessageCenterDataMgr:initData()
  self.pushTipsValue = {}
  self.msgList = {}
  self.msgNewsCount = {}
  self.msgDetailMem = {}
  self.userinfos = {}
  self.reqUins = {}
  self.mapinfos = {}
  self.reqMaps = {}
  self.timeSched = nil
  self.schedInterval = 5
  self.autoMsgInterval = 3600
  self.autoUinInterval = 10
  self.reqNewsCountTime = 0
end

function MessageCenterDataMgr:initSystem()
  print("\233\130\174\228\187\182-\229\136\157\229\167\139\229\140\150", gDebugTraceback())
  threadpool:work(function()
    self:ReadVersionFile()
    self:ReadFile()
  end)
  self:RequestMsgPushAndTipsCfg()
  self:RegistScheduler()
end

function MessageCenterDataMgr:SetStaticData(data)
  self.staticCfg = {}
  self.treeTab = {}
  self.tabIdCfg = {}
  self.staticCfg = data
  self.treeTab = self:GetMsgCenterTabTreeCfg()
  self.tabIdCfg = data
  local a = 1
end

function MessageCenterDataMgr:GetIsDeveloper()
  threadpool:work(function()
    local isDeveloper = false
    local ret = AccountManager:dev_developer_info(AccountManager:getUin())
    if ret == ErrorCode.OK then
      isDeveloper = true
    end
    return isDeveloper
  end)
end

function MessageCenterDataMgr:GetStaticCfg()
  return self.staticCfg or {}
end

function MessageCenterDataMgr:GetTreeTab()
  return self.treeTab or {}
end

function MessageCenterDataMgr:GetTabCfg()
  return self.tabIdCfg
end

function MessageCenterDataMgr:GetFilePath(version)
  local uin = AccountManager:getUin()
  local filePath = "data/u" .. uin .. "msgfile2.plist"
  return filePath
end

function MessageCenterDataMgr:WriteFile()
  LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\229\173\152\229\130\168\230\156\172\229\156\176\230\150\135\228\187\182", gDebugTraceback())
  local jsonStr, encode_jsonStr = self:ToJsonEnCode(self.msgList)
  threadpool:work(function()
    gFunc_writeTxtFile(self:GetFilePath(), jsonStr)
  end)
end

function MessageCenterDataMgr:ReadFile()
  local s_ = gFunc_readTxtFile(self:GetFilePath())
  if s_ == "" then
    return false, nil
  end
  local ret, data = pcall(JSON.decode, JSON, s_)
  if ret then
    for k, v in pairs(data or {}) do
      self:InsertChannelMsgList(k, v.msglist, v.msg_ids)
      self:InsertChannelDelList(k, v.del_list or {})
      self:InsertChannelChgList(k, v.chg_list or {})
      local needReqItems = {}
      for i_k, v_k in ipairs(v.msglist or {}) do
        if not v.msg_ids[v_k.msgid].detail then
          table.insert(needReqItems, v_k)
        end
      end
      self:GetMsgDetails(k, needReqItems)
    end
  end
  return ret, data
end

function MessageCenterDataMgr:ReadVersionFile()
  local uin = AccountManager:getUin()
  local filePath = "data/u" .. uin .. "msgfile.plist"
  local s_ = gFunc_readTxtFile(filePath)
  if s_ == "" then
    return false, nil
  end
  local ret, data = pcall(JSON.decode, JSON, s_)
  if ret then
    for k, v in pairs(data or {}) do
      local msglist = {}
      local msg_ids = {}
      for i_s, v_s in ipairs(v.msglist or {}) do
        table.insert(msglist, {
          type = 1,
          msgid = tostring(v_s.id),
          ts = v_s.createtime
        })
        msg_ids[tostring(v_s.id)] = {
          readState = v.msg_ids[tostring(v_s.id)],
          detail = v_s
        }
        if v.msg_ids[tostring(v_s.id)] == 1 then
          LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\229\183\178\232\175\187 msgId=", v_s.id, k, v)
        end
      end
      self:InsertChannelMsgList(k, msglist, msg_ids)
    end
    threadpool:work(function()
      gFunc_writeTxtFile(filePath, "")
    end)
  end
end

function MessageCenterDataMgr:RegistScheduler()
  self:UnScheduler("timeSched")
  self.timeSched = GetInst("MiniUIScheduler"):regGloabel(function()
    self:Update(self.schedInterval)
  end, self.schedInterval, -1, 0, false)
end

function MessageCenterDataMgr:UnScheduler(schedulerKey)
  if self[schedulerKey] then
    GetInst("MiniUIScheduler"):unreg(self[schedulerKey])
    self[schedulerKey] = nil
  end
end

function MessageCenterDataMgr:Update(dt)
  self.autoMsgInterval = self.autoMsgInterval - dt
  if self.autoMsgInterval <= 0 then
    self.autoMsgInterval = 3600
    local channels = self:GetEnableTabMsgNewsChannel(true)
    self:RequestTabMsgNewsCount(channels, function()
      UpdateMiniLobbyFrameMailRedTag()
    end)
  end
  self.autoUinInterval = self.autoUinInterval - dt
  if 0 >= self.autoUinInterval then
    self.autoUinInterval = 5
    self:RequestUserInfo()
  end
end

function MessageCenterDataMgr:MergeUserinfo(list)
  for i, v in ipairs(list or {}) do
    local uin = v.uin
    if uin then
      self.userinfos[tostring(uin)] = v
    end
  end
end

function MessageCenterDataMgr:GetGrpupUserinfo(uins, limitCount)
  limitCount = limitCount or 2
  local infos = {}
  for i, v in ipairs(uins or {}) do
    local info = self:GetUserinfo(v)
    if info and next(info) then
      table.insert(infos, info)
      if limitCount <= #infos then
        break
      end
    end
  end
  return infos
end

function MessageCenterDataMgr:GetUserinfo(uin)
  uin = tostring(uin)
  if not self.userinfos[uin] then
    self.reqUins[uin] = 1
    return {}
  end
  return self.userinfos[uin]
end

function MessageCenterDataMgr:GetRequestUins(count)
  local list = {}
  local looptimes = count or 10
  for i = 1, looptimes do
    local k, v = next(self.reqUins)
    if k then
      table.insert(list, tonumber(k))
      self.reqUins[k] = nil
    end
  end
  return list
end

function MessageCenterDataMgr:GetRequestUinsLength()
  local count = 0
  for key, value in pairs(self.reqUins) do
    count = count + 1
  end
  return count
end

function MessageCenterDataMgr:MergeMapsinfo(list)
  for i, v in ipairs(list or {}) do
    local map_id = v.owid
    if map_id then
      self.mapinfos[tostring(map_id)] = v
    end
  end
end

function MessageCenterDataMgr:GetMapinfo(map_id)
  if not map_id then
    return
  end
  map_id = tostring(map_id)
  if not self.mapinfos[map_id] then
    self.reqMaps[map_id] = 1
    return nil
  end
  return self.mapinfos[map_id]
end

function MessageCenterDataMgr:GetRequestMaps(count)
  local list = {}
  local looptimes = count or 10
  for i = 1, looptimes do
    local k, v = next(self.reqMaps)
    if k then
      table.insert(list, tonumber(k))
      self.reqMaps[k] = nil
    end
  end
  return list
end

function MessageCenterDataMgr:GetRequestMapsLength()
  local count = 0
  for key, value in pairs(self.reqMaps) do
    count = count + 1
  end
  return count
end

function MessageCenterDataMgr:transIdData(data)
  local channel_id = 0
  return data[tostring(channel_id)] or {}
end

function MessageCenterDataMgr:GetMsgCenterTabTreeCfg()
  if not next(self:GetTreeTab()) then
    local treeArray = {}
    for k, v in pairs(self:GetStaticCfg() or {}) do
      if v.type == 1 then
        local cloneItem = {}
        cloneItem.id = v.id
        cloneItem.name = v.name
        cloneItem.sort = v.sort
        local subItem = {}
        local sub = string.split(v.sub, ",")
        for key, value in pairs(sub) do
          table.insert(subItem, {
            key = tonumber(key),
            title_id = tonumber(value)
          })
        end
        cloneItem.sub = subItem
        treeArray[tonumber(cloneItem.id)] = cloneItem
      end
    end
    self.treeTab = treeArray
  end
  return self.treeTab
end

function MessageCenterDataMgr:GetTabTitle(id)
  local id_cfg = self:GetTabCfg()
  local name = id_cfg[id] and id_cfg[id].name or ""
  return name
end

function MessageCenterDataMgr:GetTabPushCloseEnable(id)
  local id_cfg = self:GetTabCfg()
  local item_cfg = id_cfg[id] or {}
  local cfgValue = item_cfg.hide or 0
  local enable = cfgValue == 1
  return enable
end

function MessageCenterDataMgr:GetTreeSubChannels(tab_id, bIgnor)
  tab_id = tonumber(tab_id)
  local tree = self:GetMsgCenterTabTreeCfg()
  local channels_push = {}
  local channels_red = {}
  if next(tree) then
    local allSubs = tree[tab_id].sub
    if not bIgnor then
      for i, v in ipairs(allSubs) do
        if self:CheckPushChannelEnable(v.title_id) then
          table.insert(channels_push, v)
        end
        if self:CheckRedTipsChannelEnable(v.title_id) then
          table.insert(channels_red, v)
        end
      end
    else
      channels_push = allSubs
      channels_red = allSubs
    end
  end
  return channels_push, channels_red
end

function MessageCenterDataMgr:GetEnableTabMsgNewsChannel(bIgnor)
  local tablist = {}
  local topTab_id = {
    3,
    4,
    5
  }
  for i_id, v_id in ipairs(topTab_id) do
    local sub = self:GetTreeSubChannels(v_id, bIgnor)
    for index, value in ipairs(sub) do
      table.insert(tablist, value.title_id)
    end
  end
  return tablist
end

function MessageCenterDataMgr:GetLatestMsgIDLocalSave()
  local tab = getkv("msgCenter_latest_id") or {}
  return tab
end

function MessageCenterDataMgr:SetChannelLatestTime(channel)
  local tab = self:GetLatestMsgIDLocalSave()
  tab[channel] = getServerTime()
  setkv("msgCenter_latest_id", tab)
end

function MessageCenterDataMgr:GetChannelLatestTime(channel)
  local tab = self:GetLatestMsgIDLocalSave()
  return tab[channel] or 0
end

function MessageCenterDataMgr:SetPushTipsValue(value)
  if not value or value == "" then
    return
  end
  self.pushTipsValue = self:ToJsonDeCode(value)
  if self.tabIdCfg and next(self.tabIdCfg) then
    local bForceChange = false
    for k, v in pairs(self.tabIdCfg) do
      if v.hide == 0 and not self:CheckPushChannelEnable(k) then
        self:ReverseItemValue(k, 1)
        bForceChange = true
      end
    end
    if bForceChange then
      self:SaveOptionServer()
    end
  end
end

function MessageCenterDataMgr:GetPushTipsValue()
  local jsonStr, encode_jsonStr = self:ToJsonEnCode(self.pushTipsValue)
  return self.pushTipsValue, encode_jsonStr
end

function MessageCenterDataMgr:ToJsonEnCode(tab)
  local jsonStr = JSON:encode(tab)
  local encode_jsonStr = ns_http.func.url_encode(jsonStr)
  return jsonStr, encode_jsonStr
end

function MessageCenterDataMgr:ToJsonDeCode(value)
  local encode_jsonStr = ns_http.func.url_decode(value)
  local tab = JSON:decode(encode_jsonStr)
  return tab
end

function MessageCenterDataMgr:GetItemValue(id, pos)
  id = tostring(id)
  if not self.pushTipsValue[id] then
    self.pushTipsValue[id] = {1, 1}
  end
  return self.pushTipsValue[id][pos]
end

function MessageCenterDataMgr:ReverseItemValue(id, pos)
  id = tostring(id)
  local value = self:GetItemValue(id, pos)
  self.pushTipsValue[id][pos] = value == 1 and 0 or 1
  return self:GetItemValue(id, pos)
end

function MessageCenterDataMgr:GetOptionCfg()
  local cfg = {}
  local tabIdxs = {3, 4}
  for i, v in ipairs(tabIdxs or {}) do
    local content = {
      title = self:GetTabTitle(v),
      title_id = v,
      des = GetS(9310004),
      subItem = {}
    }
    local sub = self:GetTreeSubChannels(v, true)
    for idx, value in ipairs(sub) do
      local temp = {
        title = self:GetTabTitle(value.title_id),
        title_id = value.title_id,
        switch = {
          {
            id = value.title_id,
            pos = 1
          },
          {
            id = value.title_id,
            pos = 2
          }
        }
      }
      table.insert(content.subItem, temp)
    end
    table.insert(cfg, content)
  end
  return cfg
end

function MessageCenterDataMgr:SaveOptionServer()
  local tValue, encode_jsonStr = self:GetPushTipsValue()
  self:RequestMsgPushAndTipsCfg(1, encode_jsonStr, function()
    self:DispatcherEventUpdateTabs()
  end)
end

function MessageCenterDataMgr:MergeMsgList(channel_id, data, subNewsCountCall)
  if #data <= 0 then
    return
  end
  local mergelist = {}
  local removelist = {}
  for i, v in ipairs(data) do
    if not mergelist[v.type] then
      mergelist[v.type] = {}
    end
    table.insert(mergelist[v.type], v)
    if tonumber(v.type) ~= 1 then
      removelist[tostring(v.msgid)] = 1
    end
  end
  self:InsertChannelMsgList(channel_id, mergelist[1] or {}, {})
  self:InsertChannelDelList(channel_id, mergelist[2] or {})
  self:InsertChannelChgList(channel_id, mergelist[3] or {})
  self:RemoveMsgItemInDellist(channel_id)
  self:RemoveMsgItemInChglist(channel_id)
  if mergelist[1] then
    if subNewsCountCall then
      subNewsCountCall(channel_id, #mergelist[1])
      if 0 < self:GetChannelNewsCount(channel_id) then
        self:RequestChannelHistoryMsgIDList(channel_id, mergelist[#mergelist].ts)
      end
    end
    local needReqItems = {}
    for i, v in ipairs(mergelist[1] or {}) do
      if not removelist[tostring(v.msgid)] then
        table.insert(needReqItems, v)
      end
    end
    if 0 < #needReqItems then
      self:GetMsgDetails(channel_id, needReqItems)
    end
  end
end

function MessageCenterDataMgr:InsertChannelMsgList(channel_id, sourcelist, readStatelist)
  channel_id = tostring(channel_id)
  self:GetChannelMsgData(channel_id)
  for i, v in ipairs(sourcelist) do
    local sid = tostring(v.msgid)
    local id_info = readStatelist[sid] or {}
    if id_info.detail then
      id_info.detail = DealMsgDataMultilingual(id_info.detail)
    end
    local receiveUin = id_info.detail and id_info.detail.uin or nil
    local isMy = true
    if receiveUin then
      local myUin = AccountManager:getUin()
      isMy = tostring(receiveUin) == tostring(myUin)
    end
    if not self.msgList[channel_id].msg_ids[sid] and isMy then
      local isRemove = (id_info.readState or 0) == 2
      if not isRemove then
        table.insert(self.msgList[channel_id].msglist, v)
        self.msgList[channel_id].msg_ids[sid] = {
          readState = id_info.readState or 0,
          detail = id_info.detail or nil
        }
        if id_info.detail then
          self:SaveDetailsOtherInfo(id_info.detail)
        end
      end
    end
  end
  if #self.msgList[channel_id].msglist > 1 then
    table.sort(self.msgList[channel_id].msglist, function(a, b)
      return a.ts > b.ts
    end)
  end
  self:RequestUserInfo(self:GetRequestUinsLength())
  self:RequestMapInfo(self:GetRequestMapsLength())
end

function MessageCenterDataMgr:InsertChannelDelList(channel_id, sourcelist)
  channel_id = tostring(channel_id)
  self:GetChannelMsgData(channel_id)
  for i, v in ipairs(sourcelist) do
    local sid = tostring(v.msgid)
    if not self.msgList[channel_id].del_list[sid] then
      self.msgList[channel_id].del_list[sid] = v
    end
  end
end

function MessageCenterDataMgr:InsertChannelChgList(channel_id, sourcelist)
  channel_id = tostring(channel_id)
  self:GetChannelMsgData(channel_id)
  for i, v in ipairs(sourcelist) do
    local sid = tostring(v.msgid)
    if not self.msgList[channel_id].chg_list[sid] then
      self.msgList[channel_id].chg_list[sid] = v
    end
  end
end

function MessageCenterDataMgr:RemoveMsgItemInDellist(channel_id)
  channel_id = tostring(channel_id)
  local list = self.msgList[channel_id].del_list
  local remove_ids = {}
  for k, v in pairs(list or {}) do
    local sid = tostring(k)
    table.insert(remove_ids, sid)
  end
  if #remove_ids <= 0 then
    return
  end
  self:RemoveChannelMsgItem(channel_id, remove_ids)
end

function MessageCenterDataMgr:RemoveMsgItemInChglist(channel_id)
  channel_id = tostring(channel_id)
  local list = self.msgList[channel_id].chg_list
  local remove_ids = {}
  for k, v in pairs(list or {}) do
    local sid = tostring(k)
    table.insert(remove_ids, sid)
  end
  if #remove_ids <= 0 then
    return
  end
  if tonumber(channel_id) <= 2 then
    self:RequestChannelMsgDetail(channel_id, remove_ids)
  else
    self:RemoveChannelMsgItem(channel_id, remove_ids)
  end
end

function MessageCenterDataMgr:RemoveChannelMsgItem(channel_id, ids)
  channel_id = tostring(channel_id)
  if self.msgList[channel_id] then
    for i, v in ipairs(ids) do
      local sid = tostring(v)
      for index, value in ipairs(self.msgList[channel_id].msglist) do
        if tostring(value.msgid) == sid then
          table.remove(self.msgList[channel_id].msglist, index)
          self.msgList[channel_id].del_list[sid] = nil
          self.msgList[channel_id].chg_list[sid] = nil
          if self.msgList[channel_id].msg_ids[sid].readState == 0 then
            self:SubChannelNewsCount(channel_id, 1)
          end
          self.msgList[channel_id].msg_ids[sid] = {readState = 2}
          break
        end
      end
    end
  end
end

function MessageCenterDataMgr:GetMsgDetails(channel_id, msglist)
  channel_id = tostring(channel_id)
  local idlists = {}
  for i, v in ipairs(msglist or {}) do
    local sid = tostring(v.msgid)
    if not self:CheckMsgDetailExist(channel_id, sid) then
      local curTime = os.time()
      local onRequest = self.msgList[channel_id].msg_ids[sid].onRequest or 0
      local isRemove = self.msgList[channel_id].msg_ids[sid].readState == 2
      if 5 < curTime - onRequest and not isRemove then
        table.insert(idlists, sid)
        self.msgList[channel_id].msg_ids[sid].onRequest = curTime
      end
    end
  end
  self:RequestChannelMsgDetail(channel_id, idlists)
end

function MessageCenterDataMgr:MergeMsgDetails(channel_id, data)
  if not next(data) then
    return
  end
  channel_id = tostring(channel_id)
  local lang = tostring(get_game_lang())
  local myUin = AccountManager:getUin()
  for k, v in pairs(data) do
    local sid = tostring(k)
    local receiveUin = v.uin
    if self.msgList[channel_id] then
      if tostring(receiveUin) == tostring(myUin) then
        if self.msgList[channel_id].msg_ids[sid] then
          self.msgList[channel_id].msg_ids[sid].detail = DealMsgDataMultilingual(v)
          self.msgList[channel_id].msg_ids[sid].onRequest = nil
          self.msgList[channel_id].chg_list[sid] = nil
        end
        self:SaveDetailsOtherInfo(v)
      else
        self:RemoveChannelMsgItem(channel_id, {sid})
        self.msgList[channel_id].msg_ids[sid] = nil
      end
    end
  end
  self:RequestUserInfo(self:GetRequestUinsLength())
  self:RequestMapInfo(self:GetRequestMapsLength())
end

function MessageCenterDataMgr:SaveDetailsOtherInfo(detail)
  self:GetUserinfo(detail.send)
  if detail.extra then
    if detail.extra.uins then
      for i, v_uin in ipairs(detail.extra.uins or {}) do
        self:GetUserinfo(v_uin)
      end
    end
    self:GetMapinfo(detail.extra.map_id)
  end
end

function MessageCenterDataMgr:CheckMsgDetailExist(channel_id, msgid)
  channel_id = tostring(channel_id)
  if self.msgList[channel_id] and self.msgList[channel_id].msg_ids[msgid] then
    return self.msgList[channel_id].msg_ids[msgid].detail ~= nil
  end
  return false
end

function MessageCenterDataMgr:GetChannelMsgData(channel_id)
  channel_id = tostring(channel_id)
  if not self.msgList[channel_id] then
    self.msgList[channel_id] = {
      msglist = {},
      msg_ids = {},
      del_list = {},
      chg_list = {}
    }
  end
  return self.msgList[channel_id]
end

function MessageCenterDataMgr:GetChannelMsgList(channel_id)
  local data = self:GetChannelMsgData(channel_id)
  return data.msglist
end

function MessageCenterDataMgr:GetChannelMsgIdList(channel_id)
  local data = self:GetChannelMsgData(channel_id)
  return data.msg_ids
end

function MessageCenterDataMgr:SetChannelMsgAllRead(channel_id)
  local list = self:GetChannelMsgList(channel_id)
  for k, v in pairs(list) do
    self:SetChannelMsgRead(channel_id, v.msgid)
  end
end

function MessageCenterDataMgr:SetChannelMsgRead(channel_id, msg_id)
  LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-channelId=", channel_id, ",msgId=", msg_id, ",\232\174\190\231\189\174\229\183\178\232\175\187[SetChannelMsgRead]", gDebugTraceback())
  channel_id = tostring(channel_id)
  if self.msgList[channel_id].msg_ids[msg_id].readState ~= 1 then
    self.msgList[channel_id].msg_ids[msg_id].readState = 1
    self:DispatcherEventUpdateTabs(channel_id, msg_id)
    self:SubChannelNewsCount(channel_id, 1)
  end
  local dataType = NewRedDotConst.E_DataType["MsgCenterC" .. channel_id]
  local redDotKey = tostring(msg_id)
  NewRedDotMgr:CancelRedDotItem(dataType, redDotKey)
  NewRedDotMgr:RefreshRedDot(dataType)
end

function MessageCenterDataMgr:SetMailTakeState(channel_id, msg_id, nStatus)
  LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-channelId=", channel_id, ",msgId=", msg_id, ",status=", nStatus, "[SetMailTakeState]")
  channel_id = tostring(channel_id)
  if self.msgList[channel_id].msg_ids[msg_id].detail then
    self.msgList[channel_id].msg_ids[msg_id].detail.status = nStatus
  end
end

function MessageCenterDataMgr:DispatcherEventUpdateTabs(channel_id, msg_id)
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_UpdateTabs", MNSandbox.SandboxContext())
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Msg_UpdateTabs", MNSandbox.SandboxContext())
end

function MessageCenterDataMgr:GetChannelMsgRead(channel_id, msg_id)
  channel_id = tostring(channel_id)
  local data = self.msgList[channel_id]
  local readState = 0
  if data and data.msg_ids[msg_id] then
    readState = data.msg_ids[msg_id].readState
  end
  if channel_id == "1" or channel_id == "2" then
    local detail = self.msgList[channel_id].msg_ids[msg_id].detail or {}
    readState = detail.status or 0
    return 0 < readState
  end
  return readState == 1
end

function MessageCenterDataMgr:GetChannelMsgStatus(channel_id, msg_id)
  channel_id = tostring(channel_id)
  local data = self.msgList[channel_id]
  local readState = 0
  if data and data.msg_ids[msg_id] then
    readState = data.msg_ids[msg_id].readState
  end
  if channel_id == "1" or channel_id == "2" then
    local detail = self.msgList[channel_id].msg_ids[msg_id].detail or {}
    readState = detail.status or readState
  end
  return readState
end

function MessageCenterDataMgr:GetChannelMsgListItemByIndex(channel_id, idx)
  channel_id = tostring(channel_id)
  local list = self:GetChannelMsgList(channel_id)
  local id_list = self:GetChannelMsgIdList(channel_id)
  local item = id_list[tostring(list[idx].msgid)].detail or {}
  local cloneItem = copy_table(item)
  cloneItem.changeType = list[idx].type
  if self.msgList[channel_id].chg_list[tostring(item.msgid)] then
    cloneItem.changeType = self.msgList[channel_id].chg_list[tostring(item.msgid)].type
  end
  return cloneItem
end

function MessageCenterDataMgr:GetTabMsgCount(tab_id, bIgnor)
  local _, subs = self:GetTreeSubChannels(tab_id, bIgnor)
  local count = 0
  for i, v in ipairs(subs or {}) do
    local secTab = v.title_id
    local msg = self:GetChannelMsgList(secTab)
    count = count + #msg
  end
  return count
end

function MessageCenterDataMgr:GetMsgTabUnReadCount(bIgnor)
  local tabs = {
    3,
    4,
    5
  }
  local count = 0
  for i, v in ipairs(tabs or {}) do
    local tCount = self:GetTabMsgUnReadCount(v, bIgnor)
    count = count + tCount
  end
  return count
end

function MessageCenterDataMgr:GetTabMsgUnReadCount(tab_id, bIgnor)
  local _, subs = self:GetTreeSubChannels(tab_id, bIgnor)
  local count = 0
  for i, v in ipairs(subs or {}) do
    local secTab = v.title_id
    local unReadCount, readCount = self:GetChannelMsgUnReadCount(secTab)
    count = count + unReadCount
  end
  return count
end

function MessageCenterDataMgr:GetChannelMsgUnReadCount(channel_id)
  local list = self:GetChannelMsgList(channel_id)
  local readCount = 0
  local unReadCount = 0
  for k, v in pairs(list) do
    if self:GetChannelMsgRead(channel_id, v.msgid) then
      readCount = readCount + 1
    else
      unReadCount = unReadCount + 1
    end
  end
  return unReadCount, readCount
end

function MessageCenterDataMgr:GetChannelAllReadIds(channel_id)
  local list = self:GetChannelMsgList(channel_id)
  local readidList = {}
  for k, v in pairs(list) do
    if self:GetChannelMsgRead(channel_id, v.msgid) then
      table.insert(readidList, v.msgid)
    end
  end
  return readidList
end

function MessageCenterDataMgr:SetNewsData(data)
  for key, value in pairs(data or {}) do
    self:SetChannelNewsCount(key, value)
  end
end

function MessageCenterDataMgr:GetNewsData()
  return self.msgNewsCount
end

function MessageCenterDataMgr:SetChannelNewsCount(channel, count)
  channel = tostring(channel)
  self.msgNewsCount[channel] = count
end

function MessageCenterDataMgr:SubChannelNewsCount(channel, count)
  channel = tostring(channel)
  local curNewsCount = self:GetChannelNewsCount(channel) - count
  curNewsCount = 0 < curNewsCount and curNewsCount or 0
  self:SetChannelNewsCount(channel, curNewsCount)
end

function MessageCenterDataMgr:GetChannelNewsCount(channel)
  channel = tostring(channel)
  local newslist = self:GetNewsData()
  return newslist[channel] or 0
end

function MessageCenterDataMgr:CheckPushChannelEnable(id)
  local value = self:GetItemValue(id, 1)
  return value == 1
end

function MessageCenterDataMgr:CheckRedTipsChannelEnable(id)
  local value = self:GetItemValue(id, 2)
  return value == 1
end

function MessageCenterDataMgr:GetTabNewsCount(tab_id, bIgnor)
  local _, subs = self:GetTreeSubChannels(tab_id, bIgnor)
  local count = 0
  for i, v in ipairs(subs or {}) do
    count = count + self:GetChannelNewsCount(v.title_id)
  end
  return count
end

function MessageCenterDataMgr:GetMsgTabNewsCount(bIgnor)
  local tabs = {
    3,
    4,
    5
  }
  local count = 0
  for i, v in ipairs(tabs or {}) do
    local tCount = self:GetTabNewsCount(v, bIgnor)
    count = count + tCount
  end
  return count
end

function MessageCenterDataMgr:RequestHttp(reqParams, bShowLoop, call, resultCall, userdata)
  local act = reqParams.act
  local channelId = reqParams.channelid or reqParams.channellist
  bShowLoop = bShowLoop or false
  if bShowLoop then
    ShowLoadLoopFrame(true, "MessageCenterDataMgr:RequestHttp msgcenter?act=" .. reqParams.act)
  end
  local url = g_http_root .. "/miniw/msgcenter?"
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  userdata = userdata or {}
  userdata.reqParams = reqParams
  ns_http.func.rpc(url, function(ret, userdata)
    if bShowLoop then
      ShowLoadLoopFrame(false)
    end
    if ret and ret.ret == 0 then
      if call then
        call(ret, userdata)
      end
    else
      MiniLog([[


sundy---MessageCenterDataMgr:RequestHttp-->>>
act = ]], reqParams.act, [[

url = ]], url, [[

ret = ]], table.tostring(ret))
    end
    if resultCall then
      resultCall(ret, userdata)
    end
  end, userdata, nil, true, true)
end

function MessageCenterDataMgr:RequestMsgPushAndTipsCfg(opType, value, call)
  local reqParams = {
    act = "op_message_settings",
    update = opType or 0,
    settings = value
  }
  self:RequestHttp(reqParams, false, function(ret)
    self:SetPushTipsValue(ret.data)
    if call then
      call(ret)
    end
  end)
end

function MessageCenterDataMgr:RequestTabMsgNewsCount(tab_list, call)
  tab_list = tab_list or self:GetEnableTabMsgNewsChannel(false)
  if #tab_list <= 0 then
    return
  end
  local isDeveloper = self:GetIsDeveloper()
  if not isDeveloper then
    for i, v in ipairs(tab_list) do
      if tonumber(v) == 20001 then
        table.remove(tab_list, i)
        break
      end
    end
  end
  print("RequestTabMsgNewsCount tab_list=", tab_list)
  local jsonStr, encode_jsonStr = self:ToJsonEnCode(tab_list)
  local reqParams = {
    act = "fetch_channels_info",
    channellist = encode_jsonStr
  }
  self:RequestHttp(reqParams, false, function(ret)
    self:SetNewsData(ret.data)
    if call then
      call(ret)
    end
  end)
end

function MessageCenterDataMgr:RequestChannelMsgDelete(channel_id, msg_ids, call, resultCall)
  if not msg_ids or #msg_ids < 1 then
    return
  end
  local jsonStr, encode_jsonStr = self:ToJsonEnCode(msg_ids)
  local reqParams = {
    act = "delete_message",
    channelid = tonumber(channel_id),
    ids = encode_jsonStr
  }
  self:RequestHttp(reqParams, true, function(ret)
    self:RemoveChannelMsgItem(channel_id, msg_ids)
    if call then
      call(ret)
    end
  end, resultCall)
end

function MessageCenterDataMgr:RequestChannelMsgIDList(channel_id, successCall, resultCall, isMaxPull)
  local reqParams = {
    act = "fetch_msgflow",
    channelid = channel_id,
    lasttime = not isMaxPull and self:GetChannelLatestTime(channel_id) or 0
  }
  self:RequestHttp(reqParams, true, function(ret)
    self:SetChannelNewsCount(channel_id, ret.data and ret.data.msgtotal or 0)
    self:SetChannelLatestTime(channel_id)
    self:MergeMsgList(channel_id, ret.data and ret.data.flowlist or {}, function(channel, count)
      self:SubChannelNewsCount(channel, count)
    end)
    if successCall then
      successCall(ret, channel_id)
    end
  end, resultCall)
end

function MessageCenterDataMgr:RequestMsgIDList(reqParams, successCall, resultCall, isMaxPull)
  if not reqParams then
    return
  end
  local channel_id = reqParams.channel_id or 1
  self:RequestHttp(reqParams, true, function(ret)
    self:SetChannelNewsCount(channel_id, ret.data and ret.data.msgtotal or 0)
    self:SetChannelLatestTime(channel_id)
    self:MergeMsgList(channel_id, ret.data and ret.data.flowlist or {}, function(channel, count)
      self:SubChannelNewsCount(channel, count)
    end)
    if successCall then
      successCall(ret)
    end
  end, resultCall)
end

function MessageCenterDataMgr:RequestChannelHistoryMsgIDList(channel_id, time, call)
  local reqParams = {
    act = "fetch_msgflow_history",
    channelid = channel_id,
    lasttime = time or getServerTime()
  }
  self:RequestHttp(reqParams, true, function(ret)
    self:MergeMsgList(channel_id, ret.data and ret.data.flowlist or {})
    if call then
      call(ret, channel_id)
    end
  end)
end

function MessageCenterDataMgr:RequestChannelMsgDetail(channel_id, idList, call)
  if #idList <= 0 then
    return
  end
  local jsonStr, encode_jsonStr = self:ToJsonEnCode(idList)
  local reqParams = {
    act = "fetch_msgbyids",
    channelid = channel_id,
    idlist = encode_jsonStr
  }
  LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-channelId=", channel_id, ",msgIdList=", idList, ",[RequestChannelMsgDetail]\232\175\183\230\177\130\232\175\166\230\131\133", gDebugTraceback())
  self:RequestHttp(reqParams, false, function(ret)
    LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-channelId=", channel_id, ",[RequestChannelMsgDetail]\232\175\183\230\177\130\232\175\166\230\131\133resp=", ret)
    self:MergeMsgDetails(channel_id, ret.data and ret.data.msglist or {})
    self:LocalCompare(channel_id, idList, ret.data and ret.data.msglist or {})
    SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_MsgDetalList_Refresh", MNSandbox.SandboxContext():SetData_Number("channelId", channel_id))
    if call then
      call(ret, channel_id)
    end
  end)
end

function MessageCenterDataMgr:RequestMailAttachments(channel_id, ids, call, userdata)
  local jsonStr, encode_jsonStr = self:ToJsonEnCode(ids)
  local reqParams = {
    act = "take_attachments",
    channelid = channel_id,
    ids = encode_jsonStr
  }
  self:RequestHttp(reqParams, false, nil, function(ret, data)
    for i, v in ipairs(ids or {}) do
      self:SetMailTakeState(channel_id, v, 3)
    end
    self:DispatcherEventUpdateTabs()
    if call then
      call(ret, data)
    end
  end, userdata)
end

function MessageCenterDataMgr:RequestMailRead(channel_id, ids, call)
  local jsonStr, encode_jsonStr = self:ToJsonEnCode(ids)
  local reqParams = {
    act = "read_message",
    channelid = channel_id,
    ids = encode_jsonStr
  }
  self:RequestHttp(reqParams, false, function(ret)
    for i, v in ipairs(ids or {}) do
      self:SetMailTakeState(channel_id, v, 1)
    end
    self:DispatcherEventUpdateTabs()
    if call then
      call(ret)
    end
  end)
end

function MessageCenterDataMgr:RequestUserInfo(count)
  local uins = self:GetRequestUins(count or 10)
  if #uins <= 0 then
    return
  end
  local uinlist = table.concat(uins, ",")
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
  ns_http.func.rpc(url, function(ret)
    self:MergeUserinfo(ret)
  end)
end

function MessageCenterDataMgr:RequestMapInfo(count)
  local mapids = self:GetRequestMaps(count or 10)
  if #mapids <= 0 then
    return
  end
  ReqMapInfo(mapids, function(maps)
    self:MergeMapsinfo(maps)
  end)
end

function MessageCenterDataMgr:ReportEvent(card_id, comp_id, event_code, extend)
  local scene_id = 30
  standReportEvent(scene_id, card_id, comp_id, event_code, extend)
end

function MessageCenterDataMgr:convertTime(time)
  local now = getServerTime()
  local sub = now - time
  local tDivline = {
    sec = 1,
    min = 60,
    hour = 3600,
    day = 86400,
    month = 2592000
  }
  local showStr = ""
  if sub <= tDivline.min then
    showStr = GetS(41177)
  elseif sub <= tDivline.hour then
    showStr = GetS(41178, math.floor(sub / tDivline.min))
  elseif sub <= tDivline.day then
    showStr = GetS(41179, math.floor(sub / tDivline.hour))
  elseif sub <= tDivline.month then
    showStr = GetS(41180, math.floor(sub / tDivline.day))
  else
    showStr = os.date("%Y-%m-%d %H:%M", time)
  end
  showStr = tostring(showStr)
  return showStr
end

function MessageCenterDataMgr:SetMapThumb(mapInfo, call)
  local thumbType, thumbPath = GetMapThumbnailPath(mapInfo)
  local path
  if thumbType == 0 then
    path = thumbPath
    if call then
      call(thumbPath or "ui/snap_empty.png")
    end
  elseif thumbPath then
    path = self:SetUrlTexture(thumbPath, call)
  end
  return path or "ui/snap_empty.png"
end

function MessageCenterDataMgr:SetUrlTexture(url, call)
  if "string" == type(url) and 0 < #url and string.find(url, "http") then
    local fileName = getHttpUrlLastPart(url) .. "_"
    local filePath = g_photo_root .. fileName
    if gFunc_isFileExist(filePath) then
      if call then
        call(filePath)
      end
      return filePath
    else
      self:LoadUrlTexture(url, fileName, call)
      return nil
    end
  end
end

function MessageCenterDataMgr:LoadUrlTexture(url, fileName, call)
  if "string" == type(url) and 0 < #url then
    local filePath = g_photo_root .. fileName
    ns_http.func.downloadPng(url, filePath, nil, nil, function()
      local fsize = gFunc_getStdioFileSize(filePath) / 1000
      if 0 < fsize and call then
        self:SetUrlTexture(url, call)
      end
    end)
  end
end

function MessageCenterDataMgr:LocalCompare(channel_id, reqList, retList)
  channel_id = tostring(channel_id)
  for i, v in ipairs(reqList or {}) do
    local sid = tostring(v)
    if not retList[sid] then
      self:RemoveChannelMsgItem(channel_id, {sid})
      if self.msgList[channel_id] and self.msgList[channel_id].msg_ids then
        self.msgList[channel_id].msg_ids[sid] = nil
      end
    end
  end
  self:DispatcherEventUpdateTabs()
  UpdateMiniLobbyFrameMailRedTag()
end

function MessageCenterDataMgr:OnUpdateRedDot(channelId)
  local TAG = "\233\130\174\228\187\182-"
  local channelName = channelNameDict[tostring(channelId)].desc
  local dataType = NewRedDotConst.E_DataType["MsgCenterC" .. channelId]
  local msgDetailList = self:GetChannelMsgData(channelId)
  local msgList = msgDetailList and msgDetailList.msg_ids
  if msgList then
    LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\232\175\166\230\131\133-\231\186\162\231\130\185\233\135\141\231\189\174-channelId=", channelId)
    NewRedDotMgr:CancelRedDot(dataType)
    for msgId, info in pairs(msgList) do
      local status = self:GetChannelMsgStatus(channelId, msgId)
      local redDotKey = tostring(msgId)
      LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\232\175\166\230\131\133-channelId=", channelId, channelName, ",msgId=", msgId, ",\231\138\182\230\128\129=", readStateDict[tostring(status)], ",status=", status)
      NewRedDotMgr:UpdateRedDotItem(dataType, redDotKey, status == 0 and 1 or 0)
    end
    NewRedDotMgr:RefreshRedDot(dataType)
  end
end

function MessageCenterDataMgr:RefreshRedDotFromFile()
  local isOK, nativeData = self:ReadFile()
  if not isOK or not nativeData then
    LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\229\136\157\229\167\139\229\140\150-\230\156\172\229\156\176\230\151\160\230\149\176\230\141\174")
    return
  end
  for channelId, channelMsgData in pairs(nativeData) do
    self:OnUpdateRedDot(channelId)
  end
end

function MessageCenterDataMgr:RefreshRedDot()
  if self.handler then
    self.handler = nil
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "MessageCenter_MsgDetalList_Refresh", self.handler)
  end
  SandboxLua.eventDispatcher:CreateEvent(nil, "MessageCenter_MsgDetalList_Refresh")
  self.handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, "MessageCenter_MsgDetalList_Refresh", function(context)
    local total = 0
    local msgCount = GetInst("MessageCenterDataMgr"):GetMsgTabUnReadCount(false)
    local newMsgCount = GetInst("MessageCenterDataMgr"):GetMsgTabNewsCount(false)
    total = total + msgCount + newMsgCount
    LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\232\175\166\230\131\133-total=", total, ",msgCount=", msgCount, ",newMsgCount=", newMsgCount)
    local channelId = context:GetData_Number("channelId")
    GetInst("MessageCenterDataMgr"):OnUpdateRedDot(channelId)
  end)
  threadpool:work(function()
    GetInst("MessageCenterDataMgr"):RefreshRedDotFromFile()
    GetInst("MessageCenterDataMgr"):RequestTabMsgNewsCount(nil, function(resp)
      if not resp or type(resp) ~= "table" then
        return
      end
      if resp.ret ~= 0 then
        return
      end
      for channelId, msgCnt in pairs(resp.data) do
        if channelNameDict[tostring(channelId)] then
          local channelName = channelNameDict[tostring(channelId)].desc
          if 0 < msgCnt then
            LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-channelId=", channelId, channelName, ",\230\150\176\230\149\176\230\141\174-req")
            GetInst("MessageCenterDataMgr"):RequestChannelMsgIDList(channelId, function(resp1, channelId)
              LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-channelId=", channelId, channelName, ",\230\150\176\230\149\176\230\141\174-resp=", #resp1.data.flowlist)
            end)
          else
            LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-channelId=", channelId, channelName, ",\229\142\134\229\143\178\230\149\176\230\141\174-req")
            GetInst("MessageCenterDataMgr"):RequestChannelHistoryMsgIDList(channelId, getServerTime(), function(resp2, channelId)
              LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-channelId=", channelId, channelName, ",\229\142\134\229\143\178\230\149\176\230\141\174-resp=", #resp2.data.flowlist)
            end)
          end
        end
      end
    end)
  end)
end
