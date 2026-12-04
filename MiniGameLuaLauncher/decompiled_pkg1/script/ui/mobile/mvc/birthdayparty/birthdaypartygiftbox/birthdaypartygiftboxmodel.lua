local BirthdayPartyGiftBoxModel = Class("BirthdayPartyGiftBoxModel", ClassList.UIBaseModel)

function BirthdayPartyGiftBoxModel:Create(params)
  return ClassList.BirthdayPartyGiftBoxModel.new(params)
end

function BirthdayPartyGiftBoxModel:Init(param)
  self.super:Init(param)
  print("=======BirthdayPartyGiftBoxModel:Init()=======")
  self.data.friendsData = {}
  self.data.curSearchUin = 0
  self.data.searchFriendDatas = {}
  self.data.sendCakeCallback = nil
  self.data.awardGiftCallback = nil
  self.data.from = nil
end

function BirthdayPartyGiftBoxModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.data.sendCakeCallback = param.sendCakeCallback or function()
  end
  self.data.awardGiftCallback = param.awardGiftCallback or function()
  end
  self.data.openGiftAwardCallback = param.openGiftAwardCallback or function()
  end
  self.data.from = param.from
  self:ResetData()
end

function BirthdayPartyGiftBoxModel:ResetData()
  self.data.curSearchUin = 0
end

function BirthdayPartyGiftBoxModel:RefreshPlayerData(datas)
  self:GetIncomingParam().result = datas
end

function BirthdayPartyGiftBoxModel:GetSendCakeCallback()
  return self.data.sendCakeCallback
end

function BirthdayPartyGiftBoxModel:GetAwardGiftCallback()
  return self.data.awardGiftCallback
end

function BirthdayPartyGiftBoxModel:GetOpenGiftAwardCallback()
  return self.data.openGiftAwardCallback
end

function BirthdayPartyGiftBoxModel:GetCurAwardCfgs()
  local result = self:GetIncomingParam().result
  local configs = self:GetIncomingParam().cfg
  if result and result.giftFinishIndex and configs and configs.gift and type(configs.gift) == "table" and configs.gift[result.giftFinishIndex] then
    return configs.gift[result.giftFinishIndex]
  end
  return {}
end

function BirthdayPartyGiftBoxModel:CheckHasGetAwardGift()
  local result = self:GetIncomingParam().result
  if result and result.finish and result.gift and type(result.gift) == "table" and result.gift[result.finish] then
    local gifts = result.gift[result.finish]
    if gifts.ctime and gifts.ctime > 0 then
      return true
    end
  end
  return false
end

function BirthdayPartyGiftBoxModel:GetCakeNum()
  local leftCakeNum = 0
  local totalCakeNum = 0
  local result = self:GetIncomingParam().result
  local configs = self:GetIncomingParam().cfg
  if result and result.finish and result.share_cake and type(result.share_cake) == "table" and result.share_cake[result.finish] and result.share_cake[result.finish].num then
    leftCakeNum = result.share_cake[result.finish].num
  end
  if configs and configs.cake and type(configs.cake) == "table" and configs.cake.num then
    totalCakeNum = configs.cake.num
  end
  return leftCakeNum, totalCakeNum
end

function BirthdayPartyGiftBoxModel:CheckHasSendCake(uin)
  local result = self:GetIncomingParam().result
  if result and result.finish and result.share_cake and type(result.share_cake) == "table" and result.share_cake[result.finish] and result.share_cake[result.finish].cake_friend then
    for key, value in pairs(result.share_cake[result.finish].cake_friend) do
      if value == uin then
        return true
      end
    end
  end
  return false
end

function BirthdayPartyGiftBoxModel:SetFriendsData(datas)
  datas = datas or {}
  self.data.friendsData = datas
end

function BirthdayPartyGiftBoxModel:GetFriendsData()
  return self.data.friendsData
end

function BirthdayPartyGiftBoxModel:SetSearchFriendData(uin, data)
  if data and not self:GetPlayerData(uin) then
    self.data.searchFriendDatas[#self.data.searchFriendDatas + 1] = data
  end
end

function BirthdayPartyGiftBoxModel:GetSearchFriendData(index)
  index = index or 1
  if index <= #self.data.searchFriendDatas then
    return self.data.searchFriendDatas[index]
  end
  return nil
end

function BirthdayPartyGiftBoxModel:GetPlayerData(uin)
  for _, value in pairs(self.data.friendsData) do
    if value and value.uin and value.uin == uin then
      return value
    end
  end
  for _, value in pairs(self.data.searchFriendDatas) do
    if value and value.uin and value.uin == uin then
      return value
    end
  end
  return nil
end

function BirthdayPartyGiftBoxModel:SetCurSearchUin(uin)
  self.data.curSearchUin = uin
end

function BirthdayPartyGiftBoxModel:GetCurSearchUin()
  return self.data.curSearchUin
end

function BirthdayPartyGiftBoxModel:GetFrom()
  return self.data.from
end
