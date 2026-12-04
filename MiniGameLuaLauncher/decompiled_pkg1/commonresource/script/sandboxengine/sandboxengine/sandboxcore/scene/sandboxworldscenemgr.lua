require("sandboxengine.sandboxengine.sandboxcore.scene.SandboxBlockMaterialImpl")
local SandboxWorldSceneMgr = SandboxClass:Class("SandboxWorldSceneMgr")

function SandboxWorldSceneMgr:constructor()
  self.ptrWorldSceneMgr = WorldSceneManager()
  self.blockMaterialImpl = SandboxClass.SandboxBlockMaterialImpl:new(self)
end

function SandboxWorldSceneMgr:destructor()
  self.ptrWorldSceneMgr = nil
end

function SandboxWorldSceneMgr:OnInit()
  self.ptrWorldSceneMgr:Init()
  self.blockMaterialImpl:OnInit()
end

function SandboxWorldSceneMgr:OnUninit()
  self.ptrWorldSceneMgr:Release()
  self.blockMaterialImpl:OnUninit()
end
