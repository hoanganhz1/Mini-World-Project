local DoubleDanActivity = Class("DoubleDanActivity", ClassList.BaseActivity)

function DoubleDanActivity:GetInst()
  if not _G.DoubleDanActivity then
    _G.DoubleDanActivity = ClassList.DoubleDanActivity.instance()
  end
  self:Init()
  self:setAct("doubledan_task_event", "doubledan_get_task_list")
  return _G.DoubleDanActivity
end

DoubleDanActivity:GetInst()
