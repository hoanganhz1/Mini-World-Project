local SandboxBlockMaterialImpl = SandboxClass:Class("SandboxBlockMaterialImpl")

function SandboxBlockMaterialImpl:constructor(WorldSceneMgr)
  self.WorldSceneMgr = WorldSceneMgr
end

function SandboxBlockMaterialImpl:destructor()
  self.WorldSceneMgr = nil
end

function SandboxBlockMaterialImpl:OnInit()
end

function SandboxBlockMaterialImpl:OnUninit()
end
