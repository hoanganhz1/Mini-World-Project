if not BTClass then
  assert(false)
  return
end
if not BTClass.BTEnum then
  assert(false)
  return
end
if not BTClass.BTCommand then
  assert(false)
  return
end
if not BTClass.BTBaseManager then
  assert(false)
  return
end
local inslist = {
  "BTEnum",
  "BTCommand",
  "BTBaseManager"
}
local regtasklist
local G_Manager = {}
local _AiCfgFenv_ = {}
local _hotfixInfo = {}
local _AITreeTemp = {}
local _AIBBTemp = {}

function BehaviorTreeInit()
  local inslistsize = #inslist
  for i = 1, inslistsize do
    local insname = inslist[i]
    _G[insname] = BTClass[insname]:new()
  end
  _G.BTManager = BTClass.BTBaseManager:new("BTree", "ai.btree")
  _G.BBManager = BTClass.BTBaseManager:new("BTBlackboard", "ai.bb")
  _G.BTTaskMgr = BTClass.BTBaseManager:new("BTTask", "ai.task")
  G_Manager.BTManager = _G.BTManager
  G_Manager.BBManager = _G.BBManager
  G_Manager.BTTaskMgr = _G.BTTaskMgr
  _G.BTService = ClassList.BTService.new()
  local debugToggle = false
  if LuaInterface then
    debugToggle = LuaInterface:isdebug()
  end
  InitAiCfgFenv(debugToggle)
  G_Manager.BTTaskMgr:AddExtraPath("ai.ugctask")
  if LuaInterface and LuaInterface:isdebug() then
    regtasklist = {}
    local configs = BTCommand:LoadConfig("ai.task", "_BTTaskReg_")
    for _, v in ipairs(configs) do
      local script = v.script
      if script then
        regtasklist[script] = true
      end
    end
    local configs = BTCommand:LoadConfig("ai.ugctask", "_BTTaskRegForUGC_")
    for _, v in ipairs(configs) do
      local script = v.script
      if script then
        regtasklist[script] = true
      end
    end
  end
end

function BehaviorTree_HotFixByFile()
  _hotfixInfo = {}
  local content = ""
  local root = LuaInterface.getStdioRoot and LuaInterface:getStdioRoot() or ""
  local filepath = "data/http/ma/ai_hotfix.lua"
  local file = io.open(root .. filepath, "r")
  if file then
    content = file:read("*a")
    file:close()
  end
  local data = json2table(content)
  if data and type(data) == "table" then
    for k, v in pairs(data) do
      local ok, funs = pcall(loadstring, v)
      if ok then
        local hotfuns = funs()
        for index, value in ipairs(hotfuns) do
          if value then
            table.insert(_hotfixInfo, value)
          else
            MiniLog(ok)
            MiniLog(k)
            MiniLog(v)
          end
        end
      end
    end
  end
end

function BehaviorTree_GetHotfixByFileName(filename)
  for index, value in ipairs(_hotfixInfo) do
    if value[filename] then
      return value[filename]
    end
  end
  return nil
end

function BehaviorTree_GetTempNodebyNodeid(defid, nodeid)
  if defid and nodeid and _AITreeTemp[defid] and _AITreeTemp[defid][nodeid] then
    return _AITreeTemp[defid][nodeid]
  end
  return nil
end

function BehaviorTree_GetTempNode(defid)
  if defid and _AITreeTemp[defid] then
    return _AITreeTemp[defid]
  end
  return nil
end

function BehaviorTree_AddTempNode(defid, nodeid, node)
  if defid and nodeid and node then
    if not _AITreeTemp[defid] then
      _AITreeTemp[defid] = {}
    end
    _AITreeTemp[defid][nodeid] = node
  end
end

function BehaviorTree_GetTempBB(defid)
  if defid and _AIBBTemp[defid] then
    return _AIBBTemp[defid]
  end
  return nil
end

function BehaviorTree_AddTempBB(defid, bb)
  if defid and bb then
    _AIBBTemp[defid] = bb
  end
end

