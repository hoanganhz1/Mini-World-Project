local RewardTipsFrameView = Class("RewardTipsFrameView", ClassList.UIBaseView)

function RewardTipsFrameView:Create(param)
  return ClassList.RewardTipsFrameView.new(param)
end

function RewardTipsFrameView:getName(subfix)
  local prefix = "RewardTipsFrame"
  return prefix .. subfix
end

function RewardTipsFrameView:Init(param)
  self.widget = {}
  self.widget.Tip1 = getglobal(self:getName("Tip1"))
  self.widget.Tip1Bg = getglobal(self:getName("Tip1Bg"))
  self.widget.Tip1Des = getglobal(self:getName("Tip1Des"))
  self.widget.Tip1Receive = getglobal(self:getName("Tip1Receive"))
  self.widget.Tip1ReceiveText1 = getglobal(self:getName("Tip1ReceiveText"))
  self.widget.Tip1ReceiveGray = getglobal(self:getName("Tip1ReceiveGray"))
  self.widget.ReceiveAwardIcon1 = getglobal(self:getName("Tip1ReceiveAwardIcon"))
  self.widget.ReceiveAwardIcon2 = getglobal(self:getName("Tip1ReceiveGrayAwardIcon"))
  self.widget.Tip1ReceiveGray:SetGray(true)
end

function RewardTipsFrameView:IsShownRewardTip1()
  return self.widget.Tip1:IsShown()
end

function RewardTipsFrameView:IsShownRewardTip1ReceiveBtn()
  return self.widget.Tip1Receive:IsShown()
end

function RewardTipsFrameView:ShowRewardTip1(bshowTip1, bgrayBtn, param)
  if not bshowTip1 then
    self.widget.Tip1:Hide()
  elseif not bgrayBtn then
    self.widget.Tip1:Hide()
    self.widget.Tip1Receive:Show()
    if get_game_lang() == 1 then
      self.widget.Tip1ReceiveText1:SetAnchorOffset(46, 0)
    else
      self.widget.Tip1ReceiveText1:SetAnchorOffset(56, 0)
    end
    if param.btnTitle then
      self.widget.Tip1ReceiveText1:SetText(param.btnTitle)
    else
      self.widget.Tip1ReceiveText1:SetText("\231\161\174\229\174\154")
    end
    self.widget.Tip1ReceiveGray:Hide()
    if param.awardId and 0 < param.awardId then
      SetItemIcon(self.widget.ReceiveAwardIcon1, param.awardId)
    else
      self.widget.Tip1ReceiveText1:SetAnchorOffset(40, 0)
    end
    local str = string.format("%s:%s", param.rewardDesc, param.name)
    self.widget.Tip1Des:SetText(str, 255, 255, 255)
    local lineSize = self.widget.Tip1Des:GetTextLines()
    local maxWidth = 0
    for i = 0, lineSize - 1 do
      local curWidth = self.widget.Tip1Des:getLineRealWidth(i)
      maxWidth = maxWidth + curWidth
    end
    self.widget.Tip1Des:SetSize(maxWidth + 20, 20)
    self.widget.Tip1:SetSize(maxWidth + 250, 75)
    threadpool:delay(0.1, function()
      self.widget.Tip1Des:SetText(str, 255, 255, 255)
      self.widget.Tip1:Show()
    end)
  else
    self.widget.Tip1ReceiveGray:Show()
    self.widget.Tip1Receive:Hide()
  end
end

function RewardTipsFrameView:DisableBtn()
  self.widget.Tip1ReceiveGray:Show()
  self.widget.Tip1Receive:Hide()
end
