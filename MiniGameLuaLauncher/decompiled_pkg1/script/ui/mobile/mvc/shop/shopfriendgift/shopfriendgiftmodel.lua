local ShopFriendGiftModel = Class("ShopFriendGiftModel", ClassList.UIBaseModel)

function ShopFriendGiftModel:Create(param)
  return ClassList.ShopFriendGiftModel.new(param)
end

function ShopFriendGiftModel:Init()
  self:ResetData()
end

function ShopFriendGiftModel:ResetData()
  self.data.friendUin = 0
  self.data.GiftType = g_enum_comm.FriendGiftType.NULL
  self.data.FrameType = self.define.FrameType.INIT
  self.data.GiftData = {}
  self.data.BlessingTipsIndex = 1
  self.data.MyFriendsBrief = {}
  self.data.MyFriendsIndex = 0
  self.actor = nil
end

function ShopFriendGiftModel:SetGiftType(gtype)
  if 0 < gtype then
    self.data.GiftType = gtype
  else
    ShowGameTips("gift_type_error")
  end
end

function ShopFriendGiftModel:GetGiftType()
  return self.data.GiftType
end

function ShopFriendGiftModel:SetFrameType(ftype)
  self.data.FrameType = ftype
end

function ShopFriendGiftModel:GetFrameType()
  return self.data.FrameType
end

function ShopFriendGiftModel:SetGiftData(data)
  print("ShopFriendGiftModel:SetGiftData", data)
  if "table" == type(data) then
    self.data.GiftData = data
  else
    ShowGameTips("gift_data_error")
  end
end

function ShopFriendGiftModel:GetGiftData()
  return self.data.GiftData
end

function ShopFriendGiftModel:SetBlessingTipsIndex(index)
  self.data.BlessingTipsIndex = index
end

function ShopFriendGiftModel:GetBlessingTipsIndex()
  return self.data.BlessingTipsIndex
end

function ShopFriendGiftModel:SetMyFriendsBrief(brief)
  self.data.MyFriendsBrief = brief
end

function ShopFriendGiftModel:GetMyFriendsBrief()
  return self.data.MyFriendsBrief
end

function ShopFriendGiftModel:SetMyFriendsIndex(index)
  self.data.MyFriendsIndex = index
end

function ShopFriendGiftModel:GetMyFriendsIndex()
  return self.data.MyFriendsIndex
end

function ShopFriendGiftModel:SetSendTargetFriendUin(uin)
  self.data.friendUin = uin
end

function ShopFriendGiftModel:GetSendTargetFriendUin()
  return self.data.friendUin or 0
end
