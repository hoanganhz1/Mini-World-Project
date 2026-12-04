local DeveloperEditTriggerVarLibModel = Class("DeveloperEditTriggerVarLibModel", ClassList.UIBaseModel)

function DeveloperEditTriggerVarLibModel:Create(param)
  return ClassList.DeveloperEditTriggerVarLibModel.new(param)
end

function DeveloperEditTriggerVarLibModel:Init()
  if not self.def then
    self.def = {}
  end
  if not self.data then
    self.data = {}
  end
  self:InitDef()
  self:InitData()
end

function DeveloperEditTriggerVarLibModel:InitDef()
  self.def.datacfg = {
    global = 1,
    gmaxsize = 200,
    personal = 2,
    pmaxsize = 200,
    cmaxsize = 100,
    datalist = {
      [25] = 10,
      [26] = 10
    }
  }
  self.def.itemcfg = {
    offsetX = 0,
    offsetY = 8,
    itemHeight = 47,
    sItemHeight = 71,
    nomalAngle = -90,
    checkAngle = 0
  }
end

function DeveloperEditTriggerVarLibModel:InitData()
  self.data.curTab = self.def.datacfg.global
  self.data.varsType = {
    {
      Posid = 1,
      ID = 1,
      IsShow = 1,
      Name = "\228\189\141\231\189\174",
      NameID = 1002,
      ValType = 1,
      Def = nil,
      group = nil,
      fun = nil
    },
    {
      Posid = 3,
      ID = 2,
      IsShow = 1,
      Name = "\229\140\186\229\159\159",
      NameID = 1001,
      ValType = 1,
      Def = nil,
      group = nil,
      fun = nil
    },
    {
      Posid = 5,
      ID = 3,
      IsShow = 1,
      Name = "\230\149\176\229\128\188",
      NameID = 1005,
      ValType = 2,
      Def = 0,
      group = nil,
      fun = nil
    },
    {
      Posid = 7,
      ID = 4,
      IsShow = 1,
      Name = "\229\173\151\231\172\166\228\184\178",
      NameID = 1010,
      ValType = 3,
      Def = "",
      group = nil,
      fun = nil
    },
    {
      Posid = 9,
      ID = 5,
      IsShow = 1,
      Name = "\229\184\131\229\176\148\229\128\188",
      NameID = 1014,
      ValType = 4,
      Def = false,
      group = nil,
      fun = nil
    },
    {
      Posid = 11,
      ID = 6,
      IsShow = 1,
      Name = "\231\142\169\229\174\182",
      NameID = 1018,
      ValType = 1,
      Def = nil,
      group = nil,
      fun = nil
    },
    {
      Posid = 12,
      ID = 7,
      IsShow = 1,
      Name = "\231\142\169\229\174\182\231\187\132",
      NameID = 1019,
      ValType = 1,
      Def = nil,
      group = 1,
      fun = nil
    },
    {
      Posid = 13,
      ID = 8,
      IsShow = 1,
      Name = "\230\150\185\229\157\151\231\177\187\229\158\139",
      NameID = 1025,
      ValType = 1,
      Def = GetS(15013),
      fun = 1
    },
    {
      Posid = 15,
      ID = 9,
      IsShow = 1,
      Name = "\233\129\147\229\133\183\231\177\187\229\158\139",
      NameID = 1028,
      ValType = 1,
      Def = GetS(15013),
      fun = 2
    },
    {
      Posid = 17,
      ID = 10,
      IsShow = 1,
      Name = "\231\148\159\231\137\169",
      NameID = 1031,
      ValType = 1,
      Def = nil
    },
    {
      Posid = 19,
      ID = 11,
      IsShow = 1,
      Name = "\231\148\159\231\137\169\231\177\187\229\158\139",
      NameID = 1032,
      ValType = 1,
      Def = GetS(15013),
      fun = 4
    },
    {
      Posid = 18,
      ID = 12,
      IsShow = 1,
      Name = "\231\148\159\231\137\169\231\187\132",
      NameID = 1033,
      ValType = 1,
      Def = nil,
      group = 1
    },
    {
      Posid = 21,
      ID = 13,
      IsShow = 1,
      Name = "\232\174\161\230\151\182\229\153\168",
      NameID = 1040,
      ValType = 1,
      Def = nil
    },
    {
      Posid = 23,
      ID = 14,
      IsShow = 1,
      Name = "\231\137\185\230\149\136\231\177\187\229\158\139",
      NameID = 1045,
      ValType = 1,
      Def = GetS(15013),
      fun = 7
    },
    {
      Posid = 2,
      ID = 15,
      IsShow = 1,
      Name = "\228\189\141\231\189\174\231\187\132",
      NameID = 1062,
      ValType = 1,
      Def = nil,
      group = 1,
      fun = nil
    },
    {
      Posid = 4,
      ID = 16,
      IsShow = 1,
      Name = "\229\140\186\229\159\159\231\187\132",
      NameID = 1063,
      ValType = 1,
      Def = nil,
      group = 1,
      fun = nil
    },
    {
      Posid = 6,
      ID = 17,
      IsShow = 1,
      Name = "\230\149\176\229\128\188\231\187\132",
      NameID = 1064,
      ValType = 2,
      Def = 0,
      group = 1,
      fun = nil
    },
    {
      Posid = 8,
      ID = 18,
      IsShow = 1,
      Name = "\229\173\151\231\172\166\228\184\178\231\187\132",
      NameID = 1065,
      ValType = 3,
      Def = "",
      group = 1,
      fun = nil
    },
    {
      Posid = 10,
      ID = 19,
      IsShow = 1,
      Name = "\229\184\131\229\176\148\229\128\188\231\187\132",
      NameID = 1066,
      ValType = 4,
      Def = false,
      group = 1,
      fun = nil
    },
    {
      Posid = 14,
      ID = 20,
      IsShow = 1,
      Name = "\230\150\185\229\157\151\231\177\187\229\158\139\231\187\132",
      NameID = 1067,
      ValType = 1,
      Def = GetS(15013),
      group = 1,
      fun = 1
    },
    {
      Posid = 16,
      ID = 21,
      IsShow = 1,
      Name = "\233\129\147\229\133\183\231\177\187\229\158\139\231\187\132",
      NameID = 1068,
      ValType = 1,
      Def = GetS(15013),
      group = 1,
      fun = 2
    },
    {
      Posid = 20,
      ID = 22,
      IsShow = 1,
      Name = "\231\148\159\231\137\169\231\177\187\229\158\139\231\187\132",
      NameID = 1069,
      ValType = 1,
      Def = GetS(15013),
      group = 1,
      fun = 4
    },
    {
      Posid = 22,
      ID = 23,
      IsShow = 1,
      Name = "\232\174\161\230\151\182\229\153\168\231\187\132",
      NameID = 1070,
      ValType = 1,
      Def = nil,
      group = 1,
      fun = nil
    },
    {
      Posid = 24,
      ID = 24,
      IsShow = 1,
      Name = "\231\137\185\230\149\136\231\177\187\229\158\139\231\187\132",
      NameID = 1071,
      ValType = 1,
      Def = GetS(15013),
      group = 1,
      fun = 7
    },
    {
      Posid = 25,
      ID = 25,
      IsShow = 2,
      Name = "\230\156\137\229\186\143\229\136\151\232\161\168",
      NameID = 1084,
      ValType = 5,
      Def = "",
      group = nil,
      fun = nil
    },
    {
      Posid = 26,
      ID = 26,
      IsShow = 2,
      Name = "\230\151\160\229\186\143\229\136\151\232\161\168",
      NameID = 1085,
      ValType = 5,
      Def = "",
      group = nil,
      fun = nil
    }
  }
  for key, val in pairs(self.data.varsType) do
    local NameID = val.NameID
    local param = DefMgr:getTriggerParamDef(NameID)
    if param then
      val.Name = param.Desc
    end
  end
  self.newVarData = {}
