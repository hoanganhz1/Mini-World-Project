local VCWorkSpaceMgr = ClassEx("VCWorkSpaceMgr")
local instance

function VCWorkSpaceMgr:GetInst()
  if instance == nil then
    instance = ClassList.VCWorkSpaceMgr.instance()
  end
  return instance
end

function VCWorkSpaceMgr:Init(param)
  self.FlyoutWorkspace = nil
  self.MainWorkspace = nil
  self.ToolBoxCfg = {}
  self.curParam = nil
  self:InitFlyoutWorkspace()
  self:InitMainWorkspace()
  self:RegisterEvent()
end

function VCWorkSpaceMgr:OnAttachWorkspace(param)
  self.curParam = param
  self.MainWorkspace:LoadFromTable(param.workspacecfg)
end

function VCWorkSpaceMgr:OnDetachedWorkspace(bNotSave)
  GetInst("CommentsCreator"):Clear()
  if not bNotSave then
    self:SaveMainWorkspace()
    self:MainWorkspaceGenCode()
  end
  self.curParam = nil
  self.MainWorkspace:ReleaseBlockDB()
end

function VCWorkSpaceMgr:SaveMainWorkspace()
  if self.curParam and self.curParam.wsPath and self.MainWorkspace.id == self.curParam.id then
    self:SaveWorkspace(self.curParam.wsPath, self.MainWorkspace:ToTable())
    return true
  end
  return false
end

function VCWorkSpaceMgr:SaveWorkspace(path, workspaceCfg)
  if path and workspaceCfg then
    local json = GetInst("UgcFileSystem"):Table2Json(workspaceCfg)
    if json and json ~= "" then
      GetInst("VCBlockMgr"):SaveFile(path, json)
      self:ReportWorkSpaceString(workspaceCfg)
      GetInst("BlockRefsMgr"):Save()
      local authInfo = GetInst("Triggers2BlocksMgr"):WalkString(workspaceCfg, 1046, 2)
      if authInfo and next(authInfo) then
        SSMgrAssets:OnSaveAudioInfo(workspaceCfg.id, authInfo)
      end
    end
    return true
  end
  return false
end

function VCWorkSpaceMgr:MainWorkspaceGenCode()
  if self.curParam and self.curParam.wsCodePath and self.MainWorkspace.id == self.curParam.id then
    self.MainWorkspace:SetSSType(self.curParam.sstype)
    local code, TranslateStringMap = self.MainWorkspace:ToCode()
    if code and code ~= "" then
      if ScriptSupportCtrl:getEncryptionFlag() then
        code = ScriptSupportCtrl:encrypt(code)
      end
      GetInst("UgcFileSystem"):SaveFile(self.curParam.wsCodePath, code)
      if TranslateStringMap then
        local json = GetInst("UgcFileSystem"):Table2Json(TranslateStringMap)
        GetInst("VCBlockMgr"):SaveFile(self.curParam.wsTranslatePath, json)
      end
    end
    local debugcode = self.MainWorkspace:ToDebugCode()
    if debugcode and debugcode ~= "" then
      if ScriptSupportCtrl:getEncryptionFlag() then
        debugcode = ScriptSupportCtrl:encrypt(debugcode)
      end
      local path = self.curParam.wsCodePath
      path = string.gsub(path, "script.lua", "script_debug.lua")
      GetInst("UgcFileSystem"):SaveFile(path, debugcode)
    end
    return code
  end
  return nil
end

function VCWorkSpaceMgr:DeleteMainWorkspaceBlocks(idList, flag)
  if not idList or not self.MainWorkspace then
    return false
  end
  for i = 1, #idList do
    local block = self.MainWorkspace:GetBlockById(idList[i])
    self.MainWorkspace:DeleteBlock(block, flag)
  end
  return true
end

function VCWorkSpaceMgr:InitFlyoutWorkspace()
  self.FlyoutWorkspace = self:NewWorkspace()
  self.ToolBoxCfg = GetInst("VCBlockCfgMgr"):GetToolBoxList()
end

function VCWorkSpaceMgr:InitMainWorkspace()
  self.MainWorkspace = self:NewWorkspace()
end

function VCWorkSpaceMgr:GetFlyoutWorkspace()
  return self.FlyoutWorkspace
