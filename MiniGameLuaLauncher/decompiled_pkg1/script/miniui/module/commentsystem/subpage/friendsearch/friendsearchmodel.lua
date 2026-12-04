local FriendSearchModel = Class("FriendSearchModel", ClassList.UIBaseModel)

function FriendSearchModel:Create(param)
  return ClassList.FriendSearchModel.new(param)
end

function FriendSearchModel:Init(param)
  self.super:Init(param)
  self.friends = {}
  self.searchCallback = nil
end

function FriendSearchModel:SetIncomingParam(param)
  if param and param.callback then
    self.searchCallback = param.callback
  end
end

function FriendSearchModel:GetSearchCallback()
  return self.searchCallback
end

function FriendSearchModel:SetFriendsData(fdatas)
  for _, value in ipairs(fdatas) do
    table.insert(self.friends, value)
  end
end

function FriendSearchModel:SetFollowingPlayers(fplayers)
  for _, value in ipairs(fplayers) do
    table.insert(self.friends, value)
  end
end

function FriendSearchModel:GetFriendInfoById(idx)
  return self.friends[idx]
end

function FriendSearchModel:GetAllFriend()
  return self.friends
end
