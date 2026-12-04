if not class then
  return
end
local BaseConfig = {
  syncranktime = 5,
  repeatcount = 3,
  repeattime = {
    2,
    3,
    4
  },
  cloudvartime = 4
}

function OnSaveCloudVarlib(uin)
  if GameVM.ScriptSupportListenMgr then
    return GameVM.ScriptSupportListenMgr:OnPlayerLeave(uin)
  end
  return false
end

return class.define("ScriptSupportListenMgr", {
  curdt = 0,
  spacedt = 1,
  constructor = function(self)
    self.canref = false
    self.refparam = {}
    self.events = {}
    self.curtime = 0
    self.graphicsfinsh = nil
    self.lastIndex = 1
    self.m_varrankdata = {}
    self.m_cloudvarid = {}
    self.m_syncloudpool = {
      synctime = 0,
      data = {}
    }
    self.m_PlayerUserDataCache = {}
  end,
  setGraphicsCheckFinshFunc = function(self, func)
    if type(func) == "function" then
      self.graphicsfinsh = func
    else
      self.graphicsfinsh = nil
    end
  end,
  ClearnAllLIsten = function(self, objid)
    self.events = {}
  end,
  addScriptListen = function(self, objid, reffunc, funcs, param)
    if not objid then
      return
    end
    
    local function insertobj(obj)
      for i = 1, #self.events do
        if obj.graphid == self.events[i].graphid then
          self.events[i] = obj
          return
        end
      end
      table.insert(self.events, obj)
    end
    
    local tmpParam = type(param) == "table" and copy_table(param) or param
    if type(funcs) == "function" then
      local tab = {}
      tab.func = funcs
      tab.param = tmpParam
      tab.lastTick = self.curtime
      tab.CurVal = nil
      tab.reffunc = reffunc
      local obj = {}
      table.insert(obj, tab)
      obj.reffunc = reffunc
      obj.graphid = objid
      insertobj(obj)
    elseif type(funcs) == "table" then
      local istrue = false
      local tick = self.curtime
      local obj = {}
      obj.reffunc = reffunc
      obj.graphid = objid
      for k, v in pairs(funcs) do
        if type(v) == "function" then
          istrue = true
          local tab = {}
          tab.func = v
          tab.param = tmpParam
          tab.lastTick = tick
          tab.CurVal = nil
          table.insert(obj, tab)
        else
          local tab = {}
          tab.func = nil
          tab.param = nil
          tab.lastTick = tick
          tab.CurVal = v
          table.insert(obj, tab)
        end
      end
      if istrue then
        insertobj(obj)
      end
    end
  end,
  removeListenObjs = function(self, objids)
    local result = {}
    for match in (objids .. "|"):gmatch("(.-)|") do
      table.insert(result, match)
    end
    for i = 1, #result do
      local id = tonumber(result[i])
      if id then
        for i = #self.events, 1, -1 do
          if id == self.events[i].graphid then
            table.remove(self.events, i)
            break
          end
        end
      end
    end
  end,
  Tick = function(self)
    self.curtime = self.curtime + 1
    if self.curtime % 2 ~= 0 then
      return
    end
    if self.curtime > 999999999 then
      self.curtime = 0
    end
    local curtime = g_curtime
    if next(self.m_syncloudpool.data) then
      if curtime - self.m_syncloudpool.synctime > BaseConfig.cloudvartime then
        ScriptGameLogic:SnycAllPlayerVarLib(self.m_syncloudpool.data)
        self.m_syncloudpool.data = {}
      end
    else
      self.m_syncloudpool.synctime = curtime
    end
    self:UpLoadRankData(curtime)
    if next(self.events) == nil then
      return
    end
    local maxlen = #self.events
    if maxlen <= self.lastIndex then
      self.lastIndex = 1
    end
    if #self.events > 500 then
      maxlen = self.lastIndex + 500
    end
    curtime = self.curtime
    local ref = false
    for i = self.lastIndex, maxlen do
      local value = self.events[i]
      if value then
        self.canref = false
        self.refparam = {}
        for i = 1, #value do
          if value[i].func and (not (not (curtime - value[i].lastTick > 7) and value[i].CurVal) or self.curtime == 0) then
            value[i].lastTick = curtime
            local val = value[i].func(value[i].param)
            table.insert(self.refparam, val)
            if val and (not value[i].CurVal or value[i].CurVal ~= val) then
              value[i].CurVal = val
              self.canref = true
            end
          else
            table.insert(self.refparam, value[i].CurVal)
          end
        end
        if self.canref and value.reffunc then
          ref = true
          value.reffunc(value.graphid, self.refparam)
        end
      end
      self.lastIndex = self.lastIndex + 1
    end
    if ref and self.graphicsfinsh then
      self.graphicsfinsh()
    end
  end,
  addChangeVarCount = function(self, info, playerid)
    if type(info) == "table" and playerid then
      if info.scope == 2 and info.iscloud == true then
        if not self.m_syncloudpool.data[playerid] then
          self.m_syncloudpool.data[playerid] = {
            userdata = {},
            cloudvar = false
          }
        end
        self.m_syncloudpool.data[playerid].cloudvar = true
        if info.vartype == SSClassVar.VARTYPE.NUMBER then
          local key = tostring(info.id)
          if not self.m_varrankdata[key] then
            local info = RankSetData:GetRankInfoByVarid(key)
            if info then
              self.m_varrankdata[key] = {
                data = {},
                syncpool = {},
                retcount = 0,
                synctime = 0,
                sorttype = info.sorttype
              }
            else
              return
            end
          end
          self.m_varrankdata[key].data[playerid] = info.val[playerid].data.value
        end
      end
    elseif type(info) == "number" and not playerid then
      if not self.m_cloudvarid[info] then
        local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns("")
        if SSLibVar then
          local varinfo, uin = SSLibVar:GetGroupCloudVarInfo(info)
          if varinfo then
            self.m_cloudvarid[info] = {
              scope = varinfo.scope,
              iscloud = varinfo.iscloud,
              playerid = uin or 0
            }
          end
        end
      end
      if self.m_cloudvarid[info] and self.m_cloudvarid[info].iscloud == true and self.m_cloudvarid[info].scope == 2 then
        local uin = self.m_cloudvarid[info].playerid
        if not self.m_syncloudpool.data[uin] then
          self.m_syncloudpool.data[uin] = {
            userdata = {},
            cloudvar = false
          }
        end
        self.m_syncloudpool.data[uin].cloudvar = true
      end
    end
  end,
  RankSyncCallBack = function(self, code, rankname)
    if not self.m_varrankdata[rankname] then
      return
    end
    if code == 0 then
      for ix, v in pairs(self.m_varrankdata[rankname].syncpool) do
        local uin, value = v.uin, v.value
        if self.m_varrankdata[rankname].data and self.m_varrankdata[rankname].data[uin] and self.m_varrankdata[rankname].data[uin] == value then
          self.m_varrankdata[rankname].data[uin] = nil
        end
      end
      self.m_varrankdata[rankname].retcount = 0
      self.m_varrankdata[rankname].syncpool = {}
    else
    end
  end,
  UpLoadRankData = function(self, curtime, bforce)
    for k, v in pairs(self.m_varrankdata) do
      if (not (not (curtime - v.synctime > BaseConfig.syncranktime) or next(v.syncpool)) or bforce) and next(v.data) then
        self.m_varrankdata[k].synctime = curtime
        self.m_varrankdata[k].syncpool = {}
        self.m_varrankdata[k].retcount = 1
        for i, j in pairs(v.data) do
          table.insert(self.m_varrankdata[k].syncpool, {uin = i, value = j})
        end
        if GameVmSeversList.TriggerHttp then
          local sorte = 0
          if v.sorttype == MakRankSortType.Up then
            sorte = 1
          end
          GameVmSeversList.TriggerHttp:BuiltinRank_SetRankData(tostring(k), sorte, self.m_varrankdata[k].syncpool, function(code, rankname)
            if GameVM.ScriptSupportListenMgr then
              GameVM.ScriptSupportListenMgr:RankSyncCallBack(code, rankname)
            end
          end)
        end
      elseif next(v.syncpool) then
        if v.retcount <= BaseConfig.repeatcount then
          if curtime - v.synctime > BaseConfig.repeattime[v.retcount] then
            self.m_varrankdata[k].synctime = curtime
            self.m_varrankdata[k].retcount = self.m_varrankdata[k].retcount + 1
            if GameVmSeversList.TriggerHttp then
              local sorte = 0
              if v.sorttype == MakRankSortType.Up then
                sorte = 1
              end
              GameVmSeversList.TriggerHttp:BuiltinRank_SetRankData(tostring(k), sorte, self.m_varrankdata[k].syncpool, function(code, rankname)
                if GameVM.ScriptSupportListenMgr then
                  GameVM.ScriptSupportListenMgr:RankSyncCallBack(code, rankname)
                end
              end)
            end
          end
        else
          self.m_varrankdata[k].retcount = 0
          self.m_varrankdata[k].syncpool = {}
          self.m_varrankdata[k].synctime = curtime
        end
      elseif not next(v.data) then
        self.m_varrankdata[k].synctime = curtime
      end
    end
  end,
  OnLeaveWorld = function(self)
    self.m_PlayerUserData = {}
    self:UpLoadRankData(os.time(), true)
  end,
  OnPlayerLeave = function(self, uin)
    if uin then
      if uin ~= 0 and self.m_syncloudpool.data[uin] then
        local info = {
          uin = self.m_syncloudpool.data[uin]
        }
        ScriptGameLogic:SnycAllPlayerVarLib(info)
        self:ClearPlayerUserdataCaChe(uin)
        self.m_syncloudpool.data[uin] = nil
        return true
      elseif next(self.m_syncloudpool.data) then
        ScriptGameLogic:SnycAllPlayerVarLib(self.m_syncloudpool.data)
        self.m_syncloudpool.data = {}
        self:ClearPlayerUserdataCaChe(uin)
        return true
      end
    end
    return false
  end,
  SetPlayerUserDataCache = function(self, playerid, key, value)
    if not self.m_PlayerUserDataCache[playerid] then
      self.m_PlayerUserDataCache[playerid] = {}
    end
    if value == nil then
      local ok, player = _G.GameVmSeversList.player:getPlayerByUin(playerid)
      if not player then
        return ErrorCode.FAILED
      end
      player:removeUserData(key)
      self.m_PlayerUserDataCache[playerid][key] = nil
      if not self.m_syncloudpool.data[playerid] then
        self.m_syncloudpool.data[playerid] = {
          userdata = {},
          cloudvar = false
        }
      end
      self.m_syncloudpool.data[playerid].userdata[key] = 1
    else
      self.m_PlayerUserDataCache[playerid][key] = value
      if not self.m_syncloudpool.data[playerid] then
        self.m_syncloudpool.data[playerid] = {
          userdata = {},
          cloudvar = false
        }
      end
      self.m_syncloudpool.data[playerid].userdata[key] = 1
    end
    return ErrorCode.OK
  end,
  GetPlayerUserDataCache = function(self, playerid, key)
    if not self.m_PlayerUserDataCache[playerid] or self.m_PlayerUserDataCache[playerid][key] == nil then
      local ok, player = _G.GameVmSeversList.player:getPlayerByUin(playerid)
      if player then
        local tsstr = player:getUserData(key)
        if tsstr ~= "" then
          local value = ScriptGameLogic:DncodeData(tsstr)
          if not self.m_PlayerUserDataCache[playerid] then
            self.m_PlayerUserDataCache[playerid] = {}
          end
          self.m_PlayerUserDataCache[playerid][key] = value
          return ErrorCode.OK, value
        end
      end
    else
      return ErrorCode.OK, self.m_PlayerUserDataCache[playerid][key]
    end
    return ErrorCode.FAILED
  end,
  HasPlayerUserData = function(self, playerid, key)
    if not self.m_PlayerUserDataCache[playerid] or self.m_PlayerUserDataCache[playerid][key] == nil then
      local ok, player = _G.GameVmSeversList.player:getPlayerByUin(playerid)
      if player then
        return player:hasUserData(key) and ErrorCode.OK or ErrorCode.FAILED
      end
    else
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  ClearPlayerUserdataCaChe = function(self, uin)
    if self.m_PlayerUserDataCache[uin] then
      self.m_PlayerUserDataCache[uin] = nil
    end
  end
}, class.Base)
