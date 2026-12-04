local BlockRefsMgr = Class("BlockRefsMgr")
local instance

function BlockRefsMgr:GetInst()
  if instance == nil then
    instance = ClassList.BlockRefsMgr.instance()
  end
  return instance
end

local block_ref_type = {
  BLOCK_REF_FUN = 1,
  BLOCK_REF_BLOADCAST = 2,
  BLOCK_REF_TRIGGER_ACTIVE = 3
}

function BlockRefsMgr:Init(param)
  self.blockRefs = {}
  self.blockRefs.funRefs = {}
  self.blockRefs.bloadcastRefs = {}
  self.blockRefs.triggerActiveRefs = {}
  self.blockRefs.blocks = {}
  self.blockRefs.deleteWorkspace = {}
  self.blockRefs.novisibleWorkspace = {}
end

function BlockRefsMgr:GetWorkspaceInfo(id, workspaceId, triggerFlag)
  local actor = GetInst("VCActorMgr"):GetCurActor()
  local actorId = actor:GetId()
  
  function GetActorTypeById(id)
    if string.find(id, "game") then
      return VisualCodeDef.ActorType.Global
    elseif string.find(id, "coustomui") then
      return VisualCodeDef.ActorType.UI
    elseif string.find(id, "block") then
      return VisualCodeDef.ActorType.Block
    elseif string.find(id, "actor") then
      return VisualCodeDef.ActorType.Actor
    elseif string.find(id, "item") then
      return VisualCodeDef.ActorType.Item
    elseif string.find(id, "craft") then
      return VisualCodeDef.ActorType.Craft
    elseif string.find(id, "furnace") then
      return VisualCodeDef.ActorType.Furnace
    elseif string.find(id, "plot") then
      return VisualCodeDef.ActorType.Plot
    elseif string.find(id, "status") then
      return VisualCodeDef.ActorType.Status
    else
      return VisualCodeDef.ActorType.Global
    end
  end
  
  local actorType = GetActorTypeById(actorId)
  local workspaceBrief = actor:GetWorkspaceById(workspaceId)
  local workspaceCreateTime = 0
  if workspaceBrief then
    workspaceCreateTime = workspaceBrief.createTime
  end
  local blockcfg
  if self.inRebuild then
    if not self.allBlocks[id] then
      self.refKeyRefill[id] = 1
      return nil
    elseif self.allBlocks[id].workspaceInfo then
      local workspaceInfo = self:CopyWorkspaceInfo(self.allBlocks[id].workspaceInfo)
      return workspaceInfo
    end
    blockcfg = self.allBlocks[id].block
  else
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    blockcfg = MainWorkspace:GetBlockById(id)
  end
  if triggerFlag == nil then
    if blockcfg == nil then
      triggerFlag = 1
    elseif blockcfg.actionName == "Trigger.VCCommon:dispatchCustomEventAsync" or blockcfg.actionName == "Trigger.VCCommon:dispatchCustomEvent" then
      triggerFlag = 0
    elseif blockcfg.name == VCBlockName.ListenMsg then
      triggerFlag = 1
    elseif blockcfg.actionName == "Trigger:setTriggerActive" then
      triggerFlag = 0
    elseif GetInst("VCBlockMgr"):IsFuncCallType(blockcfg) then
      triggerFlag = 0
    else
      triggerFlag = 1
    end
  end
  local workspaceInfo = {
    id = id,
    triggerFlag = triggerFlag,
    workspaceId = workspaceId,
    workspaceCreateTime = workspaceCreateTime,
    actorType = actorType,
    actorId = actorId
  }
  return workspaceInfo
end

function BlockRefsMgr:CopyWorkspaceInfo(workspaceInfo)
  return {
    id = workspaceInfo.id,
    triggerFlag = workspaceInfo.triggerFlag,
    workspaceId = workspaceInfo.workspaceId,
    workspaceCreateTime = workspaceInfo.workspaceCreateTime,
    actorType = workspaceInfo.actorType,
    actorId = workspaceInfo.actorId
  }
end

