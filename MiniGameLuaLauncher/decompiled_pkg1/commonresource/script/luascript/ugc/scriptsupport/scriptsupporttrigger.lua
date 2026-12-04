local defCode = {}
defCode.funcName = "func_<index>"
defCode.jsonStrName = "jsonStr_<index>"
defCode.jsonStr = [[
local function <funcname>()
    local json = [=[<json>]=]
    local ok, t = pcall(JSON.decode, JSON, json)
    if ok then
        return t
    end
end
]]
defCode.luaStrName = "luastr_<index>"
defCode.luaStr = [[
local function <funcname>()
    return <code>
end
]]
defCode.luaScriptName = "luascript_<index>"
defCode.luaScript = [[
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
defCode.normalName = "normal_<index>"
defCode.normal = [[
local function <funcname>()
    return <code>
end
]]
defCode.codeHeader = [[
-- description: trigger code

local _triggerid_ = "<triggerid>"
local _toggle_ = <toggle>
local _runCount_ = 0
local _luascript_f_ = {}
local print = print_console
]]
defCode.mainBeg = [[
local function main(param, reqdisable, logidx, curparams)
    -- check count
    _runCount_ = _runCount_ + 1
    if _runCount_ > 50 then
        _runCount_ = 50
        return
    end

    -- local param
    local CurEventParam = curparams and copy_table(curparams) or {}
    local _ins_id_ = Trigger and Trigger:newTriggerInsID() or -1
    local _status_idx_ = 0
    local _exeObjid_ = nil
    local _listenfuncs_ = {}

]]
defCode.mainEnd = [[

    -- execute
    local ret = reqdisable or ConditionMain()
    if ret then
        ActionMain()
    end

    -- reset
    _runCount_ = _runCount_ - 1

    if Trigger and _ins_id_ > 0 then
        Trigger:delTriggerInsID(_ins_id_)
    end

    if logidx then
        Trigger.Debug:logTriggerEnd(logidx)
    end
end

if Trigger and Trigger.setTriggerFunc then
    Trigger:setTriggerActiveAndFunc(_triggerid_, _toggle_, function(reqdisable, data, logidx)
        local curparams = data and data.curparams
        main({}, reqdisable, logidx, curparams)
    end)
end

local function EventMain(param, eventidx, eventparams, curparams)
    if not Trigger or not Trigger:getTriggerActive(_triggerid_) then
        return
    end

    local logidx = Trigger and Trigger.Debug:logTriggerBegin()
    if logidx then
        Trigger.Debug:setTriggerid(logidx, _triggerid_)
        Trigger.Debug:setTriggerEvent(logidx, eventidx)
        Trigger.Debug:setTriggerEventParams(logidx, eventparams)
        Trigger.Debug:setTriggerOtherParams(logidx, curparams)
    end

    threadpool:work(function()
        main(param, nil, logidx, CurEventParam)
    end)
end

]]
defCode.eventCell = [[
ScriptSupportEvent:registerEvent_NoError([=[<eventname>]=], <funcname>)

]]
defCode.eventFuncBeg = [[
local function <funcname>(param)
    local paramarr = {}
    local paramidx = 0
]]
defCode.eventFuncEnd = [[
    EventMain(param, <index>, paramarr, CurEventParam)
end
]]
defCode.eventFuncCell = [[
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
defCode.conditionBeg = [[
local function ConditionMain()
    if not Trigger then
        return false
    end

    local cellresult = true

]]
defCode.conditionEnd = [[
    return cellresult
end

]]
defCode.conditionCell = [[
    if cellresult then
        _status_idx_ = <index>

        local status, ret = pcall(function()
            return <func>
        end)

        if not status then
            print('--- [sstrigger] condition Warnning!!! --', _status_idx_, ret)
            --Game:msgBox('[condition] Warnning idx =' .. tostring(_status_idx_) .. '\n'.. ret)
            cellresult = false
        else
            cellresult = ret and true or false
        end

        if logidx then
            Trigger.Debug:setTriggerConditionResult(logidx, _status_idx_, cellresult)
        end
        _status_idx_ = 0
    end
]]
defCode.actionBeg = [[
local function ActionMain()
    print("_triggerid_:", _triggerid_)
]]
defCode.actionEnd = [[
end

]]
defCode.actionCell = [[
    if Trigger and Trigger:checkTriggerInsID(_ins_id_) then
        _status_idx_ = <index>
        _exeObjid_ = nil
        local cellresult = true

        local status, err = pcall(function()
            return <func>
        end)

        if not status then
            print('--- [sstrigger] action Warnning!!! --', _status_idx_, err)
            --Game:msgBox('[action] Warnning idx =' .. tostring(_status_idx_) .. '\n'.. err)
            cellresult = false
        else
            cellresult = (err == nil or err) and true or false
        end

        if logidx then
            Trigger.Debug:setTriggerActionResult(logidx, _status_idx_, cellresult)
        end

        _status_idx_ = 0
        _exeObjid_ = nil

        --exit code
        if err == 1003 then
            print("thread exit 1003")
            return err
        end
    end
]]
_G.ScriptSupportTrigger = {
  enumFactorID = 999999,
  resourceFactorID = 999998,
  varFactorID = 999997,
  objFactorID = 999996,
  triggerFactorID = 999995,
  scriptFactorID = 999994,
  devgoodsFactorID = 999993,
  factorToMath = {
    [10011] = {
      "makeCodeForLogicOpt",
      ".."
    },
    [10012] = {
      "makeCodeForOneValueOpt",
      "tostring"
    },
    [10013] = "makeCodeForLogic",
    [10014] = "makeCodeForLogic",
    [10023] = "makeCodeForLogic",
    [10025] = {
      "ParseAnyValue"
    },
    [10038] = {
      "makeCodeForOneValueOpt",
      "tonumber"
    },
    [10029] = "makeCodeForGroupValue",
    [10030] = "makeCodeForGroupValue",
    [10031] = "makeCodeForGroupValue",
    [20001] = "makeCodeForLogic",
    [20002] = {
      "makeCodeForLogicOpt",
      "%"
    },
    [20003] = "makeCodeForRandom",
    [20004] = "makeCodeForMaxMin",
    [20005] = {
      "makeCodeForLogicOpt",
      "/"
    },
    [20006] = "makeCodeForPosAxis",
    [20009] = "makeCodeForPowerOpt",
    [20010] = "makeCodeForExtractOpt",
    [20011] = "makeCodeForAbsoluteValue",
    [20012] = "makeCodeForTrigonometricFunction",
    [20013] = "makeCodeForFixedBaseLogarithm",
    [20014] = "makeCodeForUnFixedBaseLogarithm",
    [20015] = "makeCodeForRoundInt",
    [20016] = "makeCodeForDegreeConvertToRadian",
    [20017] = "makeCodeForLogicAnd",
    [20018] = "makeCodeForLogicOr",
    [20019] = "makeCodeForLogicXor",
    [20020] = "makeCodeForLogicNot",
    [20021] = "makeCodeForLogic",
    [30001] = "makeCodeForCurTime",
    [30003] = "makeCodeForGravity",
    [40001] = "makeCodeForTeamAttr",
    [40002] = "makeCodeForLogic",
    [50001] = "makeCodeForPlayerPos",
    [50003] = "makeCodeForPlayerAttr",
    [50008] = "makeCodeForLogic",
    [50009] = {
      "makeCodeForMethodResult13",
      50009
    },
    [50010] = {
      "makeCodeForMethodResult13",
      50010
    },
    [50011] = {
      "makeCodeForMethodResult13",
      50011
    },
    [50019] = "makeCodeForPrivateVar",
    [50020] = "makeCodeForPrivateVar",
    [50021] = "makeCodeForPrivateVar",
    [50022] = "makeCodeForPrivateVar",
    [50023] = "makeCodeForPrivateVar",
    [50024] = "makeCodeForPrivateVar",
    [50025] = "makeCodeForPrivateVar",
    [50026] = "makeCodeForPrivateVar",
    [50027] = "makeCodeForPrivateVar",
    [50028] = "makeCodeForPrivateVar",
    [50029] = "makeCodeForPrivateVar",
    [50030] = "makeCodeForPrivateVar",
    [50031] = "makeCodeForPrivateVar",
    [50032] = "makeCodeForPrivateVar",
    [50035] = {
      "ParseAnyValue"
    },
    [50036] = {
      "ParseAnyValue"
    },
    [50038] = "makeCodeForGroupValue",
    [50039] = "makeCodeForPrivateGroupValue",
    [50040] = "makeCodeForPrivateGroupValue",
    [50041] = "makeCodeForPrivateGroupValue",
    [50042] = "makeCodeForPrivateGroupValue",
    [50043] = "makeCodeForPrivateGroupValue",
    [50044] = "makeCodeForPrivateGroupValue",
    [50045] = "makeCodeForPrivateGroupValue",
    [50046] = "makeCodeForPrivateGroupValue",
    [50047] = "makeCodeForPrivateGroupValue",
    [50048] = "makeCodeForPrivateGroupValue",
    [60004] = "makeCodeForPGroupNo",
    [70002] = "makeCodeForActorAttr",
    [70007] = "makeCodeForLogic",
    [70008] = {
      "makeCodeForLogicMethod",
      70008
    },
    [70009] = {
      "makeCodeForMethodResult13",
      70009
    },
    [70010] = {
      "makeCodeForMethodResult13",
      70010
    },
    [70011] = {
      "makeCodeForMethodResult13",
      70011
    },
    [70015] = {
      "ParseAnyValue"
    },
    [70016] = {
      "ParseAnyValue"
    },
    [70018] = "makeCodeForGroupValue",
    [70019] = "makeCodeForGroupValue",
    [70020] = "ParseAnyValue",
    [80002] = "makeCodeForCGroupNo",
    [90001] = "makeCodeForItemPos",
    [90005] = "makeCodeForLogic",
    [90006] = {
      "makeCodeForMethodResult13",
      90006
    },
    [90007] = {
      "makeCodeForMethodResult13",
      90007
    },
    [90009] = {
      "ParseAnyValue"
    },
    [90012] = "makeCodeForGroupValue",
    [100003] = "makeCodeForLogic",
    [100004] = "makeCodeForLogic",
    [100006] = {
      "makeCodeForMethodResult13",
      100006
    },
    [100011] = {
      "ParseAnyValue"
    },
    [100012] = {
      "ParseAnyValue"
    },
    [100013] = {
      "ParseAnyValue"
    },
    [100014] = "makeCodeForGroupValue",
    [100015] = "makeCodeForGroupValue",
    [100016] = "makeCodeForGroupValue",
    [120002] = {
      "ParseAnyValue"
    },
    [120003] = "makeCodeForGroupValue",
    [140001] = {
      "ParseAnyValue"
    },
    [140002] = "makeCodeForGroupValue",
    [170001] = "makeCodeForValueGroupNo",
    [180001] = "makeCodeForValueGroupNo",
    [190001] = "makeCodeForValueGroupNo",
    [200001] = "makeCodeForValueGroupNo",
    [210001] = "makeCodeForValueGroupNo",
    [220001] = "makeCodeForValueGroupNo",
    [230001] = "makeCodeForValueGroupNo",
    [240001] = "makeCodeForValueGroupNo",
    [250001] = "makeCodeForValueGroupNo",
    [260001] = "makeCodeForValueGroupNo",
    [2010001] = "makeCodeForLogic",
    [2010002] = "makeCodeForLogic",
    [2010003] = "makeCodeForLogic",
    [2010004] = "makeCodeForLogic",
    [2010005] = "makeCodeForLogic",
    [2010006] = "makeCodeForLogic",
    [2010007] = "makeCodeForLogic",
    [2010008] = "makeCodeForLogic",
    [2010009] = "makeCodeForLogic",
    [2010010] = "makeCodeForLogic",
    [2010011] = "makeCodeForLogic",
    [2010012] = "makeCodeForLogic",
    [2010013] = "makeCodeForLogic",
    [2010014] = "makeCodeForLogic",
    [2010015] = "makeCodeForLogic",
    [2010016] = "makeCodeForLogic",
    [2010017] = "makeCodeForLogic",
    [2010018] = {
      "makeCodeForLogic"
    },
    [2010019] = {
      "makeCodeForLogicOpt",
      "and"
    },
    [2010020] = {
      "makeCodeForLogicOpt",
      "or"
    },
    [2010021] = {
      "makeCodeForLogicNot",
      "not"
    },
    [2020001] = "makeCodeForLogic",
    [2020002] = "makeCodeForLogic",
    [2020003] = "makeCodeForLogic",
    [2020004] = "makeCodeForLogic",
    [2030001] = "makeCodeForLogic",
    [2040001] = "makeCodeForLogic",
    [2040002] = "makeCodeForLogic",
    [2040003] = "makeCodeForLogic",
    [2040004] = "makeCodeForLogic",
    [2040005] = "makeCodeForLogic",
    [2040006] = "makeCodeForLogic",
    [2040007] = {
      "makeCodeForMethodResult13",
      2040007
    },
    [2040008] = {
      "makeCodeForMethodResult13",
      2040008
    },
    [2040009] = {
      "makeCodeForMethodResult13",
      2040009
    },
    [2040010] = "makeCodeForLogic",
    [2040011] = {
      "makeCodeForMethodResult12",
      2040011
    },
    [2040012] = "makeCodeForLogic",
    [2040013] = "makeCodeForLogic",
    [2040014] = "makeCodeForLogic",
    [2040015] = {
      "makeCodeForMethodResult13",
      2040015
    },
    [2040016] = "makeCodeForLogic",
    [2050001] = "makeCodeForLogic",
    [2050002] = "makeCodeForLogic",
    [2050003] = "makeCodeForLogic",
    [2060001] = "makeCodeForLogic",
    [2060002] = "makeCodeForLogic",
    [2060003] = {
      "makeCodeForMethodResult13",
      2060003
    },
    [2060004] = {
      "makeCodeForLogicMethod",
      2060004
    },
    [2060005] = "makeCodeForLogic",
    [2060006] = "makeCodeForLogic",
    [2060007] = {
      "makeCodeForMethodResult13",
      2060007
    },
    [2060008] = {
      "makeCodeForMethodResult13",
      2060008
    },
    [2060009] = "makeCodeForLogic",
    [2060010] = "makeCodeForLogic",
    [2060011] = {
      "makeCodeForMethodResult12",
      2060011
    },
    [2060012] = "makeCodeForLogic",
    [2070001] = "makeCodeForLogic",
    [2070002] = "makeCodeForLogic",
    [2080001] = "makeCodeForLogic",
    [2080002] = {
      "makeCodeForMethodResult13",
      2080002
    },
    [2080003] = {
      "makeCodeForMethodResult13",
      2080003
    },
    [2080004] = {
      "makeCodeForMethodResult13",
      2080004
    },
    [2090001] = "makeCodeForLogic",
    [2090002] = {
      "makeCodeForMethodResult13",
      2090002
    },
    [2090003] = "makeCodeForLogic",
    [2090004] = {
      "makeCodeForMethodResult13",
      2090004
    },
    [2090005] = {
      "makeCodeForMethodBlockFace",
      2090005
    },
    [2090006] = {
      "makeCodeForLogicMethod",
      2090006
    },
    [2090007] = {
      "makeCodeForMethodResult12",
      2090007
    },
    [2100001] = "makeCodeForLogic",
    [2100002] = "makeCodeForLogic",
    [2100003] = "makeCodeForLogic",
    [2100004] = "makeCodeForLogic",
    [2100005] = "makeCodeForCheckAdFinish",
    [2100006] = {
      "makeCodeForMethodResult13",
      2100006
    },
    [2110001] = "makeCodeForLogic",
    [2120001] = "makeCodeForLogic",
    [2130001] = "makeCodeForCheckAdFinish",
    [2140001] = {
      "makeCodeForMethodResult13",
      2140001
    },
    [2150001] = {
      "makeCodeForMethodResult",
      2150001
    },
    [2150002] = "makeCodeForLogic"
  },
  factorToEnumFunc = {
    [350001] = {
      "makeCodeForExeobjDir",
      DIR_POS_Y
    },
    [350002] = {
      "makeCodeForExeobjDir",
      DIR_NEG_Y
    },
    [350003] = {
      "makeCodeForExeobjDir",
      DIR_NEG_X
    },
    [350004] = {
      "makeCodeForExeobjDir",
      DIR_POS_X
    },
    [350005] = {
      "makeCodeForExeobjDir",
      DIR_POS_Z
    },
    [350006] = {
      "makeCodeForExeobjDir",
      DIR_NEG_Z
    }
  },
  factorToSelf = {
    [10018] = true,
    [10019] = true,
    [10020] = true,
    [10021] = true,
    [10022] = true,
    [10026] = true,
    [10027] = true
  },
  factorToCustom = {
    [3020001] = "makeCodeForRundataCurEventParam",
    [3020002] = "makeCodeForRundataCurEventParamCheck",
    [3060004] = "makeCodeForRundataCurEventParam",
    [3080004] = "makeCodeForRundataCurEventParam",
    [3120001] = "makeCodeForAssign",
    [3120002] = "makeCodeForAssign_Area",
    [3120003] = "makeCodeForAssign",
    [3120004] = "makeCodeForAssign",
    [3120005] = "makeCodeForAssign",
    [3120006] = "makeCodeForAssign",
    [3120007] = "makeCodeForAssign",
    [3120008] = "makeCodeForAssign",
    [3120009] = "makeCodeForAssign",
    [3120010] = "makeCodeForAssign",
    [3120011] = "makeCodeForAssign",
    [3160001] = "makeCodeForRundataCurEventParam",
    [3160003] = "makeCodeForRundataCurEventParam",
    [3160004] = "makeCodeForRundataCurEventParam",
    [3160005] = "makeCodeForRundataCurEventParam",
    [3210007] = "makeCodeForRundataCurEventParam",
    [3210008] = "makeCodeForRundataCurEventParam",
    [3210009] = "makeCodeForRundataCurEventParam",
    [3210012] = "makeCodeForRundataCurEventParam",
    [10039] = {
      "makeCodeForTimeEnum",
      "local"
    },
    [10040] = {
      "makeCodeForTimeEnum",
      "local"
    },
    [10044] = {
      "makeCodeForTimeEnum",
      "server"
    },
    [10046] = {
      "makeCodeForTimeEnum",
      "server"
    }
  },
  factorToTriggerType = {TRIGGER = 1, TRIGGERGROUP = 2},
  LocalFunc = {
    funcindex = 1,
    funclist = {},
    listenIndex = 0,
    getFuncIndex = function(self)
      local idx = self.funcindex
      self.funcindex = idx + 1
      return idx
    end,
    resetFuncIndex = function(self)
      self.funcindex = 1
    end,
    appendFuncList = function(self, funccode)
      if funccode then
        local funclist = self.funclist or {}
        table.insert(funclist, funccode)
        self.funclist = funclist
      end
    end,
    clearFuncList = function(self)
      self.funclist = {}
    end,
    makeCodeForFuncList = function(self)
      local funclist = self.funclist or {}
      table.insert(funclist, "")
      return table.concat(funclist, "\n")
    end
  },
  constructor = function(self)
    self.curStatus = nil
  end,
  makeTriggerCode = function(self, info)
    info = info and copy_table(info)
    local event = info.event
    local condition = info.condition
    local action = info.action
    local triggerid = info.triggerid
    local toggle = info.toggle
    self.LocalFunc:resetFuncIndex()
    self.LocalFunc:clearFuncList()
    self.LocalFunc.listenIndex = 0
    local codeheader = self:makeCodeHeader(toggle, triggerid)
    local mainbegcode = self:makeMainBegCode()
    local mainendcode = self:makeMainEndCode()
    local conditioncode = self:makeConditionCode(condition)
    local actioncode = self:makeActionCode(action)
    local funclistcode = self.LocalFunc:makeCodeForFuncList()
    if not conditioncode or not actioncode then
      return
    end
    self.LocalFunc:clearFuncList()
    local listenCode, listenfuncs = self:makeListenCode(action)
    for i = 1, self.LocalFunc.listenIndex do
      funclistcode = string.gsub(funclistcode, "<Listenfun" .. i .. ">", listenfuncs[i], 1)
    end
    local content = codeheader .. mainbegcode
    content = content .. listenCode
    content = content .. funclistcode
    content = content .. conditioncode .. actioncode .. mainendcode
    self.LocalFunc:clearFuncList()
    local eventcode = self:makeEventCode(event) or ""
    local funclistcode = self.LocalFunc:makeCodeForFuncList()
    content = content .. funclistcode .. eventcode
    return content
  end,
  makeCodeForValue = function(self, value, debug, exeobjflag)
    local vtype = type(value)
    if vtype == "table" then
      if not next(value) then
        return
      elseif value.func then
        return self:makeCodeForValue(value.func, debug, exeobjflag)
      end
      local factor = value.factor
      local param = value.param
      if factor == "rundata" then
        return param
      elseif factor == "ins_id" then
        return param
      end
      if debug == true then
        debug = {}
        local size = #param
        for i = 1, size do
          debug[i] = i
        end
      end
      if factor == self.enumFactorID then
        return self:makeCodeForOpt(param)
      elseif factor == self.resourceFactorID then
        return self:makeCodeForResource(param)
      elseif factor == self.varFactorID then
        return self:makeLeftValueForVariable(param)
      elseif factor == self.objFactorID then
        return self:makeCodeForObject(param)
      elseif factor == self.triggerFactorID then
        return self:makeCodeForTrigger(param)
      elseif factor == self.scriptFactorID then
        return self:makeCodeForLuaScript(param)
      elseif factor == self.devgoodsFactorID then
        local itemid = param and param[1] or 0
        return tostring(itemid)
      elseif factor then
        local factorEx = self.factorToMath[factor]
        if factorEx then
          return self:makeCodeForMath(factorEx, param, nil, debug)
        end
        local factorEx = self.factorToSelf[factor]
        if factorEx then
          if type(param) == "table" and param[1] then
            return self:makeCodeForValue(param[1], debug)
          else
            return self:makeCodeForValue(param, debug)
          end
        end
        local factorEx = self.factorToCustom[factor]
        if factorEx then
          return self:makeCodeForCustom(factorEx, factor, param, debug, exeobjflag)
        end
        local method = _G.TriggerFactorToMethod[factor] or TriggerDefaultMethod
        if type(method) == "table" then
          return self:makeCodeForFactor(method, param, debug, exeobjflag)
        end
        return
      end
      return self:makeCodeForLuaStr(value)
    elseif vtype == "boolean" then
      return tostring(value)
    elseif vtype == "number" then
      return tostring(value)
    elseif vtype == "string" then
      local num
      for i = 1, 20 do
        local strFlag = "]" .. string.rep("=", i) .. "]"
        if not string.find(value, strFlag) then
          num = i
          break
        end
      end
      if num then
        return ("[" .. string.rep("=", num) .. "[\n") .. value .. "]" .. string.rep("=", num) .. "]"
      end
    end
  end,
  makeLeftValueForWorld = function(self, param)
    local key = self:makeCodeForValue(param)
    if not key then
      return
    end
    local content = "class.TriggerWorldValue.new(" .. key .. ").Position"
    if param.param == 240002 then
      content = "class.TriggerWorldValue.new(" .. key .. ").SpawnPosition"
    elseif param.factor == 170001 then
      return key
    end
    return content
  end,
  makeLeftValueForVariable = function(self, param)
    local key = self:makeCodeForValue(param)
    if not key then
      return
    end
    return "class.TriggerVarLibVar2.new(" .. key .. ").Data"
  end,
  makeCodeForPrivateVar = function(self, param)
    if type(param) ~= "table" then
      return
    end
    if type(param[2]) ~= "table" then
      return
    end
    local uin = self:makeCodeForValue(param[1])
    local key = self:makeCodeForValue(param[2].param)
    if not uin or not key then
      return
    end
    return "class.TriggerVarLibVar2.new(" .. key .. ", " .. uin .. ").PrivateData"
  end,
  makeCodeForPlayerAttr = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local uin = self:makeCodeForValue(param[1])
    local attr = self:makeCodeForValue(param[2])
    if not uin or not attr then
      return
    end
    local content = "class.TriggerPlayerVar.new(" .. uin .. ", " .. attr .. ").AttrData"
    return content
  end,
  makeCodeForGroupValue = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local data = param[1]
    if not data then
      return
    end
    if data.factor == self.varFactorID then
      return "{" .. data.param .. "}"
    elseif _G.TriggerFactorToMethod[data.factor] then
      local v1 = self:makeCodeForValue(data)
      return "{" .. v1 .. "}"
    else
      local v1 = self:makeCodeForValue(data.param[1])
      local v2
      if data.param[2] then
        v2 = data.param[2].param
      end
      if v1 and v2 then
        return "{" .. v2 .. ", " .. v1 .. "}"
      end
    end
  end,
  makeCodeForPrivateGroupValue = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local v1, v2, no
    if type(param[1].param) == "table" then
      v1 = self:makeCodeForValue(param[1].param[1])
      v2 = self:makeCodeForValue(param[1].param[2])
      no = self:makeCodeForValue(param[2])
      if not (v1 and v2) or not no then
        return
      end
      return "class.TriggerValuePrivateGroupVar.new(" .. v1 .. "," .. v2 .. ", " .. no .. ").NO"
    else
      if param[1] then
        v1 = self:makeCodeForValue(param[1])
      end
      if param[2] then
        v2 = param[2].param
      end
      if not v1 or not v2 then
        return nil
      end
      return "class.TriggerValuePrivateGroupVar.new(" .. v1 .. "," .. v2 .. ").libID"
    end
    return nil
  end,
  makeCodeForActorAttr = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local objid = self:makeCodeForValue(param[1])
    local attr = self:makeCodeForValue(param[2])
    if not objid or not attr then
      return
    end
    local content = "class.TriggerCreatureVar.new(" .. objid .. ", " .. attr .. ").AttrData"
    return content
  end,
  makeCodeForTeamAttr = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local teamid = self:makeCodeForValue(param[1])
    local attr = self:makeCodeForValue(param[2])
    if not teamid or not attr then
      return
    end
    local content = "class.TriggerTeamVar.new(" .. teamid .. ", " .. attr .. ").AttrData"
    return content
  end,
  makeCodeForCurTime = function(self)
    return "Trigger.World.CurHour"
  end,
  makeCodeForGravity = function(self)
    return "GameRule.GravityFactor"
  end,
  makeCodeForPlayerPos = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local uin = self:makeCodeForValue(param[1])
    if not uin then
      return
    end
    local content = "class.TriggerPlayerVar.new(" .. uin .. ").Position"
    return content
  end,
  makeCodeForItemPos = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local objid = self:makeCodeForValue(param[1])
    if not objid then
      return
    end
    local content = "class.TriggerItemVar.new(" .. objid .. ").Position"
    return content
  end,
  makeCodeForPGroupNo = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local pgroupid = self:makeCodeForValue(param[1])
    local no = self:makeCodeForValue(param[2])
    if not pgroupid or not no then
      return
    end
    local content = "class.TriggerPGroupVar.new(" .. pgroupid .. ", " .. no .. ").NOPlayer"
    return content
  end,
  makeCodeForValueGroupNo = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local content = ""
    if type(param[1].param) == "table" then
      local v1 = self:makeCodeForValue(param[1].param[1])
      local v2
      if param[1].param[2] and param[1].param[2].param then
        v2 = self:makeCodeForValue(param[1].param[2].param)
      end
      local no = self:makeCodeForValue(param[2])
      if not (v1 and v2) or not no then
        return
      end
      return "class.TriggerValuePrivateGroupVar.new(" .. v1 .. "," .. v2 .. ", " .. no .. ").NO"
    else
      local pgroupid = self:makeCodeForValue(param[1].param)
      local no = self:makeCodeForValue(param[2])
      if not pgroupid or not no then
        return
      end
      content = "class.TriggerValueGroupVar.new(" .. pgroupid .. ", " .. no .. ").NO"
    end
    return content
  end,
  makeCodeForCGroupNo = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local cgroupid = self:makeCodeForValue(param[1])
    local no = self:makeCodeForValue(param[2])
    if not cgroupid or not no then
      return
    end
    local content = "class.TriggerCGroupVar.new(" .. cgroupid .. ", " .. no .. ").NOCreature"
    return content
  end,
  makeCodeForOpt = function(self, value)
    local val = self:makeCodeForEnum(_G.TriggerFactorToEnum, value)
    if val then
      return val
    end
    local val = self:makeCodeForEnum(self.factorToEnumFunc, value)
    local valtype = type(val)
    if valtype == "table" then
      local func = val[1] and self[val[1]]
      if func then
        local param = copy_table(val)
        table.remove(param, 1)
        return func(self, unpack(param))
      end
    elseif valtype == "string" then
      local func = val and self[val]
      if func then
        return func(self)
      end
    end
  end,
  makeCodeForExeobjDir = function(self, dirtype)
    local method = {
      "getOrthogonalDirection",
      "Trigger.Actor"
    }
    local param = {
      {factor = "rundata", param = "_exeObjid_"},
      dirtype
    }
    return self:makeCodeForFactor(method, param)
  end,
  makeCodeForParams = function(self, param)
    if param then
      if type(param) == "table" then
        if not next(param) then
          return
        elseif param[1] then
          local contents = {}
          local paramtypes = {}
          local listenfuncs = {}
          local index = 0
          for ix, v in ipairs(param) do
            if type(v) == "table" and v.listen and 0 < #v.listen then
              local blisten = false
              for i = 1, #v.listen do
                if type(v.param[i]) == "table" then
                  blisten = true
                  self.LocalFunc.listenIndex = self.LocalFunc.listenIndex + 1
                  table.insert(listenfuncs, "<Listenfun" .. self.LocalFunc.listenIndex .. ">")
                elseif type(v.param[i]) == "string" then
                  table.insert(listenfuncs, "[=[" .. v.param[i] .. "]=]")
                else
                  table.insert(listenfuncs, v.param[i])
                end
              end
              if not blisten then
                listenfuncs = {}
              end
            end
            local code = self:makeCodeForValue(v) or "nil"
            local ptype = type(v) == "table" and v.paramtype or nil
            index = index + 1
            contents[index] = code
            paramtypes[index] = ptype
          end
          return contents, paramtypes, listenfuncs
        end
      end
      return {
        self:makeCodeForValue(param)
      }, {}
    end
  end,
  makeCodeForNormal = function(self, code)
    if type(code) ~= "string" then
      return
    end
    local funcname = defCode.normalName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = defCode.normal
    funccode = string.gsub(funccode, "<funcname>", funcname, 1)
    funccode = string.gsub(funccode, "<code>", code)
    self.LocalFunc:appendFuncList(funccode)
    return funcname
  end,
  makeCodeForFactor = function(self, methodt, param, debug, exeobjflag)
    if not methodt then
      return
    end
    local pmcodes, paramtypes, listens = self:makeCodeForParams(param)
    local method, service = methodt[1], methodt[2]
    if method and method ~= "" then
      local funcname = defCode.funcName
      funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
      local vcodes = {}
      local newv = ""
      local checknewv, paramnewv
      local execode = ""
      if pmcodes then
        for idx, value in ipairs(pmcodes) do
          local newparam = "v" .. tostring(idx)
          vcodes[idx] = newparam
          newv = newv .. "    local " .. newparam .. " = " .. value .. "\n"
          if exeobjflag then
            local paramtype = paramtypes and paramtypes[idx]
            if TriggerObjectType[paramtype] then
              newv = newv .. "    _exeObjid_ = " .. newparam .. "\n"
            end
          end
          checknewv = checknewv and checknewv .. " or " or ""
          checknewv = checknewv .. newparam .. " == nil"
          paramnewv = paramnewv and paramnewv .. ", " or ""
          paramnewv = paramnewv .. newparam
        end
        if checknewv then
          checknewv = "    if " .. checknewv .. " then\n"
          checknewv = checknewv .. "        print(\"-- [" .. funcname .. "] Warnning -- param is nil:\", " .. paramnewv .. ")\n"
          checknewv = checknewv .. [[
        return
    end
]]
        end
      end
      paramnewv = paramnewv or ""
      local debugcontent
      if debug then
        debugcontent = self:setReportRunData(vcodes, debug)
      end
      local funccode = [[

local function ]] .. funcname .. "()\n"
      if service then
        execode = execode .. "    if " .. service .. " and " .. service .. "." .. method .. " then\n"
        if LuaInterface and LuaInterface:isdebug() then
          execode = execode .. "        print(\"-- [" .. funcname .. "] function -- " .. service .. "." .. method .. "\")\n"
          if 0 < #paramnewv then
            execode = execode .. "        print(\"-- params :\", " .. paramnewv .. ")\n"
          end
        end
        if listens and 0 < #listens then
          execode = execode .. "        local result,objid = " .. service .. ":" .. method .. "(" .. paramnewv .. ")\n"
          execode = execode .. "        if result == WarnningCode.OK then\n"
          execode = execode .. "            _listenfuncs_ = {}\n"
          for i = 1, #listens do
            execode = execode .. "            table.insert(_listenfuncs_ , " .. listens[i] .. ")\n"
          end
          execode = execode .. "            Trigger.ListenPram:AddGraphicsListenParam(objid,_listenfuncs_,CurEventParam)\n"
          execode = execode .. "        end\n"
          execode = execode .. "        return result \n"
        else
          execode = execode .. "        return " .. service .. ":" .. method .. "(" .. paramnewv .. ")\n"
        end
        execode = execode .. "    end\n"
      else
        execode = execode .. "    if " .. method .. " then\n"
        if LuaInterface and LuaInterface:isdebug() then
          execode = execode .. "        print(\"-- [" .. funcname .. "] function -- " .. method .. "\")\n"
          if 0 < #paramnewv then
            execode = execode .. "        print(\"-- params :\", " .. paramnewv .. ")\n"
          end
        end
        execode = execode .. "        return " .. method .. "(" .. paramnewv .. ")\n"
        execode = execode .. "    end\n"
      end
      funccode = funccode .. newv
      if debugcontent then
        funccode = funccode .. debugcontent
      end
      if checknewv then
        funccode = funccode .. checknewv
      end
      funccode = funccode .. execode
      funccode = funccode .. "end\n"
      self.LocalFunc:appendFuncList(funccode)
      return funcname and funcname .. "()"
    end
  end,
  makeListenForCode = function(self, param)
    if type(param) ~= "table" then
      return ""
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    local content, ss = self:makeCodeForValue(param)
    return content
  end,
  makeCodeForMath = function(self, mathopt, param, opt, debug)
    local mathtype = type(mathopt)
    if mathtype == "table" then
      return self:makeCodeForMath(mathopt[1], param, mathopt[2], debug)
    elseif mathtype == "string" then
      local func = self[mathopt]
      if func then
        return func(self, param, opt, debug)
      end
    end
  end,
  makeCodeForOneValueOpt = function(self, param, opt, debug)
    if type(param) == "table" and param[1] then
      param = param[1]
    end
    local value = self:makeCodeForValue(param)
    if not value or value == "nil" then
      return
    end
    local debugcontent
    if debug then
      local paramToValue = {
        [1] = "v1"
      }
      debugcontent = self:setReportRunData(paramToValue, debug)
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = " .. value .. "\n"
    funccode = funccode .. (debugcontent or "")
    funccode = funccode .. "    if v1 == nil then\n"
    funccode = funccode .. "        return\n"
    funccode = funccode .. "    end\n"
    funccode = funccode .. "    return " .. opt .. "(v1)\n"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForTwoValueOpt = function(self, value1, value2, opt)
    local debugcontent
    if debug then
      local paramToValue = {
        [1] = "v1",
        [2] = "v2",
        [3] = "\"" .. opt .. "\""
      }
      debugcontent = self:setReportRunData(paramToValue, debug)
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = " .. value1 .. "\n"
    funccode = funccode .. "    local v2 = " .. value2 .. "\n"
    funccode = funccode .. (debugcontent or "")
    funccode = funccode .. "    if v1 == nil or v2 == nil then\n"
    funccode = funccode .. "        return\n"
    funccode = funccode .. "    end\n"
    funccode = funccode .. "    return " .. opt .. "(v1, v2)\n"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForRandom = function(self, param, opt, debug)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1]) or "nil"
    local value2 = self:makeCodeForValue(param[2]) or "nil"
    return self:makeCodeForTwoValueOpt(value1, value2, "math.random", debug)
  end,
  makeCodeForMaxMin = function(self, param, opt, debug)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1]) or "nil"
    local value2 = self:makeCodeForValue(param[2]) or "nil"
    local opt2 = self:makeCodeForValue(param[3])
    if not opt2 then
      return
    end
    return self:makeCodeForTwoValueOpt(value1, value2, opt2, debug)
  end,
  makeCodeForEnum = function(self, enumData, param)
    if type(param) == "table" and param[1] then
      for _, key in ipairs(param) do
        if type(enumData) ~= "table" then
          return
        end
        enumData = enumData[key]
        if not enumData then
          return
        end
      end
      return enumData
    elseif param then
      enumData = enumData[param]
      return enumData
    end
  end,
  makeCodeForQQMusicID = function(self, param)
    if type(param) == "table" then
      local idStr = param.param
      if type(idStr) == "string" then
        local ret = StringSplit(idStr, "|")
        if ret and ret[1] then
          return self:makeCodeForValue(tonumber(ret[1]))
        end
      end
    end
  end,
  makeCodeForResource = function(self, param)
    if type(param) == "table" then
      local value = param.param
      if value then
        local factor = param.factor
        if factor == 17 then
          return self:makeCodeForQQMusicID(param)
        else
          local tabtype = {
            "Trigger:checkOriginIdInMap_block(",
            "Trigger:checkOriginIdInMap_item(",
            "Trigger:checkOriginIdInMap_item(",
            "Trigger:checkOriginIdInMap_actor(",
            "Trigger:checkOriginIdInMap_status(",
            "",
            "",
            "",
            "Trigger:checkOriginIdInMap_item("
          }
          if tabtype[factor] and tabtype[factor] ~= "" then
            return tabtype[factor] .. self:makeCodeForValue(value) .. ")"
          end
          return self:makeCodeForValue(value)
        end
      end
    end
  end,
  makeCodeForTrigger = function(self, param)
    if type(param) == "table" then
      local factor = param.factor
      local param = param.param
      if type(param) == "table" then
        if factor == self.factorToTriggerType.TRIGGER then
          return self:makeCodeForValue(param[1])
        elseif factor == self.factorToTriggerType.TRIGGERGROUP then
          return self:makeCodeForValue(param)
        end
      end
    end
  end,
  makeCodeForObject = function(self, param)
    local method = {
      "getObjWithKey",
      "Trigger.ObjLib"
    }
    return self:makeCodeForFactor(method, param)
  end,
  makeLogicCode = function(self, value1, opt, value2, debug, defaultFailedReturn)
    if not (value1 and value2) or not opt then
      return
    end
    defaultFailedReturn = defaultFailedReturn or "false"
    local debugcontent
    if debug then
      local paramToValue = {
        [1] = "v1",
        [2] = "\"" .. opt .. "\"",
        [3] = "v2"
      }
      debugcontent = self:setReportRunData(paramToValue, debug)
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = " .. value1 .. "\n"
    funccode = funccode .. "    local v2 = " .. value2 .. "\n"
    funccode = funccode .. (debugcontent or "")
    funccode = funccode .. "    if v1 == nil or v2 == nil then\n"
    funccode = funccode .. "        return " .. defaultFailedReturn .. "\n"
    funccode = funccode .. "    end\n"
    if opt == "==" or opt == "~=" then
      if opt == "==" then
        funccode = funccode .. "    return table.equal(v1, v2)\n"
      elseif opt == "~=" then
        funccode = funccode .. "    return not table.equal(v1, v2)\n"
      end
    else
      funccode = funccode .. "    if type(v1) ~= type(v2) then\n"
      funccode = funccode .. "        return " .. defaultFailedReturn .. "\n"
      funccode = funccode .. "    end\n"
      if opt == "/" or opt == "%" then
        funccode = funccode .. "    v2 = (v2 ~= 0 and v2 or 1)\n"
      end
      funccode = funccode .. "    return (v1 " .. opt .. " v2)\n"
    end
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForAssign = function(self, factor, param, debug, exeobjflag)
    if type(param) ~= "table" then
      return
    end
    if type(param[1]) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    if factor == 3120001 and param[1].factor ~= 999997 and param[1].factor ~= 50001 and param[1].factor ~= 50020 and param[1].factor ~= 90001 then
      value1 = self:makeLeftValueForWorld(param[1])
    end
    local value2 = self:makeCodeForValue(param[2]) or "nil"
    if not value1 then
      return
    end
    local debugcontent
    if debug then
      local paramToValue = {
        [1] = "v1",
        [2] = "v2"
      }
      debugcontent = self:setReportRunData(paramToValue, debug, {value1, value2})
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. (debugcontent or "")
    funccode = funccode .. "    local v2 = " .. value2 .. "\n"
    funccode = funccode .. "    if v2 ~= nil then\n"
    funccode = funccode .. "        " .. value1 .. " = v2\n"
    funccode = funccode .. "    end\n"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForAssign_Area = function(self, factor, param, debug, exeobjflag)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local value2 = self:makeCodeForValue(param[2]) or "nil"
    if not value1 then
      return
    end
    local debugcontent
    if debug then
      local paramToValue = {
        [1] = "v1",
        [2] = "v2"
      }
      debugcontent = self:setReportRunData(paramToValue, debug)
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = " .. value1 .. "\n"
    funccode = funccode .. "    local v2 = " .. value2 .. "\n"
    funccode = funccode .. (debugcontent or "")
    funccode = funccode .. "    if v2 ~= nil then\n"
    funccode = funccode .. "        " .. value1 .. " = v2\n"
    funccode = funccode .. "    end\n"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForCheckAdFinish = function(self, param, opt, debug)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local value2 = "CurEventParam.EventExeResult"
    local value3 = "CurEventParam.EventADName"
    if not value1 then
      return
    end
    local debugcontent
    if debug then
      local paramToValue = {
        [1] = "v1"
      }
      debugcontent = self:setReportRunData(paramToValue, debug)
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = " .. value1 .. "\n"
    funccode = funccode .. "    local v2 = " .. value2 .. "\n"
    funccode = funccode .. "    local v3 = " .. value3 .. "\n"
    funccode = funccode .. (debugcontent or "")
    funccode = funccode .. "    if v1 == nil or v2 == nil or v3 == nil then\n"
    funccode = funccode .. "        return false\n"
    funccode = funccode .. "    end\n"
    funccode = funccode .. "    return v1 == v2\n"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForCustom = function(self, methodt, factor, param, debug, exeobjflag)
    if type(methodt) == "string" then
      local func = self[methodt]
      if func then
        return func(self, factor, param, debug, exeobjflag)
      end
    elseif type(methodt) == "table" then
      local func = self[methodt[1]]
      if func then
        return func(self, factor, param, debug, exeobjflag, methodt[2])
      end
    end
  end,
  makeCodeForTimeEnum = function(self, factor, param, debug, exeobjflag, key)
    if type(param) ~= "table" then
      return
    end
    table.insert(param, 1, key)
    local method = _G.TriggerFactorToMethod[factor] or TriggerDefaultMethod
    return self:makeCodeForFactor(method, param, debug, exeobjflag)
  end,
  makeCodeForRundataCurEventParam = function(self, factor, param, debug, exeobjflag)
    if type(param) ~= "table" then
      return
    end
    if type(param) == "table" then
      table.insert(param, {
        factor = "rundata",
        param = "{curparams = CurEventParam, param = param}"
      })
    end
    local method = _G.TriggerFactorToMethod[factor] or TriggerDefaultMethod
    return self:makeCodeForFactor(method, param, debug, exeobjflag)
  end,
  makeCodeForRundataCurEventParamCheck = function(self, factor, param, debug, exeobjflag)
    if type(param) ~= "table" then
      return
    end
    if type(param) == "table" then
      table.insert(param, {
        factor = "rundata",
        param = "{curparams = CurEventParam}"
      })
      table.insert(param, {factor = "ins_id", param = "_ins_id_"})
    end
    local method = _G.TriggerFactorToMethod[factor] or TriggerDefaultMethod
    return self:makeCodeForFactor(method, param, debug, exeobjflag)
  end,
  makeCodeForLogic = function(self, param, opt, debug)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1]) or "nil"
    opt = self:makeCodeForValue(param[2])
    local value2 = self:makeCodeForValue(param[3]) or "nil"
    if not opt then
      return
    end
    return self:makeLogicCode(value1, opt, value2, debug)
  end,
  ParseAnyValue = function(self, param, opt, debug)
    if type(param) ~= "table" or #param == 0 then
      return
    end
    local value = self:makeCodeForValue(param[1])
    local valuetype
    if type(param[1]) == "table" and param[1].paramtype then
      valuetype = param[1].paramtype
    end
    if value ~= nil and valuetype ~= nil then
      return "{val = " .. value .. " , stype = " .. valuetype .. " }"
    else
    end
    return
  end,
  makeCodeForLogicOpt = function(self, param, opt, debug)
    if type(param) ~= "table" or not opt then
      return
    end
    local value1 = self:makeCodeForValue(param[1]) or "nil"
    local value2 = self:makeCodeForValue(param[2]) or "nil"
    if debug then
      debug[3], debug[2] = debug[2], nil
    end
    return self:makeLogicCode(value1, opt, value2, debug, "nil")
  end,
  makeCodeForLogicMethod = function(self, param, methodid, debug)
    if type(param) ~= "table" then
      return
    end
    local param1 = param[1]
    local param2 = param[2]
    local param3 = param[3]
    if not (param1 and param2) or not param3 then
      print("<Trigger> Warnning!!! makeCodeForLogicMethod params is not good~", param)
      return
    end
    local debugnext = debug and {
      debug[1]
    }
    local value1
    local method = _G.TriggerFactorToMethod[methodid] or TriggerDefaultMethod
    if type(method) == "table" then
      value1 = self:makeCodeForFactor(method, param1, debugnext)
    end
    if not value1 then
      return
    end
    local opt = self:makeCodeForValue(param2)
    local value2 = self:makeCodeForValue(param3) or "nil"
    if not opt then
      return
    end
    if debug then
      debug[1] = nil
    end
    return self:makeLogicCode(value1, opt, value2, debug)
  end,
  makeCodeForMethodResult = function(self, param, methodid, debug)
    if type(param) ~= "table" then
      return
    end
    local param1 = param[1]
    local param2 = param[2]
    local param3 = param[3]
    local param4 = param[4]
    if not (param1 and param2 and param3) or not param3 then
      print("<Trigger> Warnning!!! makeCodeForMethodResult params is not good~", param)
      return
    end
    local debugnext = debug and {
      debug[3],
      debug[4]
    }
    local value1
    local method = _G.TriggerFactorToMethod[methodid] or TriggerDefaultMethod
    if type(method) == "table" then
      value1 = self:makeCodeForFactor(method, {param3, param4}, debugnext)
    end
    if not value1 then
      return
    end
    local opt = self:makeCodeForValue(param2)
    if not opt then
      return
    end
    if debug then
      debug[3], debug[4] = nil, nil
    end
    local value2 = self:makeCodeForValue(param1)
    return self:makeLogicCode(value2, opt, value1, debug)
  end,
  makeCodeForMethodResult13 = function(self, param, methodid, debug)
    if type(param) ~= "table" then
      return
    end
    local param1 = param[1]
    local param2 = param[2]
    local param3 = param[3]
    if not (param1 and param2) or not param3 then
      print("<Trigger> Warnning!!! makeCodeForMethodResult13 params is not good~", param)
      return
    end
    local debugnext = debug and {
      debug[1],
      debug[3]
    }
    local value1
    local method = _G.TriggerFactorToMethod[methodid] or TriggerDefaultMethod
    if type(method) == "table" then
      value1 = self:makeCodeForFactor(method, {param1, param3}, debugnext)
    end
    if not value1 then
      return
    end
    local opt = self:makeCodeForValue(param2)
    if not opt then
      return
    end
    if debug then
      debug[1], debug[3] = nil, nil
    end
    return self:makeLogicCode(value1, opt, "true", debug)
  end,
  makeCodeForMethodResult12 = function(self, param, methodid, debug)
    if type(param) ~= "table" then
      return
    end
    local param1 = param[1]
    local param2 = param[2]
    local param3 = self:makeCodeForValue(param[3])
    if not (param1 and param2) or not param3 then
      print("<Trigger> Warnning!!! makeCodeForMethodResult12 params is not good~", param)
      return
    end
    local debugnext = debug and {
      debug[1],
      debug[2]
    }
    local value1
    local method = _G.TriggerFactorToMethod[methodid] or TriggerDefaultMethod
    if type(method) == "table" then
      value1 = self:makeCodeForFactor(method, {param1, param2}, debugnext)
    end
    if not value1 then
      return
    end
    if debug then
      debug[1], debug[2] = nil, nil
    end
    return self:makeLogicCode(value1, "==", param3, debug)
  end,
  makeCodeForMethodBlockFace = function(self, param, methodid)
    if type(param) ~= "table" then
      return
    end
    local param1 = param[1]
    local param2 = self:makeCodeForValue(param[2])
    local param3 = self:makeCodeForValue(param[3])
    if not (param1 and param2) or not param3 then
      print("<Trigger> Warnning!!! makeCodeForMethodBlockFace params is not good~", param)
      return
    end
    local value1
    local method = _G.TriggerFactorToMethod[methodid] or TriggerDefaultMethod
    if type(method) == "table" then
      value1 = self:makeCodeForFactor(method, param1)
    end
    if not value1 then
      return
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = " .. value1 .. "\n"
    funccode = funccode .. "    local v2 = " .. param2 .. "\n"
    funccode = funccode .. "    local v3 = " .. param3 .. "\n"
    funccode = funccode .. "    if v1 == v2 and v3 then\n"
    funccode = funccode .. "        return true\n"
    funccode = funccode .. "    end\n"
    funccode = funccode .. "    if v1 ~= v2 and not v3 then\n"
    funccode = funccode .. "        return true\n"
    funccode = funccode .. "    end\n"
    funccode = funccode .. "    return false\n"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForPosAxis = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local pos = self:makeCodeForValue(param[1])
    local axis = self:makeCodeForValue(param[2])
    if pos and axis then
      return pos .. "." .. axis
    end
  end,
  makeCodeForPowerOpt = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local value2 = self:makeCodeForValue(param[2])
    if value1 and value2 then
      return "(" .. value1 .. "^" .. value2 .. ")"
    end
  end,
  makeCodeForExtractOpt = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local value2 = self:makeCodeForValue(param[2])
    if not value1 or not value2 then
      return
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = " .. value1 .. "\n"
    funccode = funccode .. "    local v2 = " .. value2 .. "\n"
    funccode = funccode .. "    v2 = (v2 ~= 0 and v2 or 1)\n"
    funccode = funccode .. "    return (v1 ^ (1 / v2))"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForAbsoluteValue = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    if value1 then
      return "(math.abs(" .. value1 .. "))"
    end
  end,
  makeCodeForTrigonometricFunction = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local method_type = self:makeCodeForValue(param[1])
    local value = self:makeCodeForValue(param[2])
    local unit = self:makeCodeForValue(param[3])
    if not (method_type and value) or not unit then
      return
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = " .. value .. "\n"
    if method_type == "math.tan" and unit == "Angle" then
      funccode = funccode .. "    if v1 % 90 == 0 then\n"
      funccode = funccode .. "        return\n"
      funccode = funccode .. "    end\n"
    end
    if unit == "Angle" then
      funccode = funccode .. "    v1 = math.rad(v1)\n"
    end
    funccode = funccode .. "    return " .. method_type .. "(v1)\n"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForFixedBaseLogarithm = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local method_type = self:makeCodeForValue(param[1])
    local value = self:makeCodeForValue(param[2])
    if method_type and value then
      return "(" .. method_type .. "(" .. value .. "))"
    end
  end,
  makeCodeForUnFixedBaseLogarithm = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local value2 = self:makeCodeForValue(param[2])
    if not value1 or not value2 then
      return
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = math.log(" .. value1 .. ")\n"
    funccode = funccode .. "    local v2 = math.log(" .. value2 .. ")\n"
    funccode = funccode .. "    v1 = (v1 ~= 0 and v1 or 1)\n"
    funccode = funccode .. "    return (v2 / v1)"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForRoundInt = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local method_type = self:makeCodeForValue(param[2])
    if value1 then
      if method_type == "Floor" then
        return "(math.floor(" .. value1 .. "))"
      elseif method_type == "Round" then
        return "(math.floor(" .. value1 .. " + 0.5))"
      elseif method_type == "Ceil" then
        return "(math.ceil(" .. value1 .. "))"
      end
    end
  end,
  makeCodeForDegreeConvertToRadian = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local angleUnit = self:makeCodeForValue(param[2])
    if value1 then
      if angleUnit == "Angle" then
        return "(math.deg(" .. value1 .. "))"
      elseif angleUnit == "Radian" then
        return "(math.rad(" .. value1 .. "))"
      end
    end
  end,
  makeCodeForLogicAnd = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local value2 = self:makeCodeForValue(param[2])
    if value1 and value2 then
      return "(" .. value1 .. " and " .. value2 .. ")"
    end
  end,
  makeCodeForLogicOr = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local value2 = self:makeCodeForValue(param[2])
    if value1 and value2 then
      return "(" .. value1 .. " or " .. value2 .. ")"
    end
  end,
  makeCodeForLogicXor = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    local value2 = self:makeCodeForValue(param[2])
    if value1 and value2 then
      local xor1 = "((not " .. value1 .. ") and " .. value2 .. " )"
      local xor2 = "((not " .. value2 .. ") and " .. value1 .. " )"
      return "(" .. xor1 .. " or " .. xor2 .. ")"
    end
  end,
  makeCodeForLogicNot = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    if value1 then
      return "(not " .. value1 .. ")"
    end
  end,
  makeCodeForLuaStr = function(self, t)
    if not t or not next(t) then
      return
    end
    local ok, code = ScriptSupportCtrl:dataToCode(t, 1)
    if not ok then
      return
    end
    local funcname = defCode.luaStrName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = defCode.luaStr
    funccode = string.gsub(funccode, "<funcname>", funcname, 1)
    funccode = string.gsub(funccode, "<code>", code, 1)
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForLuaScript = function(self, param)
    if type(param) ~= "table" then
      assert(false)
      return
    end
    local val = param[1]
    local val2 = param[2] or "no name"
    if not val then
      assert(false)
      return
    end
    local ok, script = ScriptSupportCtrl:dataToCode(val)
    if not ok then
      assert(false)
      return
    end
    local scriptname = self:makeCodeForValue(val2)
    local funcname = defCode.luaScriptName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = defCode.luaScript
    funccode = string.gsub(funccode, "<funcname>", funcname)
    local ix1, ix2 = string.find(funccode, "<script>")
    if ix1 and ix2 then
      funccode = string.sub(funccode, 1, ix1 - 1) .. script .. string.sub(funccode, ix2 + 1)
    else
      funccode = string.gsub(funccode, "<script>", script, 1)
    end
    ix1, ix2 = string.find(funccode, "<scriptname>")
    if ix1 and ix2 then
      funccode = string.sub(funccode, 1, ix1 - 1) .. scriptname .. string.sub(funccode, ix2 + 1)
    else
      funccode = string.gsub(funccode, "<scriptname>", scriptname, 1)
    end
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  makeCodeForReturnSelf = function(self, param, debug)
    return self:makeCodeForValue(param, debug)
  end,
  makeCdoeForWait = function(self, param)
    if type(param) ~= "table" then
      return
    end
    local value1 = self:makeCodeForValue(param[1])
    if not value1 then
      return
    end
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = [[

local function ]] .. funcname .. "()\n"
    funccode = funccode .. "    local v1 = " .. value1 .. "\n"
    funccode = funccode .. "    if not v1 then\n"
    funccode = funccode .. "        return\n"
    funccode = funccode .. "    end\n"
    funccode = funccode .. "    local seq = gen_gid()\n"
    funccode = funccode .. "    threadpool:wait(seq, v1)\n"
    funccode = funccode .. "end\n"
    self.LocalFunc:appendFuncList(funccode)
    return funcname and funcname .. "()"
  end,
  calcParamCount = function(self, params)
    local paramnum = 0
    if params then
      if type(params) == "table" then
        if params[1] then
          paramnum = #params
        elseif next(params) then
          paramnum = 1
        end
      else
        paramnum = 1
      end
    end
    return paramnum
  end,
  makeEventParamCell = function(self, defparams, param, idx)
    idx = idx or 1
    local key = defparams[idx]
    local value = self:makeCodeForValue(param)
    local func = "nil"
    if type(key) == "table" then
      func = key.func
      key = key.key
    end
    local eventfunccell = defCode.eventFuncCell
    if key and value then
      local cell = eventfunccell
      cell = string.gsub(cell, "<key>", key, 1)
      cell = string.gsub(cell, "<value>", value, 1)
      cell = string.gsub(cell, "<func>", func, 1)
      return cell
    end
  end,
  makeEventParams = function(self, funcname, params, defparams, method)
    if type(params) == "table" and params[1] then
      local content = ""
      for idx, value in ipairs(params) do
        local cellcode = self:makeEventParamCell(defparams, value, idx)
        if cellcode then
          content = content .. cellcode
        end
      end
      return content
    else
      return self:makeEventParamCell(defparams, params)
    end
  end,
  makeEventCellCode = function(self, cell, cellidx)
    if cell and cell.toggle == false then
      return
    end
    cellidx = cellidx or 1
    local eventinfo
    local factor = cell and cell.factor
    if factor then
      eventinfo = _G.TriggerFactorToEvent[factor]
    end
    if not eventinfo then
      return
    end
    local eventname
    local defparams = {}
    local infotype = type(eventinfo)
    local method = eventinfo.method
    if infotype == "string" then
      eventname = eventinfo
      local num = _G.TriggerEventNameWithParamNum[factor]
      if num and cell.param then
        for i = 1, num do
          local param = cell.param[i] and cell.param[i].param
          if param and (type(param.param) == "number" or type(param.param) == "string") then
            eventname = string.gsub(eventname, "<" .. i .. ">", param.param, 1)
          end
        end
      end
    elseif infotype == "table" then
      if eventinfo[1] then
        eventname = eventinfo[1]
      end
      for idx = 2, #eventinfo do
        defparams[idx - 1] = eventinfo[idx]
      end
    end
    if not eventname then
      return
    end
    local paramnum = self:calcParamCount(cell.param)
    local defnum = #defparams
    if paramnum < defnum then
      return
    end
    local content = ""
    local funcname = "EventMain_" .. tostring(cellidx)
    local paramcode = self:makeEventParams(funcname, cell.param, defparams, method)
    local eventfuncbeg = defCode.eventFuncBeg
    local eventfuncend = defCode.eventFuncEnd
    local itemfactor = factor and tostring(factor) or "0"
    eventfuncend = string.gsub(eventfuncend, "<index>", tostring(cellidx), 1)
    local eventfunc = eventfuncbeg
    eventfunc = string.gsub(eventfunc, "<funcname>", funcname, 1)
    if paramcode then
      eventfunc = eventfunc .. paramcode
    end
    eventfunc = eventfunc .. eventfuncend
    content = content .. eventfunc
    local cell = defCode.eventCell
    cell = string.gsub(cell, "<eventname>", eventname, 1)
    cell = string.gsub(cell, "<funcname>", funcname, 1)
    content = content .. cell
    return content
  end,
  makeEventCode = function(self, event)
    local content = ""
    if type(event) == "table" and event[1] then
      for idx, v in ipairs(event) do
        local cellcode = self:makeEventCellCode(v, idx)
        if cellcode then
          content = content .. cellcode
        end
      end
    else
      local cellcode = self:makeEventCellCode(event, nil)
      if cellcode then
        content = content .. cellcode
      end
    end
    content = content .. "\n"
    return content
  end,
  makeConditionCellCode = function(self, cell, index)
    if type(cell) == "table" then
      if cell.toggle == false then
        return
      end
      if not next(cell) then
        return
      end
    end
    index = index or -1
    local debug = ScriptSupportCtrl:getDebugFlag() and true
    local vcode = self:makeCodeForValue(cell, debug) or "false"
    local content = defCode.conditionCell
    content = string.gsub(content, "<func>", vcode, 1)
    content = string.gsub(content, "<index>", tostring(index), 1)
    return content
  end,
  makeConditionCode = function(self, condition)
    local content = defCode.conditionBeg
    self.curStatus = "condition"
    if type(condition) == "table" and condition[1] then
      for idx, v in ipairs(condition) do
        local cellcode = self:makeConditionCellCode(v, idx)
        if cellcode then
          content = content .. cellcode
        end
      end
    else
      local cellcode = self:makeConditionCellCode(condition, 1)
      if cellcode then
        content = content .. cellcode
      end
    end
    self.curStatus = nil
    content = content .. defCode.conditionEnd
    return content
  end,
  makeActionCellCode = function(self, cell, index)
    if type(cell) == "table" then
      if cell.toggle == false then
        return
      end
      if not next(cell) then
        return
      end
    end
    index = index or -1
    local debug = ScriptSupportCtrl:getDebugFlag() and true
    local exeobjflag = true
    local vcode = self:makeCodeForValue(cell, debug, exeobjflag) or ""
    local content = defCode.actionCell
    content = string.gsub(content, "<func>", vcode, 1)
    content = string.gsub(content, "<index>", tostring(index), 1)
    return content
  end,
  makeActionCode = function(self, action)
    local content = defCode.actionBeg
    self.curStatus = "action"
    if type(action) == "table" and action[1] then
      for idx, v in ipairs(action) do
        local cellcode = self:makeActionCellCode(v, idx)
        if cellcode then
          content = content .. cellcode
        end
      end
    else
      local cellcode = self:makeActionCellCode(action, 1)
      if cellcode then
        content = content .. cellcode
      end
    end
    self.curStatus = nil
    content = content .. defCode.actionEnd
    return content
  end,
  makeListenCellCode = function(self, cell, index)
    if type(cell) ~= "table" then
      return
    end
    self.LocalFunc:clearFuncList()
    local func = self:makeCodeForValue(cell)
    local content = self.LocalFunc:makeCodeForFuncList()
    local funcname = defCode.funcName
    funcname = string.gsub(funcname, "<index>", self.LocalFunc:getFuncIndex(), 1)
    local funccode = "\n" .. "local " .. funcname .. "= function (param)\n"
    funccode = funccode .. "local CurEventParam = param\n"
    funccode = funccode .. content
    if func then
      if string.sub(func, -2) == "()" then
        funccode = funccode .. "        return " .. func .. "\n"
      else
        funccode = funccode .. "        local var = " .. func .. "\n"
        funccode = funccode .. "        return var " .. "\n"
      end
    end
    funccode = funccode .. "end\n"
    return funccode, funcname
  end,
  makeListenCode = function(self, action)
    if type(action) ~= "table" or #action <= 0 then
      return ""
    end
    local content = ""
    local funcs = {}
    for k, v in pairs(action) do
      local data = v.param
      for ix, vl in pairs(data) do
        if type(vl) == "table" and vl.listen and 0 < #vl.listen then
          for i = 1, #vl.listen do
            if type(vl.param[i]) == "table" then
              local str, funcname = self:makeListenCellCode(vl.param[i])
              if str and funcname then
                content = content .. str
                table.insert(funcs, funcname)
              end
            end
          end
        end
      end
    end
    return content, funcs
  end,
  makeMainBegCode = function(self)
    return defCode.mainBeg
  end,
  makeMainEndCode = function(self)
    return defCode.mainEnd
  end,
  makeCodeHeader = function(self, toggle, triggerid)
    local content = defCode.codeHeader
    content = string.gsub(content, "<triggerid>", tostring(triggerid))
    content = string.gsub(content, "<toggle>", tostring(toggle))
    return content
  end,
  setReportRunData = function(self, paramToValue, debug, newvalues)
    local func_report
    if self.curStatus == "condition" then
      func_report = "ReportCondtionRunData"
    elseif self.curStatus == "action" then
      func_report = "ReportActionRunData"
    else
      return
    end
    local content = "    if logidx then\n"
    for key, val in pairs(debug) do
      local val2 = paramToValue[key]
      if val2 then
        if newvalues and newvalues[key] then
          content = content .. "        local " .. tostring(val2) .. " = " .. newvalues[key] .. "\n"
        end
        content = content .. "        Trigger.Debug:" .. func_report .. "(logidx, _status_idx_, " .. tostring(val) .. ", " .. tostring(val2) .. ")\n"
      end
    end
    content = content .. "    end\n"
    return content
  end
}
ScriptSupportTrigger:constructor()
