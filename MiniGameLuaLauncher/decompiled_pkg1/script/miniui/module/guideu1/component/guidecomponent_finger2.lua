local GuideComponent_Finger2 = Class("GuideComponent_Finger2", ClassList.MiniUICommonNodeClass)

function GuideComponent_Finger2:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function GuideComponent_Finger2:init(param)
end

function GuideComponent_Finger2:onShow()
end

function GuideComponent_Finger2:onHide()
end

function GuideComponent_Finger2:onRemove()
end

function ShowFinger2()
  local resPath = "miniui/miniworld/guideu1"
  GetInst("MiniUIManager"):AddPackage({resPath})
  GetInst("MiniUIManager"):OpenUI("SurvivalFinger", resPath, "GuideComponent_Finger2")
end

function CloseFinger2()
  GetInst("MiniUIManager"):CloseUI("GuideComponent_Finger2")
end
