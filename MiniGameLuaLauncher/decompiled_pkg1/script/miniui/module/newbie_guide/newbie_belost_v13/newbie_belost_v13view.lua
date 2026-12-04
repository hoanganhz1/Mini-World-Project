local newbie_beLost_v13View = Class("newbie_beLost_v13View", ClassList.UIBaseView)

function newbie_beLost_v13View:Create(param)
  return ClassList.newbie_beLost_v13View.new(param)
end

function newbie_beLost_v13View:Init(param)
  self.super:Init(param)
end

function newbie_beLost_v13View:InitView()
  self.widgets.loader_reward_borad:setURL("ui/mobile/texture0/bigtex/img_board_green_heteromorphosis.png")
  self.widgets.loader_role:setURL("ui/mobile/texture0/bigtex/img_newbie_reward_xhz.png")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end
