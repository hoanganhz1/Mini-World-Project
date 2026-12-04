local instance
local VisualCodeDataManager = Class("VisualCodeDataManager")
local VisualCodeApiProxy = _G.VisualCodeApiProxy

function VisualCodeDataManager:GetInst()
  if instance == nil then
    instance = ClassList.VisualCodeDataManager.instance()
  end
  return instance
end

function VisualCodeDataManager:Init()
  self.enumTypeList = {}
  self.enumIdList = {}
  self.define = {}
  self.define.toolSortDef = {
    {
      name = GetS(13012),
      category = "Event",
      color = cc.c3b(11, 165, 232),
      strokeColor = cc.c3b(9, 132, 186),
      blocklist = {},
      uiWidth = 370
    },
    {
      name = GetS(13013),
      category = "Control",
      color = cc.c3b(114, 191, 79),
      strokeColor = cc.c3b(85, 135, 62),
      blocklist = {},
      uiWidth = 330
    },
    {
      name = GetS(13014),
      category = "Action",
      color = cc.c3b(60, 131, 237),
      strokeColor = cc.c3b(42, 93, 168),
      blocklist = {},
      uiWidth = 350
    },
    {
      name = GetS(300151),
      category = "Math",
      color = cc.c3b(9, 191, 187),
      strokeColor = cc.c3b(7, 153, 150),
      blocklist = {},
      uiWidth = 330
    },
    {
      name = GetS(588),
      category = "Math",
      color = cc.c3b(226, 168, 66),
      strokeColor = cc.c3b(175, 130, 50),
      blocklist = {},
      uiWidth = 330
    },
    {
      name = GetS(15452),
      category = "Math",
      color = cc.c3b(236, 129, 7),
      strokeColor = cc.c3b(194, 98, 85),
      blocklist = {},
      uiWidth = 300
    },
    {
      name = GetS(4544),
      category = "Custom",
      color = cc.c3b(234, 130, 223),
      strokeColor = cc.c3b(187, 104, 178),
      blocklist = {},
      uiWidth = 300
    }
  }
  self.define.operateType = {BT_Trigger = 1, BT_CodeBlock = 2}
  self:InitBlockData()
end

function VisualCodeDataManager:ClearUp()
end

function VisualCodeDataManager:MakeCfg(MainWorkspace)
  local mainTopBlockDB = MainWorkspace and MainWorkspace:GetTopBlockDB() or {}
  local blocks = {}
  for key, value in pairs(mainTopBlockDB) do
    local data = self:ChangeBlockCfg(value)
    blocks[key] = data
  end
  return blocks
end

function VisualCodeDataManager:ChangeBlockCfg(cfg)
  if not cfg then
    return
  end
  local blockCfg = {}
  blockCfg.id = cfg.id
  blockCfg.ID = cfg.ID
  blockCfg.name = cfg.name
  blockCfg.type = cfg.blockType
  blockCfg.referId = cfg.referId
  blockCfg.blockName = cfg.BlockName
  blockCfg.icon = cfg.Icon
  blockCfg.menuType = cfg.Type
  blockCfg.output = cfg.output
  blockCfg.LeftRightSign = cfg.LeftRightSign
  blockCfg.eventArgName = blockCfg.eventArgName
  blockCfg.x = cfg.x
  blockCfg.y = cfg.y
  blockCfg.value = cfg.value
  blockCfg.valueType = cfg.valueType
  blockCfg.extraName = cfg.ExtraName
  blockCfg.switch = cfg.switch
  blockCfg.TranParam = cfg.TranParam
  blockCfg.HeightPx = cfg.HeightPx
  blockCfg.invalid = cfg.invalid
  blockCfg.extraParam = cfg.extraParam
  blockCfg.comments = cfg.comments
  if cfg.tempVarId then
    blockCfg.tempVarId = cfg.tempVarId
  end
  blockCfg.com = VisualCodeDef.COM.BLOCK
  blockCfg.nextBlock = self:ChangeBlockCfg(cfg.nextBlock)
  if cfg.blockType == VSBlockType.Condition or cfg.blockType == VSBlockType.ConditionElse then
    blockCfg.params = self:ChangeBranchMsg(cfg.messages)
  elseif cfg.blockType == VSBlockType.TriggerBlock then
    blockCfg.children = self:ChangeTriggerBlockChildren(cfg.children)
  else
    blockCfg.params = self:ChangeNormalMsg(cfg.messages)
  end
  if cfg.arrange then
    blockCfg.arrange = {
      x = cfg.arrange.x,
      y = cfg.arrange.y
    }
  end
  return blockCfg
end

function VisualCodeDataManager:ChangeParamType(type)
  if type == VCFieldType.Label or type == VCFieldType.LabelValue or type == VCFieldType.LabelBoolean or type == VCFieldType.DropDown then
    return VisualCodeDef.COM.FIELD, type
  end
  return VisualCodeDef.COM.INPUT, type
end

function VisualCodeDataManager:DealMsg(msg)
  local argsInfo = VCParseMsgToken(msg.msg)
  local params = {}
  if argsInfo then
    for i = 1, #argsInfo do
      local param = {}
      if type(argsInfo[i]) == "number" and msg.args then
        local info = msg.args[argsInfo[i]]
        if info then
          param.id = info.id
          param.com, param.type = self:ChangeParamType(info.type)
          param.paramid = info.paramid
          param.valuetype = info.valuetype
          param.leftorright = info.leftorright
          param.check = info.check
          param.enumid = info.enumid
          param.name = info.name
          param.eventArgName = info.eventArgName
          param.output = info.output
          param.checktype = info.checktype
          param.referId = info.referId
          if info.innerBlock then
            param.innerBlock = self:ChangeBlockCfg(info.innerBlock)
          end
          param.value = info.value
          if info.type == VCInputType.InputVec3 and info.messages then
            param.params = self:ChangeNormalMsg(info.messages)
          end
        end
      else
        param.com = VisualCodeDef.COM.FIELD
        param.type = VCFieldType.Label
        param.value = argsInfo[i]
      end
      table.insert(params, param)
    end
  end
  return params
end

function VisualCodeDataManager:ChangeNormalMsg(messages)
  local params = {}
  if not messages then
    return params
  end
  for i = 1, #messages do
    local tb = self:DealMsg(messages[i])
    if tb then
      table.insert(params, tb)
    end
  end
  return params
end

