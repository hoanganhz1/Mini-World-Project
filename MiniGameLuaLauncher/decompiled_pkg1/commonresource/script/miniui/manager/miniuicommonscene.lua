local MiniUICommonScene = Class("MiniUICommonScene")

function MiniUICommonScene:init()
  self.scene = nil
end

function MiniUICommonScene:reset()
  self.scene = nil
end

function MiniUICommonScene:load(param)
  self.scene = UIScene:create()
  Director:getInstance():replaceScene(self.scene)
end

function MiniUICommonScene:continueInit(param)
  local _groot = self.scene:getRoot()
  _groot:SetFrameStrata(FS_MEDIUM)
  _groot:SetFrameLevel(1000)
end
