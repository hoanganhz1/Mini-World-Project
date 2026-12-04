if not class then
  return
end
class.define("VCCommon", {
  constructor = function(self)
    self.canvaslist = {}
    self.customEventFunc = {}
  end,
  setCanvasStatus = function(self, vcgid, toggle)
    if not vcgid then
      return
    end
    self.canvaslist[vcgid] = toggle
  end,
  getCanvasStatus = function(self, vcgid)
    if not vcgid then
      return false
    end
    return self.canvaslist[vcgid]
  end,
  checkVCScriptStatus = function(self, vcgid, vcsid)
    local ret = self:getCanvasStatus(vcgid) and Trigger:getTriggerActive(vcsid)
    return ret
  end,
  checkEventFinish = function(self, val)
    local val2 = CurEventParam.EventExeResult
    local val3 = CurEventParam.EventADName
    if val == nil or val2 == nil or val3 == nil then
      return false
    end
    return val == val2
  end,
  checkBlockDir = function(self, pos, dir, val)
    if pos == nil or dir == nil or val == nil then
      return false
    end
    local relDir = Trigger.Block:getBlockDir(pos)
    if val and relDir == dir then
      return true
    elseif not val and relDir ~= dir then
      return true
    end
    return false
  end,
  dispatchCustomEventAsync = function(self, msgid, ...)
    if msgid == nil then
      return ErrorCode.FAILED
    end
    local td = {
      ...
    }
    local customdata = {}
    local num = select("#", ...)
    if 0 < num then
      local exData = td[num]
      if type(exData) == "table" and exData.curparams and exData.param then
        for key, value in pairs(exData) do
          customdata[key] = value
        end
        table.remove(td, num)
      end
      customdata.CustomEventParams = td
    end
    local data = {
      customdata = _G.table2json(customdata)
    }
    return GameVM.Game:dispatchEvent(msgid, data)
  end,
  dispatchCustomEvent = function(self, msgid, ...)
    if msgid == nil then
      return
    end
    local td = {
      ...
    }
    local customdata = {}
    local num = select("#", ...)
    if 0 < num then
      local exData = td[num]
      if type(exData) == "table" and exData.curparams and exData.param then
        for key, value in pairs(exData) do
          customdata[key] = value
        end
        table.remove(td, num)
      end
      customdata.CustomEventParams = td
    end
    local data = {
      customdata = _G.table2json(customdata)
    }
    return GameVM.ScriptSupportEvent:triggerCustomEvent(msgid, data)
  end,
  addCustomEventFunc = function(self, msgid, func)
    if msgid == nil then
      return
    end
    return GameVM.ScriptSupportEvent:addCustomEventFunc(msgid, func)
  end,
  removeCustomEventFunc = function(self, msgid, func)
    msgid = msgid or ""
    return GameVM.ScriptSupportEvent:removeCustomEventFunc(msgid, func)
  end,
  dispatchCloudCustomEvent = function(self, msgid, ...)
    if msgid == nil then
      return ErrorCode.FAILED
    end
    local td = {
      ...
    }
    local data = {CustomEventParams = td}
    return GameVM.CloudSever:SendSeverMsg(msgid .. ".sever", data)
  end
}, class.Base)
