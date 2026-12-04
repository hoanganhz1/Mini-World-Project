local TEST_TEST_TEST, once = false, false
return {
  send_debug_data = function()
    local targetPos, particleId, scale
    if TEST_TEST_TEST then
      targetPos, particleId, scale = {
        x = 0,
        y = 7,
        z = 0
      }, 1022, 1
    else
      targetPos, particleId, scale = btget_subparam(controller, {
        1,
        2,
        3
      })
    end
    controller.taskparam.ugc_position = targetPos
    controller.taskparam.ugc_particleId = particleId
    controller.taskparam.ugc_scale = scale
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = targetPos}
      local data2 = {
        valtype = "effecttype",
        val = {effectid = particleId}
      }
      local data3 = {valtype = "val", val = scale}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end,
  will = function()
    if TEST_TEST_TEST then
      if once then
        return false
      end
      once = true
    end
    local selfActor = controller.target.get()
    if not selfActor or not selfActor:alive() then
      return false
    end
    if type(controller.taskparam.ugc_position) ~= "table" then
      return false
    end
    return true
  end,
  onbeg = function()
  end,
  run = function()
    local position = controller.taskparam.ugc_position
    local particleId = controller.taskparam.ugc_particleId
    local scale = controller.taskparam.ugc_scale
    local ret = ErrorCode.FAILED
    local ss_world = BTService:GetSSObj("World")
    if ss_world then
      local posx = position.x or 0
      local posy = position.y or 0
      local posz = position.z or 0
      ret = ss_world:playParticleEffect(posx, posy, posz, particleId, scale or 1)
    end
    if ret == ErrorCode.OK then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
  end
}
