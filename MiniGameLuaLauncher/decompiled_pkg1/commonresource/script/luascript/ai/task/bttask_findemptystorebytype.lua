return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local isFind, posX, posY, posZ = false, 0, 0, 0, 0, 0
    local obj = controller.target.get()
    local centerX, centerY, centerZ = 0, 0, 0
    local type = controller.subparam.type or 1
    local range = controller.subparam.range or 8
    if type == 1 then
      local center = controller.bb.get(controller.subparam.bbCenterpos)
      centerX = center.x
      centerY = center.y
      centerZ = center.z
    end
    isFind, posX, posY, posZ = AIFunctionMgr:GetSurvivableStorePosInRange(obj, type, range, centerX, centerY, centerZ, posX, posY, posZ)
    if isFind then
      controller.bb.set(controller.subparam.bbTargetpos, {
        x = posX,
        y = posY,
        z = posZ
      })
      return controller.success()
    else
      return controller.fail()
    end
  end
}
