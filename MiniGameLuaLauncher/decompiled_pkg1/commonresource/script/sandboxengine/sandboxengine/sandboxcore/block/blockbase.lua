local BlockBase = SandboxClass:Class("BlockBase")
local Color_Num_Max = 16

function BlockBase:destroy()
  self.root = nil
  self.m_Geom = nil
  self.m_IsColorable = 0
end

function BlockBase:constructor()
  self.eventFuncList = {}
  self.m_IsColorable = 0
  self.m_Colors = {}
  for i = 0, Color_Num_Max - 1 do
    self.m_Colors[i] = 0
  end
end

function BlockBase:setRoot(root)
  self.root = root
end

function BlockBase:onIsSolid()
  return true
end

function BlockBase:isLiquid()
  return false
end

function BlockBase:onIsAir()
  return false
end

function BlockBase:onIsReplaceable()
  return self.m_Def.Replaceable > 0
end

function BlockBase:onGetGeomName()
  return ""
end

function BlockBase:onGetDefaultGeomName()
  return "cube"
end

function BlockBase:onIsOpaqueCube()
  return false
end

function BlockBase:onHasSolidTopSurface()
  if self:onIsOpaqueCube() then
    return true
  end
  return false
end

function BlockBase:convertDataByRotate(blockdata, rotatetype)
  return blockdata
end

function BlockBase:onSetDefaultAttr()
  self.root:SetAttrRenderType(BLOCKRENDER_MODEL)
  local attribute = self.root:getAttributePtr()
  if attribute then
    attribute:SetData_Bool("RenderTexRotByDir", self:onRenderTexRotByDir())
    attribute:SetData_Number("RenderTexRotByDir", self:onGetTickInterval())
    attribute:SetData_Bool("HasContainer", self:onHasContainer())
    attribute:SetData_Bool("IsOpaqueCube", self:onIsOpaqueCube())
    attribute:SetData_String("GetGeomName", self:onGetGeomName())
    attribute:SetData_String("GetDefaultGeomName", self:onGetDefaultGeomName())
    attribute:SetData_Bool("IsSolid", self:onIsSolid())
    attribute:SetData_Bool("IsLiquid", self:onIsLiquid())
    attribute:SetData_Bool("IsAir", self:onIsAir())
    attribute:SetData_Bool("IsReplaceable", self:onIsReplaceable())
    attribute:SetData_Bool("CanProvidePower", self:onCanProvidePower())
    attribute:SetData_Bool("CanTickImmediate", self:onCanTickImmediate())
    attribute:SetData_Bool("HasActorCollidedWithBlockLogic", self:onHasActorCollidedWithBlockLogic())
    attribute:SetData_Bool("IsUseCustomModel", self:onIsUseCustomModel())
    attribute:SetData_Number("GetDrawType", self:getDrawType())
    attribute:SetData_Number("GetBlockHeight", self:onGetBlockHeight())
  end
end

function BlockBase:onCanBlocksMovement(pworld, blockpos)
  return self:defBlockMove()
end

function BlockBase:generateGeom()
  local geomname = self:onGetGeomName()
  if string.len(geomname) > 0 then
    self.m_Geom = BlockMaterialMgr:getGeomTemplate(BlockMaterialUtil:convertMiniwFixedString(geomname))
  end
  if not self.m_Geom then
    local defaultGeomName = self:onGetDefaultGeomName()
    if string.len(defaultGeomName) > 0 then
      self.m_Geom = BlockMaterialMgr:getGeomTemplate(BlockMaterialUtil:convertMiniwFixedString(defaultGeomName))
    end
  end
end

function BlockBase:getDrawType()
  return BLOCKDRAW_OPAQUE
end

function BlockBase:getMipmapMethod()
  return 0
end

function BlockBase:onGetBlockHeight(blockdata)
  return 1
end

function BlockBase:isColorableBlock()
  return self.m_IsColorable == 1
end

function BlockBase:onIsUseCustomModel()
  if self.m_Def and self.m_Def.Texture2 then
    local num = tonumber(self.m_Def.Texture2) or 0
    return num ~= 0
  end
  return false
end

function BlockBase:getBlockColor(blockdata)
  if blockdata < 0 or 15 < blockdata then
    blockdata = 0
  end
  return self.m_Colors[blockdata] or 0
end

function BlockBase:defBlockMove()
  if self.m_Def then
    return LuaInterface:band(self.m_Def.MoveCollide, 1) ~= 0
  else
    return false
  end
