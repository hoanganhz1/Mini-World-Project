local BaseClsName = "BlockBase"
local BlockModelBase = SandboxClass:Class("BlockModelBase", BaseClsName)
local s_CustomCollideHeight = false

function BlockModelBase:destroy()
  self._superList[BaseClsName].destroy(self)
  BlockUtil:OGRE_RELEASE(self.m_Mtl)
end

function BlockModelBase:constructor(root)
  self._superList[BaseClsName].constructor(self, root)
end

function BlockModelBase:onSetDefaultAttr()
  self.root:SetAttrRenderType(BLOCKRENDER_MODEL)
end

function BlockModelBase:baseTexNeed4BitAlpha()
  return false
end

function BlockModelBase:getDrawType()
  local drawtype = BLOCKDRAW_OPAQUE
  if self:baseTexNeed4BitAlpha() then
    drawtype = BLOCKDRAW_XPARENT
  end
  return drawtype
end

function BlockModelBase:getBaseTexName(def)
  local name = ""
  if def then
    name = def.Texture1 or ""
  end
  return name, GETTEX_WITHDEFAULT
end

function BlockModelBase:onGetGeomName()
  return self.m_Def.Texture2
end

function BlockModelBase:getGeomMtl(psection, blockpos)
  return self.m_Mtl
end

function BlockModelBase:onGetBlockGeomID(psection, blockpos)
  local idbuf = {}
  local dirbuf = {}
  local pblock = psection:getBlock(blockpos)
  idbuf[1] = 0
  dirbuf[1] = math.mod(pblock:getData(), 4)
  return 1, idbuf, dirbuf
end

function BlockModelBase:onGetProtoBlockGeomID()
  local idbuf = {}
  local dirbuf = {}
  idbuf[1] = 0
  dirbuf[1] = DIR_NEG_Z
  return 1, idbuf, dirbuf
end

function BlockModelBase:onIsOpaqueCube()
  return false
end

function BlockModelBase:onHasSolidTopSurface()
  return false
end

function BlockModelBase:onGetDefaultGeomName()
  return "block"
end

function BlockModelBase:onCoverNeighbor(curblockdata, neighbor, neighbor_data, dir)
  return true
end

function BlockModelBase:convertDataByRotate(blockdata, rotatetype)
  local curDir = blockdata
  if rotatetype == ROTATE_90 or rotatetype == MIRROR_90 then
    curDir = BlockUtil:RotateDir90(curDir)
  elseif rotatetype == ROTATE_180 or rotatetype == MIRROR_180 then
    curDir = BlockUtil:ReverseDirection(curDir)
  elseif rotatetype == ROTATE_270 or rotatetype == MIRROR_270 then
    curDir = BlockUtil:ReverseDirection(BlockUtil:RotateDir90(curDir))
  elseif rotatetype == MIRROR_0 and curDir >= DIR_NEG_X and curDir <= DIR_POS_X then
    curDir = BlockUtil:ReverseDirection(curDir)
  elseif rotatetype == MIRROR_90 and curDir >= DIR_NEG_Z and curDir <= DIR_POS_Z then
    curDir = BlockUtil:ReverseDirection(curDir)
  elseif rotatetype == MIRROR_270 and curDir >= DIR_NEG_Z and curDir <= DIR_POS_Z then
    curDir = BlockUtil:ReverseDirection(curDir)
  elseif rotatetype == MIRROR_180 and curDir >= DIR_NEG_X and curDir <= DIR_POS_X then
    curDir = BlockUtil:ReverseDirection(curDir)
  end
  return curDir
end

function BlockModelBase:onCanAttachedToMecha(curblockdata, dir, neighbor_id, neighbor_data)
  return true
end

function BlockModelBase:getMipmapMethod()
  return 0
end

function BlockModelBase:getCollideAddHeight()
  return 0
end

function BlockModelBase:onInitMaterial(resid)
  self._superList[BaseClsName].onInitMaterial(self, resid)
  local newtexname, gettextype = self:getBaseTexName(self.m_Def)
  self.m_Mtl = BlockUtil:createRenderMaterial(newtexname, self.m_Def.gamemod, gettextype, self:getDrawType(), self:getMipmapMethod())
end

function BlockModelBase:onBlockAdded(pworld, blockpos)
end

