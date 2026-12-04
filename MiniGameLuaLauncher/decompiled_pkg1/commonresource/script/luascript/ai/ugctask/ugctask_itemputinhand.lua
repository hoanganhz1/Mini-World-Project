return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local selfobj = controller.target.get()
    local itemId = controller.taskparam.itemId
    local weaponId = selfobj:getEquipItem(EQUIP_WEAPON)
    if weaponId == itemId then
      return controller.success()
    end
    local result = AIFunctionMgr:equipWeapon(selfobj, itemId, 1)
    if result then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  send_debug_data = function()
    local param_keys = {"itemId"}
    local itemId, itemNum = btget_subparam(controller, 1)
    controller.taskparam.itemId = itemId
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "itemtype",
        val = {itemid = itemId}
      }
      controller.sendValToDebug({data1})
    end
  end
}
