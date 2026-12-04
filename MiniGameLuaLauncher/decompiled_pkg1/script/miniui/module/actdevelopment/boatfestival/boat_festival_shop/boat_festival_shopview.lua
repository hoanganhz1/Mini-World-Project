local boat_festival_shopView = Class("boat_festival_shopView", ClassList.UIBaseView)

function boat_festival_shopView:Create(param)
  return ClassList.boat_festival_shopView.new(param)
end

function boat_festival_shopView:Init(param)
  self.super:Init(param)
end

function boat_festival_shopView:SetBg()
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/bg_festival_bg.png")
  self.widgets.loader_bg02:setURL("ui/mobile/texture0/bigtex/img_festival_leaf.png")
  self.widgets.loader_role:setURL("ui/mobile/texture0/bigtex/img_festival_role.png")
  self.widgets.loader_bg01:setURL("ui/mobile/texture0/bigtex/img_board_festival_task.png")
  self.root:makeFullScreen()
end
