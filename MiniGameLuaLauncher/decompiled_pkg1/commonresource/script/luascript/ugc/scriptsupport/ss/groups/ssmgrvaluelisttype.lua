if not SSDataClassBase then
  assert(false)
  return
end
if not SSMgrClassBase then
  assert(false)
  return
end
local REQSTATUS = {
  READY = 0,
  REQ = 1,
  FINISH = 2
}
local REQTYPE = {
  VALUE = 1,
  RANK = 2,
  INDEXAREA = 3,
  VALUESAREA = 4
}
local DHS_OP_ERR = {
  OP_QPM_NOLIST = -1,
  OP_SUCCESS = 0,
  OP_KEY_DATA_LEN = 1,
  OP_CD_LMT = 2,
  OP_QPM_LMT = 3,
  OP_KEY_FAIELD_CANT_SET = 6
}
local DataConfig = {
  InvalidTime = 15,
  automaticAnysc = 5,
  resettime = {
    [DHS_OP_ERR.OP_CD_LMT] = {6, 6},
    [DHS_OP_ERR.OP_QPM_LMT] = {
      1,
      2,
      3
    }
  },
  resetcount = {
    [DHS_OP_ERR.OP_CD_LMT] = 2,
    [DHS_OP_ERR.OP_QPM_LMT] = 3
  },
  regettime = {3, 4},
  regetcount = 2,
  synctime = 60,
  keymaxlen = 50,
  setValueMax = 9223372036854775807
}
local REQ_OP_ERR = {
  OP_SUCCESS = 0,
  OP_FAIL = 1,
  OP_NODATA = 2
}
_G.SSMgrValueListType = SSMgrClassBase:Class()
SSMgrValueListType.__index = SSMgrValueListType
SSMgrValueListType.MaxGroupPos = 100000
SSMgrValueListType.datapool = nil

function SSMgrValueListType:Instance()
  local ins = SSMgrClassBase.Instance(self)
  return ins
end

local function IsQuickUpRentRoom()
  if ns_SRR and ns_SRR.cloud_mode == 1 then
    return true
  end
  return false
end

function SSMgrValueListType:InitData()
  self.datapool = {}
  self.setAnysc = {}
  self.getAnysc = {}
  self.m_curtime = {}
  self.m_ixranklinst = {}
  self.m_keyranklinst = {}
  self.m_isQuickRoom = IsQuickUpRentRoom()
  SSMgrClassBase.InitData(self)
  self.m_localsort = true
  self.m_automicpool = {}
  self.m_ssjson = loadwwwcache("ugc/scriptsupport/ss/groups/SSJson")
end

function SSMgrValueListType:Clean()
  SSMgrClassBase.Clean(self)
  self.datapool = {}
  self.setAnysc = {}
  self.getAnysc = {}
  self.m_curtime = {}
  self.m_ixranklinst = {}
  self.m_keyranklinst = {}
  self.m_automicpool = {}
end

local VARTYPE = {
  BOOLREN = 1,
  STRING = 2,
  TABLE = 3,
  NUMBER = 4
}

function SSMgrValueListType:__table2json(value)
  if self.m_ssjson then
    local ret, str = pcall(self.m_ssjson.encode2, self.m_ssjson, value, nil, {testArray = true, testChar = "@&"})
    if ret then
      return str
    end
  end
  return table2json(value)
end

function SSMgrValueListType:__json2table(jsonstr)
  if self.m_ssjson then
    local ret2, tt2 = pcall(self.m_ssjson.decode, self.m_ssjson, jsonstr, nil, {testChar = "@&"})
    if ret2 then
      return tt2
    end
  end
  return json2table(jsonstr)
end

function SSMgrValueListType:OgrinValue2String(type, value)
  local str = ""
  if type == "table" then
    return str .. VARTYPE.TABLE .. "&" .. self:__table2json(value)
  elseif type == "boolean" then
    return str .. VARTYPE.BOOLREN .. "&" .. (value and 1 or 0)
  elseif type == "string" then
    return str .. VARTYPE.STRING .. "&" .. value
  elseif type == "number" then
    return str .. VARTYPE.NUMBER .. "&" .. value
  else
    print("OgrinValue2String \230\149\176\230\141\174\231\177\187\229\158\139\233\148\153\232\175\175 ", type, value)
    return ""
  end
  return value
end

function SSMgrValueListType:OgrinString2Value(value)
  if type(value) == "string" and string.sub(value, 2, 2) == "&" then
    local itype = tonumber(string.sub(value, 1, 1))
    value = string.sub(value, 3)
    if itype == VARTYPE.STRING then
      return value
    elseif itype == VARTYPE.BOOLREN then
      value = tonumber(value)
      return value == 1
    elseif itype == VARTYPE.TABLE then
      return self:__json2table(value)
    elseif itype == VARTYPE.NUMBER then
      return tonumber(value)
    else
      print("error OgrinString2Value ", value)
    end
  end
  return value
end

