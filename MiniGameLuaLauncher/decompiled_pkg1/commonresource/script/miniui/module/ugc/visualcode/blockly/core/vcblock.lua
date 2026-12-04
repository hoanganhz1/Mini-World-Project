local VCBlock = ClassEx("VCBlock")

function VCBlock:Init(param)
  if not param.workspace then
    print("VCBlock:Init():invalid workspace!!!")
    return
  end
  self.workspace = param.workspace
  self.id = param.optId
  self.switch = true
  self.messages = nil
end

function VCBlock:InitFromJson(json)
  local info = GetInst("UgcFileSystem"):Json2Table(json)
  if not info or "table" ~= type(info) then
    return false
  end
  self:InitFromTable(info)
  return true
end

function VCBlock:EnableWeakTable(bEnable)
  if bEnable == nil then
    bEnable = true
  end
  if bEnable then
    getmetatable(self).__mode = "kv"
  else
    getmetatable(self).__mode = nil
  end
end

function VCBlock:InitFromTable(blockcfg)
  local luaTable = blockcfg
  local oldId = self.id
  self:CopyMember(luaTable, self)
  self.id = self.id or oldId
  self.preBlock = nil
  self.nextBlock = nil
  self.innerBlock = nil
  self.outerBlock = nil
  self.messages = {}
  if self.type == VCInputType.InputStatement then
    self.check = nil
  end
  if luaTable.messages then
    for i = 1, #luaTable.messages do
      local message = {}
      message.msg = luaTable.messages[i].msg
      if luaTable.messages[i].args then
        message.args = {}
        for j = 1, #luaTable.messages[i].args do
          local arg = luaTable.messages[i].args[j]
          local arg_block = self.workspace:NewBlock(arg.id)
          arg_block:InitFromTable(arg)
          arg_block.parentId = self.id
          self.workspace:AddBlockSimple(arg_block)
          table.insert(message.args, arg_block)
        end
      end
      table.insert(self.messages, message)
    end
  end
  local bIsStatement = false
  if self.preStatement and self.preStatement ~= VSStatementType.Null or self.nextStatement and self.nextStatement ~= VSStatementType.Null then
    bIsStatement = true
  end
  if (self.check or self.output) and bIsStatement then
    print("VCBlock:InitFromTable:Error incompatible!!!")
  end
  if self.check or not self.output then
  end
  if luaTable.nextBlock then
    local block = self.workspace:NewBlock(luaTable.nextBlock.id)
    block:InitFromTable(luaTable.nextBlock)
    self.workspace:AddBlockSimple(block)
    self.nextBlock = block
    block.preBlock = self
  end
  if luaTable.innerBlock then
    local block = self.workspace:NewBlock(luaTable.innerBlock.id)
    block:InitFromTable(luaTable.innerBlock)
    self.workspace:AddBlockSimple(block)
    self.innerBlock = block
    block.outerBlock = self
  end
  return true
end

