local statusdef = Class("statusdef")

function statusdef:Init(ptr)
  self._cptr = ptr
end

function statusdef:parseModDesc(mod, jstab, filename)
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
end

function statusdef:parseObj(modpkg, jstab, filename, type, statusname)
  local mod = modpkg._cptr
  local buffId, copyid = -1, -1
  local isIdNeedPersistent = false
  if jstab.property then
    local data = jstab.property
    if data.id then
      buffId = data.id
    end
    if data.copyid then
      copyid = data.copyid
    end
    if copyid ~= -1 then
      local _cptr = GameMod:createStatusDef(copyid)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
      self._cptr.IsTemplate = false
      self:parseModDesc(mod, jstab, filename)
      if 0 < buffId and mod:getUUID() == ModMgr:getUserDefaultModUUID() then
        self._cptr.ID = buffId
        ModMgr:setUserModAllocatedId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, buffId)
      elseif mod:isExportMod() and mod:getIsCCModType(4) then
        self._cptr.ID = mod:getLibModIdByKey(CustomStatus, self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename)
      else
        self._cptr.ForeignId = buffId
        self._cptr.ID = ModMgr:getAllocateId(self._cptr.ModDescInfo.author, self._cptr.ModDescInfo.uuid, self._cptr.ModDescInfo.filename, CustomStatus, mod, type)
        if mod:getUUID() == ModMgr:getUserDefaultModUUID() then
          isIdNeedPersistent = true
        end
      end
      self._cptr.CopyID = copyid
    else
      local _cptr = GameMod:createStatusDef(buffId)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
      self:parseModDesc(mod, jstab, filename)
    end
    if data.english_name then
      self._cptr.EnglishName = data.english_name
    end
    self:parseStatusAttr(data, jstab, statusname)
  end
  if jstab.foreign_ids then
    for k, v in pairs(jstab.foreign_ids) do
      print(k, v)
      self._cptr:setForeignId2Key(v.id, v.key)
    end
  end
  if isIdNeedPersistent and jstab.property then
    jstab.property.id = self._cptr.ID
    local path = LuaInterface:getStdioRoot() .. mod:getModDir() .. "/behavior/status/" .. filename .. ".json"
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

function statusdef:setStatusInfo(jsonstr)
  if self._cptr == nil then
    return
  end
  local jstab = json2table(jsonstr)
  if jstab.property then
    local data = jstab.property
    if data.name then
      self._cptr.Name = data.name
    end
    if data.describe then
      self._cptr.Desc = data.describe
    end
    if data.type then
      self._cptr.Type = data.type
    end
    if data.sound_type then
      self._cptr.SoundType = data.sound_type
    end
    if data.status_info then
      local status = json2table(data.status_info)
      if status.priority then
        self._cptr.Status.Priority = status.priority
      end
      if status.death_clear then
        self._cptr.Status.DeathClear = status.death_clear
      end
      if status.attack_clear then
        self._cptr.Status.AttackClear = status.attack_clear
      end
      if status.damage_clear then
        self._cptr.Status.DamageClear = status.damage_clear
      end
      if status.icon_id then
        self._cptr.Status.IconID = status.icon_id
      end
      if status.particle_id then
        self._cptr.Status.ParticleID = status.particle_id
      end
      if status.sound_id then
        self._cptr.Status.SoundID = status.sound_id
      end
      if status.limit_time then
        self._cptr.Status.LimitTime = status.limit_time
      end
      for i = 1, MAX_BUFF_ATTRIBS do
        local key = "effect_info" .. i
        if status[key] then
          if status[key].copy_id == nil then
            break
          end
          local cid = status[key].copy_id
          if cid <= 0 then
            break
          end
          self._cptr.Status.EffInfo[i - 1].CopyID = cid
          for j = 1, MAX_BUFF_ATTRIBS do
            local key2 = "value" .. j
            if status[key][key2] then
              self._cptr.Status.EffInfo[i - 1].Value[j - 1] = status[key][key2]
            else
              self._cptr.Status.EffInfo[i - 1].Value[j - 1] = -1000000
            end
          end
        else
          self._cptr.Status.EffInfo[i - 1].CopyID = 0
        end
      end
    end
  end
end

function statusdef:parseStatusAttr(data, jstab, statusname)
  if data.name then
    self._cptr.Name = data.name
  end
  if data.describe then
    self._cptr.Desc = data.describe
  end
  if data.type then
    self._cptr.Type = data.type
  end
  if data.sound_type then
    self._cptr.SoundType = data.sound_type
  end
  local lang = get_game_lang()
  if data.multilangname then
    local jsonText = data.multilangname
    local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
    self._cptr.MultiLangName = jsonText
    self._cptr.Name = showtxt
  end
  if statusname then
    local statusmodName = statusname .. "property_name"
    self._cptr.Name = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, statusmodName, self._cptr.Name, data.multilangname or "")
  end
  if jstab.multilangdesc then
    local jsonText = data.multilangdesc
    local showtxt = GetClientInfo():parseTextFromLanguageJson(jsonText, lang) or ""
    self._cptr.MultiLangDesc = jsonText
    self._cptr.Desc = showtxt
  end
  if statusname then
    local statusmodDesc = statusname .. "property_describe"
    self._cptr.Desc = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, statusmodDesc, self._cptr.Desc, data.multilangdesc or "")
  end
  if data.status_info then
    local status = json2table(data.status_info)
    if status.priority then
      self._cptr.Status.Priority = status.priority
    end
    if status.death_clear then
      self._cptr.Status.DeathClear = status.death_clear
    end
    if status.attack_clear then
      self._cptr.Status.AttackClear = status.attack_clear
    end
    if status.damage_clear then
      self._cptr.Status.DamageClear = status.damage_clear
    end
    if status.icon_id then
      self._cptr.Status.IconID = status.icon_id
    end
    if status.particle_id then
      self._cptr.Status.ParticleID = status.particle_id
    end
    if status.sound_id then
      self._cptr.Status.SoundID = status.sound_id
    end
    if status.limit_time then
      self._cptr.Status.LimitTime = status.limit_time
    end
    for i = 1, MAX_BUFF_ATTRIBS do
      local key = "effect_info" .. i
      if status[key] then
        if status[key].copy_id == nil then
          break
        end
        local cid = status[key].copy_id
        if cid <= 0 then
          break
        end
        self._cptr.Status.EffInfo[i - 1].CopyID = cid
        for j = 1, MAX_BUFF_ATTRIBS do
          local key2 = "value" .. j
          if status[key][key2] then
            self._cptr.Status.EffInfo[i - 1].Value[j - 1] = status[key][key2]
          end
        end
      else
        self._cptr.Status.EffInfo[i - 1].CopyID = 0
      end
    end
  end
end

function statusdef:UpdateEditAttr(cptr, mod, jstab, itype, isnewplugin)
  if not cptr or not mod then
    return
  end
  if jstab.property then
    local data = jstab.property
    self._cptr = cptr
    self:parseStatusAttr(data, jstab)
  end
end
