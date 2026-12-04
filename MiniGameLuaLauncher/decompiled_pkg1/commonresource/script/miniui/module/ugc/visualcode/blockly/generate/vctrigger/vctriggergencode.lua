local VCTriggerGenCode = Class("VCTriggerGenCode")
local VisualCodeApiProxy = _G.VisualCodeApiProxy
local instance

function VCTriggerGenCode:GetInst()
  if instance == nil then
    instance = ClassList.VCTriggerGenCode.instance()
  end
  return instance
end

function VCTriggerGenCode:Init()
  self.version = "2023-1-3"
  self.versionV2 = "2019-11-5"
  self.versionheader = "-- version: "
  self.miniheader = "-- mini: "
  self.modpacketheader = "-- modpacket: "
  self.uipacketheader = "-- uipacket: "
  self.title = "-- title: "
  self.wid = "-- wid: "
  self.descLength = 256
  self.codeHeader = [[
-- description: vcscript

local _vcgid_ = <vcgid>
local _runCountTab_ = {}
local _luascript_f_ = {}
local print = print_console
local EventFunc = {}

]]
  self.codeTail = [[
--set toggle
Trigger.VCCommon:setCanvasStatus(_vcgid_, <vctoggle>)]]
  self.codeMain = [[

EventFunc.EventMain_<vcsid1>_<index1> = function(param)
    local CurEventParam = param.CurEventParam
	local vcsid = [=[<vcsid2>]=]
    if not Trigger.VCCommon:checkVCScriptStatus(_vcgid_, vcsid) then return end

    local logidx = Trigger.Debug:logTriggerBegin()
    if logidx then
        Trigger.Debug:setEventDebugInfo(logidx, {vcgid = _vcgid_ , vcsid=vcsid, paramid = <cfgID>, eventidx=<index2>, curparams=CurEventParam})
    end

    param.vcsid = vcsid
    threadpool:work(function()
        _runCountTab_[vcsid] = (_runCountTab_[vcsid] or 0) + 1
        if _runCountTab_[vcsid] <= 250 then
            local status, err = pcall(function()
                EventFunc.Main_<vcsid3>(param, nil, logidx, CurEventParam)
            end)
            if not status then
                error(err)
            end
        else
            print("EventMain_" .. vcsid .. " func over 250 times")
        end

        -- reset
        _runCountTab_[vcsid] = _runCountTab_[vcsid] - 1
        if logidx then
            Trigger.Debug:logTriggerEnd(logidx)
        end
    end)
end
]]
  self.codeMainWithParam = [[

EventFunc.EventMain_<vcsid1> = function(param, eventidx, eventparams)
    local CurEventParam = param.CurEventParam
	local vcsid = [=[<vcsid2>]=]
    if not Trigger.VCCommon:checkVCScriptStatus(_vcgid_, vcsid) then return end

    local logidx = Trigger.Debug:logTriggerBegin()
    if logidx then
        Trigger.Debug:setEventDebugInfo(logidx, {vcgid = _vcgid_ , vcsid=vcsid, paramid = <cfgID>, eventidx=eventidx, eventparams=eventparams, curparams=CurEventParam})
    end

    param.vcsid = vcsid
    threadpool:work(function()
        _runCountTab_[vcsid] = (_runCountTab_[vcsid] or 0) + 1
        if _runCountTab_[vcsid] <= 250 then
            local status, err = pcall(function()
                EventFunc.Main_<vcsid3>(param, nil, logidx, CurEventParam)
            end)
            if not status then
                error(err)
            end
        else
            print("EventMain_" .. vcsid .. " func over 250 times")
        end

        -- reset
        _runCountTab_[vcsid] = _runCountTab_[vcsid] - 1
        if logidx then
            Trigger.Debug:logTriggerEnd(logidx)
        end
    end)
end
]]
  self.codeMainBegin = [[
EventFunc.EventMain_<vcsid>_<index> = function(param)
	local paramarr = {}
    local paramidx = 0
]]
  self.codeMainEnd = [[
        EventFunc.EventMain_<vcsid>(param, <index>, paramarr)
end
]]
  self.eventFuncCell = [[
    do
        local key = "<key>"
        local val = param[key]
        local v2 = <value>
        if val == nil then
            return
        end
        local ret = <func>
        if ret == nil then
            ret = (v2 == val)
        elseif type(ret) == "function" then
            ret = ret(val, v2)
        end
        if not ret then
            return
        end
        paramidx = paramidx + 1
        paramarr[paramidx] = val
    end
]]
  self.mainBeg = [[
EventFunc.Main_<vcsid> = function(param, reqdisable, logidx, curparams)
    local CurEventParam = curparams or {}
    local vcsid = param.vcsid or 1
    local _exeObjid_ = nil
    local _listenfuncs_ = {}
    local v1,v2,v3,v4,v5,v6 = nil,nil,nil,nil,nil,nil;
    local ret_1,ret_2 = nil,nil;
]]
  self.mainEnd = [[

end
]]
  self.registCodeDef = [[

Trigger:setTriggerActiveAndFunc([=[<vcsid>]=], <toggle>, function(reqdisable, data, logidx)
    local vcsid = [=[<vcsid>]=]
    _runCountTab_[vcsid] = (_runCountTab_[vcsid] or 0) + 1
    if _runCountTab_[vcsid] <= 50 then
        local status, err = pcall(function()
            EventFunc.Main_<vcsid1>({}, reqdisable, logidx, data and data.curparams)
        end)
        if not status then
            error(err)
        end
    else
        print("EventMain_" .. vcsid .. " func over 50times")
    end
    -- reset
    _runCountTab_[vcsid] = _runCountTab_[vcsid] - 1
end)]]
  self.luaScriptName = "luascript_<vcsid>"
  self.luaScript = [[
local function <funcname>()
    local fidx = [=[<funcname>]=]
    local luascript = <script>
    local scriptname = <scriptname>

    local f = _luascript_f_[fidx]
    if not f then
        f = LoadLuaScript(luascript, scriptname)
        _luascript_f_[fidx] = f
    end
    if f then
        f(_mod_, _modpacketid_)
    end
end
]]
end

