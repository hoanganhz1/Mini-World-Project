local main_speed_dating_loadingView = Class("main_speed_dating_loadingView", ClassList.UIBaseView)

function main_speed_dating_loadingView:Create(param)
  return ClassList.main_speed_dating_loadingView.new(param)
end

function main_speed_dating_loadingView:Init(param)
  self.super:Init(param)
  self.root = param.root
end

function main_speed_dating_loadingView:InitView()
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(2000)
  end
  self.widgets.loader_loading:setURL("ui/mobile/texture0/bigtex/img_board_brown.png")
end
