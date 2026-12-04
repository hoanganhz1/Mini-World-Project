local craftdef = Class("craftdef")

function craftdef:Init()
end

function craftdef:cleargroup(attname, count, value)
  if self._cptr and self._cptr[attname] then
    for i = 1, count do
      self._cptr[attname][i - 1] = value
    end
  end
end

function craftdef:parseObj(modpkg, jstab, filename, type)
  local mod = modpkg._cptr
  local craftingid, copyid, id = -1, -1, -1
  local isIdNeedPersistent = false
  self._cptr = nil
  if jstab.property then
    local data = jstab.property
    if data.id then
      id = data.id
      craftingid = id
    end
    if data.copyid then
      copyid = data.copyid
      craftingid = copyid
    end
    if craftingid ~= -1 then
      local _cptr = GameMod:createCraftingDef(craftingid)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
      self:cleargroup("ContainerID", 9, 0)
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
          self._cptr.ID = mod:getLibModIdByKey(8, self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename)
        else
          self._cptr.ID = ModMgr:getAllocateId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, 8, mod)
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
    self:parseCraftAttr(data)
  end
  if jstab.foreign_ids then
    for k, v in pairs(jstab.foreign_ids) do
      self._cptr:setForeignId2Key(v.id, v.key)
    end
  end
  if isIdNeedPersistent and isIdNeedPersistent and jstab.property then
    jstab.property.id = self._cptr.ID
    local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/crafting/" .. filename .. ".json"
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

function craftdef:parseCraftAttr(data)
  if data.result_id then
    self._cptr.ResultID = data.result_id
  end
  if data.result_count then
    self._cptr.ResultCount = data.result_count
  end
  if data.type then
    local itype = data.type
    if itype == 5 then
      itype = 4
    end
    if self._cptr.setTypeValue then
      self._cptr:setTypeValue(itype)
    elseif "number" == type(self._cptr.Type) then
      self._cptr.Type = itype
    end
  end
  if data.CraftingItemID then
    if data.CraftingItemID == 0 then
      self._cptr.CraftingItemID = DefMgr:getCraftEmptyHandID()
    else
      self._cptr.CraftingItemID = data.CraftingItemID
    end
  elseif data.is_followme == true then
    self._cptr.CraftingItemID = DefMgr:getCraftEmptyHandID()
  else
    self._cptr.CraftingItemID = DefMgr:getCraftDefaultToolID()
  end
  if data.material_id1 then
    self._cptr.MaterialID[0] = data.material_id1
  end
  if data.material_count1 then
    self._cptr.MaterialCount[0] = data.material_count1
  end
  if data.material_id2 then
    self._cptr.MaterialID[1] = data.material_id2
  end
  if data.material_count2 then
    self._cptr.MaterialCount[1] = data.material_count2
  end
  if data.material_id3 then
    self._cptr.MaterialID[2] = data.material_id3
  end
  if data.material_count3 then
    self._cptr.MaterialCount[2] = data.material_count3
  end
  if data.material_id4 then
    self._cptr.MaterialID[3] = data.material_id4
  end
  if data.material_count4 then
    self._cptr.MaterialCount[3] = data.material_count4
  end
  if data.material_id5 then
    self._cptr.MaterialID[4] = data.material_id5
  end
  if data.material_count5 then
    self._cptr.MaterialCount[4] = data.material_count5
  end
  if data.material_id6 then
    self._cptr.MaterialID[5] = data.material_id6
  end
  if data.material_count6 then
    self._cptr.MaterialCount[5] = data.material_count6
  end
  if data.material_id7 then
    self._cptr.MaterialID[6] = data.material_id7
  end
  if data.material_count7 then
    self._cptr.MaterialCount[6] = data.material_count7
  end
  if data.material_id8 then
    self._cptr.MaterialID[7] = data.material_id8
  end
  if data.material_count8 then
    self._cptr.MaterialCount[7] = data.material_count8
  end
  if data.material_id9 then
    self._cptr.MaterialID[8] = data.material_id9
  end
  if data.material_count9 then
    self._cptr.MaterialCount[8] = data.material_count9
  end
end

function craftdef:UpdateEditAttr(cptr, mod, jstab, isnewplugin)
  if not cptr or not mod then
    return
  end
  if jstab.property then
    local data = jstab.property
    self._cptr = cptr
    self:cleargroup("ContainerID", 9, 0)
    self:parseCraftAttr(data)
  end
end