end

function VCWorkSpaceMgr:GetMainWorkspace()
  return self.MainWorkspace
end

function VCWorkSpaceMgr:NewWorkspace(optid)
  local param = {}
  local workspace = ClassList.VCWorkSpace.new(param)
  workspace.id = optid and optid or VCGenUUIDString()
  return workspace
end

function VCWorkSpaceMgr:NewWorkspaceCfg(optid)
  local cfg = {}
  cfg.id = optid and optid or VCGenUUIDWorkspace()
  cfg.createTime = os.time()
  cfg.modifyTime = cfg.createTime
  return cfg
end

function VCWorkSpaceMgr:Load()
end

function VCWorkSpaceMgr:CopyWorkspaceCfg(srcWorkspace, desWorkspaceId)
  local desCfg = UgcDeepCopy(srcWorkspace)
  local idmap = {}
  desCfg.id = desWorkspaceId
  
  local function GetId(srcId)
    if not srcId then
      return nil
    end
    if not idmap[srcId] then
      idmap[srcId] = VCGenUUIDString()
    end
    return idmap[srcId]
  end
  
  local function ReplaceId(block)
    if not GetInst("VCBlockMgr"):IsFuncCallStatement(block) then
      block.referId = GetId(block.referId)
    end
    block.id = GetId(block.id)
    if block.messages then
      for i = 1, #block.messages do
        if block.messages[i].args then
          for j = 1, #block.messages[i].args do
            block.messages[i].args[j].parentId = block.id
            ReplaceId(block.messages[i].args[j])
          end
        end
      end
    end
    if block.nextBlock then
      ReplaceId(block.nextBlock)
    elseif block.innerBlock then
      ReplaceId(block.innerBlock)
    elseif block.children then
      if block.children.event then
        for _, value in ipairs(block.children.event) do
          if value.block then
            value.block.parentId = block.id
            ReplaceId(value.block)
          end
        end
      end
      if block.children.condition then
        for _, value in ipairs(block.children.condition) do
          if value.block then
            value.block.parentId = block.id
            ReplaceId(value.block)
          end
        end
      end
      if block.children.action then
        for _, value in ipairs(block.children.action) do
          if value.block then
            value.block.parentId = block.id
            ReplaceId(value.block)
          end
        end
      end
    end
    GetInst("VCBlockEventSys"):Trigger(VCBlockEventDefine.AfterTopBlockCreated, {block = block, workspaceId = desWorkspaceId})
  end
  
  if desCfg.commentsArray then
    for i = 1, #desCfg.commentsArray do
      desCfg.commentsArray[i].id = VCGenUUIDString()
    end
  end
  if desCfg.topBlockDB then
    local functionDef = {}
    for id, block in pairs(desCfg.topBlockDB) do
      if block.type == VCSpecialType.Function then
        table.insert(functionDef, id)
      elseif id and block then
        ReplaceId(block)
      end
    end
    for i = #functionDef, 1, -1 do
      table.remove(desCfg.topBlockDB, functionDef[i])
    end
  end
  return desCfg
end

function VCWorkSpaceMgr:ToolBoxAddMod(modCfg)
  if not modCfg then
    return false
  end
  table.insert(self.ToolBoxCfg, modCfg)
  return true
end

function VCWorkSpaceMgr:ToolBoxRemoveMod(category)
  for i = 1, #self.ToolBoxCfg do
    if self.ToolBoxCfg[i].category == category then
      table.remove(self.ToolBoxCfg, i)
      break
    end
  end
  return self.ToolBoxCfg
end

function VCWorkSpaceMgr:TestConstrucMainWorkspace()
  local testTopBlock = {
    type = "EventClickBlock",
    name = "EVENT",
    eventName = "Player.ClickBlock",
    preStatement = "Null",
    nextStatement = "Input",
    blockType = VSBlockType.Event,
    messages = {
      {
        msg = "\228\187\187\230\132\143\231\142\169\229\174\182\231\130\185\229\135\187\230\150\185\229\157\151"
      }
    }
  }
  local firstBlock = testTopBlock
  for i = 1, 300 do
    local nextBlock = {
      type = "ActonSetHours",
      name = "ACTION",
      actionName = "World:setHours",
      blockType = VSBlockType.Action,
      messages = {
        {
          msg = "\232\174\190\231\189\174\230\151\182\233\151\180\228\184\186 %1",
          args = {
            {
              type = "input_value",
              name = "HOUR",
              check = VCValueType.Number,
              value = 0
            }
          }
        }
      }
    }
    firstBlock.nextBlock = nextBlock
    firstBlock = nextBlock
  end
  local testMainTopBlockList = {}
  testMainTopBlockList[1] = testTopBlock
  return testMainTopBlockList
