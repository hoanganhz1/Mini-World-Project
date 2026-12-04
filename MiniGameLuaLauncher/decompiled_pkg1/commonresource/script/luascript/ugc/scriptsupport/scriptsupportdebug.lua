_G.ScriptSupportDebug = {
  numPerFile = 500,
  bufferNum = 1000,
  LogTrigger = {
    Base = nil,
    triggerLogIdxList = {},
    clear = function(self)
      self.triggerLogIdxList = {}
    end,
    getTriggerLogInfo = function(self, triggerid)
      local triggerinfo = triggerid and self.triggerLogIdxList[triggerid] or self.Base:initLogInfo()
      return triggerinfo
    end,
    getTriggerLogCountById = function(self, triggerid)
      local triggerinfo = triggerid and self.triggerLogIdxList[triggerid] or self.Base:initLogInfo()
      return triggerinfo.size
    end,
    getTriggerLogIdxListById = function(self, triggerid)
      local triggerinfo = triggerid and self.triggerLogIdxList[triggerid] or self.Base:initLogInfo()
      return triggerinfo.list
    end,
    appendTriggerLogIdx = function(self, triggerid, logidx)
      if not triggerid or logidx <= 0 then
        return
      end
      local triggerinfo = self.triggerLogIdxList[triggerid] or self.Base:initLogInfo()
      if triggerinfo.list[logidx] then
        return
      end
      triggerinfo.maxidx = math.max(triggerinfo.maxidx, logidx)
      triggerinfo.size = triggerinfo.size + 1
      triggerinfo.list[logidx] = true
      self.triggerLogIdxList[triggerid] = triggerinfo
    end,
    getTriggerLogInfoByGroup = function(self, triggerlist)
      local loginfos = self.Base:initLogInfo()
      if type(triggerlist) ~= "table" then
        return loginfos
      end
      for triggerid in pairs(triggerlist) do
        local triggerinfo = self:getTriggerLogInfo(triggerid) or self.Base:initLogInfo()
        self.Base:mergeLogInfo(loginfos, triggerinfo)
      end
      return loginfos
    end,
    getTriggerLogCountByGroup = function(self, triggerlist)
      if type(triggerlist) ~= "table" then
        return 0
      end
      local count = 0
      for triggerid in pairs(triggerlist) do
        count = count + self:getTriggerLogCountById(triggerid)
      end
      return count
    end,
    getTriggerLogIdxListByGroup = function(self, triggerlist)
      if type(triggerlist) ~= "table" then
        return {}
      end
      local logidxkeys = {}
      for triggerid in pairs(triggerlist) do
        local tmplist = self:getTriggerLogIdxListById(triggerid)
        self.Base:mergeKeys(logidxkeys, tmplist)
      end
      return logidxkeys
    end
  },
  LogTriggerFilter = {
    Base = nil,
    enable = false,
    filterTriggers = {},
    filterLogIdxInfo = {},
    filterLogIdxArray = {},
    clear = function(self)
      self.filterLogIdxInfo = self.Base:initLogInfo()
      self.filterLogIdxArray = {}
    end,
    isEnableFilter = function(self)
      return self.enable
    end,
    enableFilter = function(self, enable, syncFlag)
      self.enable = enable and true or false
    end,
    getFilter = function(self)
      if self.enable then
        return self.filterTriggers
      end
      return
    end,
    setFilter = function(self, triggerKeys, syncFlag)
      if syncFlag == nil then
        syncFlag = true or syncFlag
      end
      syncFlag = syncFlag and not ScriptSupportFunc:DataCompare(self.filterTriggers, triggerKeys or {})
      if triggerKeys then
        self.filterTriggers = triggerKeys
      end
      if syncFlag then
        self:syncTriggerLog()
      end
    end,
    setFilterEx = function(self, triggerKeys, syncFlag)
      if syncFlag == nil then
        syncFlag = true or syncFlag
      end
      syncFlag = syncFlag and not ScriptSupportFunc:DataCompare(self.filterTriggers, triggerKeys or {})
      if triggerKeys then
        self.enable = true
        self.filterTriggers = triggerKeys
      else
        self.enable = false
        self.filterTriggers = {}
      end
      if syncFlag then
        self:syncTriggerLog()
      end
    end,
    addFilter = function(self, triggerid, syncFlag)
      if syncFlag == nil then
        syncFlag = true or syncFlag
      end
      syncFlag = syncFlag and not self.filterTriggers[triggerid]
      self.filterTriggers[triggerid] = true
      if syncFlag then
        local loginfo = self.Base.LogTrigger:getTriggerLogInfo(triggerid) or self.Base:initLogInfo()
        self.Base:mergeLogInfo(self.filterLogIdxInfo, loginfo)
        self.filterLogIdxArray = self.Base:infoToArray(self.filterLogIdxInfo)
      end
    end,
    subFilter = function(self, triggerid, syncFlag)
      if syncFlag == nil then
        syncFlag = true or syncFlag
      end
      syncFlag = syncFlag and self.filterTriggers[triggerid]
      self.filterTriggers[triggerid] = nil
      if syncFlag then
        local loginfo = self.Base.LogTrigger:getTriggerLogInfo(triggerid) or self.Base:initLogInfo()
        self.Base:cullingLogInfo(self.filterLogIdxInfo, loginfo)
        self.filterLogIdxArray = self.Base:infoToArray(self.filterLogIdxInfo)
      end
    end,
    syncTriggerLog = function(self)
      self.filterLogIdxInfo = self.Base:initLogInfo()
      self.filterLogIdxArray = {}
      if not self.enable then
        return
      end
      if not next(self.filterTriggers) then
        return
      end
      self.filterLogIdxInfo = self.Base.LogTrigger:getTriggerLogInfoByGroup(self.filterTriggers) or self.Base:initLogInfo()
      self.filterLogIdxArray = self.Base:infoToArray(self.filterLogIdxInfo)
    end,
    appendTriggerLogIdx = function(self, triggerid, logidx)
      if not self.enable then
        return
      end
      if not self.filterTriggers[triggerid] then
        return
      end
      local triggerinfo = self.filterLogIdxInfo or self.Base:initLogInfo()
      local oldmaxidx = triggerinfo.maxidx
      if logidx <= 0 or triggerinfo.list[logidx] then
        return
      end
      triggerinfo.maxidx = math.max(triggerinfo.maxidx, logidx)
      triggerinfo.size = triggerinfo.size + 1
      triggerinfo.list[logidx] = true
      self.filterLogIdxInfo = triggerinfo
      if logidx > oldmaxidx then
        table.insert(self.filterLogIdxArray, logidx)
      end
    end,
    getFilterLogTotal = function(self)
      if not self.enable then
        return
      end
      local triggerinfo = self.filterLogIdxInfo or self.Base:initLogInfo()
      return triggerinfo.size
    end,
    getFilterLogIdxList = function(self)
      if not self.enable then
        return
      end
      local triggerinfo = self.filterLogIdxInfo or self.Base:initLogInfo()
      return triggerinfo.list
    end,
    getFilterRealLogIdx = function(self, logidx)
      if not self.enable or not logidx then
        return 0
      end
      return self.filterLogIdxArray[logidx] or 0
    end
  },
  LogBuffer = {
    Base = nil,
    maxIdx = 0,
    bufferPoolBeg = 0,
    bufferPoolList = {},
    filePoolBeg = 0,
    filePoolList = {},
    clear = function(self)
      local fileidx = self.Base:logidxToFileidx(self.maxIdx)
      for i = 1, fileidx do
        self:delFile(i)
      end
      self.maxIdx = 0
      self.bufferPoolBeg = 0
      self.bufferPoolList = {}
      self.filePoolBeg = 0
      self.filePoolList = {}
    end,
    appendLog = function(self, newidx, logdata)
      newidx = newidx or self.maxIdx + 1
      self.bufferPoolList[newidx] = logdata
      self.bufferPoolBeg = self.bufferPoolBeg == 0 and 1 or self.bufferPoolBeg
      local dataAddFlag = false
      if newidx > self.maxIdx then
        self.maxIdx = newidx
        dataAddFlag = true
      end
      if dataAddFlag and 0 < self.Base.bufferNum then
        while self.maxIdx - self.bufferPoolBeg + 1 > self.Base.bufferNum do
          local outidx = self.bufferPoolBeg
          local outinfo = self.bufferPoolList[outidx]
          self:toFilePool(outidx, outinfo)
          self.bufferPoolList[outidx] = nil
          self.bufferPoolBeg = self.bufferPoolBeg + 1
        end
      end
      local triggerid = logdata.triggerid
      if triggerid then
        self.Base.LogTrigger:appendTriggerLogIdx(triggerid, newidx)
        self.Base.LogTriggerFilter:appendTriggerLogIdx(triggerid, newidx)
      end
    end,
    toFilePool = function(self, newidx, logdata)
      self.filePoolList[newidx] = logdata
      self.filePoolBeg = self.filePoolBeg == 0 and 1 or self.filePoolBeg
      if 0 < self.Base.numPerFile then
        local fileidx = self.Base:logidxToFileidx(self.filePoolBeg)
        local begidx = self.Base:getFileLogidxBeg(fileidx)
        local endidx = self.Base:getFileLogidxEnd(fileidx)
        if 1 <= fileidx and newidx >= endidx then
          self:toFile(fileidx, begidx, endidx, self.filePoolList)
          for i = begidx, endidx do
            self.filePoolList[i] = nil
          end
          self.filePoolBeg = endidx + 1
        end
      end
    end,
    toFile = function(self, fileidx, begidx, endidx, loglist)
      local filepath = self.Base:getLogFilepath(fileidx)
      if not filepath then
        print("-- <toFile> fileidx=[" .. tostring(fileidx) .. "], begidx=[" .. tostring(begidx) .. "], endidx=[" .. tostring(endidx) .. "]")
        assert(false)
        return false
      end
      filepath = LuaInterface:getStdioRoot() .. filepath
      local logfile = io.open(filepath, "w")
      if logfile then
        for i = begidx, endidx do
          local logdata = loglist[i]
          local content = logdata and self.Base:tableToString(logdata) or ""
          logfile:write(content .. "\n")
        end
        logfile:close()
        return true
      end
      return false
    end,
    delFile = function(self, fileidx)
      local filepath = self.Base:getLogFilepath(fileidx)
      if not filepath then
        return
      end
      if ScriptSupportCtrl:checkFileExist(filepath) then
        ScriptSupportCtrl:delFile(filepath)
      end
    end,
    getLogTotal = function(self)
      return self.maxIdx
    end,
    getLogData = function(self, logidx)
      if logidx > self.maxIdx or logidx <= 0 then
        return {}
      end
      if logidx >= self.bufferPoolBeg then
        return self.bufferPoolList[logidx] or {}
      end
      if logidx >= self.filePoolBeg then
        return self.filePoolList[logidx] or {}
      end
      return nil
    end
  },
  LogLoad = {
    Base = nil,
    fileLoadLogBeg = 0,
    fileLoadLogEnd = 0,
    fileLoadList = {},
    clear = function(self)
      self.fileLoadLogBeg = 0
      self.fileLoadLogEnd = 0
      self.fileLoadList = {}
    end,
    loadLogFile = function(self, logidx)
      local fileidx = self.Base:logidxToFileidx(logidx)
      local begidx = self.Base:getFileLogidxBeg(fileidx)
      local endidx = self.Base:getFileLogidxEnd(fileidx)
      self.fileLoadLogBeg = begidx
      self.fileLoadLogEnd = endidx
      self.fileLoadList = self:readFile(fileidx, begidx) or {}
    end,
    readFile = function(self, fileidx, begidx)
      local loglist = {}
      local filepath = self.Base:getLogFilepath(fileidx)
      if not filepath then
        return loglist
      end
      if not ScriptSupportCtrl:checkFileExist(filepath) then
        return loglist
      end
      filepath = LuaInterface:getStdioRoot() .. filepath
      local logfile = io.open(filepath, "r")
      if logfile then
        for line in logfile:lines() do
          loglist[begidx] = self.Base:stringToTable(line) or {}
          begidx = begidx + 1
        end
        logfile:close()
      end
      return loglist
    end,
    getLogTotal = function(self)
      local isFilter = self.Base.LogTriggerFilter:isEnableFilter()
      if isFilter then
        return self.Base.LogTriggerFilter:getFilterLogTotal()
      end
      return self.Base.LogBuffer:getLogTotal()
    end,
    getLogData = function(self, logidx)
      local isFilter = self.Base.LogTriggerFilter:isEnableFilter()
      if isFilter then
        logidx = self.Base.LogTriggerFilter:getFilterRealLogIdx(logidx)
      end
      local logdata = self.Base.LogBuffer:getLogData(logidx)
      if logdata then
        return logdata
      end
      if logidx < self.fileLoadLogBeg or logidx > self.fileLoadLogEnd then
        self:loadLogFile(logidx)
      end
      return self.fileLoadList[logidx] or {}
    end
  },
  constructor = function(self)
    self.LogTrigger.Base = self
    self.LogTriggerFilter.Base = self
    self.LogBuffer.Base = self
    self.LogLoad.Base = self
    self.Func_newlog = nil
    self.Func_errorlog = nil
    self.Func_debugToggle = nil
    self.logFileName = "log_cur_"
    self.logOn = false
    self.TriggerInfoList = {}
    self.TriggerConfigList = {}
    self.m_BlockList = {}
    self.m_BlockInfo = {}
    ScriptSupportConfig.AddSync_debugToggle = self.syncDebugOnOff
  end,
  logidxToFileidx = function(self, logidx)
    if logidx and 0 < logidx and self.numPerFile and 0 < self.numPerFile then
      return (logidx + self.numPerFile - 1) / self.numPerFile
    end
    return 0
  end,
  getFileLogidxBeg = function(self, fileidx)
    if not fileidx or fileidx <= 0 then
      return 0
    end
    return (fileidx - 1) * self.numPerFile + 1
  end,
  getFileLogidxEnd = function(self, fileidx)
    if not fileidx or fileidx <= 0 then
      return 0
    end
    return fileidx * self.numPerFile
  end,
  getLogDirpath = function(self)
    local dirpath = "data/ss/debug/"
    return dirpath
  end,
  getLogDirpathOwid = function(self, owid)
    owid = owid or ScriptSupportCtrl:getCurOwid()
    if not owid then
      return
    end
    local dirpath = self:getLogDirpath() .. "w" .. tostring(owid) .. "/"
    if not dirpath then
      return
    end
    return dirpath
  end,
  getLogFilepath = function(self, fileidx)
    if not fileidx or fileidx <= 0 then
      return
    end
    local dirpath = self:getLogDirpathOwid()
    if not dirpath then
      return
    end
    ScriptSupportCtrl:createDirectory(dirpath)
    local filepath = dirpath .. self.logFileName .. tostring(fileidx) .. ".log"
    return filepath
  end,
  tableToString = function(self, logdata)
    local content = ScriptSupportCtrl:tableToJson(logdata)
    return content or ""
  end,
  stringToTable = function(self, content)
    local logdata = ScriptSupportCtrl:jsonToTable(content)
    return logdata or {}
  end,
  keysToArray = function(self, keys, sortFlag)
    if sortFlag == nil then
      sortFlag = true or sortFlag
    end
    local arr = {}
    for val in pairs(keys) do
      table.insert(arr, val)
    end
    if sortFlag then
      table.sort(arr, function(a, b)
        return a < b
      end)
    end
    return arr
  end,
  arrayToKeys = function(self, arr, keys, max)
    keys = keys or {}
    max = max or 0
    for _, val in ipairs(arr) do
      keys[val] = true
      max = math.max(max, val)
    end
    return keys, max
  end,
  infoToArray = function(self, info)
    local keys = info.list
    return self:keysToArray(keys)
  end,
  mergeKeys = function(self, dst, src)
    for val in pairs(src) do
      dst[val] = true
    end
  end,
  cullingKeys = function(self, dst, src)
    for val in pairs(src) do
      dst[val] = nil
    end
  end,
  initLogInfo = function(self)
    return {
      maxidx = 0,
      size = 0,
      list = {}
    }
  end,
  mergeLogInfo = function(self, dst, src)
    dst.maxidx = math.max(dst.maxidx, src.maxidx)
    for logidx in pairs(src.list) do
      if not dst.list[logidx] then
        dst.list[logidx] = true
        dst.size = dst.size + 1
      end
    end
  end,
  cullingLogInfo = function(self, dst, src)
    local calcMaxFlag = false
    for logidx in pairs(src.list) do
      if dst.list[logidx] then
        dst.list[logidx] = nil
        dst.size = dst.size - 1
        if dst.maxidx == logidx then
          calcMaxFlag = true
        end
      end
    end
    if calcMaxFlag then
      local maxidx = 0
      for logidx in pairs(dst.list) do
        maxidx = math.max(maxidx, logidx)
      end
      dst.maxidx = maxidx
    end
  end,
  clearLogDir = function(self)
    local dirpath = self:getLogDirpath()
    if dirpath and ScriptSupportCtrl:checkDirectoryExist(dirpath) then
      ScriptSupportCtrl:delDirectory(dirpath)
    end
  end,
  clearLog = function(self)
    self.LogTrigger:clear()
    self.LogTriggerFilter:clear()
    self.LogBuffer:clear()
    self.LogLoad:clear()
    self:clearLogDir()
    self.m_BlockList = {}
  end,
  setDebugOnOff = function(self, onoff)
    ScriptSupportConfig.debugToggle = onoff and true or false
  end,
  getDebugOnOff = function(self)
    if self.CloudClientDebug then
      return true
    end
    if (not (LuaInterface and LuaInterface:isdebug()) or not SSMainManager.isDevelopmentMode) and tonumber(ScriptSupportCtrl:getMini()) ~= tonumber(AccountManager:getUin()) then
      return false
    end
    return ScriptSupportConfig.debugToggle and true or false
  end,
  setCloudClientDebug = function(self, onoff)
    self.CloudClientDebug = onoff
  end,
  getCloudClientDebug = function(self)
    return self.CloudClientDebug
  end,
  syncDebugOnOff = function(onoff)
    if ScriptSupportDebug.Func_debugToggle then
      ScriptSupportDebug.Func_debugToggle(onoff)
    end
  end,
  setTriggerConfig = function(self, sstype, cfg)
    cfg.sstype = sstype
    cfg.mini = nil
    table.insert(self.TriggerConfigList, copy_table(cfg))
  end,
  clearTriggerConfig = function(self)
    self.TriggerConfigList = {}
  end,
  getTriggerConfigArray = function(self)
    local arrcfg = {
      [1] = {},
      [2] = {},
      [3] = {},
      [4] = {}
    }
    local idxcfg = {
      [1] = 0,
      [2] = 0,
      [3] = 0,
      [4] = 0
    }
    for key, val in pairs(self.TriggerConfigList) do
      if type(val) == "table" then
        local index = 1
        local keyname = val.sstype.name
        if keyname == "game" then
          index = 1
        elseif keyname == "actor" then
          index = 2
        elseif keyname == "block" then
          index = 3
        else
          index = 4
        end
        local idxTmp = idxcfg[index] + 1
        idxcfg[index] = idxTmp
        arrcfg[index][idxTmp] = copy_table(val)
      end
    end
    local arr = {}
    for _, val1 in ipairs(arrcfg) do
      for _, val2 in ipairs(val1) do
        table.insert(arr, val2)
      end
    end
    return arr
  end,
  setTriggerInfo = function(self, info)
    local triggerid = info.triggerid
    if triggerid then
      self.TriggerInfoList[triggerid] = info
    end
  end,
  clearTriggerInfo = function(self)
    self.m_BlockInfo = {}
    self.TriggerInfoList = {}
  end,
  startLog = function(self)
    if not self:getDebugOnOff() then
      return
    end
    self:clearLog()
    self.logOn = true
  end,
  endLog = function(self)
    self.logOn = false
  end,
  addLog = function(self, logidx, logdata, errorFlag)
    if not self.logOn then
      return
    end
    if logdata.vcgid then
      self:addBlockLog(logidx, logdata, errorFlag)
      if zmqMgr_ and zmqMgr_.IsDevelopRoom and zmqMgr_:IsDevelopRoom() then
        SyncServerLog:SyncBlockLog(logdata)
      end
      return
    end
    self.LogBuffer:appendLog(logidx, logdata)
    if zmqMgr_ and zmqMgr_.IsDevelopRoom and zmqMgr_:IsDevelopRoom() then
      SyncServerLog:SyncTriggerLog(logdata)
    end
    if self.Func_newlog or self.Func_errorlog then
      logdata = copy_table(logdata)
      self:fillTriggerSettingData(logdata)
      if self.Func_newlog then
        self.Func_newlog(logidx, logdata)
      end
      if self.Func_errorlog and errorFlag then
        self.Func_errorlog(logidx, logdata)
      end
    end
  end,
  getLogTotal = function(self)
    local total = self.LogLoad:getLogTotal()
    return total
  end,
  getLogData = function(self, logidx)
    if logidx > self:getLogTotal() then
      return
    end
    local logdata = self.LogLoad:getLogData(logidx)
    if logdata then
      logdata = copy_table(logdata)
      self:fillTriggerSettingData(logdata)
    end
    return logdata
  end,
  setTriggerFilterNormal = function(self, triggerkeys)
    self.LogTriggerFilter.setFilterEx(triggerkeys)
  end,
  setTriggerFilterArray = function(self, triggerarr)
    local triggerkeys = triggerarr and self:arrayToKeys(triggerarr)
    self:setTriggerFilterNormal(triggerkeys)
  end,
  checkTriggerFilterEnable = function(self)
    return self.LogTriggerFilter:isEnableFilter()
  end,
  getTriggerFilter = function(self)
    return self.LogTriggerFilter:getFilter()
  end,
  getTriggerFilterArray = function(self)
    local triggerkeys = self:getTriggerFilter()
    if not triggerkeys then
      return
    end
    local triggerlist = self:keysToArray(triggerkeys, false)
    return triggerlist
  end,
  addTriggerFilter = function(self, triggerid)
    self.LogTriggerFilter:addFilter(triggerid)
  end,
  subTriggerFilter = function(self, triggerid)
    self.LogTriggerFilter:subFilter(triggerid)
  end,
  setCallback_newlog = function(self, func_newlog)
    self.Func_newlog = func_newlog
  end,
  setCallback_errorlog = function(self, func_errorlog)
    self.Func_errorlog = func_errorlog
  end,
  setCallback_debugToggle = function(self, func_debugToggle)
    self.Func_debugToggle = func_debugToggle
  end,
  fillTriggerSettingData = function(self, logdata)
    local triggerid = logdata.triggerid
    local triggerinfo = triggerid and self.TriggerInfoList[triggerid]
    if not triggerinfo then
      print("-- triggerid is not found!!! --", tostring(triggerid))
      return
    end
    logdata.triggername = triggerinfo.title
    local logevent = logdata.event
    if logevent then
      local idx = logevent.index
      local infoevent = idx and triggerinfo.event and triggerinfo.event[idx]
      if infoevent then
        logevent.itemid = infoevent.factor
        logevent.settings = infoevent.param
      end
    end
    local logcondition = logdata.condition
    if logcondition then
      local logreal = {}
      local infoconditions = triggerinfo.condition
      for key, val in ipairs(infoconditions) do
        local toggle = val.toggle == nil and true or val.toggle
        if toggle then
          local data = logcondition[key]
          if data then
            data.itemid = val.factor
            data.settings = val.param
            table.insert(logreal, data)
          end
        end
      end
      logdata.condition = logreal
    end
    local logaction = logdata.action
    if logaction then
      local logreal = {}
      local infoaction = triggerinfo.action
      for key, val in ipairs(infoaction) do
        local toggle = val.toggle == nil and true or val.toggle
        if toggle then
          local data = logaction[key]
          if data then
            data.itemid = val.factor
            data.settings = val.param
            table.insert(logreal, data)
          end
        end
      end
      logdata.action = logreal
    end
  end,
  getLogBuffer = function(self)
    return self.LogBuffer and self.LogBuffer.bufferPoolList or {}
  end,
  getTriggerInfo = function(self)
    return self.TriggerInfoList or {}
  end,
  getTriggerConfig = function(self)
    return self.TriggerConfigList or {}
  end,
  addBlockLog = function(self, logidx, logdata, errorFlag)
    table.insert(self.m_BlockList, logdata)
    if #self.m_BlockList > 1000 then
      table.remove(self.m_BlockList, 1)
    end
  end,
  getBlockLog = function(self)
    return self.m_BlockList
  end,
  clearBlockLog = function(self)
    self.m_BlockList = {}
  end,
  setBlockInfo = function(self, data)
    local ok, groups = pcall(GetInst("Triggers2BlocksMgr").TransProject, GetInst("Triggers2BlocksMgr"), data)
    if ok and next(groups) then
      table.insert(self.m_BlockInfo, groups)
    elseif not ok then
      print("error  ", ok, groups)
    end
  end,
  getBlockInfo = function(self)
    return self.m_BlockInfo
  end,
  clearBlockInfo = function(self, info)
    self.m_BlockInfo = {}
  end,
  addBlockInfo = function(self, info)
    table.insert(self.m_BlockInfo, info)
  end
}
ScriptSupportDebug:constructor()

function GetScriptSupportDebugToggle()
  return ScriptSupportDebug:getDebugOnOff() and true or false
end
