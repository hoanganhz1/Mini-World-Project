local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local p1, p2, p3, p4, p5, p6
    if TEST_TEST_TEST then
      p1, p2, p3, p4, p5, p6 = controller.subparam.weaponId, controller.subparam.projectileId, CurMainPlayer:getObjId(), controller.subparam.chargedTime, controller.subparam.frequency, controller.subparam.distance
    else
      p1, p2, p3, p4, p5, p6 = btget_subparam(controller, {
        1,
        2,
        3,
        4,
        5,
        6
      })
    end
    controller.taskparam.ugc_weaponId = p1
    controller.taskparam.ugc_projectileId = p2
    controller.taskparam.ugc_targetObjId = p3
    if p4 < 0.1 then
      p4 = 0.1
    end
    controller.taskparam.ugc_chargedTime = p4
    if p5 < 0 then
      p5 = 0
    end
    controller.taskparam.ugc_frequency = p5
    controller.taskparam.ugc_distance = p6
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "itemtype",
        val = {
          itemid = p1 or 0
        }
      }
      local data2 = {
        valtype = "itemtype",
        val = {
          itemid = p2 or 0
        }
      }
      local data3 = {
        valtype = "actor",
        val = {
          actor = p3 or 0
        }
      }
      local data4 = {valtype = "val", val = p4}
      local data5 = {valtype = "val", val = p5}
      local data6 = {valtype = "val", val = p6}
      controller.sendValToDebug({
        data1,
        data2,
        data3,
        data4,
        data5,
        data6
      })
    end
  end,
  will = function()
    local selfActor = controller.target.get("mob")
    if not selfActor or not selfActor:alive() then
      return false
    end
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, controller.taskparam.ugc_targetObjId)
    if not targetActor or not targetActor:alive() then
      return false
    end
    controller.taskparam.cache_targetActor = targetActor
    if not controller.taskparam.cache_weaponDef then
      local toolDef = DefMgr:getToolDef(controller.taskparam.ugc_weaponId)
      if not toolDef then
        return false
      end
      controller.taskparam.cache_weaponDef = toolDef
    end
    local dis_min = selfActor:getLocoMotion().m_BoundSize + targetActor:getLocoMotion().m_BoundSize + BLOCK_SIZE * 0.2
    local dis_max = selfActor:getViewDist()
    local attack_dis = math.clamp(controller.taskparam.ugc_distance * BLOCK_SIZE, dis_min, dis_max)
    controller.taskparam.cache_atkDistance = attack_dis
    local t_pos = targetActor:getPosition()
    if Pos3SquareDistToPos3(selfActor:getPosition(), t_pos) > math.pow(attack_dis, 2) then
      controller.taskparam.cache_targetPos = {
        x = t_pos.x,
        y = t_pos.y,
        z = t_pos.z
      }
      return selfActor:getNavigator():canMoveTo(t_pos.x, t_pos.y, t_pos.z, btget_path_range())
    else
      controller.taskparam.cache_targetPos = nil
      return true
    end
  end,
  onbeg = function()
    local selfActor = controller.target.get("mob")
    local handItemId = controller.taskparam.ugc_weaponId
    if AIFunctionMgr:getBagItemCount(selfActor, handItemId, false) <= 0 then
      AIFunctionMgr:addItemToBags(selfActor, handItemId, 1)
    end
    AIFunctionMgr:equipWeapon(selfActor, handItemId, 1)
    if controller.taskparam.cache_targetPos then
      local targetActor = controller.taskparam.cache_targetActor
      local t_pos = controller.taskparam.cache_targetPos
      selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, 1, btget_path_range())
      selfActor:keepLookAt(targetActor, 10, 10)
    end
  end,
  run = function()
    local selfActor = controller.target.get("mob")
    local targetActor = controller.taskparam.cache_targetActor
    local attack_dis = controller.taskparam.cache_atkDistance
    if controller.taskparam.cache_targetPos then
      local t_pos = controller.taskparam.cache_targetPos
      local checkTag = Pos3SquareDistToPos3(selfActor:getPosition(), t_pos) <= math.pow(attack_dis, 2) or selfActor:getNavigator():noPath()
      if not checkTag then
        controller.wait_until(function()
          if not t_pos then
            return true
          end
          return Pos3SquareDistToPos3(selfActor:getPosition(), t_pos) <= math.pow(attack_dis, 2) or selfActor:getNavigator():noPath()
        end)
        selfActor:getNavigator():clearPathEntity()
      end
    end
    controller.taskparam.cache_targetPos = nil
    AIFunctionMgr:rotateBodyToActor(selfActor, targetActor)
    if not ActorComponentCallModule(selfActor, "ActorVision", "canSeeInAICache", targetActor) then
      return controller.fail()
    end
    local weaponId = AIFunctionMgr:GetHoldItemId(selfActor)
    if weaponId ~= controller.taskparam.ugc_weaponId then
      return controller.fail()
    end
    selfActor:setDirectSwitchAni(true)
    AIFunctionMgr:setFlagBit(selfActor, ACTOR_ANIM_FLAG_SHOOT, true, false)
    controller.taskparam.cache_onwaitForcharge = true
    controller.wait(controller.taskparam.ugc_chargedTime)
    controller.taskparam.cache_onwaitForcharge = false
    if controller.taskparam.cache_onwaitCheckFail then
      AIFunctionMgr:setFlagBit(selfActor, ACTOR_ANIM_FLAG_SHOOT, false, false)
      return controller.fail()
    end
    local power = controller.taskparam.ugc_chargedTime / controller.taskparam.cache_weaponDef.AccumulatorTime
    power = math.clamp(power, 0, 1)
    selfActor:doProjectileAttack(targetActor, controller.taskparam.ugc_projectileId, power, 0, 1, 1)
    AIFunctionMgr:setFlagBit(selfActor, ACTOR_ANIM_FLAG_SHOOT, false, false)
    controller.wait(controller.taskparam.ugc_frequency)
    return controller.success()
  end,
  onwait = function()
    local selfActor = controller.target.get("mob")
    local targetActor = controller.taskparam.cache_targetActor
    if not targetActor or not targetActor:alive() then
      return false
    end
    selfActor:keepLookAt(targetActor, 10, 10)
    if controller.taskparam.cache_targetPos then
      local t_pos = controller.taskparam.cache_targetPos
      if Pos3SquareDistToPos3(targetActor:getPosition(), t_pos) > math.pow(BLOCK_SIZE, 2) then
        t_pos = targetActor:getPosition()
        if selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, 1, btget_path_range()) then
          controller.taskparam.cache_targetPos = {
            x = t_pos.x,
            y = t_pos.y,
            z = t_pos.z
          }
        else
          return false
        end
      end
    end
    if controller.taskparam.cache_onwaitForcharge then
      AIFunctionMgr:rotateBodyToActor(selfActor, targetActor)
      if Pos3SquareDistToPos3(selfActor:getPosition(), targetActor:getPosition()) > math.pow(controller.taskparam.cache_atkDistance, 2) then
        controller.taskparam.cache_onwaitCheckFail = true
        return false
      end
      if not ActorComponentCallModule(selfActor, "ActorVision", "canSeeInAICache", targetActor) then
        controller.taskparam.cache_onwaitCheckFail = true
        return false
      end
      controller.taskparam.cache_onwaitCheckFail = false
    end
    return true
  end,
  onend = function()
    local selfActor = controller.target.get("mob")
    selfActor:getNavigator():clearPathEntity()
    selfActor:stopLookAt()
    selfActor:setDirectSwitchAni(false)
    controller.taskparam.cache_targetActor = nil
    controller.taskparam.cache_atkDistance = nil
    controller.taskparam.cache_targetPos = nil
    controller.taskparam.cache_onwaitForcharge = nil
    controller.taskparam.cache_onwaitCheckFail = nil
  end
}