function BlockRefsMgr:OnCreateFuncDefBlock(workspaceId, blockcfg)
  local funRefs = self.blockRefs.funRefs
  local blocks = self.blockRefs.blocks
  if not funRefs[blockcfg.id] then
    funRefs[blockcfg.id] = {}
  end
  funRefs[blockcfg.id].key_workspace_info = self:GetWorkspaceInfo(blockcfg.id, workspaceId, 1)
  blocks[blockcfg.id] = 1
end

function BlockRefsMgr:OnCreateFuncCallBlock(workspaceId, blockcfg)
  local funRefs = self.blockRefs.funRefs
  local blocks = self.blockRefs.blocks
  local funDefTab = funRefs[blockcfg.referId]
  if not funDefTab and self.inRebuild then
    funRefs[blockcfg.referId] = {}
    funDefTab = funRefs[blockcfg.referId]
  end
  if funDefTab ~= nil then
    funDefTab[blockcfg.id] = self:GetWorkspaceInfo(blockcfg.id, workspaceId, 0)
    blocks[blockcfg.id] = 1
    if funDefTab.key_workspace_info then
      self:CheckClose(funDefTab.key_workspace_info.id)
    end
  end
end

function BlockRefsMgr:OnDeleteFuncDefBlock(workspaceId, blockcfg)
  local funRefs = self.blockRefs.funRefs
  local blocks = self.blockRefs.blocks
  if funRefs[blockcfg.id] ~= nil then
    funRefs[blockcfg.id].key_workspace_info = nil
    blocks[blockcfg.id] = nil
  end
end

function BlockRefsMgr:OnDeleteFuncCallBlock(workspaceId, blockcfg)
  local funRefs = self.blockRefs.funRefs
  local blocks = self.blockRefs.blocks
  local funDefTab = funRefs[blockcfg.referId]
  if funDefTab ~= nil and funDefTab[blockcfg.id] ~= nil then
    funDefTab[blockcfg.id] = nil
    blocks[blockcfg.id] = nil
  end
  if next(funRefs[blockcfg.referId]) == nil then
    funRefs[blockcfg.referId] = nil
  end
end

function BlockRefsMgr:OnDeleteBlockWithArg(refs, id)
  local blocks = self.blockRefs.blocks
  for _id, _refTab in pairs(refs) do
    for blockid, _ in pairs(_refTab) do
      if blockid == id then
        _refTab[blockid] = nil
        blocks[blockid] = nil
        if next(refs[_id]) == nil then
          refs[_id] = nil
          blocks[_id] = nil
        else
          local k, v = next(refs[_id])
          if k == "key_workspace_info" and next(refs[_id], k) == nil then
            refs[_id] = nil
            blocks[_id] = nil
          end
        end
        return
      end
    end
  end
end

function BlockRefsMgr:CheckClose(keyId)
  if not GetInst("MiniUIManager"):IsShown("BlockRefsAutoGen") then
    return
  end
  if not (self.console and self.console.jumpArry) or not self.console.key then
    return
  end
  if keyId then
    if keyId == self.console.key then
      GetInst("MiniUIManager"):CloseUI("BlockRefsAutoGen")
      return
    end
  else
    local blocks = self.blockRefs.blocks
    local jumpArry = self.console.jumpArry
    for _, _blockInfo in ipairs(jumpArry) do
      if not blocks[_blockInfo.id] then
        GetInst("MiniUIManager"):CloseUI("BlockRefsAutoGen")
        return
      end
    end
  end
end

function BlockRefsMgr:OnDeleteBlock(workspaceId, blockcfg)
  local blocks = self.blockRefs.blocks
  if not blocks[blockcfg.id] then
    return
  end
  if GetInst("VCBlockMgr"):IsFunctionDefType(blockcfg) then
    self:OnDeleteFuncDefBlock(workspaceId, blockcfg)
  elseif GetInst("VCBlockMgr"):IsFuncCallType(blockcfg) then
    self:OnDeleteFuncCallBlock(workspaceId, blockcfg)
  elseif GetInst("VCCustomMsgMgr"):IsMsgReferBlock(workspaceId, blockcfg.id) then
    self:OnDeleteBlockWithArg(self.blockRefs.bloadcastRefs, blockcfg.id)
  elseif self:IsTriggerActive(blockcfg.id) then
    self:OnDeleteBlockWithArg(self.blockRefs.triggerActiveRefs, blockcfg.id)
  end
  self:CheckClose()
