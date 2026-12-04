function script.Event.OnInit(context)
  Log("[zain]: SpiderMob script.Event.OnInit")
  
  local this = tolua.cast(script.this, "ClientMob")
  this:CreateComponentByFactory("SunHurtComponentEffect", "SunHurtComponentEffect")
  this:setSunHurt(true)
end
