local dailyPageMiniBeansNodeModel = Class("dailyPageMiniBeansNodeModel", ClassList.activityMainPageNodeModel)
local instance

function dailyPageMiniBeansNodeModel:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageMiniBeansNodeModel.instance()
  end
  return instance
end

function dailyPageMiniBeansNodeModel:CreateDefineData()
  local define = {
    total_data = 0,
    first_share_status = 0,
    share_times = 0,
    ad_times = 0,
    reward = nil
  }
  return define
end
