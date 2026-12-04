local m_player

function script.Event.OnInitItems(context)
  local ITEM_BLUEPRINT = 1064
  local ITEM_OXYGEN_PACK = 12275
  local ITEM_OXYGEN_MASK = 12276
  local data = context:GetParamData()
  local m_player = tolua.cast(data.player, "ClientPlayer")
  if not m_player then
    return false
  end
  local this = tolua.cast(script.this, "CosumeAccumComponent")
  this:addLuaItem("sandboxengine/sandboxengine/sandboxcore/components/BluePrintAccumItem.lua", ITEM_BLUEPRINT)
  this:addItem("Jetpack")
  this:addItem("FireRocket")
  this:addItem("SnakeGodWing")
  this:addItem("OxyGenPack")
  this:addItem("CommonBack", ITEM_OXYGEN_MASK)
  this:addItem("FireSafetyPack")
  this:addItem("BuffCheck")
  return true
end
