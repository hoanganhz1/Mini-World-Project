local CommonHelpView = Class("CommonHelpView", ClassList.UIBaseView)

function CommonHelpView:Create(param)
  return ClassList.CommonHelpView.new(param)
end

function CommonHelpView:Init()
  self.Title = self:GetChild("TitleDesc", self.root)
  self.Box = self:GetChild("Box", self.root)
  self.Plane = self:GetChild("BoxPlane", self.root)
  self.Content = self:GetChild("BoxContent", self.root)
end

function CommonHelpView:InitLayout()
  self.Title:SetText(self.define.incomingParam.textTitle or GetS(4765))
  self.Content:SetText(self.define.incomingParam.textContent, 67, 80, 82)
  local lines = self.Content:GetTextLines()
  local width = self.Box:GetWidth()
  local height = self.Box:GetHeight()
  local contentHeight = 10 + lines * 27
  height = math.max(height, contentHeight)
  self.Plane:SetSize(width, height)
  self.Content:SetSize(width, height)
end
