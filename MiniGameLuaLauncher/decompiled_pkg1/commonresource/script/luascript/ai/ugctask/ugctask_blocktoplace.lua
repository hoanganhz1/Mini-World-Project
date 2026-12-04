return {
  will = function()
    local pos = controller.taskparam.position
    local blockid = controller.taskparam.blockid
    if type(pos) ~= "table" or not blockid then
      return false
    end
    if not (pos.x and pos.y) or not pos.z then
      return false
    end
    return true
  end,
  onbeg = function()
    local actor = controller.target.get()
    local pos = controller.taskparam.position
    local x, y, z = BlockBottomCoord(pos.x, pos.y, pos.z)
    local path_range = btget_path_range()
    actor:getNavigator():tryMoveTo(x, y, z, 1.2, path_range)
    controller.taskparam.targetPos = {
      x = x,
      y = y,
      z = z
    }
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local selfobj = controller.target.get()
    local targetPos = controller.taskparam.targetPos
    local maxdistance = math.pow(BLOCK_SIZE * 2.5, 2)
    local distance = PosSquareDistanceToPos(selfobj:getPosition(), targetPos)
    while true do
      if not (not selfobj:getNavigator():noPath() or maxdistance < distance) or maxdistance >= distance or selfobj:getNavigator():noPath() then
        break
      end
      distance = PosSquareDistanceToPos(selfobj:getPosition(), targetPos)
      controller.wait()
    end
    local face = controller.taskparam.face
    local pos = controller.taskparam.position
    local blockid = controller.taskparam.blockid
    local x, y, z = pos.x, pos.y, pos.z
    local ret = false
    local objtype = selfobj:getObjType()
    local bigtype = GameActorTypeToObjType[objtype]
    if bigtype == OBJ_TYPE.OBJTYPE_CREATURE then
      local selfMob = tolua.cast(selfobj, "ClientMob")
      if selfMob and selfMob.placeBlock then
        ret = selfMob:placeBlock(blockid, x, y, z, face or 0)
      end
    else
      local ssBlock = BTService:GetSSObj("Block")
      local result = ssBlock:placeBlock(blockid, x, y, z, face or 0)
      if result == ErrorCode.OK then
        ret = true
      end
    end
    if ret then
      return controller.success()
    end
    return controller.fail()
  end,
  onend = function()
    local selfobj = controller.target.get()
    selfobj:getNavigator():clearPathEntity()
  end,
  send_debug_data = function()
    local position, blockid, face = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.position = position
    controller.taskparam.blockid = blockid
    local realFace = BTService:GetFactorType(face)
    controller.taskparam.face = realFace
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = position}
      local data2 = {
        valtype = "blocktype",
        val = {blockid = blockid}
      }
      local data3 = {valtype = "enum", val = realFace}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
    end
  end
}
