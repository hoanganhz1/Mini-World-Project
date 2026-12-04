local VCWorkSpace = ClassEx("VCWorkSpace")

function VCWorkSpace:Init(param)
  self.uin = 0
  self.owid = 0
  self.actorid = 0
  self.topBlockDB = nil
  self.blockDB = nil
  self.sstype = nil
  self.x = 0
  self.y = 0
  self.scale = 1
  self.eventBlockIndex = 0
  self.triggerBlockIndex = 0
  self.activate = true
  self.arrange = {
    eventTopBlocks = {},
    normalTopBlocks = {},
    alreadyArrange = false
  }
end

function VCWorkSpace:LoadBlocksFromJson(strJson)
end

function VCWorkSpace:GetId()
  return self.id
end

function VCWorkSpace:SetId(id)
  self.id = id
end

function VCWorkSpace:GetName()
  return self.name
end

function VCWorkSpace:SetName(name)
  self.name = name
end

function VCWorkSpace:SetActivate(bActivate)
  self.activate = bActivate
end

function VCWorkSpace:GetActivate()
  return self.activate
end

function VCWorkSpace:GetEventBlockIndex()
  self.eventBlockIndex = self.eventBlockIndex + 1
  return self.eventBlockIndex
end

function VCWorkSpace:GetTriggerBlockIndex()
  self.triggerBlockIndex = self.triggerBlockIndex + 1
  return self.triggerBlockIndex
end

function VCWorkSpace:GetSSType()
  return self.sstype
end

function VCWorkSpace:SetSSType(sstype)
  self.sstype = sstype
end

function VCWorkSpace:GetType()
  return self.type
end

function VCWorkSpace:SetPosition(x, y)
  self.x = x
  self.y = y
end

function VCWorkSpace:GetPosition()
  return self.x, self.y
end

function VCWorkSpace:SetScale(scale)
  self.scale = scale
end

function VCWorkSpace:GetScale()
  return self.scale
end

function VCWorkSpace:OrderBlock()
end

function VCWorkSpace:AddTopBlock(block)
  if block then
    local id = block:GetId()
    self.topBlockDB = self.topBlockDB and self.topBlockDB or {}
    self.blockDB = self.blockDB and self.blockDB or {}
    self.topBlockDB[id] = block
    self.blockDB[id] = block
    block:SetWorkspace(self)
  end
end

function VCWorkSpace:AddTopBlockSimple(block)
  local id = block:GetId()
  self.topBlockDB = self.topBlockDB and self.topBlockDB or {}
  self.blockDB = self.blockDB and self.blockDB or {}
  self.topBlockDB[id] = block
  self.blockDB[id] = block
  block:SetWorkspaceSimple(self)
end

function VCWorkSpace:AddBlock(block)
  if block then
    local id = block:GetId()
    self.blockDB = self.blockDB and self.blockDB or {}
    self.blockDB[id] = block
    block:SetWorkspace(self)
  end
end

function VCWorkSpace:AddBlockSimple(block)
  if block then
    local id = block:GetId()
    self.blockDB = self.blockDB and self.blockDB or {}
    self.blockDB[id] = block
    block:SetWorkspaceSimple(self)
  end
end

function VCWorkSpace:RemoveBlock(block)
  if block then
    local id = block:GetId()
    self.topBlockDB[id] = nil
    self.blockDB[id] = nil
    block:SetWorkspace(nil)
    self:DelEventTopBlock(id)
    self:DelNormalTopBlock(id)
  end
end

function VCWorkSpace:RemoveBlockSimple(block)
  if block then
    local id = block:GetId()
    self.blockDB[id] = nil
    self.topBlockDB[id] = nil
    block:SetWorkspaceSimple(nil)
    self:DelEventTopBlock(id)
    self:DelNormalTopBlock(id)
  end
end

function VCWorkSpace:GetBlockById(id)
  return self.blockDB and self.blockDB[id] or nil
end

function VCWorkSpace:IsTopBlock(id)
  if self.topBlockDB and self.topBlockDB[id] then
    return true
  end
  return false
end

function VCWorkSpace:OnBlockPlugChanged(block)
  if not block then
    return
  end
  local id = block:GetId()
  if block.preBlock then
    if self.topBlockDB[id] then
      self.topBlockDB[id] = nil
      self:DelEventTopBlock(id)
      self:DelNormalTopBlock(id)
    end
  elseif block.outerBlock then
    if self.topBlockDB[id] then
      self.topBlockDB[id] = nil
      self:DelEventTopBlock(id)
      self:DelNormalTopBlock(id)
    end
  elseif block.parentId then
    if self.topBlockDB[id] then
      self.topBlockDB[id] = nil
      self:DelEventTopBlock(id)
      self:DelNormalTopBlock(id)
    end
  elseif not self.topBlockDB[id] then
    self.topBlockDB[id] = block
    self:CheckAddNormalTopBlock(block)
  end
end

function VCWorkSpace:GetTopBlockDB()
  return self.topBlockDB
end

function VCWorkSpace:GetBlockDB()
  return self.blockDB
end

function VCWorkSpace:GetInvalidReferList()
  local invalidBlockIdList = {}
  for id, block in pairs(self.blockDB) do
    if id and block and block.referId then
      local referBlock = self.blockDB[block.referId]
      if referBlock then
        if not self.topBlockDB[id] then
          local rootBlock = block:GetRootBlock()
          if rootBlock and referBlock.parentId ~= rootBlock.id then
            table.insert(invalidBlockIdList, id)
          end
        end
      else
        table.insert(invalidBlockIdList, id)
      end
    end
  end
  return invalidBlockIdList
end

function VCWorkSpace:GenUUID()
  return VCGenUUIDString()
end

function VCWorkSpace:LoadFromJson(strJson)
  local workspaseInfo = GetInst("UgcFileSystem"):Json2Table(strJson)
  self:LoadFromTable(workspaseInfo)
end

function VCWorkSpace:LoadFromTable(workspaceInfo)
  if not workspaceInfo or "table" ~= type(workspaceInfo) then
    return false
  end
  self:CopyMember(workspaceInfo, self)
  self:ReleaseBlockDB()
  self:LoadTopBlockDB(workspaceInfo.topBlockDB)
  self:UpdateDirtyBlock()
