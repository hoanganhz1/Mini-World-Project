local instance
local VisualCodeCreater = Class("VisualCodeCreater")

function VisualCodeCreater:GetInst()
  if instance == nil then
    instance = ClassList.VisualCodeCreater.instance()
  end
  return instance
end

function VisualCodeCreater:Init()
  self._miniMG = GetInst("MiniUIManager")
  self._dataManager = GetInst("VisualCodeDataManager")
  self.blocks = {}
  self.blockCount = 0
end

function VisualCodeCreater:ResetBlockCount()
  self.blockCount = 0
end

function VisualCodeCreater:GetCustomVarBlockCfg(varId, checkType, isPrivate, name)
  local templetCfg = GetInst("VisualCodeSelectorVarlibData"):GetTempletCfg(checkType)
  if templetCfg then
    local cfgID
    if isPrivate then
      if name then
        cfgID = templetCfg.pTemplet
      else
        cfgID = VisualCodeDef.blockUIDef.PRIVATE_TEMPLET_ID
      end
    else
      cfgID = templetCfg.templet
    end
    if cfgID and cfgID ~= 0 then
      local cfg = GetInst("VCBlockCfgMgr"):GetBlocDataByID(cfgID)
      if cfg then
        cfg = UgcDeepCopy(cfg)
        if isPrivate and name then
          cfg.BlockName = name
          cfg.messages[1].args[2].innerBlock = self:GetCustomVarBlockCfg(varId, checkType, isPrivate, nil)
          cfg.tempVarId = varId
        else
          cfg.value = varId
          cfg.valueType = VisualCodeDef.ParamType.Variable
        end
        return cfg
      end
    end
  end
end

function VisualCodeCreater:CreateTemplateBlock(parentUINode, cfg, baseCfg)
  local uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(cfg)
  local luaNode = GetInst("VisualCodeCreater"):CreateNodeByParam(parentUINode, uiCfg, true)
  if luaNode then
    luaNode:SetBaseCfg(baseCfg or cfg)
    luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.touchCopy, true)
    luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.isTemplete, true)
  end
  return luaNode
end

function VisualCodeCreater:CreateNodePreview(parentUINode, cfg, previewData)
  local uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(cfg)
  local luaNode = self:CreateNodeByParam(parentUINode, uiCfg, false, false, previewData)
  return luaNode
end

function VisualCodeCreater:CreateNode(parentUINode, cfg, optId, isNew)
  if cfg then
    local setName = cfg.UISetName
    cfg.UISetName = nil
    if not setName and cfg.extraParam then
      setName = cfg.extraParam[VisualCodeDef.ExtraParamKey.Name]
    end
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local block
    if cfg.blockType == VSBlockType.TriggerBlock then
      block = MainWorkspace:CreateTriggerBlock(cfg, optId, setName)
    else
      block = MainWorkspace:CreateTopBlock(cfg, optId, setName)
    end
    if cfg.blockType == VSBlockType.Function then
      GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.REFRESH_FUNCTION_LIST)
    end
    if block then
      local tab = block:ToTable()
      local uiCfg = self._dataManager:ChangeBlockCfg(tab)
      if uiCfg then
        return self:CreateNodeByParam(parentUINode, uiCfg, false, isNew), tab
      end
    end
  end
end

function VisualCodeCreater:CreateNodeByParam(parentNode, cfg, isTemplate, isNew, previewData)
  local data = {
    cfg = cfg,
    isTemplate = isTemplate,
    isNew = isNew,
    previewData = previewData,
    parentNode = parentNode
  }
  if cfg.com == VisualCodeDef.COM.BLOCK then
    local block
    if isTemplate == true and cfg.blockName then
      cfg.params = self:CreateNameMsg(cfg.blockName)
    end
    if cfg.type == VSBlockType.Condition or cfg.type == VSBlockType.ConditionElse then
      block = ClassList.VisualCodeBranchBlock.new(data)
    elseif cfg.type == VSBlockType.TriggerBlock then
      block = ClassList.VisualCodeTriggerBlock.new(data)
    elseif cfg.type == VSBlockType.CustomVar then
      block = ClassList.VisualCodeCustomVarBlock.new(data)
    elseif cfg.type == VSBlockType.Function then
      block = ClassList.VisualCodeBlockFunction.new(data)
    else
      block = ClassList.VisualCodeBlock.new(data)
    end
    if isTemplate == 1 then
      block:RemoveBlockName()
    elseif isTemplate then
      block:RemoveBlockName()
    elseif previewData then
      block:HideBlockName()
    else
      self:WaitWhenSpaceInit()
      self:AddBlock(block)
    end
    return block
  elseif cfg.com == VisualCodeDef.COM.FIELD then
    local ret
    if cfg.type == VCFieldType.Label then
      ret = ClassList.VisualCodeField.new(data)
    elseif cfg.type == VCFieldType.LabelValue or cfg.type == VCFieldType.LabelBoolean then
      ret = ClassList.VisualCodeFieldFnParam.new(data)
    elseif cfg.type == VCFieldType.DropDown then
      ret = ClassList.VisualCodeDropDown.new(data)
    end
    if not previewData then
      self:AddBlock(ret)
    end
    return ret
  elseif cfg.com == VisualCodeDef.COM.INPUT then
    local input
    if cfg.type == VCInputType.InputValue then
      input = ClassList.VisualCodeInputDropDown.new(data)
    elseif cfg.type == VCInputType.InputVec3 then
      input = ClassList.VisualCodeInputVec3.new(data)
    elseif cfg.type == VCInputType.InputDropDown then
      input = ClassList.VisualCodeInputDropDown.new(data)
    elseif cfg.type == VCInputType.InputColor then
      input = ClassList.VisualCodeInputColor.new(data)
    end
    if not previewData then
      self:AddBlock(input)
    end
    return input
  end
end

function VisualCodeCreater:CreateNameMsg(name)
  local params = {}
  params[1] = {}
  local param = {}
  param.com = VisualCodeDef.COM.FIELD
  param.type = VCFieldType.Label
  param.value = name
  params[1][1] = param
  return params
end

function VisualCodeCreater:CreateBaseCfgNameMsg(name)
  return {
    {
      msg = name,
      args = {}
    }
  }
end

function VisualCodeCreater:AddBlock(block)
  self.blockCount = self.blockCount + 1
  if block then
    local id = block:GetId()
    if id ~= 0 and id ~= nil then
      self.blocks[id] = block
    end
  end
end

function VisualCodeCreater:RemoveBlock(blockId)
  if self.blocks[blockId] then
    self.blocks[blockId]:SetIsValid(false)
  end
  self.blocks[blockId] = nil
end

function VisualCodeCreater:Clear()
  self.blocks = {}
  self.blockCount = 0
end

function VisualCodeCreater:WaitWhenSpaceInit()
  if not GetInst("VisualCodeInterface"):GetWorkSpaceInit() and threadpool.running and self.blockCount > 150 then
    self.sleepTime = self.sleepTime or 0
    self.sleepTime = self.sleepTime + 1
    threadpool:wait(0)
    self.blockCount = 0
  end
end

function VisualCodeCreater:GetLuaNode(nodeId)
  local retNode = self.blocks[nodeId]
  return retNode
end

function VisualCodeCreater:GetVarBlock(varId)
  local list = {}
  for _, value in pairs(self.blocks) do
    if value:GetBlockType() == VSBlockType.CustomVar and value:GetVarID() == varId then
      table.insert(list, value)
    end
  end
  return list
end

function VisualCodeCreater:Load(data)
end
