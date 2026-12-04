return {
  will = function()
    local selfActor = controller.target.get()
    local targetObjId = controller.taskparam.targetObjId
    local actor = AIFunctionMgr:getActorByObjId(selfActor, targetObjId)
    if not actor then
      return false
    end
    controller.taskparam.targetObj = actor
    return true
  end,
  onbeg = function()
    local actor = controller.taskparam.targetObj
    if not actor or actor:isDead() or actor:needClear() then
      return false
    end
    local actorPos = actor:getPosition()
    local targetPos = controller.taskparam.targetPos
    local target_x = targetPos.x * 100
    local target_y = targetPos.y * 100
    local target_z = targetPos.z * 100
    local dir = {
      x = target_x - actorPos.x,
      y = target_y - actorPos.y,
      z = target_z - actorPos.z
    }
    local yaw_dst, pitch_dst = Direction2PitchYaw(dir.x, dir.y, dir.z)
    controller.taskparam.yaw_dst = WrapAngleTo180(yaw_dst)
    controller.taskparam.pitch_dst = WrapAngleTo180(pitch_dst)
    controller.taskparam.t = 0
  end,
  run = function()
    local actor = controller.taskparam.targetObj
    if actor.IsStopBodyRotation then
      actor.IsStopBodyRotation = false
    end
    local yaw_dst = controller.taskparam.yaw_dst
    local pitch_dst = controller.taskparam.pitch_dst
    local locoMotion = actor:getLocoMotion()
    while not math.approximately(WrapAngleTo180(locoMotion.m_RotateYaw), yaw_dst) or not math.approximately(WrapAngleTo180(locoMotion.m_RotationPitch), pitch_dst) do
      local duration = controller.taskparam.duration
      if duration == 0 then
        duration = 0.001
      end
      local yaw_src = WrapAngleTo180(locoMotion.m_RotateYaw)
      local pitch_src = WrapAngleTo180(locoMotion.m_RotationPitch)
      yaw_src = WrapAngleToSameSign(yaw_src, yaw_dst)
      local rotateYaw = math.lerp(yaw_src, yaw_dst, controller.taskparam.t / duration)
      actor:getBody():rotateTo(rotateYaw)
      locoMotion.m_RotationPitch = math.lerp(pitch_src, pitch_dst, controller.taskparam.t / duration)
      controller.taskparam.t = controller.taskparam.t + 0.05
      controller.wait()
    end
    return controller.success()
  end,
  onend = function()
  end,
  send_debug_data = function()
    local targetObjId, targetPos, duration = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.targetPos = targetPos
    controller.taskparam.duration = duration
    controller.taskparam.targetObjId = targetObjId
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local data2 = {valtype = "pos", val = targetPos}
      local data3 = {valtype = "val", val = duration}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
