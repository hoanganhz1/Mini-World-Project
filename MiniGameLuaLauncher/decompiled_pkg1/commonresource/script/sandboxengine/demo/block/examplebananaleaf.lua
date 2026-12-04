local this = script.this
local Super = tolua.cast(this, "ModelBlockMaterial")
this.localFunc = {}

function script.Method.OnInit(_)
end

function script.Method.OnRelease(_)
end

function script.Method.CanPutOntoFace(_, pworld, blockpos, face)
  if face == DIR_NEG_Y or face == DIR_POS_Y then
    return false
  end
  local blockid = pworld:getBlockID(NeighborCoord(blockpos, face))
  return blockid == BLOCK_WOOD_BANANA
end

function script.Method.GetPlaceBlockData(_, ctx)
  local contextData = ctx:GetParamData()
  local face = contextData.face
  return face
end

function script.Method.OnNotify(_, pworld, blockpos, blockid)
  local data = pworld:getBlockData(blockpos)
  local dir = math.mod(data, 6)
  if not this:ExecMethod("CanPutOntoFace", "", pworld:getWorldProxy(), blockpos, dir) then
    pworld:setBlockAir(blockpos)
  end
end
