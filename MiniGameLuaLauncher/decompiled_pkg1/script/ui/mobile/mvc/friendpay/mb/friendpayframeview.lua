local FriendPayFrameView = Class("FriendPayFrameView", ClassList.UIBaseView)

function FriendPayFrameView:Create(param)
  return ClassList.FriendPayFrameView.new(param)
end

function FriendPayFrameView:Init()
  self.desc = getglobal("FriendPayFrame")
end

function FriendPayFrameView:UpdateView(money, num)
  local text = GetS(9902, money, num)
  if text then
    self:GetChild("Desc", self.desc):SetText(text, 37, 36, 31)
  end
  self:GetChild("Desc2", self.desc):SetText(GetS(9903), 37, 36, 31)
end
