local NewYearActivity = Class("NewYearActivity", ClassList.BaseActivity)

function NewYearActivity:GetInst()
  if not _G.NewYearActivity then
    _G.NewYearActivity = ClassList.NewYearActivity.instance()
  end
  self:Init()
  self:setAct("doubledan_task_event", "doubledan_get_task_list")
  return _G.NewYearActivity
end

NewYearActivity:GetInst()
