local instance
local AIEditorFactory = Class("AIEditorFactory")

function AIEditorFactory:GetInst()
  if instance == nil then
    instance = ClassList.AIEditorFactory.instance()
  end
  return instance
end

function AIEditorFactory:InitData()
  self._adapter = GetInst("AIDataAdapter")
  self._scriptNodes = {}
  self._nodeCount = 0
end

function AIEditorFactory:CleanUp()
  self._scriptNodes = {}
end

function AIEditorFactory:CreateConfigNode(defCfg)
  local uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(defCfg)
  local params = {
    isCfgNode = true,
    uiCfg = uiCfg,
    defCfg = defCfg,
    touchCopy = true
  }
  return self:CreateNodeWithUICfg(params)
end

function AIEditorFactory:GetCustomVarCfg(varId, checkType, name)
  local templetCfg = self:GetTempletCfg(checkType)
  if templetCfg then
    local cfgID = type(varId) == "string" and templetCfg.templet or templetCfg.pTemplet
    if cfgID and cfgID ~= 0 then
      local cfg = GetInst("AIBlockCfgMgr"):GetBlocDataByID(cfgID)
      if cfg then
        cfg = UgcDeepCopy(cfg)
        cfg.Value = varId
        cfg.Name = name
        cfg.LeftOrRight = 0
        if cfg.messages and cfg.messages.msg then
          cfg.messages.msg = name
        end
        return cfg
      end
    end
  end
end

function AIEditorFactory:AddNode(params)
  if not params.defCfg then
    return
  end
  local project = GetInst("AIProjectManager"):GetCurProject()
  if not project then
    MiniLog("Error! not open project")
    return nil
  end
  params.defCfg.uuid = params.uuid
  if params.defCfg.BlockType == AIDefine.AIBlockType.Variable or params.defCfg.BlockType == AIDefine.AIBlockType.MapVar then
    local info = self:GetVarlibDef(params.defCfg.Value)
    if info and params.defCfg.Name then
      params.defCfg.Name = info.name
    end
  end
  local node = project:CreateTopNode(params.defCfg)
  params.defCfg = node:ToTable()
  local uiCfg = self._adapter:ConvertNodeCfgToUI(params.defCfg)
  params.uiCfg = uiCfg
  return self:CreateNode(params)
end

function AIEditorFactory:CreateBlock(params)
end

function AIEditorFactory:CreateNode(params)
  local uiCfg = params.uiCfg or {}
  if not uiCfg then
    return nil
  end
  if params.isCfgNode and uiCfg.SimpleDisplay == 1 then
    uiCfg.params = self:CreateNameMsg(uiCfg.Name)
  end
  local BlockType = uiCfg.BlockType
  if not uiCfg.com and BlockType and BlockType < AIDefine.AIBlockType.Value then
    return self:CreateNodeWithUICfg(params)
  else
    return self:CreateBlockWidthUICfg(params)
  end
end

function AIEditorFactory:CreateBlockWidthUICfg(params)
  local uiCfg = params.uiCfg or {}
  local inputType = params.uiCfg.InputType
  local blockType = params.uiCfg.BlockType
  local scriptNode
  if inputType == AIDefine.InputType.Label then
    scriptNode = ClassList.AIBlockField.new(params)
  elseif inputType == AIDefine.InputType.LabelDropdown then
    scriptNode = ClassList.AIBlockDropDown.new(params)
  elseif inputType == AIDefine.InputType.Dropdown or inputType == AIDefine.InputType.Value then
    scriptNode = ClassList.AIBlockInputDropDown.new(params)
  elseif uiCfg.type == AIDefine.InputType.Vec3 then
    scriptNode = ClassList.AIBlockInputVec3.new(params)
  elseif uiCfg.type == AIDefine.InputType.Color then
    scriptNode = ClassList.AIBlockInputColor.new(params)
  elseif blockType == AIDefine.AIBlockType.Value then
    scriptNode = ClassList.AIBlock.new(params)
  elseif blockType == AIDefine.AIBlockType.Variable or blockType == AIDefine.AIBlockType.MapVar then
    scriptNode = ClassList.AIBlockCustomVar.new(params)
  elseif blockType == AIDefine.AIBlockType.CusArg then
    scriptNode = ClassList.AIBlockFieldFnParam.new(params)
  end
  if not params.isCfgNode then
    self:AddLuaNode(scriptNode)
  end
  return scriptNode
end

function AIEditorFactory:CreateNodeWithUICfg(params)
  local uiCfg = params.uiCfg or {}
  local BlockType = uiCfg.BlockType
  local scriptNode
  if BlockType == AIDefine.AIBlockType.Decorator then
    scriptNode = ClassList.AIEditorDecoratorNode.new(params)
  else
    scriptNode = ClassList.AIEditorNode.new(params)
  end
  if not params.isCfgNode then
    self:AddLuaNode(scriptNode)
  end
  return scriptNode
end

function AIEditorFactory:CreateNameMsg(name)
  local params = {}
  params[1] = {}
  local param = {}
  param.InputType = AIDefine.InputType.Label
  param.value = name
  params[1][1] = param
  return params