function SSMgrValueListType:ReceiveFromSever(code, libvarid, key, value, index, asd)
  local ix1, ix2 = string.find(libvarid, ":global")
  if ix1 then
    libvarid = string.sub(libvarid, 1, ix1 - 1)
  end
  if key == nil or key == "" then
    code = REQ_OP_ERR.OP_NODATA
  end
  if code == REQ_OP_ERR.OP_SUCCESS and libvarid then
    local tkey = libvarid .. "&" .. key
    if self.getAnysc[tkey] then
      self.getAnysc[tkey].status = REQSTATUS.FINISH
      self.getAnysc[tkey].code = code
    end
    local curtime = os.time()
    if libvarid and self.datapool[libvarid] and value ~= nil then
      local groupinfo = self.datapool[libvarid]
      if groupinfo then
        groupinfo.data[key] = {
          value = self:OgrinString2Value(value),
          curtime = curtime
        }
        if groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA and index and asd ~= nil then
          if not groupinfo.sortret then
            groupinfo.sortret = {}
          end
          if asd == false then
            index = -index
          end
          groupinfo.sortret[index] = key
          if self.getAnysc[tkey] then
            self.getAnysc[tkey].index = index
          end
          self.m_ixranklinst[libvarid] = self.m_ixranklinst[libvarid] or {}
          self.m_ixranklinst[libvarid][key] = {value = index, curtime = curtime}
          local savekey = tostring(libvarid) .. "/" .. index
          self.m_keyranklinst[libvarid] = self.m_keyranklinst[libvarid] or {}
          self.m_keyranklinst[libvarid][savekey] = {value = key, curtime = curtime}
          if self.getAnysc[savekey] then
            self.getAnysc[savekey].status = REQSTATUS.FINISH
            self.getAnysc[savekey].index = index
            self.getAnysc[savekey].code = code
          end
        end
      end
    end
  elseif code == REQ_OP_ERR.OP_FAIL then
    if type(key) == "number" then
      index = key
      asd = value
      key = nil
    end
    if key then
      key = libvarid .. "&" .. key
      if self.getAnysc[key] then
        self.getAnysc[key].status = REQSTATUS.REQ
      end
    end
    if index then
      if asd == false then
        index = -index
      end
      key = libvarid .. "/" .. index
      if self.getAnysc[key] then
        self.getAnysc[key].status = REQSTATUS.REQ
      end
    end
  else
    if type(key) == "number" then
      index = key
      asd = value
      key = nil
    end
    if key then
      key = libvarid .. "&" .. key
      if self.getAnysc[key] then
        self.getAnysc[key].status = REQSTATUS.FINISH
        self.getAnysc[key].code = code
      end
    end
    if index then
      if asd == false then
        index = -index
      end
      key = libvarid .. "/" .. index
      if self.getAnysc[key] then
        self.getAnysc[key].status = REQSTATUS.FINISH
        self.getAnysc[key].code = code
      end
    end
  end
end

function SSMgrValueListType:ReceiveValuesFromSever(code, libvarid, icount, bascending, keys, values, min, max)
  local ix1, ix2 = string.find(libvarid, ":global")
  if ix1 then
    libvarid = string.sub(libvarid, 1, ix1 - 1)
  end
  local key = ""
  if bascending then
    key = libvarid .. "^" .. icount
  else
    key = libvarid .. "^" .. -icount
  end
  if min and max then
    key = key .. "^" .. min .. "^" .. max
  elseif type(keys) == "number" and type(values) == "number" then
    key = key .. "^" .. keys .. "^" .. values
  end
  if code == REQ_OP_ERR.OP_SUCCESS then
    if libvarid and self.datapool[libvarid] then
      local ok1, jkeys = pcall(JSON.decode, JSON, keys)
      local ok2, jvalues = pcall(JSON.decode, JSON, values)
      local ret = {}
      if ok1 and ok2 then
        for i = 1, #jkeys do
          if jkeys[i].key and jkeys[i].key ~= "" then
            table.insert(ret, {
              k = jkeys[i].key,
              v = tonumber(jvalues[i]),
              nick = jkeys[i].nk
            })
          else
            table.insert(ret, {
              k = jkeys[i],
              v = tonumber(jvalues[i]),
              nick = jkeys[i].nk
            })
          end
        end
      end
      if self.getAnysc[key] then
        self.getAnysc[key].reqret = ret
        self.getAnysc[key].status = REQSTATUS.FINISH
        self.getAnysc[key].code = code
      end
    end
  elseif code == REQ_OP_ERR.OP_FAIL then
    if self.getAnysc[key] then
      self.getAnysc[key].status = REQSTATUS.REQ
    end
  elseif self.getAnysc[key] then
    self.getAnysc[key].status = REQSTATUS.FINISH
    self.getAnysc[key].code = code
  end
end

function SSMgrValueListType:__syncsuccessful(code)
  if code == DHS_OP_ERR.OP_CD_LMT or code == DHS_OP_ERR.OP_QPM_LMT then
    return false
  end
  return true
end

function SSMgrValueListType:SnycDataToSever(key, curtime)
  local data = self.setAnysc[key]
  if key and data then
    local reqcount = data.reqcount
    local reqtype = data.reqtype
    if reqcount and reqtype and (reqcount > DataConfig.resetcount[reqtype] or not DataConfig.resettime[reqtype][reqcount]) then
      self.setAnysc[key] = nil
      return
    end
    if data.reqtime and reqcount and curtime - data.reqtime < DataConfig.resettime[reqtype][reqcount] then
      return
    end
    self.setAnysc[key].status = REQSTATUS.REQ
    local otype = data.sorttype or -1
    local valtype = type(data.value)
    if valtype == "nil" and TriggerScriptMgr:GetSingletonPtr().RemoveCloudValue then
      local ret = TriggerScriptMgr:GetSingletonPtr():RemoveCloudValue(otype, data.libvarid, data.key)
      if self:__syncsuccessful(ret) then
        self.setAnysc[key] = nil
        return 0
      else
        self.setAnysc[key].reqtime = curtime
        self.setAnysc[key].reqtype = ret
        self.setAnysc[key].reqcount = self.setAnysc[key].reqcount or 0
        self.setAnysc[key].reqcount = self.setAnysc[key].reqcount + 1
      end
    elseif valtype == "number" and data.type == SSClassVar.VARTYPE.SORTDATA and TriggerScriptMgr:GetSingletonPtr().SetCloudIntValue then
      local ret = TriggerScriptMgr:GetSingletonPtr():SetCloudIntValue(otype, data.libvarid, data.key, data.value)
      if self:__syncsuccessful(ret) then
        self.setAnysc[key] = nil
        return 0
      else
        self.setAnysc[key].reqtime = curtime
        self.setAnysc[key].reqtype = ret
        self.setAnysc[key].reqcount = self.setAnysc[key].reqcount or 0
        self.setAnysc[key].reqcount = self.setAnysc[key].reqcount + 1
      end
    elseif (valtype == "boolean" or valtype == "string" or valtype == "table" or valtype == "number") and TriggerScriptMgr:GetSingletonPtr().SetCloudStringValue then
      local ret = TriggerScriptMgr:GetSingletonPtr():SetCloudStringValue(otype, data.libvarid, data.key, self:OgrinValue2String(valtype, data.value))
      if self:__syncsuccessful(ret) then
        self.setAnysc[key] = nil
        return 0
      else
        self.setAnysc[key].reqtime = curtime
        self.setAnysc[key].reqtype = ret
        self.setAnysc[key].reqcount = self.setAnysc[key].reqcount or 0
        self.setAnysc[key].reqcount = self.setAnysc[key].reqcount + 1
      end
    end
  end