end

function VCWorkSpace:LoadTopBlockDB(topBlockList)
  if not topBlockList then
    return false
  end
  GetInst("VCBlockCfgMgr"):LoadTemplateDB()
  self:ReleaseBlockDB()
  for i = 1, #topBlockList do
    topBlockList[i] = GetInst("VCBlockCfgMgr"):SpreadTemplate(topBlockList[i])
    local block
    if VCIsTriggerBlock(topBlockList[i]) then
      block = self:NewTriggerBlock(topBlockList[i].id)
    else
      block = self:NewBlock(topBlockList[i].id)
    end
    local id = block:GetId()
    block:InitFromTable(topBlockList[i])
    if self.topBlockDB[id] then
      print("VCWorkSpace:LoadBlockDB:Error block id")
    else
      self.blockDB[id] = block
      self.topBlockDB[id] = block
      block:SetWorkspaceSimple(self)
    end
  end
end

function VCWorkSpace:LoadBlockDB(blockDB)
end

function VCWorkSpace:ReleaseBlockDB()
  if self.topBlockDB then
    for id, block in pairs(self.topBlockDB) do
      self:DeleteBlock(block)
    end
  end
  if self.blockDB then
    for id, block in pairs(self.blockDB) do
      self:DeleteBlock(block)
    end
  end
  self.blockDB = {}
  self.topBlockDB = {}
end

function VCWorkSpace:NewBlock(optId)
  if optId and self.blockDB and self.blockDB[optId] then
    print("VCWorkSpace:NewBlock:Warning: Id Existed, optId = ", optId)
  end
  local param = {}
  param.workspace = self
  param.optId = optId and optId or self:GenUUID()
  local block = ClassList.VCBlock.new(param)
  return block
end

function VCWorkSpace:NewTriggerBlock(optId)
  local param = {}
  param.workspace = self
  param.optId = optId and optId or self:GenUUID()
  local block = ClassList.VCTriggerBlock.new(param)
  return block
end

function VCWorkSpace:CopyMember(src, des)
  des.uin = src.uin
  des.owid = src.owid
  des.actorid = src.actorid
  des.name = src.name
  des.id = src.id
  des.type = src.type
  des.x = src.x
  des.y = src.y
  des.scale = src.scale
  des.createTime = src.createTime
  des.modifyTime = src.modifyTime
  des.eventBlockIndex = src.eventBlockIndex or 0
  des.triggerBlockIndex = src.triggerBlockIndex or 0
  des.activate = src.activate
  des.blockRootPosX = src.blockRootPosX
  des.blockRootPosY = src.blockRootPosY
  des.commentsArray = {}
  for index, value in ipairs(src.commentsArray or {}) do
    local element = {
      id = value.id,
      status = value.status,
      typ = value.typ,
      createComments = value.createComments,
      text = value.text,
      x = value.x,
      y = value.y,
      width = value.width,
      height = value.height
    }
    des.commentsArray[index] = element
  end
  if des.activate == nil then
    des.activate = true
  end
  des.arrange = {
    eventTopBlocks = {},
    normalTopBlocks = {},
    alreadyArrange = false,
    x = nil,
    y = nil,
    scale = 1
  }
  if src.arrange then
    for _, block in ipairs(src.arrange.eventTopBlocks) do
      table.insert(des.arrange.eventTopBlocks, block)
    end
    for _, block in ipairs(src.arrange.normalTopBlocks) do
      table.insert(des.arrange.normalTopBlocks, block)
    end
    des.arrange.alreadyArrange = src.arrange.alreadyArrange
    des.arrange.x = src.arrange.x
    des.arrange.y = src.arrange.y
    des.arrange.scale = src.arrange.scale
    des.arrange.blockRootPosX = src.arrange.blockRootPosX
    des.arrange.blockRootPosY = src.arrange.blockRootPosY
  end
end

function VCWorkSpace:ToTable()
  local cfg = {}
  self:CopyMember(self, cfg)
  if self.topBlockDB then
    cfg.topBlockDB = {}
    for id, block in pairs(self.topBlockDB) do
      if id and block then
        table.insert(cfg.topBlockDB, block:ToTable())
      end
    end
  end
  return cfg
end

function VCWorkSpace:ToJson()
  return GetInst("UgcFileSystem"):Table2Json(self:ToTable())
end

function VCWorkSpace:ToCode()
  GetInst("VCGenerateCode"):SetDebug(false)
  local code = GetInst("VCGenerateCode"):WorkspaceToCode(self)
  local TranslateStringMap = GetInst("VCGenerateCode"):GetTranslateStringMap()
  return code, TranslateStringMap
end

function VCWorkSpace:ToDebugCode()
  GetInst("VCGenerateCode"):SetDebug(true)
  local code = GetInst("VCGenerateCode"):WorkspaceToCode(self)
  local TranslateStringMap = GetInst("VCGenerateCode"):GetTranslateStringMap()
  return code, TranslateStringMap
end

function VCWorkSpace:CreateTopBlock(cfg, optId, triggerName)
  local block = self:NewBlock(optId)
  local id = block:GetId()
  if not block then
    return nil
  end
  if self.blockDB[id] then
    print("CreateTopBlock:Error: block id repeat: id = ", id)
    print(debug.traceback())
  end
  cfg.id = nil
  block:InitFromTable(cfg)
  block:SetExtraParam(VisualCodeDef.ExtraParamKey.Name, triggerName)
  self:AddTopBlockSimple(block)
  self:TriggerCreatedMsg(block)
  return block
end

function VCWorkSpace:CreateTriggerBlock(cfg, optId, triggerName)
  local triggerBlock = self:NewTriggerBlock(optId)
  if not triggerBlock then
    return nil
  end
  cfg.id = nil
  triggerBlock:InitFromTable(cfg, false)
  triggerBlock:SetExtraParam(VisualCodeDef.ExtraParamKey.Name, triggerName)
  self:AddTopBlockSimple(triggerBlock)
  self:TriggerCreatedMsg(triggerBlock)
  return triggerBlock
end

