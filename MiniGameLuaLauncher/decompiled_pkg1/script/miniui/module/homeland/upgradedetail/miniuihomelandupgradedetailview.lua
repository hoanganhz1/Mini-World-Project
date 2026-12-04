local MiniUIHomelandUpgradeDetailView = Class("MiniUIHomelandUpgradeDetailView")

function MiniUIHomelandUpgradeDetailView:onLoad()
  if not self.rootNode then
    return
  end
  self.titleNode = self.rootNode:getChildByPath("frame3.title.title")
  self.closeBtn = self.rootNode:getChildByPath("frame3.title.btn")
  self.detail = self.rootNode:getChild("r_title_details")
  self:RegistEvent()
end

function MiniUIHomelandUpgradeDetailView:onShow(listData)
end

function MiniUIHomelandUpgradeDetailView:onHide()
end

function MiniUIHomelandUpgradeDetailView:init(param)
end

function MiniUIHomelandUpgradeDetailView:UpdateShow(num)
  self.titleNode:setText(GetS(GetInst("HomeLandConfig").define.HomeLevelUpgradeWay[num]))
  self.detail:setText(GetS(GetInst("HomeLandConfig").define.HomeLevelUpgradeDetail[num]))
end

function MiniUIHomelandUpgradeDetailView:RegistEvent()
end
