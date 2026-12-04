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
    local param_keys = {"range"}
    local findRange = btget_subparam(controller, param_keys)
    local ret = false
    local targetObjID = 0
    local posX, posY, posZ = 0, 0, 0
    ret, targetObjID, posX, posY, posZ = AIFunctionMgr:GetNearestPlayerPos(obj, targetObjID, findRange, 0, 0, 0)
    if ret then
      controller.bb.set(controller.subparam.bbret_targetpos, {
        x = posX,
        y = posY,
        z = posZ
      })
      controller.bb.set(controller.subparam.bbret_targetobj, {actor = targetObjID})
      return controller.success()
    else
      return controller.fail()
    end
  end
}