function VCWorkSpace:TriggerCreatedMsg(block)
  local function SendMsg(sblock)
    if sblock.messages then
      for i = 1, #sblock.messages do
        if sblock.messages[i].args then
          for j = 1, #sblock.messages[i].args do
            if sblock.messages[i].args[j].innerBlock then
              SendMsg(sblock.messages[i].args[j].innerBlock)
            end
            if sblock.messages[i].args[j].nextBlock then
              SendMsg(sblock.messages[i].args[j].nextBlock)
            end
          end
        end
      end
    end
    if sblock.nextBlock then
      SendMsg(sblock.nextBlock)
    end
    if sblock.children then
      if sblock.children.event then
        for _, value in ipairs(sblock.children.event) do
          if value.block then
            SendMsg(value.block)
          end
        end
      end
      if sblock.children.condition then
        for _, value in ipairs(sblock.children.condition) do
          if value.block then
            SendMsg(value.block)
          end
        end
      end
      if sblock.children.action then
        for _, value in ipairs(sblock.children.action) do
          if value.block then
            SendMsg(value.block)
          end
        end
      end
    end
    GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.AfterTopBlockCreated, {
      block = sblock:ToTable(),
      workspaceId = self.id
    })
  end
  
  SendMsg(block)
end

function VCWorkSpace:DeleteBlockById(id)
  local block = self.blockDB[id]
  if not block then
    return false
  end
  return self:DeleteBlock(block, "delete")
end

function VCWorkSpace:DeleteBlock(block, flag)
  if not block then
    return false
  end
  if VCIsTriggerBlock(block) then
    self:DeleteBlockTrigger(block, flag)
  else
    self:DeleteBlockNormal(block, flag)
  end
  return true
end

function VCWorkSpace:DeleteBlockNormal(block, flag)
  if block.nextBlock then
    self:DeleteBlock(block.nextBlock, flag)
    block.nextBlock = nil
  end
  if block.innerBlock then
    self:DeleteBlock(block.innerBlock, flag)
    block.innerBlock = nil
  end
  if block.messages then
    for i = 1, #block.messages do
      if block.messages[i].args then
        for j = 1, #block.messages[i].args do
          self:DeleteBlock(block.messages[i].args[j], flag)
          block.messages[i].args[j] = nil
        end
        block.messages[i].args = nil
      end
    end
    block.messages = nil
  end
  if flag and flag == "delete" then
    GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.BeforeBlockDeleted, {
      block = block:ToTable(),
      workspaceId = self.id
    })
  end
  block:OnDelete()
  self:RemoveBlockSimple(block)
end

function VCWorkSpace:DeleteBlockTrigger(block, flag)
  if not block then
    return
  end
  for branch, list in pairs(block.children) do
    if branch and list then
      for i = 1, #list do
        self:DeleteBlock(list[i].block, flag)
      end
      block.children[branch].list = nil
      block.children[branch] = {}
    end
  end
  if flag and flag == "delete" then
    GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.BeforeBlockDeleted, {
      block = block:ToTable(),
      workspaceId = self.id
    })
  end
  block:OnDelete()
  self:RemoveBlockSimple(block)
end

function VCWorkSpace:SetBlockValue(id, value, enumid, valuetype)
  if self.blockDB[id] then
    self.blockDB[id]:SetValue(value, enumid, valuetype)
  end
end

function VCWorkSpace:SetBlockExtraParam(id, key, value)
  if self.blockDB[id] then
    self.blockDB[id]:SetExtraParam(key, value)
  end
end

function VCWorkSpace:GetBlockExtraParam(id, key)
  if self.blockDB[id] then
    return self.blockDB[id]:GetExtraParam(key)
  end
  return nil
end

function VCWorkSpace:SetBlockPos(id, x, y)
  if self.blockDB[id] then
    self.blockDB[id]:SetPos(x, y)
  end
end

function VCWorkSpace:SetBlockSwitch(id, bSwitch)
  if self.blockDB[id] then
    self.blockDB[id]:SetSwitch(bSwitch)
  end
end

function VCWorkSpace:GetBlockSwitch(id)
  if self.blockDB[id] then
    return self.blockDB[id]:GetSwitch()
  end
end

function VCWorkSpace:SetInvalid(id, bInvalid)
  if self.blockDB[id] then
    self.blockDB[id]:SetInvalid(bInvalid)
  end
end

function VCWorkSpace:GetInvalid(id)
  if self.blockDB[id] then
    return self.blockDB[id]:GetInvalid()
  end
end

function VCWorkSpace:CanBlockPlugToStack(nextId, previousId)
  if nextId == previousId then
    return false
  end
  local nextBlock = self.blockDB[nextId]
  local preBlock = self.blockDB[previousId]
  if not nextBlock or not preBlock then
    return false
  end
  return nextBlock:CanPlugToStack(preBlock)
end

function VCWorkSpace:CanBlockPlugToRow(innerId, outerId)
  if innerId == outerId then
    return false
  end
  local innerBlock = self.blockDB[innerId]
  local outerBlock = self.blockDB[outerId]
  if not innerBlock or not outerBlock then
    return false
  end
  return innerBlock:CanPlugToRow(outerBlock)
end

function VCWorkSpace:BlockPlugStack(nextId, previousId)
  local nextBlock = self.blockDB[nextId]
  local preBlock = self.blockDB[previousId]
  if not nextBlock or not preBlock then
    return false
  end
  return nextBlock:PlugStack(preBlock)
end

function VCWorkSpace:BlockUnPlugStack(id)
  local block = self.blockDB[id]
  if not block then
    return false
  end
  return block:UnPlugStack()
end

function VCWorkSpace:BlockPlugRow(innerId, outerId)
  local innerBlock = self.blockDB[innerId]
  local outerBlock = self.blockDB[outerId]
  if not innerBlock or not outerBlock then
    return false
  end
  return innerBlock:PlugRow(outerBlock)
end

function VCWorkSpace:BlockUnPlugRow(id)
  local block = self.blockDB[id]
  if not block then
    return false
  end
  return block:UnPlugRow()
end