end

function BlockBase:onGetBlockGeomID(psection, blockpos)
  local idbuf = {}
  local dirbuf = {}
  local pblock = psection:getBlock(blockpos)
  idbuf[1] = 0
  dirbuf[1] = math.mod(pblock:getData(), 4)
  return 1, idbuf, dirbuf
end

function BlockBase:onGetProtoBlockGeomID()
  local idbuf = {}
  local dirbuf = {}
  idbuf[1] = 0
  dirbuf[1] = DIR_NEG_Z
  return 1, idbuf, dirbuf
end

function BlockBase:onCreateCollideData(coldetect, pworld, blockpos)
  if coldetect then
    coldetect:addObstacle(blockpos * BlockUtil.GBLOCK_SIZE, (blockpos + BlockUtil:GenerateWCoord(1, 1, 1)) * BlockUtil.GBLOCK_SIZE)
  end
end

function BlockBase:onCreatePickData(coldetect, pworld, blockpos)
  self:onCreateCollideData(coldetect, pworld, blockpos)
end

function BlockBase:onCanAttachedToMecha(curblockdata, dir, neighbor_id, neighbor_data)
  return false
end

function BlockBase:createContainer(pworld, blockpos)
  return nil
end

function BlockBase:onHasContainer()
  return false
end

function BlockBase:onCanPlacedAgain(pworld, placeblockid, colpoint, blockpos, placeinto, face)
  return false
end

function BlockBase:onCanProvidePower()
  return false
end

function BlockBase:onIsBuddyBlockID(blockid)
  return self.m_BlockResID == blockid
end

function BlockBase:onRenderTexRotByDir()
  return false
end

function BlockBase:onGetTickInterval()
  return 10
end

function BlockBase:onCanTickImmediate()
  return true
end

function BlockBase:onGetPlaceBlockData(pworld, blockpos, face, hitptx, hitpty, hitptz, def_blockdata)
  return def_blockdata
end

function BlockBase:onGetPlaceBlockDataByPlayer(pworld, player)
  return 0
end

function BlockBase:onBlockDestroyedBy(pworld, blockpos, blockdata, destroytype, bywho)
end

function BlockBase:onEvent(pworld, blockpos, eventid, eventparam)
  return false
end

function BlockBase:onHasActorCollidedWithBlockLogic()
  return false
end

function BlockBase:onActorCollidedWithBlock(pworld, blockpos, actor)
  return false
end

function BlockBase:onActorWalking(pworld, blockpos, actor)
end

function BlockBase:onFertilized(pworld, blockpos, fertiliser)
end

function BlockBase:onCanPutOntoPos(pworld, blockpos)
  if not pworld then
    return false
  end
  local blockid = pworld:getBlockID(blockpos)
  return blockid == 0 or BlockMaterialMgr:getMaterial(blockid) and BlockMaterialMgr:getMaterial(blockid):isReplaceable()
end

function BlockBase:onCanPutOntoFace(pworld, blockpos, face)
  return self:onCanPutOntoPos(pworld, blockpos)
end

function BlockBase:onCanStayOnPos(pworld, blockpos)
  return true
end

function BlockBase:onOutputStrongEnergy(pworld, blockpos, dir, blockrelativepos)
  return 0
end

function BlockBase:onOutputWeakEnergy(pworld, blockpos, dir)
  return 0
end

function BlockBase:onCanOutputQuantityEnergy()
  return false
end

function BlockBase:onOutputQuantityEnergy(pworld, blockpos, dir)
  return 0
end

function BlockBase:onConvertDirToData(blockdata, dir)
  return blockdata
end

function BlockBase:onCanPutOntoPlayer(pworld, blockpos, player)
  return true
end

function BlockBase:onDropBlockAsItemWithToolId(pworld, blockpos, blockdata, droptype, chance, useToolId)
  self:onDropBlockAsItem(pworld, blockpos, blockdata, droptype, chance)
end

