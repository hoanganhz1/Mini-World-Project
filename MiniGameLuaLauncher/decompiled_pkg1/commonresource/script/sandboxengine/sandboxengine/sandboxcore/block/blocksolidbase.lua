local BaseClsName = "BlockBase"
local BlockSolidBase = SandboxClass:Class("BlockSolidBase", BaseClsName)

function BlockSolidBase:destroy()
  self._superList[BaseClsName].destroy(self)
  BlockUtil:OGRE_RELEASE(self.m_Mtl)
end

function BlockSolidBase:constructor(root)
  self._superList[BaseClsName].constructor(self, root)
end

function BlockSolidBase:onInitMaterial(resid)
  self._superList[BaseClsName].onInitMaterial(self, resid)
  if self:onIsUseCustomModel() then
    self.m_Mtl = BlockMaterialMgr:createRenderMaterial(self.m_Def.Texture1, self.m_Def.gamemod, GETTEX_WITHDEFAULT, BLOCKDRAW_LITTLE)
  end
end

function BlockSolidBase:onSetDefaultAttr()
  if self:onIsUseCustomModel() then
    self.root:SetAttrRenderType(BLOCKRENDER_MODEL)
  end
  self.root:SetAttrRenderType(BLOCKRENDER_CUBE)
end

function BlockSolidBase:getDrawType()
  local drawtype = BLOCKDRAW_OPAQUE
  if self:baseTexNeed4BitAlpha() then
    drawtype = BLOCKDRAW_XPARENT
  end
  return drawtype
end

function BlockSolidBase:onGetGeomName()
  if self:onIsUseCustomModel() then
    return self.m_Def.Texture2
  end
  return "cube"
end

function BlockSolidBase:onGetBlockHeight(blockdata)
  return 1
end

function BlockSolidBase:onIsOpaqueCube()
  return true
end

function BlockSolidBase:onCanAttachedToMecha(curblockdata, dir, neighbor_id, neighbor_data)
  return self.m_BlockResID >= 200
end

function BlockSolidBase:onCanBlocksMovement(pworld, blockpos)
  return true
end

function BlockSolidBase:onGetBlockGeomID(psection, blockpos)
  local idbuf = {}
  local dirbuf = {}
  local pblock = psection:getBlock(blockpos)
  idbuf[1] = 0
  dirbuf[1] = math.mod(pblock:getData(), 4)
  return 1, idbuf, dirbuf
end

function BlockSolidBase:onGetProtoBlockGeomID()
  local idbuf = {}
  local dirbuf = {}
  idbuf[1] = 0
  dirbuf[1] = DIR_NEG_Z
  return 1, idbuf, dirbuf
end

function BlockSolidBase:onCoverNeighbor(curblockdata, neighbor, neighbor_data, dir)
  if self:onIsUseCustomModel() then
    return false
  end
  local neighbor = tolua.cast(neighbor, "NewBlockMaterial")
  if dir == DIR_POS_Y then
    if neighbor and neighbor:getBlockHeight(neighbor_data) < 0 then
      return false
    end
    local h = self:onGetBlockHeight(curblockdata)
    return h == 1 or h < 0
  elseif dir == DIR_NEG_Y then
    if neighbor and neighbor:GetAttrRenderType() == BLOCKRENDER_FLUID then
      return false
    end
    local h = 0
    if neighbor then
      h = neighbor:getBlockHeight(neighbor_data)
    end
    if 0 <= h and h < 1 then
      return false
    end
    return 0 < self:onGetBlockHeight(curblockdata)
  else
    local h = self:onGetBlockHeight(curblockdata)
    if h == 1 then
      return true
    end
    local nh = 0
    if neighbor then
      nh = neighbor:getBlockHeight(neighbor_data)
    end
    if 0 <= nh then
      return h >= nh
    else
      return h <= nh
    end
  end
end