function VCWorkSpace:PlugToTrigger(triggerId, childId, branch, index)
  local triggerBlock = self.blockDB[triggerId]
  local childBlock = self.blockDB[childId]
  if not triggerBlock or not childBlock then
    return false
  end
  return triggerBlock:PlugChild(branch, childBlock, index)
end

function VCWorkSpace:CanPlugToTrigger(triggerId, childId, branch)
  local triggerBlock = self.blockDB[triggerId]
  local childBlock = self.blockDB[childId]
  if not triggerBlock or not childBlock then
    return false
  end
  return triggerBlock:CanPlug(branch, childBlock)
end

function VCWorkSpace:UnPlugFromTrigger(childId, branch)
  local childBlock = self.blockDB[childId]
  if not childBlock then
    return false
  end
  local triggerId = childBlock.parentId
  local triggerBlock = self.blockDB[triggerId]
  if not triggerBlock then
    return false
  end
  return triggerBlock:UnPlugChild(branch, childBlock)
end

function VCWorkSpace:ModifyCustomMsgDef(msgId, blockId, baseCfgID, isInit)
  local msginfo = GetInst("VCCustomMsgMgr"):GetMsgById(msgId)
  local block = self:GetBlockById(blockId)
  local baseCfg = GetInst("VCBlockCfgMgr"):GetBlocDataByID(baseCfgID)
  if not baseCfg then
    local def = GetInst("CsvConfig"):GetOneLineById("CodeBlockConfig", baseCfgID)
    if def then
      baseCfg = GetInst("VCBlockCfgMgr"):CsvToBlocklyDef(def)
    end
  end
  local oldMsgList = {}
  if not (baseCfg and block and block.messages and block.messages[1]) or not block.messages[1].args then
    return
  end
  local msgIndex = -1
  for i = #block.messages[1].args, 1, -1 do
    if block.messages[1].args[i].check == VisualCodeDef.blockUIDef.BROADCAST_TYPE then
      msgIndex = i
    end
    if block.messages[1].args[i].name == VCBlockName.CustomMsgArg and block.messages[1].args[i].referId then
      oldMsgList[block.messages[1].args[i].referId] = block.messages[1].args[i]
      table.remove(block.messages[1].args, i)
    end
  end
  block.messages[1].msg = baseCfg.messages[1].msg
  if 0 < msgIndex and msginfo and msginfo.argList and 0 < #msginfo.argList then
    local msg = block.messages[1].msg
    local msgArgNum = #msginfo.argList
    local baseArgNum = #block.messages[1].args
    if msgIndex < baseArgNum then
      for i = baseArgNum, msgIndex + 1, -1 do
        msg = string.gsub(msg, "%%" .. i, "%%" .. i + msgArgNum, 1)
      end
    end
    local len = string.len("%" .. msgIndex)
    local inf = string.find(msg, "%%" .. msgIndex) + len
    local msgLen = string.len(msg)
    local str = GetS(300423) .. ":"
    local sp = "%"
    if inf < msgLen then
      sp = "%%"
    end
    for i = 1, msgArgNum do
      str = str .. sp .. i + msgIndex
    end
    if inf < msgLen then
      str = "%%" .. msgIndex .. str
      block.messages[1].msg = string.gsub(msg, "%%" .. msgIndex, str)
    else
      block.messages[1].msg = msg .. str
    end
    for index, arg in ipairs(msginfo.argList) do
      if oldMsgList[arg.id] then
        table.insert(block.messages[1].args, msgIndex + index, oldMsgList[arg.id])
        oldMsgList[arg.id] = nil
      else
        local argData = {}
        if block.blockType == VSBlockType.Event then
          argData = GetInst("VCCustomMsgMgr"):MsgEventArgTemp(arg)
        else
          argData = GetInst("VCCustomMsgMgr"):MsgActionArgTemp(arg)
        end
        block:AddArg(1, msgIndex + index, argData, true)
      end
    end
  end
  if msginfo == nil and 0 < msgIndex then
    block.messages[1].args[msgIndex].value = nil
  end
  for key, value in pairs(oldMsgList) do
    self:DeleteBlock(value, "delete")
    if block.blockType == VSBlockType.Event then
      local list = self:GetArgRefers(value.id, VCSpecialType.CustomMsgArg)
      for i = 1, #list do
        if isInit then
          list[i]:UnPlugRow()
          self:DeleteBlockById(list[i].id)
        else
          local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(list[i].id)
          if luaNode then
            luaNode:PickUp()
            luaNode:RemoveFromParent()
            luaNode:RemoveNode()
            self:DeleteBlockById(list[i].id)
          end
        end
      end
    end
  end
  return block
end

function VCWorkSpace:CreateForEachParamName(paramid, ix)
  if ix == nil then
    ix = 1
    for id, v in pairs(self.blockDB) do
      if v and v.ID and v.ID == VisualCodeDef.blockUIDef.FOREACH_GROUP then
        if v.messages[1].args and 1 < #v.messages[1].args then
          local tname = v.messages[1].args[2].value
          local s, j = string.find(tname, "%d")
          if s then
            local cnum = tonumber(string.sub(tname, s))
            if cnum and ix <= cnum then
              ix = cnum + 1
            end
          end
        else
          ix = ix + 1
        end
      end
    end
    local name = ""
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
    if paramCsvDef then
      name = paramCsvDef.Name
    end
    return GetS(300437) .. name .. ix, ix
  else
    return GetS(300438) .. ix, ix
  end
end

