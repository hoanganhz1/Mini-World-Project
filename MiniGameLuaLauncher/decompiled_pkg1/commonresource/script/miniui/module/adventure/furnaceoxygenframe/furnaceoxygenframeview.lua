local furnaceOxygenFrameView = Class("furnaceOxygenFrameView", ClassList.UIBaseView)

function furnaceOxygenFrameView:Create(param)
  return ClassList.furnaceOxygenFrameView.new(param)
end

function furnaceOxygenFrameView:Init(param)
  self.super:Init(param)
end

function furnaceOxygenFrameView:InitView()
  self.widgets.img_arrow_orange:setFillAmount(0)
  self.widgets.icon_fire_up:setFillAmount(0)
  self.widgets.bkg_blue_bar:setHeight(0)
  self.widgets.text_title:setText(GetS(20202))
  self.widgets.text_bkg_right_up:setText(GetS(20203))
  self.widgets.text_bkg_right_down:setText(GetS(20204))
  self.widgets.text_bkg_up:setText(GetS(3030))
  self.widgets.text_bkg_down:setText(GetS(3031))
  self.widgets.text_oxy_num:setText("0/300")
  HideAllFrameMiniUI("furnaceOxygenFrameAutoGen", true)
end