end

function SSMgrValueListType:GetDataFromSever(key, curtime)
  local data = self.getAnysc[key]
  if data then
    if data.reqcount and data.reqcount > DataConfig.regetcount then
      self.getAnysc[key].status = REQSTATUS.FINISH
      self.getAnysc[key].code = REQ_OP_ERR.OP_FAIL
      return
    end
    if data.reqtime and data.reqcount and curtime - data.reqtime < DataConfig.regettime[data.reqcount] then
      return
    end
    self.getAnysc[key].status = REQSTATUS.REQ
    if data.reqtype == REQTYPE.RANK and data.index then
      if TriggerScriptMgr:GetSingletonPtr().GetCloudIndexValue then
        local type = data.sorttype or 1
        self.getAnysc[key].reqtime = curtime
        self.getAnysc[key].reqcount = self.getAnysc[key].reqcount or 0
        self.getAnysc[key].reqcount = self.getAnysc[key].reqcount + 1
        local index = data.index
        local ascending = true
        if 0 < index then
          ascending = true
        end
        if index < 0 then
          index = -index
          ascending = false
        end
        local ret = TriggerScriptMgr:GetSingletonPtr():GetCloudIndexValue(type, tostring(data.libvarid), index, ascending)
        if ret ~= DHS_OP_ERR.OP_SUCCESS and ret ~= DHS_OP_ERR.OP_QPM_LMT then
          self.getAnysc[key].status = REQSTATUS.FINISH
          self.getAnysc[key].code = REQ_OP_ERR.OP_FAIL
        end
      end
    elseif data.reqtype == REQTYPE.VALUE then
      local type = data.sorttype or -1
      if TriggerScriptMgr:GetSingletonPtr().GetCloudValue then
        self.getAnysc[key].reqtime = curtime
        self.getAnysc[key].reqcount = self.getAnysc[key].reqcount or 0
        self.getAnysc[key].reqcount = self.getAnysc[key].reqcount + 1
        local tbkeys = utils.split(key, "&")
        local ret = TriggerScriptMgr:GetSingletonPtr():GetCloudValue(type, tostring(data.libvarid), tbkeys[2])
        if ret ~= DHS_OP_ERR.OP_SUCCESS and ret ~= DHS_OP_ERR.OP_QPM_LMT then
          self.getAnysc[key].status = REQSTATUS.FINISH
          self.getAnysc[key].code = REQ_OP_ERR.OP_FAIL
        end
      end
    elseif data.reqtype == REQTYPE.INDEXAREA then
      if TriggerScriptMgr:GetSingletonPtr().getIndexArea then
        self.getAnysc[key].reqtime = curtime
        self.getAnysc[key].reqcount = self.getAnysc[key].reqcount or 0
        self.getAnysc[key].reqcount = self.getAnysc[key].reqcount + 1
        local ret = TriggerScriptMgr:GetSingletonPtr():getIndexArea(data.sorttype, tostring(data.libvarid), data.ascending, data.icount)
        if ret ~= DHS_OP_ERR.OP_SUCCESS and ret ~= DHS_OP_ERR.OP_QPM_LMT then
          self.getAnysc[key].status = REQSTATUS.FINISH
          self.getAnysc[key].code = REQ_OP_ERR.OP_FAIL
        end
      end
    elseif data.reqtype == REQTYPE.VALUESAREA and TriggerScriptMgr:GetSingletonPtr().getValueArea then
      self.getAnysc[key].reqtime = curtime
      self.getAnysc[key].reqcount = self.getAnysc[key].reqcount or 0
      self.getAnysc[key].reqcount = self.getAnysc[key].reqcount + 1
      local ret = TriggerScriptMgr:GetSingletonPtr():getValueArea(data.sorttype, tostring(data.libvarid), data.ascending, data.icount, data.minvalue, data.maxvalue)
      if ret ~= DHS_OP_ERR.OP_SUCCESS and ret ~= DHS_OP_ERR.OP_QPM_LMT then
        self.getAnysc[key].status = REQSTATUS.FINISH
        self.getAnysc[key].code = REQ_OP_ERR.OP_FAIL
      end
    end
  end
end

