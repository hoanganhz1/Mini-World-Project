if not SandboxClass then
  assert(false)
  return
end

local function OnGetRiddenBindPos(context)
  local horse = context:GetParamData().horse
  if not horse then
    return {
      x = 0,
      y = 0,
      z = 0
    }
  end
  local body = horse:getBody()
  if not body then
    return {
      x = 0,
      y = 0,
      z = 0
    }
  end
  local index = 0
  local actor = context:GetParamData().actor
  if actor then
    index = horse:findRiddenIndex(actor)
    if index < 0 then
      index = 0
    end
  end
  local m_def = context:GetParamData().horse:getHorseDef()
  if not (m_def and m_def.RidingBindID) or 0 >= m_def.RidingBindID then
    return {
      x = 0,
      y = 0,
      z = 0
    }
  end
  local x1, y1, z1 = body:getBindPointPos(m_def.RidingBindID + index, 0, 0, 0)
  return {
    x = x1,
    y = y1,
    z = z1
  }
end

local ActorHorsCommon = SandboxClass:Class("ActorHorsCommon", "SandboxLuaObject")

function ActorHorsCommon:constructor()
  self._super.constructor(self)
  SandboxLua.eventDispatcher:CreateEvent(nil, "GetRiddenBindPos")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "GetRiddenBindPos", self._sandboxobj, OnGetRiddenBindPos)
end

function ActorHorsCommon:destructor()
end

_G.ActorHorsCommon = SandboxClass.ActorHorsCommon:new()