function VisualCodeDataManager:ChangeBranchMsg(messages)
  local params = {}
  if not messages then
    return params
  end
  local num = math.ceil(#messages / 2)
  for i = 1, num do
    local data = {}
    data.param = {}
    local line = i * 2 - 1
    local tb = self:DealMsg(messages[line])
    if messages[line + 1] then
      data.childParentId = messages[line + 1].args[1].id
      if messages[line + 1].args and messages[line + 1].args[1] and messages[line + 1].args[1].nextBlock then
        data.child = self:ChangeBlockCfg(messages[line + 1].args[1].nextBlock)
      end
    end
    if tb then
      table.insert(data.param, tb)
    end
    table.insert(params, data)
  end
  return params
end

function VisualCodeDataManager:ChangeTriggerBlockChildren(children)
  local childrenData = {}
  if not children then
    return childrenData
  end
  if children.event then
    childrenData.event = {}
    for i = 1, #children.event do
      local tb = {}
      tb.block = self:ChangeBlockCfg(children.event[i].block)
      tb.activate = children.event[i].activate
      if tb.activate == nil then
        tb.activate = true
      end
      table.insert(childrenData.event, tb)
    end
  end
  if children.condition then
    childrenData.condition = {}
    for i = 1, #children.condition do
      local tb = {}
      tb.block = self:ChangeBlockCfg(children.condition[i].block)
      tb.activate = children.condition[i].activate
      if tb.activate == nil then
        tb.activate = true
      end
      table.insert(childrenData.condition, tb)
    end
  end
  if children.action then
    childrenData.action = {}
    for i = 1, #children.action do
      local tb = {}
      tb.block = self:ChangeBlockCfg(children.action[i].block)
      tb.activate = children.action[i].activate
      if tb.activate == nil then
        tb.activate = true
      end
      table.insert(childrenData.action, tb)
    end
  end
  return childrenData
end

function VisualCodeDataManager:ChangeCfgDefBeforeCreate(blockCfg, workSpaceId)
  if not blockCfg then
    return
  end
  self:SyncFunctionCfg(blockCfg)
  if self:DeleteNoDeclare(blockCfg, workSpaceId) then
    return
  end
  blockCfg.nextBlock = self:ChangeCfgDefBeforeCreate(blockCfg.nextBlock, workSpaceId)
  for _, mess in pairs(blockCfg.messages or {}) do
    local args = mess.args or {}
    for _, v in ipairs(args) do
      v.innerBlock = self:ChangeCfgDefBeforeCreate(v.innerBlock, workSpaceId)
    end
  end
  local children = blockCfg.children
  if children and blockCfg.blockType == VSBlockType.TriggerBlock then
    local cfg = {
      children.event,
      children.condition,
      children.action
    }
    for _, value in pairs(cfg) do
      for i = 1, #value do
        self:ChangeCfgDefBeforeCreate(value[i].block, workSpaceId)
      end
    end
  end
  return blockCfg
end

function VisualCodeDataManager:SyncFunctionCfg(blockCfg)
  if GetInst("VCBlockMgr"):IsFuncCallStatement(blockCfg) then
    local referId = blockCfg.referId
    local declare = GetInst("VCFunctionMgr"):GetFuncDeclareById(referId)
    if not declare then
    else
      local argList = GetInst("VCFunctionMgr"):GetFunctionArgList(referId)
      if argList then
        local function Find(args, argId, key)
          if not argId then
            return nil
          end
          if args then
            for i = 1, #args do
              if args[i][key] and args[i][key] == argId then
                return args[i]
              end
            end
          end
          return nil
        end
        
        local args = blockCfg.messages[1].args
        for i = #args, 1, -1 do
          if not Find(argList, args[i].referId, "id") then
            table.remove(args, i)
          end
        end
        for i = 1, #argList do
          if not Find(args, argList[i].id, "referId") then
            local funcarg = GetInst("VCBlockMgr"):CustomFuncArgTemplate(argList[i])
            local callarg = GetInst("VCFunctionMgr"):FuncDefArgToCallArg(funcarg)
            table.insert(args, i, callarg)
            blockCfg.messages[1].msg = GetInst("VCFunctionMgr"):ConstrucFuncMSG(#args)
          end
        end
      end
    end
    return true
  end
end

function VisualCodeDataManager:DeleteNoDeclare(blockCfg, workSpaceId)
  if VCIsTriggerArgBlock(blockCfg) then
    if not GetInst("VCTriggerMgr"):IsTriggerArgValid(workSpaceId, blockCfg.parentId, blockCfg.id) then
      GetInst("VCTriggerMgr"):ClearTriggerArgValue(workSpaceId, blockCfg.parentId, blockCfg.id)
      blockCfg.value = nil
    end
  elseif VCIsCustomVariable(blockCfg) then
    if blockCfg.value then
      local varId = blockCfg.value
      if GetInst("VCVariableMgr"):IsVarDeletedFromLib(varId) then
        GetInst("VCVariableMgr"):DeleteVariableBlock(varId, workSpaceId, blockCfg.id)
        if blockCfg.outerBlock then
          blockCfg.outerBlock.innerBlock = nil
          blockCfg.outerBlock = nil
        else
          return true
        end
      end
    end
  elseif VCIsCustomMsgArgBlock(blockCfg) then
    if blockCfg.value then
      local msginfo = GetInst("VCCustomMsgMgr"):GetMsgById(blockCfg.value)
      if not msginfo then
        GetInst("VCCustomMsgMgr"):ClearMsgArgBlockValue(workSpaceId, blockCfg.parentId, blockCfg.id)
        blockCfg.value = nil
      end
    end
  elseif GetInst("VCBlockMgr"):IsFunctionArgType(blockCfg) then
    if blockCfg.referId then
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      if MainWorkspace then
        local referArg = MainWorkspace:GetBlockById(blockCfg.referId)
        if not referArg then
          if blockCfg.outerBlock then
            blockCfg.outerBlock.innerBlock = nil
            blockCfg.outerBlock = nil
          else
            return true
          end
        end
      end
    end
  elseif GetInst("VCBlockMgr"):IsCustomMsgArgType(blockCfg) and blockCfg.referId then
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    if MainWorkspace then
      local referArg = MainWorkspace:GetBlockById(blockCfg.referId)
      if not referArg then
        if blockCfg.outerBlock then
          blockCfg.outerBlock.innerBlock = nil
          blockCfg.outerBlock = nil
        else
          return true
        end
      end
    end
  end
end

function VisualCodeDataManager:GetTemplateCfg()
  return self.blockToolList
end

function VisualCodeDataManager:GetToolSortDef()
  return self.define.toolSortDef
end

function VisualCodeDataManager:GetToolColor(type)
  local cfg = self.define.toolSortDef[type]
  if cfg then
    return cfg.color, cfg.strokeColor
  end
end

function VisualCodeDataManager:GetToolListWidth(type)
  local cfg = self.define.toolSortDef[type]
  if cfg then
    return cfg.uiWidth
  end
end

function VisualCodeDataManager:LoadCodeBlockEnumCfg()
  self.enumIdList = {}
  self.enumTypeList = {}
  local csvConfig = GetInst("CsvConfig")
  local row
  local lineSize = csvConfig:GetLineNum("CodeBlockEnum")
  for i = 1, lineSize do
    row = csvConfig:GetOneLineValues("CodeBlockEnum", i)
    if row then
      self.enumIdList[row.ID] = row
      if not self.enumTypeList[row.Type] then
        self.enumTypeList[row.Type] = {}
      end
      table.insert(self.enumTypeList[row.Type], row)
    end
  end
end

function VisualCodeDataManager:GetEnumDefByType(enumtype)
  if not enumtype then
    return
  end
  if #self.enumTypeList > 0 then
    return self.enumTypeList[enumtype]
  end
  self:LoadCodeBlockEnumCfg()
  return self.enumTypeList[enumtype]
end

function VisualCodeDataManager:GetEnumDefByID(enumId)
  if not enumId then
    return
  end
  if #self.enumIdList > 0 then
    return self.enumIdList[enumId]
  end
  self:LoadCodeBlockEnumCfg()
  return self.enumIdList[enumId]
end

function VisualCodeDataManager:GetEnumDef()
  if #self.enumIdList > 0 then
    return self.enumIdList
  end
  self:LoadCodeBlockEnumCfg()
  return self.enumIdList
end

function VisualCodeDataManager:GetResoureName(itype, value)
  local configName
  if itype == VisualCodeDef.selectorResource.block then
    configName = "itemdef"
  elseif itype == VisualCodeDef.selectorResource.item then
    configName = "itemdef"
  elseif itype == VisualCodeDef.selectorResource.Projectile then
    configName = "itemdef"
  elseif itype == VisualCodeDef.selectorResource.creature then
    configName = "monster"
  elseif itype == VisualCodeDef.selectorResource.buff then
    configName = "buffdef"
  elseif itype == VisualCodeDef.selectorResource.motion then
    configName = "triggeract"
  elseif itype == VisualCodeDef.selectorResource.effect then
    configName = "particledef"
  elseif itype == VisualCodeDef.selectorResource.music then
    configName = "sounddef"
  elseif itype == VisualCodeDef.selectorResource.equip then
    configName = "itemdef"
  elseif itype == VisualCodeDef.selectorResource.color then
    return value, itype
  elseif itype == VisualCodeDef.selectorResource.model then
    return ScriptSupportFunc:GetModelName(value), itype
  elseif itype == VisualCodeDef.selectorResource.customui then
    configName = "coustomUI"
  elseif itype == VisualCodeDef.selectorResource.element then
    configName = "elementID"
  elseif itype == VisualCodeDef.selectorResource.priture then
    value = tostring(value)
    configName = "textureID"
  elseif itype == VisualCodeDef.selectorResource.uistatus then
    configName = "pageIndex"
  elseif itype == VisualCodeDef.selectorResource.qqmisuc then
    configName = "qqMusicId"
  elseif itype == VisualCodeDef.selectorResource.shop then
    local mapId, authorUin = GetMapIdAndUin()
    local list = DeveloperStoreGetItemlist(authorUin, mapId)
    if list then
      for _, v in pairs(list) do
        if v.ItemID == value then
          return v.Name, itype
        end
      end
    end
  elseif itype == VisualCodeDef.selectorResource.shopPage then
    if not value or value == "" then
      return ""
    end
    local str = ""
    local m = string.split(value, "#")
    local max = m[1]
    if m[2] then
      local l = string.split(m[2], ",")
      str = GetS(300396, #l)
    end
    return str
  elseif itype == VisualCodeDef.selectorResource.trigger then
    local datalist = GetInst("VCTriggerMgr"):GetTriggerBlockDB() or {}
    for k, v in pairs(datalist) do
      local data = v.triggers
      for i = 1, #data do
        if data[i].referId == value then
          return data[i].messages[1].msg, itype
        end
      end
    end
  elseif itype == VisualCodeDef.selectorResource.triggergroup then
    local datalist = GetInst("VCTriggerMgr"):GetTriggerBlockDB() or {}
    for k, v in pairs(datalist) do
      if v.id == value then
        return v.name, itype
      end
    end
    local workspace = GetInst("CodeActorMgr"):GetVCWorkSpace(value)
    if workspace then
      return workspace:GetName(), itype
    end
  elseif itype == VisualCodeDef.selectorResource.broadcast then
    local data = GetInst("VCCustomMsgMgr"):GetMsgById(value) or {}
    if data then
      return data.name, itype
    end
  elseif itype == VisualCodeDef.selectorResource.codeObject then
    local brief = GetInst("CodeActorMgr"):GetOneWorkSpace(value)
    if brief then
      if brief.VCEnterEnv.actorType == VisualCodeDef.ActorType.UI and brief.VCEnterEnv.uiid then
        local uiEditor = GetInst("UIEditorModelManager"):getMapModel(brief.VCEnterEnv.uiid)
        if uiEditor then
          return uiEditor:getName(), itype
        end
      end
      return brief.actorName, itype
    end
  elseif itype == VisualCodeDef.selectorResource.codeAnswer then
    local answer = GetInst("CodeAnswerMgr"):GetCodeAnswer(value)
    if answer then
      return answer.name, itype
    end
  elseif itype == VisualCodeDef.selectorResource.blueprint then
    if not value or value == "" then
      return GetS(16103), itype
    end
    local m = string.split(value, ",")
    if type(m) == "table" and #m < 2 then
      return GetS(16103), itype
    end
    local typ = tonumber(m[1])
    local key = tostring(m[2])
    if typ == OfficialBluePrint then
      local blueprintBrief = GetInst("UgcBluePrintService"):GetOfficeInfo(key)
      if not blueprintBrief then
        return GetS(16103), itype
      end
      return blueprintBrief.name
    elseif UGCBluePrintMgrIns then
      local blueprint = UGCBluePrintMgrIns:GetBluePrintByKey(typ, key)
      if not blueprint then
        return GetS(16103), itype
      end
      return blueprint:GetName(), itype
    end
    return GetS(16103), itype
  elseif itype == VisualCodeDef.selectorResource.basesetrank then
    return RankSetData:GetRankNameByID(value), itype
  elseif itype == VisualCodeDef.selectorResource.uishoweffect or itype == VisualCodeDef.selectorResource.uihideeffect or itype == VisualCodeDef.selectorResource.uianimeffect or itype == VisualCodeDef.selectorResource.uitexteffect then
    local csvDef = GetInst("CsvConfig"):GetOneLineById("DevUIAnimation", value)
    if csvDef then
      return csvDef.Name, itype
    end
    return "", itype
  elseif itype == VisualCodeDef.selectorResource.skyboxtemplate then
    return EnvSetData:GetSkyTemplateName(value), itype
  elseif itype == VisualCodeDef.selectorResource.skyboxfiltertemplate then
    return EnvSetData:GetPostProcessTemplateName(value), itype
  elseif itype == VisualCodeDef.selectorResource.skyboxfilterlut then
    if value <= 1 then
      local temp = EnvSetData:GetLutTexDefaultTemplate()
      if temp then
        return temp.Name, itype
      else
        return GetS(301259), itype
      end
    else
      return EnvSetData:GetLutTexTemplateName(value - 1), itype
    end
  elseif itype == VisualCodeDef.selectorResource.devskin then
    local itemData = GetInst("NewDeveloperStoreSkinDataHelper"):GetSkininfoBymodelID(value)
    if itemData then
      return itemData.name, itype
    end
  end
  if configName then
    local name
    local config = ScriptSupportFunc:GetCsvConfig(value, configName)
    if config and config.Name then
      name = config.Name
      if config.gamemod and config.gamemod.GetName then
        if config.gamemod:GetUUID() ~= ModMgr:getMapDefaultModUUID() then
          name = name .. "_" .. config.gamemod:GetName()
        end
      elseif config.ModDescInfo and config.ModDescInfo.uuid and config.ModDescInfo.uuid ~= "" and config.ModDescInfo.uuid ~= ModMgr:getMapDefaultModUUID() then
        local gamemod = ModMgr:getModPkgByID(config.ModDescInfo.uuid)
        if gamemod then
          name = name .. "_" .. gamemod:GetName()
        end
      end
    end
    if configName == "sounddef" and not name then
      local item = GetInst("ResourceDataManager"):GetCustomAudioItemById(value)
      if item then
        name = item.name
      end
    end
    return name, itype
  end
  return nil, itype
end

local transf = {
  [1025] = "block",
  [1028] = "item",
  [1032] = "actor",
  [1037] = "status"
}

function VisualCodeDataManager:TransfomOrigin2Current(paramId, value)
  if paramId and transf[paramId] then
    local uuid = GetInst("VisualCodeUIHelper"):GetCurUUID() or ""
    if uuid ~= "" and uuid ~= "2b96d66d-509b-475b-96fe-7fc131bc2b90" and ModMgr:getMapModByUUID(uuid) then
      local PluginAllocate = SSMgrResource:GetPluginAllocate()
      if PluginAllocate then
        value = paramId == 1037 and ScriptSupportFunc:Buff2Csvid(value) or value
        value = PluginAllocate:TransfomOrigin2Current(uuid, transf[paramId], value, true)
      end
    end
  end
  return value
end

function VisualCodeDataManager:TransfomCurrent2Origin(paramId, value, editorFlag)
  if paramId and transf[paramId] then
    local uuid = GetInst("VisualCodeUIHelper"):GetCurUUID() or ""
    if uuid ~= "" and uuid ~= "2b96d66d-509b-475b-96fe-7fc131bc2b90" and ModMgr:getMapModByUUID(uuid) then
      value = SSClassMainManager:TransfomCurrent2Origin(uuid, transf[paramId], value, editorFlag)
    end
  end
  return value
end

function VisualCodeDataManager:GetResourceByType(paramId, value)
  local typeList = {
    [1025] = 1,
    [1028] = 2,
    [1029] = 3,
    [1032] = 4,
    [1037] = 5,
    [1041] = 6,
    [1045] = 7,
    [1046] = 8,
    [1055] = 9,
    [1056] = 11,
    [1060] = 12,
    [1074] = 13,
    [1075] = 14,
    [1076] = 15,
    [1079] = 16,
    [1080] = 17,
    [1059] = 18,
    [1038] = 19,
    [1039] = 20,
    [1090] = 21,
    [1097] = 22,
    [1098] = 23,
    [1101] = 24,
    [1107] = 25,
    [1111] = 26,
    [1115] = 27,
    [1116] = 28,
    [1117] = 29,
    [1118] = 30,
    [1134] = 31,
    [1135] = 32,
    [1136] = 33,
    [1138] = 34
  }
  value = self:TransfomOrigin2Current(paramId, value)
  local itype = typeList[paramId] or 0
  return self:GetResoureName(itype, value)
end

function VisualCodeDataManager:GetTriggerObjName(itype, value)
  if itype == VisualCodeDef.selectorObj.Area then
    local def = TriggerObjLibMgr and TriggerObjLibMgr:getAreaDataByUUID(value) or nil
    if def then
      return def.name, itype
    end
  elseif itype == VisualCodeDef.selectorObj.Pos then
    local def = TriggerObjLibMgr and TriggerObjLibMgr:getPositionByUUID(value) or nil
    if def then
      return def.name, itype
    end
  elseif itype == VisualCodeDef.selectorObj.Creature then
    local def = LivingToolMgr and LivingToolMgr:getLivingTool(value) or nil
    if def then
      return def.name, itype
    end
  elseif itype == VisualCodeDef.selectorObj.DisplayBoard then
    local def = TriggerObjLibMgr and TriggerObjLibMgr:GetDisplayBoardByUUID(value) or nil
    if def then
      return def.name, itype
    end
  elseif itype == VisualCodeDef.selectorObj.Item then
    local def = TriggerObjLibMgr and TriggerObjLibMgr:getDropItemByUuid(value) or nil
    if def then
      return def.name, itype
    end
  end
  return nil, itype
end

function VisualCodeDataManager:GetTriggerObjByType(paramId, value)
  local typeList = {
    [1001] = 1,
    [1002] = 2,
    [1031] = 3,
    [1082] = 4,
    [1030] = 5
  }
  local itype = typeList[paramId] or 0
  if value == nil then
    return nil, itype
  end
  return self:GetTriggerObjName(itype, value)
end

function VisualCodeDataManager:GetScriptTitleContentByValue(paramid, value)
  if paramid ~= 1050 then
    return value
  end
  local title = ""
  local content = ""
  for k, v in string.gmatch(value, [[
--@(.*)@
(.*)]]) do
    title = k
    content = v
    break
  end
  return title, content
end

function VisualCodeDataManager:GenValueByTitleContent(title, content)
  if type(title) ~= "string" or type(content) ~= "string" then
    return ""
  end
  local ret = "--@" .. title .. "@\n" .. content
  return ret
end

function VisualCodeDataManager:GetParamInfo(paramid, valtype, value)
  if type(paramid) ~= "number" then
    return {}
  end
  local ret = {}
  local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
  if not paramCsvDef then
    return ret
  end
  if type(paramCsvDef.UseInput) == "string" then
    local paramTypeKeys = {
      "UseInput",
      "UseLibrary",
      "UseBlock",
      "UseVariable",
      "UseEnum",
      "UseTranParam",
      "UseObject"
    }
    for i = 1, #paramTypeKeys do
      local paramDef = paramCsvDef[paramTypeKeys[i]]
      if type(paramDef) == "string" and paramDef ~= "" then
        paramCsvDef[paramTypeKeys[i]] = SplitStrWithType(paramDef, "|", true)
      end
    end
  end
  ret.csv = paramCsvDef
  if valtype == VisualCodeDef.ParamType.Input then
    if paramid == 1050 then
      local desc = self:GetScriptTitleContentByValue(paramid, value)
      ret.desc = desc
    else
      ret.desc = value
    end
    return ret
  elseif valtype == VisualCodeDef.ParamType.MaterialLib then
    local name, libType = self:GetResourceByType(paramid, value)
    ret.desc = name or paramCsvDef.Name
    ret.libType = libType
    return ret
  elseif valtype == VisualCodeDef.ParamType.Object then
    local name = self:GetTriggerObjByType(paramid, value)
    ret.desc = name or paramCsvDef.Name
    return ret
  elseif valtype == VisualCodeDef.ParamType.Variable then
    local name, cloud = GetInst("VisualCodeSelectorVarlibData"):GetVarlibDef(value)
    ret.desc = name or paramCsvDef.Name
    ret.iscloud = cloud
    return ret
  elseif valtype == VisualCodeDef.ParamType.Option then
    local enumCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockEnum", value)
    if enumCsvDef then
      ret.desc = enumCsvDef.Name or ""
      ret.param = VisualCodeApiProxy:GetEnumInfo(value)
      return ret
    end
  end
  ret.desc = paramCsvDef.Name or ""
  return ret
end

function VisualCodeDataManager:GetToolBoxList()
  self.blockToolList = UgcDeepCopy(self.define.toolSortDef)
  local csvConfig = GetInst("CsvConfig")
  local lineSize = csvConfig:GetLineNum("CodeBlockConfig")
  local row, blockTypeList
  for i = 1, lineSize do
    row = csvConfig:GetOneLineValues("CodeBlockConfig", i)
    if row then
      local typeList = self.blockToolList[row.Type].blocklist
      local sortList = typeList[row.Sort]
      if not sortList then
        typeList[row.Sort] = {}
        sortList = typeList[row.Sort]
      end
      table.insert(sortList, GetInst("VCBlockCfgMgr"):CsvToBlocklyDef(row))
    end
  end
  csvConfig:ClearOneCsvTab("CodeBlockConfig")
end

function VisualCodeDataManager:GetToolBoxListByType(operateType, execType)
  local list = {}
  if operateType == self.define.operateType.BT_Trigger then
    if execType == 1 then
      list[VisualCodeDef.ShowBlockType.EVENT] = self.blockToolList[VisualCodeDef.ShowBlockType.EVENT].blocklist
    elseif execType == 2 then
      list[VisualCodeDef.ShowBlockType.CONDITION] = self.blockToolList[VisualCodeDef.ShowBlockType.CONDITION].blocklist
    elseif execType == 3 then
      list[VisualCodeDef.ShowBlockType.ACTION] = self.blockToolList[VisualCodeDef.ShowBlockType.ACTION].blocklist
      local tmp = self.blockToolList[VisualCodeDef.ShowBlockType.CONTROL].blocklist
      local pList = {}
      for sort, v in pairs(tmp) do
        local num = #v
        if not pList[sort] then
          pList[sort] = {}
        end
        if 0 < num then
          for i = 1, num do
            if v[i].BlockType == 10 then
              table.insert(pList[sort], v[i])
            end
          end
        end
      end
      list[VisualCodeDef.ShowBlockType.CONTROL] = pList
      list[VisualCodeDef.ShowBlockType.FUNCTION] = {}
    end
  elseif operateType == self.define.operateType.BT_CodeBlock and execType == 1 then
    list[VisualCodeDef.ShowBlockType.ACTION] = self.blockToolList[VisualCodeDef.ShowBlockType.ACTION].blocklist
    list[VisualCodeDef.ShowBlockType.CONTROL] = self.blockToolList[VisualCodeDef.ShowBlockType.CONTROL].blocklist
    list[VisualCodeDef.ShowBlockType.FUNCTION] = {}
  end
  return list
end

function VisualCodeDataManager:InitBlockData()
  self:GetToolBoxList()
end

function VisualCodeDataManager:GetBlockDef(blockDefId, blockType)
  if not blockDefId then
    return
  end
  if not blockType then
    for _, typeDef in pairs(self.blockToolList) do
      for _, sortList in pairs(typeDef.blocklist) do
        for _, cfg in ipairs(sortList) do
          if cfg.ID == blockDefId then
            return cfg
          end
        end
      end
    end
    return
  end
  local eventList = self.blockToolList[blockType].blocklist
  for _, sortList in pairs(eventList) do
    for _, cfg in ipairs(sortList) do
      if cfg.ID == blockDefId then
        return cfg
      end
    end
  end
end

function VisualCodeDataManager:GetCheckTypeName(checkType)
  local csvConfig = GetInst("CsvConfig")
  local lineSize = csvConfig:GetLineNum("CodeBlockParam")
  local row
  for i = 1, lineSize do
    row = csvConfig:GetOneLineValues("CodeBlockParam", i)
    if row and row.CheckType == checkType then
      return row
    end
  end
end

function VisualCodeDataManager:SaveAllBlockTmp(isUITemp, isAll)
  local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
  local count = actor:GetWorkspaceCount()
  if count <= 0 then
    return
  end
  local data = {}
  data.varInfo = {}
  data.msgInfo = {}
  data.workspaceData = {}
  for i = 1, count do
    local tmpWorkSpace = actor:GetWorkspaceByIndex(i)
    local ok = actor:SelectWorkspace(tmpWorkSpace.id)
    if ok then
      local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      if isAll or mainWorkspace:GetActivate() then
        local tmpData = {}
        local wData = {}
        table.insert(data.workspaceData, wData)
        wData.blockData = tmpData
        wData.groupName = mainWorkspace:GetName()
        wData.comments = UgcDeepCopy(mainWorkspace:GetAllComments())
        local topBlockDB = mainWorkspace:GetTopBlockDB()
        for id, blockData in pairs(topBlockDB) do
          local cfg = blockData:ToTable()
          table.insert(tmpData, cfg)
        end
        local blockList = mainWorkspace:GetBlockDB()
        if blockList then
          for key, block in pairs(blockList) do
            if block.blockType == VSBlockType.CustomVar then
              if block.value and not data.varInfo[tostring(block.value)] then
                local uuid = GetInst("VCVariableMgr"):GetCurModPacketUUID()
                local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(uuid)
                local libvar = UgcDeepCopy(SSLibVar:GetLibvar(block.value))
                if libvar then
                  data.varInfo[tostring(block.value)] = libvar
                end
              end
            elseif block.type == VCInputType.InputDropDown and block.check == VisualCodeDef.blockUIDef.BROADCAST_TYPE and block.value and not data.msgInfo[block.value] then
              local msg = GetInst("VCCustomMsgMgr"):GetMsgById(block.value)
              data.msgInfo[msg.id] = {
                name = msg.name,
                argList = msg.argList
              }
            end
          end
        end
      end
    end
  end
  local cfg = {
    version = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()),
    uin = 0,
    isUITemp = isUITemp
  }
  local saveData = {}
  saveData.block = data
  saveData.msg = cfg
  local jsonStr = JSON:encode(saveData)
  return jsonStr
end

function VisualCodeDataManager:SaveUIAllBlockTmp(projectId, recordType, isAll)
  local rootDir = UIEditorDef.TEMPLATE_USER_PATH .. projectId .. "/block"
  if recordType == UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
    rootDir = UIEditorDef.TEMPLATE_OFFICIAL_PATH .. projectId .. "/block"
  end
  local uid = GetInst("UIEditorModelManager"):getCurOpenUiid()
  local param = {
    uiid = uid,
    notReport = true,
    actorType = VisualCodeDef.ActorType.UI
  }
  GetInst("VisualCodeUIHelper"):OnEnter(param)
  local jsonStr = self:SaveAllBlockTmp(true, isAll)
  GetInst("VCBlockMgr"):SaveFile(rootDir, jsonStr)
  GetInst("VCActorMgr"):ExitSelect()
end

function VisualCodeDataManager:CreateUIAllBlockGroupData(filePath, uiIdRef)
  if uiIdRef then
    local data = self:ReadBlockTmpFile(filePath)
    if data and data.block and data.block.workspaceData then
      local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
      for n = 1, #data.block.workspaceData do
        local wData = data.block.workspaceData[n]
        local newWorkSpaceId = GetInst("VisualCodeUIHelper"):CreateWorkSpaceAndChoose()
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        wData.id = newWorkSpaceId
        if wData.groupName then
          actor:SetWorkspaceName(newWorkSpaceId, wData.groupName)
        end
        for i = 1, #wData.comments do
          wData.comments[i].id = VCGenUUIDString()
          MainWorkspace:AddGlobalComments(wData.comments[i])
        end
      end
      local refData, datas = self:PreDealMultipleWorkSpaceData(data.block, uiIdRef)
      local nowSpId, mainWorkspace
      for index, info in ipairs(datas) do
        if info and info.wId and info.block then
          local ok = true
          if nowSpId ~= info.wId then
            ok = actor:SelectWorkspace(info.wId)
            nowSpId = info.wId
            mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
          end
          if ok and mainWorkspace then
            local name
            if info.block.extraParam then
              name = info.block.extraParam[VisualCodeDef.ExtraParamKey.Name]
            end
            if info.block.blockType == VSBlockType.TriggerBlock then
              mainWorkspace:CreateTriggerBlock(info.block, info.block.id, name)
            else
              mainWorkspace:CreateTopBlock(info.block, info.block.id, name)
            end
          end
        end
      end
    end
  end
end

function VisualCodeDataManager:PreDealMultipleWorkSpaceData(tmpData, uiIdRef)
  local refData = {}
  refData.fn = {}
  refData.event = {}
  refData.trigger = {}
  refData.arg = {}
  refData.var = {}
  refData.msg = {}
  refData.msgArgDef = {}
  refData.needDealTriggerMsgNode = {}
  refData.uiIdRef = uiIdRef
  refData.groupArgInfo = {}
  refData.groupArgInfo.newIndex = nil
  refData.groupArgInfo.keyIndex = {}
  refData.groupArgInfo.names = {}
  local uuid = GetInst("VCVariableMgr"):GetCurModPacketUUID()
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(uuid)
  if SSLibVar and tmpData.varInfo then
    for _, libvar in pairs(tmpData.varInfo) do
      local libvarid = SSLibVar:CalcNewLibvarid(libvar.scope, libvar.vartype)
      local name = libvar.name
      for n = 1, 10000 do
        if SSLibVar:CheckLibvarSameName(libvar.scope, libvar.vartype, name) then
          name = libvar.name .. tostring(n)
        else
          break
        end
      end
      SSLibVar:NewVar(libvar.scope, libvar.vartype, libvarid, name, libvar.def, libvar.iscloud)
      refData.var[libvar.id] = libvarid
      GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CREATE_CUSTOM_VAR, {name = name, varID = libvarid})
    end
  end
  if tmpData.msgInfo then
    for key, msgInfo in pairs(tmpData.msgInfo) do
      local name = msgInfo.name
      if not GetInst("VCCustomMsgMgr"):IsMsgNameValid(name) then
        name = GetInst("VCCustomMsgMgr"):CreateMsgName(name)
      end
      local argList
      if msgInfo.argList then
        argList = UgcDeepCopy(msgInfo.argList)
        for index, arg in ipairs(argList) do
          arg.id = nil
        end
      end
      local msg = GetInst("VCCustomMsgMgr"):CreateMsg(name, argList)
      if msg.argList and msgInfo.argList then
        for index, value in ipairs(msg.argList) do
          if msgInfo.argList[index] then
            refData.msgArgDef[msgInfo.argList[index].id] = value.id
          end
        end
      end
      refData.msg[key] = msg.id
    end
  end
  local datas = {}
  for j = 1, #tmpData.workspaceData do
    local blockData = tmpData.workspaceData[j].blockData
    if blockData then
      for i = 1, #blockData do
        local blockcfg = UgcDeepCopy(blockData[i])
        if blockcfg.blockType == VSBlockType.Function then
          local id = VCGenUUIDString()
          local name = blockcfg.messages[1].args[1].value
          local tn = name
          for n = 1, 1000 do
            if GetInst("VCFunctionMgr"):CanUseFuntionName(name) then
              break
            end
            name = tn .. tostring(n)
          end
          refData.fn[blockcfg.id] = {id = id, name = name}
          blockcfg.id = id
          blockcfg.messages[1].args[1].value = name
          self:PreDealBlockMsg(blockcfg, refData)
          table.insert(datas, 1, {
            wId = tmpData.workspaceData[j].id,
            block = blockcfg
          })
        else
          if blockcfg.blockType == VSBlockType.Event then
            local oldId = blockcfg.id
            blockcfg.id = VCGenUUIDString()
            refData.event[oldId] = blockcfg
            if blockcfg.ID and not self:GetBlockIsInActor(blockcfg.ID) then
              self:SetInvalid(blockcfg)
            end
            self:PreDealBlockMsg(blockcfg, refData)
          end
          table.insert(datas, {
            wId = tmpData.workspaceData[j].id,
            block = blockcfg
          })
        end
      end
    end
  end
  for i = 1, #datas do
    self:PreDealBlockData(datas[i].block, refData, false)
  end
  return refData, datas
end

function VisualCodeDataManager:ReadBlockTmpFile(path)
  local dataStr = GetInst("VCBlockMgr"):ReadFile(path)
  if dataStr then
    local data = JSON:decode(dataStr)
    return data
  end
end

local rootDir = "data/codeBlockTmp"

function VisualCodeDataManager:SaveBlockTmp(isOfficial, isUITemp, savePath)
  if not isOfficial then
    return
  end
  local data = self:CreateTempData()
  local cfg = {
    version = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()),
    uin = 0,
    isUITemp = isUITemp
  }
  local saveData = {}
  saveData.block = data
  saveData.msg = cfg
  local jsonStr = JSON:encode(saveData)
  if isUITemp then
    GetInst("VCBlockMgr"):SaveFile(savePath, jsonStr)
    return
  end
  local srcPath = rootDir .. "/tmp_" .. "tmp_"
  local desPath = rootDir .. "/" .. os.date("tmp_%Y-%m-%d-%H%M%S", os.time()) .. ".zip"
  if not gFunc_isStdioDirExist(srcPath .. "/") then
    gFunc_makeStdioDir(srcPath .. "/")
  end
  local datafile = srcPath .. "/" .. VisualCodeDef.INZIPFILE_TEMP_NAME
  GetInst("VCBlockMgr"):SaveFile(datafile, jsonStr)
  if CSOWorld.zipStdioDir2File and gFunc_isStdioFileExist(srcPath) then
    local ret_ = CSOWorld:zipStdioDir2File(srcPath, desPath)
  end
  gFunc_deleteStdioDir(srcPath)
