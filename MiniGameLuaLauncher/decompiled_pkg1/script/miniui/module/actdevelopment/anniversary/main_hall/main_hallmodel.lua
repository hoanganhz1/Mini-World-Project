local main_hallModel = Class("main_hallModel", ClassList.UIBaseModel)

function main_hallModel:Create(param)
  return ClassList.main_hallModel.new(param)
end

function main_hallModel:Init(param)
  self.super:Init(param)
  self.GroupX = 0
  self.GroupY = 0
  self.bolFold = 1
  self.tblFriends = {}
  self.tblRecentFriends = {}
  self.tabFriendIndex = 0
  self.tabTeamIndex = 0
  self.tblMembers = {}
  self.bolGetReward = 0
  self.bolInGuide = 0
  self.addFriendUin = 0
end

function main_hallModel:SetGroupX(n)
  self.GroupX = n
end

function main_hallModel:GetGroupX()
  return self.GroupX
end

function main_hallModel:SetGroupY(n)
  self.GroupY = n
end

function main_hallModel:GetGroupY()
  return self.GroupY
end

function main_hallModel:SetBolFold(n)
  self.bolFold = n
end

function main_hallModel:GetBolFold()
  return self.bolFold
end

function main_hallModel:GetTblFriends()
  return self.tblFriends
end

function main_hallModel:GetTblMembers()
  return self.tblMembers
end

function main_hallModel:SetRecentTblFriends(t)
  self.tblRecentFriends = t
end

function main_hallModel:GetRecentTblFriends()
  return self.tblRecentFriends
end

function main_hallModel:SetTabFriendIndex(n)
  self.tabFriendIndex = n
end

function main_hallModel:GetTabFriendIndex()
  return self.tabFriendIndex
end

function main_hallModel:SetTabTeamIndex(n)
  self.tabTeamIndex = n
end

function main_hallModel:GetTabTeamIndex()
  return self.tabTeamIndex
end

function main_hallModel:SetBolGetReward(n)
  self.bolGetReward = n
end

function main_hallModel:GetBolGetReward()
  return self.bolGetReward
end

function main_hallModel:SetBolInGuide(n)
  self.bolInGuide = n
end

function main_hallModel:GetBolInGuide()
  return self.bolInGuide
end

function main_hallModel:SetAddFriendUin(n)
  self.addFriendUin = n
end

function main_hallModel:GetAddFriendUin()
  return self.addFriendUin
end
