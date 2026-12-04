local BaseClsName = "BlockModelBase"
local BlockAlienTotem = SandboxClass:Class("BlockAlienTotem", BaseClsName)

function BlockAlienTotem:destroy()
  self._superList[BaseClsName].destroy(self)
end

function BlockAlienTotem:constructor(root)
  self._superList[BaseClsName].constructor(self, root)
end

function BlockAlienTotem:onRootInit(resid)
  local tmp = tolua.cast(self.root, "NewBlockMaterial")
  local ctx = tolua.cast(self.root, "MNSandbox.Object")
  ctx:Event().CreateEventDispatcher("OnDestroySafeArea")
  ctx:Event().CreateEventDispatcher("OnStepUpdateSafeArea")
  ctx:Event().CreateEventDispatcher("OnEnableSafeArea")
end

function BlockAlienTotem:onInitMaterial(resid)
  self._superList[BaseClsName].onInitMaterial(self, resid)
end

function BlockAlienTotem:onHasContainer()
  return true
end

function BlockAlienTotem:createContainer(pworld, blockpos)
  local container = WorldAlienTotemContainerLua.new(0)
  container.m_BlockPos = blockpos
  return container
end

function BlockAlienTotem:onBlockAdded(pworld, blockpos)
  self._superList[BaseClsName].onBlockAdded(self, pworld, blockpos)
  if not pworld then
    return
  end
  local pchunk = pworld:getChunk(blockpos)
  if pchunk then
    local offset = blockpos - pchunk.m_Origin
    pchunk:addSearchBlock(offset.x, offset.y, offset.z, self.m_BlockResID)
  end
end

function BlockAlienTotem:onBlockRemoved(pworld, blockpos, blockid, blockdata)
  self._superList[BaseClsName].onBlockRemoved(self, pworld, blockpos, blockid, blockdata)
  if not pworld then
    return
  end
  local pchunk = pworld:getChunk(blockpos)
  if pchunk then
    local offset = blockpos - pchunk.m_Origin
    pchunk:removeSearchBlock(offset.x, offset.y, offset.z, self.m_BlockResID)
  end
  if LuaInterface:band(blockdata, 4) ~= 0 then
    self:destroySafeArea(self.m_BlockResID, pworld, blockpos, LuaInterface:get_lua_const().planet_safearea_radius)
  end
  if LuaInterface:band(blockdata, 8) ~= 0 then
    WorldMgr:getWorldInfoManager():removeTotemPoint(blockpos, pworld:getCurMapID())
  end
end

function BlockAlienTotem:ChangeBlocksInArea(pworld, center, radius, fromid, toid)
  if not pworld then
    return
  end
  for y = -radius, radius do
    for x = -radius, radius do
      for z = -radius, radius do
        if x * x + y * y + z * z <= radius * radius then
          local pos = center + BlockUtil:GenerateWCoord(x, y, z)
          if pworld:getBlockID(pos) == fromid then
            pworld:setBlockAll(pos, toid, 0, 2)
          end
        end
      end
    end
  end
end

function BlockAlienTotem:createSafeArea(pworld, center, radius)
  if not pworld then
    return
  end
  if pworld:getCurMapID() < BlockUtil.G.MAPID_MENGYANSTAR then
    return
  end
  self:ChangeBlocksInArea(pworld, center, radius, pworld._EmptyBlock:getResID(), BLOCK_PLANTSPACE_OXYGEN)
end

function BlockAlienTotem:destroySafeArea(totemid, pworld, center, radius)
  if not pworld then
    return
  end
  if pworld:getCurMapID() < BlockUtil.G.MAPID_MENGYANSTAR then
    return
  end
  self:ChangeBlocksInArea(pworld, center, radius, BLOCK_PLANTSPACE_OXYGEN, pworld._EmptyBlock:getResID())
end

function BlockAlienTotem:stepUpdateSafeArea(curtick, pworld, center, radius)
  if not pworld then
    return
  end
  if pworld:getCurMapID() < BlockUtil.G.MAPID_MENGYANSTAR then
    return
  end
  local r = radius
  local y = math.mod(curtick, 2 * r + 1) - r
  for z = -r, r do
    for x = -r, r do
      for z = -radius, radius do
        if not (x * x + y * y + z * z > r * r) then
          local pos = center + BlockUtil:GenerateWCoord(x, y, z)
          if pworld:getBlockID(pos) == 0 then
            pworld:setBlockAll(pos, BLOCK_PLANTSPACE_OXYGEN, 0, 2)
          end
        end
      end
    end
  end
