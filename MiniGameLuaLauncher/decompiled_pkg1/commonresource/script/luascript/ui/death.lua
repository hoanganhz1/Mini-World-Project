if not loadwwwcache then
  return
end
local class = loadwwwcache("class")
loadwwwcache("ui.base")
local itween = loadwwwcache("itween")
class.define("DeathFrame", {
  OnInit = function(self)
    print(" ========= add DeathFrame ========= ")
    self:hook("DeathFrame_OnLoad();", "OnLoad")
    self:hook("DeathFrame_OnShow();", "OnShow")
    self:hook("DeathFrame_OnHide();", "OnHide")
    self:hook("DeathFrame_OnEvent();", "OnEvent")
    self:hook("DeathFrame_OnUpdate();", "OnUpdate")
  end,
  OnLoad = function(self)
    print("DeathFrame OnLoad")
  end,
  OnShow = function(self)
    print("DeathFrame OnShow")
  end,
  OnHide = function(self)
    print("DeathFrame OnHide")
  end,
  OnEvent = function(self)
    print("DeathFrame OnEvent")
  end,
  OnUpdate = function(self)
    print("DeathFrame OnUpdate")
  end,
  OnRefresh = function(self)
  end,
  OnLoop = function(self)
  end
}, class.BaseUI)
