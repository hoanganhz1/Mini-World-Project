return {
  will = function()
    if not (controller.taskparam.pos and controller.taskparam.speed) or not controller.taskparam.time then
      return false
    end
    local actor = controller.target.get()
    if not actor or actor:isDead() or actor:needClear() then
      return false
    end
    if type(controller.taskparam.pos) ~= "table" then
      return false
    end
    local pos = controller.taskparam.pos
    if pos.x == 0 and pos.y == 0 and pos.y == 0 then
      return false
    end
    controller.taskparam.oldpos = controller.taskparam.pos
    local c_pos = actor:getPosition()
    local realr = controller.taskparam.speed * controller.taskparam.time
    if 70 < realr then
      realr = 70
    end
    local b_x, b_y, b_z = CoordDivBlock(c_pos.x, c_pos.y, c_pos.z)
    local curr = math.sqrt((b_x - pos.x) * (b_x - pos.x) + (b_y - pos.y) * (b_y - pos.y) + (b_z - pos.z) * (b_z - pos.z))
    local realpos
    if b_x == controller.taskparam.pos.x and b_y == controller.taskparam.pos.y and b_z == controller.taskparam.pos.z then
      realpos = {
        x = b_x + realr,
        y = b_y,
        z = b_z
      }
    else
      local rand = tostring(os.time()):reverse():sub(1, 7)
      math.randomseed(rand)
      local angel = math.random(90, 270)
      local vx = controller.taskparam.pos.x - b_x
      local vz = controller.taskparam.pos.z - b_z
      local r = math.sqrt(vx * vx + vz * vz)
      vx = vx / r
      vz = vz / r
      local radians = angel * math.pi / 180
      local cosAngle = math.cos(radians)
      local sinAngle = math.sin(radians)
      local tempx = vx * cosAngle - vz * sinAngle
      local tempz = vx * sinAngle + vz * cosAngle
      realpos = {
        x = tempx * realr + b_x,
        y = b_y,
        z = tempz * realr + b_z
      }
    end
    controller.taskparam.realPos = realpos
    if actor:getNavigator() and actor:getNavigator():canNavigate() then
      local x, y, z = BlockBottomCoord(realpos.x, realpos.y, realpos.z)
      local path_range = btget_path_range()
      return actor:getNavigator():canMoveTo(x, y, z, path_range)
    else
      return false
    end
  end,
  onbeg = function()
    local actor = controller.target.get()
    local c_pos = actor:getPosition()
    local targetPos = controller.taskparam.realPos
    local b_x, b_y, b_z = CoordDivBlock(c_pos.x, c_pos.y, c_pos.z)
    if b_x == targetPos.x and b_y == targetPos.y and b_z == targetPos.z then
      return
    end
    local x, y, z = BlockBottomCoord(targetPos.x, targetPos.y, targetPos.z)
    local speed = controller.taskparam.speed
    local path_range = btget_path_range()
    if actor:getNavigator() and actor:getNavigator():canNavigate() then
      actor:getNavigator():tryMoveTo(x, y, z, speed, path_range)
    end
  end,
  run = function()
    local actor = controller.target.get()
    if actor:getNavigator() and actor:getNavigator():canNavigate() then
      if not actor:getNavigator():noPath() then
        controller.wait_until(function()
          return actor:getNavigator():noPath()
        end)
      end
    else
      return controller.fail()
    end
    return controller.success()
  end,
  onend = function()
    local actor = controller.target.get()
    if actor:getNavigator() and actor:getNavigator():canNavigate() then
      actor:getNavigator():clearPathEntity()
    end
  end,
  send_debug_data = function()
    local targetPos, speed, time = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.pos = targetPos
    controller.taskparam.speed = speed
    controller.taskparam.time = time
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = targetPos}
      local data2 = {valtype = "val", val = speed}
      local data3 = {valtype = "val", val = time}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