function BlockModelBase:onCreateBlockMesh(psection, blockpos, poutmesh)
  local pblock = psection:getBlock(blockpos.x, blockpos.y, blockpos.z)
  local hastbn = false
  local geomCtx = BlockUtil:GenerateGeomSandboxContext()
  BlockMaterialUtil:getBlockVertexLight(psection, blockpos, geomCtx)
  local ngeom, idbuf, dirbuf = self:onGetBlockGeomID(psection, blockpos)
  local meshinfo = BlockGeomMeshInfo()
  local pmtl = self:getGeomMtl(psection, blockpos)
  local psubmesh = poutmesh:getSubMesh(pmtl, false)
  local geomDesc = GetGeomDesc()
  for i = 1, ngeom do
    if self.m_Geom then
      local dir = LuaInterface:band(dirbuf[i], tonumber("ffff", 16))
      local mirrortype = LuaInterface:band(LuaInterface:rshift(dirbuf[i], 16), 3)
      self.m_Geom:initGetGeomDesc(geomDesc)
      local paramMirrorType = 0 < mirrortype and mirrortype or 0
      BlockUtil:initGetGeomDesc(self.m_Geom, geomDesc, meshinfo, idbuf[i], 1, 0, dir, paramMirrorType, nil, 0, hastbn)
      BlockMaterialUtil:getGeomFaceVerts(self.m_Geom, meshinfo, idbuf[i], geomDesc)
      local fColor
      if self:isColorableBlock() and not self:onIsUseCustomModel() then
        fColor = tolua.cast(self:getBlockColor(pblock:getData()), "BlockVector")
      end
      BlockMaterialUtil:getUvTileByRenderMtl(geomCtx, tolua.cast(pmtl, "RenderBlockMaterial"))
      BlockMaterialUtil:addGeomBlockLight(psubmesh, meshinfo, blockpos, geomCtx, fColor, geomCtx)
    end
  end
end

function BlockModelBase:onGetDestroyTexture(pblock, desc)
  if desc then
    desc.gray = false
    desc.blendmode = BlockMaterialUtil:convertMiniwBlendModeType(BlockUtil.G.BlendModeType.BLEND_ALPHATEST)
  end
  return self.m_Mtl:getTexElement()
end

function BlockModelBase:onCreateBlockProtoMesh(protodata)
  local pmesh = SectionMesh:new()
  local geomDesc = GetGeomDesc()
  local meshinfo = BlockGeomMeshInfo()
  local psubmesh = pmesh:getSubMesh(self.m_Mtl, true)
  if self.m_Geom and psubmesh then
    local ngeom, idbuf, dirbuf = self:onGetProtoBlockGeomID()
    for i = 1, ngeom do
      self.m_Geom:initGetGeomDesc(geomDesc)
      BlockUtil:initGetGeomDesc(self.m_Geom, geomDesc, meshinfo, idbuf[i], 1, 0, dirbuf[i])
      BlockMaterialUtil:getGeomFaceVerts(self.m_Geom, meshinfo, idbuf[i], geomDesc)
      local fColor
      if self:isColorableBlock() and not self:onIsUseCustomModel() then
        fColor = tolua.cast(self:getBlockColor(protodata), "BlockVector")
      end
      local geomCtx = BlockUtil:GenerateDefaultGeomVertsLight()
      BlockMaterialUtil:addGeomFaceLight(psubmesh, meshinfo, nil, geomCtx, fColor, nil)
    end
  end
  pmesh:onCreate()
  return pmesh
end

function BlockModelBase:onCreateCollideData(coldetect, pworld, blockpos)
  if not pworld then
    return
  end
  local psection = pworld:getSection(blockpos)
  if not psection then
    return
  end
  if not self.m_Geom then
    return
  end
  local sgrid = blockpos - psection.m_Origin
  local ngeom, idbuf, dirbuf = self:onGetBlockGeomID(psection, sgrid)
  local minpos = WCoord()
  local maxpos = WCoord()
  local origin = blockpos * BLOCK_SIZE
  if s_CustomCollideHeight and self:getCollideAddHeight() ~= 0 then
    for i = 1, ngeom do
      if self.m_Geom:getMeshCount() > idbuf[i] then
        self.m_Geom:getBoundBox(minpos, maxpos, BlockMaterialUtil:convertSizeT(idbuf[i]), 1, dirbuf[i])
        maxpos = maxpos + origin
        maxpos.y = origin.y + self:getCollideAddHeight()
        coldetect:addObstacle(minpos + origin, maxpos)
      end
    end
  else
    for i = 1, ngeom do
      if self.m_Geom:getMeshCount() > idbuf[i] then
        self.m_Geom:getBoundBox(minpos, maxpos, BlockMaterialUtil:convertSizeT(idbuf[i]), 1, dirbuf[i])
        coldetect:addObstacle(minpos + origin, maxpos + origin)
      end
    end
  end
end

function BlockModelBase:onCreatePickData(coldetect, pworld, blockpos)
  s_CustomCollideHeight = false
  self:onCreateCollideData(coldetect, pworld, blockpos)
  s_CustomCollideHeight = true
end