end

function BlockRefsMgr:IsFuncRef(id)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local block = MainWorkspace:GetBlockById(id)
  if block == nil then
    return false
  end
  if GetInst("VCBlockMgr"):IsFunctionDefType(block) or GetInst("VCBlockMgr"):IsFuncCallType(block) then
    return true
  end
  return false
end

function BlockRefsMgr:IsBloadCastRef(id)
  local block
  if self.inRebuild then
    if self.allBlocks[id] then
      block = self.allBlocks[id].block
    end
  else
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    block = MainWorkspace:GetBlockById(id)
  end
  if not block then
    return false
  end
  if block.actionName == "Trigger.VCCommon:dispatchCustomEventAsync" or block.actionName == "Trigger.VCCommon:dispatchCustomEvent" or block.name == VCBlockName.ListenMsg then
    return true
  end
  return false
end

function BlockRefsMgr:IsTriggerActive(id)
  local block
  if self.inRebuild then
    if self.allBlocks[id] then
      block = self.allBlocks[id].block
    end
  else
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    block = MainWorkspace:GetBlockById(id)
  end
  if not block then
    return false
  end
  if block.actionName == "Trigger:setTriggerActive" then
    return true
  end
  return false
end

function BlockRefsMgr:refSetValueNil(refs, oldvalue, id)
  if oldvalue == nil then
    return
  end
  local blocks = self.blockRefs.blocks
  local refTab = refs[oldvalue]
  if refTab ~= nil then
    for blockid, _ in pairs(refTab) do
      if blockid == id then
        refTab[blockid] = nil
        blocks[blockid] = nil
        if next(refs[oldvalue]) == nil then
          refs[oldvalue] = nil
          blocks[oldvalue] = nil
        else
          local k, v = next(refs[oldvalue])
          if k == "key_workspace_info" and next(refs[oldvalue], k) == nil then
            refs[oldvalue] = nil
            blocks[oldvalue] = nil
          end
        end
        return
      end
    end
  end
end

function BlockRefsMgr:refSetValue(refs, value, id, workspaceId, oldvalue)
  local blocks = self.blockRefs.blocks
  if value == oldvalue and blocks[id] then
    return
  end
  if value == nil then
    self:refSetValueNil(refs, oldvalue, id)
  else
    self:refSetValueNil(refs, oldvalue, id)
    refTab = refs[value]
    if refTab == nil then
      refs[value] = {}
      if self.triggerWorkspaceId then
        refs[value].key_workspace_info = self:GetWorkspaceInfo(value, self.triggerWorkspaceId)
      else
        refs[value].key_workspace_info = self:GetWorkspaceInfo(value, workspaceId)
      end
      blocks[value] = 1
      refTab = refs[value]
    end
    refTab[id] = self:GetWorkspaceInfo(id, workspaceId)
    blocks[id] = 1
  end
  if oldvalue then
    self:CheckClose(oldvalue)
  end
  if value then
    self:CheckClose(value)
  end
end

function BlockRefsMgr:OnBlockSetValue(data, oldvalue)
  local blockcfg = data.block
  if blockcfg.paramid ~= 1090 and blockcfg.paramid ~= 1038 then
    return
  end
  local workspaceId = data.workspaceId
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if MainWorkspace:GetId() ~= workspaceId then
    return
  end
  if blockcfg.paramid == 1090 and blockcfg.parentId ~= nil and self:IsBloadCastRef(blockcfg.parentId) then
    self:refSetValue(self.blockRefs.bloadcastRefs, data.value, blockcfg.parentId, workspaceId, oldvalue)
  end
  if blockcfg.paramid == 1038 and blockcfg.parentId ~= nil and self:IsTriggerActive(blockcfg.parentId) then
    self:refSetValue(self.blockRefs.triggerActiveRefs, data.value, blockcfg.parentId, workspaceId, oldvalue)
  end
  self.triggerWorkspaceId = nil
end

function BlockRefsMgr:OnSetTriggerParam(workspaceId)
  self.triggerWorkspaceId = workspaceId
end

function BlockRefsMgr:HasBlockRefs(id)
  local blocks = self.blockRefs.blocks
  if blocks[id] ~= nil then
    return true
  else
    return false
  end
