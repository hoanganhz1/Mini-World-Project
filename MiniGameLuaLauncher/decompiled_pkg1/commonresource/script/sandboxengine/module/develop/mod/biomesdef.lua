local biomesdef = Class("biomesdef")

function biomesdef:Init(param)
  self._cptr = param
end

function biomesdef:parseObj(modpkg, jstab, filename, type)
  local mod = modpkg._cptr
  local biomeId, copyid, id = -1, -1, -1
  local isIdNeedPersistent = false
  self._cptr = nil
  if jstab.property then
    local data = jstab.property
    if data.id then
      id = data.id
      biomeId = id
    end
    if data.copyid then
      copyid = data.copyid
      biomeId = copyid
    end
    self._cptr = GameMod:createBiomeDef(biomeId)
    if not self._cptr then
      return false
    end
    if jstab.mod_desc then
      self._cptr.ModDescInfo.version = jstab.mod_desc.version
      self._cptr.ModDescInfo.author = jstab.mod_desc.author
      self._cptr.ModDescInfo.uuid = jstab.mod_desc.uuid
      self._cptr.ModDescInfo.filename = jstab.mod_desc.filename
    else
      self._cptr.ModDescInfo.version = "1"
      self._cptr.ModDescInfo.filename = filename
      self._cptr.ModDescInfo.uuid = mod:getUUID()
      self._cptr.ModDescInfo.author = tostring(mod:GetAuthorUin())
    end
    if copyid ~= -1 then
      self._cptr.copyId = copyid
      self._cptr.ID = ModMgr:getIdBase(CustomBiome) + copyid
      if id ~= -1 and mod:getUUID() == ModMgr:getUserDefaultModUUID() then
        ModMgr:setUserModAllocatedId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, id)
      elseif mod:getUUID() == ModMgr:getUserDefaultModUUID() then
        isIdNeedPersistent = true
      end
    end
    if data.parentId then
      self._cptr.parentId = data.parentId
    end
    if data.minHeight then
      self._cptr.MinHeight = data.minHeight
    end
    if data.maxHeight then
      self._cptr.MaxHeight = data.maxHeight
    end
    if data.topBlockId then
      self._cptr.TopBlock = data.topBlockId
    end
    if data.fillBlockId then
      self._cptr.FillBlock = data.fillBlockId
    end
    if data.fillDepth then
      self._cptr.FillDepth = data.fillDepth
    end
    if data.geneRate then
      self._cptr.geneRate = data.geneRate
    end
    if data.ChunkPumpkin then
      self._cptr.ChunkPumpkin = data.ChunkPumpkin
    end
    if data.ChunkWatermelon then
      self._cptr.ChunkWatermelon = data.ChunkWatermelon
    end
    if data.ChunkDeadBush then
      self._cptr.ChunkDeadBush = data.ChunkDeadBush
    end
    if data.ChunkReeds then
      self._cptr.ChunkReeds = data.ChunkReeds
    end
    if data.ChunkCactus then
      self._cptr.ChunkCactus = data.ChunkCactus
    end
    if data.ChunkMushroom then
      self._cptr.ChunkMushroom = data.ChunkMushroom
    end
    if data.ChunkWaterlily then
      self._cptr.ChunkWaterlily = data.ChunkWaterlily
    end
    if data.ChunkDuckweed then
      self._cptr.ChunkDuckweed = data.ChunkDuckweed
    end
    if data.ChunkCotton then
      self._cptr.ChunkCotton = data.ChunkCotton
    end
    if data.biomeMonster or data.biomeMonsterNum then
      for i = 1, 80 do
        self._cptr.biomeMonster[i - 1] = data.biomeMonster[i] or 0
        self._cptr.biomeMonsterNum[i - 1] = data.biomeMonsterNum[i] or 0
      end
    end
    
    local function parseitem(def, tab, attr, icount)
      if tab[attr] then
        icount = icount < #tab[attr] and icount or #tab[attr]
        for i = 1, icount do
          def[attr][i - 1] = tab[attr][i] or 0
        end
      end
    end
    
    if data.ChunkTreex then
      parseitem(self._cptr, data, "ChunkTreex", 10)
    end
    if data.ChunkTreex then
      parseitem(self._cptr, data, "ChunkTreeNum", 10)
    end
    if data.ChunkTreex then
      parseitem(self._cptr, data, "ChunkGrass", 5)
    end
    if data.ChunkTreex then
      parseitem(self._cptr, data, "ChunkGrassNum", 5)
    end
    if data.ChunkTreex then
      parseitem(self._cptr, data, "ChunkFlowers", 14)
    end
    if data.ChunkTreex then
      parseitem(self._cptr, data, "ChunkCorals", 8)
    end
    if data.ChunkTreex then
      parseitem(self._cptr, data, "ChunkCoralNum", 8)
    end
    if data.ChunkTreex then
      parseitem(self._cptr, data, "ChunkSeaPlants", 4)
    end
    if data.ChunkTreex then
      parseitem(self._cptr, data, "ChunkSeaPlantNum", 4)
    end
  end
  if jstab.property then
    jstab.property.id = self._cptr.ID
    local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/biome/" .. filename .. ".json"
    local file = io.open(path, "w+")
    if file then
      local content = table2json(jstab)
      if content and content ~= "" then
        file:write(content)
      end
      file:close()
    end
  end
  return true
