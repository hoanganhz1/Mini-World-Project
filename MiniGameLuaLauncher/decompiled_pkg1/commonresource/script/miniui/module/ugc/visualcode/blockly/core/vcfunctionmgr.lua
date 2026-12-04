local VCFunctionMgr = ClassEx("VCFunctionMgr")
local instance

function VCFunctionMgr:GetInst()
  if instance == nil then
    instance = ClassList.VCFunctionMgr.instance()
  end
  return instance
end

function VCFunctionMgr:Init(param)
  self.owid = 0
  self.uin = 0
  self.actorid = 0
  self.bValid = false
  self.bDirty = false
  self.createTime = 0
  self.modifyTime = 0
  self.actorFunctionDeclareDB = {}
  self.actorFunctinReturnDB = {}
  self.functionCallReferMap = {}
end

function VCFunctionMgr:Open(owid, uin, actorid)
  self.owid = owid
  self.uin = uin
  self.actorid = actorid
  self.bValid = false
  self.bDirty = false
  self.actorFunctionDeclareDB = {}
  self.actorFunctinReturnDB = {}
  self.functionCallReferMap = {}
  if self:Load() then
    self.bValid = true
    return true
  end
  self.owid = 0
  self.uin = 0
  return false
end

function VCFunctionMgr:SaveAndClose()
  self:Save()
  self:Close()
end

function VCFunctionMgr:Close()
  self.owid = 0
  self.uin = 0
  self.actorid = 0
  self.bValid = false
  self.bDirty = false
  self.actorFunctionDeclareDB = {}
  self.actorFunctinReturnDB = {}
  self.functionCallReferMap = {}
end

function VCFunctionMgr:Load()
  local function FirstCreate()
    self.createTime = os.time()
    
    self.modifyTime = self.createTime
    self.bValid = true
    self.bDirty = true
    self:Save()
  end
  
  if not GetInst("UgcFileSystem"):IsFileExisted(self:GetPath()) then
    FirstCreate()
    return true
  end
  local filename = self:GetPath()
  local json = GetInst("VCBlockMgr"):ReadFile(filename)
  local tablecfg = GetInst("UgcFileSystem"):Json2Table(json)
  if not self:InitFromTable(tablecfg) then
    GetInst("VCBlockMgr"):SaveFile(filename .. "." .. os.time(), json)
    FirstCreate()
    return true
  end
  if self:ClearDeletedFuncRefers() then
    self.bDirty = true
    self.bValid = true
  end
  self:DealOldErrorData()
  self:Save()
  return true
end

function VCFunctionMgr:DealOldErrorData()
  for i = #self.actorFunctionDeclareDB, 1, -1 do
    if self.actorFunctionDeclareDB[i].referId == nil then
      table.remove(self.actorFunctionDeclareDB, i)
      self.bDirty = true
      self.bValid = true
    end
  end
end

function VCFunctionMgr:Save()
  if not self.bValid or not self.bDirty then
    return false
  end
  local json = GetInst("UgcFileSystem"):Table2Json(self:ToTable())
  GetInst("VCBlockMgr"):SaveFile(self:GetPath(), json)
  self.bDirty = false
  return true
end

function VCFunctionMgr:GetPath()
  return GetInst("VCActorMgr"):GetActorFunctionPath(self.actorid)
end

function VCFunctionMgr:CopyMember(src, desc)
  desc.owid = src.owid
  desc.uin = src.uin
  desc.actorid = src.actorid
  desc.createTime = src.createTime
  desc.modifyTime = src.modifyTime
  desc.actorFunctionDeclareDB = UgcDeepCopy(src.actorFunctionDeclareDB)
  desc.actorFunctinReturnDB = UgcDeepCopy(src.actorFunctinReturnDB)
  desc.functionCallReferMap = UgcDeepCopy(src.functionCallReferMap)
end

function VCFunctionMgr:InitFromTable(tablecfg)
  local fromid = UGCGetInst("UGCMgr"):GetCurOwid()
  if not tablecfg.owid or tablecfg.owid ~= self.owid and tablecfg.owid ~= fromid then
    return false
  end
  if not tablecfg.uin or tablecfg.uin ~= self.uin then
    if UGCLuaMgr and UGCLuaMgr:IsInternalUgcTest() then
      return true
    end
    return false
  end
  if not tablecfg.actorid or tablecfg.actorid ~= self.actorid then
    return false
  end
  self:CopyMember(tablecfg, self)
  return true
