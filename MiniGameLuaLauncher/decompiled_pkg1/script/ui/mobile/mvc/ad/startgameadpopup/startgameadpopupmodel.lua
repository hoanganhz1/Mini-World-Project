local StartGameAdPopupModel = Class("StartGameAdPopupModel", ClassList.UIBaseModel)

function StartGameAdPopupModel:Create(param)
  return ClassList.StartGameAdPopupModel.new(param)
end

function StartGameAdPopupModel:Init()
  self.data.ad_info = nil
end

function StartGameAdPopupModel:InitData()
  self.data.ad_info = nil
  local id = self:GetIncomingParam() and self:GetIncomingParam().id or 0
  if AccountManager.ad_position_info then
    self.data.ad_info = AccountManager:ad_position_info(id)
  end
end

function StartGameAdPopupModel:GetRewardID()
  if self.data.ad_info then
    return self.data.ad_info and self.data.ad_info.extra and self.data.ad_info.extra.reward_id or 0
  else
    self:InitData()
    return 0
  end
end
