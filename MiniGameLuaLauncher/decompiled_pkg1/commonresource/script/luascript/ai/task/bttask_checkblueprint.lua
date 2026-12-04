return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local obj = controller.target.get()
    local pos = controller.bb.get(controller.subparam.bb_workpos)
    local flag = AIFunctionMgr:isArchitect(obj, pos.x, pos.y, pos.z)
    if flag then
      return controller.success()
    else
      return controller.fail()
    end
  end
}
