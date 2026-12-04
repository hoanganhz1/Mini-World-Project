return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local soundId = controller.taskparam.soundId
    local volume = controller.taskparam.volume
    local position = controller.taskparam.position
    local loop = controller.taskparam.loop
    if type(position) ~= "table" then
      return controller.fail()
    end
    local ret = ErrorCode.FAILED
    local ss_world = BTService:GetSSObj("World")
    if ss_world then
      ret = ss_world:playSoundEffectOnPos(position, soundId, volume, 1, loop)
    end
    if ret == ErrorCode.OK then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  send_debug_data = function()
    local targetPos, soundId, volume, loop = btget_subparam(controller, {
      1,
      2,
      3,
      4
    })
    controller.taskparam.position = targetPos
    controller.taskparam.soundId = soundId
    controller.taskparam.volume = volume
    controller.taskparam.loop = loop
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = targetPos}
      local data2 = {
        valtype = "effecttype",
        val = {effectid = soundId}
      }
      local data3 = {valtype = "val", val = volume}
      local data4 = {valtype = "val", val = loop}
      controller.sendValToDebug({
        data1,
        data2,
        data3,
        data4
      })
    end
  end
}
