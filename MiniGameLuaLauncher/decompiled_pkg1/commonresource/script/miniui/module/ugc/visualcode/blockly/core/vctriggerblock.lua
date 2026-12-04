local VCTriggerBlock = ClassEx("VCTriggerBlock")

function VCTriggerBlock:Init(param)
  if not param.workspace then
    print("VCTriggerBlock:Init():invalid workspace!!!")
    return
  end
  self.type = VCSpecialType.TriggerBlock
  self.workspace = param.workspace
  self.id = param.optId
  self.switch = true
  self.children = {
    event = {},
    condition = {},
    action = {}
  }
end

function VCTriggerBlock:InitFromJson(json)
  local info = GetInst("UgcFileSystem"):Json2Table(json)
  if not info or "table" ~= type(info) then
    return false
  end
  self:InitFromTable(info)
  return true
end

function VCTriggerBlock:InitFromTable(blockcfg)
  local luaTable = blockcfg
  local oldId = self.id
  self:CopyMember(luaTable, self)
  self.id = self.id or oldId
  self.blockType = VSBlockType.TriggerBlock
  self.children = {
    event = {},
    condition = {},
    action = {}
  }
  for branch, list in pairs(luaTable.children) do
    if branch and list then
      for i = 1, #list do
        local cfg = list[i]
        local childblock = self.workspace:NewBlock(cfg.block.id)
        childblock:InitFromTable(cfg.block)
        childblock.parentId = self.id
        self.workspace:AddBlockSimple(childblock)
        table.insert(self.children[branch], {
          activate = cfg.activate,
          block = childblock
        })
      end
    end
  end
end

function VCTriggerBlock:CopyMember(srcBlock, desBlock)
  desBlock.type = srcBlock.type or desBlock.type
  desBlock.name = srcBlock.name or desBlock.name
  desBlock.id = srcBlock.id or desBlock.id
  desBlock.parentId = srcBlock.parentId or desBlock.parentId
  desBlock.category = srcBlock.category or desBlock.category
  desBlock.blockType = srcBlock.blockType or desBlock.blockType
  desBlock.x = srcBlock.x or desBlock.x
  desBlock.y = srcBlock.y or desBlock.y
  desBlock.w = srcBlock.w or desBlock.w
  desBlock.h = srcBlock.h or desBlock.h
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
      syncFlag = srcBlock.arrange.syncFlag
    }
  end
end

function VCTriggerBlock:Release()
  for branch, list in pairs(self.children) do
    if branch and list then
      for i = 1, #list do
        list[i].block:Release()
      end
      self.children[branch].list = nil
      self.children[branch] = {}
    end
  end
  if self.workspace then
    self.workspace:RemoveBlockSimple(self)
  else
    print("VCTriggerBlock:Release:")
  end
end

function VCTriggerBlock:OnDelete()
end

function VCTriggerBlock:PlugChild(branch, block, index)
  if not self:CanPlug(branch, block) then
    return false
  end
  local max = self:GetBranchChildCount(branch) + 1
  index = index < 1 and 1 or index
  index = index > max and max or index
  local child = {}
  child.activate = true
  child.block = block
  table.insert(self.children[branch], index, child)
  block.parentId = self.id
  block.preBlock = nil
  block.nextBlock = nil
  block.outerBlock = nil
  block.workspace:OnBlockPlugChanged(block)
  local data = {}
  data.block = block:ToTable()
  data.toBlock = self:ToTable()
  data.workspaceId = self.workspace:GetId()
  data.isPlug = true
  GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.PlugToTrigger, data)
  return true
end

function VCTriggerBlock:UnPlugChild(branch, block)
  block.parentId = nil
  for i = 1, #self.children[branch] do
    if block.id == self.children[branch][i].block.id then
      table.remove(self.children[branch], i)
      self.workspace:OnBlockPlugChanged(block)
      local data = {}
      data.block = block:ToTable()
      data.toBlock = self:ToTable()
      data.workspaceId = self.workspace:GetId()
      data.isPlug = false
      GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.PlugToTrigger, data)
      return true
    end
  end
  return false
end

function VCTriggerBlock:CanPlug(branch, block)
  do return true end
  if block.nextBlock then
    return false
  end
  if branch == "event" and GetInst("VCBlockMgr"):CanBeTriggerEvent(block) then
    return true
  elseif branch == "condition" and GetInst("VCBlockMgr"):CanBeTriggerCondition(block) then
    return true
  elseif branch == "action" and GetInst("VCBlockMgr"):CanBeTriggerAction(block) then
    return true
  end
  return false
end

function VCTriggerBlock:GetChild(branch, blockid)
  for i = 1, #self.children[branch] do
    if blockid == self.children[branch][i] then
      return self.children[branch]
    end
  end
  return nil
