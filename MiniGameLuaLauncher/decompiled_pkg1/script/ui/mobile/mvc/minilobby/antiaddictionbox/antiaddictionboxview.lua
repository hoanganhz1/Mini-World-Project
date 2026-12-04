local AntiAddictionBoxView = Class("AntiAddictionBoxView", ClassList.UIBaseView)

function AntiAddictionBoxView:Create(param)
  return ClassList.AntiAddictionBoxView.new(param)
end

function AntiAddictionBoxView:Init(param)
  self.height = 0
  self.ChenDi = getglobal("AntiAddictionBoxChenDi")
  self.Desc = getglobal("AntiAddictionBoxDesc")
  self.Desc:SetText(self.define.tips_msg, 61, 69, 70)
  self.DescLinkCode = getglobal("AntiAddictionBoxDescLinkCode")
  self.DescLinkCode:SetText(self.define.minicode_meg, 61, 69, 70)
  self.DescLinkChat = getglobal("AntiAddictionBoxDescLinkChat")
  self.DescLinkChat:SetText(self.define.minichat_meg, 61, 69, 70)
  self.DescLinkInfo = getglobal("AntiAddictionBoxDescLinkInfo")
  self.DescLinkInfo:SetText(self.define.miniinfo_meg, 61, 69, 70)
  self.TextTime = getglobal("AntiAddictionBoxTime")
  self.TextTime:SetText("#cFF0000\239\188\136" .. self.define.time .. "S\239\188\137", 61, 69, 70)
end

function AntiAddictionBoxView:Reset()
end

function AntiAddictionBoxView:UpdateUI(tips_msg, minicode_meg, minichat_meg, miniinfo_meg)
  self.Desc:SetText(tips_msg, 61, 69, 70)
  self.DescLinkCode:SetText(minicode_meg, 61, 69, 70)
  self.DescLinkChat:SetText(minichat_meg, 61, 69, 70)
  self.DescLinkInfo:SetText(miniinfo_meg, 61, 69, 70)
end

function AntiAddictionBoxView:showLinkCode(isShow)
  if isShow then
    self.DescLinkCode:Show()
  else
    self.DescLinkCode:Hide()
  end
end

function AntiAddictionBoxView:showLinkChat(isShow)
  if isShow then
    self.DescLinkChat:Show()
  else
    self.DescLinkChat:Hide()
  end
end

function AntiAddictionBoxView:showLinkInfo(isShow)
  if isShow then
    self.DescLinkInfo:Show()
  else
    self.DescLinkInfo:Hide()
  end
end

function AntiAddictionBoxView:setCoolDownTime(time)
  self.TextTime:SetText("#cFF0000\239\188\136" .. time .. "S\239\188\137", 61, 69, 70)
end

function AntiAddictionBoxView:UpdateHeight()
  local descY = 186
  self.Desc:SetHeight(self.Desc:GetTotalHeight())
  self.height = self.Desc:GetTotalHeight() + descY + 20
  if self.DescLinkCode:IsShown() then
    self.DescLinkCode:SetHeight(self.DescLinkCode:GetTotalHeight())
    self.DescLinkCode:SetPoint("topleft", "AntiAddictionBox" .. "ChenDi", "topleft", 72, self.height)
    self.height = self.height + self.DescLinkCode:GetTotalHeight() + 20
  end
  if self.DescLinkChat:IsShown() then
    self.DescLinkChat:SetHeight(self.DescLinkChat:GetTotalHeight())
    self.DescLinkChat:SetPoint("topleft", "AntiAddictionBox" .. "ChenDi", "topleft", 72, self.height)
    self.height = self.height + self.DescLinkChat:GetTotalHeight() + 20
  end
  if self.DescLinkInfo:IsShown() then
    self.DescLinkInfo:SetHeight(self.DescLinkInfo:GetTotalHeight())
    self.DescLinkInfo:SetPoint("topleft", "AntiAddictionBox" .. "ChenDi", "topleft", 72, self.height)
    self.height = self.height + self.DescLinkInfo:GetTotalHeight() + 10
  end
  if self.TextTime:IsShown() then
    self.TextTime:SetHeight(self.TextTime:GetTotalHeight())
    self.TextTime:SetPoint("topleft", "AntiAddictionBox" .. "ChenDi", "topleft", 72, self.height)
    self.height = self.height + self.TextTime:GetTotalHeight()
  end
  self.ChenDi:SetHeight(self.height + 70)
end
