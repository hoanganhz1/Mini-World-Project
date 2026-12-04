local PCFriendPayFrameView = Class("PCFriendPayFrameView", ClassList.UIBaseView)

function PCFriendPayFrameView:Create(param)
  return ClassList.PCFriendPayFrameView.new(param)
end

function PCFriendPayFrameView:Init()
  self.desc = getglobal("PCFriendPayFrame")
end

function PCFriendPayFrameView:UpdateView(money, num)
  local text = GetS(9902, money, num)
  if text then
    self:GetChild("Desc", self.desc):SetText(text, 37, 36, 31)
  end
  self:GetChild("Desc2", self.desc):SetText(GetS(9903), 37, 36, 31)
end
