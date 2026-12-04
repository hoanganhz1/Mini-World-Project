local buffdef = Class("buffdef")

function buffdef:Init()
end

function buffdef:parseObj(modpkg, jstab, filename, type)
  local mod = modpkg._cptr
  local buffId, copyid = -1
  local isIdNeedPersistent = false
  self._cptr = nil
  if jstab.property then
    local data = jstab.property
    if data.id then
      buffId = data.id
    end
    if data.copyid then
      copyid = data.copyid
      buffId = copyid
    end
    if buffId ~= -1 then
      local _cptr = GameMod:createBuffDef(buffId)
      if not _cptr then
        return false
      end
      self._cptr = _cptr
    end
    if data.level then
      self._cptr.Level = data.level
    end
    if data.name then
      self._cptr.Name = data.name
    end
    if data.describe then
      self._cptr.Desc = data.describe
    end
    if data.nature_type then
      self._cptr.Nature = data.nature_type
    end
    if data.effective_time then
      self._cptr.EffectTicks = math.floor(data.effective_time / 0.05)
    end
    if data.attr_type1 then
      self._cptr.AttrTypes[0] = DefManager:Name2ModAttrib(data.attr_type1)
    end
    if data.attr_value1 then
      self._cptr.AttrValues[0] = data.attr_value1
    end
  end
  return true
end
