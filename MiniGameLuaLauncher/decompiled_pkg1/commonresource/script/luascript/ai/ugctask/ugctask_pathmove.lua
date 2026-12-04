return {
  will = function()
    local actor = controller.target.get()
    if not actor or actor:isDead() or actor:needClear() then
      return false
    end
    local pathid = controller.taskparam.pathid
    local iswhile = controller.taskparam.isWhile
    if not pathid or iswhile == nil or controller.taskparam.speed == nil or type(controller.taskparam.speed) ~= "number" then
      return false
    end
    local points = {}
    local libvarid = 0
    if type(pathid) == "number" then
      local ret, newid = BTService:GetSSObj("VarLib2"):getLibVar(0, pathid)
      if newid then
        libvarid = newid
      else
        return false
      end
      local result, num = BTService:GetSSObj("ValueGroup"):getGrouplength(VARTYPE.SITEGROUP, libvarid)
      if result == ErrorCode.FAILED then
        return false
      end
      local point
      for i = 1, num do
        result, point = BTService:GetSSObj("ValueGroup"):getGroupValueByNo(VARTYPE.SITEGROUP, libvarid, i)
        if result == ErrorCode.OK and type(point) == "table" then
          table.insert(points, point)
        end
      end
    else
      points = controller.bb.get(pathid)
    end
    if type(points) ~= "table" or #points == 0 then
      return false
    end
    controller.taskparam.curentindex = 1
    controller.taskparam.num = #points
    controller.taskparam.poss = points
    local path_range = btget_path_range()
    local x, y, z = BlockBottomCoord(points[1].x, points[1].y, points[1].z)
    return actor:getNavigator():canMoveTo(x, y, z, path_range)
  end,
  onbeg = function()
    local actor = controller.target.get()
    local points = controller.taskparam.poss
    local index = controller.taskparam.curentindex
    local x, y, z = BlockBottomCoord(points[index].x, points[index].y, points[index].z)
    local speed = controller.taskparam.speed
    local path_range = btget_path_range()
    actor:getNavigator():tryMoveTo(x, y, z, speed, path_range)
  end,
  onwait = function()
    local index = controller.taskparam.curentindex
    local num = controller.taskparam.num
    local points = controller.taskparam.poss
    local path_range = btget_path_range()
    local actor = controller.target.get()
    local speed = controller.taskparam.speed
    if actor:getNavigator():noPath() then
      actor:getNavigator():clearPathEntity()
      if controller.taskparam.isWhile then
        if index >= num then
          controller.taskparam.issub = true
        elseif index <= 1 then
          controller.taskparam.issub = false
        end
        if controller.taskparam.issub then
          controller.taskparam.curentindex = index - 1
        else
          controller.taskparam.curentindex = index + 1
        end
      else
        controller.taskparam.curentindex = index + 1
      end
      index = controller.taskparam.curentindex
      if index <= #points then
        local pos = points[index]
        local x, y, z = BlockBottomCoord(pos.x, pos.y, pos.z)
        if actor:getNavigator():canMoveTo(x, y, z, path_range) then
          actor:getNavigator():tryMoveTo(x, y, z, speed, path_range)
        else
          return false
        end
      else
      end
    end
    return true
  end,
  run = function()
    if controller.taskparam.isWhile then
      controller.wait_until(function()
        return false
      end)
    else
      local actor = controller.target.get()
      controller.wait_until(function()
        local index = controller.taskparam.curentindex
        local num = controller.taskparam.num
        return actor:getNavigator():noPath() and index >= num
      end)
    end
    return controller.success()
  end,
  onend = function()
    local actor = controller.target.get()
    actor:getNavigator():clearPathEntity()
  end,
  send_debug_data = function()
    local pathid, speed, iswhile = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.pathid = pathid
    controller.taskparam.speed = speed
    if iswhile == "==" then
      controller.taskparam.isWhile = true
    else
      controller.taskparam.isWhile = false
    end
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "array"}
      local data3 = {valtype = "val", val = speed}
      local data2 = {valtype = "enum"}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