function VCTriggerGenCode:CheckVersion(ver)
  local curver = self:VersionToNumber(ver)
  local v2 = self:VersionToNumber(self.versionV2)
  if curver >= v2 and v2 ~= 0 then
    return true
  end
  return false
end

function VCTriggerGenCode:CheckScriptMini(scriptmini, ver2plus)
  local wid = UGCGetInst("UGCMgr"):GetCurOwid()
  if wid == 9999901 then
    return true
  end
  if not scriptmini or string.len(scriptmini) == 0 then
    return true
  end
  local miniid = tonumber(scriptmini) or 0
  local mapmini = tonumber(UGCGetInst("UGCMgr"):GetWorldUin()) or 0
  if miniid == 0 or mapmini == 0 then
    return false
  end
  if miniid == mapmini then
    return true
  end
  if UGCGetInst("UGCMgr"):IsTempMap() then
    if WorldMgr and WorldMgr.IsUinInHistoryList then
      return WorldMgr:IsUinInHistoryList(wid, scriptmini)
    end
    return true
  end
  if not ver2plus and 1000000000 < mapmini and miniid == mapmini - 1000000000 then
    return true
  end
  if self.toolInfoUin and 0 < self.toolInfoUin and self.toolInfoUin == mapmini then
    return true
  end
  return false
end

function VCTriggerGenCode:VersionToNumber(self, content)
  if not content then
    return 0
  end
  local val = {}
  local begi = 1
  local begi2, endi2
  for i = 1, 3 do
    begi2, endi2 = string.find(content, "-", begi)
    if begi2 and begi < begi2 then
      val[i] = tonumber(string.sub(content, begi, begi2 - 1))
      begi = begi2 + 1
    elseif not begi2 then
      val[i] = tonumber(string.sub(content, begi))
    end
  end
  if not (val[1] and val[2]) or not val[3] then
    return 0
  end
  return (val[1] * 100 + val[2]) * 100 + val[3]
end

function VCTriggerGenCode:GetEventInfo(id, cfg)
  local eventinfo = VisualCodeApiProxy:GetEventInfo(id)
  if not eventinfo then
    return
  end
  local eventname, defparams
  local infotype = type(eventinfo)
  local method = eventinfo.method
  if infotype == "string" then
    eventname = eventinfo
    local num = _G.TriggerEventNameWithParamNum[id]
    if num and cfg.messages and cfg.messages[1] and cfg.messages[1].args and num == #cfg.messages[1].args then
      for i = 1, num do
        local param = cfg.messages[1].args[i]
        if param and param.valuetype == 2 and (type(param.value) == "string" or type(param.value) == "number") then
          eventname = string.gsub(eventname, "<" .. i .. ">", param.value, 1)
        end
      end
    end
  elseif infotype == "table" then
    if eventinfo.nameFn then
      if VisualCodeApiProxy and VisualCodeApiProxy[eventinfo.nameFn] then
        eventname = VisualCodeApiProxy[eventinfo.nameFn](VisualCodeApiProxy, cfg)
      end
      if eventname and eventinfo.exname then
        eventname = eventname .. eventinfo.exname
      end
    else
      defparams = {}
      if eventinfo[1] then
        eventname = eventinfo[1]
      end
      for idx = 2, #eventinfo do
        defparams[idx - 1] = eventinfo[idx]
      end
    end
  end
  if not eventname then
    return
  end
  return eventname, defparams
