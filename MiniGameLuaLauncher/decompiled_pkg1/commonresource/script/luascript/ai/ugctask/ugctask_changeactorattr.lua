return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local targetObjId = controller.taskparam.targetObjId
    local attrType = controller.taskparam.attrType
    local operateType = controller.taskparam.operateType
    local attrValue = controller.taskparam.attrValue
    if targetObjId == -1 then
      return controller.fail()
    end
    local targetObj = {objType = "Actor", actor = targetObjId}
    local ss_actor = BTService:GetSSObj("Actor")
    if not ss_actor then
      return controller.fail()
    end
    if ss_actor then
      local ret1_ = ss_actor:isMob(targetObjId)
      local ret2_ = ss_actor:isPlayer(targetObjId)
      if ret1_ == ErrorCode.OK then
        targetObj.objType = "Mob"
      elseif ret2_ == ErrorCode.OK then
        targetObj.objType = "Player"
      end
    end
    local ret = BTService:ChangeObjAttr(targetObj, attrType, attrValue, operateType)
    if ret == ErrorCode.OK then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  send_debug_data = function()
    local param_keys = {
      "targetObj",
      "attrType",
      "operateType",
      "attrValue"
    }
    local targetObjId, attrType, operateType, attrValue = btget_subparam(controller, {
      1,
      2,
      3,
      4
    })
    controller.taskparam.targetObjId = targetObjId
    controller.taskparam.attrType = attrType
    controller.taskparam.operateType = frequency
    controller.taskparam.attrValue = attrValue
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local data2 = {valtype = "enum", val = attrType}
      local data3 = {valtype = "enum", val = operateType}
      local data4 = {valtype = "val", val = attrValue}
      local send_data = {
        data1,
        data2,
        data3,
        data4
      }
      controller.sendValToDebug(send_data)
    end
  end
}
