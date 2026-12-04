local main_anniversary_rewardView = Class("main_anniversary_rewardView", ClassList.UIBaseView)

function main_anniversary_rewardView:Create(param)
  return ClassList.main_anniversary_rewardView.new(param)
end

function main_anniversary_rewardView:Init(param)
  self.super:Init(param)
end

function main_anniversary_rewardView:InitView()
  self.widgets.frameBg:setURL("ui/mobile/texture0/bigtex/board_bjtut_mini.png")
  self.widgets.label_title:setText(GetS(1000210))
end
