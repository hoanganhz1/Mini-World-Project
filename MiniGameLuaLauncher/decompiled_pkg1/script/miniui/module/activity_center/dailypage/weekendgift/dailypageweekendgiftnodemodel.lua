local dailyPageWeekendGiftNodeModel = Class("dailyPageWeekendGiftNodeModel", ClassList.activityMainPageNodeModel)
local instance

function dailyPageWeekendGiftNodeModel:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageWeekendGiftNodeModel.instance()
  end
  return instance
end

function dailyPageWeekendGiftNodeModel:InitData()
  self.data = GetInst("WeekendPackagev2DataManager"):GetPrevData() or {}
end

function dailyPageWeekendGiftNodeModel:UpdateData()
  self.data = GetInst("WeekendPackagev2DataManager"):GetData() or {}
  if next(self.data) == nil then
    self.data = {
      rotate_level = 0,
      subscribe_calendar = 0,
      gift_level = 1,
      subscribe_push = 0
    }
  end
end

function dailyPageWeekendGiftNodeModel:GetData()
  return self.data
end

function dailyPageWeekendGiftNodeModel:GetGiftLevel()
  return self.data.gift_level or 1
end

function dailyPageWeekendGiftNodeModel:GetRewards(giftLevel)
  local config = ns_ma.weekend_packagev2
  if not (config and config.subscribe_award) or giftLevel > #config.subscribe_award then
    return {}
  end
  return config.subscribe_award[giftLevel]
end

function dailyPageWeekendGiftNodeModel:SetNotifyOptionData(data)
  self.data = GetInst("WeekendPackagev2DataManager"):GetData()
  self.data.subscribe_push = data.subscribe_push
  self.data.subscribe_calendar = data.subscribe_calendar
  self.data.gift_level = data.gift_level
  self.data.rotate_level = data.rotate_level
end

function dailyPageWeekendGiftNodeModel:CreateDefineData()
  local define = {
    E_FirstWeekend = {Yes = 0, No = 1}
  }
  return define
end