end

function VCTriggerBlock:GetBranchChildCount(branch)
  return #self.children[branch]
end

function VCTriggerBlock:SetSwitch(bSwitch)
  self.switch = bSwitch
end

function VCTriggerBlock:GetSwitch()
  return self.switch
end

function VCTriggerBlock:SetChildBlockActivate(branch, index, bActivate)
  local child = self.children[branch][index]
  if not child then
    print("SetChildBlockActivate:Error index")
    return false
  end
  child.activate = bActivate
  return true
end

function VCTriggerBlock:GetChildBlockActivate(branch, index)
  local child = self.children[branch][index]
  if not child then
    print("GetChildBlockActivate:Error index")
    return false
  end
  return child.activate
end

function VCTriggerBlock:ToTable(eType)
  local blockcfg = {}
  self:CopyMember(self, blockcfg)
  if eType and eType == VCBlockToTableType.Copy then
    blockcfg.id = nil
  end
  blockcfg.children = {}
  for branch, list in pairs(self.children) do
    if branch and list then
      blockcfg.children[branch] = {}
      for i = 1, #list do
        table.insert(blockcfg.children[branch], {
          activate = list[i].activate,
          block = list[i].block:ToTable(eType)
        })
      end
    end
  end
  return blockcfg
end

function VCTriggerBlock:ToJson()
  return GetInst("UgcFileSystem"):Table2Json(self:ToTable())
end

function VCTriggerBlock:ToCode()
  return GetInst("VCGenerateCode"):TriggerCfgToCode(self)
end

function VCTriggerBlock:SetWorkspace(workspace)
end

function VCTriggerBlock:SetWorkspaceSimple(workspace)
  self.workspace = workspace
end

function VCTriggerBlock:GetRootBlock()
  return nil
end

function VCTriggerBlock:GetId()
  return self.id
end

function VCTriggerBlock:GetType()
  return self.type
end

function VCTriggerBlock:GetPos()
  return self.x, self.y
end

function VCTriggerBlock:SetPos(x, y)
  self.x = x
  self.y = y
end

function VCTriggerBlock:GetColor()
  return self.color
end

function VCTriggerBlock:SetExtraParam(key, value)
  self.extraParam = self.extraParam or {}
  self.extraParam[key] = value
  if key and key == VisualCodeDef.ExtraParamKey.Name then
    GetInst("VCTriggerMgr"):OnModifiedName(self.workspace:GetId(), self.id, value)
  end
end

function VCTriggerBlock:GetExtraParam(key)
  if self.extraParam then
    return self.extraParam[key]
  end
  return nil
end

function VCTriggerBlock:SetCreateComments(b)
end

function VCTriggerBlock:GetCreateComments()
  if self.comments.status == VisualCodeDef.CommentsStatus.unfold or self.comments.status == VisualCodeDef.CommentsStatus.packup then
    return true
  end
  return false
end

function VCTriggerBlock:SetBlockComments(text)
  if not text then
    return
  end
  self.comments.text = text
end

function VCTriggerBlock:GetBlockComments()
  return self.comments.text
end

function VCTriggerBlock:SetCommentsPosition(x, y)
  self.comments.x = x
  self.comments.y = y
end

function VCTriggerBlock:GetCommentsPosition()
  return {
    x = self.comments.x,
    y = self.comments.y
  }
end

function VCTriggerBlock:SetCommentsStatus(status)
  if status == VisualCodeDef.CommentsStatus.packup or status == VisualCodeDef.CommentsStatus.unfold then
    self.comments.status = status
  end
end

function VCTriggerBlock:GetCommentsStatus()
  return self.comments.status
end

function VCTriggerBlock:SetCommentsSize(width, height)
  self.comments.width = width
  self.comments.height = height
end

function VCTriggerBlock:GetCommentsSize()
  return {
    width = self.comments.width,
    height = self.comments.height
  }
end

function VCTriggerBlock:GetCommentsData()
  return self.comments
end

function VCTriggerBlock:SetCommentsData(newData)
  self.comments = newData
end

function VCTriggerBlock:SetArrangeBlockPostion(x, y)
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

function VCTriggerBlock:GetArrangeBlockPostion()
  if not self.arrange then
    return nil, nil
  end
  return self.arrange.x, self.arrange.y
end

function VCTriggerBlock:SetSyncPos(flag)
  self.arrange.syncFlag = flag
  if self.arrange and self.arrange.x then
    self.x = self.arrange.x
  end
  if self.arrange and self.arrange.y then
    self.y = self.arrange.y
  end
end

function VCTriggerBlock:GetSyncPos()
  return self.arrange.syncFlag
end
