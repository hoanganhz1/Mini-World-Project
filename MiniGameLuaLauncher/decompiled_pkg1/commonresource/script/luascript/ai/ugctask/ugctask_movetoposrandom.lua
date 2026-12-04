return {
  will = function()
    local actor = controller.target.get()
    if not actor or actor:isDead() or actor:needClear() then
      return false
    end
    local centerPos = controller.taskparam.centerPos
    local rangeWidth = controller.taskparam.range or 0
    local rangeHeight = controller.taskparam.range or 0
    local t_pos = {
      x = 0,
      y = 0,
      z = 0
    }
    t_pos.x, t_pos.y, t_pos.z = AIFunctionMgr:GetRandStrollPos(actor, t_pos.x, t_pos.y, t_pos.z, centerPos.x, centerPos.y, centerPos.z, rangeWidth, rangeHeight)
    local x, y, z = BlockBottomCoord(t_pos.x, t_pos.y, t_pos.z)
    local path_range = btget_path_range()
    if actor:getNavigator():canMoveTo(x, y, z, path_range) then
      controller.taskparam.targetPos = {
        x = x,
        y = y,
        z = z
      }
      return true
    else
      return false
    end
  end,
  onbeg = function()
    local actor = controller.target.get()
    local changeToward = controller.taskparam.changeToward
    if actor.IsStopBodyRotation == changeToward then
      actor.IsStopBodyRotation = not changeToward
    end
    local speed = controller.taskparam.speed
    local targetPos = controller.taskparam.targetPos
    local path_range = btget_path_range()
    actor:getNavigator():tryMoveTo(targetPos.x, targetPos.y, targetPos.z, speed, path_range)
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
    local realpos, range, speed, changeToward = btget_subparam(controller, {
      1,
      2,
      3,
      4
    })
    changeToward = changeToward == "==" and true or false
    controller.taskparam.centerPos = realpos
    controller.taskparam.range = range
    controller.taskparam.speed = speed
    controller.taskparam.changeToward = changeToward
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = realpos}
      local data2 = {valtype = "val", val = range}
      local data3 = {valtype = "val", val = speed}
      local data4 = {valtype = "val", val = changeToward}
      controller.sendValToDebug({
        data1,
        data2,
        data3,
        data4
      })
    end
  end
}
