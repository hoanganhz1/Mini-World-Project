local main_guardView = Class("main_guardView", ClassList.UIBaseView)

function main_guardView:Create(param)
  return ClassList.main_guardView.new(param)
end

function main_guardView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.bg = self.root:getChild("loader_bg")
  self.bg:setURL("ui/mobile/texture0/bigtex/bg_growth_guard.png")
  standReportEvent("9803", "NATIONAL_DAY_TOP", "-", "view")
end
