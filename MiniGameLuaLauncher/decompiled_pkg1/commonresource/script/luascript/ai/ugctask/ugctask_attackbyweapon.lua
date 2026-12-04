return {
  will = function()
    local objid = controller.taskparam.objid
    if not objid or objid <= -1 then
      return false
    end
    local itemId = controller.taskparam.itemId
    local projId = controller.taskparam.projId
    local frequency = controller.taskparam.frequency
    local distance = controller.taskparam.distance
    if not (itemId and projId and frequency) or not distance then
      return false
    end
    local selfObj = controller.target.get()
    local targetObj = AIFunctionMgr:getActorByObjId(selfObj, objid)
    if not targetObj or targetObj:isDead() or targetObj:needClear() then
      return false
    end
    controller.taskparam.targetObj = targetObj
    local position = targetObj:getPosition()
    local currdist = PosSquareDistanceToPos(selfObj:getPosition(), position)
    if currdist > math.pow(BLOCK_SIZE * distance, 2) then
      controller.taskparam.targetPos = position
    else
      controller.taskparam.targetPos = nil
    end
    return true
  end,
  onbeg = function()
    local selfObj = controller.target.get()
    local weaponId = controller.taskparam.itemId
    if AIFunctionMgr:getBagItemCount(selfObj, weaponId, false) <= 0 then
      AIFunctionMgr:addItemToBags(selfObj, weaponId, 1)
    end
    AIFunctionMgr:equipWeapon(selfObj, weaponId, 1)
    local targetPos = controller.taskparam.targetPos
    if targetPos ~= nil then
      local path_range = btget_path_range()
      local x, y, z = targetPos.x, targetPos.y, targetPos.z
      selfObj:getNavigator():tryMoveTo(x, y, z, 1.2, path_range)
    end
  end,
  run = function()
    local selfObj = controller.target.get()
    local targetPos = controller.taskparam.targetPos
    if targetPos ~= nil then
      local distance = controller.taskparam.distance
      local distance_ = math.pow(BLOCK_SIZE * distance, 2)
      local currdist = PosSquareDistanceToPos(selfObj:getPosition(), targetPos)
      while true do
        if not (not selfObj:getNavigator():noPath() or distance_ < currdist) or distance_ >= currdist or selfObj:getNavigator():noPath() then
          break
        end
        currdist = PosSquareDistanceToPos(selfObj:getPosition(), targetPos)
        controller.wait()
      end
    end
    local targetActor = controller.taskparam.targetObj
    AIFunctionMgr:rotateBodyToActor(selfObj, targetActor)
    if not ActorComponentCallModule(selfObj, "ActorVision", "canSeeInAICache", targetActor) then
      return controller.fail()
    end
    selfObj:stopAnim(SEQ_ATTACK)
    selfObj:playAnim(SEQ_ATTACK)
    local projId = controller.taskparam.projId
    selfObj:doProjectileAttack(targetActor, projId, 1, 0, 1, 1)
    local itemId = AIFunctionMgr:GetHoldItemId(selfObj)
    local gundef = DefMgr:getGunDef(itemId)
    if gundef and gundef.ContinuousFire == 2 then
      controller.wait()
    end
    local frequency = controller.taskparam.frequency
    controller.wait(frequency)
    return controller.success()
  end,
  onend = function()
    local selfObj = controller.target.get()
    selfObj:getNavigator():clearPathEntity()
  end,
  send_debug_data = function()
    local itemId, projId, objid, frequency, distance = btget_subparam(controller, {
      1,
      2,
      3,
      4,
      5
    })
    controller.taskparam.itemId = itemId
    controller.taskparam.projId = projId
    controller.taskparam.objid = objid
    controller.taskparam.frequency = frequency
    controller.taskparam.distance = distance
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "itemtype",
        val = {
          itemid = itemId or 0
        }
      }
      local data2 = {
        valtype = "itemtype",
        val = {
          projId = projId or 0
        }
      }
      local data3 = {
        valtype = "actor",
        val = {
          actor = objid or 0
        }
      }
      local data4 = {valtype = "val", val = frequency}
      local data5 = {valtype = "val", val = distance}
      controller.sendValToDebug({
        data1,
        data2,
        data3,
        data4,
        data5
      })
    end
  end
}
