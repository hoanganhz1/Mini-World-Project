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
    if not position then
      return controller.fail()
    end
    local x, y, z = position.x, position.y, position.z
    local ssBlock = BTService:GetSSObj("Block")
    local ret, blockid = ssBlock:getBlockID(x, y, z)
    if ret == ErrorCode.OK and blockid ~= 0 and blockid ~= BLOCK_PLANTSPACE_OXYGEN then
      return controller.success()
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local position = btget_subparam(controller, {1})
    controller.taskparam.position = position
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = position}
      controller.sendValToDebug({data1})
    end
  end
}