function SSMgrValueListType:AnsycValue2Script(callbacks, value, key, index, skey, code, returncode)
  local name, eventparams
  local ix1, ix2 = string.find(key, "&")
  if ix1 then
    key = string.sub(key, ix1 + 1) or ""
  else
    ix1, ix2 = string.find(key, "/")
    if ix1 then
      key = tonumber(string.sub(key, ix1 + 1) or "")
      if value == nil then
        index = key
        key = ""
      end
    end
  end
  if skey and key then
    key = key .. "." .. skey
  end
  if index and index < 0 then
    index = -index
  end
  if type(callbacks) == "string" and GameVM and GameVM.Task then
    name = callbacks
    if returncode then
      GameVM.Task:receive(name, code, key, value, index)
    elseif index ~= nil then
      GameVM.Task:receive(name, value ~= nil and true or false, key, value, index, code)
    else
      GameVM.Task:receive(name, value ~= nil and true or false, key, value, code)
    end
  elseif type(callbacks) == "table" and callbacks.name and GameVM and GameVM.Trigger then
    name = callbacks.name
    eventparams = copy_table(callbacks.params.def)
    eventparams.EventExeResult = value ~= nil and true or false
    eventparams.EventADName = ""
    if value then
      local values = {
        value = value,
        key = key,
        index = index
      }
      eventparams.customdata = table2json(values)
    end
    ScriptSupport_TriggerEvent(name, eventparams)
  end
end

function SSMgrValueListType:AnsycValue2Scripts(key)
  if self.getAnysc[key] then
    local rekey, value, index
    local libvarid = self.getAnysc[key].libvarid
    if self.getAnysc[key].reqtype == 1 then
      rekey = key
      local ix1, ix2 = string.find(key, "&")
      if ix1 then
        rekey = string.sub(key, ix1 + 1) or ""
      end
      if self.m_ixranklinst[libvarid] and self.m_ixranklinst[libvarid][rekey] then
        index = self.m_ixranklinst[libvarid][rekey].value
      end
      if rekey and self.datapool[libvarid] and self.datapool[libvarid].data[rekey] and self.datapool[libvarid].data[rekey] then
        value = self.datapool[libvarid].data[rekey].value
      end
    else
      if self.m_keyranklinst[libvarid] and self.m_keyranklinst[libvarid][key] then
        rekey = self.m_keyranklinst[libvarid][key].value
      end
      if rekey then
        index = self.getAnysc[key].index
        if self.datapool[libvarid] and self.datapool[libvarid].data[rekey] and self.datapool[libvarid].data[rekey] then
          value = self.datapool[libvarid].data[rekey].value
        end
      end
    end
    for i, v in pairs(self.getAnysc[key].callbacks) do
      if not value then
        self:AnsycValue2Script(v, nil, key, nil, nil, self.getAnysc[key].code, self.getAnysc[key].bcode)
      elseif self.getAnysc[key].skey and self.getAnysc[key].skey[i] ~= "" and type(value) == "table" then
        local skey = self.getAnysc[key].skey[i]
        self:AnsycValue2Script(v, value[skey], rekey, index, skey, self.getAnysc[key].code, self.getAnysc[key].bcode)
      else
        self:AnsycValue2Script(v, value, rekey, index, nil, self.getAnysc[key].code, self.getAnysc[key].bcode)
      end
    end
  end
end

function SSMgrValueListType:AnsycAreaValues2Scripts(key)
  if self.getAnysc[key] then
    for i, v in pairs(self.getAnysc[key].callbacks) do
      if type(v) == "string" and GameVM and GameVM.Task then
        local value = self.getAnysc[key].reqret
        if self.getAnysc[key].bcode then
          GameVM.Task:receive(v, self.getAnysc[key].code, value)
        else
          GameVM.Task:receive(v, value ~= nil and true or false, value, self.getAnysc[key].code)
        end
      end
    end
  end
end

function SSMgrValueListType:Tick()
  local tim = os.time()
  self.m_curtime = tim
  local hasSetValue = false
  for k, v in pairs(self.setAnysc) do
    self:SnycDataToSever(k, tim)
    hasSetValue = true
    break
  end
  if not hasSetValue then
    for k, v in pairs(self.m_automicpool) do
      if tim - v.ctime > DataConfig.automaticAnysc then
        v.ctime = tim
        local reqtype = v.reqtype
        local reqcount = v.reqcount
        if reqcount and reqtype and reqcount > DataConfig.resetcount[reqtype] then
          self.m_automicpool[k] = nil
        end
        if TriggerScriptMgr:GetSingletonPtr().automaticBykey then
          local tbkeys = utils.split(k, "&")
          local ret = TriggerScriptMgr:GetSingletonPtr():automaticBykey(v.sorttype or 1, tbkeys[1], tbkeys[2], v.value)
          if self:__syncsuccessful(ret) then
            self.m_automicpool[k] = nil
            break
          end
          self.m_automicpool[k].reqtime = tim
          self.m_automicpool[k].reqtype = ret
          self.m_automicpool[k].reqcount = self.m_automicpool[k].reqcount or 0
          self.m_automicpool[k].reqcount = self.m_automicpool[k].reqcount + 1
          break
        end
      end
    end
  end
  local hasGetValue = false
  for key, val in pairs(self.getAnysc) do
    if not hasGetValue and (val.status == REQSTATUS.READY or val.status == REQSTATUS.REQ) then
      self:GetDataFromSever(key, tim)
      hasGetValue = true
    elseif val.status == REQSTATUS.FINISH then
      if val.reqtype == REQTYPE.RANK or val.reqtype == REQTYPE.VALUE then
        self:AnsycValue2Scripts(key)
      else
        self:AnsycAreaValues2Scripts(key)
      end
      self.getAnysc[key] = nil
    end
  end
end

function SSMgrValueListType:__SingleGetValueByKey(libvarid, key)
  if self.m_isQuickRoom then
    return 0, ""
  end
  local groupinfo = self.datapool[libvarid]
  if groupinfo and groupinfo.data[key] then
    local index = -1
    local value
    if groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA and groupinfo.sortret then
      for ix, v in pairs(groupinfo.sortret) do
        if v == key then
          index = ix
          break
        end
      end
      value = self:OgrinValue2String(type(groupinfo.data[key].value), groupinfo.data[key].value)
    else
      value = self:OgrinValue2String(type(groupinfo.data[key].value), groupinfo.data[key].value)
    end
    self:ReceiveFromSever(REQ_OP_ERR.OP_SUCCESS, libvarid, key, value, index, true)
    return 0, value
  else
    self:ReceiveFromSever(REQ_OP_ERR.OP_NODATA, libvarid, key)
  end
  return 0, ""
