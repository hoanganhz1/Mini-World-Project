local TEST_TEST_TEST, once = false, false
return {
  send_debug_data = function()
    local targetPos, actorId
    if TEST_TEST_TEST then
      targetPos, actorId = {
        x = 0,
        y = 0,
        z = 0
      }, 3409
    else
      targetPos, actorId = btget_subparam(controller, {1, 2})
    end
    controller.taskparam.ugc_position = targetPos
    controller.taskparam.ugc_actorId = actorId
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = targetPos}
      local data2 = {
        valtype = "val",
        val = actorId or 0
      }
      controller.sendValToDebug({data1, data2})
    end
  end,
  will = function()
    if TEST_TEST_TEST then
      if once then
        return false
      end
      once = true
    end
    local selfActor = controller.target.get()
    if not selfActor or not selfActor:alive() then
      return false
    end
    if type(controller.taskparam.ugc_actorId) ~= "number" or type(controller.taskparam.ugc_position) ~= "table" then
      return false
    end
    if not CurWorld then
      return false
    end
    return true
  end,
  onbeg = function()
  end,
  run = function()
    local selfActor = controller.target.get()
    local position = controller.taskparam.ugc_position
    local blockPosX, blockPosY, blockPosZ = position.x, position.y, position.z
    while CurWorld:getBlockID(blockPosX, blockPosY, blockPosZ) ~= BLOCK_AIR do
      blockPosY = blockPosY + 1
    end
    local x, y, z = BlockCenterCoord(blockPosX, blockPosY, blockPosZ)
    local newActor = AIFunctionMgr:spawnActorEx(selfActor, controller.taskparam.ugc_actorId, x, y, z)
    if newActor then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
  end
}
