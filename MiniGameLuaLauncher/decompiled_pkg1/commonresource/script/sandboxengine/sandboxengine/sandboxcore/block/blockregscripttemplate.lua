local BlockRegScriptTemplate = SandboxClass:Class("BlockRegScriptTemplate")

function BlockRegScriptTemplate:constructor(script, blockClsName)
  self.m_blockinstance = nil
  self:regScript(script, blockClsName)
end

function BlockRegScriptTemplate:getBlockInstance()
  return self.m_blockinstance
end

function BlockRegScriptTemplate:regScript(script, blockClsName)
  local blockInstance
  if not script or not blockClsName then
    print("BlockRegScriptTemplate error:" .. tostring(script) .. tostring(blockClsName))
    return
  end
  
  function script.Event.OnInitMaterialScript(ctx)
    local paramData = ctx:GetParamData()
    blockInstance = blockClsName:new()
    blockInstance:setRoot(paramData.mtl)
    blockInstance:onInitMaterial(paramData.resid)
    blockInstance:onSetDefaultAttr()
    self.m_blockinstance = blockInstance
  end
  
  function script.Event.OnRelease(ctx)
    blockInstance:destroy()
  end
  
  function script.Event.OnSetDefaultAttr(ctx)
  end
  
  function script.Method.PlayRandEffect(mtlRoot, pworld, pos)
    blockInstance:onPlayRandEffect(pworld, pos)
  end
  
  function script.Method.CreateBlockMesh(mtlRoot, psection, blockpos, poutmesh)
    blockInstance:onCreateBlockMesh(psection, blockpos, poutmesh)
  end
  
  function script.Method.GetFaceMtl(mtlRoot, biome, dir, blockdata, facecolor)
    local pmtl, fColor = blockInstance:onGetFaceMtl(biome, dir, blockdata, facecolor)
    return pmtl
  end
  
  function script.Method.BlockTick(mtlRoot, pworld, pos)
    blockInstance:onBlockTick(pworld, pos)
  end
  
  function script.Method.CreatePickData(mtlRoot, coldetect, pworld, blockpos)
    blockInstance:onCreatePickData(coldetect, pworld, blockpos)
  end
  
  function script.Method.CreateCollideData(mtlRoot, coldetect, pworld, blockpos)
    blockInstance:onCreateCollideData(coldetect, pworld, blockpos)
  end
  
  function script.Method.CoverNeighbor(mtlRoot, curblockdata, neighbor, neighbor_data, dir)
    return blockInstance:onCoverNeighbor(curblockdata, neighbor, neighbor_data, dir)
  end
  
  function script.Method.OnActorWalking(mtlRoot, pworld, blockpos, actor)
    blockInstance:onActorWalking(pworld, blockpos, actor)
  end
  
  function script.Method.GetGeomName(mtlRoot)
    return blockInstance:onGetGeomName()
  end
  
  function script.Method.HasGeom(mtlRoot, propCtx)
    local bHasGeom = blockInstance:onHasGeom()
    propCtx:SetData_Bool("HasGeom", bHasGeom)
    return bHasGeom
  end
  
  function script.Method.GetBlockHeight(mtlRoot, blockdata)
    return blockInstance:onGetBlockHeight(blockdata)
  end
  
  function script.Method.GetCollisionBoundingBox(mtlRoot, box, pworld, blockpos)
    return blockInstance:onGetCollisionBoundingBox(box, pworld, blockpos)
  end
  
  function script.Method.HasSolidTopSurface(mtlRoot)
    return blockInstance:onHasSolidTopSurface()
  end
  
  function script.Method.ConvertDataByRotate(mtlRoot, blockdata, rotatetype)
    return blockInstance:convertDataByRotate(blockdata, rotatetype)
  end
  
  function script.Method.CreateBlockProtoMesh(mtlRoot, protodata)
    return blockInstance:onCreateBlockProtoMesh(protodata)
  end
  
  function script.Method.GetBlockLightSrc(mtlRoot, iBlockData)
    return blockInstance:onGetBlockLightSrc(iBlockData)
  end
  
  function script.Method.RenderTexRotByDir(mtlRoot, propCtx)
    local b = blockInstance:onRenderTexRotByDir()
    propCtx:SetData_Bool("RenderTexRotByDir", b)
    return b
  end
  
  function script.Method.CreateBlockMeshEx(mtlRoot, psection, blockpos, poutmesh)
    return blockInstance:onCreateBlockMeshEx(psection, blockpos, poutmesh)
  end
  
  function script.Method.CreateBlockMeshWithContainer(mtlRoot, psection, blockpos, poutmesh, pContainer)
    return blockInstance:onCreateBlockMeshWithContainer(psection, blockpos, poutmesh, pContainer)
  end
  
  function script.Method.GetDestroyTexture(mtlRoot, pblock, desc)
    return blockInstance:onGetDestroyTexture(pblock, desc)
  end
  
  function script.Method.OnNotify(mtlRoot, pworld, blockpos, blockid)
    blockInstance:onNotify(pworld, blockpos, blockid)
  end
  
  function script.Method.IsOpaqueCube(mtlRoot)
    return blockInstance:onIsOpaqueCube()
  end
  
  function script.Method.GetDefaultGeomName(mtlRoot)
    return blockInstance:onGetDefaultGeomName()
  end
  
  function script.Method.CreateContainer(mtlRoot, pworld, blockpos)
    return blockInstance:createContainer(pworld, blockpos)
  end
  
  function script.Method.HasContainer(mtlRoot)
    return blockInstance:onHasContainer()
  end
  
  function script.Method.BlockAdded(mtlRoot, pworld, blockpos)
    blockInstance:onBlockAdded(pworld, blockpos)
  end
  
  function script.Method.BlockRemoved(mtlRoot, pworld, blockpos, blockid, blockdata)
    blockInstance:onBlockRemoved(pworld, blockpos, blockid, blockdata)
  end
  
  function script.Method.OnTrigger(mtlRoot, pworld, blockpos, face, player, colpoint)
    return blockInstance:onTrigger(pworld, blockpos, face, player, colpoint)
  end
  
  function script.Method.IsSolid(mtlRoot)
    return blockInstance:onIsSolid()
  end
  
  function script.Method.CanBlocksMovement(mtlRoot, pworld, blockpos)
    local ret = blockInstance:onCanBlocksMovement(pworld, blockpos)
    return ret
  end
  
  function script.Method.GetBlockGeomID(mtlRoot, ctx, psection, blockpos)
    local ngeom, idbuf, dirbuf = blockInstance:onGetBlockGeomID(psection, blockpos)
    if ctx then
      for i = 0, 31 do
        ctx:SetData_Number("idbuf_" .. i, idbuf[i + 1] or 0)
        ctx:SetData_Number("dirbuf_" .. i, dirbuf[i + 1] or 0)
      end
    end
    return ngeom
  end
  
  function script.Method.GetProtoBlockGeomID(mtlRoot, ctx)
    local ngeom, idbuf, dirbuf = blockInstance:onGetProtoBlockGeomID()
    if ctx then
      for i = 0, 31 do
        ctx:SetData_Number("idbuf_" .. i, idbuf[i + 1] or 0)
        ctx:SetData_Number("dirbuf_" .. i, dirbuf[i + 1] or 0)
      end
    end
    return ngeom
  end
  
  function script.Method.CanAttachedToMecha(mtlRoot, curblockdata, dir, neighbor_id, neighbor_data)
    return blockInstance:onCanAttachedToMecha(curblockdata, dir, neighbor_id, neighbor_data)
  end
  
  function script.Method.ChangeGeom(mtlRoot)
    return blockInstance:onChangeGeom()
  end
  
  function script.Method.IsLiquid(mtlRoot)
    return blockInstance:onIsLiquid()
  end
  
  function script.Method.IsAir(mtlRoot)
    return blockInstance:onIsAir()
  end
  
  function script.Method.IsReplaceable(mtlRoot)
    return blockInstance:onIsReplaceable()
  end
  
  function script.Method.CanProvidePower(mtlRoot)
    return blockInstance:onCanProvidePower()
  end
  
  function script.Method.IsBuddyBlockID(mtlRoot, blockid)
    return blockInstance:onIsBuddyBlockID(blockid)
  end
  
  function script.Method.GetTickInterval(mtlRoot)
    return blockInstance:onGetTickInterval()
  end
  
  function script.Method.CanTickImmediate(mtlRoot)
    return blockInstance:onCanTickImmediate()
  end
  
  function script.Method.GetPlaceBlockDataByPlayer(mtlRoot, pworld, player)
    return blockInstance:onGetPlaceBlockDataByPlayer(pworld, player)
  end
  
  function script.Method.BlockDestroyedBy(mtlRoot, pworld, blockpos, blockdata, destroytype, bywho)
    return blockInstance:onBlockDestroyedBy(pworld, blockpos, blockdata, destroytype, bywho)
  end
  
  function script.Method.OnEvent(mtlRoot, pworld, blockpos, eventid, eventparam)
    return blockInstance:onEvent(pworld, blockpos, eventid, eventparam)
  end
  
  function script.Method.HasActorCollidedWithBlockLogic(mtlRoot)
    return blockInstance:onHasActorCollidedWithBlockLogic()
  end
  
  function script.Method.OnActorCollidedWithBlock(mtlRoot, pworld, blockpos, actor)
    return blockInstance:onActorCollidedWithBlock(pworld, blockpos, actor)
  end
  
  function script.Method.OnFertilized(mtlRoot, pworld, blockpos, fertiliser)
    return blockInstance:onFertilized(pworld, blockpos, fertiliser)
  end
  
  function script.Method.CanPutOntoPos(mtlRoot, pworld, blockpos)
    return blockInstance:onCanPutOntoPos(pworld, blockpos)
  end
  
  function script.Method.CanPutOntoFace(mtlRoot, pworld, blockpos, face)
    return blockInstance:onCanPutOntoFace(pworld, blockpos, face)
  end
  
  function script.Method.CanStayOnPos(mtlRoot, pworld, blockpos)
    return blockInstance:onCanStayOnPos(pworld, blockpos)
  end
  
  function script.Method.OutputStrongEnergy1(mtlRoot, pworld, blockpos, dir)
    return blockInstance:onOutputStrongEnergy(pworld, blockpos, dir, blockrelativepos)
  end
  
  function script.Method.OutputStrongEnergy2(mtlRoot, pworld, blockpos, blockrelativepos)
    return blockInstance:onOutputStrongEnergy(pworld, blockpos, dir, blockrelativepos)
  end
  
  function script.Method.OutputWeakEnergy(mtlRoot, pworld, blockpos, dir)
    return blockInstance:onOutputWeakEnergy(pworld, blockpos, dir)
  end
  
  function script.Method.CanOutputQuantityEnergy(mtlRoot)
    return blockInstance:onCanOutputQuantityEnergy()
  end
  
  function script.Method.OutputQuantityEnergy(mtlRoot, pworld, blockpos, dir)
    return blockInstance:onOutputQuantityEnergy(pworld, blockpos, dir)
  end
  
  function script.Method.ConvertDirToData(mtlRoot, blockdata, dir)
    return blockInstance:onConvertDirToData(blockdata, dir)
  end
  
  function script.Method.CanPutOntoPlayer(mtlRoot, pworld, blockpos, player)
    return blockInstance:onCanPutOntoPlayer(pworld, blockpos, player)
  end
  
  function script.Method.HasDestroyScore(mtlRoot, blockdata)
    return blockInstance:onHasDestroyScore(blockdata)
  end
  
  function script.Method.GetDestroyHardness(mtlRoot, blockdata)
    return blockInstance:onGetDestroyHardness(blockdata)
  end
  
  function script.Method.CanDestroy(mtlRoot, pworld, blockpos)
    return blockInstance:onCanDestroy(pworld, blockpos)
  end
  
  function script.Method.IsUseCustomModel(mtlRoot, pworld, blockpos)
    return blockInstance:onIsUseCustomModel()
  end
  
  function script.Method.HasActorCollided(mtlRoot, pworld, blockpos, includeVehicle)
    return blockInstance:onHasActorCollided(pworld, blockpos, includeVehicle)
  end
  
  function script.Method.GetDrawType(mtlRoot)
    return blockInstance:getDrawType()
  end
  
  function script.Method.SetSpecialBlockActive(mtlRoot, pworld, blockpos, bActive)
    return blockInstance:onSetSpecialBlockActive(pworld, blockpos, bActive)
  end
  
  function script.Method.SetFuncBlockTrigger(mtlRoot, pworld, blockpos, bActive)
    return blockInstance:onSetFuncBlockTrigger(pworld, blockpos, bActive)
  end
  
  function script.Method.GetFuncBlockTrigger(mtlRoot, pworld, blockpos, bActive)
    return blockInstance:onGetFuncBlockTrigger(pworld, blockpos)
  end
  
  function script.Method.RefreshCusotmBlock(mtlRoot)
    return blockInstance:onRefreshCusotmBlock()
  end
  
  function script.Method.GetPhisicMeshBit(mtlRoot, psection, blockpos)
    return blockInstance:onGetPhisicMeshBit(psection, blockpos)
  end
  
  function script.Method.IgnoreCheckUpBlockWhenNotify(mtlRoot, ignore)
    return blockInstance:onIgnoreCheckUpBlockWhenNotify(ignore)
  end
  
  function script.Method.TickCS(mtlRoot)
    return blockInstance:onTickCS()
  end
  
  function script.Method.IsDropItemImmuneFire(mtlRoot)
    return blockInstance:onDropItemImmuneFire()
  end
  
  function script.Method.OnBlockPlacedBy(mtlRoot, pworld, blockpos, player)
    return blockInstance:onBlockPlacedBy(pworld, blockpos, player)
  end
  
  function script.Method.OnBlockPlacedBy2(mtlRoot, ctx)
    local contextData = ctx:GetParamData()
    local pworld = contextData.world
    local blockpos = contextData.pos
    local player = contextData.player
    local colpoint = contextData.colpoint
    local placeinto = contextData.placeinto
    local face = contextData.face
    return blockInstance:onBlockPlacedBy2(pworld, blockpos, player, colpoint, placeinto, face)
  end
  
  function script.Method.CanPlacedAgain(mtlRoot, ctx)
    local contextData = ctx:GetParamData()
    local pworld = contextData.world
    local placeblockid = contextData.placeblockid
    local colpoint = contextData.colpoint
    local blockpos = contextData.pos
    local placeinto = contextData.placeinto
    local face = contextData.face
    return blockInstance:onCanPlacedAgain(pworld, placeblockid, colpoint, blockpos, placeinto, face)
  end
  
  function script.Method.GetPlaceBlockData(mtlRoot, ctx)
    local contextData = ctx:GetParamData()
    local pworld = contextData.world
    local blockpos = contextData.pos
    local face = contextData.face
    local hitptx = contextData.hitptx
    local hitpty = contextData.hitpty
    local hitptz = contextData.hitptz
    local def_blockdata = contextData.def_blockdata
    return blockInstance:onGetPlaceBlockData(pworld, blockpos, face, hitptx, hitpty, hitptz, def_blockdata)
  end
  
  function script.Method.DropBlockAsItemWithToolId(mtlRoot, ctx)
    local contextData = ctx:GetParamData()
    local pworld = contextData.world
    local blockpos = contextData.pos
    local blockdata = contextData.blockdata
    local droptype = contextData.droptype
    local chance = contextData.chance
    local useToolId = contextData.useToolId
    return blockInstance:onDropBlockAsItemWithToolId(pworld, blockpos, blockdata, droptype, chance, useToolId)
  end
  
  function script.Method.GetPhisicMeshBitWithWorld(mtlRoot, ctx)
    local contextData = ctx:GetParamData()
    local pworld = contextData.pworld
    local blockpos = contextData.pos
    local precision = contextData.precision
    local size = contextData.size
    local str, retPrecision, retSize = self:onGetPhisicMeshBitWithWorld(pworld, blockpos, precision, size)
    ctx:SetData_Number("precision", retPrecision or 0)
    ctx:SetData_Number("size", retSize or 0)
    return str
  end
  
  return blockInstance
end