function VCWorkSpace:GenForEachParam(inerid, blockid, ids)
  local groups = {
    [10029] = {paramid = 1014, checktype = 13},
    [10030] = {paramid = 1005, checktype = 6},
    [10031] = {paramid = 1010, checktype = 11},
    [50038] = {paramid = 1018, checktype = 17},
    [70018] = {paramid = 1031, checktype = 30},
    [70019] = {paramid = 1032, checktype = 31},
    [90012] = {paramid = 1028, checktype = 27},
    [100014] = {paramid = 1002, checktype = 3},
    [100015] = {paramid = 1001, checktype = 2},
    [100016] = {paramid = 1040, checktype = 39},
    [120003] = {paramid = 1045, checktype = 44},
    [140002] = {paramid = 1025, checktype = 24}
  }
  local tabs = {}
  local data = groups[inerid]
  if data then
    local ix = 1
    for id, v in pairs(self.blockDB) do
      if v and v.ID and v.ID == VisualCodeDef.blockUIDef.FOREACH_GROUP and blockid ~= v.id then
        if v.messages[1].args and 1 < #v.messages[1].args then
          local tname = v.messages[1].args[2].value
          local s, j = string.find(tname, "%d")
          if s then
            local cnum = tonumber(string.sub(tname, s))
            if cnum and ix <= cnum then
              ix = cnum + 1
            end
          end
        else
          ix = ix + 1
        end
      end
    end
    local name = ""
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", data.paramid)
    if paramCsvDef then
      name = paramCsvDef.Name
    end
    local blockCfg = {
      id = ids and ids[2].id,
      type = "field_labelvalue",
      checktype = data.checktype,
      paramid = data.paramid,
      value = ids and ids[2].name or GetS(300437) .. name .. ix
    }
    table.insert(tabs, blockCfg)
    local blockCfg2 = {
      id = ids and ids[1].id,
      type = "field_labelvalue",
      checktype = 6,
      paramid = 1005,
      value = ids and ids[1].name or GetS(300438) .. ix
    }
    table.insert(tabs, blockCfg2)
  end
  return tabs
end

function VCWorkSpace:ModifyForEachGroupDef(inerid, blockId, baseCfgID, ids)
  local block = self:GetBlockById(blockId)
  if not block then
    return
  end
  local tabs = self:GenForEachParam(inerid, blockId, ids)
  if not tabs then
    return
  end
  local baseCfg = GetInst("VCBlockCfgMgr"):GetBlocDataByID(baseCfgID)
  if not baseCfg then
    local def = GetInst("CsvConfig"):GetOneLineById("CodeBlockConfig", baseCfgID)
    if def then
      baseCfg = GetInst("VCBlockCfgMgr"):CsvToBlocklyDef(def)
    end
  end
  if not (baseCfg and block and block.messages and block.messages[1]) or not block.messages[1].args then
    return
  end
  local msgIndex = -1
  for i = #block.messages[1].args, 1, -1 do
    if block.messages[1].args[i].check == VisualCodeDef.blockUIDef.ANYGROUP_TYPE then
      msgIndex = i
      break
    else
      block:DeleteArg(1, i)
    end
  end
  block.messages[1].msg = baseCfg.messages[1].msg
  if 0 < msgIndex and tabs and 0 < #tabs then
    local msg = block.messages[1].msg
    local msgArgNum = #tabs
    local str = GetS(300423) .. ":"
    local sp = "%"
    for i = 1, msgArgNum do
      str = str .. sp .. i + msgIndex
    end
    block.messages[1].msg = msg .. "  " .. str
    for index, arg in ipairs(tabs) do
      local argData = {}
      argData.id = arg.id
      argData.type = arg.type
      argData.checktype = arg.checktype
      argData.name = VCBlockName.ForeachGroupArg
      argData.value = arg.value
      argData.output = arg.checktype
      argData.paramid = arg.paramid
      argData.valuetype = 1
      argData.leftorright = 1
      block:AddArg(1, msgIndex + index, argData, true)
    end
  end
  return block
end

function VCWorkSpace:ModifyFunctionDef(id, argList)
  local block = self.blockDB[id]
  if not block then
    return false
  end
  local callrefers = self:GetFuncCallRefers(id) or {}
  
  local function Find(args, argId)
    if not argId then
      return nil
    end
    if args then
      for i = 1, #args do
        if args[i].id and args[i].id == argId then
          return args[i]
        end
      end
    end
    return nil
  end
  
  local message = block.messages[1]
  if message.args then
    for i = #message.args, 1, -1 do
      local temp = Find(argList, message.args[i].id)
      if temp then
        message.args[i].value = temp.value
        if i == 1 then
          for j = 1, #callrefers do
            callrefers[j].messages[1].args[i].value = temp.value
          end
        end
      else
        local argId = message.args[i].id
        local callrefers2 = self:GetFuncArgRefers(argId) or {}
        for k = 1, #callrefers2 do
          local id = callrefers2[k].id
          local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
          if luaNode then
            luaNode:PickUp()
            luaNode:RemoveFromParent()
            luaNode:RemoveNode()
            self:DeleteBlockById(id)
          end
        end
        block:DeleteArg(1, i)
        for j = 1, #callrefers do
          callrefers[j]:DeleteArg(1, i)
        end
      end
    end
  end
  if argList then
    for i = 1, #argList do
      if not Find(message.args, argList[i].id) then
        local arg = GetInst("VCBlockMgr"):CustomFuncArgTemplate(argList[i])
        local arg_block = block:AddArg(1, i, arg)
        if arg_block then
          arg.id = arg_block.id
          local callarg = GetInst("VCFunctionMgr"):FuncDefArgToCallArg(arg)
          for j = 1, #callrefers do
            callrefers[j]:AddArg(1, i, callarg)
          end
        end
      end
    end
  end
  local tempArgs = UgcDeepCopy(argList)
  for i = 1, #block.messages[1].args do
    tempArgs[i].id = block.messages[1].args[i].id
  end
  GetInst("VCFunctionMgr"):ResetFunctionDeclare(block:ToTable(), tempArgs)
  table.insert(callrefers, 1, block)
  return callrefers
end

function VCWorkSpace:SyncFunctionCallBlock(callblock)
  if not callblock then
    return false
  end
  local argList = GetInst("VCFunctionMgr"):GetFunctionArgList(callblock.referId)
  if not argList then
    return false
  end
  
  local function Find(args, argId, key)
    if not argId then
      return nil
    end
    key = key or "id"
    if args then
      for i = 1, #args do
        if args[i][key] and args[i][key] == argId then
          return args[i]
        end
      end
    end
    return nil
  end
  
  for i = #callblock.messages[1].args, 1, -1 do
    if not Find(argList, callblock.messages[1].args[i].referId) then
      callblock:DeleteArg(1, i)
    end
  end
  for i = 1, #argList do
    if not Find(callblock.messages[1].args, argList[i].id, "referId") then
      local funcarg = GetInst("VCBlockMgr"):CustomFuncArgTemplate(argList[i])
      funcarg.id = argList[i].id
      local callarg = GetInst("VCFunctionMgr"):FuncDefArgToCallArg(funcarg)
      callblock:AddArg(1, i, callarg)
    end
  end
  return true
