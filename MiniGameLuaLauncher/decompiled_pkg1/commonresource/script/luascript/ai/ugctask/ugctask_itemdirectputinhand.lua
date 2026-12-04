local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local itemId
    if TEST_TEST_TEST then
      itemId = 12009
    else
      itemId = btget_subparam(controller, 1)
    end
    controller.taskparam.ugc_itemId = itemId
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "itemtype",
        val = {itemid = itemId}
      }
      controller.sendValToDebug({data1})
    end
  end,
  onbeg = function()
  end,
  run = function()
    local selfActor = controller.target.get()
    local itemId = controller.taskparam.ugc_itemId
    local weaponId = selfActor:getEquipItem(EQUIP_WEAPON)
    if weaponId == itemId then
      return controller.success()
    end
    if AIFunctionMgr:getBagItemCount(selfActor, itemId, false) <= 0 then
      AIFunctionMgr:addItemToBags(selfActor, itemId, 1)
    end
    local result = AIFunctionMgr:equipWeapon(selfActor, itemId, 1)
    if result then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
  end
}
