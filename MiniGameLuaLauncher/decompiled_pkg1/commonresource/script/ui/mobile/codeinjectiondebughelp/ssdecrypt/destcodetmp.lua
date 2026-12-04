local _triggerid_ = "100000421116341073209277"
local _toggle_ = true
local _runCount_ = 0
local _luascript_f_ = {}
local print = print_console

local function main(param, reqdisable, logidx, curparams)
  _runCount_ = _runCount_ + 1
  if 50 < _runCount_ then
    _runCount_ = 50
    return
  end
  local CurEventParam = curparams and copy_table(curparams) or {}
  local _ins_id_ = Trigger and Trigger:newTriggerInsID() or -1
  local _status_idx_ = 0
  local _exeObjid_
  local _listenfuncs_ = {}
  
  local function func_1()
    local v1 = 10000001
    if v1 == nil then
      print("-- [func_1] error -- param is nil:", v1)
      return
    end
    if Trigger.ObjLib and Trigger.ObjLib.getObjWithKey then
      print("-- [func_1] function -- Trigger.ObjLib.getObjWithKey")
      print("-- params :", v1)
      return Trigger.ObjLib:getObjWithKey(v1)
    end
  end
  
  local function func_2()
    local v1 = Trigger:checkOriginIdInMap_block(376)
    local v2 = func_1()
    local v3 = FACE_DIRECTION.DIR_NEG_Z
    if logidx then
      Trigger.Debug:ReportActionRunData(logidx, _status_idx_, 1, v1)
      Trigger.Debug:ReportActionRunData(logidx, _status_idx_, 2, v2)
      Trigger.Debug:ReportActionRunData(logidx, _status_idx_, 3, v3)
    end
    if v1 == nil or v2 == nil or v3 == nil then
      print("-- [func_2] error -- param is nil:", v1, v2, v3)
      return
    end
    if Trigger.Area and Trigger.Area.fillByBlock then
      print("-- [func_2] function -- Trigger.Area.fillByBlock")
      print("-- params :", v1, v2, v3)
      return Trigger.Area:fillByBlock(v1, v2, v3)
    end
  end
  
  local function func_3()
    local v1 = class.TriggerPlayerVar.new(CurEventParam.TriggerByPlayer).Position
    local v2 = Trigger:checkOriginIdInMap_block(376)
    local v3 = FACE_DIRECTION.DIR_NEG_Z
    if logidx then
      Trigger.Debug:ReportActionRunData(logidx, _status_idx_, 1, v1)
      Trigger.Debug:ReportActionRunData(logidx, _status_idx_, 2, v2)
      Trigger.Debug:ReportActionRunData(logidx, _status_idx_, 3, v3)
    end
    if v1 == nil or v2 == nil or v3 == nil then
      print("-- [func_3] error -- param is nil:", v1, v2, v3)
      return
    end
    if Trigger.Block and Trigger.Block.createBlock then
      print("-- [func_3] function -- Trigger.Block.createBlock")
      print("-- params :", v1, v2, v3)
      return Trigger.Block:createBlock(v1, v2, v3)
    end
  end
  
  local function ConditionMain()
    if not Trigger then
      return false
    end
    local cellresult = true
    return cellresult
  end
  
  local function ActionMain()
    if Trigger and Trigger:checkTriggerInsID(_ins_id_) then
      _status_idx_ = 1
      _exeObjid_ = nil
      local cellresult = true
      local status, err = pcall(function()
        return func_2()
      end)
      if not status then
        print("--- [sstrigger] action error!!! --", _status_idx_, err)
        cellresult = false
      else
        cellresult = err == nil or err and true or false
      end
      if logidx then
        Trigger.Debug:setTriggerActionResult(logidx, _status_idx_, cellresult)
      end
      _status_idx_ = 0
      _exeObjid_ = nil
      if err == 1003 then
        print("thread exit 1003")
        return err
      end
    end
    if Trigger and Trigger:checkTriggerInsID(_ins_id_) then
      _status_idx_ = 2
      _exeObjid_ = nil
      local cellresult = true
      local status, err = pcall(function()
        return func_3()
      end)
      if not status then
        print("--- [sstrigger] action error!!! --", _status_idx_, err)
        cellresult = false
      else
        cellresult = err == nil or err and true or false
      end
      if logidx then
        Trigger.Debug:setTriggerActionResult(logidx, _status_idx_, cellresult)
      end
      _status_idx_ = 0
      _exeObjid_ = nil
      if err == 1003 then
        print("thread exit 1003")
        return err
      end
    end
  end
  
  local ret = reqdisable or ConditionMain()
  if ret then
    ActionMain()
  end
  _runCount_ = _runCount_ - 1
  if Trigger and 0 < _ins_id_ then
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

local function EventMain_1(param)
  local paramarr = {}
  local paramidx = 0
  EventMain(param, 1, paramarr, CurEventParam)
end

ScriptSupportEvent:registerEvent_NoError("Player.MoveOneBlockSize", EventMain_1)