end

function BlockRefsMgr:GetFunName(id)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local block = MainWorkspace:GetBlockById(id)
  if block ~= nil then
    local name = block.messages[1].args[1].value
    return name
  end
  return ""
end

function BlockRefsMgr:GetBroadcastName(id)
  local datalist = GetInst("VCCustomMsgMgr"):GetMsgList()
  for k, v in pairs(datalist) do
    if v.id == id then
      return v.name
    end
  end
  return ""
end

function BlockRefsMgr:GetTriggerName(id)
  local datalist = GetInst("VCTriggerMgr"):GetTriggerBlockDB()
  for k, v in pairs(datalist) do
    local data = v.triggers
    for i = 1, #data do
      if data[i].referId == id then
        return data[i].messages[1].msg
      end
    end
  end
  return ""
end

function BlockRefsMgr:CanJumpWorkspace(workspaceId, accUin)
  local deleteWorkspace = self.blockRefs.deleteWorkspace
  local novisibleWorkspace = self.blockRefs.novisibleWorkspace
  if deleteWorkspace and deleteWorkspace[workspaceId] then
    return false
  end
  if novisibleWorkspace then
    local uin = novisibleWorkspace[workspaceId]
    if uin and uin ~= 0 and uin ~= accUin then
      return false
    end
  end
  return true
end

function BlockRefsMgr:ShowCtrl(id)
  if id == nil then
    return
  end
  self.console = {}
  local ctrl = self.console
  ctrl.jumpArry = {}
  local jumpArry = ctrl.jumpArry
  local refs
  if self:IsFuncRef(id) then
    ctrl.refType = block_ref_type.BLOCK_REF_FUN
    refs = self.blockRefs.funRefs
  elseif self:IsBloadCastRef(id) then
    ctrl.refType = block_ref_type.BLOCK_REF_BLOADCAST
    refs = self.blockRefs.bloadcastRefs
  else
    ctrl.refType = block_ref_type.BLOCK_REF_TRIGGER_ACTIVE
    refs = self.blockRefs.triggerActiveRefs
  end
  local accUin = AccountManager:getUin()
  local key
  for k, _refTab in pairs(refs) do
    if k == id then
      key = k
    end
    if key == nil then
      for _block, _ in pairs(_refTab) do
        if _block == id then
          key = k
          break
        end
      end
    end
    if key ~= nil then
      for _block, _workinfo in pairs(_refTab) do
        if _block ~= "key_workspace_info" and self:CanJumpWorkspace(_workinfo.workspaceId, accUin) then
          table.insert(jumpArry, _workinfo)
        end
      end
      break
    end
  end
  if key == nil then
    return
  end
  ctrl.key = key
  if ctrl.refType == block_ref_type.BLOCK_REF_FUN then
    ctrl.text = GetS(34224) .. ":" .. self:GetFunName(id)
    if refs[key].key_workspace_info and self:CanJumpWorkspace(refs[key].key_workspace_info.workspaceId, accUin) then
      table.insert(jumpArry, refs[key].key_workspace_info)
    end
  elseif ctrl.refType == block_ref_type.BLOCK_REF_BLOADCAST then
    ctrl.text = GetS(300197) .. ":" .. self:GetBroadcastName(key)
  else
    ctrl.text = GetS(13012) .. ":" .. self:GetTriggerName(key)
    if refs[key].key_workspace_info and self:CanJumpWorkspace(refs[key].key_workspace_info.workspaceId, accUin) then
      table.insert(jumpArry, refs[key].key_workspace_info)
    end
  end
  local vcHelp = GetInst("VisualCodeUIHelper")
  local actorType = vcHelp.actorType
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local curWorkSpaceId = MainWorkspace:GetId()
  
  local function GetActorTypeSort(actorType1)
    if actorType1 == actorType then
      return 100
    elseif actorType1 == VisualCodeDef.ActorType.Global then
      return 99
    elseif actorType1 == VisualCodeDef.ActorType.UI then
      return 98
    elseif actorType1 == VisualCodeDef.ActorType.Block then
      return 97
    elseif actorType1 == VisualCodeDef.ActorType.Actor then
      return 96
    elseif actorType1 == VisualCodeDef.ActorType.Item then
      return 95
    elseif actorType1 == VisualCodeDef.ActorType.Craft then
      return 94
    elseif actorType1 == VisualCodeDef.ActorType.Furnace then
      return 93
    elseif actorType1 == VisualCodeDef.ActorType.Plot then
      return 92
    else
      return 0
    end
  end
  
  local function SortJumpArry(a, b)
    if a.id == id then
      return true
    end
    if b.id == id then
      return false
    end
    if a.triggerFlag ~= b.triggerFlag then
      return a.triggerFlag > b.triggerFlag
    end
    if a.actorType ~= b.actorType then
      return GetActorTypeSort(a.actorType) > GetActorTypeSort(b.actorType)
    end
    if a.workspaceId ~= b.workspaceId then
      if a.workspaceId == curWorkSpaceId then
        return true
      elseif b.workspaceId == curWorkSpaceId then
        return false
      else
        return a.workspaceCreateTime < b.workspaceCreateTime
      end
    end
    return a.id > b.id
  end
  
  if #jumpArry == 0 then
    return
  elseif 1 < #jumpArry then
    table.sort(jumpArry, SortJumpArry)
  end
  GetInst("VisualCodeInterface"):OpenUI("blockRefs", "miniui/miniworld/ugc_visualcode", "BlockRefsAutoGen", {
    jumpArry = jumpArry,
    title = ctrl.text
  })
