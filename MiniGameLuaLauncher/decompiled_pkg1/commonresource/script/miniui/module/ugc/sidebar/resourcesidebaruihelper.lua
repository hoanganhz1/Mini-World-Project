local ResourceSidebarUIHelper = ClassEx("ResourceSidebarUIHelper")
local instance

function ResourceSidebarUIHelper:GetInst()
  if instance == nil then
    instance = ClassList.ResourceSidebarUIHelper.instance()
  end
  return instance
end

function ResourceSidebarUIHelper:Init()
  self._sidebarState = 2
end

function ResourceSidebarUIHelper:SetObjListStatus(val)
  self._sidebarState = val
end

function ResourceSidebarUIHelper:GetObjListStatus()
  return self._sidebarState
end

function ResourceSidebarUIHelper:QuitWorld()
  self._sidebarState = 2
end
