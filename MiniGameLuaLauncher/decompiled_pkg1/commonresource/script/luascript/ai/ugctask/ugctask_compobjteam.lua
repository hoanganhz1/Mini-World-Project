return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local objid1 = controller.taskparam.objid1
    local objid2 = controller.taskparam.objid2
    local campType = controller.taskparam.campType
    
    local function getCampType(campType_)
      if type(campType_) ~= "string" then
        return
      end
      local ct = utils.split(campType_, ".")
      if ct then
        return _G[ct[1]][ct[2]]
      end
    end
    
    local realCampType = getCampType(campType)
    if not realCampType then
      return controller.fail()
    end
    local selfActor = controller.target.get()
    local targetActor1 = AIFunctionMgr:getActorByObjId(selfActor, objid1)
    local targetActor2 = AIFunctionMgr:getActorByObjId(selfActor, objid2)
    local pActorLiving1 = tolua.cast(targetActor1, "ActorLiving")
    local pActorLiving2 = tolua.cast(targetActor2, "ActorLiving")
    if not pActorLiving1 or not pActorLiving2 then
      return controller.fail()
    end
    local teamType = pActorLiving1:getTeamType(pActorLiving2)
    if teamType == realCampType then
      return controller.success()
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local param_keys = {
      "objid1",
      "objid2",
      "campType"
    }
    local objid1, objid2, campType = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.objid1 = objid1
    controller.taskparam.objid2 = objid2
    controller.taskparam.campType = campType
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = objid1 or 0
        }
      }
      local data2 = {
        valtype = "actor",
        val = {
          actor = objid2 or 0
        }
      }
      local data3 = {valtype = "val", val = campType}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
