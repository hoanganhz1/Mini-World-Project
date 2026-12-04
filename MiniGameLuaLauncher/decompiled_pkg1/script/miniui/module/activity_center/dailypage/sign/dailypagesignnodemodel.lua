local dailyPageSignNodeModel = Class("dailyPageSignNodeModel", ClassList.activityMainPageNodeModel)
local instance

function dailyPageSignNodeModel:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageSignNodeModel.instance()
  end
  return instance
end

function dailyPageSignNodeModel:CreateDefineData()
  local define = {}
  define.dayTxt = {
    1000901,
    1000902,
    1000903,
    1000904,
    1000905,
    1000906,
    1000907
  }
  return define
end