end

function BlockRefsMgr:OpenVisualCode(owid)
  self:Init()
  self.owid = owid
  local path = self:GetFilePath()
  if not GetInst("UgcFileSystem"):IsFileExisted(path) then
    self:ReBuild()
  else
    self:Load()
  end
end

function BlockRefsMgr:CloseVisualCode()
  GetInst("MiniUIManager"):CloseUI("BlockRefsAutoGen")
  self.console = nil
end

function BlockRefsMgr:ChangeActor(param)
  if self.ctrl then
    self.ctrl:RegisetEvent()
  end
end

function BlockRefsMgr:SetWorkspaceVisible(workspaceBrief)
  local novisibleWorkspace = self.blockRefs.novisibleWorkspace
  if not novisibleWorkspace then
    return
  end
  if workspaceBrief.visible then
    if novisibleWorkspace[workspaceBrief.id] then
      novisibleWorkspace[workspaceBrief.id] = nil
    end
  else
    novisibleWorkspace[workspaceBrief.id] = workspaceBrief.uin
  end
end

function BlockRefsMgr:DeleteRefsByWorkspaceIn(workspaceId, refs, keyDel)
  local blocks = self.blockRefs.blocks
  for _id, _refTab in pairs(refs) do
    if refs[_id] then
      for _blockid, _blockinfo in pairs(_refTab) do
        if _blockinfo.workspaceId == workspaceId then
          _refTab[_blockid] = nil
          blocks[_blockid] = nil
          if next(refs[_id]) == nil then
            refs[_id] = nil
            blocks[_id] = nil
            break
          else
            local k, v = next(refs[_id])
            if k == "key_workspace_info" and next(refs[_id], k) == nil then
              refs[_id] = nil
              blocks[_id] = nil
              break
            end
          end
        end
      end
    end
  end
end

function BlockRefsMgr:DeleteRefsByWorkspace(workspaceId)
  self:DeleteRefsByWorkspaceIn(workspaceId, self.blockRefs.funRefs, 1)
  self:DeleteRefsByWorkspaceIn(workspaceId, self.blockRefs.bloadcastRefs)
  self:DeleteRefsByWorkspaceIn(workspaceId, self.blockRefs.triggerActiveRefs, 1)
  local novisibleWorkspace = self.blockRefs.novisibleWorkspace
  if novisibleWorkspace and novisibleWorkspace[workspaceId] then
    novisibleWorkspace[workspaceId] = nil
  end
end

function BlockRefsMgr:OnDeleteWorkspace(workspaceId, immediate)
  local deleteWorkspace = self.blockRefs.deleteWorkspace
  if not deleteWorkspace then
    return
  end
  GetInst("MiniUIManager"):CloseUI("BlockRefsAutoGen")
  if immediate then
    deleteWorkspace[workspaceId] = nil
    self:DeleteRefsByWorkspace(workspaceId)
  else
    deleteWorkspace[workspaceId] = 1
  end
