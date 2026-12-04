local instance
local UGCSelectorUIHelper = Class("UGCSelectorUIHelper")

function UGCSelectorUIHelper:GetInst()
  if instance == nil then
    instance = ClassList.UGCSelectorUIHelper.instance()
  end
  return instance
end

function UGCSelectorUIHelper:Init()
  self._touchSwallow = false
end

function UGCSelectorUIHelper:SetTouchSwallow(flg)
  self._touchSwallow = flg
end

function UGCSelectorUIHelper:GetTouchSwallow()
  return self._touchSwallow
end
