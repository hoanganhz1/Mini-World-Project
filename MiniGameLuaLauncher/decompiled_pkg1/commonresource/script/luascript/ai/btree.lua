if not BTClass then
  assert(false)
  return
end
if not BTClass.BTBlackboard then
  assert(false)
  return
end
local BTreeClass = BTClass:Class("BTree")

function BTreeClass:constructor(id, defid, cfg, btname, btreeptr)
  self.id = id
  self.btname = tostring(btname)
  self.this = btreeptr
  local pnode = self:CreateNodeTree(cfg, nil, defid)
  if pnode then
    local ok = self:SetBTreeNode(pnode)
    if not ok then
      self:DestroyNodeTree(pnode)
    end
  end
  self.m_luabb = {}
end

function BTreeClass:destructor()
  self.id = nil
  self.btname = nil
  self.this = nil
  self.m_luabb = nil
end

function BTreeClass:CreateNodeTree(cfg, parent, defid)
  parent = parent or nil
  if type(cfg) ~= "table" then
    return nil
  end
  local nodetype = cfg.node
  local param = cfg.param
  local children = cfg.children
  local nodeid = cfg.nodeid
  if param and param.script == "BTTask_commonTips" and (not LuaInterface or not LuaInterface:isdebug()) then
    nodetype = "BTNodeSuccess"
    param = {
      tip = "BTTask_commonTips"
    }
  end
  if not nodetype then
    print("BT-ERROR : create node : nodetype is error! cfg=", cfg)
    return nil
  end
  local subparam = param and param.subparam
  local pnode = self:CreateNode(nodetype, parent, param, subparam, nodeid, defid)
  if not pnode then
    print("BT ERROR : create node failed! nodetype=" .. tostring(nodetype) .. ", parentid=" .. tostring(parent and parent:GetInstanceID()) .. ", param=", param)
    return nil
  end
  if (nodetype == "BTNodeTaskLua" or nodetype == "BTNodeConditionLua") and type(cfg.param.__USE_LOCAL_TABLE_) == "table" then
    if not _G.BTTaskMgr:CreateInstanceByCfg(pnode:GetInstanceID(), nil, "__USE_LOCAL_TABLE_", cfg.param.__USE_LOCAL_TABLE_, pnode) then
      return nil
    end
    if subparam then
      BehaviorTreeTaskSetSubparam(pnode:GetInstanceID(), subparam)
    end
  end
  if children then
    if not children[1] and next(children) then
      children = {children}
    end
    for _, childcfg in ipairs(children) do
      local childnode = self:CreateNodeTree(childcfg, pnode, defid)
      if not childnode then
        print("BT ERROR : create node tree failed! childcfg=", childcfg)
        print("BT ERROR : create node tree failed! parentcfg=", cfg)
      end
    end
  end
  return pnode
end

function BTreeClass:DestroyNodeTree(pnode)
  self:DestroyNode(pnode)
end

function BTreeClass:SetBTreeNode(pnode)
  if BTCreator and BTCreator.SetBTreeNode then
    return BTCreator:SetBTreeNode(self.this, pnode)
  end
  return false
end

function BTreeClass:FillParam(param, callback)
  if not param then
    return
  end
  for key, val in pairs(param) do
    local nodedata = BTCreator:LockNodeData()
    if not nodedata then
      print("BT ERROR! fill param failed! lock node data failed!")
      break
    end
    local ok, ret = pcall(function()
      if key == "subparam" then
        return false
      end
      nodedata:Clear()
      local ok = false
      local tempval = val
      if type(val) == "table" and val.paramtype then
        if val.paramtype == AIDefine.BtreeParamType.Val then
          tempval = val.val
        elseif val.paramtype == AIDefine.BtreeParamType.Enum then
          local str = VisualCodeApiProxy:GetEnumInfo(val.val)
          if str then
            tempval = str
            local num = tonumber(str)
            if num then
              tempval = num
            elseif str == "true" or str == "false" then
              tempval = BTService:GetBoolVal(str)
            end
          end
        elseif val.paramtype == AIDefine.BtreeParamType.GetValueFun then
          return true
        else
          MiniLog("BT ERROR! fill param failed! node param valtype error! ", key, val.paramtype)
          return false
        end
      end
      local typeval = type(tempval)
      if type(key) == "number" and typeval == "table" and next(tempval) == nil then
        return false
      end
      if typeval == "boolean" then
        nodedata:SetValue_Bool(tempval)
        ok = true
      elseif typeval == "number" then
        nodedata:SetValue_Number(tempval)
        ok = true
      elseif typeval == "string" then
        nodedata:SetValue_String(tempval)
        ok = true
      elseif typeval == "table" then
        local size = #tempval
        if 0 < size then
          local typevaldata = type(tempval[1])
          if typevaldata == "number" then
            nodedata:SetValue_ArrayNumber(size)
            for i = 1, size do
              nodedata:SetValue_ArrayNumber_ByIndex(i - 1, tempval[i])
            end
            ok = true
          else
            print("BT ERROR! fill node param failed! param is array, but data type is invalid! type(val[1])=" .. tostring(typevaldata))
          end
        elseif tempval.x and tempval.y and tempval.z then
          local x, y, z = tonumber(tempval.x), tonumber(tempval.y), tonumber(tempval.z)
          if x and y and z then
            nodedata:SetValue_Vector3(x, y, z)
            ok = true
          end
        elseif next(tempval) then
          print("BT ERROR! fill node param failed! param is table, but data is invalid! val=", tempval)
        end
      else
        print("BT ERROR! fill node param failed! param type is invalid! type(val)=" .. tostring(typeval))
      end
      return ok
    end)
    if ok and ret then
      if type(val) == "table" and val.paramtype and val.paramtype == AIDefine.BtreeParamType.GetValueFun then
        callback(key, val, true)
      else
        callback(key, nodedata)
      end
    elseif not ok then
      print("BT ERROR! fill node param failed! lua_pcall error! errorlog=" .. tostring(ret))
    end
    BTCreator:UnlockNodeData()
  end
