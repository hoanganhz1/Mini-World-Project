local StarStationInfoFrameView = Class("StarStationInfoFrameView", ClassList.UIBaseView)

function StarStationInfoFrameView:Create(param)
  return ClassList.StarStationInfoFrameView.new(param)
end

function StarStationInfoFrameView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(1)
end

function StarStationInfoFrameView:InitView()
  if not self.leaveBtnX then
    self.leaveBtnX = self.widgets.leaveBtn:getX()
  end
end

function StarStationInfoFrameView:refreshText(args)
  local status = args.status
  self.widgets.resumeTransferBtn:setVisible(status == STARSTATION_TRANSFER_SUSPENDED)
  self.widgets.chooseBtn:setVisible(status == STARSTATION_ACTIVATED)
  self.widgets.quitTransferBtn:setVisible(status == STARSTATION_TRANSFER_SUSPENDED)
  self.widgets.leaveBtn:setVisible(status ~= STARSTATION_TRANSFERING and status ~= STARSTATION_TRANSFER_SUSPENDED)
  self.widgets.countDown:setVisible(status == STARSTATION_TRANSFERING)
  if status == STARSTATION_INACTIVE then
    self.widgets.title:setText(GetS(80028))
    self.widgets.title:setColor({
      r = 224,
      g = 220,
      b = 202
    })
    self.widgets.content:setText(GetS(80029))
    self.widgets.leaveBtn:setX(self.widgets.title:getX())
  elseif status == STARSTATION_ACTIVATED or status == STARSTATION_TRANSFER_SUCCESS then
    self.widgets.title:setText(GetS(80019))
    self.widgets.title:setColor({
      r = 90,
      g = 234,
      b = 10
    })
    self.widgets.content:setText(GetS(80020))
  elseif status == STARSTATION_TRANSFERING then
    self.widgets.title:setText(GetS(80022))
    self.widgets.title:setColor({
      r = 90,
      g = 234,
      b = 10
    })
  elseif status == STARSTATION_TRANSFER_SUSPENDED then
    self.widgets.title:setText(GetS(80025))
    self.widgets.title:setColor({
      r = 224,
      g = 220,
      b = 202
    })
    self.widgets.content:setText(GetS(80023, args.destStarStationName))
  elseif status == STARSTATION_TRANSFER_FAILED then
    self.widgets.title:setText(GetS(80030))
    self.widgets.title:setColor({
      r = 224,
      g = 220,
      b = 202
    })
    self.widgets.content:setText(GetS(80031))
    self.widgets.leaveBtn:setX(self.widgets.title:getX())
  end
end

function StarStationInfoFrameView:setCountdownText(text, text2)
  self.widgets.content:setText(text)
  self.widgets.countDown:setText(text2)
end
