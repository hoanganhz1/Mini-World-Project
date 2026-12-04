local VCBlockMgr = ClassEx("VCBlockMgr")
local instance

function VCBlockMgr:GetInst()
  if instance == nil then
    instance = ClassList.VCBlockMgr.instance()
  end
  return instance
end

function VCBlockMgr:Init(param)
  self.bEncrypt = true
  self.encryptHead = "v1633v"
  self.headLen = string.len(self.encryptHead)
end

function VCBlockMgr:GetBlockType(blockcfg)
  if not blockcfg or VCIsInputStatement(blockcfg.type) then
    return nil
  end
  if blockcfg.outerBlock then
    if blockcfg.output == VCValueType.Boolean then
      return VSBlockType.Boolean
    else
      return VSBlockType.Variable
    end
  elseif blockcfg.innerBlock then
    return nil
  elseif blockcfg.output then
    if blockcfg.output == VCValueType.Boolean then
      return VSBlockType.Boolean
    else
      return VSBlockType.Variable
    end
  else
    if self:IsEventType(blockcfg) then
      return VSBlockType.Event
    elseif self:IsConditionType(blockcfg) then
      return VSBlockType.Condition
    elseif self:IsConditionElse(blockcfg) then
      return VSBlockType.ConditionElse
    elseif self:IsFunctionDefType(blockcfg) then
      return VSBlockType.Function
    elseif self:IsNextStatementNull(blockcfg) then
      return VSBlockType.Return
    end
    return VSBlockType.Action
  end
  print("GetBlockType:Unknow blockType!")
  return nil
end

function VCBlockMgr:IsNextStatementNull(blockcfg)
  if blockcfg and blockcfg.nextStatement and blockcfg.nextStatement == VSStatementType.Null then
    return true
  end
end

function VCBlockMgr:IsEventType(blockcfg)
  if blockcfg and blockcfg.name == VCBlockName.Event then
    return true
  end
  return false
end

function VCBlockMgr:IsActionType(blockcfg)
  if blockcfg and blockcfg.name == VCBlockName.Action then
    return true
  end
  return false
end

function VCBlockMgr:IsListenMsgType(blockcfg)
  if blockcfg and blockcfg.name == VCBlockName.ListenMsg then
    return true
  end
  return false
end

function VCBlockMgr:IsFunctionDefType(blockcfg)
  if blockcfg and blockcfg.name == VCBlockName.Function then
    return true
  end
  return false
end

function VCBlockMgr:IsFuncCallType(blockcfg)
  if not blockcfg then
    return false
  end
  if self:IsFuncCallStatement(blockcfg) or self:IsFuncReturnType(blockcfg) then
    return true
  end
  return false
end

function VCBlockMgr:IsFuncCallStatement(blockcfg)
  if blockcfg and blockcfg.name == VCBlockName.FunctionCall and blockcfg.referId then
    return true
  end
  return false
end

function VCBlockMgr:IsFuncReturnType(blockcfg)
  if blockcfg and blockcfg.name == VCBlockName.FunctionReturn and blockcfg.referId then
    return true
  end
  return false
end

function VCBlockMgr:IsFunctionArgType(blockcfg)
  if blockcfg and blockcfg.name == VCBlockName.FunctionArg then
    return true
  end
  return false
end

function VCBlockMgr:IsCustomMsgArgType(blockcfg)
  if blockcfg and blockcfg.name == VCBlockName.CustomMsgArg then
    return true
  end
  return false
end

function VCBlockMgr:IsConditionType(blockcfg)
  if not blockcfg then
    return false
  end
  for i = 1, #VCBlockTypeConditionDef do
    if blockcfg.type == VCBlockTypeConditionDef[i] then
      return true
    end
  end
  return false
end

function VCBlockMgr:IsConditionElse(blockcfg)
  if not blockcfg then
    return false
  end
  for i = 1, #VCBlockTypeConditionElseDef do
    if blockcfg.type == VCBlockTypeConditionElseDef[i] then
      return true
    end
  end
  return false
end

