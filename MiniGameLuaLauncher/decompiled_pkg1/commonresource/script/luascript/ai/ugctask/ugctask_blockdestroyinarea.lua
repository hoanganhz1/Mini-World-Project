local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local areaId, frequency, canDrop
    if TEST_TEST_TEST then
      areaId, frequency = 0, 0.5
    else
      areaId, frequency, canDrop = btget_subparam(controller, {
        1,
        2,
        3
      })
    end
    local newCanDrop = BTService:GetBoolVal(canDrop)
    controller.taskparam.ugc_areaId = areaId
    controller.taskparam.ugc_frequency = frequency
    controller.taskparam.ugc_canDrop = newCanDrop
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "area"}
      local data2 = {valtype = "val", val = frequency}
      local data3 = {valtype = "val", val = newCanDrop}
      local send_data = {
        data1,
        data2,
        data3
      }
      controller.sendValToDebug(send_data)
    end
  end,
  will = function()
    local selfActor = controller.target.get()
    if not selfActor or not selfActor:alive() then
      return false
    end
    return true
  end,
  onbeg = function()
  end,
  run = function()
    local realAreadId = controller.taskparam.ugc_areaId
    local ss_area = BTService:GetSSObj("Area")
    local ret = ErrorCode.FAILED
    if controller.taskparam.ugc_frequency > 0 then
      ret = ss_area:DestroyAllBlock(realAreadId, 0, 1, controller.taskparam.ugc_canDrop)
    else
      ret = ss_area:DestroyAllBlock(realAreadId, 0, 0, controller.taskparam.ugc_canDrop)
    end
    if ret == ErrorCode.OK then
      controller.target.get():getBody():playAnimCheck(100105)
      if controller.taskparam.ugc_frequency > 0 then
        controller.wait(controller.taskparam.ugc_frequency)
      end
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
  end
}
