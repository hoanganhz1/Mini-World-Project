local this = script.this
local m_topMtl, m_bottomMtl
local m_TopMtls = {}
local m_SideMtls = {}

local function GenRandomInt(x, y)
  return BlockUtil:GenRandomInt(x, y)
end

local function addGrassSideColor(basename, color, dirttex, overlaytex)
  if m_SideMtls[color] then
    return
  end
  local mtlname = BlockMaterialUtil:convertMiniwFixedString(tostring(basename) .. "_" .. tostring(color))
  local rbmtl = BlockMaterialMgr:getRenderMaterial(mtlname)
  if rbmtl then
    rbmtl:addRef()
  else
    local path = BlockMaterialUtil:convertMiniwFixedString(tostring(basename) .. "_side")
    rbmtl = GrassSideMaterial:new(color, dirttex, overlaytex, path, BLOCKDRAW_OPAQUE, 0, this.m_Def.gamemod)
    BlockMaterialMgr:addRenderMaterial(mtlname, rbmtl)
  end
  m_SideMtls[color] = rbmtl
end

local function addGrassTopColor(basename, color, grasstex)
  if m_TopMtls[color] then
    return
  end
  local mtlname = BlockMaterialUtil:convertMiniwFixedString(tostring(basename) .. "_" .. tostring(color))
  local rbmtl = BlockMaterialMgr:convertRenderMaterial(mtlname)
  if rbmtl then
    rbmtl:addRef()
  else
    local path = BlockMaterialUtil:convertMiniwFixedString(tostring(basename) .. "_top")
    rbmtl = GrassTopMaterial:new(color, grasstex, path, BLOCKDRAW_OPAQUE, 0, m_Def.gamemod)
    BlockMaterialMgr:addRenderMaterial(mtlname, rbmtl)
  end
  m_TopMtls[color] = rbmtl
end

function script.Method.OnInit(_)
  this:SetAttrRenderType(BLOCKRENDER_CUBE)
  this:SetToggleTickRandomly(true)
  local blockdef = this.m_Def
  local strTexture1 = blockdef.Texture1 or ""
  local dirttex = RenderBlockMaterial:loadBlockTexture(strTexture1 .. "_side", blockdef.gamemod, 1)
  local overlaytex = RenderBlockMaterial:loadBlockTexture(strTexture1 .. "_side_overlay", blockdef.gamemod, 1)
  if dirttex and overlaytex then
    for i = BIOME_OCEAN, MAX_BIOME_TYPE - 1 do
      local biomDef = DefMgr:getBiomeDef(i)
      if biomDef then
        addGrassSideColor(strTexture1, biomDef.GrassColor, dirttex, overlaytex)
      end
    end
    BlockMaterialUtil:doReleaseTextureData(dirttex)
    BlockMaterialUtil:doReleaseTextureData(overlaytex)
  end
  if BlockUtil:isExpObjTool() then
    local grasstex = RenderBlockMaterial:loadBlockTexture(strTexture1 .. "_top", blockdef.gamemod, 1)
    if grasstex then
      for i = BIOME_OCEAN, MAX_BIOME_TYPE - 1 do
        local biomDef = DefMgr:getBiomeDef(i)
        if biomDef then
          addGrassTopColor(strTexture1, biomDef.GrassColor, dirttex, grasstex)
        end
      end
      BlockMaterialUtil:doReleaseTextureData(grasstex)
    end
  end
  m_topMtl = BlockMaterialMgr:createRenderMaterial(strTexture1 .. "_top", blockdef.gamemod, GETTEX_WITHDEFAULT)
  local bottomid = resid == BLOCK_PLANTSPACE_SOIL and BLOCK_PLANTSPACE_STONE or BLOCK_DIRT
  local bottomdef = BlockDefCsv:get(bottomid)
  m_bottomMtl = BlockMaterialMgr:createRenderMaterial(bottomdef.Texture1, bottomdef.gamemod, GETTEX_WITHDEFAULT)
end

function script.Method.OnRelease(_)
  m_topMtl:release()
  m_bottomMtl:release()
  for key, mtl in pairs(m_TopMtls) do
    mtl:release()
  end
  for key, mtl in pairs(m_SideMtls) do
    mtl:release()
  end