end

function VCWorkSpace:IfBlockAddMsg(id, index, argId)
  local block = self.blockDB[id]
  if not block then
    return false
  end
  if block.type ~= VCSpecialType.ControlIf then
  end
  local messagecount = #block.messages
  if messagecount < 2 then
    print("IfBlockAddMsg:Error message count")
    return false
  end
  local returnCfg = {}
  if messagecount == 2 then
    local cfg = {
      {
        msg = GetS(305132)
      },
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = VCBlockName.Substack,
            id = argId
          }
        }
      }
    }
    returnCfg = cfg
    block:AddMessage(cfg, messagecount + 1)
  else
    local ifCfg = block.messages[1].args[1]:ToTable()
    ifCfg.id = argId
    ifCfg.innerBlock = nil
    local cfg = {
      {
        msg = GetS(305131) .. " %1",
        args = {ifCfg}
      },
      {
        msg = "%1",
        args = {
          {
            type = VCInputType.InputStatement,
            name = VCBlockName.Substack
          }
        }
      }
    }
    returnCfg = cfg
    block:AddMessage(cfg, index or messagecount - 1)
  end
  return returnCfg
end

function VCWorkSpace:IfBlockDeleteMsg(id, index)
  local block = self.blockDB[id]
  if not block then
    return false
  end
  if block.type ~= VCSpecialType.ControlIf then
  end
  local messagecount = #block.messages
  if messagecount <= 2 then
    print("IfBlockAddMsg:Error Can`t Delete Message")
    return false
  end
  block:DeleteMessage(index)
  block:DeleteMessage(index)
  return true
end

function VCWorkSpace:SetTriggerBlockChildActivate(id, branch, index, bActivate)
  local block = self.blockDB[id]
  if not block then
    return false
  end
  block:SetChildBlockActivate(branch, index, bActivate)
end

function VCWorkSpace:GetTriggerBlockChildActivate(id, branch, index)
  local block = self.blockDB[id]
  if not block then
    return false
  end
  block:GetChildBlockActivate(branch, index)
end

function VCWorkSpace:UpdateDirtyBlock()
  for id, block in pairs(self.blockDB) do
    if not (id and block) or self:DeleteInvalidFuncCallBlock(block) then
    elseif self:DeleteInvalidTriggerRefer(block) then
    elseif self:DeleteInvalidVariable(block) then
    elseif self:DeleteInvalidMsgVarRefer(block) then
    end
  end
end

function VCWorkSpace:DeleteInvalidFuncCallBlock(block)
  if GetInst("VCBlockMgr"):IsFuncCallStatement(block) then
    local declare = GetInst("VCFunctionMgr"):GetFuncDeclareById(block.referId)
    if not declare then
    else
      if self:UpdateFuncCallWhenModifiedDef(block) then
      end
      if declare.switch then
        block.switch = true
      else
        block.switch = false
      end
    end
    return true
  end
  return false
end

function VCWorkSpace:UpdateFuncCallWhenModifiedDef(block)
  self:SyncFunctionCallBlock(block)
  return true
end

function VCWorkSpace:DeleteInvalidFuncArgBlock(block)
  if GetInst("VCBlockMgr"):IsFunctionArgType(block) then
    if block.referId then
      local referArg = self.blockDB[block.referId]
      if not referArg then
        block:UnPlugRow()
        self:DeleteBlock(block, "delete")
      end
    end
    return true
  end
  return false
end

function VCWorkSpace:DeleteInvalidTriggerRefer(block)
  if block and VCIsTriggerArgBlock(block) then
    if not GetInst("VCTriggerMgr"):IsTriggerArgValid(self.id, block.parentId, block.id) then
      GetInst("VCTriggerMgr"):ClearTriggerArgValue(self.id, block.parentId, block.id)
      block.value = nil
    end
    return true
  end
  return false
end

function VCWorkSpace:DeleteInvalidVariable(block)
  if block and VCIsCustomVariable(block) then
    if block.value then
      local varId = block.value
      if GetInst("VCVariableMgr"):IsVarDeletedFromLib(varId) and GetInst("VCVariableMgr"):DeleteVariableBlock(varId, self.id, block.id) then
        block:UnPlugRow()
        self:DeleteBlock(block)
      end
    end
    return true
  end
  return false
end

function VCWorkSpace:DeleteInvalidMsgVarRefer(block)
  if block and VCIsCustomMsgArgBlock(block) then
    if block.value and block.parentId then
      local parent = self:GetBlockById(block.parentId)
      if parent then
        self:ModifyCustomMsgDef(block.value, parent.id, parent.ID, true)
        local msginfo = GetInst("VCCustomMsgMgr"):GetMsgById(block.value)
        if not msginfo then
          GetInst("VCCustomMsgMgr"):ClearMsgArgBlockValue(self.id, block.parentId, block.id)
        end
      end
    end
    return true
  end
  return false
end

function VCWorkSpace:GetFuncCallRefers(defid)
  local block = self.blockDB[defid]
  if not block then
    return nil
  end
  if not GetInst("VCBlockMgr"):IsFunctionDefType(block) then
    return nil
  end
  local referList = {}
  for id, block in pairs(self.blockDB) do
    if block and block.referId and block.referId == defid then
      table.insert(referList, block)
    end
  end
  return referList
end

function VCWorkSpace:GetReferOfFuncArgDef(funId)
  local funcBlock = self.blockDB[funId]
  if not funcBlock then
    return nil
  end
  if not GetInst("VCBlockMgr"):IsFunctionDefType(funcBlock) then
    return nil
  end
  local referList = {}
  for _, block in pairs(self.blockDB) do
    if block and block.id ~= funcBlock.id and block.referId and block.type == VCSpecialType.FunctionArg then
      local referArg = self.blockDB[block.referId]
      if referArg and referArg.parentId == funId then
        table.insert(referList, block)
      end
    end
  end
  return referList
end