function BehaviorTreeRelease()
  if _G.BTTaskMgr then
    _G.BTTaskMgr:delete()
    _G.BTTaskMgr = nil
  end
  if _G.BBManager then
    _G.BBManager:delete()
    _G.BBManager = nil
  end
  if _G.BTManager then
    _G.BTManager:delete()
    _G.BTManager = nil
  end
  if _G.BTService then
    _G.BTService:Release()
    _G.BTService = nil
  end
  G_Manager = {}
  _AiCfgFenv_ = nil
  local inslistsize = #inslist
  for i = inslistsize, 1, -1 do
    local insname = inslist[i]
    if _G[insname] then
      _G[insname]:delete()
      _G[insname] = nil
    end
  end
  GetInst("BTEventManager"):clear()
  _AIBBTemp = {}
  _AITreeTemp = {}
end

function InitAiCfgFenv(debugToggle)
  _AiCfgFenv_ = {}
  local GVMAIApi = class.AIApi.new(debugToggle)
  local GVMAIApiTb = {}
  
  local function Handler(method, obj)
    return function(vir, ...)
      return method(obj, ...)
    end
  end
  
  local list = GVMAIApi:getApiList()
  if list then
    for name, _ in pairs(list) do
      if GVMAIApi[name].__cls__ and class[GVMAIApi[name].__cls__] then
        local apiFnList = class[GVMAIApi[name].__cls__].template or {}
        local fnTb = {}
        GVMAIApiTb[name] = fnTb
        for fnName, fn in pairs(apiFnList) do
          if fnName ~= "constructor" then
            fnTb[fnName] = Handler(GVMAIApi[name][fnName], GVMAIApi[name])
          end
        end
      end
    end
  end
  _AiCfgFenv_.GVMAIApi = GVMAIApiTb
  if AIDefine.BTDataType then
    local tb = {}
    _AiCfgFenv_.BTDataType = tb
    for key, value in pairs(AIDefine.BTDataType) do
      tb[key] = value
    end
  end
end

function GetAiCfgFenv()
  return _AiCfgFenv_
end

function BehaviorTreeLoadBTree(id, btscript, btreeptr)
  local filename = GetBTreeConfig(btscript)
  if not filename then
    return false
  end
  local btree = G_Manager.BTManager:CreateInstance(id, filename, btreeptr)
  if not btree then
    return false
  end
  return true
end

local AIEditWorldType = {
  OWTYPE_SINGLE = 0,
  OWTYPE_CREATE = 1,
  OWTYPE_EXTREMITY = 2,
  OWTYPE_CREATE_RUNGAME = 3,
  OWTYPE_GAMEMAKER = 4,
  OWTYPE_GAMEMAKER_RUN = 5,
  OWTYPE_FREEMODE = 6,
  OWTYPE_RECORD = 9,
  OWTYPE_GAMEMAKER_STUDIO_EDIT = 10,
  OWTYPE_GAMEMAKER_SANDBOXNODE_RUN = 11,
  OWTYPE_GAMEMAKER_STUDIO_RUN = 12
}

function AIBehaviorTreeLoadBTree(id, defid, btscript, btreeptr)
  if WorldMgr and (WorldMgr:getGameMode() == AIEditWorldType.OWTYPE_GAMEMAKER or WorldMgr:getGameMode() == AIEditWorldType.OWTYPE_GAMEMAKER_STUDIO_EDIT) then
    return false
  end
  local defidinfs = {}
  defidinfs.have = true
  defidinfs.id = defid
  local btree = G_Manager.BTManager:AIEditCreateInstance(id, defidinfs, btscript, btreeptr)
  if not btree then
    return false
  end
  return true
end

function BehaviorTreeReleaseBTree(btreeid)
  G_Manager.BTManager:DestroyInstance(btreeid)
  GetInst("BTGetValueManage"):ReleaseFun(btreeid)
end

function BehaviorTreeCreateTask(id, taskname, nodeptr)
  return G_Manager.BTTaskMgr:CreateInstance(id, taskname, nodeptr) ~= nil
end

function BehaviorTreeTaskSetSubparam(id, subparam)
  local task = G_Manager.BTTaskMgr:GetInstance(id)
  if task then
    task:SetSubparam(subparam)
  end
