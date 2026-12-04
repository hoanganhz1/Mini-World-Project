return {
  will = function()
    local actor = controller.target.get()
    if not actor or actor:isDead() or actor:needClear() then
      return false
    end
    if not (controller.taskparam.speed and controller.taskparam.bbareaId) or controller.taskparam.changeToward == nil then
      return false
    end
    local reult, movpos = BTService:GetSSObj("Area"):getRandomPos(controller.taskparam.bbareaId)
    if reult == ErrorCode.FAILED then
      return false
    end
    controller.taskparam.Pos = movpos
    local x, y, z = BlockBottomCoord(movpos.x, movpos.y, movpos.z)
    local path_range = btget_path_range()
    return actor:getNavigator():canMoveTo(x, y, z, path_range)
  end,
  onbeg = function()
    local actor = controller.target.get()
    local changeToward = controller.taskparam.changeToward
    if actor.IsStopBodyRotation == changeToward then
      actor.IsStopBodyRotation = not changeToward
    end
    local targetPos = controller.taskparam.Pos
    local x, y, z = BlockBottomCoord(targetPos.x, targetPos.y, targetPos.z)
    local speed = controller.taskparam.speed
    local path_range = btget_path_range()
    actor:getNavigator():tryMoveTo(x, y, z, speed, path_range)
  end,
  run = function()
    local actor = controller.target.get()
    if not actor:getNavigator():noPath() then
      controller.wait_until(function()
        return actor:getNavigator():noPath()
      end)
    end
    return controller.success()
  end,
  onend = function()
    local actor = controller.target.get()
    actor:getNavigator():clearPathEntity()
    actor.IsStopBodyRotation = false
  end,
  send_debug_data = function()
    local areaId, speed, changeToward = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.speed = speed
    controller.taskparam.bbareaId = areaId
    if changeToward == "==" then
      controller.taskparam.changeToward = true
    else
      controller.taskparam.changeToward = false
    end
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "area"}
      local data2 = {valtype = "val", val = speed}
      local data3 = {valtype = "enum"}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
