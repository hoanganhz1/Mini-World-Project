if not loadwwwcache then
  return
end
local class = loadwwwcache("class")
loadwwwcache("ui.base")
class.define("GameTipsFrame", {
  OnInit = function(self)
    self:hook("GameTipsFrame_OnLoad();", "OnLoad")
  end,
  OnLoad = function(self)
    print("GameTipsFrame OnLoad")
  end
}, class.BaseUI)
