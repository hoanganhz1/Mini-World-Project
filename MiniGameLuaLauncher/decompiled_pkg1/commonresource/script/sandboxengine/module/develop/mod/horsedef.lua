local function checkHorseCopyID(horseid)
  local num = DefMgr:getAntiCrackToLoadNum()
  
  for i = 1, num do
    local anticrack = DefMgr.getAntiCrackToLoadDef(i - 1)
    if anticrack.Type == 4 and anticrack.ID == horseid then
      return 3405
    end
  end
  return horseid
end

local horsedef = Class("horsedef")

function horsedef:Init()
end

function horsedef:parseObj(modpkg, jstab, filename, type)
  local mod = modpkg._cptr
  local actorId = -1
  self._cptr = nil
  if jstab.property then
    local data = jstab.property
    if data.id then
      actorId = data.id
    end
    if actorId ~= -1 then
      self._cptr = GameMod:createHorseDef(actorId)
      if self._cptr == nil and data.copyid then
        local copyid = checkHorseCopyID(data.copyid)
        self._cptr = GameMod:createHorseDef(copyid)
      end
      if not self._cptr then
        return false
      end
      self._cptr.ID = actorId
    end
    if data.ride_height then
      self._cptr.RideHeight = data.ride_height
    end
    if data.ui_scale then
      self._cptr.UIScale = data.ui_scale
    end
    if data.min_hp then
      self._cptr.MinHP = data.min_hp
    end
    if data.max_hp then
      self._cptr.MaxHP = data.max_hp
    end
    if data.min_landspeed then
      self._cptr.MinLandSpeed = data.min_landspeed
    end
    if data.max_landspeed then
      self._cptr.MaxLandSpeed = data.max_landspeed
    end
    if data.min_jumpheight then
      self._cptr.MinJumpHeight = data.min_jumpheight
    end
    if data.max_jumpheight then
      self._cptr.MaxJumpHeight = data.max_jumpheight
    end
    if data.born_skill1 then
      self._cptr.BornSkills[0] = data.born_skill1
    end
    if data.born_saddle then
      self._cptr.BornSaddle = data.born_saddle
    end
    if data.saddle_model then
      self._cptr.SaddleModel = data.saddle_model
    end
    if data.born_skill2 then
      self._cptr.BornSkills[1] = data.born_skill2
    end
    if data.born_skill3 then
      self._cptr.BornSkills[2] = data.born_skill3
    end
  end
  return true
end