end

function BlockAlienTotem:enableSafeArea(pworld, blockpos)
  if not pworld then
    return
  end
  if pworld:isRemoteMode() then
    return
  end
  local blockdata = pworld:getBlockData(blockpos)
  pworld:setBlockData(blockpos, LuaInterface:bor(blockdata, 4))
  self:createSafeArea(pworld, blockpos, LuaInterface:get_lua_const().planet_safearea_radius)
end

function BlockAlienTotem:onTrigger(pworld, blockpos, face, player, colpoint)
  if not pworld or not player then
    return true
  end
  if pworld:isRemoteMode() then
    return true
  end
  local blockdata = pworld:getBlockData(blockpos)
  if player:getCurToolID() == 11075 then
    if LuaInterface:band(blockdata, 4) == 0 then
      pworld:getEffectMgr():playParticleEffectAsync("particles/item_18_activate.ent", BlockUtil:BlockCenterCoord(blockpos), 40)
      self:enableSafeArea(pworld, blockpos)
    else
      local containerMgr = pworld:getContainerMgr()
      if not containerMgr then
        return true
      end
      local container = tolua.cast(containerMgr:getContainer(blockpos), "WorldAlienTotemContainer")
      if container then
        container:startActive(0)
      end
    end
    player:shortcutItemUsed()
    if CurMainPlayer then
      CurMainPlayer:statisticToWorld(player:getUin(), 30003, "activetotem", CurMainPlayer:getCurWorldType(), "11075")
      CurMainPlayer:statisticToWorld(player:getUin(), 30002, "", CurMainPlayer:getCurWorldType(), "11075")
    end
    return true
  elseif player:getCurToolID() == 11076 then
    local wordinfoMgr = WorldMgr:getWorldInfoManager()
    if LuaInterface:band(blockdata, 8) == 0 then
      pworld:setBlockData(blockpos, LuaInterface:bor(blockdata, 8))
      if not wordinfoMgr:checkIsTotemPoint(blockpos, pworld:getCurMapID()) then
        wordinfoMgr:addTotemPoint(blockpos, pworld:getCurMapID())
      end
    else
      pworld:setBlockData(blockpos, LuaInterface:band(blockdata, LuaInterface:bnot(8)))
      wordinfoMgr:removeTotemPoint(blockpos, pworld:getCurMapID())
    end
    player:shortcutItemUsed()
    if CurMainPlayer then
      CurMainPlayer:statisticToWorld(player:getUin(), 30003, "lightuptotem", CurMainPlayer:getCurWorldType(), "11076")
      CurMainPlayer:statisticToWorld(player:getUin(), 30002, "", CurMainPlayer:getCurWorldType(), "11076")
    end
    return true
  end
  return false
end

function BlockAlienTotem:convertDataByRotate(blockdata, rotatetype)
  blockdata = blockdata or 0
  local curDir = LuaInterface:band(blockdata, 3)
  if curDir > DIR_POS_Z then
    return blockdata
  end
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
  return LuaInterface:band(blockdata, 12) + curDir
end

local blockInstance = SandboxClass.BlockRegScriptTemplate:new(script, SandboxClass.BlockAlienTotem)

function script.Event.OnDestroySafeArea(ctx)
  local contextData = ctx:GetParamData()
  local totemid = contextData.totemid
  local pworld = contextData.world
  local center = contextData.center
  local radius = contextData.radius
  blockInstance:destroySafeArea(totemid, pworld, center, radius)
end

function script.Event.OnStepUpdateSafeArea(ctx)
  local contextData = ctx:GetParamData()
  local curtick = contextData.curtick
  local pworld = contextData.world
  local center = contextData.center
  local radius = contextData.radius
  blockInstance:stepUpdateSafeArea(curtick, pworld, center, radius)
end

function script.Event.OnEnableSafeArea(ctx)
  local contextData = ctx:GetParamData()
  local pworld = contextData.world
  local blockpos = contextData.pos
  blockInstance:enableSafeArea(pworld, blockpos)
end