function VCBlock:CopyMember(srcBlock, desBlock)
  desBlock.id = srcBlock.id or desBlock.id
  desBlock.ID = srcBlock.ID
  desBlock.referId = srcBlock.referId or desBlock.referId
  desBlock.parentId = srcBlock.parentId or desBlock.parentId
  desBlock.type = srcBlock.type or desBlock.type
  desBlock.Type = srcBlock.Type or desBlock.Type
  desBlock.name = srcBlock.name or desBlock.name
  desBlock.category = srcBlock.category or desBlock.category
  desBlock.Icon = srcBlock.Icon or desBlock.Icon
  desBlock.paramid = srcBlock.paramid or desBlock.paramid
  desBlock.valuetype = srcBlock.valuetype or desBlock.valuetype
  desBlock.x = srcBlock.x or desBlock.x
  desBlock.y = srcBlock.y or desBlock.y
  desBlock.w = srcBlock.w or desBlock.w
  desBlock.h = srcBlock.h or desBlock.h
  desBlock.value = srcBlock.value
  desBlock.checktype = srcBlock.checktype
  desBlock.enumid = srcBlock.enumid
  desBlock.check = srcBlock.check
  desBlock.output = srcBlock.output
  desBlock.preStatement = srcBlock.preStatement
  desBlock.nextStatement = srcBlock.nextStatement
  desBlock.actionName = srcBlock.actionName
  desBlock.blockType = srcBlock.blockType or desBlock.blockType
  desBlock.eventName = srcBlock.eventName or desBlock.eventName
  desBlock.eventArgName = srcBlock.eventArgName or desBlock.eventArgName
  desBlock.LeftRightSign = srcBlock.LeftRightSign
  desBlock.leftorright = srcBlock.leftorright
  desBlock.TranParam = srcBlock.TranParam
  desBlock.invalid = srcBlock.invalid
  desBlock.comments = {}
  if srcBlock.comments then
    desBlock.comments = {
      x = srcBlock.comments.x,
      y = srcBlock.comments.y,
      width = srcBlock.comments.width,
      height = srcBlock.comments.height,
      status = srcBlock.comments.status,
      text = srcBlock.comments.text
    }
  end
  desBlock.switch = srcBlock.switch
  if desBlock.switch == nil then
    desBlock.switch = true
  end
  if srcBlock.extraParam then
    desBlock.extraParam = UgcDeepCopy(srcBlock.extraParam)
  end
  desBlock.arrange = {}
  if srcBlock.arrange then
    desBlock.arrange = {
      x = srcBlock.arrange.x,
      y = srcBlock.arrange.y,
      syncFlag = srcBlock.syncFlag
    }
  end
end

function VCBlock:Release()
  if self.nextBlock then
    self.nextBlock:Release()
    self.nextBlock = nil
  end
  if self.innerBlock then
    self.innerBlock:Release()
    self.innerBlock = nil
  end
  if self.messages then
    for i = 1, #self.messages do
      if self.messages[i].args then
        for j = 1, #self.messages[i].args do
          self.messages[i].args[j]:Release()
          self.messages[i].args[j] = nil
        end
        self.messages[i].args = nil
      end
    end
    self.messages = nil
  end
  if self.workspace then
    self.workspace:RemoveBlockSimple(self)
  else
    print("VCBlock:Release:")
  end
end

function VCBlock:OnDelete()
end

function VCBlock:AddMessage(msglist, index)
  for i = 1, #msglist do
    local msgcfg = msglist[i]
    local message = {}
    message.msg = msgcfg.msg
    if msgcfg.args then
      message.args = {}
      for j = 1, #msgcfg.args do
        local arg = msgcfg.args[j]
        local arg_block = self.workspace:NewBlock(arg.id)
        arg.id = arg_block.id
        arg_block.parentId = self.id
        arg_block:InitFromTable(arg)
        self.workspace:AddBlockSimple(arg_block)
        table.insert(message.args, arg_block)
      end
    end
    table.insert(self.messages, index + i - 1, message)
  end
  return true
end

function VCBlock:DeleteMessage(index)
  for i = 1, #self.messages do
    if i == index then
      if self.messages[i].args then
        for j = 1, #self.messages[i].args do
          self.workspace:DeleteBlock(self.messages[i].args[j], "delete")
          self.messages[i].args[j] = nil
        end
      end
      self.messages[i].args = nil
      table.remove(self.messages, i)
      return true
    end
  end
  return false
end

