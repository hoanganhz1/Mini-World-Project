return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local isGet, targetObjID, posX, posY, posZ = false, 0, 0, 0, 0, 0
    local obj = controller.target.get()
    local AiFoods = AIFunctionDefsGetDefByKey("foodsList")
    local dis = AIFunctionDefsGetDefByKey("dropRange")
    for _, v in ipairs(AiFoods) do
      isGet, targetObjID, posX, posY, posZ = AIFunctionMgr:GetNearestActorPos(obj, v, 0, 2, dis, 0, 0, 0)
      if isGet then
        break
      end
    end
    if isGet then
      controller.bb.set(controller.subparam.bbTargetIdKey, {actor = targetObjID})
      controller.bb.set(controller.subparam.bbPosKey, {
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
