local main_greatwallView = Class("main_greatwallView", ClassList.UIBaseView)

function main_greatwallView:Create(param)
  return ClassList.main_greatwallView.new(param)
end

function main_greatwallView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function main_greatwallView:InitView()
  self.widgets.bg = self.root:getChild("bg")
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/bg_gzcc_anniversary.png")
  self.widgets.tfTotalMoney = self.root:getChild("tfTotalMoney")
  self.widgets.buildNum = self.root:getChild("buildNum")
  self.widgets.timeTxt = self.root:getChild("timeTxt")
  self.widgets.iconTotalMoney = self.root:getChild("iconTotalMoney")
end
