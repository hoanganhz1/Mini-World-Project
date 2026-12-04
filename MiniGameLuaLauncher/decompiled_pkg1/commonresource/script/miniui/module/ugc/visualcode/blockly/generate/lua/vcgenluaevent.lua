local VCGenLuaEvent = Class("VCGenLuaEvent")
local instance

function VCGenLuaEvent:GetInst()
  if instance == nil then
    instance = ClassList.VCGenLuaEvent.instance()
  end
  return instance
end

function VCGenLuaEvent:Init()
end

function VCGenLuaEvent:Register()
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "test_event_GameStart")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenCommonEventCode")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenEventArgCode")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenListenMsg")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenCustomEventArgRefer")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "GenForEachArgRefer")
end

function VCGenLuaEvent:test_event_GameStart(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  local ActionName = "EventMain_" .. cfg.id
  code = code .. "local function" .. " " .. ActionName .. "(param)" .. "\n"
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.nextBlock, tabCount + 1)
  code = code .. [[

end]]
  code = code .. "\n" .. "ScriptSupportEvent:registerEvent('Game.Start', " .. ActionName .. ")"
  return code
end

function VCGenLuaEvent:GenListenMsg(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local msgid = GetInst("VCTriggerGenCode"):GetEventInfo(cfg.ID or 0, cfg)
  if not msgid or msgid == "" then
    return ""
  end
  local msgArgList = {}
  if 1 < #cfg.messages[1].args then
    local msgr = GetInst("VCCustomMsgMgr")
    if msgr then
      for i = 2, #cfg.messages[1].args do
        if cfg.messages[1].args[i].name == VCBlockName.CustomMsgArg and cfg.messages[1].args[i].referId ~= nil then
          table.insert(msgArgList, msgr:ConstructCustomEventArgName(cfg.messages[1].args[i].referId))
        end
      end
    end
  end
  local code = ""
  local EventName = msgid
  local ActionName = "EventFunc.Main_" .. cfg.id
  code = code .. ActionName .. " = function" .. "(param,reqdisable, logidx)" .. "\n"
  code = code .. "\tlocal v1,v2,v3,v4,v5,v6 = nil,nil,nil,nil,nil,nil\n"
  code = code .. "\tlocal ret_1,ret_2,_exeObjid_,_listenfuncs_= nil,nil,nil,{}\n"
  code = code .. "\tif not param.customdata then return end \n"
  code = code .. "\tlocal customMsgdata = _G.json2table(param.customdata)\n"
  code = code .. "\tlocal CurEventParam = customMsgdata.curparams or {} \n"
  code = code .. "\tCurEventParam.SelectUIID = CurEventParam.SelectUIID or param.selectuiid \n"
  for index, value in ipairs(msgArgList) do
    code = code .. "\tlocal " .. value .. " = customMsgdata.CustomEventParams and customMsgdata.CustomEventParams[" .. index .. "]\n"
  end
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.nextBlock, tabCount + 1, debug)
  code = code .. [[

end
]]
  code = code .. self:SetMsgFunction(msgid, ActionName, cfg.id)
  local triggerid = cfg.id
  code = code .. GetInst("VCTriggerGenCode"):GenCodeMain(triggerid, 1, cfg.ID)
  ActionName = "EventFunc.EventMain_" .. cfg.id
  code = code .. "ScriptSupportEvent:registerEvent([=[" .. EventName .. "]=], " .. ActionName .. "_1)\n"
  code = code .. GetInst("VCTriggerGenCode"):GenRegistCode(triggerid, cfg.switch)
  return code
end

function VCGenLuaEvent:SetMsgFunction(msgid, funcName, vcsid)
  local code = ""
  code = code .. [[

if Trigger and Trigger.VCCommon and Trigger.VCCommon.addCustomEventFunc then
]]
  code = code .. "\tlocal function CustomEventFunc(...)\n"
  code = code .. "\t\tif not Trigger.VCCommon:checkVCScriptStatus(_vcgid_, [=[" .. vcsid .. "]=]) then return end\n"
  code = code .. "\t\t" .. funcName .. "(...)\n"
  code = code .. "\tend\n"
  code = code .. "\t" .. "Trigger.VCCommon:addCustomEventFunc" .. "([=[" .. msgid .. "]=], CustomEventFunc)\n"
  code = code .. "end"
  return code
end

function VCGenLuaEvent:GenCommonEventCode(cfg, tabCount, debug)
  if not cfg then
    return ""
  end
  local code = ""
  code = code .. GetInst("VCTriggerGenCode"):GenRunMainBegin(cfg.id)
  GetInst("VCGenerateCode"):SetTranslateState(true)
  code = code .. GetInst("VCGenerateCode"):BlockCfgToCode(cfg.nextBlock, tabCount + 1, debug)
  code = code .. GetInst("VCTriggerGenCode"):GenRunMainEnd()
  local EventName, defparams = GetInst("VCTriggerGenCode"):GetEventInfo(cfg.ID or 0, cfg)
  if EventName then
    local triggerid = cfg.id
    local filters = {}
    filters[VCFieldType.LabelBoolean] = 1
    filters[VCFieldType.LabelValue] = 1
    local params = GetInst("VCGenerateCode"):GetBlockParams(cfg.messages, filters)
    if defparams then
      code = code .. GetInst("VCTriggerGenCode"):GenCodeMain(triggerid, 0, cfg.ID)
      code = code .. GetInst("VCTriggerGenCode"):GenCodeMainWithParam(triggerid, 1, params, defparams)
    else
      code = code .. GetInst("VCTriggerGenCode"):GenCodeMain(triggerid, 1, cfg.ID)
    end
    code = code .. "ScriptSupportEvent:registerEvent(\"" .. EventName .. "\"," .. "EventFunc.EventMain_" .. cfg.id .. "_1" .. ")\n"
    code = code .. GetInst("VCTriggerGenCode"):GenRegistCode(triggerid, cfg.switch)
  end
  return code
end

function VCGenLuaEvent:GenEventArgCode(cfg, tabCount)
  if not cfg then
    return ""
  end
  if not cfg.eventArgName then
    return ""
  end
  local code = ""
  if type(cfg.eventArgName) == "table" then
    code = cfg.eventArgName[1]
  else
    code = "param." .. cfg.eventArgName
  end
  return code
end

function VCGenLuaEvent:GenCustomEventArgRefer(cfg, tabCount)
  if not cfg or cfg.extraParam == nil then
    return ""
  end
  local code = ""
  local argname = GetInst("VCCustomMsgMgr"):ConstructCustomEventArgName(cfg.extraParam.msgDefArgId)
  code = code .. argname
  return code
end

function VCGenLuaEvent:GenForEachArgRefer(cfg, tabCount)
  if not cfg or cfg.id == nil and cfg.referId == nil then
    return ""
  end
  local code = ""
  local argname = "arg_"
  if cfg.type == VCSpecialType.ForeachGroupArg then
    argname = argname .. cfg.referId
  else
    argname = argname .. cfg.id
  end
  code = code .. argname
  return code
end