end

function VisualCodeDataManager:CreateTempData()
  local tmpData = {}
  local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local topBlockDB = mainWorkspace:GetTopBlockDB()
  for id, blockData in pairs(topBlockDB) do
    local cfg = blockData:ToTable()
    table.insert(tmpData, cfg)
  end
  local data = {}
  data.blockData = tmpData
  data.varInfo = {}
  data.msgInfo = {}
  data.comments = UgcDeepCopy(mainWorkspace:GetAllComments())
  data.groupName = mainWorkspace:GetName()
  local blockList = mainWorkspace:GetBlockDB()
  if blockList then
    for key, block in pairs(blockList) do
      if block.blockType == VSBlockType.CustomVar then
        if block.value and not data.varInfo[tostring(block.value)] then
          local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns("")
          local libvar = UgcDeepCopy(SSLibVar:GetLibvar(block.value))
          if libvar then
            data.varInfo[tostring(block.value)] = libvar
          end
        end
      elseif block.type == VCInputType.InputDropDown and block.check == VisualCodeDef.blockUIDef.BROADCAST_TYPE and block.value and not data.msgInfo[block.value] then
        local msg = GetInst("VCCustomMsgMgr"):GetMsgById(block.value)
        data.msgInfo[msg.id] = {
          name = msg.name,
          argList = msg.argList
        }
      end
    end
  end
  return data
