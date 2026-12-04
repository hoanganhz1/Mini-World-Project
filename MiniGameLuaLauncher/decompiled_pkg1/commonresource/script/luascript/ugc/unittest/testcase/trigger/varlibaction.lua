local VarLibAction = ClassEx("VarLibAction", ClassList.TestCaseBase)

function VarLibAction:OnStart()
  self:PlayerVarPostion()
  self:VarLibGlobalSet()
  self:VarLibPrivateSet()
end

function VarLibAction:PlayerVarPostion()
  local v2 = GameVM.Trigger.World:getDefSpawn()
  if v2 == nil then
    self:SetIsSuccessEx(false)
    self:Log("\228\184\186\228\189\141\231\189\174\232\181\139\229\128\188: false")
    return
  end
  local posX, posY, posZ = CurMainPlayer:getPosition(0, 0, 0)
  posX, posY, posZ = CoordDivBlock(posX, posY, posZ)
  if posX ~= v2.x or posY ~= v2.y or posZ ~= v2.z then
    class.TriggerPlayerVar.new(CurMainPlayer:getUin()).Position = v2
  end
  posX, posY, posZ = CurMainPlayer:getPosition(0, 0, 0)
  posX, posY, posZ = CoordDivBlock(posX, posY, posZ)
  if posX ~= v2.x or posY ~= v2.y or posZ ~= v2.z then
    self:SetIsSuccessEx(false)
    self:Log("\228\184\186\228\189\141\231\189\174\232\181\139\229\128\188: false")
    return
  end
  self:SetIsSuccessEx(true)
  self:Log("\228\184\186\228\189\141\231\189\174\232\181\139\229\128\188: true")
end

function VarLibAction:VarLibGlobalSet()
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns("")
  if not SSLibVar then
    self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188 GetVarLibIns: false")
    self:SetIsSuccessEx(false)
    return
  end
  local numberType = SSLibVar:Varcfg2Vartype(1005)
  if not numberType then
    self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188Number Varcfg2Vartype: false")
    self:SetIsSuccessEx(false)
    return
  end
  local isCreateNew = true
  if SSLibVar:CheckLibvarSameName(SSLibClassVar.SCOPE.GLOBAL, numberType, "VarLibNumberTest") then
    isCreateNew = false
  end
  local libvarid
  if isCreateNew then
    libvarid = SSLibVar:CalcNewLibvarid(SSLibClassVar.SCOPE.GLOBAL, numberType)
    if libvarid <= 0 then
      self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188Number CalcNewLibvarid: false")
      self:SetIsSuccessEx(false)
      return
    end
    if not SSLibVar:NewVar(SSLibClassVar.SCOPE.GLOBAL, numberType, libvarid, "VarLibNumberTest", 0, false) then
      self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188Number NewVar: false")
      self:SetIsSuccessEx(false)
      return
    end
  else
    libvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.GLOBAL, numberType, "VarLibNumberTest")
  end
  local dateNumber = 20210924
  class.TriggerVarLibVar2.new(libvarid).Data = dateNumber
  local dateNumberTemp = GameVM.Trigger.VarLib2:getGlobalVarWithKey(libvarid)
  if dateNumberTemp ~= dateNumber then
    self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188Number getGlobalVarWithKey: false")
    self:SetIsSuccessEx(false)
    return
  end
  SSLibVar:DelVar(libvarid)
  local templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.GLOBAL, numberType, "VarLibNumberTest")
  if templibvarid then
    self:Log("VarLibGlobalSet DelVar number fail : false")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188Number: true")
  local stringType = SSLibVar:Varcfg2Vartype(1010)
  if not stringType then
    self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188string Varcfg2Vartype: false")
    self:SetIsSuccessEx(false)
    return
  end
  isCreateNew = true
  if SSLibVar:CheckLibvarSameName(SSLibClassVar.SCOPE.GLOBAL, stringType, "VarLibStringTest") then
    isCreateNew = false
  end
  if isCreateNew then
    libvarid = SSLibVar:CalcNewLibvarid(SSLibClassVar.SCOPE.GLOBAL, stringType)
    if libvarid <= 0 then
      self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188string CalcNewLibvarid: false")
      self:SetIsSuccessEx(false)
      return
    end
    if not SSLibVar:NewVar(SSLibClassVar.SCOPE.GLOBAL, stringType, libvarid, "VarLibStringTest", 0, false) then
      self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188string NewVar: false")
      self:SetIsSuccessEx(false)
      return
    end
  else
    libvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.GLOBAL, stringType, "VarLibStringTest")
  end
  local jamesDefend = "James_block"
  class.TriggerVarLibVar2.new(libvarid).Data = jamesDefend
  local jamesDefendTemp = GameVM.Trigger.VarLib2:getGlobalVarWithKey(libvarid)
  if jamesDefendTemp ~= jamesDefend then
    self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188string getGlobalVarWithKey: false")
    self:SetIsSuccessEx(false)
    return
  end
  SSLibVar:DelVar(libvarid)
  local templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.GLOBAL, stringType, "VarLibStringTest")
  if templibvarid then
    self:Log("VarLibGlobalSet DelVar string fail : false")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188string: true")
  local booleanType = SSLibVar:Varcfg2Vartype(1014)
  if not booleanType then
    self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188boolean Varcfg2Vartype: false")
    self:SetIsSuccessEx(false)
    return
  end
  isCreateNew = true
  if SSLibVar:CheckLibvarSameName(SSLibClassVar.SCOPE.GLOBAL, booleanType, "VarLibBooleanTest") then
    isCreateNew = false
  end
  if isCreateNew then
    libvarid = SSLibVar:CalcNewLibvarid(SSLibClassVar.SCOPE.GLOBAL, booleanType)
    if libvarid <= 0 then
      self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188boolean CalcNewLibvarid: false")
      self:SetIsSuccessEx(false)
      return
    end
    if not SSLibVar:NewVar(SSLibClassVar.SCOPE.GLOBAL, booleanType, libvarid, "VarLibBooleanTest", 0, false) then
      self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188boolean NewVar: false")
      self:SetIsSuccessEx(false)
      return
    end
  else
    libvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.GLOBAL, booleanType, "VarLibBooleanTest")
  end
  local isFriday = true
  class.TriggerVarLibVar2.new(libvarid).Data = isFriday
  local isFridayTemp = GameVM.Trigger.VarLib2:getGlobalVarWithKey(libvarid)
  if not isFridayTemp then
    self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188boolean getGlobalVarWithKey: false")
    self:SetIsSuccessEx(false)
    return
  end
  SSLibVar:DelVar(libvarid)
  local templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.GLOBAL, booleanType, "VarLibBooleanTest")
  if templibvarid then
    self:Log("VarLibGlobalSet DelVar boolean fail : false")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("\229\136\155\229\187\186\229\133\168\229\177\128\229\143\152\233\135\143\229\185\182\232\181\139\229\128\188boolean: true")
  self:SetIsSuccessEx(true)