end

function SSMgrValueListType:__SingleGetValueByIndex(libvarid, index, ascending)
  if self.m_isQuickRoom then
    return 0
  end
  local groupinfo = self.datapool[libvarid]
  if groupinfo and groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA and 0 < index and groupinfo.sortret and index <= #groupinfo.sortret then
    local tx = index
    if ascending == false then
      tx = #groupinfo.sortret - tx + 1
    end
    local key = groupinfo.sortret[tx]
    if groupinfo.data[key] then
      local val = groupinfo.data[key].value
      if val then
        self:ReceiveFromSever(REQ_OP_ERR.OP_SUCCESS, libvarid, key, self:OgrinValue2String(type(val), val), index, ascending)
        return 0
      end
    end
  end
  self:ReceiveFromSever(REQ_OP_ERR.OP_NODATA, libvarid, index, ascending)
  return 0
end

function SSMgrValueListType:__SingleSortRankList(libvarid)
  if self.m_isQuickRoom then
    return 0
  end
  local groupinfo = self.datapool[libvarid]
  if groupinfo and groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA then
    local sortKeys = {}
    local allInfo = {}
    local sort = groupinfo.sorttype == 1
    for k, v in pairs(groupinfo.data) do
      table.insert(allInfo, {
        key = k,
        val = v.value
      })
    end
    table.sort(allInfo, function(a, b)
      if sort then
        return a.val < b.val
      else
        return a.val > b.val
      end
    end)
    for i, v in pairs(allInfo) do
      table.insert(sortKeys, v.key)
    end
    groupinfo.sortret = sortKeys
  end
  return 0
end

function SSMgrValueListType:__SingleRemoveKey(libvarid, key)
  if self.m_isQuickRoom then
    return 0
  end
  local groupinfo = self.datapool[libvarid]
  if groupinfo and groupinfo.data[key] then
    self.datapool[libvarid].data[key] = nil
  end
  self:__SingleSortRankList(libvarid)
  return 0
end

function SSMgrValueListType:__SingleAnsycValue(libvarid, key, value)
  if self.m_isQuickRoom then
    return 0
  end
  local groupinfo = self.datapool[libvarid]
  if groupinfo then
    if not groupinfo.data[key] then
      groupinfo.data[key] = {}
    end
    groupinfo.data[key].value = self:OgrinString2Value(value)
    if groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA then
      self:__SingleSortRankList(libvarid)
    end
  end
  return 0
end

function SSMgrValueListType:__automaticAnsycKey(libvarid, key, value)
  if self.m_isQuickRoom then
    return 0
  end
  local groupinfo = self.datapool[libvarid]
  if value and groupinfo and groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA then
    if not groupinfo.data[key] then
      groupinfo.data[key] = {
        value = 0,
        curtime = os.time()
      }
    end
    groupinfo.data[key].value = groupinfo.data[key].value + value
    self:__SingleSortRankList(libvarid)
  end
  return 0
end

function SSMgrValueListType:__cleardatalist(libvarid)
  if self.m_isQuickRoom then
    return 0
  end
  local groupinfo = self.datapool[libvarid]
  if groupinfo then
    self.datapool[libvarid].data = {}
    if self.datapool[libvarid].sortret then
      self.datapool[libvarid].sortret = nil
    end
  end
  return 0
end

function SSMgrValueListType:NewGroup(data, vartype)
  local newgroupid = data.ogrinid
  if self:NewGroupByGroupid(newgroupid, {}, vartype, data.sort) then
    return newgroupid
  end
end

function SSMgrValueListType:ReloadGroup(groupid, groupdata, vartype)
  if not groupid then
    print("SS ERROR! mgr objgroup, reload group, params is failed!", groupid, groupdata)
    return false
  end
  if self.m_isQuickRoom then
    groupdata.rundata = {}
  end
  if self.datapool[groupid] then
    return self:SetData(groupid, groupdata.rundata)
  end
  local ret = self:NewGroupByGroupid(groupid, groupdata.rundata, vartype, groupdata.sorttype)
  if vartype == SSClassVar.VARTYPE.SORTDATA then
    self:__SingleSortRankList(groupid)
  end
  return ret
end

function SSMgrValueListType:DataNormalize(data)
  local groupdata = {}
  if type(data) == "table" then
    groupdata = copy_table(data)
  end
  return groupdata
end

function SSMgrValueListType:NewGroupByGroupid(groupid, data, vartype, sorttype)
  if not groupid then
    return false
  end
  if self.datapool[groupid] then
    return false
  end
  local groupdata = self:DataNormalize(data)
  local groupinfo = {
    id = groupid,
    data = groupdata,
    vartype = vartype,
    sorttype = vartype == SSClassVar.VARTYPE.SORTDATA and 1 or -1
  }
  self.datapool[groupid] = groupinfo
  return true
end

function SSMgrValueListType:DelGroup(groupid)
  if not self.datapool[groupid] then
    return false
  end
  self.datapool[groupid] = nil
  return true
end

function SSMgrValueListType:GetData(groupid)
  local groupinfo = self.datapool[groupid]
  if groupinfo then
    return {
      rundata = groupinfo.data,
      sorttype = groupinfo.sorttype
    }
  end
  return nil
end

function SSMgrValueListType:SetData(groupid, groupdata)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  local groupdata = self:DataNormalize(groupdata)
  groupinfo.data = groupdata
  return true
end