end

function DeveloperEditTriggerVarLibModel:RefreshData()
  self.newVarData = {}
end

function DeveloperEditTriggerVarLibModel:ResetParam(param)
  local owid = param.owid
  local curOwid = self:getMapId()
  if owid ~= curOwid then
    self:SetIncomingParam(param)
    self:RefreshData()
  end
  self.modpaketid = param.sstype and param.sstype.modpacketid or ""
end

function DeveloperEditTriggerVarLibModel:getMapId()
  local param = self:GetIncomingParam()
  if param and param.owid then
    return param.owid
  end
  local owid = 0
  if ClientCurGame:isInGame() then
    owid = CurWorld:getOWID()
  else
    owid = GetOneArchiveData(SelectArchiveIndex).info.worldid
  end
  return owid
end

function DeveloperEditTriggerVarLibModel:SaveVarLibInfo(wid)
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    SSLibVar:Save(wid)
  end
end

function DeveloperEditTriggerVarLibModel:AddVarToLib(scope, vtype, cvar)
  if not (scope and vtype) or not cvar then
    return false
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar and not SSLibVar:NewVar(scope, vtype, cvar.id, cvar.name, cvar.def, cvar.iscloud) then
    assert(false)
  end
  self:SaveVarLibInfo()
  return true
end

function DeveloperEditTriggerVarLibModel:EditVarToLib(scope, vtype, cvar, seat)
  if not (scope and vtype) or not cvar then
    return false
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    if not SSLibVar:CheckLibvaridValid(scope, vtype, cvar.id) then
      assert(false)
    end
    if not SSLibVar:SetDataByCategory(cvar.id, cvar.name, cvar.def, cvar.iscloud) then
      assert(false)
    end
  end
  self:SaveVarLibInfo()
  return true
end

function DeveloperEditTriggerVarLibModel:DelVarToLib(scope, vtype, seat)
  local defInfo = self.data.varsType[vtype]
  if defInfo.ValType == 3 then
    local libvar = self:GetDataList(scope, vtype, seat)
    if libvar.id and ScriptSupportReport and ScriptSupportReport.SyncLibvarDelString then
      ScriptSupportReport:SyncLibvarDelString(libvar.id)
    end
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar and not SSLibVar:DelVarByCategory(scope, vtype, seat) then
    return false
  end
  self:SaveVarLibInfo()
