return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local blockid = controller.taskparam.blockid
    local position = controller.taskparam.position
    if not position or not blockid then
      return controller.fail()
    end
    local x, y, z = position.x, position.y, position.z
    local ssBlock = BTService:GetSSObj("Block")
    local ret, cblockid = ssBlock:getBlockID(x, y, z)
    if ret == ErrorCode.OK and blockid == cblockid then
      return controller.success()
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local position, blockid = btget_subparam(controller, {1, 2})
    controller.taskparam.position = position
    controller.taskparam.blockid = blockid
    local data1 = {valtype = "pos", val = position}
    local data2 = {
      valtype = "blocktype",
      val = {blockid = blockid}
    }
    controller.sendValToDebug({data1, data2})
  end
}
