function ActorComponentCallModule(pActor, componentName, functionName, ...)
  if not pActor then
    print(functionName .. " ActorComponentCallModule pActor null")
    
    assert(0)
    return
  end
  if pActor[functionName] then
    local method = pActor[functionName]
    return method(pActor, ...)
  else
    local compBase = pActor:GetComponentByName(componentName)
    if compBase then
      local comp = tolua.cast(compBase, componentName)
      if comp and comp[functionName] then
        local method = comp[functionName]
        return method(comp, ...)
      end
    end
  end
  print(functionName .. "can not find. ActorComponentCallModule failed")
  assert(0)
end

function ActorMotionSwitchToAnim_Begin(mobActor, aniName, quiteTick)
  if mobActor and mobActor:getBody() and mobActor:getLocoMotion() and mobActor:getNavigator() then
    mobActor:getBody():setFreeAnimLayer(true)
    if not mobActor:getNavigator():noPath() then
      mobActor:getNavigator():clearPathEntity()
    end
    mobActor:getLocoMotion().m_Motion.x = 0
    mobActor:getLocoMotion().m_Motion.z = 0
    mobActor:setQuiteTick(quiteTick or math.maxinteger)
    mobActor:playAnim(aniName or SEQ_STAND)
  end
end

function ActorMotionSwitchToAnim_End(mobActor, aniName)
  if mobActor and mobActor:getBody() then
    mobActor:setQuiteTick(0)
    mobActor:stopAnim(aniName)
    mobActor:getBody():setFreeAnimLayer(false)
  end
end

function PosSquareDistanceToPos(pos1, pos2)
  return math.pow(pos2.x - pos1.x, 2) + math.pow(pos2.z - pos1.z, 2)
end

function Pos3SquareDistToPos3(pos1, pos2)
  if not pos2 then
    MiniLogWarning("test erro debug", debug.traceback())
  end
  return math.pow(pos2.x - pos1.x, 2) + math.pow(pos2.y - pos1.y, 2) + math.pow(pos2.z - pos1.z, 2)
end
