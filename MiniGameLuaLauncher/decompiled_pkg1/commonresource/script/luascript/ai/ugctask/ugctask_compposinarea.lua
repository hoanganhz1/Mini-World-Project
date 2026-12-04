return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local position = controller.taskparam.position
    local cmpEnumType = controller.taskparam.cmpEnumType
    local areaId = controller.taskparam.areaId
    if not cmpEnumType then
      return controller.fail()
    end
    local ret = ErrorCode.FAILED
    local ss_area = BTService:GetSSObj("Area")
    if ss_area then
      ret = ss_area:posInArea(position, areaId)
    end
    if cmpEnumType == "==" then
      if ret == ErrorCode.OK then
        return controller.success()
      end
    elseif cmpEnumType == "~=" and ret == ErrorCode.FAILED then
      return controller.success()
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local newpos, cmpEnumType, areaId = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.position = newpos
    controller.taskparam.cmpEnumType = cmpEnumType
    controller.taskparam.areaId = areaId
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = newpos}
      local data2 = {valtype = "val", val = cmpEnumType}
      local data3 = {valtype = "area"}
      local send_data = {
        data1,
        data2,
        data3
      }
      controller.sendValToDebug(send_data)
    end
  end
}
