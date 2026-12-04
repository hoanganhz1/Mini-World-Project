local instance
local AIEditorSelectorVarlibData = ClassEx("AIEditorSelectorVarlibData")

function AIEditorSelectorVarlibData:GetInst()
  if instance == nil then
    instance = ClassList.AIEditorSelectorVarlibData.instance()
  end
  return instance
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
local varDataCfg = {
  global = 1,
  gmaxsize = 200,
  personal = 2,
  pmaxsize = 200
}

function AIEditorSelectorVarlibData:InitMopkg()
  self.modpaketid = GetInst("VisualCodeUIHelper"):GetCurUUID() or ""
  if self.modpaketid == ModMgr:getMapDefaultModUUID() then
    self.modpaketid = ""
  end
  if self.modpaketid ~= "" then
    local moddesc = ModMgr:getMapModByUUID(self.modpaketid)
    if not moddesc then
      self.modpaketid = ""
    end
  end
end

function AIEditorSelectorVarlibData:GetModPaketId()
  return self.modpaketid
end

function AIEditorSelectorVarlibData:CheckType(type)
  if type == 0 then
    return true
  end
  return varsType[type] == nil
end

function AIEditorSelectorVarlibData:GetVarEditIndex(checktype)
  if varsType[checktype] then
    return varsType[checktype].ID
  end
end

function AIEditorSelectorVarlibData:GetData(scope, vtype, seat)
  if scope == AIDefine.AIVarlibType.GameVarlib then
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
    local dataList = SSLibVar and SSLibVar:GetCategory()
    if not scope and not vtype and not seat then
      return dataList
    end
    local typeList
    if scope and dataList then
      typeList = dataList[scope]
    end
    if not vtype and not seat then
      return typeList
    end
    local varsList
    if vtype and typeList then
      varsList = typeList[vtype]
    end
    if not seat then
      return varsList
    end
    local varItem
    if seat and varsList then
      varItem = varsList[seat]
    end
    return varItem
  else
    local project = GetInst("AIProjectManager"):GetCurProject()
    if project then
      local data = project:GetVariable(vtype)
      if data then
        return data
      end
    end
  end
end

function AIEditorSelectorVarlibData:fulltitledata(data, paramid, id)
  local paramname = ""
  local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
  if paramCsvDef then
    paramname = paramCsvDef.Name
  end
  table.insert(data, {name = paramname, itype = 1})
  table.insert(data, {itype = 3, vartype = id})
end

function AIEditorSelectorVarlibData:GetDataByType(scope, type)
  local data = {}
  if type == 0 then
    for k, v in pairs(varsType) do
      local cfg = varsType[type]
      if cfg then
        self:fulltitledata(data, cfg.NameID, cfg.ID)
        local vardata = self:GetData(scope, scope == AIDefine.AIVarlibType.GameVarlib and cfg.ID or cfg.NameID)
        if vardata then
          for i = 1, #vardata do
            local t = copy_table(vardata[i])
            t.itype = 2
            t.checktype = type
            t.showicon = cfg.showicon
            table.insert(data, t)
          end
        end
      end
    end
  else
    local cfg = varsType[type]
    if cfg then
      self:fulltitledata(data, cfg.NameID, cfg.ID)
      local vardata = self:GetData(scope, scope == AIDefine.AIVarlibType.GameVarlib and cfg.ID or cfg.NameID)
      if vardata then
        for i = 1, #vardata do
          local t = copy_table(vardata[i])
          t.itype = 2
          t.checktype = type
          t.showicon = cfg.showicon
          table.insert(data, t)
        end
      end
    end
  end
  return data
end

function AIEditorSelectorVarlibData:GetVarTypeData()
  local dataList = {}
  for k, v in pairs(varsType) do
    local cfg = v
    local data = {}
    if cfg then
      data.ID = cfg.ID
      data.checktype = cfg.checktype
      data.paramID = cfg.NameID
      local paramname = ""
      local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", data.paramID)
      if paramCsvDef then
        data.name = paramCsvDef.Name
      end
      table.insert(dataList, data)
    end
  end
  return dataList
end

function AIEditorSelectorVarlibData:GetTempletCfg(checktype)
  return varsType[checktype]
end

function AIEditorSelectorVarlibData:GetVarlibDef(varid)
  if not self.modpaketid then
    self:InitMopkg()
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  local def = SSLibVar and SSLibVar:GetConfigById(varid)
  if def then
    local data = {}
    data.name = def.name
    data.scope = math.floor(varid / 100000000) == 2
    data.iscloud = def.iscloud
    data.isstring = self:IsStringType(def.vartype)
    data.id = varid
    data.def = def.def
    local temp1 = math.fmod(varid, 100000000)
    local vtype = math.modf(temp1 / 10000)
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", vtype)
    if paramCsvDef then
      data.checktype = paramCsvDef.CheckType
      data.showicon = varsType[data.checktype].showicon
    end
    return data
  end
end

function AIEditorSelectorVarlibData:GetDataByTypeEx(scope, itype)
  local data = {}
  local cfg = varsType[itype]
  if cfg then
    local vardata = self:GetData(scope, scope == AIDefine.AIVarlibType.GameVarlib and cfg.ID or cfg.NameID)
    if vardata then
      for i = 1, #vardata do
        local t = copy_table(vardata[i])
        t.paramid = cfg.NameID
        table.insert(data, t)
      end
    end
  end
  return data
end

function AIEditorSelectorVarlibData:GetPrivateCheckType(paramid)
  local csvDef = GetInst("VCBlockCfgMgr"):GetBlocDataByID(paramid)
  if csvDef and csvDef.output then
    return csvDef.output
  end
  return 0
end

function AIEditorSelectorVarlibData:IsCanNewVar(scope, id)
  do return true end
  local maxCount = 0
  if scope == varDataCfg.global then
    maxCount = varDataCfg.gmaxsize
  elseif scope == varDataCfg.personal then
    maxCount = varDataCfg.pmaxsize
  end
  local varCount = self:GetVarCount(scope)
  local isValid = maxCount > varCount
  local isListValid = true
  if 25 <= id and varDataCfg.datalist[id] then
    maxCount = varDataCfg.datalist[id]
    local list = self:GetData(varDataCfg.global, id)
    if list then
      isListValid = maxCount > #list
    end
    if not isListValid then
      local str = string.gsub(id == 25 and GetS(15023) or GetS(15024), "@1", maxCount)
      ShowGameTips(str)
      return isListValid
    end
  end
  if not isValid then
    local sTitle = scope == 1 and GetS(15000) or GetS(15001)
    ShowGameTips(sTitle .. GetS(12025))
  end
  return isValid
end

function AIEditorSelectorVarlibData:IsCanNewCloudVar(scope)
  if self.modpaketid and self.modpaketid ~= "" then
    return false
  end
  if scope == varDataCfg.global then
    return false
  end
  local cloudCount = 0
  local maxCount = varDataCfg.cmaxsize
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    cloudCount = SSLibVar:GetCVarCountByScope(scope)
  end
  return maxCount > cloudCount
end

function AIEditorSelectorVarlibData:GetVarCount(scope)
  local totalCount = 0
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    totalCount = SSLibVar:GetVarCountByCategory(scope)
  end
  return totalCount
end

function AIEditorSelectorVarlibData:IsStringType(type)
  return type == 4 or type == 18
end