function BlockSolidBase:onCreateBlockMesh(psection, blockpos, poutmesh)
  local pblock = psection:getBlock(blockpos.x, blockpos.y, blockpos.z)
  local curblockdata = pblock:getData()
  local blockheight = self:onGetBlockHeight(curblockdata)
  local specialdir = DIR_NOT_INIT
  if 0 < blockheight and blockheight < 1 then
    specialdir = DIR_POS_Y
  elseif blockheight < 0 and -1 < blockheight then
    specialdir = DIR_NEG_Y
  end
  local biome = DefMgr:getBiomeDef(1)
  local geomCtx = BlockUtil:GenerateGeomSandboxContext()
  for d = 0, 5 do
    local dir = d
    if self.root.m_DisableCoverFaceOpt or dir == specialdir or not psection:getNeighborCover(blockpos, self.root, curblockdata, dir) then
      BlockMaterialUtil:getFaceVertexLight(psection, blockpos, dir, geomCtx)
      local facecolor = BlockVector(255, 255, 255, 255)
      local pmtl, fColor = self:onGetFaceMtl(biome, dir, pblock:getData(), facecolor)
      if pmtl and self.m_Geom then
        local geomDesc = GetGeomDesc()
        self.m_Geom:initGetGeomDesc(geomDesc)
        local pblock = psection:getBlock(blockpos)
        local curblockdata = pblock:getData()
        local blockheight = self:onGetBlockHeight(curblockdata)
        local mesh = BlockGeomMeshInfo()
        if blockheight == 1 then
          geomDesc = nil
        else
          geomDesc.blockheight = blockheight
          geomDesc.uvdir = 1
        end
        BlockMaterialUtil:getGeomFaceVerts(self.m_Geom, mesh, dir, geomDesc)
        BlockMaterialUtil:getUvTileByRenderMtl(geomCtx, tolua.cast(pmtl, "RenderBlockMaterial"))
        local psubmesh = poutmesh:getSubMesh(tolua.cast(pmtl, "RenderBlockMaterial"))
        if psubmesh then
          BlockMaterialUtil:addGeomFaceLight(psubmesh, mesh, blockpos, geomCtx, tolua.cast(fColor, "BlockVector"), geomCtx)
        end
      end
    end
  end
end

function BlockSolidBase:onGetDestroyTexture(pblock, desc)
  if desc then
    desc.gray = false
    desc.blendmode = BlockMaterialUtil:convertMiniwBlendModeType(BlockUtil.G.BlendModeType.BLEND_OPAQUE)
  end
  local texElement
  if self:onIsUseCustomModel() then
    texElement = self.m_Mtl:getTexElement()
  elseif self.m_Mtls[DIR_NEG_X] then
    texElement = self.m_Mtls[DIR_NEG_X]:getTexElement()
  end
  local result = MNSandbox.SandboxResult(nil, true)
  result:SetData_Userdata("BlockTexElement", texElement)
  return result
end

function BlockSolidBase:onCreateBlockProtoMesh(protodata)
  local pmesh = SectionMesh:new()
  local blockdata = protodata
  local blockheight = self:onGetBlockHeight(blockdata)
  local biome = DefMgr:getBiomeDef(0)
  for d = 0, 6 do
    local dir = d
    local facecolor = BlockVector(255, 255, 255, 255)
    local rbmtl, fColor = self:onGetFaceMtl(biome, dir, blockdata, facecolor)
    local psubmesh = pmesh:getSubMesh(tolua.cast(rbmtl, "RenderBlockMaterial"), true)
    if self.m_Geom then
      local mesh = BlockGeomMeshInfo()
      if blockheight == 1 then
        self.m_Geom:getFaceVerts(mesh, BlockMaterialUtil:convertSizeT(dir))
      else
        self.m_Geom:getFaceVerts(mesh, BlockMaterialUtil:convertSizeT(dir), blockheight, 1)
      end
      if psubmesh then
        local geomCtx = BlockUtil:GenerateDefaultGeomVertsLight()
        BlockMaterialUtil:addGeomFaceLight(psubmesh, mesh, nil, geomCtx, tolua.cast(facecolor, "BlockVector"), nil)
      end
    end
  end
  pmesh:onCreate()
  return pmesh
end

function BlockSolidBase:onCreateCollideData(coldetect, pworld, blockpos)
  if not pworld then
    return
  end
  local blockheight = self:onGetBlockHeight(pworld:getBlockData(blockpos))
  local BLOCK_SIZE = BlockUtil.G.BLOCK_SIZE
  local pos = blockpos * BLOCK_SIZE
  if 0 <= blockheight then
    coldetect:addObstacle(pos, pos + BlockUtil:GenerateWCoord(BLOCK_SIZE, BLOCK_SIZE * blockheight, BLOCK_SIZE))
  else
    coldetect:addObstacle(pos + BlockUtil:GenerateWCoord(0, BLOCK_SIZE * (1 + blockheight), 0), pos + BlockUtil:GenerateWCoord(BLOCK_SIZE, BLOCK_SIZE, BLOCK_SIZE))
  end
end