function SSMgrValueListType:setValueByKey(libvarid, Key, value)
  if not (libvarid and Key) or tostring(Key) == "" then
    return false
  end
  if type(value) == "number" and (value == math.huge or value == -math.huge or tostring(value) == "-nan(ind)" or value >= DataConfig.setValueMax) then
    return false
  end
  if string.len(Key) > DataConfig.keymaxlen then
    return false
  end
  if string.match(Key, "[^%p%w]") then
    return false
  end
  if gFunc_SLOG then
    gFunc_SLOG("SSSSS setValueByKey ", Key)
  end
  local groupinfo = self.datapool[libvarid]
  if not groupinfo then
    return false
  end
  Key = tostring(Key)
  if value ~= nil and groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA then
    local newval = tonumber(value)
    if newval == nil and value ~= nil then
      return false
    end
    if newval <= 0 then
      return false
    end
    value = newval
  end
  local tbkeys = utils.split(Key, ".")
  if groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA or groupinfo.vartype == SSClassVar.VARTYPE.LISTDATA and #tbkeys == 1 then
    local tKey = tostring(libvarid) .. "&" .. Key
    local curvalue = groupinfo.data[Key] or {}
    if not table.equal(curvalue.value, value) then
      local ostime = os.time()
      if self.setAnysc[tKey] ~= nil then
        self.setAnysc[tKey].value = value
      else
        local data = {}
        data.key = Key
        data.type = groupinfo.vartype
        data.libvarid = libvarid
        data.value = value
        data.sorttype = groupinfo.sorttype
        data.status = REQSTATUS.READY
        data.curtime = ostime
        self.setAnysc[tKey] = data
      end
      if value then
        groupinfo.data[Key] = {
          value = copy_table(value) or value,
          curtime = ostime
        }
      else
        groupinfo.data[Key] = nil
      end
      if groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA and not self.m_isQuickRoom and self.m_localsort then
        self:__SingleSortRankList(libvarid)
      end
    end
  elseif groupinfo.vartype == SSClassVar.VARTYPE.LISTDATA then
    local rkey = tbkeys[1]
    local skey = tbkeys[2]
    for i = 3, #tbkeys do
      skey = skey .. "." .. tbkeys[i]
    end
    local values = groupinfo.data[rkey] or {}
    local ostime = os.time()
    local oldval
    if type(values.value) == "table" then
      oldval = values.value[skey]
    else
      oldval = values.value
    end
    if type(values.value) ~= "table" or not table.equal(oldval, value) then
      if type(values.value) ~= "table" then
        values.value = {}
      end
      values.value[skey] = copy_table(value) or value
      local tKey = tostring(libvarid) .. "&" .. tbkeys[1]
      if self.setAnysc[tKey] ~= nil then
        self.setAnysc[tKey].value = values.value
      else
        local data = {}
        data.key = rkey
        data.type = groupinfo.vartype
        data.libvarid = libvarid
        data.value = values.value
        data.sorttype = -1
        data.status = REQSTATUS.READY
        data.curtime = ostime
        self.setAnysc[tKey] = data
      end
      if values then
        values.curtime = ostime
        groupinfo.data[rkey] = values
      else
        groupinfo.data[rkey] = nil
      end
    end
  end
  return true
end

function SSMgrValueListType:pushGetReq2Pool(libvarid, key, callbackdata, reqtype, sorttype, index, skey, bcode)
  if self.getAnysc[key] then
    self.getAnysc[key].reqtype = reqtype
    table.insert(self.getAnysc[key].callbacks, callbackdata)
    if self.getAnysc[key].sorttype < 0 then
      self.getAnysc[key].skey = self.getAnysc[key].skey or {}
      table.insert(self.getAnysc[key].skey, skey or "")
    end
  else
    local data = {}
    data.key = key
    data.index = index
    data.libvarid = libvarid
    data.callbacks = {}
    data.bcode = bcode
    table.insert(data.callbacks, callbackdata)
    data.status = REQSTATUS.READY
    data.sorttype = sorttype or -1
    data.reqtype = reqtype
    if data.sorttype < 0 then
      data.skey = {}
      table.insert(data.skey, skey or "")
    end
    self.getAnysc[key] = data
  end
end

function SSMgrValueListType:getValueByKey(libvarid, Key, callbackdata, bcode)
  if not (libvarid and callbackdata and Key) or tostring(Key) == "" then
    return false
  end
  local groupinfo = self.datapool[libvarid]
  if not groupinfo then
    return false
  end
  gFunc_SLOG("SSSSS getValueByKey ", Key)
  Key = tostring(Key)
  local tbkeys = utils.split(Key, ".")
  if groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA or groupinfo.vartype == SSClassVar.VARTYPE.LISTDATA and #tbkeys == 1 then
    local tKey = tostring(libvarid) .. "&" .. Key
    if groupinfo.data[Key] == nil then
      self:pushGetReq2Pool(libvarid, tKey, callbackdata, REQTYPE.VALUE, groupinfo.sorttype, nil, nil, bcode)
    else
      local curtime = os.time()
      if curtime - groupinfo.data[Key].curtime >= DataConfig.InvalidTime then
        self:pushGetReq2Pool(libvarid, tKey, callbackdata, REQTYPE.VALUE, groupinfo.sorttype, nil, nil, bcode)
      else
        local index
        if groupinfo.vartype == SSClassVar.VARTYPE.SORTDATA and groupinfo.sortret then
          for ix, v in pairs(groupinfo.sortret) do
            if v == Key then
              index = ix
              break
            end
          end
        end
        self:AnsycValue2Script(callbackdata, groupinfo.data[Key].value, Key, index, nil, 0, bcode)
      end
    end
  elseif groupinfo.vartype == SSClassVar.VARTYPE.LISTDATA then
    local tsavekey = tostring(libvarid) .. "&" .. tbkeys[1]
    local rkey = tbkeys[1]
    local skey = tbkeys[2]
    for i = 3, #tbkeys do
      skey = skey .. "." .. tbkeys[i]
    end
    if groupinfo.data[rkey] == nil then
      self:pushGetReq2Pool(libvarid, tsavekey, callbackdata, REQTYPE.VALUE, nil, nil, skey, bcode)
    elseif skey and groupinfo.data[rkey].value[skey] then
      local curtime = os.time()
      if curtime - groupinfo.data[rkey].curtime >= DataConfig.InvalidTime then
        self:pushGetReq2Pool(libvarid, tsavekey, callbackdata, REQTYPE.VALUE, nil, nil, skey, bcode)
      else
        self:AnsycValue2Script(callbackdata, groupinfo.data[rkey].value[skey], Key, nil, nil, 0, bcode)
      end
    else
      self:AnsycValue2Script(callbackdata, nil, Key, nil, nil, 0, bcode)
    end
  end
  return true
