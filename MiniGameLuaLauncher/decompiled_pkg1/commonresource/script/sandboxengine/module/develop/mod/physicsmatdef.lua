local physicsmatdef = Class("physicsmatdef")

function physicsmatdef:Init(ptr)
  self._cptr = ptr
end

function physicsmatdef:parseObj(modpkg, jstab, filename)
  local copyid = -1
  if jstab.property then
    local data = jstab.property
    if data.CopyID then
      copyid = data.CopyID
    end
    self._cptr = GameMod:createPhysicsMaterialDef(copyid)
    if not self._cptr then
      return
    end
    if copyid ~= -1 then
      self._cptr.CopyID = copyid
    end
    self:parsePhyicsAttr(data)
    return true
  end
  return false
end

function physicsmatdef:parsePhyicsAttr(data)
  if data.MaterialID then
    self._cptr.MaterialID = data.MaterialID
  end
  if data.DynamicFriction then
    self._cptr.DynamicFriction = data.DynamicFriction
  end
  if data.StaticFriction then
    self._cptr.StaticFriction = data.StaticFriction
  end
  if data.Bouncyness then
    self._cptr.Bouncyness = data.Bouncyness
  end
  if data.Hardness then
    self._cptr.Hardness = data.Hardness
  end
  if data.DragScale then
    self._cptr.DragScale = data.DragScale
  end
  if data.Sound then
    self._cptr.Sound = data.Sound
  end
  if data.IsTemplate then
    self._cptr.IsTemplate = data.IsTemplate
  end
  if data.Name then
    self._cptr.Name = data.Name
  end
  if data.Template then
    self._cptr.NameStringID = data.Template
  end
  if data.Selectable then
    self._cptr.Selectable = data.Selectable
  end
end

function physicsmatdef:UpdateEditAttr(cptr, mod, jstab, itype, isnewplugin)
  if not cptr or not mod then
    return
  end
  self._cptr = cptr
  if jstab.property then
    local data = jstab.property
    self._cptr:clear()
    self:parsePhyicsAttr(data)
  end
end