end

function VarLibAction:VarLibPrivateSet()
  local mainPlayerUin = CurMainPlayer:getUin()
  if mainPlayerUin <= 0 then
    self:SetIsSuccessEx(false)
    self:Log("\228\184\186\231\167\129\230\156\137\229\143\152\233\135\143\232\181\139\229\128\188 CurMainPlayer:getUin: false")
    return
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns("")
  if not SSLibVar then
    self:Log("\228\184\186\231\167\129\230\156\137\229\143\152\233\135\143\232\181\139\229\128\188 GetVarLibIns: false")
    self:SetIsSuccessEx(false)
    return
  end
  local playerType = SSLibVar:Varcfg2Vartype(1018)
  if not playerType then
    self:Log("\228\184\186\231\167\129\230\156\137\229\143\152\233\135\143\232\181\139\229\128\188 Varcfg2Vartype: false")
    self:SetIsSuccessEx(false)
    return
  end
  local isCreateNew = true
  if SSLibVar:CheckLibvarSameName(SSLibClassVar.SCOPE.LOCAL, playerType, "VarLib_Player_Private_Test") then
    isCreateNew = false
  end
  local libvarid
  if isCreateNew then
    libvarid = SSLibVar:CalcNewLibvarid(SSLibClassVar.SCOPE.LOCAL, playerType)
    if libvarid <= 0 then
      self:Log("\228\184\186\231\167\129\230\156\137\229\143\152\233\135\143\232\181\139\229\128\188 CalcNewLibvarid: false")
      self:SetIsSuccessEx(false)
      return
    end
    if not SSLibVar:NewVar(SSLibClassVar.SCOPE.LOCAL, playerType, libvarid, "VarLib_Player_Private_Test", nil, false) then
      self:Log("\228\184\186\231\167\129\230\156\137\229\143\152\233\135\143\232\181\139\229\128\188 NewVar: false")
      self:SetIsSuccessEx(false)
      return
    end
  else
    libvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.LOCAL, playerType, "VarLib_Player_Private_Test")
  end
  class.TriggerVarLibVar2.new(libvarid, mainPlayerUin).PrivateData = mainPlayerUin
  local playerUin = GameVM.Trigger.VarLib2:getPrivateVarWithKey(libvarid, mainPlayerUin)
  if mainPlayerUin ~= playerUin then
    self:Log("\228\184\186\231\167\129\230\156\137\229\143\152\233\135\143\232\181\139\229\128\188 getPrivateVarWithKey: false")
    self:SetIsSuccessEx(false)
    return
  end
  SSLibVar:DelVar(libvarid)
  local templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.LOCAL, playerType, "VarLib_Player_Private_Test")
  if templibvarid then
    self:Log("VarLibPrivateSet DelVar player fail : false")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("\228\184\186\231\167\129\230\156\137\229\143\152\233\135\143\232\181\139\229\128\188: true")
  self:SetIsSuccessEx(true)
end

function VarLibAction:OnFinish()
end
