return {
  decorator = function()
    return controller.success()
  end,
  run = function()
    local selfobj = controller.target.get()
    local dropRate = controller.taskparam.dropRate
    local itemId = controller.taskparam.itemId
    local itemNum = controller.taskparam.itemNum
    local objtype = selfobj:getObjType()
    local bigtype = GameActorTypeToObjType[objtype]
    if bigtype == OBJ_TYPE.OBJTYPE_CREATURE then
      local selfMob = tolua.cast(selfobj, "ClientMob")
      if selfMob and selfMob.getMobAttrib then
        local attrib = selfMob:getMobAttrib()
        attrib:setDropItem(dropRate, itemId, itemNum)
        return controller.success()
      end
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local dropRate, itemNum, itemId = btget_subparam(controller, {
      1,
      2,
      3
    })
    dropRate = math.ceil(dropRate)
    itemNum = math.ceil(itemNum)
    controller.taskparam.dropRate = dropRate
    controller.taskparam.itemId = itemId
    controller.taskparam.itemNum = itemNum
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "val", val = dropRate}
      local data2 = {valtype = "itemtype", itemid = itemId}
      local data3 = {valtype = "val", val = itemNum}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