end

function AIEditorFactory:AddLuaNode(node)
  self._nodeCount = self._nodeCount + 1
  if node then
    local uuid = node:GetId()
    if uuid ~= 0 and uuid ~= nil then
      if self._scriptNodes[uuid] then
        MiniLog("error!! add the same node", debug.traceback())
      end
      self._scriptNodes[uuid] = node
    end
  end
end

function AIEditorFactory:GetLuaNode(uuid)
  return self._scriptNodes[uuid]
end

function AIEditorFactory:RemoveLuaNode(uuid)
  if not uuid then
    return
  end
  self._scriptNodes[uuid] = nil
end

local varsType = {
  [2] = {
    ID = 2,
    checktype = 2,
    showicon = -1,
    Name = "\229\140\186\229\159\159",
    NameID = 1001,
    templet = 700001,
    pTemplet = 708001
  },
  [3] = {
    ID = 1,
    checktype = 3,
    showicon = -1,
    Name = "\228\189\141\231\189\174",
    NameID = 1002,
    templet = 700002,
    pTemplet = 708002
  },
  [6] = {
    ID = 3,
    checktype = 6,
    showicon = 0,
    Name = "\230\149\176\229\128\188",
    NameID = 1005,
    templet = 700003,
    pTemplet = 708003
  },
  [11] = {
    ID = 4,
    checktype = 11,
    showicon = 0,
    Name = "\229\173\151\231\172\166\228\184\178",
    NameID = 1010,
    templet = 700004,
    pTemplet = 708004
  },
  [13] = {
    ID = 5,
    checktype = 13,
    showicon = 0,
    Name = "\229\184\131\229\176\148\229\128\188",
    NameID = 1014,
    templet = 700005,
    pTemplet = 708005
  },
  [17] = {
    ID = 6,
    checktype = 17,
    showicon = -1,
    Name = "\231\142\169\229\174\182",
    NameID = 1018,
    templet = 700009,
    pTemplet = 708006
  },
  [18] = {
    ID = 7,
    checktype = 18,
    showicon = -1,
    Name = "\231\142\169\229\174\182\231\187\132",
    NameID = 1019,
    templet = 700010,
    pTemplet = 708007
  },
  [24] = {
    ID = 8,
    checktype = 24,
    showicon = VisualCodeDef.selectorResource.block,
    Name = "\230\150\185\229\157\151\231\177\187\229\158\139",
    NameID = 1025,
    templet = 700011,
    pTemplet = 708008
  },
  [27] = {
    ID = 9,
    checktype = 27,
    showicon = VisualCodeDef.selectorResource.item,
    Name = "\233\129\147\229\133\183\231\177\187\229\158\139",
    NameID = 1028,
    templet = 700012,
    pTemplet = 708009
  },
  [30] = {
    ID = 10,
    checktype = 30,
    showicon = -1,
    Name = "\231\148\159\231\137\169",
    NameID = 1031,
    templet = 700013,
    pTemplet = 708010
  },
  [31] = {
    ID = 11,
    checktype = 31,
    showicon = VisualCodeDef.selectorResource.creature,
    Name = "\231\148\159\231\137\169\231\177\187\229\158\139",
    NameID = 1032,
    templet = 700014,
    pTemplet = 708011
  },
  [32] = {
    ID = 12,
    checktype = 32,
    showicon = -1,
    Name = "\231\148\159\231\137\169\231\187\132",
    NameID = 1033,
    templet = 700015,
    pTemplet = 708012
  },
  [39] = {
    ID = 13,
    checktype = 39,
    showicon = -1,
    Name = "\232\174\161\230\151\182\229\153\168",
    NameID = 1040,
    templet = 700016,
    pTemplet = 708013
  },
  [44] = {
    ID = 14,
    checktype = 44,
    showicon = VisualCodeDef.selectorResource.effect,
    Name = "\231\137\185\230\149\136\231\177\187\229\158\139",
    NameID = 1045,
    templet = 700017,
    pTemplet = 708014
  },
  [61] = {
    ID = 15,
    checktype = 61,
    showicon = -1,
    Name = "\228\189\141\231\189\174\231\187\132",
    NameID = 1062,
    templet = 700018,
    pTemplet = 708015
  },
  [62] = {
    ID = 16,
    checktype = 62,
    showicon = -1,
    Name = "\229\140\186\229\159\159\231\187\132",
    NameID = 1063,
    templet = 700019,
    pTemplet = 708016
  },
  [63] = {
    ID = 17,
    checktype = 63,
    showicon = 0,
    Name = "\230\149\176\229\128\188\231\187\132",
    NameID = 1064,
    templet = 700020,
    pTemplet = 708017
  },
  [64] = {
    ID = 18,
    checktype = 64,
    showicon = 0,
    Name = "\229\173\151\231\172\166\228\184\178\231\187\132",
    NameID = 1065,
    templet = 700021,
    pTemplet = 708018
  },
  [65] = {
    ID = 19,
    checktype = 65,
    showicon = 0,
    Name = "\229\184\131\229\176\148\229\128\188\231\187\132",
    NameID = 1066,
    templet = 700022,
    pTemplet = 708019
  },
  [66] = {
    ID = 20,
    checktype = 66,
    showicon = VisualCodeDef.selectorResource.block,
    Name = "\230\150\185\229\157\151\231\177\187\229\158\139\231\187\132",
    NameID = 1067,
    templet = 700023,
    pTemplet = 708020
  },
  [67] = {
    ID = 21,
    checktype = 67,
    showicon = VisualCodeDef.selectorResource.item,
    Name = "\233\129\147\229\133\183\231\177\187\229\158\139\231\187\132",
    NameID = 1068,
    templet = 700024,
    pTemplet = 708021
  },
  [68] = {
    ID = 22,
    checktype = 68,
    showicon = VisualCodeDef.selectorResource.creature,
    Name = "\231\148\159\231\137\169\231\177\187\229\158\139\231\187\132",
    NameID = 1069,
    templet = 700025,
    pTemplet = 708022
  },
  [69] = {
    ID = 23,
    checktype = 69,
    showicon = -1,
    Name = "\232\174\161\230\151\182\229\153\168\231\187\132",
    NameID = 1070,
    templet = 700026,
    pTemplet = 708023
  },
  [70] = {
    ID = 24,
    checktype = 70,
    showicon = VisualCodeDef.selectorResource.effect,
    Name = "\231\137\185\230\149\136\231\177\187\229\158\139\231\187\132",
    NameID = 1071,
    templet = 700027,
    pTemplet = 708024
  },
  [47] = {
    ID = 30,
    checktype = 47,
    showicon = VisualCodeDef.selectorResource.effect,
    Name = "\232\161\140\228\184\186\230\160\145\229\143\152\233\135\143\239\188\136\229\175\185\232\177\161\239\188\137",
    NameID = 1048,
    templet = 700006,
    pTemplet = 0
  },
  [105] = {
    ID = 31,
    checktype = 105,
    showicon = VisualCodeDef.selectorResource.effect,
    Name = "\232\161\140\228\184\186\230\160\145\229\143\152\233\135\143\239\188\136\229\175\185\232\177\161\231\177\187\229\158\139\239\188\137",
    NameID = 1106,
    templet = 700007,
    pTemplet = 0
  },
  [201] = {
    ID = 32,
    checktype = 201,
    showicon = VisualCodeDef.selectorResource.effect,
    Name = "\232\161\140\228\184\186\230\160\145\229\143\152\233\135\143\239\188\136\229\175\185\232\177\161\231\187\132\239\188\137",
    NameID = 1201,
    templet = 700008,
    pTemplet = 0
  }
}

