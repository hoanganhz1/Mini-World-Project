return {
  onbeg = function()
    local selfobj = controller.target.get()
    local param_keys = {
      "itemId",
      "itemNum",
      "targetPos"
    }
    local targetPos = controller.taskparam.targetPos
    if type(targetPos) ~= "table" then
      local ss_ObjectLib = BTService:GetSSObj("ObjectLib")
      local ret_, newpos = ss_ObjectLib:getPositionData(targetPos)
      if ret_ == ErrorCode.OK then
        targetPos = newpos
      else
        return controller.fail()
      end
    end
    local speed = 1
    local posx = targetPos.x or 0
    local posy = targetPos.y or 0
    local posz = targetPos.z or 0
    local pos_x, pos_y, pos_z = BlockBottomCoord(posx, posy, posz)
    local path_range = btget_path_range()
    selfobj:getNavigator():tryMoveTo(pos_x, pos_y, pos_z, speed, path_range)
    controller.taskparam.newTargetPos = {
      x = pos_x,
      y = pos_y,
      z = pos_z
    }
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local selfobj = controller.target.get()
    local newTargetPos = controller.taskparam.newTargetPos
    if not newTargetPos then
      return controller.fail()
    end
    local itemId = controller.taskparam.itemId
    local itemNum = controller.taskparam.itemNum
    local targetPos = controller.taskparam.targetPos
    local hasNum = AIFunctionMgr:getItemCountByBags(selfobj, itemId)
    if hasNum == 0 or itemNum > hasNum then
      return controller.fail()
    end
    local distance = PosSquareDistanceToPos(selfobj:getPosition(), newTargetPos)
    while true do
      if not (not selfobj:getNavigator():noPath() or distance > BLOCK_SIZE * 100) or distance <= BLOCK_SIZE or selfobj:getNavigator():noPath() then
        break
      end
      distance = PosSquareDistanceToPos(selfobj:getPosition(), newTargetPos)
      controller.wait()
    end
    local posx = targetPos.x or 0
    local posy = targetPos.y or 0
    local posz = targetPos.z or 0
    local result = AIFunctionMgr:StoreItem(selfobj, posx, posy, posz, itemId, itemNum)
    if result then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
    local selfobj = controller.target.get()
    selfobj:getNavigator():clearPathEntity()
  end,
  send_debug_data = function()
    local param_keys = {
      "itemId",
      "itemNum",
      "targetPos"
    }
    local itemNum, itemId, position = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.itemId = itemId
    controller.taskparam.itemNum = itemNum
    controller.taskparam.targetPos = position
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "val", val = itemNum}
      local data2 = {
        valtype = "itemtype",
        val = {itemid = itemId}
      }
      local data3 = {valtype = "pos", val = position}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