function VCBlock:AddArg(msgIndex, argIndex, argCfg, isNotDealMsg)
  if not self.messages[msgIndex] then
    return nil
  end
  local cfg = UgcDeepCopy(argCfg)
  local arg_block = self.workspace:NewBlock(cfg.id)
  cfg.id = arg_block.id
  arg_block.parentId = self.id
  arg_block:InitFromTable(cfg)
  self.workspace:AddBlockSimple(arg_block)
  self.messages[msgIndex].args = self.messages[msgIndex].args or {}
  table.insert(self.messages[msgIndex].args, argIndex, arg_block)
  if not isNotDealMsg then
    self.messages[msgIndex].msg = GetInst("VCFunctionMgr"):ConstrucFuncMSG(#self.messages[msgIndex].args)
  end
  return arg_block
end

function VCBlock:DeleteArg(msgIndex, argIndex)
  if not self.messages[msgIndex] then
    return false
  end
  if self.messages[msgIndex].args and self.messages[msgIndex].args[argIndex] then
    self.workspace:DeleteBlock(self.messages[msgIndex].args[argIndex], "delete")
    table.remove(self.messages[msgIndex].args, argIndex)
    return true
  end
  self.messages[msgIndex] = GetInst("VCFunctionMgr"):ConstrucFuncMSG(#self.messages[msgIndex].args)
  return false
end

function VCBlock:AddFunctionArg(id, argcfg, index)
end

function VCBlock:DeleteFunctionArg(id, index)
end

function VCBlock:ToTable(eType)
  local blockcfg = {}
  self:CopyMember(self, blockcfg)
  if eType and eType == VCBlockToTableType.Copy then
    blockcfg.id = nil
  end
  if self.messages then
    blockcfg.messages = {}
    for i = 1, #self.messages do
      local message = {}
      message.msg = self.messages[i].msg
      if self.messages[i].args then
        message.args = {}
        for j = 1, #self.messages[i].args do
          table.insert(message.args, self.messages[i].args[j]:ToTable(eType))
        end
      end
      table.insert(blockcfg.messages, message)
    end
  end
  if self.nextBlock then
    blockcfg.nextBlock = self.nextBlock:ToTable(eType)
  end
  if self.innerBlock then
    blockcfg.innerBlock = self.innerBlock:ToTable(eType)
  end
  return blockcfg
end

function VCBlock:ToJson(eType)
  return GetInst("UgcFileSystem"):Table2Json(self:ToTable(eType))
end

function VCBlock:ToCode()
  return GetInst("VCGenerateCode"):BlockToCode(self)
end

function VCBlock:SetWorkspace(workspace)
  local curId = self.workspace and self.workspace:GetId() or 0
  local desId = workspace and workspace:GetId() or 0
  if curId == desId then
    return
  end
  if self.messages then
    for i = 1, #self.messages do
      local args = self.messages[i].args
      if args then
        for j = 1, #args do
          local block = args[j]
          block:SetWorkspace(workspace)
        end
      end
    end
  end
  local nextBlock = self.nextBlock
  local innerBlock = self.innerBlock
  if nextBlock then
    nextBlock:SetWorkspace(workspace)
  end
  if innerBlock then
    innerBlock:SetWorkspace(workspace)
  end
  if self.workspace then
    self.workspace:RemoveBlockSimple(self.id)
  end
  if workspace then
    workspace:AddBlockSimple(self)
  else
    self.workspace = nil
  end
end

function VCBlock:SetWorkspaceSimple(workspace)
  self.workspace = workspace
end

function VCBlock:GetRootBlock()
  if self.workspace:IsTopBlock(self.id) then
    return self
  end
  if self.outerBlock then
    return self.outerBlock:GetRootBlock()
  elseif self.preBlock then
    return self.preBlock:GetRootBlock()
  elseif self.parentId then
    local parent = self.workspace:GetBlockById(self.parentId)
    return parent and parent:GetRootBlock() or nil
  end
  print("VCBlock:GetRootBlock:Error:")
  return nil
end

function VCBlock:GetParent()
  return self.workspace:GetBlockById(self.parentId)
end

function VCBlock:GetRefer()
  return self.workspace:GetBlockById(self.referId)
end

function VCBlock:GetId()
  return self.id
end

function VCBlock:GetType()
  return self.type
end

function VCBlock:GetBlockHeight()
end

function VCBlock:GetBlockWidth()
end

function VCBlock:GetPreviousBlock()
  return self.preBlock
end

function VCBlock:GetNextBlock()
  return self.nextBlock
end

function VCBlock:GetInnerBlock()
  return self.innerBlock
end

function VCBlock:GetOuterBlock()
  return self.outerBlock
end

function VCBlock:GetPreviousStatement()
  return self.preStatement
end

function VCBlock:GetNextStatement()
  return self.nextStatement
end

function VCBlock:GetOutput()
  return self.output
end

function VCBlock:GetCheck()
  return self.check
end

function VCBlock:GetValue()
  return self.value, self.enumid
end

function VCBlock:SetValue(value, enumid, valuetype)
  local data = {}
  data.block = self:ToTable()
  data.workspaceId = self.workspace:GetId()
  data.value = value
  GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.BlockSetValue, data)
  GetInst("BlockRefsMgr"):OnBlockSetValue(data, self.value)
  self.value = value
  self.enumid = enumid
  self.valuetype = valuetype
end

function VCBlock:SetExtraParam(key, value)
  self.extraParam = self.extraParam or {}
  self.extraParam[key] = value
  if key and key == VisualCodeDef.ExtraParamKey.Name then
    GetInst("VCTriggerMgr"):OnModifiedName(self.workspace:GetId(), self.id, value)
  end
end

function VCBlock:GetExtraParam(key)
  if self.extraParam then
    return self.extraParam[key]
  end
  return nil
end

function VCBlock:SetInvalid(bInvalid)
  self.invalid = bInvalid
end

function VCBlock:GetInvalid()
  return self.invalid
end

function VCBlock:SetSwitch(bSwitch)
  local data = {}
  data.block = self:ToTable()
  data.workspaceId = self.workspace:GetId()
  data.switch = bSwitch
  GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.BlockSetSwitch, data)
  self.switch = bSwitch
