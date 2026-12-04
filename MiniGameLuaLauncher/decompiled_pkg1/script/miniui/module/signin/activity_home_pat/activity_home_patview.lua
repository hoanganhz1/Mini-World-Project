local activity_home_patView = Class("activity_home_patView", ClassList.UIBaseView)

function activity_home_patView:Create(param)
  return ClassList.activity_home_patView.new(param)
end

function activity_home_patView:Init(param)
  self.super:Init(param)
end

function activity_home_patView:UpdateBg()
  self.widgets.board_activity_background:setURL("ui/mobile/texture0/bigtex/board_activity_background.png")
  self.widgets.boaed_front_page:setURL("ui/mobile/texture0/bigtex/boaed_front_page.png")
end
