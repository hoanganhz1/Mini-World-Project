local oredef = Class("oredef")

function oredef:Init(ptr)
  self._cptr = ptr
end

function oredef:parseObj(modpkg, jstab, filename, type)
  local mod = modpkg._cptr
  local oreId, copyid = -1, -1
  local isIdNeedPersistent = false
  if jstab.property then
    local data = jstab.property
    if data.id then
      oreId = data.id
    end
    if data.copyid then
      copyid = data.copyid
    end
    if copyid ~= -1 then
      local _cptr = GameMod:createOreDef(copyid)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
      self._cptr.copyId = copyid
      self._cptr.ID = copyid + ModMgr:getIdBase(CustomOre)
    else
      return false
    end
    if data.MinHeight then
      self._cptr.MinHeight = data.MinHeight
    end
    if data.MaxHeight then
      self._cptr.MaxHeight = data.MaxHeight
    end
    if data.MinFalloff then
      self._cptr.MinFalloff = data.MinFalloff
    end
    if data.MaxFalloff then
      self._cptr.MaxFalloff = data.MaxFalloff
    end
    if data.GenMethod then
      self._cptr.GenMethod = data.GenMethod
    end
    if data.TryGenCount then
      self._cptr.TryGenCount = data.TryGenCount
    end
    if data.MaxVeinBlocks then
      self._cptr.MaxVeinBlocks = data.MaxVeinBlocks
    end
    if data.ReplaceBlock then
      self._cptr.ReplaceBlock = data.ReplaceBlock
    end
    if jstab.property then
      jstab.property.id = self._cptr.ID
      local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/ore/" .. filename .. ".json"
      local file = io.open(path, "w+")
      if file then
        local content = table2json(jstab)
        if content and content ~= "" then
          file:write(content)
        end
        file:close()
      end
    end
    self._cptr.gamemod = mod
    return true
  end
  return false
end