end

function VisualCodeDataManager:SaveCustomBlockTmp(isUITemp, savePath, saveData, name)
  local jsonStr = JSON:encode(saveData)
  local srcPath = rootDir .. "/tmp_" .. "tmp_"
  local desPath = rootDir .. "/CustomTemp/" .. os.date("tmp_%Y-%m-%d-%H%M%S", os.time()) .. ".zip"
  if not gFunc_isStdioDirExist(srcPath .. "/") then
    gFunc_makeStdioDir(srcPath .. "/")
  end
  local datafile = srcPath .. "/" .. VisualCodeDef.INZIPFILE_TEMP_NAME
  GetInst("VCBlockMgr"):SaveFile(datafile, jsonStr)
  if CSOWorld.zipStdioDir2File and gFunc_isStdioFileExist(srcPath) then
    local ret_ = CSOWorld:zipStdioDir2File(srcPath, desPath)
  end
  gFunc_deleteStdioDir(srcPath)
end

function VisualCodeDataManager:CreateBlockTmp(data, isCreateNewGroup)
  if data then
    local cmdList = GetInst("VisualCodeCmdManager"):NewCmdBranch()
    if data.block then
      local datas = self:CreateNewBlockGroupData(cmdList, data.block, isCreateNewGroup)
      if data.block.comments then
        self:CreateGlobalComments(cmdList, data.block.comments)
      end
      if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
        for idx, vcBlock in ipairs(datas or {}) do
          if vcBlock.id then
            cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdArrangeCopyBlock.new({
              id = vcBlock.id
            }))
          end
        end
      end
      cmdList:Commit()
    end
  end
