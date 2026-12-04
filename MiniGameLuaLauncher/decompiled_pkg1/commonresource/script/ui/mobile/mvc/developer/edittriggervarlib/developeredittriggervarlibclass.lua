DeveloperVarLibClass = {
  Scope = {1, 2},
  TypeDef = {
    {
      Type = 1002,
      Name = "\228\189\141\231\189\174",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1001,
      Name = "\229\140\186\229\159\159",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1005,
      Name = "\230\149\176\229\128\188",
      ValType = 2,
      Def = 0
    },
    {
      Type = 1010,
      Name = "\229\173\151\231\172\166\228\184\178",
      ValType = 3,
      Def = ""
    },
    {
      Type = 1014,
      Name = "\229\184\131\229\176\148\229\128\188",
      ValType = 4,
      Def = false
    },
    {
      Type = 1018,
      Name = "\231\142\169\229\174\182",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1019,
      Name = "\231\142\169\229\174\182\231\187\132",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1025,
      Name = "\230\150\185\229\157\151\231\177\187\229\158\139",
      ValType = 1,
      Def = GetS(15013),
      fun = 1
    },
    {
      Type = 1028,
      Name = "\233\129\147\229\133\183\231\177\187\229\158\139",
      ValType = 1,
      Def = GetS(15013),
      fun = 2
    },
    {
      Type = 1031,
      Name = "\231\148\159\231\137\169",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1032,
      Name = "\231\148\159\231\137\169\231\177\187\229\158\139",
      ValType = 1,
      Def = GetS(15013),
      fun = 4
    },
    {
      Type = 1033,
      Name = "\231\148\159\231\137\169\231\187\132",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1040,
      Name = "\232\174\161\230\151\182\229\153\168",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1045,
      Name = "\231\137\185\230\149\136\231\177\187\229\158\139",
      ValType = 1,
      Def = GetS(15013),
      fun = 7
    },
    {
      Type = 1062,
      Name = "\228\189\141\231\189\174\231\187\132",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1063,
      Name = "\229\140\186\229\159\159\231\187\132",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1064,
      Name = "\230\149\176\229\128\188\231\187\132",
      ValType = 1,
      Def = 0
    },
    {
      Type = 1065,
      Name = "\229\173\151\231\172\166\228\184\178\231\187\132",
      ValType = 1,
      Def = ""
    },
    {
      Type = 1066,
      Name = "\229\184\131\229\176\148\229\128\188\231\187\132",
      ValType = 1,
      Def = false
    },
    {
      Type = 1067,
      Name = "\230\150\185\229\157\151\231\177\187\229\158\139\231\187\132",
      ValType = 1,
      Def = GetS(15013),
      fun = 1
    },
    {
      Type = 1068,
      Name = "\233\129\147\229\133\183\231\177\187\229\158\139\231\187\132",
      ValType = 1,
      Def = GetS(15013),
      fun = 2
    },
    {
      Type = 1069,
      Name = "\231\148\159\231\137\169\231\177\187\229\158\139\231\187\132",
      ValType = 1,
      Def = GetS(15013),
      fun = 4
    },
    {
      Type = 1070,
      Name = "\232\174\161\230\151\182\229\153\168\231\187\132",
      ValType = 1,
      Def = nil
    },
    {
      Type = 1071,
      Name = "\231\137\185\230\149\136\231\177\187\229\158\139\231\187\132",
      ValType = 1,
      Def = GetS(15013),
      fun = 7
    },
    {
      Type = 1084,
      Name = "\230\156\137\229\186\143\229\136\151\232\161\168",
      ValType = 1,
      Def = GetS(15013)
    },
    {
      Type = 1085,
      Name = "\230\151\160\229\186\143\229\136\151\232\161\168",
      ValType = 1,
      Def = GetS(15013)
    }
  },
  CreateVarID = function(self, scope, type)
  end,
  ParseVarType = function(self, id)
  end,
  VarTypeToUIType = function(self, vtype)
  end,
  GetScopeTypeVar = function(self, scope, type)
  end
}

function DeveloperVarLibClass:GetScopeTypeVar(scope, type)
  if not self.UiCtrl then
    self:Init()
  end
  local info
  if scope and type and self.UiCtrl.model.data.dataList[scope] and self.UiCtrl.model.data.dataList[scope][type] then
    info = self.UiCtrl.model.data.dataList[scope][type]
  end
  return info
end

function DeveloperVarLibClass:CheckScope(scope)
  if type(scope) == "number" then
    local scopeDef = self.Scope
    for i = 1, #scopeDef do
      if scopeDef[i] == scope then
        return true
      end
    end
  end
  return false
end

function DeveloperVarLibClass:CheckVarType(vtype)
  if type(vtype) == "number" then
    local typeDef = self.TypeDef
    for i = 1, #typeDef do
      if typeDef[i].Type == vtype then
        return true
      end
    end
  end
  return false
end

function DeveloperVarLibClass:CheckVarID(site)
  if type(site) == "number" then
    return true
  end
  return false
end

function DeveloperVarLibClass:CreateVarID(scope, vtype, site)
  if scope and self:CheckScope(scope) and vtype and self:CheckVarType(vtype) and site and self:CheckVarID(site) then
    local id = scope * 100000000 + vtype * 10000 + site
    return id
  else
    return nil
  end
end

function DeveloperVarLibClass:ParseVarType(id)
  id = tonumber(id)
  if id and 100000000 < id then
    local scope = math.modf(id / 100000000)
    local temp1 = math.fmod(id, 100000000)
    local vtype = math.modf(temp1 / 10000)
    local site = math.fmod(temp1, 10000)
    if scope and self:CheckScope(scope) and vtype and self:CheckVarType(vtype) and site and self:CheckVarID(site) then
      return scope, vtype, site
    else
      return nil
    end
  end
end

function DeveloperVarLibClass:VarTypeToUIType(vtype)
  local uiSeat = 0
  for k, v in pairs(self.TypeDef) do
    uiSeat = uiSeat + 1
    if v.Type == vtype then
      break
    end
  end
  return uiSeat
end