end

function BTreeClass:CreateNode(nodetype, parent, param, subparam, nodeid, defid)
  if not BTCreator or not BTCreator.CreateNode then
    print("BT ERROR! create node failed! cpp function can not found!")
    return nil
  end
  local pnode
  local tempnode = BehaviorTree_GetTempNodebyNodeid(defid, nodeid)
  if tempnode then
    pnode = tempnode.node:CpoyNode(parent)
    if next(tempnode.getvals) ~= nil then
      for key, value in pairs(tempnode.getvals) do
        local nodeinfo = {}
        local id = GetInst("BTGetValueManage"):Regfun(self.id, value.func)
        nodeinfo.funid = id
        nodeinfo.paramtype = value.paramtype
        nodeinfo.valtype = value.valtype
        pnode:addGetValueNode(key, TableToStr(nodeinfo))
      end
    end
    if tempnode.subparam then
      if tempnode.script == "UGCTask_EventBeMsg" and tempnode.subparam[1] and type(tempnode.subparam[1].val) == "string" and tempnode.subparam[1].val ~= "" then
        GameVM.ScriptSupportEvent:addAICustomEventFunc(tempnode.subparam[1].val, function(event)
          BTAddMsg(tempnode.subparam[1].val, event)
        end)
      end
      local id = pnode:GetInstanceID()
      local sctr = pnode:GetScriptTask()
      if sctr then
        local ressult = BehaviorTreeCreateTask(id, sctr, pnode)
      end
      BehaviorTreeTaskSetSubparam(id, tempnode.subparam)
    else
      local id = pnode:GetInstanceID()
      local sctr = pnode:GetScriptTask()
      if sctr and id then
        local ressult = BehaviorTreeCreateTask(id, sctr, pnode)
      end
    end
  else
    local getvals = {}
    local nodeinfos = {}
    if nodeid == nil or type(nodeid) ~= "string" then
      pnode = BTCreator:CreateNode(nodetype, parent)
    else
      pnode = BTCreator:AIEditCreateNode(nodetype, nodeid, parent)
    end
    if not pnode then
      print("BT ERROR! create node failed! nodetype=" .. tostring(nodetype) .. ", parentid=" .. tostring(parent and parent:GetInstanceID()))
      return nil
    end
    if param then
      self:FillParam(param, function(key, nodedata, iscreatGetValfun)
        if iscreatGetValfun then
          local nodeinfo = {}
          local id = GetInst("BTGetValueManage"):Regfun(self.id, nodedata.func)
          nodeinfo.funid = id
          nodeinfo.paramtype = nodedata.paramtype
          nodeinfo.valtype = nodedata.valtype
          pnode:addGetValueNode(key, TableToStr(nodeinfo))
          if nodeid and type(nodeid) ~= "string" then
            nodeinfo.func = nodedata.func
            getvals[key] = nodeinfo
          end
        else
          pnode:SetParam(key, nodedata)
        end
      end)
    end
    pnode:Init()
    if subparam then
      if param and param.script == "UGCTask_EventBeMsg" and subparam[1] and type(subparam[1].val) == "string" and subparam[1].val ~= "" then
        GameVM.ScriptSupportEvent:addAICustomEventFunc(subparam[1].val, function(event)
          BTAddMsg(subparam[1].val, event)
        end)
      end
      local id = pnode:GetInstanceID()
      local sctr = pnode:GetScriptTask()
      if sctr and id then
        local ressult = BehaviorTreeCreateTask(id, sctr, pnode)
      end
      BehaviorTreeTaskSetSubparam(id, subparam)
    else
      local id = pnode:GetInstanceID()
      local sctr = pnode:GetScriptTask()
      if sctr and id then
        local ressult = BehaviorTreeCreateTask(id, sctr, pnode)
      end
    end
    if defid and nodeid and type(nodeid) == "string" then
      nodeinfos.node = pnode:CpoyNode(nil)
      nodeinfos.subparam = subparam
      nodeinfos.script = param.script
      nodeinfos.getvals = getvals
      BehaviorTree_AddTempNode(defid, nodeid, nodeinfos)
    end
  end
  return pnode
end

function BTreeClass:DestroyNode(pnode)
  if not pnode then
    return
  end
  pnode:Release()
  if BTCreator and BTCreator.DestroyNode then
    BTCreator:DestroyNode(nodeid)
  end
end

function BTreeClass:GetBlackboard()
  local bbid = self.this:GetBlackboardID()
  if 0 < bbid then
    local bb = bbid and BBManager:GetInstance(bbid)
    return bb
  else
    return nil
  end
end

function BTreeClass:GetTargetF()
  local type2Function = {
    mob = "GetTargetMob",
    player = "GetTargetPlayer"
  }
  return function(type)
    local fname = type and type2Function[type] or "GetTarget"
    local this = self.this
    return this and this[fname](this)
  end
end

function BTreeClass:GetNodeByKey(key)
  return self.this:GetNodeByKey(key)
end

function BTreeClass:GetLuaBB()
  return self.m_luabb
end

function BTreeClass:InitSendDebugdata()
  if self.this then
    self.this:initSendDebugdata()
  end
end
