return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local itemId = controller.taskparam.itemId
    local bbkey = controller.taskparam.bbkey
    if not itemId or itemId <= 0 or not bbkey then
      return controller.fail()
    end
    local selfObj = controller.target.get()
    local eventkey = "ClientMob_Interact_" .. selfObj:getObjId()
    local eventobj = GetInst("BTEventManager"):GetEventById(eventkey)
    if not eventobj then
      return controller.fail()
    end
    if WorldMgr and WorldMgr.getWorldTime and WorldMgr:getWorldTime() - eventobj.time < 5 and eventobj.param and itemId == eventobj.param[2] then
      local targetActor = {
        actor = eventobj.param[1]
      }
      if type(bbkey) == "table" then
        if bbkey.func and type(bbkey.func) == "function" then
          bbkey.func({
            value = eventobj.param[1],
            controller = controller
          })
        end
      else
        controller.bb.set(bbkey, targetActor)
      end
      return controller.success()
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local itemId, bbkey = btget_subparam(controller, {1, 2})
    controller.taskparam.itemId = itemId
    controller.taskparam.bbkey = bbkey
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "itemtype",
        val = {
          itemid = itemId or 0
        }
      }
      local data2 = {valtype = "getName"}
      controller.sendValToDebug({data1, data2})
    end
  end
}
