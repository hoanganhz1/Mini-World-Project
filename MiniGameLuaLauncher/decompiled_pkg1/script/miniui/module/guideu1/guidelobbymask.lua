local GuideLobbyMask = Class("GuideLobbyMask", ClassList.MiniUICommonNodeClass)

function GuideLobbyMask:onLoad()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  if not root then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(root, Size_RelationType)
end

return GuideLobbyMask
