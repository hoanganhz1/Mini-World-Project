local boat_festival_rankingView = Class("boat_festival_rankingView", ClassList.UIBaseView)

function boat_festival_rankingView:Create(param)
  return ClassList.boat_festival_rankingView.new(param)
end

function boat_festival_rankingView:Init(param)
  self.super:Init(param)
end

function boat_festival_rankingView:SetBg()
  self.widgets.Loader_img:setURL("ui/mobile/texture0/bigtex/img_boatfestival_bg_charts.png")
  self.widgets.loader_avatar:setURL("ui/mobile/texture0/bigtex/img_boatfestival_ms.png")
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/img_boatfestival_board_charts.png")
  self.root:makeFullScreen()
end