function VCWorkSpace:GetFuncArgRefers(argId)
  local block = self.blockDB[argId]
  if not block then
    return nil
  end
  if not GetInst("VCBlockMgr"):IsFunctionArgType(block) then
    return nil
  end
  local referList = {}
  for id, block in pairs(self.blockDB) do
    if block and block.referId and block.referId == argId and block.type == VCSpecialType.FunctionArg then
      table.insert(referList, block)
    end
  end
  return referList
end

function VCWorkSpace:GetArgRefers(argId, blockType)
  local referList = {}
  for id, block in pairs(self.blockDB) do
    if block and block.referId and block.referId == argId and (blockType == nil or block.type == blockType) then
      table.insert(referList, block)
    end
  end
  return referList
end

function VCWorkSpace:GetVariableRefers(varId)
  local referList = {}
  for id, block in pairs(self.blockDB) do
    if block and VCIsCustomVariable(block) and block.value and block.value == varId then
      table.insert(referList, block)
    end
  end
  return referList
end

function VCWorkSpace:GetTriggerRefers(triggerBlockId)
  local triggerBlock = self.blockDB[triggerBlockId]
  if not triggerBlock then
    return nil
  end
  local triggerId = triggerBlock.id
  local List = GetInst("VCTriggerMgr"):GetWorkspaceTriggerReferList(self.id, triggerId)
  return List
end

function VCWorkSpace:GetMsgRefers(msgid)
  if not msgid then
    return false
  end
  local List = GetInst("VCCustomMsgMgr"):GetWorkspaceMsgReferList(self.id, msgid)
  return List
end

function VCWorkSpace:AddGlobalComments(content)
  table.insert(self.commentsArray, content)
end

function VCWorkSpace:RemoveGlobalComments(id)
  for index, value in ipairs(self.commentsArray) do
    if value.id == id then
      table.remove(self.commentsArray, index)
      return
    end
  end
end

function VCWorkSpace:GetAllComments()
  return self.commentsArray
end

function VCWorkSpace:GetOneComments(id)
  for index, value in ipairs(self.commentsArray) do
    if value.id == id then
      return value
    end
  end
end

function VCWorkSpace:SetCommentsData(id, data)
  for index, value in ipairs(self.commentsArray) do
    if value.id == id then
      self.commentsArray[index] = data
    end
  end
  print("VCWorkSpace:SetCommentsData ERROR", id)
end

function VCWorkSpace:SetCreateComments(id, b)
  local data = self:GetOneComments(id)
  if not data then
    print("VCWorkSpace:SetCreateComments ERROR", id)
    return
  end
  data.createComments = b
end

function VCWorkSpace:GetCreateComments(id)
  local data = self:GetOneComments(id)
  if data then
    return data.createComments
  end
end

function VCWorkSpace:SetGlobalComments(id, text)
  local data = self:GetOneComments(id)
  if not text or not data then
    print("VCWorkSpace:SetGlobalComments ERROR", id)
    return
  end
  data.text = text
end

function VCWorkSpace:GetGlobalComments(id)
  local data = self:GetOneComments(id)
  if not data then
    return
  end
  return data.text
end

function VCWorkSpace:SetCommentsPosition(id, x, y)
  local data = self:GetOneComments(id)
  if not data then
    print("VCWorkSpace:SetCommentsPosition ERROR", id)
    return
  end
  data.x = x
  data.y = y
end

function VCWorkSpace:GetCommentsPosition(id)
  local data = self:GetOneComments(id)
  if not data then
    return
  end
  return {
    x = data.x,
    y = data.y
  }
end

function VCWorkSpace:SetCommentsStatus(id, status)
  local data = self:GetOneComments(id)
  if not data then
    print("VCWorkSpace:SetCommentsStatus ERROR", id)
    return
  end
  if status == VisualCodeDef.CommentsStatus.packup or status == VisualCodeDef.CommentsStatus.unfold then
    data.status = status
  end
end

function VCWorkSpace:GetCommentsStatus(id)
  local data = self:GetOneComments(id)
  if not data then
    return
  end
  return data.status
end

function VCWorkSpace:SetCommentsSize(id, width, height)
  local data = self:GetOneComments(id)
  if not data then
    print("VCWorkSpace:SetCommentsSize ERROR", id)
    return
  end
  data.width = width
  data.height = height
end

function VCWorkSpace:GetCommentsSize(id)
  local data = self:GetOneComments(id)
  if not data then
    return
  end
  return {
    width = data.width,
    height = data.height
  }
end

function VCWorkSpace:GetModifyTime()
  return self.modifyTime
end

function VCWorkSpace:SetModifyTime(value)
  self.modifyTime = value
end

function VCWorkSpace:AddEventTopBlock(blockId)
  if not self.arrange.eventTopBlocks then
    return
  end
  table.insert(self.arrange.eventTopBlocks, blockId)
end

function VCWorkSpace:AddNormalTopBlock(blockId)
  if not self.arrange.normalTopBlocks then
    return
  end
  if self:FindNormalTopBlock(blockId) then
    return
  end
  table.insert(self.arrange.normalTopBlocks, blockId)
end

function VCWorkSpace:CheckAddNormalTopBlock(block)
  if not GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    return
  end
  if not (block and block.id) or not block.blockType then
    return
  end
  local typ = block.blockType
  if typ ~= VSBlockType.Event and typ ~= VSBlockType.Function and typ ~= VSBlockType.TriggerBlock then
    self:AddNormalTopBlock(block.id)
  end
end

function VCWorkSpace:DelEventTopBlock(blockId)
  if not self.arrange.eventTopBlocks then
    return
  end
  for idx, id in ipairs(self.arrange.eventTopBlocks or {}) do
    if id == blockId then
      table.remove(self.arrange.eventTopBlocks, idx)
      return
    end
  end
end

function VCWorkSpace:DelAllEventTopBlock(blockId)
  if not self.arrange.eventTopBlocks then
    return
  end
  local topBlocks = self.arrange.eventTopBlocks or {}
  for index = #topBlocks, 1, -1 do
    if topBlocks[index] == blockId then
      table.remove(self.arrange.eventTopBlocks, index)
      return
    end
  end
end

