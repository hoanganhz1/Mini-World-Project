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
    local buffid = controller.taskparam.buffid
    local comptype = controller.taskparam.comptype
    if not (objid and buffid) or not comptype then
      return controller.fail()
    end
    local buffid_ = math.floor(buffid / 1000)
    local bufflv_ = buffid % 10
    local ssBuff = BTService:GetSSObj("Buff")
    local ret = ssBuff:hasBuff(objid, buffid_, bufflv_)
    if comptype == "==" then
      if ret == ErrorCode.OK then
        return controller.success()
      end
    elseif comptype == "~=" and ret ~= ErrorCode.OK then
      return controller.success()
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local param_keys = {"objid", "buffid"}
    local objid, comptype, buffid = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.objid = objid
    controller.taskparam.comptype = comptype
    controller.taskparam.buffid = buffid
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = objid or 0
        }
      }
      local data2 = {valtype = "enum", comptype}
      local data3 = {
        valtype = "def",
        val = {
          defid = buffid or 0
        }
      }
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