end

function BlockRefsMgr:RevertDeleteWorkspace(workspaceId)
  local deleteWorkspace = self.blockRefs.deleteWorkspace
  if not deleteWorkspace then
    return
  end
  GetInst("MiniUIManager"):CloseUI("BlockRefsAutoGen")
  deleteWorkspace[workspaceId] = nil
end

function BlockRefsMgr:OnCopyWorkspace(workspaceCfg)
  GetInst("MiniUIManager"):CloseUI("BlockRefsAutoGen")
  self.inRebuild = 1
  self.refKeyRefill = {}
  self.allBlocks = {}
  self:RebuildWorkspaceBlockRefs(workspaceCfg)
  self:RefillKey()
  self.inRebuild = nil
  self.refKeyRefill = nil
  self.allBlocks = nil
end

function BlockRefsMgr:Save()
  if self.owid == nil or self.inRebuild then
    return
  end
  local dir = "data/w" .. self.owid .. "/visualcode/"
  if not GetInst("UgcFileSystem"):IsDirExisted(dir) then
    GetInst("UgcFileSystem"):MakeDir(dir)
  end
  local json = GetInst("UgcFileSystem"):Table2Json(self.blockRefs)
  if json and json ~= "" then
    GetInst("VCBlockMgr"):SaveFile(self:GetFilePath(), json)
  end
end

function BlockRefsMgr:Load()
  if self.owid == nil or self.inRebuild then
    return
  end
  local json = GetInst("VCBlockMgr"):ReadFile(self:GetFilePath())
  local loadTable = GetInst("UgcFileSystem"):Json2Table(json)
  if loadTable and type(loadTable) == "table" and next(loadTable) then
    self.blockRefs = loadTable
  end
end

function BlockRefsMgr:GetFilePath()
  if not self.owid then
    return ""
  end
  return "data/w" .. self.owid .. "/visualcode/blockRefs.db"
end

function BlockRefsMgr:RebuildWorkspaceBlockRefs(workspace)
  local allBlocks = {}
  
  function GetBlocks(block)
    if not block.id then
      return
    end
    allBlocks[block.id] = block
    self.allBlocks[block.id] = {}
    self.allBlocks[block.id].block = block
    self.allBlocks[block.id].workspaceInfo = self:GetWorkspaceInfo(block.id, workspace.id)
    if block.messages then
      for _, _message in ipairs(block.messages) do
        if _message.args then
          for _, _arg in ipairs(_message.args) do
            GetBlocks(_arg)
          end
        end
      end
    end
    if block.nextBlock then
      GetBlocks(block.nextBlock)
    end
    if block.children then
      for branch, list in pairs(block.children) do
        if branch and list then
          for i = 1, #list do
            GetBlocks(list[i].block)
          end
        end
      end
    end
  end
  
  local topBlockDB = workspace.topBlockDB
  for _, _topBlock in ipairs(topBlockDB) do
    GetBlocks(_topBlock)
  end
  for _id, _block in pairs(allBlocks) do
    if GetInst("VCBlockMgr"):IsFunctionDefType(_block) then
      self:OnCreateFuncDefBlock(workspace.id, _block)
    elseif GetInst("VCBlockMgr"):IsFuncCallType(_block) then
      self:OnCreateFuncCallBlock(workspace.id, _block)
    elseif _block.paramid == 1090 and _block.parentId ~= nil and self:IsBloadCastRef(_block.parentId) then
      self:refSetValue(self.blockRefs.bloadcastRefs, _block.value, _block.parentId, workspace.id, nil)
    elseif _block.paramid == 1038 and _block.parentId ~= nil and self:IsTriggerActive(_block.parentId) then
      self:refSetValue(self.blockRefs.triggerActiveRefs, _block.value, _block.parentId, workspace.id, nil)
    end
  end
end

