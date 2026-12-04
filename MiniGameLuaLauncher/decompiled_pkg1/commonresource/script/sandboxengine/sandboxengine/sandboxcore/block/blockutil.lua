if not SandboxClass then
  assert(false)
  return
end
local BlockUtil = SandboxClass:Class("BlockUtil")
BlockUtil.G = {
  BLOCK_SIZE = 100,
  BLOCK_HALFSIZE = 50,
  BLOCK_FSIZE = 100,
  MAPID_GROUND = 0,
  MAPID_LIEYANSTAR = 1,
  MAPID_MENGYANSTAR = 2,
  BlendModeType = {
    BLEND_OPAQUE = 0,
    BLEND_ALPHATEST = 1,
    BLEND_ALPHABLEND = 2,
    BLEND_ADDBLEND = 3,
    BLEND_ADD = 4,
    BLEND_MODULATE = 5,
    BLEND_MODULATE2X = 6
  }
}

function BlockUtil:OGRE_RELEASE(p)
  if p then
    p:release()
  end
end

function BlockUtil:GenRandomInt(x, y)
  local m = x or 0
  local n = y or 0
  return math.random(math.min(m, n), math.max(m, n))
end

local TOTAL_R = 10000

function BlockUtil:GetItemNumByOdds(odds)
  return n
end

function BlockUtil:GenerateWCoord(x, y, z)
  local w = WCoord()
  w.x = x or 0
  w.y = y or 0
  w.z = z or 0
  return w
end

function BlockUtil:GenerateGeomSandboxContext()
  local ctx = MNSandbox.SandboxContext()
  for i = 0, 7 do
    ctx:SetData_Number("verts_light_" .. i, 0)
  end
  for i = 0, 4 do
    ctx:SetData_Number("uvtile_" .. i, 0)
  end
  return ctx
end

function BlockUtil:GenerateDefaultGeomVertsLight()
  local s_DefVertexLights = {
    1,
    0,
    1,
    0,
    1,
    0,
    1,
    0
  }
  local geomCtx = BlockUtil:GenerateGeomSandboxContext()
  for i = 0, 7 do
    geomCtx:SetData_Number("verts_light_" .. i, s_DefVertexLights[i + 1])
  end
  return geomCtx
end

function BlockUtil:initGetGeomDesc(geom, desc, meshinfo, mesh_index, blockheight, uvdir, placedir, mirrortype, uvtrans, oy, hastbn)
  if not geom then
    return
  end
  placedir = placedir or DIR_NEG_Z
  mirror_type = mirror_type or 0
  oy = oy or 0
  hastbn = hastbn == true
  geom:initGetGeomDesc(desc)
  desc.placedir = placedir
  desc.blockheight = blockheight
  desc.uvdir = uvdir
  desc.ioffsety = oy
  desc.hastbn = hastbn
  if mirrortype == 1 then
    desc.mirrorx = true
  elseif mirrortype == 2 then
    desc.mirrory = true
  elseif mirrortype == 3 then
    desc.mirrorz = true
  end
  if uvtrans then
    desc.uvtrans = uvtrans
    desc.hasuvtrans = true
  end
end

function BlockUtil:createRenderMaterial(texname, curmod, gettextype, drawtype, mipmethod, mtlname)
  gettextype = gettextype or GETTEX_NORMAL
  drawtype = drawtype or BLOCKDRAW_OPAQUE
  mipmethod = mipmethod or 0
  return BlockMaterialMgr:createRenderMaterial(texname, curmod, gettextype, drawtype, mipmethod, mtlname)
end

function BlockUtil:RotateDir90(dir)
  if dir == DIR_NEG_X then
    return DIR_NEG_Z
  elseif dir == DIR_POS_X then
    return DIR_POS_Z
  elseif dir == DIR_NEG_Z then
    return DIR_POS_X
  elseif dir == DIR_POS_Z then
    return DIR_NEG_X
  end
  return dir
end

function BlockUtil:ReverseDirection(dir)
  if math.mode(dir, 2) == 1 then
    return dir - 1
  else
    return dir + 1
  end
end

function BlockUtil:isExpObjTool()
  return false
end

function BlockUtil:BlockCenterCoord(grid)
  if not grid then
    return
  end
  return grid * BLOCK_SIZE + BlockUtil:GenerateWCoord(BLOCK_SIZE / 2, BLOCK_SIZE / 2, BLOCK_SIZE / 2)
end

_G.BlockUtil = SandboxClass.BlockUtil:new()