end

function VisualCodeDataManager:CreateBlockTmpByFile(filePath, isCreateNewGroup)
  local data = self:ReadBlockTmpFile(filePath)
  if data then
    self:CreateBlockTmp(data, isCreateNewGroup)
  end
end

function VisualCodeDataManager:CreateGlobalComments(cmdList, comments)
  for i = 1, #comments do
    comments[i].id = VCGenUUIDString()
    cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdAddComments.new(comments[i]))
  end
end

function VisualCodeDataManager:CreateNewBlockGroupData(cmdList, tmpData, isCreateNewGroup, isFromCopy)
  local refData, datas = self:PreDealData(tmpData, nil, isFromCopy)
  local cmdMG = GetInst("VisualCodeCmdManager")
  if isCreateNewGroup then
    local newWorkSpaceId
    local curWorkSpaceId = GetInst("VCWorkSpaceMgr"):GetMainWorkspace():GetId()
    local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
    cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
      executeFunc = function()
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
        newWorkSpaceId = GetInst("VisualCodeUIHelper"):CreateWorkSpaceAndChoose()
        if tmpData.groupName then
          actor:SetWorkspaceName(newWorkSpaceId, tmpData.groupName)
        end
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.REFRESH_BEGIN_GUIDE_VISIBILITY)
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
      end,
      revokeFunc = function()
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
        GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(curWorkSpaceId)
        if actor:DeleteWorkspace(newWorkSpaceId) then
          GetInst("VisualCodeInfoManager"):SetActorEventAndBlockCount(actor:GetId(), newWorkSpaceId, nil)
        end
        GetInst("VCWorkSpaceMgr"):ClearWorkSpaceString(newWorkSpaceId)
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
      end
    }))
  end
  for index, value in ipairs(datas) do
    if value then
      local addParam = {
        cfg = value,
        id = value.id,
        isFromTemp = true
      }
      local cmd = ClassList.VisualCodeCmdAddBlock.new(addParam)
      cmdList:AddAndExecteSubCmd(cmd)
      cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(value.id, value.x, value.y))
    end
  end
  if refData.needDealTriggerMsgNode then
    for id, value in pairs(refData.needDealTriggerMsgNode) do
      local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(id)
      if luaNode then
        luaNode:SetData(nil, nil, nil, true, false)
      end
    end
  end
  return datas
