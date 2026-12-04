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
    local itemId = controller.taskparam.itemId
    local itemNum = controller.taskparam.itemNum
    local addedNum = AIFunctionMgr:addItemToBags(obj, itemId, itemNum or 1)
    if 0 < addedNum then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  send_debug_data = function()
    local param_keys = {"itemId", "itemNum"}
    local itemId, itemNum = btget_subparam(controller, {1, 2})
    controller.taskparam.itemId = itemId
    controller.taskparam.itemNum = itemNum
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "itemtype",
        val = {
          itemid = itemId or 0
        }
      }
      local data2 = {valtype = "val", val = itemNum}
      controller.sendValToDebug({data1, data2})
    end
  end
}
