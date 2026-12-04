_G.SyncServerLog = {
  m_ServerConfig = {
    m_Trackers = {},
    m_TriggerLogCountPerSend = 200,
    m_ScriptLogCountPerSend = 400,
    m_TriggerInfoCountPerSend = 100,
    m_TriggerConfigCountPerSend = 50
  },
  m_ClientConfig = {},
  AddPlayerTracker = function(self, uin)
    self.m_ServerConfig.m_Trackers[uin] = true
  end,
  DelPlayerTracker = function(self, uin)
    self.m_ServerConfig.m_Trackers[uin] = nil
  end,
  GetTrackerDict = function(self)
    return self.m_ServerConfig.m_Trackers or {}
  end,
  SyncTriggerConfig_old = function(self, uin, trigger_config, trigger_info)
    _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
      key = "trigger_config_info",
      config_list = trigger_config or {},
      info_list = trigger_info or {}
    })
  end,
  SyncTriggerConfig = function(self, uin, trigger_config, trigger_info)
    local first = true
    for start_index = 1, #trigger_config, self.m_ServerConfig.m_TriggerConfigCountPerSend do
      local tab = {
        key = "trigger_config",
        data = self._getSubList(trigger_config, start_index, self.m_ServerConfig.m_TriggerConfigCountPerSend)
      }
      if first then
        tab.first_page = true
        first = false
      end
      _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, tab)
    end
    first = true
    local lst = {}
    local count = 0
    
    local function __send()
      local tab = {
        key = "trigger_info",
        data = lst
      }
      if first then
        tab.first_page = true
        first = false
      end
      lst = {}
      count = 0
      SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, tab)
    end
    
    for k, v in pairs(trigger_info) do
      table.insert(lst, v)
      count = count + 1
      if count >= self.m_ServerConfig.m_TriggerInfoCountPerSend then
        __send()
      end
    end
    if 0 < count then
      __send()
    end
  end,
  SyncAllTriggerLog = function(self, uin, all_log)
    _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
      key = "init_trigger_log"
    })
    for start_index = 1, #all_log, self.m_ServerConfig.m_TriggerLogCountPerSend do
      _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
        key = "trigger_log",
        data = self._getSubList(all_log, start_index, self.m_ServerConfig.m_TriggerLogCountPerSend)
      })
    end
  end,
  _getSubList = function(lst, start_index, max_length)
    if start_index == 1 and max_length >= #lst then
      return lst
    end
    local ret = {}
    local max_index = #lst > start_index + max_length - 1 and start_index + max_length - 1 or #lst
    for idx = start_index, max_index do
      table.insert(ret, lst[idx])
    end
    return ret
  end,
  SyncAllScriptLog = function(self, uin, all_log)
    _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
      key = "init_script_log"
    })
    for start_index = 1, #all_log, self.m_ServerConfig.m_ScriptLogCountPerSend do
      _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
        key = "script_log",
        data = self._getSubList(all_log, start_index, self.m_ServerConfig.m_ScriptLogCountPerSend)
      })
    end
  end,
  SyncTriggerLog = function(self, log_data)
    for _uin, _ in pairs(self.m_ServerConfig.m_Trackers) do
      _G.SandboxLuaMsg.sendToClient(_uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
        key = "trigger_log",
        data = {log_data}
      })
    end
  end,
  SyncScriptLog = function(self, log_data)
    for _uin, _ in pairs(self.m_ServerConfig.m_Trackers) do
      _G.SandboxLuaMsg.sendToClient(_uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
        key = "script_log",
        data = {log_data}
      })
    end
  end,
  clientStartTrackCloudServerTriggerLog = function(self)
    _G.SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.CLOUD.OPEN_TRIGGER_LOG_TOHOST, {
      uin = AccountManager:getUin()
    })
  end,
  InitNewTracker = function(self, uin)
    self:AddPlayerTracker(uin)
    _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {key = "open"})
    if scriptprintDataMgr then
      self:SyncAllScriptLog(uin, scriptprintDataMgr:GetLogDataList() or {})
    end
    if ScriptSupportDebug then
      local blockinfo = ScriptSupportDebug:getBlockInfo()
      if next(blockinfo) then
        self:SyncBlockConfig(uin, blockinfo)
        self:SyncAllBlockLog(uin, ScriptSupportDebug:getBlockLog())
      else
        self:SyncTriggerConfig(uin, ScriptSupportDebug:getTriggerConfig(), ScriptSupportDebug:getTriggerInfo())
        self:SyncAllTriggerLog(uin, ScriptSupportDebug:getLogBuffer())
      end
    end
  end,
  SyncBlockConfig = function(self, uin, trigger_info)
    local first = true
    local lst = {}
    local count = 0
    
    local function __send()
      local tab = {key = "block_info", data = lst}
      if first then
        tab.first_page = true
        first = false
      end
      lst = {}
      count = 0
      SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, tab)
    end
    
    for k, v in pairs(trigger_info) do
      table.insert(lst, v)
      count = count + 1
      if count >= self.m_ServerConfig.m_TriggerInfoCountPerSend then
        __send()
      end
    end
    if 0 < count then
      __send()
    end
  end,
  SyncAllBlockLog = function(self, uin, all_log)
    _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
      key = "init_block_log"
    })
    for start_index = 1, #all_log, self.m_ServerConfig.m_TriggerLogCountPerSend do
      _G.SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
        key = "block_log",
        data = self._getSubList(all_log, start_index, self.m_ServerConfig.m_TriggerLogCountPerSend)
      })
    end
  end,
  SyncBlockLog = function(self, log_data)
    for _uin, _ in pairs(self.m_ServerConfig.m_Trackers) do
      _G.SandboxLuaMsg.sendToClient(_uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TRIGGER_DEBUG_INFO_TOCLIENT, {
        key = "block_log",
        data = {log_data}
      })
    end
  end
}

function SyncServerLogCheckPlayerEnter(uin)
  if zmqMgr_ and zmqMgr_.IsDevelopRoom and zmqMgr_:IsDevelopRoom() and WorldMgr and uin == WorldMgr:getRealOwnerUin() then
    SyncServerLog:InitNewTracker(uin)
  end
end

function SyncServerLogCheckPlayerLeave(uin)
  SyncServerLog:DelPlayerTracker(uin)
end