function VCWorkSpace:DelNormalTopBlock(blockId)
  if not self.arrange.normalTopBlocks then
    return
  end
  for idx, id in ipairs(self.arrange.normalTopBlocks or {}) do
    if id == blockId then
      table.remove(self.arrange.normalTopBlocks, idx)
    end
  end
end

function VCWorkSpace:FindEventTopBlock(blockId)
  if not blockId or not self.arrange.eventTopBlocks then
    return
  end
  for index, id in ipairs(self.arrange.eventTopBlocks) do
    if id == blockId then
      return index
    end
  end
  return
end

function VCWorkSpace:GetEventTopBlockBeforeId(id)
  local idx = self:FindEventTopBlock(id)
  if not idx then
    return
  end
  if 1 < idx then
    local beforeId = self.arrange.eventTopBlocks[idx - 1]
    return beforeId
  end
  return
end

function VCWorkSpace:FindNormalTopBlock(blockId)
  if not blockId or not self.arrange.normalTopBlocks then
    return
  end
  for index, id in ipairs(self.arrange.normalTopBlocks) do
    if id == blockId then
      return index
    end
  end
  return
end

function VCWorkSpace:InsertEventTopBlock(blockId, beforeId)
  if not blockId then
    return
  end
  local idx = self:FindEventTopBlock(beforeId)
  if not idx then
    table.insert(self.arrange.eventTopBlocks, 1, blockId)
  else
    table.insert(self.arrange.eventTopBlocks, idx + 1, blockId)
  end
end

function VCWorkSpace:InsertEventTopBlockByIndex(blockId, idx)
  if not blockId then
    return
  end
  if not idx then
    table.insert(self.arrange.eventTopBlocks, blockId)
  else
    table.insert(self.arrange.eventTopBlocks, idx, blockId)
  end
end

function VCWorkSpace:InsertNormalTopBlock(blockId, beforeId)
  if not blockId then
    return
  end
  if self:FindNormalTopBlock(blockId) then
    return
  end
  local idx = self:FindNormalTopBlock(beforeId)
  if not idx then
    table.insert(self.arrange.normalTopBlocks, 1, blockId)
  else
    table.insert(self.arrange.normalTopBlocks, idx + 1, blockId)
  end
end

function VCWorkSpace:GetEventTopBlock()
  if not self.arrange then
    return {}
  end
  return self.arrange.eventTopBlocks or {}
end

function VCWorkSpace:GetNormalTopBlock()
  if not self.arrange then
    return {}
  end
  return self.arrange.normalTopBlocks or {}
end

function VCWorkSpace:SetArrangeBlockPos(id, x, y)
  if self.blockDB[id] then
    self.blockDB[id]:SetArrangeBlockPostion(x, y)
  end
end

function VCWorkSpace:IsAlreadyArrange()
  return self.arrange and self.arrange.alreadyArrange
end

function VCWorkSpace:SetAlreadyArrange(b)
  if self.arrange then
    self.arrange.alreadyArrange = b
  end
end

function VCWorkSpace:GetOneTypeDiff(blocks, isEevent)
  local findList = {}
  for _, id in ipairs(blocks or {}) do
    findList[id] = true
  end
  local diff = {}
  for id, vcBlock in pairs(self.topBlockDB or {}) do
    if not findList[id] then
      local typ = vcBlock.blockType
      if isEevent then
        if typ == VSBlockType.Event or typ == VSBlockType.Function or typ == VSBlockType.TriggerBlock then
          table.insert(diff, id)
        end
      elseif typ ~= VSBlockType.Event and typ ~= VSBlockType.Function and typ ~= VSBlockType.TriggerBlock then
        table.insert(diff, id)
      end
    end
  end
  return diff
end

function VCWorkSpace:LoadDiffBlocks()
  if not self.arrange.eventTopBlocks or not self.arrange.normalTopBlocks then
    return
  end
  self.eventDiff = self:GetOneTypeDiff(self.arrange.eventTopBlocks, true)
  self.normalDiff = self:GetOneTypeDiff(self.arrange.normalTopBlocks, false)
  return self.eventDiff, self.normalDiff
end

function VCWorkSpace:SortOneTypeBlocks(blocks)
  if not blocks or #blocks == 0 then
    return {}
  end
  local tmp = {}
  for _, id in ipairs(blocks) do
    local vcBlock = self:GetBlockById(id)
    if vcBlock then
      local x, y = vcBlock:GetPos()
      if x and y then
        table.insert(tmp, {
          id = id,
          y = y,
          x = x
        })
      end
    end
  end
  table.sort(tmp, function(a, b)
    if a.y < b.y then
      return true
    elseif a.y == b.y then
      if a.x < b.x then
        return true
      else
        return false
      end
    else
      return false
    end
  end)
  local newBlocks = {}
  for _, data in ipairs(tmp) do
    table.insert(newBlocks, data.id)
  end
  return newBlocks
end

function VCWorkSpace:GetArrangePosition()
  if not self.arrange then
    return
  end
  return self.arrange.x, self.arrange.y
end

function VCWorkSpace:SetArrangePosition(x, y)
  if not self.arrange then
    return
  end
  if x and y then
    self.arrange.x = x
    self.arrange.y = y
  end
end

function VCWorkSpace:SetArrangeScale(scale)
  if not self.arrange then
    return
  end
  if scale then
    self.arrange.scale = scale
  end
end

function VCWorkSpace:GetArrangeScale()
  return self.arrange.scale or 1
end

function VCWorkSpace:SetBlockRootPos(x, y)
  if x and y then
    self.blockRootPosX = x
    self.blockRootPosY = y
  end
end

function VCWorkSpace:GetBlockRootPos()
  return self.blockRootPosX, self.blockRootPosY
end

function VCWorkSpace:SetArrangeBlockRootPos(x, y)
  if not self.arrange then
    return 0, 0
  end
  if x and y then
    self.arrange.blockRootPosX = x
    self.arrange.blockRootPosY = y
  end
end

function VCWorkSpace:GetArrangeBlockRootPos()
  if not self.arrange then
    return nil, nil
  end
  return self.arrange.blockRootPosX, self.arrange.blockRootPosY
end