end

function VCFunctionMgr:ToTable()
  local cfg = {}
  self:CopyMember(self, cfg)
  return cfg
end

function VCFunctionMgr:FunctionArgCfgToBlockCfg(argcfg, strMsg, Type)
  local blockcfg = {}
  if argcfg.name == VCBlockName.FunctionArg then
    blockcfg.type = VCSpecialType.FunctionArg
    blockcfg.name = VCBlockName.FunctionArg
    blockcfg.value = argcfg.value
    blockcfg.referId = argcfg.id
    blockcfg.output = argcfg.output
  elseif argcfg.name == VCBlockName.EventArg then
    blockcfg.type = VCSpecialType.StringValue
    blockcfg.name = VCBlockName.EventArg
    blockcfg.eventArgName = argcfg.eventArgName
    blockcfg.output = argcfg.output
  elseif argcfg.name == VCBlockName.CustomMsgArg then
    blockcfg.type = VCSpecialType.CustomMsgArg
    blockcfg.name = VCBlockName.CustomMsgArg
    blockcfg.value = argcfg.value
    blockcfg.referId = argcfg.id
    blockcfg.output = argcfg.output
    if argcfg.referId then
      blockcfg.extraParam = {
        msgDefArgId = argcfg.referId
      }
    end
  elseif argcfg.name == VCBlockName.ForeachGroupArg then
    blockcfg.type = VCSpecialType.ForeachGroupArg
    blockcfg.name = VCBlockName.ForeachGroupArg
    blockcfg.value = argcfg.value
    blockcfg.referId = argcfg.id
    blockcfg.output = argcfg.output
  end
  if argcfg.type == VCFieldType.LabelBoolean then
    blockcfg.blockType = VSBlockType.Boolean
  else
    blockcfg.blockType = VSBlockType.Variable
  end
  blockcfg.Type = Type
  blockcfg.messages = {
    {msg = strMsg}
  }
  return blockcfg
end

function VCFunctionMgr:ConstrucFuncMSG(argCount)
  local msg = ""
  for i = 1, argCount do
    msg = msg .. "%" .. i
  end
  return msg
end

