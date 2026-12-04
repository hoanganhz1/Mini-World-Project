local BattleEndFriendListModel = Class("BattleEndFriendListModel", ClassList.UIBaseModel)

function BattleEndFriendListModel:Create(param)
  return ClassList.BattleEndFriendListModel.new(param)
end

function BattleEndFriendListModel:Init(param)
  self.super:Init(param)
end

function BattleEndFriendListModel:UpdatePlayerMateInfo()
end

function BattleEndFriendListModel:GetPlayMateInfo(idx)
  return GetInst("BattleEndFriendListGData"):GetPlayMateInfo(idx)
end
