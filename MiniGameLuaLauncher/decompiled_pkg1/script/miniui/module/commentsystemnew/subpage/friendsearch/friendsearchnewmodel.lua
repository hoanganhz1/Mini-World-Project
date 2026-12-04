local FriendSearchNewModel = Class("FriendSearchNewModel", ClassList.UIBaseModel)

function FriendSearchNewModel:Create(param)
  return ClassList.FriendSearchNewModel.new(param)
end

function FriendSearchNewModel:Init(param)
  self.super:Init(param)
  self.friends = {}
  self.searchCallback = nil
end

function FriendSearchNewModel:SetIncomingParam(param)
  if param and param.callback then
    self.searchCallback = param.callback
  end
end

function FriendSearchNewModel:GetSearchCallback()
  return self.searchCallback
end

function FriendSearchNewModel:SetFriendsData(fdatas)
  for _, value in ipairs(fdatas) do
    table.insert(self.friends, value)
  end
end

function FriendSearchNewModel:SetFollowingPlayers(fplayers)
  for _, value in ipairs(fplayers) do
    table.insert(self.friends, value)
  end
end

function FriendSearchNewModel:GetFriendInfoById(idx)
  return self.friends[idx]
end

function FriendSearchNewModel:GetAllFriend()
  return self.friends
end
