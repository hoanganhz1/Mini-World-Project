local StarStationTransferFrameView = Class("StarStationTransferFrameView", ClassList.UIBaseView)

function StarStationTransferFrameView:Create(param)
  return ClassList.StarStationTransferFrameView.new(param)
end

function StarStationTransferFrameView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(6000)
end

function StarStationTransferFrameView:InitView()
  if not self.transferBtnX then
    self.transferBtnX = self.widgets.transferBtn:getX()
  end
end

function StarStationTransferFrameView:refreshText(args)
  local status = args.status
end

function StarStationTransferFrameView:setTitle(t, isSanjiaomen)
  self.widgets.title:setText(t)
  self.widgets.switchBtn:setVisible(not isSanjiaomen)
  self.widgets.transferBtn:setX(isSanjiaomen and self.widgets.list:getX() or self.transferBtnX)
end

function StarStationTransferFrameView:setCountdownText(text, text2)
  self.widgets.content:setText(text)
  self.widgets.countDown:setText(text2)
end
