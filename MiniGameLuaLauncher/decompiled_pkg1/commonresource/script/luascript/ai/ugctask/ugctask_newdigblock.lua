return {
  onbeg = function()
    local selfobj = controller.target.get()
    local param_keys = {"blockpos"}
    local blockpos = btget_subparam(controller, 1)
    if type(blockpos) ~= "table" then
      return controller.fail()
    end
    local ret, blockid
    local posx, posy, posz = 0, 0, 0
    local ss_block = BTService:GetSSObj("Block")
    if ss_block then
      posx, posy, posz = blockpos.x, blockpos.y, blockpos.z
      ret, blockid = ss_block:getBlockID(posx, posy, posz)
      controller.bb.digtask_blockid = blockid
    end
    if ret == ErrorCode.FAILED or not blockid then
      return controller.fail()
    end
    if not controller.bb.digtask_digticks then
      controller.bb.digtask_digticks = 0
    end
    if not controller.bb.digtask_totaldigs then
      controller.bb.digtask_totaldigs = 0
    end
    local speed = 1
    local pos_x, pos_y, pos_z = BlockBottomCoord(posx, posy, posz)
    local path_range = btget_path_range()
    selfobj:getNavigator():tryMoveTo(pos_x, pos_y, pos_z, speed, path_range)
    controller.bb.digtask_blockpos = {
      x = pos_x,
      y = pos_y,
      z = pos_z
    }
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local selfobj = controller.target.get()
    local param_keys = {"blockpos"}
    local targetPos = btget_subparam(controller, {1})
    local sobj_pos = selfobj:getPosition()
    local newTargetPos = controller.bb.digtask_blockpos
    local distance = PosSquareDistanceToPos(sobj_pos, newTargetPos)
    while true do
      if not (not selfobj:getNavigator():noPath() or distance > BLOCK_SIZE) or distance <= BLOCK_SIZE or selfobj:getNavigator():noPath() then
        break
      end
      distance = PosSquareDistanceToPos(selfobj:getPosition(), newTargetPos)
      controller.wait()
    end
    if selfobj:getNavigator():noPath() then
      selfobj:getNavigator():clearPathEntity()
    end
    controller.bb.digtask_digticks = controller.bb.digtask_digticks + 1
  end
}