end

function SSMgrValueListType:getValueByIndex(libvarid, index, callbackdata, bcode)
  if not (libvarid and callbackdata and index) or type(index) ~= "number" then
    return false
  end
  local groupinfo = self.datapool[libvarid]
  if not groupinfo or groupinfo.vartype ~= SSClassVar.VARTYPE.SORTDATA then
    return false
  end
  index = math.floor(index)
  self.m_keyranklinst[libvarid] = self.m_keyranklinst[libvarid] or {}
  local savekey = tostring(libvarid) .. "/" .. index
  local data = self.m_keyranklinst[libvarid]
  if not data or not data[savekey] then
    self:pushGetReq2Pool(libvarid, savekey, callbackdata, REQTYPE.RANK, groupinfo.sorttype, index, nil, bcode)
  else
    local curtime = os.time()
    if curtime - data[savekey].curtime >= DataConfig.InvalidTime or not self.m_isQuickRoom then
      self:pushGetReq2Pool(libvarid, savekey, callbackdata, REQTYPE.RANK, groupinfo.sorttype, index, nil, bcode)
    else
      local savekey = data[savekey].value
      if savekey then
        return self:getValueByKey(libvarid, savekey, callbackdata)
      end
    end
  end
  return true
end

function SSMgrValueListType:ClearList(libvarid)
  if not libvarid then
    return false
  end
  local groupinfo = self.datapool[libvarid]
  if groupinfo then
    self.datapool[libvarid].data = {}
    if self.datapool[libvarid].sortret then
      self.datapool[libvarid].sortret = nil
    end
    if TriggerScriptMgr:GetSingletonPtr().clearlist then
      local ret = TriggerScriptMgr:GetSingletonPtr():clearlist(groupinfo.sorttype or -1, libvarid)
      if ret == 0 or ret == DHS_OP_ERR.OP_QPM_NOLIST then
        return true
      end
    end
  end
  return false
end

function SSMgrValueListType:automaticByKey(libvarid, Key, value)
  if not (libvarid and Key and tostring(Key) ~= "" and value) or type(value) ~= "number" then
    return false
  end
  local groupinfo = self.datapool[libvarid]
  if not groupinfo or groupinfo.vartype ~= SSClassVar.VARTYPE.SORTDATA then
    return false
  end
  Key = tostring(Key)
  if not self.m_isQuickRoom then
    if TriggerScriptMgr:GetSingletonPtr().automaticBykey then
      local ret = TriggerScriptMgr:GetSingletonPtr():automaticBykey(groupinfo.sorttype, libvarid, Key, value)
      if ret == 0 or ret == DHS_OP_ERR.OP_QPM_NOLIST then
        return true
      end
    end
  else
    Key = tostring(libvarid) .. "&" .. Key
    if not self.m_automicpool[Key] then
      self.m_automicpool[Key] = {}
    end
    local ctime = self.m_automicpool[Key].ctime or os.time()
    local cvalue = self.m_automicpool[Key].value or 0
    cvalue = cvalue + value
    self.m_automicpool[Key] = {
      sorttype = groupinfo.sorttype,
      ctime = ctime,
      value = cvalue
    }
  end
  return true
end

function SSMgrValueListType:automaticByIndex(libvarid, index, operate, value)
  return false
end

function SSMgrValueListType:getlistCache(libvarid)
  if not libvarid then
    return false
  end
  local groupinfo = self.datapool[libvarid]
  if groupinfo then
    local ret = {}
    for k, v in pairs(groupinfo.data) do
      table.insert(ret, {
        k = k,
        v = self:OgrinString2Value(v.value)
      })
    end
    return true, ret
  end
  return false
end

function SSMgrValueListType:getOrderDataIndexArea(libvarid, icount, callback, bcode)
  local groupinfo = self.datapool[libvarid]
  if groupinfo then
    local key = libvarid .. "^" .. icount
    local ascending = true
    if icount < 0 then
      ascending = false
      icount = -icount
    end
    if self.getAnysc[key] then
      table.insert(self.getAnysc[key].callbacks, callback)
    else
      local data = {}
      data.key = key
      data.libvarid = libvarid
      data.reqtype = REQTYPE.INDEXAREA
      data.status = REQSTATUS.READY
      data.sorttype = groupinfo.sorttype
      data.icount = icount
      data.ascending = ascending
      data.callbacks = {}
      data.bcode = bcode
      table.insert(data.callbacks, callback)
      self.getAnysc[key] = data
    end
    return true
  end
  return false
end

function SSMgrValueListType:getOrderDataValueArea(libvarid, icount, minvalue, maxvalue, callback, bcode)
  local groupinfo = self.datapool[libvarid]
  if groupinfo then
    local key = libvarid .. "^" .. icount .. "^" .. minvalue .. "^" .. maxvalue
    local ascending = true
    if icount < 0 then
      ascending = false
      icount = -icount
    end
    if self.getAnysc[key] then
      table.insert(self.getAnysc[key].callbacks, callback)
    else
      local data = {}
      data.key = key
      data.libvarid = libvarid
      data.reqtype = REQTYPE.VALUESAREA
      data.status = REQSTATUS.READY
      data.sorttype = groupinfo.sorttype
      data.icount = icount
      data.ascending = ascending
      data.minvalue = minvalue
      data.maxvalue = maxvalue
      data.bcode = bcode
      data.callbacks = {}
      table.insert(data.callbacks, callback)
      self.getAnysc[key] = data
    end
    return true
  end
  return false