end

function VCWorkSpaceMgr:TestLoadTopBlock()
  print("TestLoadFlyoutTopBlock:1")
  print("TestLoadFlyoutTopBlock:2")
end

function VCWorkSpaceMgr:TestMainWorkspaceFromJson()
  local mainworkspaceJson = GetInst("VCBlockMgr"):ReadFile("data/MainWorkspace.json")
  self.MainWorkspace:LoadFromJson(mainworkspaceJson)
end

function VCWorkSpaceMgr:RegisterEvent()
  GetInst("VCBlockEventSys"):Register(VCBlockEventDefine.AfterTopBlockCreated, "workspacemgr", function(data)
    self:OnTopBlockCreated(data)
  end)
  GetInst("VCBlockEventSys"):Register(VCBlockEventDefine.BeforeUnPlugStack, "workspacemgr", function(data)
    self:OnUnPlugStack(data)
  end)
  GetInst("VCBlockEventSys"):Register(VCBlockEventDefine.AfterPlugStack, "workspacemgr", function(data)
    self:OnPlugStack(data)
  end)
  GetInst("VCBlockEventSys"):Register(VCBlockEventDefine.BeforeBlockDeleted, "workspacemgr", function(data)
    self:OnBlockDeleted(data)
  end)
  GetInst("VCBlockEventSys"):Register(VCBlockEventDefine.BlockSetValue, "workspacemgr", function(data)
    self:OnBlockSetValue(data)
  end)
  GetInst("VCBlockEventSys"):Register(VCBlockEventDefine.BlockSetSwitch, "workspacemgr", function(data)
    self:OnBlockSetSwitch(data)
  end)
  GetInst("VCBlockEventSys"):Register(VCBlockEventDefine.PlugToTrigger, "workspacemgr", function(data)
    self:OnPlugToTrigger(data)
  end)
end

function VCWorkSpaceMgr:OnUnPlugStack(data)
  local blockcfg = data.block
  local toBlockCfg = data.toBlock
  local workspaceId = data.workspaceId
  local triggerBlockId = data.triggerBlockId
  if GetInst("VCBlockMgr"):IsReturnStatement(blockcfg) then
    local root = blockcfg:GetRootBlock()
    if GetInst("VCBlockMgr"):IsFunctionDefType(root) then
      local aaa = 0
    end
  else
    if GetInst("VCBlockMgr"):IsEventType(blockcfg) and VCIsTriggerBlock(toBlockCfg) then
      GetInst("VCFunctionMgr"):OnFuncDefSetSwitch(workspaceId, blockcfg.id, toBlockCfg.id, false)
    else
    end
  end
end

function VCWorkSpaceMgr:OnPlugStack(data)
  local blockcfg = data.block
  local toBlockCfg = data.toBlock
  local workspaceId = data.workspaceId
  if GetInst("VCBlockMgr"):IsReturnStatement(blockcfg) then
    local root = blockcfg:GetRootBlock()
    local aaa = GetInst("VCBlockMgr"):IsFunctionDefType(root) and 0
  else
  end
end

function VCWorkSpaceMgr:OnPlugToTrigger(data)
  local blockcfg = data.block
  local toBlockCfg = data.toBlock
  local workspaceId = data.workspaceId
  local isPlug = data.isPlug
  if GetInst("VCBlockMgr"):IsEventType(blockcfg) and VCIsTriggerBlock(toBlockCfg) then
    GetInst("VCTriggerMgr"):OnEventPlugToTrigger(workspaceId, blockcfg.id, toBlockCfg.id, isPlug)
  end
end

