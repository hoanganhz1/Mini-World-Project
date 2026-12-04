return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local objId = controller.taskparam.objId
    local compareType = controller.taskparam.compareType
    local objType = controller.taskparam.objType
    local objResid = controller.taskparam.objResid
    if not objType then
      return controller.fail()
    end
    if not compareType then
      return controller.fail()
    end
    local selfActor = controller.target.get()
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, objId)
    if not targetActor then
      return controller.fail()
    end
    if objResid ~= nil then
      local targetResid = targetActor:getDefID()
      if compareType == "==" then
        if objResid == targetResid then
          return controller.success()
        end
      elseif compareType == "~=" and objResid ~= targetResid then
        return controller.success()
      end
    else
      local objType_ = targetActor:getObjType()
      local targetObjtype = GameActorTypeToObjType[objType_]
      if targetObjtype ~= nil then
        if compareType == "==" then
          if objType == targetObjtype then
            return controller.success()
          end
        elseif compareType == "~=" and objType ~= targetObjtype then
          return controller.success()
        end
      end
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local param_keys = {
      "objId",
      "compareType",
      "objType"
    }
    local objId, compareType, objType = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.objId = objId
    controller.taskparam.compareType = compareType
    if type(objType) == "table" then
      local nobjType = BTService:GetFactorType(objType[1])
      controller.taskparam.objType = nobjType
      controller.taskparam.objResid = objType[2]
    else
      local nobjType = BTService:GetFactorType(objType)
      controller.taskparam.objType = nobjType
    end
    if controller:isNeedSendDebug() then
      local realResid = controller.taskparam.objResid
      local realObjType = controller.taskparam.objType
      local data1 = {
        valtype = "actor",
        val = {
          actor = objId or 0
        }
      }
      local data2 = {valtype = "val", val = compareType}
      local data3 = {valtype = "objtype", val = objType}
      local send_data = {
        data1,
        data2,
        data3
      }
      controller.sendValToDebug(send_data)
    end
  end
}
