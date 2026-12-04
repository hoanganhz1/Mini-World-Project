local boat_festival_shareView = Class("boat_festival_shareView", ClassList.UIBaseView)

function boat_festival_shareView:Create(param)
  return ClassList.boat_festival_shareView.new(param)
end

function boat_festival_shareView:Init(param)
  self.super:Init(param)
end

function boat_festival_shareView:InitView()
  self.widgets.useBtn_define:setTitle(GetS(103131))
  self.widgets.detailBtn_detail:setTitle(GetS(103132))
  self.widgets.failBtn_comeback:setTitle(GetS(103134))
  self.widgets.failBtn_share:setTitle(GetS(103133))
end