end

function DeveloperEditTriggerVarLibModel:GetCurrTabType()
  return self.data.curTab
end

function DeveloperEditTriggerVarLibModel:SetCurrTabType(scope)
  self.data.curTab = scope
end

function DeveloperEditTriggerVarLibModel:GetDataList(scope, vtype, seat)
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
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
end

function DeveloperEditTriggerVarLibModel:GetVarCount(scope)
  local totalCount = 0
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    totalCount = SSLibVar:GetVarCountByCategory(scope)
  end
  return totalCount
end

function DeveloperEditTriggerVarLibModel:GetVarIdx(scope, vtype, seat)
  scope = scope and scope or self.data.curTab
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    return SSLibVar:GetLibvaridByCategory(scope, vtype, seat)
  end
end

function DeveloperEditTriggerVarLibModel:GensVarIdx(scope, vtype)
  scope = scope and scope or self.data.curTab
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    return SSLibVar:CalcNewLibvarid(scope, vtype) or 0
  end
  assert(false)
  return 0
end

function DeveloperEditTriggerVarLibModel:IsCanNewVar(scope)
  local maxCount = 0
  scope = scope and scope or self.data.curTab
  if scope == self.def.datacfg.global then
    maxCount = self.def.datacfg.gmaxsize
  elseif scope == self.def.datacfg.personal then
    maxCount = self.def.datacfg.pmaxsize
  end
  local varCount = self:GetVarCount(scope)
  return maxCount > varCount
end

function DeveloperEditTriggerVarLibModel:IsCanNewCloudVar(scope)
  if self.modpaketid and self.modpaketid ~= "" then
    return false
  end
  scope = scope and scope or self.data.curTab
  local cloudCount = 0
  local maxCount = self.def.datacfg.cmaxsize
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    cloudCount = SSLibVar:GetCVarCountByScope(scope)
  end
  return maxCount > cloudCount
end

function DeveloperEditTriggerVarLibModel:IsSameName(scope, vtype, name, seat)
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    return SSLibVar:CheckLibvarSameName(scope, vtype, name, seat)
  end
  return false
end

function DeveloperEditTriggerVarLibModel:GetTotalType(scope)
  local totalTypes = {}
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    local vartypes = SSLibVar:GetAvailableVartypesByCategory(scope)
    for _, vartype in ipairs(vartypes) do
      local type_obj = {}
      type_obj.typeId = vartype
      local name, ix = self:GetTypeNameByIdx(vartype)
      type_obj.typeName = name
      totalTypes[ix] = type_obj
    end
  end
  return totalTypes
end

function DeveloperEditTriggerVarLibModel:GetTypeNameByIdx(typeIdx)
  for idx = 1, #self.data.varsType do
    local typeItem = self.data.varsType[idx]
    if typeItem.ID == typeIdx then
      return typeItem.Name, typeItem.Posid
    end
  end
end

function DeveloperEditTriggerVarLibModel:GetDataByVarid(id)
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    return SSLibVar:GetLibvar(id)
  end
end

function DeveloperEditTriggerVarLibModel:CalcNewNameID(scope, vtype)
  if not scope or not vtype then
    return
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    local libvarid = SSLibVar:CalcNewLibvarid(scope, vtype)
    return libvarid and SSLibVar:Libvarid2Localid(libvarid)
  end
end

function DeveloperEditTriggerVarLibModel:GetModUUID()
  return self.modpaketid
end

function DeveloperEditTriggerVarLibModel:AddGroupItemValue(value, index)
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    local libvarid = self.newVarData.id
    SSLibVar:insertValueInGroup(libvarid, value, index)
  end
end

function DeveloperEditTriggerVarLibModel:RemoveGroupValueByIndex(index)
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.modpaketid)
  if SSLibVar then
    local libvarid = self.newVarData.id
    SSLibVar:RemoveGroupValueByIndex(libvarid, index)
  end
end

function DeveloperEditTriggerVarLibModel:CheckDatalistName(datatype, key, kcount)
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
  if SSLibVar then
    kcount = kcount or 1
    local keycount = 0
    local list1 = self:GetDataList(1, datatype)
    if list1 then
      local icount = #list1
      if icount >= self.def.datacfg.datalist[datatype] and not key then
        return 1
      end
      if key then
        if string.match(key, "[^a-zA-Z0-9_*]") ~= nil then
          return 2
        end
        local namecount = 0
        for k, v in pairs(list1) do
          if key and (type(v.def) == "table" and key == v.def[1] or type(v.def) == "string" and key == v.def) then
            keycount = keycount + 1
          end
        end
        if kcount < keycount then
          return 3
        end
      end
      local datalist = self:GetDataList(1, datatype == 25 and 26 or 25)
      if datalist then
        for k, v in pairs(datalist) do
          if key and (type(v.def) == "table" and key == v.def[1] or type(v.def) == "string" and key == v.def) then
            keycount = keycount + 1
          end
        end
        if kcount < keycount then
          return 4
        end
      end
    end
  end
  return 0
end