end

function BehaviorTreeDestroyTask(id)
  G_Manager.BTTaskMgr:DestroyInstance(id)
end

function BehaviorTreeBeginTask(id, btreeid)
  local btree = G_Manager.BTManager:GetInstance(btreeid)
  local task = G_Manager.BTTaskMgr:GetInstance(id)
  if task and btree then
    task:Begin(btree)
  end
end

function BehaviorTreeEndTask(id)
  local task = G_Manager.BTTaskMgr:GetInstance(id)
  if task then
    task:End()
  end
end

function BehaviorTreeExecTask(id)
  local task = G_Manager.BTTaskMgr:GetInstance(id)
  if task then
    return task:Run()
  end
  return BTEnum.BTNODERESULT.FAIL
end

function BehaviorTreeUpdateState(id, btreeid)
  local btree = G_Manager.BTManager:GetInstance(btreeid)
  local task = G_Manager.BTTaskMgr:GetInstance(id)
  if task and btree then
    task:Begin(btree)
    local result = task:Run()
    task:End()
    return result
  end
  return BTEnum.BTNODERESULT.FAIL
end

function BehaviorTreeTaskSendDada(id)
  local task = G_Manager.BTTaskMgr:GetInstance(id)
  if task then
    return task:SendDataToDebug()
  end
end

function BehaviorTreeLoadBlackboard(id, btscript, blackboard)
  local filename = GetBlackboardConfig(btscript)
  if not filename then
    return false
  end
  local bb = G_Manager.BBManager:CreateInstance(id, filename, blackboard)
  if not bb then
    return false
  end
  local initFuncName = "InitBlackboard_" .. btscript
  local initFunc = _G[initFuncName]
  if initFunc then
    initFunc(bb)
  end
  return true
end

function AIEditBehaviorTreeLoadBlackboard(id, defid, btscript, blackboard)
  local defidinfs = {}
  defidinfs.have = true
  defidinfs.id = defid
  local bb = G_Manager.BBManager:AIEditCreateInstance(id, defidinfs, btscript, blackboard)
  if not bb then
    return false
  end
  return true
end

function BehaviorTreeReleaseBlackboard(id)
  G_Manager.BBManager:DestroyInstance(id)
end

function BehaviorTreeBlackboardSetData(id, key, value)
  local bb = G_Manager.BBManager:GetInstance(id)
  if bb then
    return bb:SetData(key, value)
  end
  return false
end

function BehaviorTreeBlackboardGetData(id, key)
  local bb = G_Manager.BBManager:GetInstance(id)
  if bb then
    return bb:GetData(key)
  end
  return nil
end

