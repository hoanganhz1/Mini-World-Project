local main_party_box_awardView = Class("main_party_box_awardView", ClassList.UIBaseView)

function main_party_box_awardView:Create(param)
  return ClassList.main_party_box_awardView.new(param)
end

function main_party_box_awardView:Init(param)
  self.super:Init(param)
end

function main_party_box_awardView:InitView()
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/board_bjtut.png")
end

function main_party_box_awardView:showTips(isShow)
  self.root:getController("c1"):setSelectedIndex(isShow)
end
