return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local objid = controller.taskparam.objid
    local teamid = controller.taskparam.teamid
    if not objid or not teamid then
      return controller.fail()
    end
    local selfActor = controller.target.get()
    local targetObj = AIFunctionMgr:getActorByObjId(selfActor, objid)
    if not targetObj then
      return controller.fail()
    end
    local actorLiving = tolua.cast(targetObj, "ActorLiving")
    if not actorLiving then
      return controller.fail()
    end
    actorLiving:setTeam(teamid)
    return controller.success()
  end,
  send_debug_data = function()
    local objid, teamid = btget_subparam(controller, {1, 2})
    controller.taskparam.objid = objid
    local realTeamId = BTService:GetFactorType(teamid)
    controller.taskparam.teamid = realTeamId
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {actor = objid}
      }
      local data2 = {valtype = "enum", val = realTeamId}
      controller.sendValToDebug({data1, data2})
    end
  end
}
