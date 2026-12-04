return {
  will = function()
    local actor = controller.target.get()
    if not actor or actor:isDead() or actor:needClear() then
      return false
    end
    local targetPos = controller.taskparam.pos
    if type(targetPos) ~= "table" then
      return false
    end
    local c_pos = actor:getPosition()
    local b_x, b_y, b_z = CoordDivBlock(c_pos.x, c_pos.y, c_pos.z)
    if b_x == targetPos.x and b_y == targetPos.y and b_z == targetPos.z then
      return true
    end
    local x, y, z = BlockBottomCoord(targetPos.x, targetPos.y, targetPos.z)
    local path_range = btget_path_range()
    return actor:getNavigator():canMoveTo(x, y, z, path_range)
  end,
  onbeg = function()
    local actor = controller.target.get()
    local changeToward = controller.taskparam.changeToward
    if actor.IsStopBodyRotation == changeToward then
      actor.IsStopBodyRotation = not changeToward
    end
    local targetPos = controller.taskparam.pos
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
    local c_pos = actor:getPosition()
    local b_x, b_y, b_z = CoordDivBlock(c_pos.x, c_pos.y, c_pos.z)
    local targetPos = controller.taskparam.pos
    local dist = btget_Pos_Dist(b_x, b_y, b_z, targetPos.x, targetPos.y, targetPos.z)
    if dist < btget_MovPos_Threshold() then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
    local actor = controller.target.get()
    actor:getNavigator():clearPathEntity()
    actor.IsStopBodyRotation = false
  end,
  send_debug_data = function()
    local targetPos, speed, changeToward = btget_subparam(controller, {
      1,
      2,
      3
    })
    changeToward = changeToward == "==" and true or false
    controller.taskparam.pos = targetPos
    controller.taskparam.speed = speed
    controller.taskparam.changeToward = changeToward
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = targetPos}
      local data2 = {valtype = "val", val = speed}
      local data3 = {valtype = "enum", val = changeToward}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
