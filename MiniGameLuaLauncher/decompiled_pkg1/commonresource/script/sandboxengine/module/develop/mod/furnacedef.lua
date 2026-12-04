local furnacedef = Class("furnacedef")

function furnacedef:Init()
end

function furnacedef:parseObj(modpkg, jstab, filename, type)
  local mod = modpkg._cptr
  local furnaceId, copyid, id = -1, -1, -1
  local isIdNeedPersistent = false
  self._cptr = nil
  if jstab.property then
    local data = jstab.property
    if data.id then
      id = data.id
      furnaceId = id
    end
    if data.copyid then
      copyid = data.copyid
      furnaceId = copyid
    end
    if furnaceId ~= -1 then
      local _cptr = GameMod:createFurnaceDef(furnaceId)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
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
        if id ~= -1 and mod:getUUID() == ModMgr:getUserDefaultModUUID() then
          self._cptr.ID = id
          ModMgr:setUserModAllocatedId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, id)
        elseif mod:isExportMod() and mod:getIsCCModType(4) then
          self._cptr.ID = mod:getLibModIdByKey(9, self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename)
        else
          self._cptr.ID = ModMgr:getAllocateId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, 9, mod)
          if mod:getUUID() == ModMgr:getUserDefaultModUUID() then
            isIdNeedPersistent = true
          end
        end
      end
    else
      return false
    end
    if data.copyid then
      self._cptr.CopyID = data.copyid
    end
    self._cptr.EnglishName = data.english_name or filename
    self:parseFurnaceAttr(data)
  end
  if jstab.foreign_ids then
    for k, v in pairs(jstab.foreign_ids) do
      print(k, v)
      self._cptr:setForeignId2Key(v.id, v.key)
    end
  end
  if isIdNeedPersistent and isIdNeedPersistent and jstab.property then
    jstab.property.id = self._cptr.ID
    local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/furnace/" .. filename .. ".json"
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

function furnacedef:parseFurnaceAttr(data)
  if data.materialid then
    self._cptr.MaterialID = data.materialid
  end
  if data.heat then
    self._cptr.Heat = data.heat
  end
  if data.result then
    self._cptr.Result = data.result
  end
  if data.result2 then
    self._cptr.Result2 = data.result2
  end
  if data.result3 then
    self._cptr.Result3 = data.result3
  end
  if data.resultNum then
    self._cptr.ResultNum = data.resultNum
  end
  if data.resultNum2 then
    self._cptr.ResultNum2 = data.resultNum2
  end
  if data.resultNum3 then
    self._cptr.ResultNum3 = data.resultNum3
  end
  if data.burnTime then
    self._cptr.BurnTime = data.burnTime
  end
  if data.provideHeat then
    self._cptr.ProvideHeat = data.provideHeat
  end
end

function furnacedef:UpdateEditAttr(cptr, mod, jstab)
  if not cptr or not mod then
    return
  end
  if jstab.property then
    local data = jstab.property
    self._cptr = cptr
    self:parseFurnaceAttr(data)
  end
end
