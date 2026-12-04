local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local targetObjId, compareType, itemId
    if TEST_TEST_TEST then
      targetObjId, compareType, itemId = CurMainPlayer:getObjId(), true, 12005
    else
      targetObjId, compareType, itemId = btget_subparam(controller, {
        1,
        2,
        3
      })
      compareType = compareType == "==" and true or false
    end
    controller.taskparam.ugc_targetObjId = targetObjId
    controller.taskparam.ugc_compareType = compareType
    controller.taskparam.ugc_itemId = itemId
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local data2 = {valtype = "enum", val = compareType}
      local data3 = {
        valtype = "itemtype",
        val = {itemid = itemId}
      }
      local send_data = {
        data1,
        data2,
        data3
      }
      controller.sendValToDebug(send_data)
    end
  end,
  will = function()
    local selfActor = controller.target.get()
    if not selfActor or not selfActor:alive() then
      return false
    end
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, controller.taskparam.ugc_targetObjId)
    if not targetActor or not targetActor:alive() then
      return false
    end
    controller.taskparam.cache_targetActor = targetActor
    return true
  end,
  onbeg = function()
  end,
  run = function()
    local targetActor = controller.taskparam.cache_targetActor
    local itemId = AIFunctionMgr:GetHoldItemId(targetActor)
    local compRet = false
    if controller.taskparam.ugc_compareType then
      compRet = itemId == controller.taskparam.ugc_itemId
    else
      compRet = itemId ~= controller.taskparam.ugc_itemId
    end
    if compRet then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
  end
}
