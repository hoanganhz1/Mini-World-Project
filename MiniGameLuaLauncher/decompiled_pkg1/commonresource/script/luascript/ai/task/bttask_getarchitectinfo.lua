return {
  onbeg = function()
  end,
  onend = function()
  end,
  run = function()
    local obj = controller.target.get()
    local pos = controller.bb.get(controller.subparam.bb_workpos)
    if not AIFunctionMgr:isArchitect(obj, pos.x, pos.y, pos.z) then
      return controller.fail()
    end
    local info = AIFunctionMgr:getPortionArchitect(obj, pos.x, pos.y, pos.z)
    if info.blockid ~= 0 then
      controller.bb.set(controller.subparam.block_pos_key, {
        x = info.pos.x,
        y = info.pos.y,
        z = info.pos.z
      })
      controller.bb.set(controller.subparam.blockid, info.blockid)
      controller.bb.set(controller.subparam.blockdata, info.blockData)
      return controller.success()
    end
    return controller.fail()
  end
}