function VCFunctionMgr:ConstructFunctionDef(argList)
  if not argList then
    return nil
  end
  local blockcfg = {
    type = VCSpecialType.Function,
    name = VCBlockName.Function,
    preStatement = VSStatementType.Null,
    blockType = VSBlockType.Function,
    Type = VisualCodeDef.ShowBlockType.FUNCTION,
    messages = {
      {
        msg = "",
        args = {}
      }
    }
  }
  blockcfg.messages[1].msg = self:ConstrucFuncMSG(#argList)
  for i = 1, #argList do
    local arg = GetInst("VCBlockMgr"):CustomFuncArgTemplate(argList[i])
    table.insert(blockcfg.messages[1].args, arg)
  end
  return blockcfg
end

function VCFunctionMgr:CanUseFuntionName(name)
  if not name or name == "" then
    return false
  end
  for i = 1, #self.actorFunctionDeclareDB do
    if name == GetInst("VCBlockMgr"):GetCustomFuncBlockName(self.actorFunctionDeclareDB[i]) then
      return false
    end
  end
  return true
end

function VCFunctionMgr:GetFunctionArgList(funcBlockId)
  for i = 1, #self.actorFunctionDeclareDB do
    local blockcfg = self.actorFunctionDeclareDB[i]
    if blockcfg.referId == funcBlockId then
      if blockcfg.extraParam and blockcfg.extraParam.CustomFuncArgList then
        return UgcDeepCopy(blockcfg.extraParam.CustomFuncArgList)
      end
      return nil
    end
  end
  return nil
end

function VCFunctionMgr:FuncDefArgToCallArg(defArg)
  local callArg = UgcDeepCopy(defArg)
  callArg.id = nil
  callArg.output = nil
  callArg.check = defArg.output
  callArg.referId = defArg.id
  if callArg.type == VCFieldType.LabelValue then
    callArg.type = VCInputType.InputValue
    if callArg.checktype == VCValueType.Number then
      callArg.value = 0
    else
      callArg.value = GetS(300198)
    end
  elseif callArg.type == VCFieldType.LabelBoolean then
    callArg.type = VCInputType.InputBoolean
  end
  return callArg
end

function VCFunctionMgr:ConstructCallCfg(blockcfg)
  if not (blockcfg and blockcfg.messages[1] and blockcfg.messages[1].args) or not blockcfg.messages[1].args[1] then
    return nil
  end
  local callBlockCfg = UgcDeepCopy(blockcfg)
  callBlockCfg.preStatement = nil
  callBlockCfg.nextStatement = nil
  callBlockCfg.type = VCSpecialType.FunctionCall
  callBlockCfg.name = VCBlockName.FunctionCall
  callBlockCfg.actionName = self:ConstructCustomFuncName(blockcfg.id)
  callBlockCfg.referId = blockcfg.id
  callBlockCfg.blockType = VSBlockType.Action
  callBlockCfg.id = nil
  local args = callBlockCfg.messages[1].args
  for i = 1, #args do
    callBlockCfg.messages[1].args[i] = self:FuncDefArgToCallArg(args[i])
  end
  callBlockCfg.nextBlock = nil
  return callBlockCfg
end

function VCFunctionMgr:ConstructReturnCfg(block)
  local returnCfg = self:ConstructCallCfg(block)
  returnCfg.type = VCSpecialType.FunctionReturn
  returnCfg.name = VCBlockName.FunctionReturn
  returnCfg.blockType = VSBlockType.Variable
  returnCfg.output = VCValueType.Number
  returnCfg.value = 0
  return returnCfg
end

function VCFunctionMgr:ConstructFunctionArgName(argblockId)
  local paramname = "arg_" .. argblockId
  return paramname
end

function VCFunctionMgr:ConstructCustomFuncName(blockid)
  local funcname = "CustomFunc_" .. blockid
  return funcname
end

function VCFunctionMgr:ResetFunctionDeclare(block, argList)
  local flag = false
  if block.id then
    for i = 1, #self.actorFunctionDeclareDB do
      if self.actorFunctionDeclareDB[i].referId == block.id then
        local item = self:ConstructCallCfg(block)
        item.id = self.actorFunctionDeclareDB[i].id
        item.workspaceId = self.actorFunctionDeclareDB[i].workspaceId
        item.extraParam = item.extraParam or {}
        item.extraParam.CustomFuncArgList = argList
        self.actorFunctionDeclareDB[i] = item
        flag = true
        self.bDirty = true
        break
      end
    end
  end
  return flag
end

function VCFunctionMgr:CreateFunctionDeclare(workspaceId, block)
  local declare = self:ConstructCallCfg(block)
  self.actorFunctionDeclareDB = self.actorFunctionDeclareDB or {}
  declare.id = VCGenUUIDString()
  declare.workspaceId = workspaceId
  table.insert(self.actorFunctionDeclareDB, declare)
  declare.extraParam = {}
  declare.extraParam.CustomFuncArgList = {}
  if block.messages[1] and block.messages[1].args then
    for i = 1, #block.messages[1].args do
      local arg = GetInst("VCBlockMgr"):CustomFuncArgTemplate(block.messages[1].args[i])
      arg.id = block.messages[1].args[i].id
      table.insert(declare.extraParam.CustomFuncArgList, arg)
    end
  end
  if self.functionCallReferMap[block.id] then
    self.functionCallReferMap[block.id].state = "active"
  end
  self.bDirty = true
end

function VCFunctionMgr:DeleteFunctionDeclare(workspaceId, funcBlockId)
  local ret = false
  for i = 1, #self.actorFunctionDeclareDB do
    if self.actorFunctionDeclareDB[i].referId == funcBlockId then
      table.remove(self.actorFunctionDeclareDB, i)
      ret = true
      break
    end
  end
  if self.functionCallReferMap[funcBlockId] then
    self.functionCallReferMap[funcBlockId].state = "deleted"
  end
  self.bDirty = true
  return ret
end

function VCFunctionMgr:ClearDeletedFuncRefers()
  local dirty = false
  for funcBlockId, info in pairs(self.functionCallReferMap) do
    if funcBlockId and info and info.state and info.state == "deleted" then
      self.functionCallReferMap[funcBlockId] = nil
      dirty = true
    end
  end
  return dirty
end

function VCFunctionMgr:GetFuncDeclareById(funcBlockId)
  for i = 1, #self.actorFunctionDeclareDB do
    local blockcfg = self.actorFunctionDeclareDB[i]
    if blockcfg.referId == funcBlockId then
      return blockcfg
    end
  end
  return nil
end

function VCFunctionMgr:GetFuncDeclareList()
  return self.actorFunctionDeclareDB
end

function VCFunctionMgr:OnCreateFuncDefBlock(workspaceId, block)
  self:CreateFunctionDeclare(workspaceId, block)
end

function VCFunctionMgr:OnDeleteFuncDefBlock(workspaceId, block)
  self:DeleteFunctionDeclare(workspaceId, block.id)
end

function VCFunctionMgr:OnFuncDefSetSwitch(workspaceId, blockcfg, switch)
  local funcBlockId = blockcfg.id
  for i = 1, #self.actorFunctionDeclareDB do
    if self.actorFunctionDeclareDB[i].referId == funcBlockId then
      self.actorFunctionDeclareDB[i].switch = switch
      break
    end
  end
end

function VCFunctionMgr:GetFuncDefSwitchState(funcBlockId)
  for i = 1, #self.actorFunctionDeclareDB do
    if self.actorFunctionDeclareDB[i].referId == funcBlockId then
      local switch = self.actorFunctionDeclareDB[i].switch
      return switch
    end
  end
end

function VCFunctionMgr:OnCreateFuncCallBlock(workspaceId, block)
  if not workspaceId or not block.referId then
    return false
  end
  if self:IsInFuncCallReferMap(workspaceId, block.id, block.referId) then
    return true
  end
  if not self.functionCallReferMap[block.referId] then
    self.functionCallReferMap[block.referId] = {}
    self.functionCallReferMap[block.referId].workspaces = {}
  end
  if not self.functionCallReferMap[block.referId].workspaces[workspaceId] then
    self.functionCallReferMap[block.referId].workspaces[workspaceId] = {}
  end
  local refer = {}
  refer.id = block.id
  table.insert(self.functionCallReferMap[block.referId].workspaces[workspaceId], refer)
  self.bDirty = true
  return true
end

function VCFunctionMgr:OnDeleteFuncCallBlock(workspaceId, block)
  if not block.referId then
    return false
  end
  if not self:IsInFuncCallReferMap(workspaceId, block.id, block.referId) then
    return false
  end
  for i = 1, #self.functionCallReferMap[block.referId].workspaces[workspaceId] do
    if block.id == self.functionCallReferMap[block.referId].workspaces[workspaceId][i].id then
      table.remove(self.functionCallReferMap[block.referId].workspaces[workspaceId], i)
      if #self.functionCallReferMap[block.referId].workspaces[workspaceId] == 0 then
        self.functionCallReferMap[block.referId].workspaces[workspaceId] = nil
      end
      self.bDirty = true
      return true
    end
  end
  return false
end

function VCFunctionMgr:IsInFuncCallReferMap(workspaceId, blockid, referId)
  if not self.functionCallReferMap[referId] or not self.functionCallReferMap[referId].workspaces[workspaceId] then
    return false
  end
  local refers = self.functionCallReferMap[referId].workspaces[workspaceId]
  for i = 1, #refers do
    if blockid == refers[i].id then
      return true
    end
  end
  return false
end

function VCFunctionMgr:OnDeleteWorkspace(workspaceId)
  for i = #self.actorFunctionDeclareDB, 1, -1 do
    if self.actorFunctionDeclareDB[i].workspaceId == workspaceId then
      local funcDefId = self.actorFunctionDeclareDB[i].referId
      table.remove(self.actorFunctionDeclareDB, i)
      if self.functionCallReferMap[funcDefId] then
        self.functionCallReferMap[funcDefId] = nil
      end
      self.bDirty = true
    end
  end
end

function VCFunctionMgr:GetFuncCallWorkspaceList(blockid)
  if self.functionCallReferMap and self.functionCallReferMap[blockid] then
    local curActor = GetInst("VCActorMgr"):GetCurActor()
    if not curActor then
      return nil
    end
    local workspaces = self.functionCallReferMap[blockid].workspaces
    local list = {}
    for workspaceId, refers in pairs(workspaces) do
      if workspaceId and refers and 0 < #refers then
        local item = {}
        item.id = workspaceId
        item.name = curActor:GetWorkspaceName(workspaceId)
        item.count = #refers
        table.insert(list, item)
      end
    end
    return list
  end
  return nil
end