function VCBlockMgr:IsRightValueCall(blockcfg)
  if blockcfg.output and blockcfg.actionName and blockcfg.actionName ~= "" then
    return true
  end
  return false
end

function VCBlockMgr:IsReturnStatement(blockcfg)
  if blockcfg.name and VCBlockName.Return then
    return true
  end
  return false
end

function VCBlockMgr:CanBeTriggerEvent(blockcfg)
  return self:IsEventType(blockcfg)
end

function VCBlockMgr:CanBeTriggerCondition(blockcfg)
  if not blockcfg or not blockcfg.output then
    return false
  end
  if blockcfg.output == VCValueType.Boolean then
    return true
  end
  return false
end

function VCBlockMgr:CanBeTriggerAction(blockcfg)
  if not blockcfg then
    return false
  end
  if blockcfg.name == VCBlockName.Action then
    return true
  end
  return false
end

function VCBlockMgr:CanBeTopStatement(blockcfg)
  if blockcfg.output then
    return false
  end
  if VCIsTriggerBlock(blockcfg) or self:IsEventType(blockcfg) or self:IsListenMsgType(blockcfg) or self:IsFunctionDefType(blockcfg) then
    return true
  end
  return false
end

function VCBlockMgr:GetTriggerBlockActivateChildCount(blockcfg, branch)
  if blockcfg and blockcfg.children and blockcfg.children[branch] then
    local count = 0
    for i = 1, #blockcfg.children[branch] do
      if blockcfg.children[branch][i].activate then
        count = count + 1
      end
    end
    return count
  end
  return 0
end

function VCBlockMgr:GetCustomFuncBlockName(blockcfg)
  if not (blockcfg and blockcfg.messages and blockcfg.messages[1] and blockcfg.messages[1].args) or not blockcfg.messages[1].args[1] then
    return nil
  end
  return blockcfg.messages[1].args[1].value
end

function VCBlockMgr:CustomFuncArgTemplate(UIArg)
  local arg = {}
  arg.type = UIArg.type
  arg.checktype = UIArg.checktype
  arg.name = VCBlockName.FunctionArg
  arg.value = UIArg.value
  if UIArg.type == VCFieldType.Label then
  elseif UIArg.checktype == VCValueType.Number then
    arg.output = 6
    arg.paramid = 1005
    arg.valuetype = 1
    arg.leftorright = 1
  elseif UIArg.checktype == VCValueType.String then
    arg.output = 11
    arg.paramid = 1010
    arg.valuetype = 1
    arg.leftorright = 1
  end
  return arg
end

function VCBlockMgr:GetVariableBlockVarId(blockcfg)
  if not (blockcfg and blockcfg.value) or not VCIsCustomVariable(blockcfg) then
    return nil
  end
  return tostring(blockcfg.value)
end

function VCBlockMgr:SaveFile(filename, contant)
  if not contant or contant == "" then
    return false
  end
  if self.bEncrypt then
    contant = self:Encrypt(contant)
    if not contant then
      return false
    end
    contant = self.encryptHead .. contant
  end
  GetInst("UgcFileSystem"):SaveFile(filename, contant)
  return true
end

function VCBlockMgr:ReadFile(filename)
  local contant = GetInst("UgcFileSystem"):ReadFile(filename)
  if not contant or contant == "" then
    return nil
  end
  if self:IsEncrypted(contant) then
    contant = string.sub(contant, self.headLen + 1, -1)
    contant = self:Decrypt(contant)
    if not contant then
      return nil
    end
  end
  return contant
end

function VCBlockMgr:Encrypt(contant)
  local ok, encryptStr = pcall(xxtea.encrypt, contant, string.len(contant), "b64")
  if ok then
    return encryptStr
  end
  return nil
end

function VCBlockMgr:Decrypt(contant)
  local ok, str = pcall(xxtea.decrypt, contant, string.len(contant), "b64")
  if ok then
    return str
  end
  return nil
end

function VCBlockMgr:IsEncrypted(contant)
  if string.len(contant) < self.headLen then
    return false
  end
  local head = string.sub(contant, 1, self.headLen)
  if head and head == self.encryptHead then
    return true
  end
  return false
end
