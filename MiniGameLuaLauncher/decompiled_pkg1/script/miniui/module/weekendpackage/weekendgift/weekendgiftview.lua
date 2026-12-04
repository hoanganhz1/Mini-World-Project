local WeekendGiftView = Class("WeekendGiftView", ClassList.UIBaseView)

function WeekendGiftView:Create(param)
  return ClassList.WeekendGiftView.new(param)
end

function WeekendGiftView:Init(param)
end

function WeekendGiftView:UpdateBg()
  self.widgets.bgLoader:setURL("ui/mobile/texture0/bigtex/img_weekend_activity.png")
end