end

function VisualCodeDataManager:PreDealData(tmpData, uiIdRef, isFromCopy)
  local refData = {}
  refData.fn = {}
  refData.event = {}
  refData.trigger = {}
  refData.arg = {}
  refData.var = {}
  refData.msg = {}
  refData.msgArgDef = {}
  refData.needDealTriggerMsgNode = {}
  refData.uiIdRef = uiIdRef
  refData.groupArgInfo = {}
  refData.groupArgInfo.newIndex = nil
  refData.groupArgInfo.keyIndex = {}
  refData.groupArgInfo.names = {}
  local uuid = GetInst("VCVariableMgr"):GetCurModPacketUUID()
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(uuid)
  if SSLibVar and tmpData.varInfo then
    for _, libvar in pairs(tmpData.varInfo) do
      local libvarid = SSLibVar:CalcNewLibvarid(libvar.scope, libvar.vartype)
      local name = libvar.name
      for n = 1, 10000 do
        if SSLibVar:CheckLibvarSameName(libvar.scope, libvar.vartype, name) then
          name = libvar.name .. tostring(n)
        else
          break
        end
      end
      SSLibVar:NewVar(libvar.scope, libvar.vartype, libvarid, name, libvar.def, libvar.iscloud)
      refData.var[libvar.id] = libvarid
      GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CREATE_CUSTOM_VAR, {name = name, varID = libvarid})
    end
  end
  if tmpData.msgInfo then
    for key, msgInfo in pairs(tmpData.msgInfo) do
      local name = msgInfo.name
      if not GetInst("VCCustomMsgMgr"):IsMsgNameValid(name) then
        name = GetInst("VCCustomMsgMgr"):CreateMsgName(name)
      end
      local argList
      if msgInfo.argList then
        argList = UgcDeepCopy(msgInfo.argList)
        for index, arg in ipairs(argList) do
          arg.id = nil
        end
      end
      local msg = GetInst("VCCustomMsgMgr"):CreateMsg(name, argList)
      if msg.argList and msgInfo.argList then
        for index, value in ipairs(msg.argList) do
          if msgInfo.argList[index] then
            refData.msgArgDef[msgInfo.argList[index].id] = value.id
          end
        end
      end
      refData.msg[key] = msg.id
    end
  end
  local datas = {}
  for i = 1, #tmpData.blockData do
    local blockcfg = UgcDeepCopy(tmpData.blockData[i])
    if blockcfg.blockType == VSBlockType.Function then
      local id = VCGenUUIDString()
      local name = blockcfg.messages[1].args[1].value
      local tn = name
      for n = 1, 1000 do
        if GetInst("VCFunctionMgr"):CanUseFuntionName(name) then
          break
        end
        name = tn .. tostring(n)
      end
      refData.fn[blockcfg.id] = {id = id, name = name}
      blockcfg.id = id
      blockcfg.messages[1].args[1].value = name
      self:PreDealBlockMsg(blockcfg, refData, isFromCopy)
      table.insert(datas, 1, blockcfg)
    else
      if blockcfg.blockType == VSBlockType.Event then
        local oldId = blockcfg.id
        blockcfg.id = VCGenUUIDString()
        refData.event[oldId] = blockcfg
        if blockcfg.ID and not self:GetBlockIsInActor(blockcfg.ID) then
          self:SetInvalid(blockcfg)
        end
        self:PreDealBlockMsg(blockcfg, refData, isFromCopy)
      end
      table.insert(datas, blockcfg)
    end
  end
  for i = 1, #datas do
    self:PreDealBlockData(datas[i], refData, false, isFromCopy)
  end
  return refData, datas
