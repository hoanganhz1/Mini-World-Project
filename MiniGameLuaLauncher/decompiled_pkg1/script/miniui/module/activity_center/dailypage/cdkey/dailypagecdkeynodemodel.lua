local dailyPageCDKeyNodeModel = Class("dailyPageCDKeyNodeModel", ClassList.activityMainPageNodeModel)
local instance

function dailyPageCDKeyNodeModel:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageCDKeyNodeModel.instance()
  end
  return instance
end

function dailyPageCDKeyNodeModel:CreateDefineData()
  local define = {}
  return define
end
