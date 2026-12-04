local SingleActTemplateMgr = Class("SingleActTemplateMgr")
local instance

function SingleActTemplateMgr:GetInst()
  if instance == nil then
    instance = ClassList.SingleActTemplateMgr.instance()
  end
  return instance
end

function SingleActTemplateMgr:Init()
end
