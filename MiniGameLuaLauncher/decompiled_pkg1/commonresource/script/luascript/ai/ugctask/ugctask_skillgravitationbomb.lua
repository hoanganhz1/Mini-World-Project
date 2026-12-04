local attractVal, attractDistance, threatDistance, attractTime = 15, 5, 5, 2.5
local effectAttract, soundAttract, animAttract = 3069, 10175, SEQ_ATTTACT_POWER
local effectBomb, soundBomb, animBomb = "particles/nengliang_baozha.ent", "misc.pollution", SEQ_ATTTACT_BOMB

local function funcMotionChange(actorFrome, actorTo, power)
  local fromePos = actorFrome:getPosition():toVector3()
  local toPos = actorTo:getPosition():toVector3()
  local motion = Rainbow.Vector3f(toPos.x - fromePos.x, toPos.y - fromePos.y, toPos.z - fromePos.z)
  motion = motion:GetNormalizedSafe()
  motion.x = motion.x * power
  motion.y = motion.y * power
  motion.z = motion.z * power
  actorFrome:setMotionChange(motion)
end

local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local targetObjId
    if TEST_TEST_TEST then
      targetObjId = CurMainPlayer:getObjId()
    else
      targetObjId = btget_subparam(controller, {1})
    end
    controller.taskparam.ugc_targetObjId = targetObjId
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local send_data = {data1}
      controller.sendValToDebug(send_data)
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
    if targetActor:isInvulnerable(selfActor) then
      return false
    end
    if Pos3SquareDistToPos3(selfActor:getPosition(), targetActor:getPosition()) > math.pow(BLOCK_SIZE * threatDistance, 2) then
      return false
    end
    controller.taskparam.cache_targetActor = targetActor
    return true
  end,
  onbeg = function()
    local selfActor = controller.target.get("mob")
    local selfActorPos = selfActor:getPosition()
    controller.taskparam.cache_selfActorPos = {
      x = selfActorPos.x,
      y = selfActorPos.y,
      z = selfActorPos.z
    }
  end,
  run = function()
    local selfActor = controller.target.get("mob")
    local targetActor = controller.taskparam.cache_targetActor
    local itemsVector = AIFunctionMgr:SelectNearItems(selfActor, targetActor:getPosition(), BLOCK_SIZE * attractDistance)
    local itemsArray = {}
    for i = 0, itemsVector:size() - 1 do
      local actorItem = itemsVector[i]
      table.insert(itemsArray, actorItem:getObjId())
    end
    controller.taskparam.cache_itemsArray = itemsArray
    local livingsVertor = AIFunctionMgr:SelectNearLivings(selfActor, targetActor:getPosition(), BLOCK_SIZE * attractDistance)
    local livingArray = {}
    for i = 0, livingsVertor:size() - 1 do
      local actorLiving = livingsVertor[i]
      if actorLiving ~= selfActor then
        table.insert(livingArray, actorLiving:getObjId())
      end
    end
    controller.taskparam.cache_livingArray = livingArray
    local ss_actor = BTService:GetSSObj("Actor")
    local selfActorObjId = selfActor:getObjId()
    ss_actor:playBodyEffectById(selfActorObjId, effectAttract)
    ss_actor:playSoundEffectById(selfActorObjId, soundAttract, selfActor:getSoundVolume() * 100, selfActor:getSoundPitch(), true)
    selfActor:playAnim(animAttract, false, 127, 0)
    controller.taskparam.cache_attractSuccess = true
    controller.wait(attractTime)
    ss_actor:stopBodyEffectById(selfActorObjId, effectAttract)
    ss_actor:stopSoundEffectById(selfActorObjId, soundAttract)
    selfActor:stopAnim(animAttract)
    if controller.taskparam.cache_attractSuccess then
      selfActor:playAnim(animBomb, false, 127, 1)
      controller.wait(0.4)
      local selfActorPos = selfActor:getPosition()
      local atkDistance = selfActor:getLivingAttrib():getAttackPoint(ATTACK_EXPLODE, 2)
      CurWorld:createExplosionWithPath(selfActor, WCoord(selfActorPos.x, selfActorPos.y + BLOCK_SIZE * 0.5, selfActorPos.z), atkDistance, false, true, 0, 0, soundBomb, effectBomb)
      selfActor:setNeedClear()
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onwait = function()
    local selfActor = controller.target.get("mob")
    local selfActorPos = selfActor:getPosition()
    controller.taskparam.cache_selfActorPos = {
      x = selfActorPos.x,
      y = selfActorPos.y,
      z = selfActorPos.z
    }
    local selfLocoMotion = selfActor:getLocoMotion()
    local selfBoundSize, selfBoundHeight = selfLocoMotion.m_BoundSize, selfLocoMotion.m_BoundHeight
    local targetActor = controller.taskparam.cache_targetActor
    if not targetActor or not targetActor:alive() then
      controller.taskparam.cache_attractSuccess = false
      return false
    end
    if Pos3SquareDistToPos3(selfActor:getPosition(), targetActor:getPosition()) > math.pow(BLOCK_SIZE * threatDistance, 2) then
      controller.taskparam.cache_attractSuccess = false
      return false
    else
      if type(controller.taskparam.cache_itemsArray) == "table" then
        local itemsArray = controller.taskparam.cache_itemsArray
        local itemsPendingRemove = {}
        for i, v in ipairs(itemsArray) do
          local actorItem = AIFunctionMgr:getActorByObjId(selfActor, v)
          local actorItemReal
          if actorItem and actorItem:alive() then
            actorItemReal = tolua.cast(actorItem, "ClientItem")
          end
          if actorItemReal then
            local dist = actorItemReal:getLocoMotion().m_BoundSize + selfBoundSize + BLOCK_SIZE * 0.1
            if Pos3SquareDistToPos3(actorItemReal:getPosition(), selfActor:getPosition()) > math.pow(dist, 2) then
              funcMotionChange(actorItemReal, selfActor, attractVal)
            else
              actorItemReal:setMotionChange(0, 0, 0)
              local realNum = AIFunctionMgr:addItemToBags(selfActor, actorItemReal:getItemID(), actorItemReal:getItemNum())
              if 0 < realNum then
                table.insert(itemsPendingRemove, i)
                if not controller.taskparam.cache_dropItems then
                  controller.taskparam.cache_dropItems = {}
                end
                table.insert(controller.taskparam.cache_dropItems, {
                  actorItemReal:getItemID(),
                  realNum
                })
              end
            end
          else
            table.insert(itemsPendingRemove, i)
          end
        end
        for i = #itemsPendingRemove, 1, -1 do
          local objid = itemsArray[itemsPendingRemove[i]]
          AIFunctionMgr:removeActor(selfActor, objid)
          table.remove(itemsArray, itemsPendingRemove[i])
        end
      end
      if type(controller.taskparam.cache_livingArray) == "table" then
        local livingArray = controller.taskparam.cache_livingArray
        for _, v in ipairs(livingArray) do
          local actorLiving = AIFunctionMgr:getActorByObjId(selfActor, v)
          if actorLiving and actorLiving:alive() then
            local dist = actorLiving:getLocoMotion().m_BoundSize + selfBoundSize + BLOCK_SIZE * 0.2
            if Pos3SquareDistToPos3(actorLiving:getPosition(), selfActor:getPosition()) > math.pow(dist, 2) then
              funcMotionChange(actorLiving, selfActor, attractVal * 0.5)
            else
              actorLiving:setMotionChange(0, 0, 0)
            end
          end
        end
      end
    end
    return true
  end,
  onend = function()
    controller.taskparam.cache_targetActor = nil
    controller.taskparam.cache_itemsArray = nil
    controller.taskparam.cache_livingArray = nil
    controller.taskparam.cache_attractSuccess = nil
  end,
  release = function()
    if WorldMgr and not WorldMgr:isGodMode() and controller and controller.taskparam and controller.taskparam.cache_dropItems and controller.taskparam.cache_selfActorPos then
      local itemPos = controller.taskparam.cache_selfActorPos
      for _, v in ipairs(controller.taskparam.cache_dropItems) do
        itemPos.y = itemPos.y + BLOCK_SIZE * 0.5
        itemPos.x = itemPos.x + BlockUtil:GenRandomInt(BLOCK_SIZE)
        itemPos.z = itemPos.z + BlockUtil:GenRandomInt(BLOCK_SIZE)
        CurWorld:getActorMgr():spawnItem(WCoord(itemPos.x, itemPos.y, itemPos.z), v[1], v[2])
      end
      controller.taskparam.cache_dropItems = nil
      controller.taskparam.cache_selfActorPos = nil
    end
  end
}
