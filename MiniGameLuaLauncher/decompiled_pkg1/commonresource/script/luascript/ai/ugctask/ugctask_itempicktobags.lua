return {
  onbeg = function()
    local obj = controller.target.get()
    local range = controller.taskparam.range
    local itemId = controller.taskparam.itemId
    local ret = false
    local targetId = 0
    local px, py, pz = 0, 0, 0
    ret, targetId, px, py, pz = AIFunctionMgr:GetNearestActorPos(obj, itemId, 0, 2, range, 0, 0, 0)
    if ret then
      local pos_x, pos_y, pos_z = BlockBottomCoord(px, py, pz)
      if not obj:TryGetPathToPos(pos_x, pos_y, pos_z) then
        return
      end
      if obj:getNavigator() then
        local path_range = btget_path_range()
        obj:getNavigator():tryMoveTo(pos_x, pos_y, pos_z, 1, path_range)
      end
      controller.taskparam.targetId = targetId
      controller.taskparam.targetPos = {
        x = pos_x,
        y = pos_y,
        z = pos_z
      }
    end
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local selfobj = controller.target.get()
    local range = controller.taskparam.range
    local itemId = controller.taskparam.itemId
    local target_pos = controller.taskparam.targetPos
    if not target_pos then
      return controller.fail()
    end
    local sobj_pos = selfobj:getPosition()
    local distance = PosSquareDistanceToPos(sobj_pos, target_pos)
    while true do
      if not (not selfobj:getNavigator():noPath() or distance > BLOCK_SIZE * 100) or distance <= BLOCK_SIZE or selfobj:getNavigator():noPath() then
        break
      end
      distance = PosSquareDistanceToPos(selfobj:getPosition(), target_pos)
      controller.wait()
    end
    if distance > BLOCK_SIZE * 100 then
      return controller.fail()
    end
    local ss_actor = BTService:GetSSObj("Actor")
    local ret, targetObj = ss_actor:getActorByObjid(controller.taskparam.targetId)
    if ret == ErrorCode.OK and targetObj ~= nil then
      local itemId = targetObj.GetItemId and targetObj:GetItemId() or 0
      local itemNum = targetObj.getDropItemNum and targetObj:getDropItemNum() or 0
      if AIFunctionMgr:checkPutItem(selfobj, itemId, itemNum) then
        can_do_pick = true
        AIFunctionMgr:playSound(selfobj, "npc.pick", 1, 1, 2)
        AIFunctionMgr:pickItem(selfobj, targetObj)
        return controller.success()
      end
    end
    return controller.fail()
  end,
  onend = function()
    local selfobj = controller.target.get()
    selfobj:getNavigator():clearPathEntity()
  end,
  send_debug_data = function()
    local param_keys = {"range", "itemId"}
    local range, itemId = btget_subparam(controller, {1, 2})
    controller.taskparam.range = range
    controller.taskparam.itemId = itemId
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "val", val = range}
      local data2 = {
        valtype = "itemtype",
        val = {itemid = itemId}
      }
      controller.sendValToDebug({data1, data2})
    end
  end
}
