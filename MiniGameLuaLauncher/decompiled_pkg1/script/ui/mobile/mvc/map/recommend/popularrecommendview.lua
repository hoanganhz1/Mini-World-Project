local PopularRecommendView = Class("PopularRecommendView", ClassList.UIBaseView)

function PopularRecommendView:Create(param)
  return ClassList.PopularRecommendView.new(param)
end

function PopularRecommendView:Init()
  self.m_listView = self:GetChild("ListView")
  self.m_tipsFrame = self:GetChild("TipsFrame")
  self.rightFrame = self:GetChild("RightFrame")
  self.server = self:GetChild("Server")
  self.like = self:GetChild("Like", self.rightFrame)
  self.togoScore = self:GetChild("GotoScore", self.rightFrame)
  self.togoScore:SetText(GetS(1287))
  self.btnExit = self:GetChild("Exit", self.rightFrame)
  self.btnExit:SetText(GetS(3862))
  self.tip = self:GetChild("LikeTip", self.rightFrame)
  self.tip:SetText(GetS(3860), 0, 0, 0)
end

function PopularRecommendView:GetListView()
  return self.m_listView
end

function PopularRecommendView:ShowErrorFrame(bShow)
  if bShow then
    self.m_listView:Hide()
    self.m_tipsFrame:Show()
  else
    self.m_listView:Show()
    self.m_tipsFrame:Hide()
  end
end

function PopularRecommendView:ShowRightFrame(isRecommend)
  print("Jackie>>>>>PopularRecommendView", "ShowRightFrame")
  if isRecommend then
    self.rightFrame:Show()
    self.server:Hide()
  else
    self.server:Show()
    self.rightFrame:Hide()
  end
end

function PopularRecommendView:SetTodayHide(isHide)
  local btnHide = self:GetChild("Hide", self.server)
  local tick = self:GetChild("Tick", btnHide)
  if tick then
    if isHide then
      tick:Show()
    else
      tick:Hide()
    end
  end
end
