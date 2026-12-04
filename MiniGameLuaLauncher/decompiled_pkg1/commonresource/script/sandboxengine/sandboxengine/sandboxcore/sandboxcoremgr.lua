local SandboxCoreMgr = SandboxClass:Class("SandboxCoreMgr", "SandboxLuaObject")

function SandboxCoreMgr:constructor()
  self._super.constructor(self)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "Init", self._sandboxobj, function()
    self:OnInit()
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "Uninit", self._sandboxobj, function()
    self:OnUninit()
  end)
  self.WorldSceneMgr = SandboxClass.SandboxWorldSceneMgr:new()
end

function SandboxCoreMgr:destructor()
  if self.WorldSceneMgr then
    self.WorldSceneMgr:delete()
  end
  self.WorldSceneMgr = nil
end

function SandboxCoreMgr:OnInit()
  self.WorldSceneMgr:OnInit()
end

function SandboxCoreMgr:OnUninit()
  self.WorldSceneMgr:OnUninit()
end

_G.SandboxCoreMgr = SandboxClass.SandboxCoreMgr:new()
