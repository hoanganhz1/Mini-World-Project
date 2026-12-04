local ResourceCenterUploadFailedView = Class("ResourceCenterUploadFailedView", ClassList.UIBaseView)

function ResourceCenterUploadFailedView:Create(param)
  return ClassList.ResourceCenterUploadFailedView.new(param)
end

function ResourceCenterUploadFailedView:Init()
  self.desc = self:GetChild("Desc", self.root)
  self.desc1 = self:GetChild("Desc1", self.root)
  self:InitView()
end

function ResourceCenterUploadFailedView:InitView()
  local content = GetS(111804) .. GetS(111805) .. GetS(111806)
  self:SetViewTxt(GetS(111807), content)
end

function ResourceCenterUploadFailedView:SetViewTxt(title, content)
  if self.desc and title then
    self.desc:SetText(title, 55, 54, 47)
  end
  if self.desc1 and content then
    self.desc1:SetText(content, 239, 45, 45)
  end
end

function ResourceCenterUploadFailedView:SetVideoFailTip()
  self:SetViewTxt(GetS(14559), GetS(14560))
end
