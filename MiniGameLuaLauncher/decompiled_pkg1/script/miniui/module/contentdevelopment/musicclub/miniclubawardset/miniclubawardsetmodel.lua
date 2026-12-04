local MiniClubAwardSetModel = Class("MiniClubAwardSetModel", ClassList.UIBaseModel)

function MiniClubAwardSetModel:Create(param)
  return ClassList.MiniClubAwardSetModel.new(param)
end

function MiniClubAwardSetModel:Init(param)
  self.awardId = nil
  self.itemIdx = nil
  self.refreshCb = nil
end

function MiniClubAwardSetModel:SetIncomingParam(param)
  self.itemIdx = param.itemIdx
  self.refreshCb = param.refreshCb
end

function MiniClubAwardSetModel:SetAward(awardId)
  self.awardId = awardId
end

function MiniClubAwardSetModel:GetAward()
  return self.awardId
end

function MiniClubAwardSetModel:GetItemIdx()
  return self.itemIdx
end
