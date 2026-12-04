local WeekendGiftDataMgr = Class("WeekendGiftDataMgr")
local instance

function WeekendGiftDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.WeekendGiftDataMgr.instance()
  end
  return instance
end

function WeekendGiftDataMgr:Init()
  self.drawTimes = 0
  self.subscribe_award = 0
  self.registerStatus = 0
  self.drawRewardIDs = {
    {id = 0, num = 0},
    {id = 0, num = 0},
    {id = 0, num = 0}
  }
  self.haveGetReward = {
    false,
    false,
    false
  }
  self.init = false
end

function WeekendGiftDataMgr:Reset()
  self:Init()
end

function WeekendGiftDataMgr:OnDataCallback(data)
  self.init = true
  self.drawTimes = data.rotate_count
  self.registerStatus = data.subscribe_status
  self.drawRewardIDs = {}
  for k, v in pairs(data.award_pool) do
    self.drawRewardIDs[k] = v
  end
  self.subscribe_award = data.subscribe_award
  for i, v in ipairs(data.rotate_award_record) do
    self.haveGetReward[v] = true
  end
  if self.drawTimes > 0 and getglobal("WeekendGiftBtnRedTag") then
    getglobal("WeekendGiftBtnRedTag"):Show()
  end
end

function WeekendGiftDataMgr:SetRegisterStatus(status)
  self.registerStatus = status
end

function WeekendGiftDataMgr:SetDrawTimes(times)
  self.drawTimes = times
  if getglobal("WeekendGiftBtnRedTag") then
    if self.drawTimes > 0 then
      getglobal("WeekendGiftBtnRedTag"):Show()
    else
      getglobal("WeekendGiftBtnRedTag"):Hide()
    end
  end
end

function WeekendGiftDataMgr:SetSubscribeAward(award)
  self.subscribe_award = award
end

function WeekendGiftDataMgr:SetHaveGotReward(award)
  award = award or {}
  for i, v in ipairs(award) do
    self.haveGetReward[v] = true
  end
end