function BTDataEncodeLuaData(luadata, valtype, value, isload, name)
  if not luadata then
    return false
  end
  local ok = false
  if valtype == BTLuaDataType_Bool then
    if value == nil then
      value = false
    else
      value = value ~= false and true or false
    end
    if luadata:SetValue_Bool(value) then
      ok = true
    end
  elseif valtype == BTLuaDataType_Number then
    value = tonumber(value) or 0
    if luadata:SetValue_Number(value) then
      ok = true
    end
  elseif valtype == BTLuaDataType_String then
    value = type(value) == "string" and value or ""
    if luadata:SetValue_String(value) then
      ok = true
    end
  elseif valtype == BTLuaDataType_Vector3 then
    local x, y, z = 0, -1, 0
    if type(value) == "table" then
      x = tonumber(value.x) or x
      y = tonumber(value.y) or y
      z = tonumber(value.z) or z
    end
    if luadata:SetValue_Vector3(x, y, z) then
      ok = true
    end
  elseif valtype == BTLuaDataType_ArrayNumber then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        arr[k] = tonumber(v) or 0
      end
    end
    local size = luadata:SetValue_ArrayNumber(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayNumber_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayNumber(1)
      luadata:SetValue_ArrayNumber_ByIndex(0, 0)
    end
  elseif valtype == BTLuaDataType_Object then
    local objid = 0
    objid = type(value) == "table" and tonumber(value.actor) or objid
    if luadata:SetValue_Object(objid) then
      ok = true
    end
  elseif valtype == BTLuaDataType_Item then
    local itemid, num, isgroup = 0, 1, false
    if type(value) == "table" then
      itemid = tonumber(value.itemid) or itemid
      num = tonumber(value.num) or num
      if value.isgroup ~= nil then
        isgroup = value.isgroup and true or false
      end
    end
    if luadata:SetValue_Item(itemid, num, isgroup) then
      ok = true
    end
  elseif valtype == BTLuaDataType_ArrayItem then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        local itemid, num, isgroup = 0, 1, false
        if type(v) == "table" then
          itemid = tonumber(v.itemid) or itemid
          num = tonumber(v.num) or num
          if v.isgroup ~= nil then
            isgroup = v.isgroup and true or false
          end
        end
        arr[k] = {
          itemid = itemid,
          num = num,
          isgroup = isgroup
        }
      end
    end
    local size = luadata:SetValue_ArrayItem(#arr)
    if size then
      for i = 1, size do
        local iteminfo = arr[i]
        luadata:SetValue_ArrayItem_ByIndex(i - 1, iteminfo.itemid, iteminfo.num, iteminfo.isgroup)
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayItem(1)
      luadata:SetValue_ArrayItem_ByIndex(0, 0, 0, false)
    end
  elseif valtype == BTLuaDataType_ArrayObject then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        local objid = 0
        objid = type(v) == "table" and tonumber(v.objid) or objid
        arr[k] = {objid = objid}
      end
    end
    local size = luadata:SetValue_ArrayObject(#arr)
    if size then
      for i = 1, size do
        local info = arr[i]
        luadata:SetValue_ArrayObject_ByIndex(i - 1, info.objid)
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayObject(1)
      luadata:SetValue_ArrayObject_ByIndex(0, 0)
    end
  elseif valtype == BTLuaDataType_ArrayString then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        local objid = v or 0
        arr[k] = {objid}
      end
    end
    local size = luadata:SetValue_ArrayString(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayString_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      luadata:SetValue_ArrayString(1)
      luadata:SetValue_ArrayString_ByIndex(0, "")
    end
  elseif valtype == BTLuaDataType_Player then
    local uin = value and value.uin or 0
    if uin == 0 and value and value.actor then
      uin = value.actor
    end
    if luadata:SetValue_Player(uin) then
      ok = true
    end
  elseif valtype == BTLuaDataType_ArrayPlayer then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        local objid = v.uin or 0
        arr[k] = objid
      end
    end
    local size = luadata:SetValue_ArrayPlayer(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayPlayer_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayPlayer(1)
      luadata:SetValue_ArrayPlayer_ByIndex(0, 0)
    end
  elseif valtype == BTLuaDataType_ArrayVector3 then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        local x, y, z = 0, 0, 0
        x = tonumber(v.x) or x
        y = tonumber(v.y) or y
        z = tonumber(v.z) or z
        arr[k] = {
          x = x,
          y = y,
          z = z
        }
      end
      local size = luadata:SetValue_ArrayVector3(#arr)
      if size then
        for i = 1, size do
          luadata:SetValue_ArrayVector3_ByIndex(i - 1, arr[i].x, arr[i].y, arr[i].z)
        end
      end
    else
      local size = luadata:SetValue_ArrayVector3(1)
      luadata:SetValue_ArrayVector3_ByIndex(0, 0, 0, 0)
    end
    ok = true
  elseif valtype == BTLuaDataType_Area then
    local areaid = 0
    if type(value) == "table" then
      if value.areaid then
        areaid = value.areaid or 0
      end
    elseif type(value) == "number" then
      areaid = value
    end
    ok = true
    luadata:SetValue_Area(areaid)
  elseif valtype == BTLuaDataType_ArrayArea then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        local areaid = 0
        if v.areaid then
          areaid = v.areaid
        end
        arr[k] = areaid
      end
    end
    local size = luadata:SetValue_ArrayArea(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayArea_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      luadata:SetValue_ArrayArea(1)
      luadata:SetValue_ArrayArea_ByIndex(0, 0)
      ok = true
    end
  elseif valtype == BTLuaDataType_ArrayBool then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        arr[k] = v or false
      end
    end
    local size = luadata:SetValue_ArrayBool(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayBool_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayBool(1)
      luadata:SetValue_ArrayBool_ByIndex(0, false)
    end
  elseif valtype == BTLuaDataType_ActorType then
    local typeid = 0
    if type(value) == "table" and value.actorid then
      typeid = tonumber(value.actorid)
    end
    ok = true
    luadata:SetValue_ActorType(typeid)
  elseif valtype == BTLuaDataType_BlockType then
    local typeid = 0
    if type(value) == "table" and value.blockid then
      typeid = tonumber(value.blockid)
    end
    ok = true
    luadata:SetValue_BlockType(typeid)
  elseif valtype == BTLuaDataType_ItemType then
    local typeid = 0
    if type(value) == "table" and value.itemid then
      typeid = tonumber(value.itemid)
    end
    ok = true
    luadata:SetValue_ItemType(typeid)
  elseif valtype == BTLuaDataType_EffectType then
    local typeid = 0
    if type(value) == "table" and value.effectid then
      typeid = tonumber(value.effectid)
    end
    ok = true
    luadata:SetValue_EffectType(typeid)
  elseif valtype == BTLuaDataType_ArrayActorType then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        arr[k] = v.actorid or 0
      end
    end
    local size = luadata:SetValue_ArrayActorType(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayType_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayActorType(1)
      luadata:SetValue_ArrayType_ByIndex(0, 0)
    end
  elseif valtype == BTLuaDataType_ArrayBlockType then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        arr[k] = v.blockid or 0
      end
    end
    local size = luadata:SetValue_ArrayBlockType(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayType_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayBlockType(1)
      luadata:SetValue_ArrayType_ByIndex(0, 0)
    end
  elseif valtype == BTLuaDataType_ArrayItemType then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        arr[k] = v.itemid or 0
      end
    end
    local size = luadata:SetValue_ArrayItemType(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayType_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayItemType(1)
      luadata:SetValue_ArrayType_ByIndex(0, 0)
    end
  elseif valtype == BTLuaDataType_ArrayEffectType then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        arr[k] = v.effectid or 0
      end
    end
    local size = luadata:SetValue_ArrayEffectType(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayType_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayEffectType(1)
      luadata:SetValue_ArrayType_ByIndex(0, 0)
    end
  elseif valtype == BTLuaDataType_Timer then
    local timerid
    if value and type(value) == "table" and value.timerid then
      timerid = tonumber(value.timerid)
    else
      timerid = 0
      if isload and name then
        local ss_miniTimer = BTService:GetSSObj("MiniTimer")
        local ret
        ret, timerid = ss_miniTimer:createTimer(name)
        if ret ~= ErrorCode.OK then
          timerid = 0
        end
      end
    end
    luadata:SetValue_Timer(timerid)
    ok = true
  elseif valtype == BTLuaDataType_ArrayTimer then
    local arr = {}
    if type(value) == "table" then
      for k, v in ipairs(value) do
        arr[k] = v.timerid or 0
      end
    end
    local size = luadata:SetValue_ArrayTimer(#arr)
    if size then
      for i = 1, size do
        luadata:SetValue_ArrayTimer_ByIndex(i - 1, arr[i])
      end
      ok = true
    else
      ok = true
      luadata:SetValue_ArrayTimer(1)
      luadata:SetValue_ArrayTimer_ByIndex(0, 0)
    end
  end
  if not ok then
    print("BT ERROR! BTDataEncodeLuaData valtype=" .. tostring(valtype) .. ", value=", value)
  end
  return ok
end

function BTDataDecodeLuaData(luadata)
  if not luadata then
    return false, nil
  end
  local valtype = luadata:GetType()
  if not valtype or valtype == BTLuaDataType_Idle then
    return false, nil, ""
  end
  local ok = false
  local data
  local strtype = ""
  if valtype == BTLuaDataType_Bool then
    data = luadata:GetValue_Bool()
    ok = true
    strtype = "val"
  elseif valtype == BTLuaDataType_Number then
    data = luadata:GetValue_Number()
    ok = true
    strtype = "val"
  elseif valtype == BTLuaDataType_String then
    data = luadata:GetValue_String()
    ok = true
    strtype = "val"
  elseif valtype == BTLuaDataType_Vector3 then
    local v3 = luadata:GetValue_Vector3()
    if v3 then
      data = {
        x = v3._x,
        y = v3._y,
        z = v3._z
      }
      ok = true
      strtype = "pos"
    end
  elseif valtype == BTLuaDataType_ArrayNumber then
    local arr = luadata:GetValue_ArrNumber()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        data[i] = arr._arr[i - 1] or 0
      end
      ok = true
      strtype = "valarray"
    end
  elseif valtype == BTLuaDataType_Object then
    local obj = luadata:GetValue_Object()
    if obj then
      data = {
        actor = obj._objid
      }
      ok = true
      strtype = "actorarray"
    end
  elseif valtype == BTLuaDataType_Item then
    local iteminfo = luadata:GetValue_Item()
    if iteminfo then
      data = {
        itemid = iteminfo._itemid,
        num = iteminfo._num,
        isgroup = iteminfo._isgroup and true or false
      }
      ok = true
      strtype = "item"
    end
  elseif valtype == BTLuaDataType_ArrayItem then
    local arr = luadata:GetValue_ArrItem()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        local iteminfo = arr._arr[i - 1]
        local itemid = iteminfo and iteminfo._itemid or 0
        local num = iteminfo and iteminfo._num or 1
        local isgroup = iteminfo and iteminfo._isgroup and true or false
        data[i] = {
          itemid = itemid,
          num = num,
          isgroup = isgroup
        }
      end
      strtype = "itemarray"
      ok = true
    end
  elseif valtype == BTLuaDataType_ArrayObject then
    local arr = luadata:GetValue_ArrObject()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        local objinfo = arr._arr[i - 1]
        local objid = objinfo and objinfo._objid or 0
        data[i] = {objid = objid}
      end
      strtype = "actorarray"
      ok = true
    end
  elseif valtype == BTLuaDataType_ArrayString then
    if luadata.Get_ArrStringSize then
      local num = luadata:Get_ArrStringSize()
      data = {}
      for i = 1, num do
        local objinfo = luadata:Get_ArrStringByIndex(i - 1)
        objinfo = objinfo or ""
        data[i] = objinfo
      end
    else
      local arr = luadata:GetValue_ArrString()
      if arr then
        local size = arr._size
        data = {}
        for i = 1, size do
          local objinfo
          if arr._arr[i - 1] then
            if arr._arr[i - 1]._str then
              objinfo = arr._arr[i - 1]._str
            else
              objinfo = arr._arr[i - 1]
            end
          else
            objinfo = ""
          end
          data[i] = objinfo
        end
        ok = true
        strtype = "valarray"
      end
    end
  elseif valtype == BTLuaDataType_Player then
    local playerinfo = luadata:GetValue_Player()
    if playerinfo then
      data = {
        uin = playerinfo._uin
      }
      ok = true
      strtype = "player"
    end
  elseif valtype == BTLuaDataType_ArrayVector3 then
    local arr = luadata:GetValue_ArrVecror3()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        local vectorinfo = arr._arr[i - 1]
        data[i] = {
          x = vectorinfo._x,
          y = vectorinfo._y,
          z = vectorinfo._z
        }
      end
      strtype = "posarray"
      ok = true
    end
  elseif valtype == BTLuaDataType_Area then
    local area = luadata:GetValue_Area()
    if area then
      data = {
        areaid = area._areaid
      }
      strtype = "area"
      ok = true
    end
  elseif valtype == BTLuaDataType_ArrayArea then
    local arr = luadata:GetValue_ArrayArea()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        local areainfo = arr._arr[i - 1]
        data[i] = {
          areaid = areainfo._areaid
        }
      end
      strtype = "areaarray"
      ok = true
    end
  elseif valtype == BTLuaDataType_ArrayBool then
    local arr = luadata:GetValue_ArrayBool()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        data[i] = arr._arr[i - 1]
      end
      ok = true
      strtype = "valarray"
    end
  elseif valtype == BTLuaDataType_ActorType then
    local typeinfo = luadata:GetValue_Type()
    if typeinfo then
      data = {
        actorid = typeinfo._type
      }
      ok = true
      strtype = "actortype"
    end
  elseif valtype == BTLuaDataType_BlockType then
    local typeinfo = luadata:GetValue_Type()
    if typeinfo then
      data = {
        blockid = typeinfo._type
      }
      ok = true
      strtype = "blocktype"
    end
  elseif valtype == BTLuaDataType_ItemType then
    local typeinfo = luadata:GetValue_Type()
    if typeinfo then
      data = {
        itemid = typeinfo._type
      }
      ok = true
      strtype = "itemtype"
    end
  elseif valtype == BTLuaDataType_EffectType then
    local typeinfo = luadata:GetValue_Type()
    if typeinfo then
      data = {
        effectid = typeinfo._type
      }
      ok = true
      strtype = "effecttype"
    end
  elseif valtype == BTLuaDataType_ArrayActorType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        data[i] = {
          actorid = arr[i - 1]._type
        }
      end
      ok = true
      strtype = "array"
    end
  elseif valtype == BTLuaDataType_ArrayBlockType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        data[i] = {
          blockid = arr[i - 1]._type
        }
      end
      ok = true
      strtype = "array"
    end
  elseif valtype == BTLuaDataType_ArrayItemType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        data[i] = {
          itemid = arr[i - 1]._type
        }
      end
      ok = true
      strtype = "array"
    end
  elseif valtype == BTLuaDataType_ArrayEffectType then
    local arr = luadata:GetValue_ArrayType()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        data[i] = {
          effectid = arr[i - 1]._type
        }
      end
      ok = true
      strtype = "array"
    end
  elseif valtype == BTLuaDataType_Timer then
    local timer = luadata:GetValue_Timer()
    if timer then
      data = {
        timerid = timer._timerid
      }
      ok = true
      strtype = "timer"
    end
  elseif valtype == BTLuaDataType_ArrayTimer then
    local arr = luadata:GetValue_ArrayTimer()
    if arr then
      local size = arr._size
      data = {}
      for i = 1, size do
        data[i] = {
          timerid = arr[i - 1]._timerid
        }
      end
      ok = true
      strtype = "timerarray"
    end
  end
  if not ok then
    print("BT ERROR! BTDataDecodeLuaData valtype=" .. tostring(valtype))
  end
  return ok, data, strtype
end

function BTExecGetValue(code, param, treeid)
  local luadata = code:GetLuadata()
  local strToType = {
    [AIDefine.ValueType.String] = BTLuaDataType_String,
    [AIDefine.ValueType.Number] = BTLuaDataType_Number,
    [AIDefine.ValueType.Boolean] = BTLuaDataType_Bool,
    [AIDefine.ValueType.Vector3] = BTLuaDataType_Vector3,
    [AIDefine.ValueType.Object] = BTLuaDataType_Object,
    [AIDefine.ValueType.Item] = BTLuaDataType_Item,
    [AIDefine.ValueType.ArrayNumber] = BTLuaDataType_ArrayNumber,
    [AIDefine.ValueType.ArrayItem] = BTLuaDataType_ArrayItem,
    [AIDefine.ValueType.ArrayObject] = BTLuaDataType_ArrayObject,
    [AIDefine.ValueType.ArrayString] = BTLuaDataType_ArrayString,
    [AIDefine.ValueType.Player] = BTLuaDataType_Player,
    [AIDefine.ValueType.ArrayPlayer] = BTLuaDataType_ArrayPlayer,
    [AIDefine.ValueType.ArrayVector3] = BTLuaDataType_ArrayVector3,
    [AIDefine.ValueType.Area] = BTLuaDataType_Area,
    [AIDefine.ValueType.ArrayArea] = BTLuaDataType_ArrayArea,
    [AIDefine.ValueType.ArrayBool] = BTLuaDataType_ArrayBool,
    [AIDefine.ValueType.ActorType] = BTLuaDataType_ActorType,
    [AIDefine.ValueType.ArrayActorType] = BTLuaDataType_ArrayActorType,
    [AIDefine.ValueType.BlockType] = BTLuaDataType_BlockType,
    [AIDefine.ValueType.ArrayBlockType] = BTLuaDataType_ArrayBlockType,
    [AIDefine.ValueType.ItemType] = BTLuaDataType_ItemType,
    [AIDefine.ValueType.ArrayItemType] = BTLuaDataType_ArrayItemType,
    [AIDefine.ValueType.EffectType] = BTLuaDataType_EffectType,
    [AIDefine.ValueType.ArrayEffectType] = BTLuaDataType_ArrayEffectType,
    [AIDefine.ValueType.Timer] = BTLuaDataType_Timer,
    [AIDefine.ValueType.ArrayTimer] = BTLuaDataType_ArrayTimer
  }
  if luadata then
    local lparam = StrToTable(param)
    if lparam.funid then
      local fun = GetInst("BTGetValueManage"):GetFun(treeid, lparam.funid)
      local btree = G_Manager.BTManager:GetInstance(treeid)
      if fun and btree then
        local controller = BTExecGetController(btree)
        local result = fun({controller = controller})
        result = GetInst("BTGetValueManage"):DealReesul(lparam.valtype, result)
        BTDataEncodeLuaData(luadata, strToType[lparam.valtype], result)
      end
    end
  end
end

function BTIsExitGetValueFun(param, treeid)
  local lparam = StrToTable(param)
  if lparam.funid then
    local fun = GetInst("BTGetValueManage"):GetFun(treeid, lparam.funid)
    if fun then
      return true
    end
  end
  return false
end

function BTExecGetController(btree)
  local blackboard = btree and btree:GetBlackboard()
  local targetf = btree and btree:GetTargetF()
  local luabb = btree:GetLuaBB()
  local controller = {
    bb = {
      set = function(key, data)
        return blackboard and key and blackboard:SetData(key, data)
      end,
      get = function(key)
        if type(key) ~= "string" then
          return key
        end
        return blackboard and blackboard:GetData(key)
      end
    },
    luabb = luabb,
    target = {
      get = function(type)
        return targetf and targetf(type)
      end,
      getobjid = function()
        if targetf then
          local obj = targetf()
          if obj then
            return obj:getObjId()
          end
        end
        return 0
      end
    }
  }
  return controller
end

function BTGetAiID(actorDefID)
  if GetInst("AILibDBManager") then
    local str = GetInst("AILibDBManager"):GetActorBindedProjectUUID(actorDefID)
    if str == nil then
      str = ""
    end
    return str
  end
  return ""
end

function BTGetAiDir(uuid)
  if GetInst("AIEditorUIHelper") then
    return GetInst("AIEditorUIHelper"):GetCurMapExecutableTree(uuid)
  end
  return ""
end

function BTDebugBegainSendData()
  if GetInst("BTDebugDataManage") then
    return GetInst("BTDebugDataManage"):begainSendData()
  end
  return 0
end

function BTDebugAddValue(id, val)
  local ok, data, strtype = BTDataDecodeLuaData(val)
  if ok and GetInst("BTDebugDataManage") then
    GetInst("BTDebugDataManage"):addData(id, data, strtype)
  end
end

function BTDebugEndSendData(treeid, nodeid, id)
  if GetInst("BTDebugDataManage") then
    GetInst("BTDebugDataManage"):EndSendData(treeid, nodeid, id)
  end
end

function BTGetMsgValById(msgid, valid)
  return GetInst("BTEventManager"):GetEventParam(msgid, valid)
end

function BTAddMsg(msgid, param)
  GetInst("BTEventManager"):AddEvent(msgid, param)
end

function BTNewAddMsg(msgid, ...)
  local prams = {
    ...
  }
  GetInst("BTEventManager"):AddEvent(msgid, prams)
end

function InitTreeSendDada(treeid)
  local btree = G_Manager.BTManager:GetInstance(treeid)
  if btree then
    btree:InitSendDebugdata()
  end
end
