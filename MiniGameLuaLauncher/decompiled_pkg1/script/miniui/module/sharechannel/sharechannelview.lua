local ShareChannelView = Class("ShareChannelView", ClassList.UIBaseView)

function ShareChannelView:Create(param)
  return ClassList.ShareChannelView.new(param)
end

function ShareChannelView:Init(param)
  self.super:Init(param)
end

function ShareChannelView:InitView()
  self.root:SetFrameLevel(8001)
  self.root:SetFrameStrata(5)
  self.widgets = self.widgets or {}
  self.widgets.lbl_wechat = self.widgets.btn_wechat:getChild("title")
  self.widgets.lbl_qq = self.widgets.btn_qq:getChild("title")
  self.widgets.lbl_wechat:setText(GetS(30284))
  self.widgets.lbl_qq:setText(GetS(30285))
end
