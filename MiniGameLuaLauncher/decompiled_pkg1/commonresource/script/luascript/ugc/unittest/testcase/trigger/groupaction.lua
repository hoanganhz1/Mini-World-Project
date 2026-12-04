local GroupAction = ClassEx("GroupAction", ClassList.TestCaseBase)

function GroupAction:OnStart()
  local myselfUin = CurMainPlayer:getUin()
  if myselfUin <= 0 then
    self:SetIsSuccessEx(false)
    self:Log("GroupAction CurMainPlayer:getUin: false")
    return
  end
  self.myselfUin = myselfUin
  self:AddPrivateBoolGroup()
  self:AddPrivateActorGroup()
  self:DoPrivateGroup()
  self:DoPublicGroup()
end

function GroupAction:GetLibIdAndGroupId(scope, vartype, name)
  if scope ~= SSLibClassVar.SCOPE.LOCAL and scope ~= SSLibClassVar.SCOPE.GLOBAL or type(vartype) ~= "number" or type(name) ~= "string" then
    self:Log("GetLibIdAndGroupId: param error")
    self:SetIsSuccessEx(false)
    return 0, 0
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns("")
  if not SSLibVar then
    self:Log("GetLibIdAndGroupId: false")
    self:SetIsSuccessEx(false)
    return 0, 0
  end
  local isCreateNew = true
  if SSLibVar:CheckLibvarSameName(scope, vartype, name) then
    isCreateNew = false
  end
  local libvarid
  if isCreateNew then
    libvarid = SSLibVar:CalcNewLibvarid(scope, vartype)
    if libvarid <= 0 then
      self:Log("GetLibIdAndGroupId CalcNewLibvarid: false")
      self:SetIsSuccessEx(false)
      return 0, 0
    end
    if not SSLibVar:NewVar(scope, vartype, libvarid, name, {}, false) then
      self:Log("GetLibIdAndGroupId NewVar: false")
      self:SetIsSuccessEx(false)
      return 0, 0
    end
  else
    libvarid = SSLibVar:FindLibvaridByName(scope, vartype, name)
  end
  local playerId = self.myselfUin
  if scope == SSLibClassVar.SCOPE.GLOBAL then
    playerId = 0
  end
  local var = SSLibVar:Get(playerId, libvarid)
  if not var then
    self:Log("GetLibIdAndGroupId SSLibVar:Get: false")
    self:SetIsSuccessEx(false)
    return 0, 0
  end
  local id = var:GetValue(playerId, libvarid)
  if not id then
    self:Log("GetLibIdAndGroupId id is nil: false")
    self:SetIsSuccessEx(false)
    return 0, 0
  end
  self:Log("GetLibIdAndGroupId: true")
  self:SetIsSuccessEx(true)
  return libvarid, id
end

