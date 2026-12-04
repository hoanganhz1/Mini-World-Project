local scriptprintModel = Class("scriptprintModel", ClassList.UIBaseModel)

function scriptprintModel:Create(param)
  return ClassList.scriptprintModel.new(param)
end

IsTestScriptPrint = true
scriptprintDataMgr = {
  scriptprintCtrl = nil,
  triggerscriptCtrl = nil,
  data = {
    LogDataList = {},
    maxCount = 8000,
    curLine = 0
  }
}

function scriptprintDataMgr:Init()
  print("scriptprintDataMgr:Init:")
  self.data = {}
  self.data.LogDataList = {}
  self.data.maxCount = 8000
  self.data.curLine = 0
  self.data.parseState = false
  self.data.AddLogCallback = nil
  if self.scriptprintCtrl then
    self.scriptprintCtrl:UpdateList()
  end
end

local logfile

function scriptprintDataMgr:EnterWorld(owid)
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin == AccountManager:getUin() and ScriptSupportDebug:getDebugOnOff() then
      local dir = LuaInterface:getStdioRoot() .. "data/ss/"
      if not gFunc_isStdioDirExist(dir) then
        gFunc_makeStdioDir(dir)
      end
      logfile = io.open(dir .. "TriggerScript.log", "w")
      if logfile then
        logfile:write("Currid " .. owid .. "\n")
      end
    end
  end
end

function scriptprintDataMgr:LeaveWrold()
  if logfile then
    logfile:close()
    logfile = nil
  end
end

function scriptprintDataMgr:GetLogDataList()
  return self.data.LogDataList
end

function scriptprintDataMgr:GetLogString(FilterTagList)
  local ss = ""
  local line = 0
  
  local function NeedAdd(tagList, tag)
    if nil == tagList then
      return true
    end
    for i = 1, #tagList do
      if tagList[i] == tag then
        return true
      end
    end
    return false
  end
  
  if self.data.LogDataList then
    for i = 1, #self.data.LogDataList do
      if NeedAdd(FilterTagList, self.data.LogDataList[i].tag) then
        local timestamp = self.data.LogDataList[i].timestamp or 0
        local time = string.format("[%s]", timestamp)
        local tag = "[" .. self.data.LogDataList[i].tag .. "] "
        ss = ss .. time .. tag .. self.data.LogDataList[i].content .. "\n"
        line = line + self.data.LogDataList[i].line
        if 1 < self.data.LogDataList[i].line then
          print(self.data.LogDataList[i].content)
          print("GetLogString:\232\161\140\230\149\176:", self.data.LogDataList[i].line)
        end
      end
    end
  end
  return ss, line
end

function scriptprintDataMgr:GetLogList(FilterTagList)
  local logList = {}
  local line = 0
  
  local function NeedAdd(tagList, tag)
    if nil == tagList then
      return true
    end
    for i = 1, #tagList do
      if tagList[i] == tag then
        return true
      end
    end
    return false
  end
  
  if self.data.LogDataList then
    for i = 1, #self.data.LogDataList do
      if NeedAdd(FilterTagList, self.data.LogDataList[i].tag) then
        local timestamp = self.data.LogDataList[i].timestamp or 0
        local time = string.format("[color=#cff8080][%s][/color]", timestamp)
        local tag = "[" .. self.data.LogDataList[i].tag .. "] "
        table.insert(logList, time .. tag .. self.data.LogDataList[i].content)
        line = line + 1
      end
    end
  end
  return logList, line
end

function scriptprintDataMgr:GetTagList()
  local function CanAdd(tagList, tag)
    for i = 1, #tagList do
      if tagList[i] == tag then
        return false
      end
    end
    return true
  end
  
  print("scriptprintDataMgr:GetTagList")
  local tagList = {}
  if self.data.LogDataList then
    for i = 1, #self.data.LogDataList do
      if "global" == self.data.LogDataList[i].tag then
        tagList[1] = "global"
        break
      end
    end
    for i = 1, #self.data.LogDataList do
      if CanAdd(tagList, self.data.LogDataList[i].tag) then
        table.insert(tagList, self.data.LogDataList[i].tag)
      end
    end
  end
  return tagList
end

function scriptprintDataMgr:SetCtrl(ctrl)
  if ctrl then
    self.scriptprintCtrl = ctrl
  end
end

function scriptprintDataMgr:SetScriptCtrl(ctrl)
  self.triggerscriptCtrl = ctrl
end

function scriptprintDataMgr:addLogData(logdata)
  local reset = false
  local curCount = #self.data.LogDataList
  if curCount >= self.data.maxCount then
    print("over:curLine = ", curCount)
    reset = true
    local startIndex = math.floor(curCount / 3 * 2)
    local newDataList = {}
    local curLine = 0
    for i = startIndex, curCount do
      local temp = {}
      local node = self.data.LogDataList[i]
      temp.content = node.content
      temp.line = node.line
      temp.tag = node.tag
      temp.timestamp = node.timestamp
      curLine = curLine + node.line
      table.insert(newDataList, temp)
    end
    self.data.LogDataList = nil
    self.data.LogDataList = newDataList
    self.data.curLine = curLine
  end
  self.data.curLine = self.data.curLine + logdata.line
  table.insert(self.data.LogDataList, logdata)
  return reset
end

function scriptprintDataMgr:AddLog(tag, ...)
  print("scriptprintDataMgr:AddLog:tag = ", tag)
  print(...)
  local a = {
    ...
  }
  local timestamp = os.date("%H:%M:%S", os.time())
  local m = ""
  if nil == tag then
    print("tag is nil:")
    return false
  end
  for i, v in ipairs(a) do
    if type(v) == "table" then
      local ss = table.tostring and table.tostring(v) or tostring(v)
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    else
      local ss = tostring(v)
      local _, ix2 = string.find(ss, "luascript/")
      if _ and ix2 then
        ss = string.sub(ss, ix2 + 1)
      end
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    end
  end
  local node = {}
  node.timestamp = timestamp
  node.tag = tag
  node.content = m
  node.line = 1 + self:GetReturnCount(m)
  self:AddLogNodes({node})
  if zmqMgr_ and zmqMgr_.IsDevelopRoom and zmqMgr_:IsDevelopRoom() then
    SyncServerLog:SyncScriptLog(node)
  elseif logfile then
    local ss = ""
    local time = string.format("[%s]", timestamp)
    local tag = "[" .. tag .. "] "
    ss = time .. tag .. m .. "\n"
    logfile:write(ss)
    logfile:flush()
  end
end

function scriptprintDataMgr:AddLogNodes(nodes)
  local reset = false
  for _, node in pairs(nodes) do
    if self:addLogData(node) then
      reset = true
    end
  end
  if self.scriptprintCtrl then
    if reset then
      self.scriptprintCtrl:UpdateList()
    else
      self.scriptprintCtrl:AddLogCallback(m, self.data.curLine)
    end
  end
  if self.triggerscriptCtrl then
    self.triggerscriptCtrl:UpdateScriptLogFrame()
  end
end

function scriptprintDataMgr:ClearLog()
  self.data.LogDataList = nil
  self.data.LogDataList = {}
end

function scriptprintDataMgr:GetReturnCount(text)
  local count = 0
  local index = 1
  if text then
    for i = 1, #text do
      local pos = string.find(text, "\n", index)
      if pos and 0 < pos then
        count = count + 1
        index = pos + 1
      else
        break
      end
    end
  end
  return count
end

function scriptprintDataMgr:SetParseState(bState)
  self.data.parseState = bState
end

function scriptprintDataMgr:GetParseState(bState)
  return self.data.parseState
end
