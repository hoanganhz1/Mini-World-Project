_G.SSClassTriggerContent = {}
SSClassTriggerContent.__index = SSClassTriggerContent
SSClassTriggerContent.triggerpool = nil
SSClassTriggerContent.callback_set = nil

function SSClassTriggerContent:Class()
  local class = {}
  class.__index = class
  setmetable(class, self)
  return class
end

function SSClassTriggerContent:Instance(fcallback)
  if type(fcallback) ~= "function" then
    return nil
  end
  local ins = {}
  ins.callback_set = fcallback
  setmetatable(ins, self)
  if ins:Init() then
    return ins
  end
end

function SSClassTriggerContent:Init()
  self.triggerpool = {}
  self.scriptpool = {}
  return true
end

function SSClassTriggerContent:Release()
  self:Clean()
  self.callback_set = nil
end

function SSClassTriggerContent:Clean()
  self.triggerpool = {}
  self.scriptpool = {}
end

function SSClassTriggerContent:SetTriggerInfo(triggerid, info)
  if not triggerid then
    return false
  end
  info = copy_table(info)
  local idxtcur = self.triggerpool[triggerid] or {}
  local key = ""
  local datas = {}
  datas[1] = info.event
  datas[2] = info.condition
  datas[3] = info.action
  self:ClearScriptReport(triggerid)
  for i = 1, 3 do
    local idxt = idxtcur[i] or {}
    key = tostring(i)
    if datas[i] then
      self:AnalyzeData(triggerid, datas[i], idxt, key)
    end
    idxtcur[i] = idxt
  end
  self.triggerpool[triggerid] = idxtcur
  return true
end

function SSClassTriggerContent:DelTriggerInfo(triggerid)
  if not triggerid then
    return false
  end
  local idxtcur = self.triggerpool[triggerid]
  if idxtcur then
    local key = ""
    for i = 1, 3 do
      local idxt = idxtcur[i]
      key = tostring(i)
      if idxt then
        self:SyncDelTable(triggerid, key, idxt)
      end
    end
  end
  self.triggerpool[triggerid] = nil
  self:ClearScriptReport(triggerid)
  return true
end

function SSClassTriggerContent:AnalyzeData(triggerid, data, idxt, key)
  key = key .. "&"
  for i, parami in ipairs(data) do
    local idxtold = idxt[i]
    local typeidxtold = type(idxtold)
    local keycur = key .. tostring(i)
    local typeparami = type(parami)
    if typeparami == "table" then
      local factor = parami.factor
      local param = parami.param
      if factor then
        if factor ~= ScriptSupportTrigger.scriptFactorID then
          if typeidxtold == "string" then
            self:SyncSetString(triggerid, keycur, nil)
          end
          if typeidxtold ~= "table" then
            idxt[i] = {}
          end
          if type(param) == "table" then
            self:AnalyzeData(triggerid, param, idxt[i], keycur)
          end
        elseif param[1] and param[1] ~= "" then
          self:SetScriptInfo(triggerid, {
            content = param[1]
          })
        end
      end
    elseif typeparami == "string" then
      if typeidxtold == "table" then
        self:SyncDelTable(triggerid, keycur, idxtold)
      end
      if idxtold ~= parami then
        self:SyncSetString(triggerid, keycur, parami)
        idxt[i] = parami
      end
    end
  end
  local i, idxtold = next(idxt)
  while i do
    local nexti, nextidxtold = next(idxt, i)
    if not data[i] then
      local keycur = key .. tostring(i)
      local typeidxtold = type(idxtold)
      if typeidxtold == "table" then
        self:SyncDelTable(triggerid, keycur, idxtold)
      elseif typeidxtold == "string" then
        self:SyncSetString(triggerid, keycur, nil)
      end
      idxt[i] = nil
    end
    i, idxtold = nexti, nextidxtold
  end
end

function SSClassTriggerContent:SyncDelTable(triggerid, key, idxt)
  key = key .. "&"
  for i, idxtnext in pairs(idxt) do
    local keycur = key .. tostring(i)
    local typeidxtnext = type(idxtnext)
    if typeidxtnext == "table" then
      self:SyncDelTable(triggerid, keycur, idxtnext)
    elseif typeidxtnext == "string" then
      self:SyncSetString(triggerid, keycur, nil)
    end
  end
end

function SSClassTriggerContent:SyncSetString(triggerid, key, content)
  local keyreal = "TRIGGER:" .. tostring(triggerid) .. "?" .. key
  if self.callback_set then
    self.callback_set(keyreal, content)
  end
end

function SSClassTriggerContent:SetScriptInfo(triggerid, info)
  local gmstr = info.content
  if gmstr then
    self:ClearScriptReport(triggerid)
    local data = {""}
    
    local function FindStr(str, bparan)
      local eparan
      if bparan == "%[=*%[" then
        eparan = "%]=*%]"
      end
      if bparan == "'" then
        eparan = "'"
      end
      if bparan == "\"" then
        eparan = "\""
      end
      if not eparan then
        return
      end
      local bx1, bx2 = string.find(str, bparan)
      if bx2 then
        if bparan == "%[=*%[" then
          local tmp = string.sub(gmstr, bx1 - 2, bx1 - 1)
          if tmp == "--" then
            return
          end
        end
        local ex1, ex2 = string.find(str, eparan, bx2 + 1)
        if ex2 then
          return bx2 + 1, ex1
        end
      end
    end
    
    while gmstr ~= "" do
      local b, e = FindStr(gmstr, "%[=*%[")
      local b2, e2 = FindStr(gmstr, "'")
      if not b then
        b = b2
        e = e2
      elseif b2 and b2 < b then
        b = b2
        e = e2
      end
      local b3, e3 = FindStr(gmstr, "\"")
      if not b then
        b = b3
        e = e3
      elseif b3 and b3 < b then
        b = b3
        e = e3
      end
      if not b or not e then
        break
      end
      local str = string.sub(gmstr, b, e - 1)
      if str ~= "" then
        str = string.gsub(str, "^[%s\n\r\t]*(.-)[%s\n\r\t]*$", "%1")
        local blen = false
        for i = 1, #data do
          if string.len(data[i]) + string.len(str) <= 65520 then
            data[i] = data[i] .. "[" .. str .. "],"
            blen = true
            break
          end
        end
        if not blen then
          table.insert(data, str)
        end
      end
      gmstr = string.sub(gmstr, e + 1)
    end
    for i = 1, #data do
      self:SyncSetScriptString(triggerid, i, data[i])
    end
  end
end

function SSClassTriggerContent:ClearScriptReport(triggerid)
  if self.scriptpool[triggerid] then
    for k, v in pairs(self.scriptpool[triggerid]) do
      if self.callback_set then
        self.callback_set(v, nil)
      end
    end
  end
  self.scriptpool[triggerid] = nil
end

function SSClassTriggerContent:SyncSetScriptString(triggerid, key, content)
  local keyreal = "SCRIPT:" .. tostring(triggerid) .. "?" .. key
  if not self.scriptpool[triggerid] then
    self.scriptpool[triggerid] = {}
  end
  table.insert(self.scriptpool[triggerid], keyreal)
  if self.callback_set then
    self.callback_set(keyreal, content)
  end
end
