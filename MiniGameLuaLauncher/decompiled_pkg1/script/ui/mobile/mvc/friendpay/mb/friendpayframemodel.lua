local FriendPayFrameModel = Class("FriendPayFrameModel", ClassList.UIBaseModel)

function FriendPayFrameModel:Create(param)
  return ClassList.FriendPayFrameModel.new(param)
end

function FriendPayFrameModel:Init()
  self.data.shareData = {}
  self.data.shareData.platformList = {}
end

function FriendPayFrameModel:UpdateShareData()
  local platformList = {}
  ns_version.qq_share = ns_version and ns_version.qq_share or {}
  if check_apiid_ver_conditions(ns_version.qq_share.qq) then
    table.insert(platformList, "fx_qq")
  end
  if check_apiid_ver_conditions(ns_version.qq_share.wx) then
    table.insert(platformList, "fx_wx")
  end
  self.data.shareData.platformList = platformList
  return platformList
end

function FriendPayFrameModel:GetShareList()
  return self.data.shareData.platformList
end

function FriendPayFrameModel:GetShareplatform(idx)
  return self.data.shareData.platformList[idx]
end
