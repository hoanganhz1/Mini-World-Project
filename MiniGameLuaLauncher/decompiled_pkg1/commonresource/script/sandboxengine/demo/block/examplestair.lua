function script.Method.DoChangeFace(mtlRoot, pworld, blockpos, face)
  if pworld then
    pworld:setBlockData(blockpos, face, 3)
  end
  return 1, 2
end

function script.Event.OnEventChangeFace(ctx)
  local paramData = ctx:GetParamData()
  local pworld = paramData.world
  local blockpos = paramData.pos
  local face = paramData.face
  if pworld then
    pworld:setBlockData(blockpos, face, 3)
  end
end