function AIEditorFactory:CheckType(type)
  if type == 0 then
    return true
  end
  return varsType[type] == nil
end

function AIEditorFactory:GetVarEditIndex(checktype)
  if varsType[checktype] then
    return varsType[checktype].ID
  end
end

function AIEditorFactory:GetVarEditCfg(paramid)
  for _, val in pairs(varsType) do
    if val.NameID == paramid then
      return val
    end
  end
end

function AIEditorFactory:GetVarParamID(checktype)
  if varsType[checktype] then
    return varsType[checktype].NameID
  end
end

function AIEditorFactory:GetTempletCfg(checktype)
  return varsType[checktype]
end

function AIEditorFactory:GetVarlibDef(varid)
  if type(varid) == "number" then
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
    local def = SSLibVar and SSLibVar:GetConfigById(varid)
    if def then
      local temp1 = math.fmod(varid, 100000000)
      local vtype = math.modf(temp1 / 10000)
      local cfg = self:GetVarEditCfg(vtype)
      local data = {}
      data.name = def.name
      data.scope = 1
      data.iscloud = false
      data.isstring = cfg.ID == 4 or cfg.ID == 18 and true or false
      data.id = varid
      data.def = def.def
      local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", vtype)
      if paramCsvDef then
        data.checktype = paramCsvDef.CheckType
        data.showicon = varsType[data.checktype].showicon
      end
      return data
    end
  else
    local project = GetInst("AIProjectManager"):GetCurProject()
    local def
    if project then
      def = project:GetVariableByUUid(varid)
    end
    if def then
      local cfg = self:GetVarEditCfg(def.Type)
      local data = {}
      data.name = def.name
      data.scope = AIDefine.AIVarlibType.BlackBorad
      data.iscloud = false
      data.isstring = cfg.ID == 4 or cfg.ID == 18 and true or false
      data.id = varid
      data.def = def.defaultval
      data.checktype = cfg.checktype
      data.showicon = cfg.showicon
      return data
    end
  end
end

function AIEditorFactory:GetVarType(varid)
  if type(varid) == "number" then
    local temp1 = math.fmod(varid, 100000000)
    local vtype = math.modf(temp1 / 10000)
    return vtype
  else
    local project = GetInst("AIProjectManager"):GetCurProject()
    if project then
      local data = project:GetVariableByUUid(varid)
      if data then
        return data.Type
      end
    end
  end
end
