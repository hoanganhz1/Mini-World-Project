if not class then
  return
end
_G._trigger_insid_ = _G._trigger_insid_ or 1
_G._event_name_id_ = _G._event_name_id_ or 1
local apiTriggerList = {
  World = "TriggerWorld",
  Team = "TriggerTeam",
  Actor = "TriggerActor",
  Player = "TriggerPlayer",
  PlayerGroupIns = "TriggerPlayerGroup",
  Creature = "TriggerCreature",
  CreatureGroupIns = "TriggerCreatureGroup",
  Area = "TriggerArea",
  Item = "TriggerItem",
  Quest = "TriggerQuest",
  Timer = "TriggerTimer",
  Sound = "TriggerSound",
  Block = "TriggerBlock",
  Tool = "TriggerTool",
  Buff = "TriggerBuff",
  VarLib2 = "TriggerVarLib2",
  ObjLib = "TriggerObjLib",
  Graphics = "TriggerGraphics",
  ListenPram = "TriggerListenPram",
  Group = "TriggerGroup",
  UI = "TriggerUI",
  DisPlayBoard = "TriggerDisplayBoard",
  CloudSever = "TriggerCloudSever",
  VCCommon = "VCCommon",
  VCMathLogic = "VCMathLogic",
  Debug = "TriggerDebug",
  MiniCode = "TriggerMiniCode"
}
return class.define("Trigger", {
  constructor = function(self, debugToggle, loadMode)
    local param = {debugToggle = debugToggle}
    for apiKey, apiName in pairs(apiTriggerList) do
      self[apiKey] = class[apiName].new(param)
    end
    self.PlayerGroup = self.PlayerGroupIns:makeObjGroupEx()
    self.CreatureGroup = self.CreatureGroupIns:makeObjGroupEx()
    self.triggerList = {}
    self.triggerFunc = {}
    self.triggerInstanceID = {}
    self.lastCreateEffectId = nil
    self.lastCreateItemId = nil
    self.triggerCache = {}
  end,
  getApiList = function(self)
    local list = {}
    for apiKey, apiName in pairs(apiTriggerList) do
      list[apiKey] = apiName
    end
    return list
  end,
  wait = function(self, second)
    second = second or 0
    return threadpool:wait(second)
  end,
  stop = function(self)
    self.lastCreateEffectId = nil
    self.lastCreateItemId = nil
    self:clearTriggerInsID()
    if self.triggerCache then
      self.triggerCache = {}
    end
    for apiKey, apiName in pairs(apiTriggerList) do
      if self[apiKey] and type(self[apiKey].stop) == "function" then
        self[apiKey]:stop()
      end
    end
  end,
  defaultMethod = function(self, ...)
    print("== <Trigger> error!!! can not found the method ==")
    print(...)
    assert(false)
  end,
  newTriggerInsID = function(self)
    local insid = _G._trigger_insid_
    _G._trigger_insid_ = _G._trigger_insid_ + 1
    self.triggerInstanceID[insid] = true
    return insid
  end,
  delTriggerInsID = function(self, insid)
    self.triggerInstanceID[insid] = nil
  end,
  checkTriggerInsID = function(self, insid)
    return self.triggerInstanceID[insid]
  end,
  clearTriggerInsID = function(self)
    self.triggerInstanceID = {}
  end,
  spliceModpacketID = function(self, triggerid)
    if __modpacketid__ and triggerid and triggerid ~= "" then
      return triggerid .. "_" .. __modpacketid__
    end
    return triggerid
  end,
  getTriggerFunc = function(self, triggerid)
    local tmpid = self:spliceModpacketID(triggerid)
    return self.triggerFunc[tmpid]
  end,
  setTriggerFunc = function(self, triggerid, func)
    if triggerid and triggerid ~= "" then
      local tmpid = self:spliceModpacketID(triggerid)
      self.triggerFunc[tmpid] = func
    end
  end,
  getTriggerActive = function(self, triggerid)
    local tmpid = self:spliceModpacketID(triggerid)
    return self.triggerList[tmpid]
  end,
  setTriggerActive = function(self, triggerid, toggle)
    if triggerid and triggerid ~= "" then
      local tmpid = self:spliceModpacketID(triggerid)
      self.triggerList[tmpid] = toggle
    end
  end,
  setTriggerActiveAndFunc = function(self, triggerid, toggle, func)
    if triggerid and triggerid ~= "" then
      local tmpid = self:spliceModpacketID(triggerid)
      self.triggerList[tmpid] = toggle
      self.triggerFunc[tmpid] = func
    end
  end,
  setTriggerListActive = function(self, triggerids, toggle)
    if type(triggerids) ~= "table" then
      return
    end
    for _, v in ipairs(triggerids) do
      local tv = self:spliceModpacketID(v)
      self.triggerList[tv] = toggle
    end
  end,
  clearTriggerActor = function(self)
    self.triggerList = {}
  end,
  exeTrigger = function(self, triggerid, reqenable, data, logidx)
    if not triggerid then
      return false
    end
    local time = os.time()
    if not self.triggerCache[triggerid] then
      self.triggerCache[triggerid] = {repeatExeCount = 0, startTime = time}
    end
    self.triggerCache[triggerid].repeatExeCount = self.triggerCache[triggerid].repeatExeCount + 1
    if self.triggerCache[triggerid].repeatExeCount > 1000 and time - self.triggerCache[triggerid].startTime <= 2 then
      return
    elseif time - self.triggerCache[triggerid].startTime > 2 then
      self.triggerCache[triggerid].repeatExeCount = 1
      self.triggerCache[triggerid].startTime = time
    end
    local reqdisable = reqenable == false
    local func = self:getTriggerFunc(triggerid)
    if func then
      func(reqdisable, data, logidx)
    end
  end,
  exeTriggerTimes = function(self, begv, endv, triggerid, data, insid)
    if not triggerid then
      return false
    end
    for i = begv, endv do
      if not insid or self:checkTriggerInsID(insid) then
        self:exeTrigger(triggerid, nil, data)
      end
    end
  end,
  createNewEventName = function(self)
    local name = "EventName_" .. tostring(_G._event_name_id_)
    _G._event_name_id_ = _G._event_name_id_ + 1
    return name
  end,
  regOnceTrigger = function(self, eventname, triggerid, reqenable)
    local func = self:getTriggerFunc(triggerid)
    if func then
      local eventins = GameVM.ScriptSupportEvent:regDynamicEventOnce(eventname, function()
        local logidx = GameVM.Trigger and GameVM.Trigger.Debug:logTriggerBegin()
        if logidx then
          GameVM.Trigger.Debug:setTriggerid(logidx, triggerid)
          GameVM.Trigger.Debug:setTriggerEvent(logidx, 0)
        end
        local data = {
          curparams = CurEventParam and copy_table(CurEventParam)
        }
        threadpool:work(function()
          GameVM.Trigger:exeTrigger(triggerid, reqenable, data, logidx)
        end)
      end)
      return eventins
    end
  end,
  unregTrigger = function(self, eventname, eventins)
    GameVM.ScriptSupportEvent:unregEvent(eventname, eventins)
  end,
  checkOriginIdInMap = function(self, typename, pluginid)
    if not __modpacketid__ or __modpacketid__ == "" then
      return pluginid
    end
    pluginid = SSClassMainManager:CheckOriginPluginidInMap(__modpacketid__, typename, pluginid)
    return pluginid
  end,
  checkOriginIdInMap_block = function(self, pluginid)
    local id = self:checkOriginIdInMap("block", pluginid)
    return 0 < id and pluginid or nil
  end,
  checkOriginIdInMap_item = function(self, pluginid)
    local id = self:checkOriginIdInMap("item", pluginid)
    return 0 < id and pluginid or nil
  end,
  checkOriginIdInMap_actor = function(self, pluginid)
    local id = self:checkOriginIdInMap("actor", pluginid)
    return 0 < id and pluginid or nil
  end,
  checkOriginIdInMap_status = function(self, pluginid)
    local ok, buffid, bufflvl = GameVM.Buff:getBuffData(pluginid)
    if ok == ErrorCode.OK then
      buffid = self:checkOriginIdInMap("status", buffid)
      if 0 < buffid then
        return pluginid
      end
    end
    return nil
  end,
  tick = function(self)
  end,
  getLastCreateEffectId = function(self)
    return self.lastCreateEffectId
  end,
  setLastCreateEffectId = function(self, id)
    if not id or id <= 0 then
      return
    end
    self.lastCreateEffectId = id
  end,
  getLastCreateItemId = function(self)
    return self.lastCreateItemId
  end,
  setLastCreateItemId = function(self, id)
    if not id or id <= 0 then
      return
    end
    self.lastCreateItemId = id
  end,
  SplitStr = function(self, str, mark, index)
    local ret, rstr = GameVM.Game:splitStr(str, mark)
    if ret == ErrorCode.OK then
      return rstr[index]
    end
    return ""
  end,
  getStringInJson = function(self, str, key)
    local ret, rstr = GameVM.Game:getStringInJson(str, key)
    return rstr
  end
}, class.Base)