function BlockRefsMgr:RebuildVCBlockRefs(actorList)
  local uin = AccountManager:getUin()
  local actorMgr = GetInst("VCActorMgr")
  if not actorMgr:EnterWorld(self.owid, uin) then
    return false
  end
  local novisibleWorkspace = self.blockRefs.novisibleWorkspace
  for i = 1, #actorList do
    local info = actorList[i]
    if info.workspaces then
      local actor = actorMgr:SelectActor(info.rootdir, info.actorid, info.sstype)
      if actor then
        for j = 1, #info.workspaces do
          actor:SelectWorkspace(info.workspaces[j])
          local workspace = GetInst("VCWorkSpaceMgr").MainWorkspace:ToTable()
          self:RebuildWorkspaceBlockRefs(workspace)
        end
        actor.lastWorkSpaceId = nil
        local briefList = actor.workspaceBriefList
        for _, _brief in ipairs(briefList) do
          if not _brief.visible then
            novisibleWorkspace[_brief.id] = _brief.uin
          end
        end
      end
    end
  end
  actorMgr:ExitSelect()
  actorMgr:LeaveWorld()
end

function BlockRefsMgr:ReBuildGameVCBlockRefs()
  local dirpath = "data/w" .. tostring(self.owid) .. "/visualcode/actor/"
  local findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  local actorlist = {}
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local path = dirpath .. dirname .. "/workspace/"
      local actor = {}
      actor.actorid = dirname
      actor.rootdir = ""
      actor.workspaces = {}
      local dirlist = ScriptSupportCtrl:findFromDir(path)
      if dirlist then
        for _, finddirinfo in ipairs(dirlist) do
          if finddirinfo.isdir then
            local sstype = ScriptSupportSetting:nameToType(dirname)
            actor.sstype = sstype
            table.insert(actor.workspaces, finddirinfo.name)
          end
        end
      end
      if #actor.workspaces > 0 then
        table.insert(actorlist, actor)
      end
    end
  end
  if 0 < #actorlist then
    self:RebuildVCBlockRefs(actorlist)
  end
end

function BlockRefsMgr:ReBuildUIVCBlockRefs()
  local dirpath = "data/w" .. tostring(self.owid) .. "/customui/userdefault/"
  local findlist = ScriptSupportCtrl:findFromDir(dirpath)
  if not findlist then
    return
  end
  local actorlist = {}
  for _, findinfo in ipairs(findlist) do
    if findinfo.isdir then
      local dirname = findinfo.name
      local vcdirname = "coustomui_coustomuiid_" .. dirname .. "_type_2"
      local path = dirpath .. dirname .. "/visualcode/actor/" .. vcdirname .. "/workspace/"
      local actor = {}
      actor.actorid = vcdirname
      actor.rootdir = "customui/userdefault/" .. dirname
      actor.workspaces = {}
      local dirlist = ScriptSupportCtrl:findFromDir(path)
      if dirlist then
        for _, finddirinfo in ipairs(dirlist) do
          if finddirinfo.isdir then
            local sstype = ScriptSupportSetting:nameToType(vcdirname)
            if not sstype.require then
              sstype.require = {}
            end
            sstype.require.coustomuiid = dirname
            actor.sstype = sstype
            table.insert(actor.workspaces, finddirinfo.name)
          end
        end
      end
      if #actor.workspaces > 0 then
        table.insert(actorlist, actor)
      end
    end
  end
  if 0 < #actorlist then
    self:RebuildVCBlockRefs(actorlist)
  end
end

function BlockRefsMgr:RefillRefsKey(refs)
  local refKeyRefill = self.refKeyRefill
  for k, _ in pairs(refKeyRefill) do
    for _id, _refTab in pairs(refs) do
      if _id == k and self.allBlocks[_id] then
        refs[_id].key_workspace_info = self:CopyWorkspaceInfo(self.allBlocks[_id].workspaceInfo)
      end
    end
  end
end

function BlockRefsMgr:RefillKey()
  if next(self.refKeyRefill) == nil then
    return
  end
  self:RefillRefsKey(self.blockRefs.triggerActiveRefs)
end

function BlockRefsMgr:ReBuild()
  if not self.owid then
    return
  end
  self.inRebuild = 1
  self.refKeyRefill = {}
  self.allBlocks = {}
  self:ReBuildGameVCBlockRefs()
  self:ReBuildUIVCBlockRefs()
  self:RefillKey()
  self.inRebuild = nil
  self.refKeyRefill = nil
  self.allBlocks = nil
  self:Save()
end
