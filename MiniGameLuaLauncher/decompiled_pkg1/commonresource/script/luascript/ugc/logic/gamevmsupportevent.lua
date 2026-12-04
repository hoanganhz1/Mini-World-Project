if not class then
  return
end
return class.define("ScriptSupportEvent", {
  eventList = nil,
  eventFuncId = 0,
  events = {},
  uieventList = nil,
  constructor = function(self)
    self.customEventFunc = {}
    self.EventMsg = {}
    self.AiCustomTriggerEvent = {}
  end,
  registerEvent_Block = function(self, eventname, func, conditions)
    if not func then
      return
    end
    
    local function getfunc(func, blockid)
      return function(param)
        local bid = param.blockid
        if bid == blockid then
          return func(param)
        end
      end
    end
    
    local function unpackBlockid(conditions)
      local contype = type(conditions)
      if contype == "table" then
        for i, v in ipairs(conditions) do
          unpackBlockid(v)
        end
      elseif contype == "number" then
        local blockid = conditions
        coroutine.yield(blockid)
      end
    end
    
    local co = coroutine.create(unpackBlockid)
    local ret, blockid = coroutine.resume(co, conditions)
    while ret do
      local newfunc = getfunc(func, blockid)
      self:registerEvent(eventname, newfunc)
      ret, blockid = coroutine.resume(co)
    end
  end,
  register = function(self, eventdata)
    local SSEvent = _G.GameVM.ScriptSupportEvent
    SSEvent:registerEvent_NoSSMod("Game.Load", eventdata.event_game_loaded)
    SSEvent:registerEvent_NoSSMod("Game.Start", eventdata.event_game_started)
    SSEvent:registerEvent_NoSSMod("Game.Run", eventdata.event_game_run)
    SSEvent:registerEvent_NoSSMod("Game.End", eventdata.event_game_ended)
    SSEvent:registerEvent_NoSSMod("Game.TimeOver", eventdata.event_game_timeover)
    SSEvent:registerEvent_NoSSMod("Player.Init", eventdata.event_player_inited)
    SSEvent:registerEvent_NoSSMod("Player.Die", eventdata.event_player_dead)
    SSEvent:registerEvent_NoSSMod("Player.Revive", eventdata.event_player_revived)
    SSEvent:registerEvent_NoSSMod("Player.JoinTeam", eventdata.event_player_enterteam)
    SSEvent:registerEvent_NoSSMod("Player.DefeatActor", eventdata.event_player_defeatactor)
    SSEvent:registerEvent_NoSSMod("Actor.Die", eventdata.event_mob_dead)
    SSEvent:registerEvent_NoSSMod("Actor.Die", eventdata.event_actor_dead)
    SSEvent:registerEvent_NoSSMod("Block.Add", eventdata.event_block_added, eventdata.reg_added_listen_conditions)
    SSEvent:registerEvent_NoSSMod("Block.Remove", eventdata.event_block_removed, eventdata.reg_removed_listen_conditions)
    SSEvent:registerEvent_NoSSMod("Block.PlaceBy", eventdata.event_block_placedby, eventdata.reg_placedby_listen_conditions)
    SSEvent:registerEvent_NoSSMod("Block.DestroyBy", eventdata.event_block_destroyedby, eventdata.reg_destroyedby_listen_conditions)
    SSEvent:registerEvent_NoSSMod("Block.Trigger", eventdata.event_block_trigger, eventdata.reg_trigger_listen_conditions)
    SSEvent:registerEvent_NoSSMod("Block.Fertilize", eventdata.event_block_fertilized, eventdata.reg_fertilized_listen_conditions)
    SSEvent:registerEvent_NoSSMod("Block.Dig.Begin", eventdata.event_block_begindig, eventdata.reg_begindig_listen_conditions)
    SSEvent:registerEvent_NoSSMod("Block.Dig.End", eventdata.event_block_endeddig, eventdata.reg_endeddig_listen_conditions)
    SSEvent:registerEvent_NoSSMod("Block.Dig.Cancel", eventdata.event_block_canceldig, eventdata.reg_canceldig_listen_conditions)
    SSEvent:registerEvent_NoSSMod("Backpack.ReceiveInitialItems", eventdata.event_backpack_inititems)
    SSEvent:registerEvent_NoSSMod("Player.AddItem", eventdata.event_backpack_additem)
    SSEvent:registerEvent_NoSSMod("Game.AnyPlayer.EnterGame", eventdata.event_player_entergame)
    SSEvent:registerEvent_NoSSMod("Game.AnyPlayer.LeaveGame", eventdata.event_player_leavegame)
  end,
  listenEvent = function(self, msg, event)
    local function getRespondEvent_Json(infos)
      return function(obeventParam)
        local param_def = obeventParam or {}
        
        local param = copy_table(param_def)
        param_def.msgStr = msg
        _G.CurEventParam = _G.SSTParseParam(param_def)
        _G.CurEventParam.msgStr = msg
        param.msgStr = msg
        if param.CoustomUI then
          param.CustomUI = param.CoustomUI
        end
        if param.btnelenemt then
          param.uielement = param.btnelenemt
        end
        for _, eventdata in pairs(infos) do
          local callback = eventdata.callback
          if eventdata.modpacketid then
            _G.SSTFillPluginData(param, param_def, eventdata.modpacketid)
          end
          _G.SSTParseParamEx(_G.CurEventParam, param, eventdata.modpacketid)
          _G.CurEventParam.SelectUIID = eventdata.ssmod and eventdata.ssmod.coustomuiid
          param.selectuiid = _G.CurEventParam.SelectUIID
          if _G.CurEventParam.EventUIID == nil or _G.CurEventParam.SelectUIID == _G.CurEventParam.EventUIID then
            param.CurEventParam = copy_table(_G.CurEventParam)
            local ok, errorlog = pcall(callback, param)
            if not ok then
              _G.print("SS ERROR! event callback do failed!", errorlog)
            end
          end
        end
        _G.CurEventParam = {}
        if msg == "Game.AnyPlayer.LeaveGame" then
        end
      end
    end
    
    local funcmaker = event.respondmaker or getRespondEvent_Json
    local infos = event.infos
    if infos and next(infos) then
      local funcg = funcmaker(infos)
      if _G.__dev_to_game_listento__ then
        _G.__dev_to_game_listento__(msg, funcg, 1)
      end
      _G.scriptsupport.reg_event_listen(msg)
    end
  end,
  listenEventList = function(self)
    if not self.eventList then
      return
    end
    for msg, event in pairs(self.eventList) do
      self:listenEvent(msg, event)
    end
  end,
  addEvent = function(self, msg, eventdata)
    self.eventList = self.eventList or {}
    self.eventFuncId = self.eventFuncId + 1
    local funcid = self.eventFuncId
    local event = self.eventList[msg] or {}
    event.infos = event.infos or {}
    event.infos[funcid] = eventdata
    self.eventList[msg] = event
    return funcid
  end,
  addBoardCustomEventFunc = function(self, eventname, func)
    self:addDynamicEvent(eventname, {callback = func})
    self:addCustomEventFunc(eventname, func)
  end,
  addDynamicEvent = function(self, msg, eventdata)
    self.eventList = self.eventList or {}
    self.eventFuncId = self.eventFuncId + 1
    local funcid = self.eventFuncId
    local isNeedListen = self.eventList[msg] == nil
    local event = self.eventList[msg] or {}
    event.infos = event.infos or {}
    event.infos[funcid] = eventdata
    self.eventList[msg] = event
    if isNeedListen then
      self:listenEvent(msg, event)
    end
    return funcid
  end,
  addDynamicEventOnce = function(self, msg, eventdata)
    self.eventList = self.eventList or {}
    self.eventFuncId = self.eventFuncId + 1
    local funcid = self.eventFuncId
    local callback_origin = eventdata.callback
    
    function eventdata.callback(...)
      callback_origin(...)
      if _G.GameVM.ScriptSupportEvent then
        _G.GameVM.ScriptSupportEvent:removeEvent(msg, funcid)
      end
    end
    
    local event = self.eventList[msg] or {}
    event.infos = event.infos or {}
    event.infos[funcid] = eventdata
    self.eventList[msg] = event
    self:listenEvent(msg, event)
    return funcid
  end,
  removeEvent = function(self, msg, funcid)
    local event = self.eventList and self.eventList[msg]
    local infos = event and event.infos
    if not infos or not infos[funcid] then
      return
    end
    infos[funcid] = nil
    if next(infos) then
      self:listenEvent(msg, event)
    else
      if _G.__dev_to_game_removelisten__ then
        _G.__dev_to_game_removelisten__(msg)
      end
      _G.scriptsupport.unreg_event_listen(msg)
    end
  end,
  removeEventByMsg = function(self, msg)
    if not self.eventList or not self.eventList[msg] then
      return
    end
    self.eventList[msg] = nil
    if _G.__dev_to_game_removelisten__ then
      _G.__dev_to_game_removelisten__(msg)
    end
    _G.scriptsupport.unreg_event_listen(msg)
  end,
  removeAllEvent = function(self)
    self.eventList = nil
  end,
  transEventParam = function(self, eventname, ...)
    local param
    for _, v in ipairs({
      ...
    }) do
      param = param and param .. "&" or ""
      param = param .. tostring(v)
    end
    if param then
      return eventname .. "?" .. param
    else
      return eventname
    end
  end,
  registerEvent = function(self, eventname, func)
    if type(func) ~= "function" or not eventname then
      return
    end
    local errortip = __FILE__
    local ssmod = __ssmod__
    local modpacketid = __modpacketid__
    if ssmod then
      if ssmod.uiItemID then
        if string.sub(eventname, 1, 3) == "UI." then
          local val = ssmod.uiItemID
          if type(val) == "string" and val ~= "" then
            eventname = eventname .. "?uiItemID=" .. val
          end
        end
      elseif not self:IsCustomEvent(eventname) then
        local key, val = next(ssmod)
        if type(key) == "string" and type(val) == "number" then
          eventname = eventname .. "?" .. key .. "=" .. tostring(val)
        end
      end
    end
    
    local function func_ex(param)
      local ok, errorlog = pcall(func, param)
      if not ok then
        _G.SSScriptErrorPrint(errorlog, errortip, "RUN ERROR(event)!")
      end
    end
    
    return self:addEvent(eventname, {
      callback = func_ex,
      ssmod = ssmod,
      modpacketid = modpacketid
    })
  end,
  registerEvent_NoSSMod = function(self, eventname, func)
    if type(func) ~= "function" or not eventname then
      return
    end
    
    local function func_ex(param)
      local ok, errorlog = pcall(func, param)
      if not ok then
        _G.SSScriptErrorPrint(errorlog, errortip, "RUN ERROR(event)!")
      end
    end
    
    return self:addEvent(eventname, {callback = func_ex})
  end,
  registerEvent_NoError = function(self, eventname, func)
    if type(func) ~= "function" then
      return
    end
    local ssmod = __ssmod__
    local modpacketid = __modpacketid__
    if not ssmod or ssmod.coustomuiid then
    else
      local key, val = next(ssmod)
      if type(key) == "string" and type(val) == "number" then
        eventname = eventname .. "?" .. key .. "=" .. tostring(val)
      end
    end
    return self:addEvent(eventname, {
      callback = func,
      ssmod = ssmod,
      modpacketid = modpacketid
    })
  end,
  regDynamicEventOnce = function(self, eventname, func)
    if type(func) ~= "function" then
      return
    end
    local ssmod = __ssmod__
    local modpacketid = __modpacketid__
    return self:addDynamicEventOnce(eventname, {
      callback = func,
      ssmod = ssmod,
      modpacketid = modpacketid
    })
  end,
  unregEvent = function(self, eventname, funcid)
    self:removeEvent(eventname, funcid)
  end,
  unregAllEvent = function(self)
    if self.eventList then
      for eventname in pairs(self.eventList) do
        if _G.__dev_to_game_removelisten__ then
          _G.__dev_to_game_removelisten__(eventname)
        end
      end
    end
    _G.scriptsupport.clear_event_listen()
    self:removeAllEvent()
    self:clearAllCustomEventFuncList()
  end,
  triggerEvent = function(self, eventname, param_def)
    local event = self.eventList and self.eventList[eventname]
    if event then
      local infos = event.infos
      if infos and next(infos) then
        local param = copy_table(param_def)
        _G.CurEventParam = _G.SSTParseParam(param_def)
        for _, eventdata in ipairs(infos) do
          local callback = eventdata.callback
          if eventdata.modpacketid then
            _G.SSTFillPluginData(param, param_def, eventdata.modpacketid)
          end
          _G.SSTParseParamEx(_G.CurEventParam, param, eventdata.modpacketid)
          param.CurEventParam = _G.CurEventParam
          callback(param)
        end
        _G.CurEventParam = {}
      end
    end
  end,
  triggerCustomEvent = function(self, eventname, eventparams)
    local param = eventparams and copy_table(eventparams) or {}
    local tarTab = self:getCustomEventFuncList(eventname) or {}
    for _, callFunc in pairs(tarTab) do
      callFunc(param)
    end
  end,
  getCustomEventFuncList = function(self, eventname)
    return self.customEventFunc[eventname]
  end,
  clearCustomEventFuncList = function(self, eventname)
    self.customEventFunc[eventname] = {}
  end,
  clearAllCustomEventFuncList = function(self)
    self.customEventFunc = {}
    self.AiCustomTriggerEvent = {}
  end,
  addCustomEventFunc = function(self, eventname, func)
    local tmpTab = self.customEventFunc[eventname] or {}
    for _, value in pairs(tmpTab) do
      if value == func then
        return
      end
    end
    table.insert(tmpTab, func)
    self.customEventFunc[eventname] = tmpTab
  end,
  removeCustomEventFunc = function(self, msgid, func)
    local tmpTab = self.customEventFunc[msgid] or {}
    for index, value in pairs(tmpTab) do
      if value == func then
        tmpTab[index] = nil
        break
      end
    end
  end,
  addAICustomEventFunc = function(self, eventname, func)
    if not self.AiCustomTriggerEvent[eventname] then
      self:addBoardCustomEventFunc(eventname, func)
      self.AiCustomTriggerEvent[eventname] = 1
    end
  end,
  IsCustomEvent = function(self, event)
    if not event or event == "" then
      return false
    end
    if self.customEventFunc[event] then
      return true
    end
    if not next(self.EventMsg) then
      for index, value in pairs(TriggerFactorToEvent) do
        if type(value) == "table" then
          self.EventMsg[value[1]] = index
        elseif type(value) == "string" then
          self.EventMsg[value] = index
        end
      end
    end
    if self.EventMsg[event] then
      return false
    end
    return true
  end
}, class.Base)