end

function VCTriggerGenCode:GenCodeDescHeader(sstype, name)
  local function addDescInfo(desc, descheader, descinfo)
    return desc .. descheader .. tostring(descinfo) .. "\n"
  end
  
  local desc = ""
  if sstype then
    if not name or name == "" then
      name = "visualcode script"
    end
    desc = addDescInfo(desc, self.versionheader, self.version)
    desc = addDescInfo(desc, self.miniheader, UGCGetInst("UGCMgr"):GetWorldUin())
    desc = addDescInfo(desc, self.title, name)
    desc = addDescInfo(desc, self.wid, UGCGetInst("UGCMgr"):GetCurOwid())
    if sstype.modpacketid then
      desc = addDescInfo(desc, self.modpacketheader, sstype.modpacketid)
    elseif sstype and sstype.require and sstype.require.coustomuiid then
      desc = addDescInfo(desc, self.uipacketheader, sstype.require.coustomuiid)
    end
  end
  return desc
end

function VCTriggerGenCode:RemoveDescHeader(content, sstype, wid)
  local function delDescInfo(content, descheader)
    local descinfo = ""
    
    local desc = string.sub(content, 1, self.descLength)
    local begi, endi = string.find(desc, descheader)
    if begi and endi then
      local begn, endn = string.find(desc, "\n", endi + 1)
      if begn and endn then
        descinfo = string.sub(desc, endi + 1, endn - 1)
        if 1 < begi then
          content = string.sub(content, 1, begi - 1) .. string.sub(content, endn + 1)
        else
          content = string.sub(content, endn + 1)
        end
      end
    end
    return content, descinfo
  end
  
  local varinfo, miniinfo, modpacketidinfo, uipacketidinfo, widinfo
  content, varinfo = delDescInfo(content, self.versionheader)
  content, miniinfo = delDescInfo(content, self.miniheader)
  content, modpacketidinfo = delDescInfo(content, self.modpacketheader)
  content, uipacketidinfo = delDescInfo(content, self.uipacketheader)
  content, widinfo = delDescInfo(content, self.wid)
  if uipacketidinfo and uipacketidinfo ~= "" then
    uipacketidinfo = StringSplit(uipacketidinfo, "_")[1]
  end
  local descCfg = {}
  if sstype then
    if varinfo == self.version then
      descCfg.version = 0
    elseif self:CheckVersion(varinfo) then
      descCfg.version = 2
    else
      descCfg.version = 1
    end
    if descCfg.version ~= 0 then
      local wdesc = AccountManager:findWorldDesc(wid)
      local uin = AccountManager:getUin()
      if wdesc and wdesc.realowneruin == uin and uin ~= nil and 0 < uin then
      else
        descCfg.version = 0
      end
    end
    local ver2plus = descCfg.version == 0 or 1 < descCfg.version
    if self:CheckScriptMini(miniinfo, ver2plus) then
      descCfg.mini = true
    elseif ScriptSupportFunc:checkIsChannel999() then
      descCfg.mini = true
    else
      descCfg.mini = false
    end
    local modpacketid = sstype.modpacketid or ""
    local coustomuiid = sstype and sstype.require and sstype.require.coustomuiid or ""
    if modpacketid ~= "" and modpacketidinfo ~= "" and modpacketidinfo == modpacketid then
      descCfg.modpacket = true
    elseif coustomuiid ~= "" and uipacketidinfo ~= "" and uipacketidinfo == coustomuiid then
      descCfg.modpacket = true
    else
      descCfg.modpacket = false
    end
    if sstype.logic2 then
      content, descCfg.title = delDescInfo(content, self.title)
    end
  end
  return content, descCfg
end

function VCTriggerGenCode:GenCodeHeader(vcgid, sstype, name)
  local code1 = self:GenCodeDescHeader(sstype, name)
  local code2 = string.gsub(self.codeHeader, "<vcgid>", "[=[" .. vcgid .. "]=]")
  return code1 .. code2
end

function VCTriggerGenCode:GenCodeTail(toggle)
  local code = string.gsub(self.codeTail, "<vctoggle>", tostring(toggle))
  return code
end

function VCTriggerGenCode:GenCodeMain(cfgid, index, eventid)
  local noparam = 0 < index
  local code = string.gsub(noparam and self.codeMain or self.codeMainWithParam, "<vcsid1>", cfgid)
  code = string.gsub(code, "<vcsid2>", cfgid)
  code = string.gsub(code, "<vcsid3>", cfgid)
  if noparam then
    index = index or 1
    code = string.gsub(code, "<index1>", index)
    code = string.gsub(code, "<index2>", index)
  end
  code = string.gsub(code, "<cfgID>", eventid, 1)
  return code