function BlockBase:onDropBlockAsItem(pworld, blockpos, blockdata, droptype, chance)
  if not pworld then
    return
  end
  if droptype == BLOCK_MINE_NONE then
    return
  end
  if chance < BlockMaterialUtil:GenRandomFloat() then
    return
  end
  local blockid = self.m_BlockResID
  local def = self.m_Def
  if not def then
    return
  end
  if pworld:CheckBlockSettingEnable(self.root, ENABLE_DROPITEM) == 0 then
    return
  end
  local itemid = 0
  local itemnum = 0
  local r = math.mod(BlockMaterialUtil:rand(), 10000)
  if def.MineTool == 0 and droptype == BLOCK_MINE_NOTOOL then
    droptype = BLOCK_MINE_TOOLFIT
  end
  if droptype == BLOCK_MINE_NOTOOL then
    itemnum = BlockUtil:GetItemNumByOdds(def.HandMineDrops.odds)
    if 0 < itemnum then
      itemid = def.HandMineDrops.item
    end
  elseif droptype == BLOCK_MINE_PRECISE then
    itemid = def.PreciseDrop
    itemnum = 1
  else
    for i = 0, MAX_TOOLMINE_DROP do
      itemid = def.ToolMineDrops[i].item
      if 0 < itemid then
        itemnum = BlockUtil:GetItemNumByOdds(def.ToolMineDrops[i].odds)
        if 0 < itemnum then
          break
        end
      end
    end
  end
  local protodata = 0
  if itemid <= 4096 then
    protodata = self:isColorableBlock() and BlockMaterialMgr:getMaterial(itemid) and BlockMaterialMgr:getMaterial(itemid):isColorableBlock() and blockdata or 0
  end
  if 0 < itemid and 0 < itemnum then
    if 1 < BlockMaterial.m_DigLuckBuff then
      itemnum = itemnum * BlockMaterial.m_DigLuckBuff
    end
    self:onDoDropItem(pworld, blockpos, itemid, itemnum, protodata)
  end
  if 0 < BlockMaterial.m_DigLuckEnchant and droptype == BLOCK_MINE_TOOLFIT then
    local itemid = def.ToolMineDrops[0].item
    if 0 < itemid then
      local addprob
      local n = CalDropItemCallCount(BlockMaterial.m_DigLuckEnchant, addprob) - 1
      for i = 0, n do
        if BlockUtil:GenRandomInt(10000) < def.ToolMineDrops[0].odds then
          self:onDoDropItem(pworld, blockpos, itemid, 1, protodata)
        end
      end
    end
  end
end

function BlockBase:onHasDestroyScore(blockdata)
  return true
end

function BlockBase:onGetDestroyHardness(blockdata)
  return self.m_Def.Hardness
end

function BlockBase:onCanDestroy(pworld, blockpos)
  return true
end

function BlockBase:onHasActorCollided(pworld, blockpos, includeVehicle)
  local cd = CollisionDetect()
  cd:reset()
  self:onCreateCollideData(cd, pworld, blockpos)
  local box = CollideAABB()
  box.pos = cd:getCollideMin()
  box.dim = cd:getCollideMax() - box.pos
  local actors
  pworld:getActorsInBox(actors, box, -1, includeVehicle)
  for i = 0, actors.size() do
    local lo = actors[i]:getLocoMotion()
    if lo then
      local physxMotion = tolua.cast(lo, "PhysicsLocoMotion")
      if physxMotion and physxMotion.m_PhysActor then
        return true
      end
    end
    local actortype = actors[i]:getObjType()
    if actortype == OBJ_TYPE_MONSTER or actortype == OBJ_TYPE_ROLE or actortype == OBJ_TYPE_MINECART or actortype == OBJ_TYPE_ARROW or actortype == OBJ_TYPE_COBBLE then
      return true
    end
  end
  return false
end

function BlockBase:onSetSpecialBlockActive(pworld, blockpos, bActive)
end

function BlockBase:onSetFuncBlockTrigger(pworld, blockpos, bActive)
end

function BlockBase:onGetFuncBlockTrigger(pworld, blockpos)
  return 0
end

function BlockBase:onRefreshCusotmBlock()
end