end

function script.Method.PlayRandEffect(_, pworld, blockpos)
  if pworld and GenRandomInt(1000) == 0 and (pworld:getHours() < 5 or pworld:getHours() > 22) then
    local ng = TopCoord(blockpos)
    local pos = ng * BLOCK_SIZE + BlockUtil:GenerateWCoord(GenRandomInt(BLOCK_SIZE), GenRandomInt(BLOCK_SIZE), GenRandomInt(BLOCK_SIZE))
    pworld:getEffectMgr():playParticleEffectAsync("particles/1036.ent", pos, 100, BlockMaterialUtil:GenRandomFloat() * 360, 0, false)
  end
end

function script.Method.BlockTick(_, pworld, blockpos)
  if not pworld then
    return
  end
  if this:getBlockResID() == BLOCK_PLANTSPACE_SOIL then
    return
  end
  if pworld and pworld:onServer() then
    local uppos = BlockUtil:GenerateWCoord(0, 1, 0) + blockpos
    local lt = pworld:getBlockLightValue(uppos)
    if lt < 4 and pworld:getLightOpacity(uppos) > 2 then
      if pworld:getCurMapID() < BlockUtil.G.MAPID_MENGYANSTAR then
        pworld:setBlockAll(blockpos, BLOCK_DIRT, 0)
      end
    elseif 9 <= lt then
      for i = 1, 4 do
        local x = blockpos.x + GenRandomInt(-1, 1)
        local y = blockpos.y + GenRandomInt(-3, 1)
        local z = blockpos.z + GenRandomInt(-1, 1)
        local uppos = BlockUtil:GenerateWCoord(x, y + 1, z)
        local upid = pworld:getBlockID(uppos)
        if pworld:getBlockID(x, y, z) == BLOCK_DIRT and pworld:getBlockLightValue(uppos) >= 4 and pworld:getLightOpacity(uppos) <= 2 then
          pworld:setBlockAll(x, y, z, BLOCK_GRASS, 0)
        end
      end
    end
  end
end

function script.Method.GetFaceMtl(_, biome, dir, blockdata, facecolor)
  local pmtl
  if biome then
    local biomecolor = biome.GrassColor
    if dir == DIR_POS_Y then
      if BlockUtil:isExpObjTool() then
        pmtl = m_TopMtls[biomecolor] or m_topMtl
      else
        pmtl = m_topMtl
      end
      BlockMaterialUtil:assignBlockVector(facecolor, biomecolor)
    elseif dir == DIR_NEG_Y then
      pmtl = m_bottomMtl
    else
      pmtl = m_SideMtls[biomecolor] or m_bottomMtl
    end
  end
  return pmtl, facecolor
end

function script.Method.GetDestroyTexture(_, pblock, desc)
  if desc then
    desc.gray = false
    desc.blendmode = BlockMaterialUtil:convertMiniwBlendModeType(BlockUtil.G.BlendModeType.BLEND_OPAQUE)
  end
  return m_bottomMtl:getTexElement()
end

function script.Method.OnBlockPlacedBy(_, pworld, blockpos, player)
  if not pworld then
    return
  end
  if pworld and this:getBlockResID() == BLOCK_GRASS and pworld:getCurMapID() >= BlockUtil.G.MAPID_MENGYANSTAR and pworld:getBlockID(DownCoord(blockpos)) ~= BLOCK_PLANTSPACE_DIRTBASE then
    pworld:setBlockAll(blockpos, BLOCK_PLANTSPACE_DRYDIRT, 0)
  end
end

function script.Method.OnNotify(_, pworld, blockpos, blockid)
  if not pworld then
    return
  end
  if this:getBlockResID() == BLOCK_GRASS and pworld:getCurMapID() >= BlockUtil.G.MAPID_MENGYANSTAR and pworld:getBlockID(DownCoord(blockpos)) ~= BLOCK_PLANTSPACE_DIRTBASE then
    pworld:setBlockAll(blockpos, BLOCK_PLANTSPACE_DRYDIRT, 0)
  end
end