function GroupAction:AddPrivateBoolGroup()
  if not GameVM then
    self:Log("AddPrivateBoolGroup GameVM is nil: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group or not GameVM.Trigger.Group.insertInGroup then
    self:Log("AddPrivateBoolGroup GameVM.Trigger.Group or Trigger.Group.insertInGroup is nil: false")
    self:SetIsSuccessEx(false)
    return
  end
  local libvarid, groupid = self:GetLibIdAndGroupId(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.BOOLEANGROUP, "TestBooleanGroup")
  local insertValue = true
  local value1 = {
    libvarid,
    self.myselfUin
  }
  local value2 = {val = insertValue, stype = 1014}
  local ret = GameVM.Trigger.Group:insertInGroup(value1, value2)
  if ret == ErrorCode.FAILED then
    self:Log("AddPrivateBoolGroup insertInGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(groupid, insertValue)
  if not ret then
    self:Log("AddPrivateBoolGroup CheckObjIn: false")
    self:SetIsSuccessEx(false)
    return
  end
  local SSLibVar = SSMgrResource:GetVarLibIns("")
  SSLibVar:DelVar(libvarid)
  local templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.BOOLEANGROUP, "TestBooleanGroup")
  if templibvarid then
    self:Log("AddPrivateBoolGroup DelVar fail: false")
    self:SetIsSuccessEx(false)
  end
  self:Log("AddPrivateBoolGroup insertInGroup: true")
  self:SetIsSuccessEx(true)
end

function GroupAction:AddPrivateActorGroup()
  if not GameVM then
    self:Log("AddPrivateActorGroup GameVM is nil: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Creature.createActor then
    self:Log("AddPrivateActorGroup createActor: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Creature.getLastCreateCreatureObjId then
    self:Log("AddPrivateActorGroup getLastCreateCreatureObjId: false")
    self:SetIsSuccessEx(false)
    return
  end
  local objId = GameVM.Trigger.Creature:getLastCreateCreatureObjId()
  if objId == nil then
    local posX, posY, posZ = CurMainPlayer:getPosition(0, 0, 0)
    posX, posY, posZ = CoordDivBlock(posX, posY, posZ)
    local createActorPos = {
      y = posY,
      x = posX,
      z = posZ
    }
    GameVM.Trigger.Creature:createActor(createActorPos, 1, 3402, 0)
    objId = GameVM.Trigger.Creature:getLastCreateCreatureObjId()
    if objId == nil then
      self:Log("AddPrivateActorGroup createActor: false")
      self:SetIsSuccessEx(false)
      return
    end
  end
  if not GameVM.Trigger.Group.insertInGroup then
    self:Log("AddPrivateActorGroup insertInGroup is nil: false")
    self:SetIsSuccessEx(false)
    return
  end
  local libvarid, groupid = self:GetLibIdAndGroupId(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.CREATUREGROUP, "TestCreatureGroup")
  local value1 = {
    libvarid,
    self.myselfUin
  }
  local value2 = {val = objId, stype = 1031}
  local ret = GameVM.Trigger.Group:insertInGroup(value1, value2)
  if ret == ErrorCode.FAILED then
    self:Log("AddPrivateActorGroup insertInGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrCreatureGroup and SSMgrCreatureGroup:CheckObjIn(groupid, objId)
  if not ret then
    self:Log("AddPrivateActorGroup CheckObjIn: false")
    self:SetIsSuccessEx(false)
    return
  end
  local SSLibVar = SSMgrResource:GetVarLibIns("")
  SSLibVar:DelVar(libvarid)
  local templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.CREATUREGROUP, "TestCreatureGroup")
  if templibvarid then
    self:Log("AddPrivateActorGroup DelVar fail: false")
    self:SetIsSuccessEx(false)
  end
  if not GameVM.Trigger.Creature.killActor then
    self:Log("AddPrivateActorGroup killActor: false")
    self:SetIsSuccessEx(false)
    return
  end
  GameVM.Trigger.Creature:killActor(objId)
  self:Log("AddPrivateActorGroup insertInGroup: true")
  self:SetIsSuccessEx(true)
end

function GroupAction:DoPrivateGroup()
  if not GameVM.Trigger.Group then
    self:Log("DoPrivateGroup Group is nil: false")
    self:SetIsSuccessEx(false)
    return
  end
  local libvarid, id = self:GetLibIdAndGroupId(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.STRINGGROUP, "TestStringGroup")
  local insertStrValue = "hello, world"
  local value1 = {
    libvarid,
    self.myselfUin
  }
  local value2 = {val = insertStrValue, stype = 1010}
  if not GameVM then
    self:Log("DoPrivateGroup GameVM is nil: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.insertInGroup then
    self:Log("DoPrivateGroup insertInGroup is nil: false")
    self:SetIsSuccessEx(false)
    return
  end
  local ret = GameVM.Trigger.Group:insertInGroup(value1, value2)
  if ret == ErrorCode.FAILED then
    self:Log("DoPrivateGroup insertInGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(id, insertStrValue)
  if not ret then
    self:Log("DoPrivateGroup CheckObjIn: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.insertAnyValue then
    self:Log("DoPrivateGroup insertAnyValue: false")
    self:SetIsSuccessEx(false)
    return
  end
  local insertIndex = 1
  local insertAnyValue = "nice to meet you"
  local value3 = {val = insertAnyValue, stype = 1010}
  ret = GameVM.Trigger.Group:insertAnyValue(value1, insertIndex, value3)
  if ret == ErrorCode.FAILED then
    self:Log("DoPrivateGroup insertAnyValue: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(id, insertAnyValue)
  if not ret then
    self:Log("DoPrivateGroup CheckObjIn: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.replaceVlue then
    self:Log("DoPrivateGroup replaceVlue: false")
    self:SetIsSuccessEx(false)
    return
  end
  local replaceStr = "whats up james"
  local value4 = {val = replaceStr, stype = 1010}
  ret = GameVM.Trigger.Group:replaceVlue(value1, value3, value4)
  if not ret then
    self:Log("DoPrivateGroup replaceVlue fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(id, replaceStr)
  if not ret then
    self:Log("DoPrivateGroup replaceVlue CheckObjIn: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.sortGroup then
    self:Log("DoPrivateGroup sortGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  local value5 = SORT.UP
  ret = GameVM.Trigger.Group:sortGroup(value1, value5)
  if not ret then
    self:Log("DoPrivateGroup sortGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.getGroupValueByNo then
    self:Log("DoPrivateGroup getGroupValueByNo: false")
    self:SetIsSuccessEx(false)
    return
  end
  local firstValue = GameVM.Trigger.Group:getGroupValueByNo(value1, 1)
  if ErrorCode.FAILED == firstValue then
    self:Log("DoPrivateGroup getGroupValueByNo fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.removeValueByIndex then
    self:Log("DoPrivateGroup removeValueByIndex: false")
    self:SetIsSuccessEx(false)
    return
  end
  local removeIndex = 1
  ret = GameVM.Trigger.Group:removeValueByIndex(value1, removeIndex)
  if not ret then
    self:Log("DoPrivateGroup removeValueByIndex fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  local afterDelFirstValue = GameVM.Trigger.Group:getGroupValueByNo(value1, 1)
  if ErrorCode.FAILED == afterDelFirstValue then
    self:Log("DoPrivateGroup getGroupValueByNo afterDelFirstValue fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  if afterDelFirstValue == firstValue then
    self:Log("DoPrivateGroup removeValueByIndex fail: false")
    self:SetIsSuccessEx(false)
  end
  local shortLifeVar = "I am born for remove"
  value6 = {val = shortLifeVar, stype = 1010}
  ret = GameVM.Trigger.Group:insertInGroup(value1, value6)
  if ret == ErrorCode.FAILED then
    self:Log("DoPrivateGroup insertInGroup again: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.removeValueByValue then
    self:Log("DoPrivateGroup removeValueByValue: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.Group:removeValueByValue(value1, value6)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup removeValueByValue fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(id, shortLifeVar)
  if ret then
    self:Log("DoPrivateGroup removeValueByValue CheckObjIn: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.setGroupValueByNo then
    self:Log("DoPrivateGroup setGroupValueByNo: false")
    self:SetIsSuccessEx(false)
    return
  end
  local updateStr = "the first value is change to greentea"
  local updateValue = {val = updateStr, stype = 1010}
  GameVM.Trigger.Group:setGroupValueByNo(value1, 1, updateValue)
  firstValue = GameVM.Trigger.Group:getGroupValueByNo(value1, 1)
  if ErrorCode.FAILED == firstValue then
    self:Log("DoPrivateGroup getGroupValueByNo before fail : false")
    self:SetIsSuccessEx(false)
    return
  end
  if firstValue ~= updateStr then
    self:Log("DoPrivateGroup setGroupValueByNo fail : false")
    self:SetIsSuccessEx(false)
  end
  if not GameVM.Trigger.Group.deleteValueByNo then
    self:Log("DoPrivateGroup deleteValueByNo: false")
    self:SetIsSuccessEx(false)
    return
  end
  local delIndex = 1
  ret = GameVM.Trigger.Group:deleteValueByNo(value1, delIndex)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup deleteValueByNo: false")
    self:SetIsSuccessEx(false)
    return
  end
  afterDelFirstValue = GameVM.Trigger.Group:getGroupValueByNo(value1, 1)
  if ErrorCode.FAILED == afterDelFirstValue then
    self:Log("DoPrivateGroup getGroupValueByNo after fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  if firstValue == afterDelFirstValue then
    self:Log("DoPrivateGroup deleteValueByNo fail: false")
    self:SetIsSuccessEx(false)
  end
  local varForDeleteStr = "boom shake it. put you hands up"
  local varForDelete = {val = varForDeleteStr, stype = 1010}
  ret = GameVM.Trigger.Group:insertInGroup(value1, varForDelete)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup deleteValue insertInGroup fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.Group:insertInGroup(value1, varForDelete)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup deleteValue insertInGroup fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.deleteValue then
    self:Log("DoPrivateGroup deleteValue: false")
    self:SetIsSuccessEx(false)
    return
  end
  local value7 = {val = varForDeleteStr, stype = 1010}
  ret = GameVM.Trigger.Group:deleteValue(value1, value7)
  if not ret then
    self:Log("DoPrivateGroup deleteValue fail: false")
    self:SetIsSuccessEx(false)
  end
  ret = GameVM.Trigger.Group:removeValueByIndex(value1, removeIndex)
  if not ret then
    self:Log("DoPrivateGroup removeValueByIndex for clearNoValue fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.clearNoValue then
    self:Log("DoPrivateGroup clearNoValue: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.Group:clearNoValue(value1)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup clearNoValue fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  firstValue = GameVM.Trigger.Group:getGroupValueByNo(value1, 1)
  if ErrorCode.FAILED == firstValue then
    self:Log("DoPrivateGroup getGroupValueByNo before fail : false")
    self:SetIsSuccessEx(false)
    return
  end
  if firstValue ~= nil then
    self:Log("DoPrivateGroup clearNoValue after fail : false")
    self:SetIsSuccessEx(false)
    return
  end
  local str1Libvarid, str1Groupid = self:GetLibIdAndGroupId(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.STRINGGROUP, "TestStringGroup1")
  local otherGroupStr1 = "welcome to magic world 1"
  ret = self:AddStrValueToGroup(SSLibClassVar.SCOPE.LOCAL, str1Libvarid, str1Groupid, otherGroupStr1)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup AddStrValueToGroup fail 1: false")
    self:SetIsSuccessEx(false)
    return
  end
  local otherGroupStr2 = "welcome to magic world 2"
  ret = self:AddStrValueToGroup(SSLibClassVar.SCOPE.LOCAL, str1Libvarid, str1Groupid, otherGroupStr2)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup AddStrValueToGroup fail 2: false")
    self:SetIsSuccessEx(false)
    return
  end
  local str2Libvarid, str2Groupid = self:GetLibIdAndGroupId(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.STRINGGROUP, "TestStringGroup2")
  local otherGroupStr3 = "welcome to robot world 1"
  ret = self:AddStrValueToGroup(SSLibClassVar.SCOPE.LOCAL, str2Libvarid, str2Groupid, otherGroupStr3)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup AddStrValueToGroup fail 3: false")
    self:SetIsSuccessEx(false)
    return
  end
  local otherGroupStr4 = "welcome to robot world 2"
  ret = self:AddStrValueToGroup(SSLibClassVar.SCOPE.LOCAL, str2Libvarid, str2Groupid, otherGroupStr4)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup AddStrValueToGroup fail 4: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.addGroup then
    self:Log("DoPrivateGroup addGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  local value8 = {
    str1Libvarid,
    self.myselfUin
  }
  ret = GameVM.Trigger.Group:addGroup(value1, value8)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup addGroup fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(id, otherGroupStr1)
  if not ret then
    self:Log("DoPrivateGroup addGroup CheckObjIn fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.insertGroup then
    self:Log("DoPrivateGroup insertGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  local value9 = {
    str2Libvarid,
    self.myselfUin
  }
  ret = GameVM.Trigger.Group:insertGroup(value1, insertIndex, value9)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup insertGroup fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(id, otherGroupStr3)
  if not ret then
    self:Log("DoPrivateGroup insertGroup CheckObjIn fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.removeGroup then
    self:Log("DoPrivateGroup removeGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.Group:removeGroup(value1, value8)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup removeGroup fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(id, otherGroupStr1)
  if ret then
    self:Log("DoPrivateGroup removeGroup CheckObjIn fail: false")
    self:SetIsSuccessEx(false)
  end
  if not GameVM.Trigger.Group.deleteGroup then
    self:Log("DoPrivateGroup deleteGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.Group:deleteGroup(value1, value9)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup deleteGroup fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(id, otherGroupStr3)
  if ret then
    self:Log("DoPrivateGroup deleteGroup CheckObjIn fail: false")
    self:SetIsSuccessEx(false)
  end
  if not GameVM.Trigger.Group.clearGroup then
    self:Log("DoPrivateGroup clearGroup: false")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.Group:clearGroup(value1)
  if ErrorCode.FAILED == ret then
    self:Log("DoPrivateGroup clearGroup fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Group.getGrouplength then
    self:Log("DoPrivateGroup getGrouplength: false")
    self:SetIsSuccessEx(false)
    return
  end
  local groupCount = GameVM.Trigger.Group:getGrouplength(value1)
  if 0 < groupCount then
    self:Log("DoPrivateGroup clearGroup fail: false")
    self:SetIsSuccessEx(false)
  end
  local SSLibVar = SSMgrResource:GetVarLibIns("")
  SSLibVar:DelVar(libvarid)
  SSLibVar:DelVar(str1Libvarid)
  SSLibVar:DelVar(str2Libvarid)
  local templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.STRINGGROUP, "TestStringGroup")
  if templibvarid then
    self:Log("DoPrivateGroup DelVar fail 1: false")
    self:SetIsSuccessEx(false)
  end
  templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.STRINGGROUP, "TestStringGroup1")
  if templibvarid then
    self:Log("DoPrivateGroup DelVar fail 2: false")
    self:SetIsSuccessEx(false)
  end
  templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.LOCAL, SSClassVar.VARTYPE.STRINGGROUP, "TestStringGroup2")
  if templibvarid then
    self:Log("DoPrivateGroup DelVar fail 3: false")
    self:SetIsSuccessEx(false)
  end
  self:Log("DoPrivateGroup: true")
  self:SetIsSuccessEx(true)
end

function GroupAction:AddStrValueToGroup(scope, libvarid, groupid, stringValue)
  if scope ~= SSLibClassVar.SCOPE.LOCAL and scope ~= SSLibClassVar.SCOPE.GLOBAL or type(libvarid) ~= "number" or libvarid <= 0 or type(groupid) ~= "number" or groupid <= 0 or type(stringValue) ~= "string" or stringValue == "" then
    return ErrorCode.FAILED
  end
  local value1 = {
    libvarid,
    self.myselfUin
  }
  if scope == SSLibClassVar.SCOPE.GLOBAL then
    value1 = {libvarid}
  end
  local value2 = {val = stringValue, stype = 1010}
  if not GameVM then
    self:Log("AddStrValueToGroup GameVM is nil: false")
    self:SetIsSuccessEx(false)
    return ErrorCode.FAILED
  end
  if not GameVM.Trigger.Group.insertInGroup then
    self:Log("AddStrValueToGroup insertInGroup is nil: false")
    self:SetIsSuccessEx(false)
    return ErrorCode.FAILED
  end
  local ret = GameVM.Trigger.Group:insertInGroup(value1, value2)
  if ret == ErrorCode.FAILED then
    self:Log("AddStrValueToGroup insertInGroup: false")
    self:SetIsSuccessEx(false)
    return ErrorCode.FAILED
  end
  ret = SSMgrValueGroup and SSMgrValueGroup:CheckObjIn(groupid, stringValue)
  if not ret then
    self:Log("AddStrValueToGroup CheckObjIn: false")
    self:SetIsSuccessEx(false)
    return ErrorCode.FAILED
  end
  return ErrorCode.OK
end

function GroupAction:DoPublicGroup()
  if not GameVM then
    self:Log("DoPublicGroup GameVM is nil: false")
    self:SetIsSuccessEx(false)
    return
  end
  local libvarid, groupid = self:GetLibIdAndGroupId(SSLibClassVar.SCOPE.GLOBAL, SSClassVar.VARTYPE.STRINGGROUP, "TestStringGroup3")
  if libvarid == 0 or groupid == 0 then
    self:Log("DoPublicGroup libvarid or groupid is zero: false")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.Trigger.Player or not GameVM.Trigger.Player.getPlayerName then
    self:Log("DoPublicGroup getPlayerName: false")
    self:SetIsSuccessEx(false)
    return
  end
  local playerName = GameVM.Trigger.Player:getPlayerName(self.myselfUin)
  local ret = self:AddStrValueToGroup(SSLibClassVar.SCOPE.GLOBAL, libvarid, groupid, playerName)
  if ErrorCode.FAILED == ret then
    self:Log("DoPublicGroup AddStrValueToGroup fail: false")
    self:SetIsSuccessEx(false)
    return
  end
  local SSLibVar = SSMgrResource:GetVarLibIns("")
  SSLibVar:DelVar(libvarid)
  local templibvarid = SSLibVar:FindLibvaridByName(SSLibClassVar.SCOPE.GLOBAL, SSClassVar.VARTYPE.STRINGGROUP, "TestStringGroup3")
  if templibvarid then
    self:Log("DoPublicGroup DelVar fail : false")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("DoPublicGroup success")
  self:SetIsSuccessEx(true)
end

function GroupAction:OnFinish()
end