function BlockBase:onGetPhisicMeshBit(psection, blockpos)
  if not psection then
    return
  end
  if self:onIsUseCustomModel() then
    local idbuf = {}
    local dirbuf = {}
    local ngeom = 1
    local meshinfo = BlockGeomMeshInfo()
    localpblock = psection:getBlock(blockpos)
    idbuf[0] = 0
    dirbuf[0] = math.mod(pblock:getData(), 4)
    if not self.m_Geom then
      return
    end
    local dir = LuaInterface:band(dirbuf[0], tonumber("ffff", 16))
    local mirrortype = LuaInterface:band(LuaInterface:rshift(dirbuf[0], 16), 3)
    local key = tostring(idbuf[0]) .. "_" .. tostring(dir) .. "_" .. tostring(mirrortype)
    local cache = m_Geom:getPhisicMeshBitBaseCache(key)
    if cache then
      return cache
    end
    if 0 < mirrortype then
      self.m_Geom:getFaceVerts(meshinfo, idbuf[0], 1, 0, dir, mirrortype)
    else
      self.m_Geom:getFaceVerts(meshinfo, idbuf[0], 1, 0, dir)
    end
    local infos
    infos.push_back(meshinfo)
    return self.m_Geom:getPhisicMeshBitBase(key, infos)
  end
  return nil
end

function BlockBase:onGetPhisicMeshBitWithWorld(pworld, blockpos, precision, size)
  return nil
end

function BlockBase:onIgnoreCheckUpBlockWhenNotify(ignore)
end

function BlockBase:onTickCS()
end

function BlockBase:onGetBlockLightSrc(iBlockData)
  return BlockMaterial.m_LightValue[self.m_BlockResID] or 0
end

function BlockBase:onDropItemImmuneFire()
  return false
end

function BlockBase:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function BlockBase:showTestTip(str)
  ShowGameTips(str or "")
end

function BlockBase:getFaceMtl(biome, dir, blockdata, facecolor)
end

function BlockBase:onGetFaceMtl(biome, dir, blockdata, facecolor)
end

function BlockBase:onCoverNeighbor(curblockdata, neighbor, neighbor_data, dir)
  return false
end

function BlockBase:onGetTickRandomly()
  return false
end

function BlockBase:onRootInit(resid)
end

function BlockBase:onInitMaterial(resid)
  self.m_BlockResID = resid
  self.m_Def = BlockDefCsv:get(resid)
  self:generateGeom()
  self.m_IsColorable = 1
  for i = 0, Color_Num_Max - 1 do
    local ret = GetColorFromBlockInfo(self.m_BlockResID, i)
    if ret == -1 then
      m_IsColorable = 0
      break
    end
    self.m_Colors[i] = ret
  end
  self.m_DefaultBlockId = GetDefaultBlockId(self.m_BlockResID)
end

function BlockBase:onBlockAdded(pworld, blockpos)
end

function BlockBase:onBlockRemoved(pworld, blockpos, blockid, blockdata)
end

function BlockBase:onCreateBlockMesh(psection, blockpos, poutmesh)
end

function BlockBase:onCreateBlockMeshEx(psection, blockpos, poutmesh)
end

function BlockBase:onCreateBlockMeshWithContainer(psection, blockpos, poutmesh, pContainer)
end

function BlockBase:onCreateBlockProtoMesh(protodata)
end

function BlockBase:onGetDestroyTexture(pblock, desc)
end

function BlockBase:onPlayRandEffect(pworld, blockpos)
end

function BlockBase:onTrigger(pworld, blockpos, face, player, colpoint)
end

function BlockBase:onBlockPlacedBy(pworld, blockpos, player)
end

function BlockBase:onBlockPlacedBy2(pworld, blockpos, player, colpoint, placeinto, face)
end

function BlockBase:onNotify(pworld, blockpos, blockid)
end

function BlockBase:OnCreateBlockMeshWithContainer(ctx)
  local contextData = ctx:GetParamData()
  local psection = contextData.section
  local blockpos = contextData.pos
  local poutmesh = contextData.outmesh
  local pContainer = contextData.container
  self:onCreateBlockMeshWithContainer(psection, blockpos, poutmesh, pContainer)
end

function BlockBase:onBlockTick(pworld, blockpos)
end

function BlockBase:onChangeGeom()
  local geomname = self:onGetGeomName()
  if string.len(geomname) > 0 then
    local geom = BlockMaterialMgr:getGeomTemplate(BlockMaterialUtil:convertMiniwFixedString(geomname))
    if geom then
      self.m_Geom = geom
      local attribute = self.root:getAttributePtr()
      if attribute then
        attribute:SetData_Bool("HasGeom", true)
      end
    else
      print("onChangeGeom error ", tostring(geomname))
    end
  end
end

function BlockBase:onHasGeom()
  return self.m_Geom ~= nil
end

function BlockBase:onGetCollisionBoundingBox(box, pworld, blockpos)
  return true
end

function BlockBase:onIsLiquid()
  return false
end