end

function VisualCodeDataManager:PreDealBlockData(blockcfg, refData, isFromTrigger, isFromCopy)
  if blockcfg.blockType ~= VSBlockType.Function and blockcfg.blockType ~= VSBlockType.Event then
    if blockcfg.name == VCBlockName.FunctionArg or blockcfg.name == VCBlockName.ForeachGroupArg then
      blockcfg.id = VCGenUUIDString()
      if refData.arg[blockcfg.referId] then
        blockcfg.invalid = refData.arg[blockcfg.referId].invalid
        blockcfg.referId = refData.arg[blockcfg.referId].id
        if refData.groupArgInfo.names[blockcfg.referId] and blockcfg.messages and blockcfg.messages[1] then
          blockcfg.messages[1].msg = refData.groupArgInfo.names[blockcfg.referId]
        end
      elseif not isFromCopy then
        self:SetInvalid(blockcfg)
      end
    elseif blockcfg.name == VCBlockName.CustomMsgArg then
      blockcfg.id = VCGenUUIDString()
      if refData.arg[blockcfg.referId] then
        blockcfg.invalid = refData.arg[blockcfg.referId].invalid
        blockcfg.referId = refData.arg[blockcfg.referId].id
        if blockcfg.extraParam and blockcfg.extraParam.msgDefArgId and refData.msgArgDef and refData.msgArgDef[blockcfg.extraParam.msgDefArgId] then
          blockcfg.extraParam.msgDefArgId = refData.msgArgDef[blockcfg.extraParam.msgDefArgId]
        end
      elseif not isFromCopy then
        self:SetInvalid(blockcfg)
      end
    elseif blockcfg.name == VCBlockName.FunctionCall then
      blockcfg.id = VCGenUUIDString()
      if not isFromCopy then
        if refData.fn[blockcfg.referId] then
          blockcfg.messages[1].args[1].value = refData.fn[blockcfg.referId].name
          blockcfg.referId = refData.fn[blockcfg.referId].id
          blockcfg.actionName = GetInst("VCFunctionMgr"):ConstructCustomFuncName(blockcfg.referId)
        else
          self:SetInvalid(blockcfg)
        end
      end
      self:PreDealBlockMsg(blockcfg, refData, isFromCopy)
    elseif blockcfg.name == VCBlockName.LocalVar or blockcfg.name == VCBlockName.GlobalVar then
      blockcfg.id = VCGenUUIDString()
      if not isFromCopy and blockcfg.value then
        if refData.var[blockcfg.value] then
          blockcfg.value = refData.var[blockcfg.value]
        else
          self:SetInvalid(blockcfg)
        end
      end
      self:PreDealBlockMsg(blockcfg, refData, isFromCopy)
    elseif blockcfg.blockType == VSBlockType.TriggerBlock then
      self:DealTriggerData(blockcfg, refData, isFromCopy)
    else
      if blockcfg.ID and not self:GetBlockIsInActor(blockcfg.ID) then
        self:SetInvalid(blockcfg)
      end
      blockcfg.id = VCGenUUIDString()
      self:PreDealBlockMsg(blockcfg, refData, isFromCopy)
    end
  elseif isFromTrigger and blockcfg.blockType == VSBlockType.Event then
    if blockcfg.ID and not self:GetBlockIsInActor(blockcfg.ID) then
      self:SetInvalid(blockcfg)
    end
    blockcfg.id = VCGenUUIDString()
    self:PreDealBlockMsg(blockcfg, refData, isFromCopy)
  end
  if blockcfg.nextBlock then
    self:PreDealBlockData(blockcfg.nextBlock, refData, false, isFromCopy)
  end