end

function biomesdef:SetBiomeChunkArrayValByIndex(blockid, nval, strtype)
  local nMaxNum = 0
  local attr1 = ""
  local attr2 = ""
  if strtype == "ChunkGrass" then
    nMaxNum = MAX_BIOME_GRASS
    attr1 = "ChunkGrass"
    attr2 = "ChunkGrassNum"
  elseif strtype == "ChunkFlowers" then
    nMaxNum = MAX_BIOME_FLOWER
    attr1 = "ChunkFlowers"
    attr2 = "ChunkFlowerNum"
  elseif strtype == "ChunkCorals" then
    nMaxNum = MAX_BIOME_CORAL
    attr1 = "ChunkCorals"
    attr2 = "ChunkCoralNum"
  elseif strtype == "ChunkSeaPlants" then
    nMaxNum = MAX_BIOME_SEAPLANT
    attr1 = "ChunkSeaPlants"
    attr2 = "ChunkSeaPlantNum"
  elseif strtype == "ChunkTreex" then
    nMaxNum = MAX_BIOME_TREE_GEN
    attr1 = "ChunkTreex"
    attr2 = "ChunkTreeNum"
  else
    if strtype == "ChunkPumpkin" then
      self._cptr.ChunkPumpkin = nval
    elseif strtype == "ChunkWatermelon" then
      self._cptr.ChunkWatermelon = nval
    elseif strtype == "ChunkDeadBush" then
      self._cptr.ChunkDeadBush = nval
    elseif strtype == "ChunkReeds" then
      self._cptr.ChunkReeds = nval
    elseif strtype == "ChunkCactus" then
      self._cptr.ChunkCactus = nval
    elseif strtype == "ChunkMushroom" then
      self._cptr.ChunkMushroom = nval
    elseif strtype == "ChunkWaterlily" then
      self._cptr.ChunkWaterlily = nval
    elseif strtype == "ChunkDuckweed" then
      self._cptr.ChunkDuckweed = nval
    elseif strtype == "ChunkCotton" then
      self._cptr.ChunkCotton = nval
    end
    return
  end
  if attr1 ~= "" and attr2 ~= "" then
    local bFind = false
    for i = 1, nMaxNum do
      if self._cptr[attr1][i - 1] == blockid then
        self._cptr[attr2][i - 1] = nval
        bFind = true
        break
      end
    end
    if strtype == "ChunkTreex" then
      local ix = 0
      for i = 1, nMaxNum do
        if self._cptr[attr1][i - 1] == 0 then
          ix = i - 1
          break
        end
      end
      if bFind == false then
        self._cptr[attr1][ix] = blockid
        self._cptr[attr2][ix] = nval
      end
    end
  end
end

function biomesdef:SetBiomeMonsterValByID(monsterid, nval)
  local bfind = false
  for i = 1, MAX_BIOME_MONSTERS do
    if self._cptr.biomeMonster[i - 1] == monsterid then
      bfind = true
      self._cptr.biomeMonsterNum[i - 1] = nval
      return
    end
  end
  local ix = 0
  for i = 1, MAX_BIOME_MONSTERS do
    if self._cptr.biomeMonster[i - 1] ~= 0 then
      ix = i - 1
    else
      ix = ix + 1
      break
    end
  end
  if ix >= MAX_BIOME_MONSTERS then
    return
  end
  if not bfind then
    self._cptr.biomeMonster[ix] = monsterid
    self._cptr.biomeMonsterNum[ix] = nval
    local vecids = DefMgr:getMonsterBiomesIDs()
    if vecids then
      vecids:push_back(monsterid)
    end
  end
end