end

function VCTriggerGenCode:GenCodeEventParams(params, defparams)
  if type(params) == "table" and params[1] then
    local content = ""
    for idx, value in ipairs(params) do
      local cellcode = self:GenCodeEventParamCell(defparams, value, idx)
      if cellcode then
        content = content .. cellcode
      end
    end
    return content
  else
    return self:GenCodeEventParamCell(defparams, params)
  end
end

function VCTriggerGenCode:GenCodeEventParamCell(defparams, param, idx)
  idx = idx or 1
  local key = defparams[idx]
  GetInst("VCGenerateCode"):SetTranslateState(false, param.id)
  local value = GetInst("VCGenerateCode"):BlockCfgToCode(param, 0)
  GetInst("VCGenerateCode"):SetTranslateState(true)
  local func = "nil"
  if type(key) == "table" then
    func = key.func
    key = key.key
  end
  if key and value then
    local cell = self.eventFuncCell
    cell = string.gsub(cell, "<key>", key)
    cell = string.gsub(cell, "<value>", value)
    cell = string.gsub(cell, "<func>", func)
    return cell
  end
  return ""
end

function VCTriggerGenCode:GenRunMainBegin(cfgid)
  local code = string.gsub(self.mainBeg, "<vcsid>", cfgid)
  return code
end

function VCTriggerGenCode:GenRunMainEnd(cfgid)
  return self.mainEnd
end

function VCTriggerGenCode:GenRegistCode(cfgid, toggle)
  local code = string.gsub(self.registCodeDef, "<vcsid>", cfgid)
  code = string.gsub(code, "<toggle>", tostring(toggle))
  code = string.gsub(code, "<vcsid1>", cfgid)
  return code
end

function VCTriggerGenCode:GenSpecialCode(value, valuetype)
  if not valuetype then
    return
  end
  if valuetype == VisualCodeDef.ParamType.Variable then
    return "class.TriggerVarLibVar2.new(" .. value .. ").Data"
  elseif valuetype == VisualCodeDef.ParamType.Option then
    local info = VisualCodeApiProxy:GetEnumFuncInfo(value)
    if info then
      return self:GenExeobjDir(info)
    else
      return value
    end
  elseif valuetype == VisualCodeDef.ParamType.Object then
    return "Trigger.ObjLib:getObjWithKey(" .. value .. ")"
  end
end

function VCTriggerGenCode:GenExeobjDir(info)
  local method, dirtype = unpack(info)
  return method .. "(_exeObjid_, " .. tostring(dirtype) .. ")"
end

function VCTriggerGenCode:GenCodeMainWithParam(cfgid, index, params, defparams, eventid)
  local code1 = string.gsub(self.codeMainBegin, "<vcsid>", cfgid)
  code1 = string.gsub(code1, "<index>", index or 1)
  local code2 = self:GenCodeEventParams(params, defparams)
  local code3 = string.gsub(self.codeMainEnd, "<vcsid>", cfgid)
  code3 = string.gsub(code3, "<index>", index or 1)
  local code = code1 .. code2 .. code3
  code = string.gsub(code, "<cfgID>", eventid, 1)
  return code
end

function VCTriggerGenCode:GenCodeForLuaScript(cfgid, value)
  local title, content = GetInst("VisualCodeDataManager"):GetScriptTitleContentByValue(1050, value)
  local ok, script = ScriptSupportCtrl:dataToCode(content)
  if not ok then
    assert(false)
    return ""
  end
  local scriptname = title or "no name"
  local num
  for i = 1, 20 do
    local strFlag = "]" .. string.rep("=", i) .. "]"
    if not string.find(scriptname, strFlag) then
      num = i
      break
    end
  end
  if num then
    scriptname = ("[" .. string.rep("=", num) .. "[\n") .. scriptname .. "]" .. string.rep("=", num) .. "]"
  end
  local funcname = self.luaScriptName
  funcname = string.gsub(funcname, "<vcsid>", cfgid)
  local funccode = self.luaScript
  funccode = string.gsub(funccode, "<funcname>", funcname)
  local ix1, ix2 = string.find(funccode, "<script>")
  if ix1 and ix2 then
    funccode = string.sub(funccode, 1, ix1 - 1) .. script .. string.sub(funccode, ix2 + 1)
  else
    funccode = string.gsub(funccode, "<script>", script, 1)
  end
  funccode = string.gsub(funccode, "<scriptname>", scriptname)
  funccode = funccode .. "\n" .. funcname .. "()"
  return funccode
end
