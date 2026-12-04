if not class then
  return
end
class.define("AICommon", {
  constructor = function(self)
  end,
  __getAttrType = function(self, attTypeId)
    local result = BTService:GetEnumValue(attTypeId)
    if result == nil then
      return -1
    end
    return result
  end,
  __getObjTypeAndResId = function(self, typeObj)
    local typeId, resId = typeObj, 0
    if type(typeObj) == "table" then
      typeId, resId = typeObj[1], typeObj[2]
    end
    local objType = BTService:GetEnumValue(typeId)
    return objType, resId
  end,
  __getActorByObjid = function(self, objid)
    objid = tonumber(objid)
    if type(objid) ~= "number" then
      return nil
    end
    if CurWorld then
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      return actor
    end
  end,
  __getObjId = function(self, objid)
    if type(objid) == "table" then
      return objid.actor
    end
    return objid
  end,
  getPosition = function(self, objid)
    if type(objid) == "table" then
      objid = objid.actor
    end
    if not objid or objid <= 0 or not BTService then
      return {
        x = 0,
        y = 0,
        z = 0
      }
    end
    local ret, posx, posy, posz = BTService:GetSSObj("Actor"):getPosition(objid)
    if ret == ErrorCode.OK then
      return {
        x = posx,
        y = posy,
        z = posz
      }
    end
    return {
      x = 0,
      y = 0,
      z = 0
    }
  end,
  getTeamEnumId = function(self, id)
    local result = BTService:GetEnumValue(id)
    if result ~= nil then
      return result
    end
    return -1
  end,
  getTeamRelationsId = function(self, id)
    local result = BTService:GetEnumValue(id)
    if result ~= nil then
      return 1000 + result
    end
    return -1
  end,
  getNearestActorObjId = function(self, objid, rangeType, range, campId, typeId)
    if not objid or objid <= 0 then
      return -1
    end
    local newrType = BTService:GetFactorType(rangeType)
    newrType = newrType or 1
    local actorType, resId = self:__getObjTypeAndResId(typeId)
    if CurWorld then
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      local ret, findObjId = AIFunctionMgr:newfindNearestObjIdBySpecifyType(0, actor, newrType, range, campId, actorType, resId or 0)
      if ret then
        local fActor = CurWorld:getActorMgr():findActorByWID(findObjId)
        if ActorComponentCallModule(actor, "ActorVision", "canSeeInAICache", fActor) then
          return findObjId
        end
      end
    end
    return -1
  end,
  getNearActorObjIdList = function(self, objid, rangeType, range, campId, typeId)
    if not objid or objid <= 0 then
      return -1
    end
    local newrType = BTService:GetFactorType(rangeType)
    newrType = newrType or 1
    local actorType, resId = self:__getObjTypeAndResId(typeId)
    if CurWorld then
      local objList = std.vector_double_()
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      local ret = AIFunctionMgr:findNearObjListBySpecifyType(objList, actor, newrType, range, campId, actorType, resId or 0)
      if ret then
        local objList_ret = std.vector_double_()
        for i = 0, objList:size() - 1 do
          local fActor = CurWorld:getActorMgr():findActorByWID(objList[i])
          if ActorComponentCallModule(actor, "ActorVision", "canSeeInAICache", fActor) then
            objList_ret:push_back(objList[i])
          end
        end
        return objList_ret
      end
    end
    return -1
  end,
  getNearActorCount = function(self, objid, rangeType, range, campId, typeId)
    if not objid or objid <= 0 then
      return 0
    end
    local newrType = BTService:GetFactorType(rangeType)
    newrType = newrType or 1
    local actorType, resId = self:__getObjTypeAndResId(typeId)
    if CurWorld then
      local objList = std.vector_double_()
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      local ret = AIFunctionMgr:findNearObjListBySpecifyType(objList, actor, newrType, range, campId, actorType, resId or 0)
      if ret then
        local objList_ret = {}
        for i = 0, objList:size() - 1 do
          local fActor = CurWorld:getActorMgr():findActorByWID(objList[i])
          if ActorComponentCallModule(actor, "ActorVision", "canSeeInAICache", fActor) then
            table.insert(objList_ret, objList[i])
          end
        end
        return #objList_ret
      end
    end
    return 0
  end,
  getAreaActorObjIdList = function(self, objid, areaId, campId, typeId)
    if not objid or objid <= 0 then
      return -1
    end
    local actorType, resId = self:__getObjTypeAndResId(typeId)
    if CurWorld and BTService then
      local objList = std.vector_double_()
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      local succ, posbeg, posend = BTService:GetSSObj("Area"):getAreaRectRange(areaId)
      if succ then
        local x1 = posbeg.x * BLOCK_SIZE
        local y1 = posbeg.y * BLOCK_SIZE
        local z1 = posbeg.z * BLOCK_SIZE
        local x2 = posend.x * BLOCK_SIZE
        local y2 = posend.y * BLOCK_SIZE
        local z2 = posend.z * BLOCK_SIZE
        local ret = AIFunctionMgr:findNearObjListByArea(objList, actor, x1, y1, z1, x2, y2, z2, campId, actorType, resId or 0)
        if ret then
          local objList_ret = std.vector_double_()
          for i = 0, objList:size() - 1 do
            local fActor = CurWorld:getActorMgr():findActorByWID(objList[i])
            if ActorComponentCallModule(actor, "ActorVision", "canSeeInAICache", fActor) then
              objList_ret:push_back(objList[i])
            end
          end
          return objList_ret
        end
      end
    end
    return -1
  end,
  getAttr = function(self, objId, attType)
    local ret, gameobjtype = BTService:GetSSObj("Actor"):getObjType(objId)
    if ret == ErrorCode.OK then
      local objtype = GameActorTypeToObjType[gameobjtype]
      if objtype then
        if objType == OBJ_TYPE.OBJTYPE_CREATURE then
          return self:getActorAttr(objId, attType)
        elseif objType == OBJ_TYPE.OBJTYPE_PLAYER then
          return self:getPlayerAttr(objId, attType)
        elseif objType == OBJ_TYPE.OBJTYPE_DROPITEM or OBJ_TYPE.OBJTYPE_MISSILE then
          return self:getItemAttr(objId, attType)
        end
      end
    end
    return -1
  end,
  getActorAttr = function(self, objId, attTypeId)
    objId = self:__getObjId(objId)
    local attType = self:__getAttrType(attTypeId)
    if attType == -1 then
      return -1
    end
    local ret, att = BTService:GetSSObj("Mob"):getAtt(objId, attType)
    if ret == ErrorCode.OK then
      return att
    end
    return -1
  end,
  getActorType = function(self, actorType)
    return {730002, actorType}
  end,
  getCreatrueResId = function(self, objid)
    if not objid then
      return -1
    end
    if type(objid) == "table" then
      objid = objid.actor
    end
    local selfObj = self:__getActorByObjid(objid)
    if not selfObj then
      return -1
    end
    return selfObj:getDefID()
  end,
  getPlayerAttr = function(self, objId, attTypeId)
    objId = self:__getObjId(objId)
    local attType = self:__getAttrType(attTypeId)
    if attType == -1 then
      return -1
    end
    local ret, att = BTService:GetSSObj("Player"):getAtt(objId, attType)
    if ret == ErrorCode.OK then
      return att
    end
    return -1
  end,
  getItemAttr = function(self, objId, attTypeId)
    objId = self:__getObjId(objId)
    local attType = self:__getAttrType(attTypeId)
    if attType == -1 then
      return -1
    end
    local ret, att = BTService:GetSSObj("Item"):GetAttr(objId, attType)
    if ret == ErrorCode.OK then
      return att
    end
    return -1
  end,
  getItemType = function(self, itemType)
    return {730003, itemType}
  end,
  setPlayerAttr = function(self, playerid, attrtype, value)
    if not playerid or playerid == 0 then
      return
    end
    BTService:GetSSObj("Player"):setAtt(playerid, value, attrtype)
  end,
  getHours = function(self)
    local ret, curHour = BTService:GetSSObj("World"):getHours()
    if ret == ErrorCode.OK then
      return curHour
    end
    return -1
  end,
  getTimerTime = function(self, timeid)
    local realId = timeid
    if type(timeid) == "table" then
      realId = timeid.timerid
    end
    if not realId then
      return -1
    end
    local ret, runtime = BTService:GetSSObj("MiniTimer"):getTimerTime(realId)
    if ret == ErrorCode.OK then
      return runtime
    end
    return -1
  end,
  calcDistance = function(self, pos1, pos2)
    if not (type(pos1) == "table" and pos1.x and pos1.y) or not pos1.z then
      return -1
    end
    if not (type(pos2) == "table" and pos2.x and pos2.y) or not pos2.z then
      return -1
    end
    local ok, length = BTService:GetSSObj("World"):calcDistance(pos1.x, pos1.y, pos1.z, pos2.x, pos2.y, pos2.z)
    if ok == ErrorCode.OK then
      return length
    end
    return -1
  end,
  getBtreeBoolValue = function(self, objid, btreeid, bbkey)
    return -1
  end,
  getBtreeNumberValue = function(self, objid, btreeid, bbkey)
    return -1
  end,
  getRandomNumber = function(self, minVal, maxVal)
    if not minVal or not maxVal then
      return -1
    end
    return math.random(minVal, maxVal)
  end,
  __getGroupRandomValue = function(self, bb, vartype, libvarid)
    if not libvarid or not bb then
      return
    end
    if type(libvarid) == "string" then
      return bb.getGroupRandomValue(libvarid)
    else
      local valueGroup = BTService:GetSSObj("ValueGroup")
      if not valueGroup then
        return
      end
      local ret, objval = valueGroup:getGroupRandomValue(vartype, libvarid)
      if ret == ErrorCode.OK then
        return objval
      end
    end
  end,
  __getGroupValueByIndex = function(self, bb, vartype, libvarid, index)
    if not (libvarid and index) or not bb then
      return
    end
    if type(libvarid) == "string" then
      if bb then
        return bb.getGroupData(libvarid, index)
      end
    else
      local VarLib2 = BTService:GetSSObj("VarLib2")
      if not VarLib2 then
        return
      end
      local ret, newid = VarLib2:getLibVar(0, libvarid)
      if newid then
        libvarid = newid
      else
        return
      end
      local valueGroup = BTService:GetSSObj("ValueGroup")
      if not valueGroup then
        return
      end
      local ret, objval = valueGroup:getGroupValueByNo(vartype, libvarid, index)
      if ret == ErrorCode.OK then
        return objval
      end
    end
  end,
  getGroupRandomPos = function(self, bb, libvarid)
    local position = self:__getGroupRandomValue(bb, VARTYPE.SITEGROUP, libvarid)
    if not position then
      return -1
    end
    return position
  end,
  getGroupPosByIndex = function(self, bb, libvarid, index)
    local position = self:__getGroupValueByIndex(bb, VARTYPE.SITEGROUP, libvarid, index)
    if not position then
      return -1
    end
    return position
  end,
  getGroupRandomNumber = function(self, bb, libvarid)
    local valnum = self:__getGroupRandomValue(bb, VARTYPE.NUMBERGROUP, libvarid)
    if not valnum then
      return nil
    end
    return valnum
  end,
  getGroupNumberByIndex = function(self, bb, libvarid, index)
    local valnum = self:__getGroupValueByIndex(bb, VARTYPE.NUMBERGROUP, libvarid, index)
    if not valnum then
      return nil
    end
    return valnum
  end,
  getGroupRandomObj = function(self, bb, libvarid)
    local objid = self:__getGroupRandomValue(bb, VARTYPE.CREATURETYPEGROUP, libvarid)
    if not objid then
      return -1
    end
    return objid
  end,
  getGroupObjByIndex = function(self, bb, libvarid, index)
    local objid = self:__getGroupValueByIndex(bb, VARTYPE.CREATURETYPEGROUP, libvarid, index)
    if not objid then
      return -1
    end
    return objid
  end,
  getGroupRandomArea = function(self, bb, libvarid)
    local areaid = self:__getGroupRandomValue(bb, VARTYPE.AREAGROUP, libvarid)
    if not areaid then
      return -1
    end
    return areaid
  end,
  getGroupAreaByIndex = function(self, bb, libvarid, index)
    local areaid = self:__getGroupValueByIndex(bb, VARTYPE.AREAGROUP, libvarid, index)
    if not areaid then
      return -1
    end
    return areaid
  end,
  getGlobalVar = function(self, libvarid)
    if not libvarid then
      return
    end
    local VarLib2 = BTService:GetSSObj("VarLib2")
    if not VarLib2 then
      return
    end
    local ret, objval = VarLib2:getLibVar(0, libvarid)
    if ret == ErrorCode.OK then
      return objval
    end
  end,
  setGlobalVar = function(self, libvarid, param)
    if not libvarid or param.value == nil then
      return
    end
    local VarLib2 = BTService:GetSSObj("VarLib2")
    if not VarLib2 then
      return
    end
    local ret = VarLib2:setLibVar(0, libvarid, param.value)
    return ret
  end,
  setGroupObjByIndex = function(self, libvarid, index, param)
    if not libvarid or not index then
      return false
    end
    if type(libvarid) == "number" and param.value ~= nil then
      local vartype
      local varcfg = math.floor(libvarid / 10000)
      varcfg = varcfg % 10000
      if SSLibClassVar.CFGTOVARTYPE[varcfg] then
        vartype = SSLibClassVar.CFGTOVARTYPE[varcfg]
      end
      local VarLib2 = BTService:GetSSObj("VarLib2")
      if not VarLib2 then
        return
      end
      local ret, newid = VarLib2:getLibVar(0, libvarid)
      if newid then
        libvarid = newid
      else
        return false
      end
      local valueGroup = BTService:GetSSObj("ValueGroup")
      if not valueGroup then
        return
      end
      local value = param.value
      local ret = valueGroup:setGroupValueByNo(vartype, libvarid, index, value)
      if ret == ErrorCode.OK then
        return true
      end
    elseif param.value ~= nil and param.controller and param.controller.bb then
      local value = param.value
      return param.controller.bb.setGroupData(libvarid, index, value)
    end
    return false
  end,
  getPackbackItemCount = function(self, objid, itemid)
    if not objid or not itemid then
      return -1
    end
    if type(objid) == "table" then
      objid = objid.actor
    end
    local selfObj = self:__getActorByObjid(objid)
    if not selfObj then
      return 0
    end
    if selfObj:getObjType() == OBJ_TYPE_ROLE then
      local backpack = BTService:GetSSObj("Backpack")
      local bartype1 = BACKPACK_TYPE.SHORTCUT
      local bartype2 = BACKPACK_TYPE.INVENTORY
      local ret1, num1 = backpack:getItemNumByBackpackBar(objid, bartype1, itemid)
      local ret2, num2 = backpack:getItemNumByBackpackBar(objid, bartype2, itemid)
      if ret1 == ErrorCode.FAILED or ret2 == ErrorCode.FAILED then
        return 0
      end
      return num1 + num2
    end
    local itemCount = AIFunctionMgr:getBagItemCount(selfObj, itemid)
    return itemCount
  end,
  getObjTeam = function(self, objid)
    if not objid then
      return -1
    end
    if type(objid) == "table" then
      objid = objid.actor
    end
    local selfObj = self:__getActorByObjid(objid)
    if not selfObj then
      return -1
    end
    local pActorLiving = tolua.cast(selfObj, "ActorLiving")
    if not pActorLiving then
      return -1
    end
    return pActorLiving:getTeam()
  end,
  getObjResType = function(self, objid)
    if not objid then
      return -1
    end
    if type(objid) == "table" then
      objid = objid.actor
    end
    local selfObj = self:__getActorByObjid(objid)
    if not selfObj then
      return -1
    end
    return selfObj:getDefID()
  end,
  getObjSpawnPos = function(self, objid)
    if not objid then
      return -1
    end
    if type(objid) == "table" then
      objid = objid.actor
    end
    local selfObj = self:__getActorByObjid(objid)
    if not selfObj then
      return -1
    end
    if selfObj.getSpawnPoint then
      local spwanPos = selfObj:getSpawnPoint()
      local spx, spy, spz = CoordDivBlock(spwanPos.x, spwanPos.y, spwanPos.z)
      return {
        x = spx,
        y = spy,
        z = spz
      }
    elseif WorldMgr and WorldMgr.getSpawnPoint ~= nil then
      local x, y, z = WorldMgr:getSpawnPoint(0, 0, 0)
      return {
        x = x,
        y = y,
        z = z
      }
    end
    return nil
  end,
  getNearestBlockPos = function(self, objid, range, blockid)
    if not objid then
      return -1
    end
    if type(objid) == "table" then
      objid = objid.actor
    end
    local selfObj = self:__getActorByObjid(objid)
    if not selfObj then
      return -1
    end
    local ret, x, y, z = AIFunctionMgr:GetNearestBlockPos(selfObj, blockid, range, 0, 0, 0)
    if ret then
      return {
        x = x,
        y = y,
        z = z
      }
    end
    return -1
  end,
  xyzToPos = function(self, x, y, z)
    if type(x) == "number" and type(y) == "number" and type(z) == "number" then
      return {
        x = x,
        y = y,
        z = z
      }
    end
    return -1
  end,
  __hasXYZ = function(self, pos)
    if type(pos) ~= "table" then
      return false
    end
    if type(pos.x) == "number" and type(pos.y) == "number" and type(pos.z) == "number" then
      return true
    end
    return false
  end,
  getPosOffset = function(self, newpos, x, y, z)
    if not self:__hasXYZ(newpos) then
      return nil
    end
    x = x or 0
    y = y or 0
    z = z or 0
    return {
      x = newpos.x + x,
      y = newpos.y + y,
      z = newpos.z + z
    }
  end,
  getTheMoonPos = function(self)
    local mx, my, mz = 0, 0, 0
    if CurWorld then
      local dir = CurWorld:getMoonDirection()
      mx, my, mz = dir.x * 7000, dir.y * 7000, dir.z * 7000
    end
    return {
      x = mx,
      y = my,
      z = mz
    }
  end,
  getPosValByAxis = function(self, newpos, axisType)
    if type(newpos) ~= "table" then
      return
    end
    local xyz = _G.TriggerFactorToEnum[axisType]
    if not xyz then
      return
    end
    return newpos[xyz]
  end,
  createAreaByPos = function(self, srcpos, x, y, z)
    if srcpos.x == 0 and srcpos.y == 0 and srcpos.z == 0 then
      return -1
    end
    local dim = {
      x = x or 0,
      y = y or 0,
      z = z or 0
    }
    local ret, areaid = BTService:GetSSObj("Area"):createAreaRect(srcpos, dim)
    if ret == ErrorCode.OK then
      return areaid
    end
    return -1
  end,
  mathOperate = function(self, num1, optype, num2)
    local operate = _G.TriggerFactorToEnum[optype]
    if not operate then
      return nil
    end
    if operate == "+" then
      return BTService:mathAdd(num1, num2)
    elseif operate == "-" then
      return BTService:mathSub(num1, num2)
    elseif operate == "*" then
      return BTService:mathMultiply(num1, num2)
    elseif operate == "/" then
      return BTService:mathDivide(num1, num2)
    end
  end,
  BTGetMsgValById = function(self, eventid, index)
    return BTGetMsgValById(eventid, index)
  end,
  getWeaponComboNumber = function(self, weaponId)
    if type(weaponId) ~= "number" then
      return 1
    end
    local toolDef = DefMgr:getToolDef(weaponId)
    if toolDef then
      local attackDefNum = 0
      for i = 0, MAX_ATTACK_CONFIG - 1 do
        if toolDef.AtkComboSeq[i] then
          attackDefNum = attackDefNum + 1
        else
          break
        end
      end
      if 0 < attackDefNum then
        return attackDefNum
      end
    end
    return 1
  end,
  getActorHoldItemId = function(self, objid)
    if not objid or objid <= 0 then
      return 0
    end
    local actor = self:__getActorByObjid(objid)
    if not actor then
      return 0
    end
    return AIFunctionMgr:GetHoldItemId(actor)
  end,
  getRandomPosInArea = function(self, areaId)
    if type(areaId) == "number" and CurWorld and SSMgrArea then
      local isOK, bx, by, bz, ex, ey, ez = SSMgrArea:GetAreaRectRange(areaId, 0, 0, 0, 0, 0, 0)
      if isOK then
        local airBlockArr = {}
        for _x = bx, ex do
          for _y = by, ey do
            for _z = bz, ez do
              if CurWorld:getBlockID(_x, _y, _z) == BLOCK_AIR then
                table.insert(airBlockArr, {
                  _x,
                  _y,
                  _z
                })
              end
            end
          end
        end
        if next(airBlockArr) then
          local blockPos = airBlockArr[math.random(#airBlockArr)]
          local cx, cy, cz = BlockCenterCoord(blockPos[1], blockPos[2], blockPos[3])
          return {
            x = cx,
            y = cy,
            z = cz
          }
        end
      end
    end
  end,
  getNearestPlayerObjId = function(self, objid, rangeType, range, campId)
    return self:getNearestActorObjId(objid, rangeType, range, campId, 730001)
  end,
  getNearestCreatrueObjId = function(self, objid, rangeType, range, campId, actorId)
    local actorType = self:getActorType(actorId)
    return self:getNearestActorObjId(objid, rangeType, range, campId, actorType)
  end,
  getNearestItemObjId = function(self, objid, rangeType, range, itemId)
    local itemType = self:getItemType(itemId)
    return self:getNearestActorObjId(objid, rangeType, range, 0, itemType)
  end,
  getNearPlayerObjIdList = function(self, objid, rangeType, range, campId)
    return self:getNearActorObjIdList(objid, rangeType, range, campId, 730001)
  end,
  getNearCreatureObjIdList = function(self, objid, rangeType, range, campId, actorId)
    local actorType = self:getActorType(actorId)
    return self:getNearActorObjIdList(objid, rangeType, range, campId, actorType)
  end,
  getNearItemObjIdList = function(self, objid, rangeType, range, campId, itemId)
    local itemType = self:getItemType(itemId)
    return self:getNearActorObjIdList(objid, rangeType, range, 0, itemType)
  end,
  getNearPlayerCount = function(self, objid, rangeType, range, campId)
    return self:getNearActorCount(objid, rangeType, range, campId, 730001)
  end,
  getNearCreatrueCount = function(self, objid, rangeType, range, campId, actorId)
    local actorType = self:getActorType(actorId)
    return self:getNearActorCount(objid, rangeType, range, campId, actorType)
  end,
  getNearItemCount = function(self, objid, rangeType, range, itemId)
    local itemType = self:getItemType(itemId)
    return self:getNearActorCount(objid, rangeType, range, 0, itemType)
  end,
  getAreaPlayerObjIdList = function(self, objid, areaId, campId)
    return self:getAreaActorObjIdList(objid, areaId, campId, 730001)
  end,
  getAreaCreatureObjIdList = function(self, objid, areaId, campId, actorId)
    local actorType = self:getActorType(actorId)
    return self:getAreaActorObjIdList(objid, areaId, campId, actorType)
  end,
  getAreaItemObjIdList = function(self, objid, areaId, itemId)
    local itemType = self:getItemType(itemId)
    return self:getAreaActorObjIdList(objid, areaId, 0, itemType)
  end,
  getBlockBright = function(self, blockpos)
    if not self:__hasXYZ(blockpos) then
      return 0
    end
    if CurWorld and CurWorld.getBlockBright then
      local newpos = WCoord(blockpos.x, blockpos.y, blockpos.z)
      return CurWorld:getBlockBright(newpos)
    end
    return 0
  end,
  getActorBright = function(self, objid)
    if not objid then
      return -1
    end
    if type(objid) == "table" then
      objid = objid.actor
    end
    local selfObj = self:__getActorByObjid(objid)
    if not selfObj then
      return 0
    end
    return selfObj:getBrightness(0)
  end,
  player2Obj = function(self, objid)
    return objid
  end,
  monster2Obj = function(self, objid)
    return objid
  end,
  projectile2Obj = function(self, objid)
    return objid
  end,
  dropItem2Obj = function(self, objid)
    return objid
  end,
  getObjWithKey = function(self, uuid)
    local ObjectLib = BTService:GetSSObj("ObjectLib")
    local ret, val = ObjectLib:getAreaData(uuid)
    if ret == ErrorCode.OK then
      return val
    end
    local ret, val = ObjectLib:getPositionData(uuid)
    if ret == ErrorCode.OK then
      return val
    end
    local ret, val = ObjectLib:getLivingData(uuid)
    if ret == ErrorCode.OK then
      return val
    end
    if math.floor(uuid / 10000000) == 5 then
      local ret, val = ObjectLib:getItemData(uuid)
      if ret == ErrorCode.OK then
        return val
      end
    end
    if math.floor(uuid / 10000000) == 4 then
      return uuid
    end
  end
}, class.Base)