end

function VCBlock:GetSwitch()
  return self.switch
end

function VCBlock:GetPos()
  return self.x, self.y
end

function VCBlock:SetPos(x, y)
  self.x = x
  self.y = y
end

function VCBlock:GetSize()
  return self.w, self.h
end

function VCBlock:SetSize(w, h)
  self.w = w
  self.h = h
end

function VCBlock:GetColor()
  return self.color
end

function VCBlock:CanPlugToStack(preBlock)
  if not preBlock then
    return false
  end
  if preBlock.id == self.id then
    return false
  end
  if preBlock.check or self.output then
    return false
  end
  if self.preStatement and self.preStatement == VSStatementType.Null then
    return false
  end
  if not preBlock.nextStatement then
    return true
  end
  if preBlock.nextStatement == VSStatementType.Null then
    return false
  end
  if not self.preStatement then
    return true
  end
  if self.preStatement == VSStatementType.Null then
    return false
  end
  if preBlock.nextStatement == self.preStatement then
    return true
  end
  return false
end

function VCBlock:CanPlugToRow(outerBlock)
  if not outerBlock then
    return false
  end
  if outerBlock.id == self.id then
    return false
  end
  if not VCIsInputStatement(outerBlock.type) then
    return false
  end
  local valueTypes = {
    Boolean = 1,
    Number = 2,
    String = 4,
    Vector3 = 8
  }
  local isOk = false
  if outerBlock.check then
    if self.output then
      if outerBlock.check == self.output then
        isOk = true
      end
    else
      return false
    end
  else
    isOk = true
  end
  if isOk then
    if outerBlock.leftorright == 0 and self.LeftRightSign == 0 then
      return true
    end
    if outerBlock.leftorright == 1 then
      return true
    end
    return false
  end
  return false
end

function VCBlock:PlugStack(preBlock)
  if not self:CanPlugToStack(preBlock) then
    return false
  end
  local oldNextBlock = preBlock.nextBlock
  if oldNextBlock and oldNextBlock.preBlock then
    oldNextBlock:UnPlugStack()
  end
  if self.preBlock then
    self:UnPlugStack()
  end
  self.preBlock = preBlock
  preBlock.nextBlock = self
  self.workspace:OnBlockPlugChanged(self)
  if oldNextBlock then
    if oldNextBlock:CanPlugToStack(self) then
      oldNextBlock:PlugStack(self)
    else
      self.workspace:AddTopBlockSimple(oldNextBlock)
    end
  end
  local data = {}
  data.block = self:ToTable()
  data.toBlock = preBlock:ToTable()
  data.workspaceId = self.workspace:GetId()
  GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.AfterPlugStack, data)
  return true