end

function SSMgrValueListType:__getIndexArea(libvarid, ascending, icount)
  local groupinfo = self.datapool[libvarid]
  if groupinfo and groupinfo.sortret then
    local keys = {}
    local values = {}
    local allcount = #groupinfo.sortret
    for i = 1, icount do
      if i <= allcount then
        local tx = i
        if ascending == false then
          tx = allcount - tx + 1
        end
        local key = groupinfo.sortret[tx]
        if groupinfo.data[key] then
          local val = groupinfo.data[key].value
          if val then
            local data = {key = key}
            local playerid = tonumber(key)
            if playerid then
              local player
              if WorldMgr and WorldMgr.getPlayerByUin then
                player = WorldMgr:getPlayerByUin(playerid)
              elseif CurWorld then
                player = CurWorld:getActorMgr():findPlayerByUin(playerid)
              end
              if player then
                data.nk = player:getNickname()
              end
            end
            table.insert(keys, data)
            table.insert(values, val)
          end
        end
      else
        break
      end
    end
    keys = table2json(keys)
    values = table2json(values)
    if TriggerScriptMgr:GetSingletonPtr().AnsycCloudIndexArea then
      TriggerScriptMgr:GetSingletonPtr():AnsycCloudIndexArea(libvarid, icount, ascending, keys, values)
    else
      self:ReceiveValuesFromSever(REQ_OP_ERR.OP_SUCCESS, libvarid, icount, ascending, keys, values)
    end
    return 0
  end
  if TriggerScriptMgr:GetSingletonPtr().AnsycCloudIndexAreaFail then
    TriggerScriptMgr:GetSingletonPtr():AnsycCloudIndexAreaFail(REQ_OP_ERR.OP_NODATA, libvarid, icount, ascending)
  else
    self:ReceiveValuesFromSever(REQ_OP_ERR.OP_NODATA, libvarid, icount, ascending)
  end
  return 0
end

function SSMgrValueListType:__getValueArea(libvarid, ascending, icount, minvalue, maxvalue)
  local ii = 1
  local groupinfo = self.datapool[libvarid]
  if groupinfo and groupinfo.sortret then
    local keys = {}
    local values = {}
    local allcount = #groupinfo.sortret
    for i = 1, allcount do
      local tx = i
      if ascending == false then
        tx = allcount - tx + 1
      end
      local key = groupinfo.sortret[tx]
      if groupinfo.data[key] then
        local val = groupinfo.data[key].value
        if val and minvalue <= val and maxvalue >= val then
          local data = {key = key}
          local playerid = tonumber(key)
          if playerid then
            local player
            if WorldMgr and WorldMgr.getPlayerByUin then
              player = WorldMgr:getPlayerByUin(playerid)
            elseif CurWorld then
              player = CurWorld:getActorMgr():findPlayerByUin(playerid)
            end
            if player then
              data.nk = player:getNickname()
            end
          end
          table.insert(keys, data)
          table.insert(values, val)
          ii = ii + 1
          if icount < ii then
            break
          end
        end
      end
    end
    keys = table2json(keys)
    values = table2json(values)
    if TriggerScriptMgr:GetSingletonPtr().AnsycCloudValuesArea then
      TriggerScriptMgr:GetSingletonPtr():AnsycCloudValuesArea(libvarid, icount, ascending, minvalue, maxvalue, keys, values)
    else
      self:ReceiveValuesFromSever(REQ_OP_ERR.OP_SUCCESS, libvarid, icount, ascending, keys, values, minvalue, maxvalue)
    end
    return 0
  end
  if TriggerScriptMgr:GetSingletonPtr().AnsycCloudValuesAreaFail then
    TriggerScriptMgr:GetSingletonPtr():AnsycCloudValuesAreaFail(REQ_OP_ERR.OP_NODATA, libvarid, icount, ascending, minvalue, maxvalue)
  else
    self:ReceiveValuesFromSever(REQ_OP_ERR.OP_NODATA, libvarid, icount, ascending, minvalue, maxvalue)
  end
  return 0
end

function SSMgrValueListType:UpdateAsync(libvarid, Key, callbackname)
  if not (libvarid and Key) or tostring(Key) == "" then
    return false
  end
  Key = tostring(Key)
  if TriggerScriptMgr:GetSingletonPtr().UpdateGlobalValue then
    local ret = TriggerScriptMgr:GetSingletonPtr():UpdateGlobalValue(-1, libvarid, Key)
    if ret == 0 or ret == DHS_OP_ERR.OP_QPM_NOLIST then
      return true
    end
  end
  return true
end

function SSMgrValueListType:__UpdateValue2Script(code, libvarid, key, value)
  local ix1, ix2 = string.find(libvarid, ":global")
  if ix1 then
    libvarid = string.sub(libvarid, 1, ix1 - 1)
  end
  local revalue = value ~= "" and self:OgrinString2Value(value) or nil
  local ret, tvalue = 0, ""
  if code == 2 or code == -1 then
    ret, tvalue = GameVM.Task:receiveAndClear(libvarid .. "&" .. key, code, key, revalue)
  else
    ret, tvalue = GameVM.Task:receive(libvarid .. "&" .. key, code, key, revalue)
  end
  if ret == 0 then
    tvalue = tvalue or ""
    tvalue = tvalue ~= "" and self:OgrinValue2String(type(tvalue), tvalue) or ""
    return tvalue
  end
  return ""
end