end

function VisualCodeDataManager:PreDealBlockMsg(blockcfg, refData, isFromCopy)
  if blockcfg.messages then
    for i = 1, #blockcfg.messages do
      if blockcfg.messages[i].args then
        for j = 1, #blockcfg.messages[i].args do
          local param = blockcfg.messages[i].args[j]
          param.parentId = blockcfg.id
          local oldId = param.id
          param.id = VCGenUUIDString()
          if param.type == VCInputType.InputStatement then
            if param.nextBlock then
              self:PreDealBlockData(param.nextBlock, refData, false, isFromCopy)
            end
          elseif param.name == VCBlockName.FunctionArg then
            if blockcfg.blockType == VSBlockType.Function then
              refData.arg[oldId] = param
              param.invalid = blockcfg.invalid
            elseif param.referId and refData.arg[param.referId] then
              param.referId = refData.arg[param.referId].id
            end
          elseif param.name == VCBlockName.CustomMsgArg then
            if blockcfg.blockType == VSBlockType.Event then
              refData.arg[oldId] = param
              param.invalid = blockcfg.invalid
            end
            if param.referId and refData.msgArgDef[param.referId] then
              param.referId = refData.msgArgDef[param.referId]
            end
          elseif param.name == VCBlockName.ForeachGroupArg then
            refData.arg[oldId] = param
            if isFromCopy and refData.groupArgInfo then
              local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
              local ixc
              if refData.groupArgInfo.keyIndex[param.parentId] then
                ixc = refData.groupArgInfo.keyIndex[param.parentId]
              elseif refData.groupArgInfo.newIndex ~= nil then
                ixc = refData.groupArgInfo.newIndex + 1
              end
              local name, ix = MainWorkspace:CreateForEachParamName(param.paramid, ixc)
              refData.groupArgInfo.newIndex = ix
              param.value = name
              refData.groupArgInfo.keyIndex[param.parentId] = ix
              refData.groupArgInfo.names[param.id] = name
            end
          end
          if param.check then
            if param.value and not isFromCopy then
              if param.check == VisualCodeDef.blockUIDef.BROADCAST_TYPE then
                if refData.msg[param.value] then
                  param.value = refData.msg[param.value]
                else
                  self:ClearParams(param)
                end
              elseif param.check == VisualCodeDef.blockUIDef.TRIGGER_TYPE then
                if refData.event[param.value] then
                  if refData.event[param.value].invalid ~= true then
                    param.value = refData.event[param.value].id
                    refData.needDealTriggerMsgNode[param.id] = param.value
                  else
                    self:ClearParams(param)
                  end
                elseif refData.trigger[param.value] then
                  param.value = refData.trigger[param.value]
                else
                  self:ClearParams(param)
                end
              elseif param.check == VisualCodeDef.blockUIDef.TRIGGERGORUP_TYPE then
                self:ClearParams(param)
              elseif param.check == VisualCodeDef.blockUIDef.UILAYER_TYPE or param.check == VisualCodeDef.blockUIDef.UINODE_TYPE or param.check == VisualCodeDef.blockUIDef.UISTATE_TYPE then
                if refData.uiIdRef then
                  if param.value and param.check == VisualCodeDef.blockUIDef.UILAYER_TYPE or param.check == VisualCodeDef.blockUIDef.UINODE_TYPE then
                    if refData.uiIdRef[param.value] then
                      param.value = refData.uiIdRef[param.value]
                    else
                      self:ClearParams(param)
                    end
                  end
                else
                  self:ClearParams(param)
                end
              elseif param.check == VisualCodeDef.blockUIDef.CODE_CANVAS or param.check == VisualCodeDef.blockUIDef.CODE_OBJECT or param.check == VisualCodeDef.blockUIDef.CODE_ANSWER then
                self:ClearParams(param)
              elseif param.check == VisualCodeDef.blockUIDef.ACTOR or param.check == VisualCodeDef.blockUIDef.ITEM or param.check == VisualCodeDef.blockUIDef.POS or param.check == VisualCodeDef.blockUIDef.AREA then
                self:ClearParams(param)
              end
            end
            if param.innerBlock then
              self:PreDealBlockData(param.innerBlock, refData, false, isFromCopy)
            end
          end
        end
      end
    end
  end
end

function VisualCodeDataManager:ClearParams(param)
  param.value = nil
  param.valuetype = nil
end

function VisualCodeDataManager:SetInvalid(blockcfg)
  blockcfg.invalid = true
end

function VisualCodeDataManager:DealTriggerData(blockcfg, refData, isFromCopy)
  local blockId = VCGenUUIDString()
  refData.trigger[blockcfg.id] = blockId
  blockcfg.id = blockId
  if blockcfg.children then
    for key, value in pairs(blockcfg.children) do
      if type(value) == "table" then
        for i = #value, 1, -1 do
          local innerblock = value[i]
          if innerblock and innerblock.block and innerblock.block.parentId then
            innerblock.block.parentId = blockId
            self:PreDealBlockData(innerblock.block, refData, true, isFromCopy)
          end
        end
      end
    end
  end
end

local SceneFilterFlag = {
  GLOBAL = 1,
  LOCAL = 2,
  ITEMTYPE = 3,
  TEMPLATE_MAP = 4,
  CUSTOM_UI = 5,
  SELECTOR = 6
}

function VisualCodeDataManager:GetBlockIsInActor(cfgID)
  if self.actorType == GetInst("VisualCodeUIHelper").actorType and self.invalidList then
    return self.invalidList[cfgID] ~= true
  end
  local cfg = self:GetTemplateCfg()
  self.invalidList = {}
  self.actorType = GetInst("VisualCodeUIHelper").actorType
  local actorType = SceneFilterFlag.LOCAL
  if self.actorType == VisualCodeDef.ActorType.Global then
    actorType = SceneFilterFlag.GLOBAL
  elseif self.actorType == VisualCodeDef.ActorType.UI then
    actorType = SceneFilterFlag.CUSTOM_UI
  end
  if cfg then
    for key, vcfg in pairs(cfg) do
      if vcfg.blocklist then
        for _, value in pairs(vcfg.blocklist) do
          for i = 1, #value do
            if value[i].SceneFilter then
              local actorFlag = tonumber(value[i].SceneFilter[actorType])
              local ret = 0 < actorFlag
              if actorType == SceneFilterFlag.LOCAL then
                local actorDefType = GetInst("VisualCodeUIHelper").actorDefType
                if key == VisualCodeDef.ShowBlockType.EVENT then
                  ret = actorFlag == self.actorType
                  local itemFlag = false
                  if ret and self.actorType == VisualCodeDef.ActorType.Item then
                    local itemTypeVar = value[i].SceneFilter[SceneFilterFlag.ITEMTYPE]
                    if type(itemTypeVar) == "string" then
                      itemTypeVar = utils.split(value[i].SceneFilter[SceneFilterFlag.ITEMTYPE], "|")
                    end
                    if itemTypeVar[1] and tonumber(itemTypeVar[1]) == 0 then
                      itemFlag = true
                    else
                      for index = 1, #itemTypeVar do
                        if tonumber(itemTypeVar[index]) == actorDefType then
                          itemFlag = true
                          break
                        end
                      end
                    end
                    ret = itemFlag
                  end
                end
              end
              if not ret and value[i].ID then
                self.invalidList[value[i].ID] = true
              end
            end
          end
        end
      end
    end
  end
  return self.invalidList[cfgID] ~= true
end