end

function VCBlock:UnPlugStack()
  if not self.preBlock then
    return true
  end
  local data = {}
  data.block = self:ToTable()
  data.toBlock = self.preBlock:ToTable()
  data.workspaceId = self.workspace:GetId()
  GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.BeforeUnPlugStack, data)
  self.preBlock.nextBlock = nil
  self.preBlock = nil
  self.workspace:OnBlockPlugChanged(self)
  return true
end

function VCBlock:UnPlugStackOnlySelf()
  if self.preBlock then
    if self.nextBlock then
      self.preBlock.nextBlock = self.nextBlock
      self.nextBlock.preBlock = self.preBlock
    else
      self.preBlock.nextBlock = nil
    end
  elseif self.nextBlock then
    self.nextBlock.preBlock = nil
    self.workspace:OnBlockPlugChanged(self.nextBlock)
  end
  self.preBlock = nil
  self.nextBlock = nil
  self.workspace:OnBlockPlugChanged(self)
end

function VCBlock:PlugRow(outerBlock)
  if not self:CanPlugToRow(outerBlock) then
    return false
  end
  if self.outerBlock then
    self:UnPlugRow()
  end
  outerBlock.innerBlock = self
  self.outerBlock = outerBlock
  self.workspace:OnBlockPlugChanged(self)
  return true
end

function VCBlock:UnPlugRow()
  if not self.outerBlock then
    return true
  end
  self.outerBlock.innerBlock = nil
  self.outerBlock = nil
  self.workspace:OnBlockPlugChanged(self)
end

function VCBlock:SetCreateComments(b)
end

function VCBlock:GetCreateComments()
  if self.comments.status == VisualCodeDef.CommentsStatus.unfold or self.comments.status == VisualCodeDef.CommentsStatus.packup then
    return true
  end
  return false
end

function VCBlock:SetBlockComments(text)
  if not text then
    return
  end
  self.comments.text = text
end

function VCBlock:GetBlockComments()
  return self.comments.text
end

function VCBlock:SetCommentsPosition(x, y)
  self.comments.x = x
  self.comments.y = y
end

function VCBlock:GetCommentsPosition()
  return {
    x = self.comments.x,
    y = self.comments.y
  }
end

function VCBlock:SetCommentsStatus(status)
  if status == VisualCodeDef.CommentsStatus.packup or status == VisualCodeDef.CommentsStatus.unfold then
    self.comments.status = status
  end
end

function VCBlock:GetCommentsStatus()
  return self.comments.status
end

function VCBlock:SetCommentsSize(width, height)
  self.comments.width = width
  self.comments.height = height
end

function VCBlock:GetCommentsSize()
  return {
    width = self.comments.width,
    height = self.comments.height
  }
end

function VCBlock:GetCommentsData()
  return self.comments
end

function VCBlock:SetCommentsData(newData)
  self.comments = newData
end

function VCBlock:SetArrangeBlockPostion(x, y)
  if x and self.arrange then
    self.arrange.x = x
  end
  if y and self.arrange then
    self.arrange.y = y
  end
  if self.arrange and self.arrange.syncFlag then
    self.x = self.arrange.x
    self.y = self.arrange.y
  end
end

function VCBlock:GetArrangeBlockPostion()
  if not self.arrange then
    return nil, nil
  end
  return self.arrange.x, self.arrange.y
end

function VCBlock:SetSyncPos(flag)
  self.arrange.syncFlag = flag
  if self.arrange and self.arrange.x then
    self.x = self.arrange.x
  end
  if self.arrange and self.arrange.y then
    self.y = self.arrange.y
  end
end

function VCBlock:GetSyncPos()
  return self.arrange.syncFlag
end