function VCWorkSpaceMgr:OnTopBlockCreated(data)
  local blockcfg = data.block
  local workspaceId = data.workspaceId
  if GetInst("VCBlockMgr"):IsFunctionDefType(blockcfg) then
    GetInst("VCFunctionMgr"):OnCreateFuncDefBlock(workspaceId, blockcfg)
    GetInst("BlockRefsMgr"):OnCreateFuncDefBlock(workspaceId, blockcfg)
  elseif GetInst("VCBlockMgr"):IsFuncCallType(blockcfg) then
    GetInst("VCFunctionMgr"):OnCreateFuncCallBlock(workspaceId, blockcfg)
    GetInst("BlockRefsMgr"):OnCreateFuncCallBlock(workspaceId, blockcfg)
  elseif VCIsTriggerBlock(blockcfg) or GetInst("VCBlockMgr"):IsEventType(blockcfg) then
    GetInst("VCTriggerMgr"):OnCreateTriggerBlock(workspaceId, blockcfg)
  elseif VCIsCustomVariable(blockcfg) then
    GetInst("VCVariableMgr"):OnCreateVarBlock(workspaceId, blockcfg)
  end
end

function VCWorkSpaceMgr:OnBlockDeleted(data)
  local blockcfg = data.block
  local workspaceId = data.workspaceId
  if GetInst("VCBlockMgr"):IsFunctionDefType(blockcfg) then
    GetInst("VCFunctionMgr"):OnDeleteFuncDefBlock(workspaceId, blockcfg)
  elseif GetInst("VCBlockMgr"):IsFuncCallType(blockcfg) then
    GetInst("VCFunctionMgr"):OnDeleteFuncCallBlock(workspaceId, blockcfg)
  elseif GetInst("VCBlockMgr"):IsFuncCallType(blockcfg) then
  elseif VCIsTriggerBlock(blockcfg) or GetInst("VCBlockMgr"):IsEventType(blockcfg) then
    GetInst("VCTriggerMgr"):OnDeleteTriggerBlock(workspaceId, blockcfg)
  elseif GetInst("VCTriggerMgr"):IsTriggerReferBlockExisted(workspaceId, blockcfg.id) then
    GetInst("VCTriggerMgr"):OnDeleteTriggerReferBlock(workspaceId, blockcfg)
  elseif VCIsCustomVariable(blockcfg) then
    GetInst("VCVariableMgr"):OnDeleteVarBlock(workspaceId, blockcfg)
  elseif GetInst("VCCustomMsgMgr"):IsMsgReferBlock(workspaceId, blockcfg.id) then
    GetInst("VCCustomMsgMgr"):OnDeleteMsgReferBlock(workspaceId, blockcfg.id)
  end
  GetInst("BlockRefsMgr"):OnDeleteBlock(workspaceId, blockcfg)
end

function VCWorkSpaceMgr:OnBlockSetValue(data)
  local blockcfg = data.block
  local workspaceId = data.workspaceId
  local value = data.value
  if VCIsTriggerArgBlock(blockcfg) then
    GetInst("VCTriggerMgr"):OnArgSetValue(workspaceId, blockcfg.parentId, blockcfg.id, value)
  elseif VCIsCustomMsgArgBlock(blockcfg) then
    GetInst("VCCustomMsgMgr"):OnArgSetValue(workspaceId, blockcfg.parentId, blockcfg.id, value)
  end
end

function VCWorkSpaceMgr:OnBlockSetSwitch(data)
  local blockcfg = data.block
  local workspaceId = data.workspaceId
  local switch = data.switch
  if GetInst("VCBlockMgr"):IsFunctionDefType(blockcfg) then
    GetInst("VCFunctionMgr"):OnFuncDefSetSwitch(workspaceId, blockcfg, switch)
  end
end

function VCWorkSpaceMgr:ReportWorkSpaceString(workspaceCfg)
  local workstrs = GetInst("Triggers2BlocksMgr"):WalkString(workspaceCfg, 1010, 1)
  for i = 1, #workstrs do
    local key = "SCRATCH:" .. workspaceCfg.id .. "?" .. i
    scriptsupport.ss_report_string(key, workstrs[i])
  end
end

function VCWorkSpaceMgr:ClearWorkSpaceString(workspaceid)
  local key = "SCRATCH:" .. workspaceid
  WorldStringManager:removeSimilarString(20, key)
end
