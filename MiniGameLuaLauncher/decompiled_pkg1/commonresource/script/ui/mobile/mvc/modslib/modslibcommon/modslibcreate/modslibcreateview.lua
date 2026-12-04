local ModsLibCreateView = Class("ModsLibCreateView", ClassList.UIBaseView)

function ModsLibCreateView:Create(param)
  return ClassList.ModsLibCreateView.new(param)
end

function ModsLibCreateView:Init()
  self.widget = {}
  self.widget.title = self:GetChild("TitleFrameName")
  self.widget.title:SetText(GetS(3954))
  self.widget.modifyBtn = self:GetChild("ModifyBtn")
  self.widget.NewBtn = self:GetChild("NewBtn")
  self:GetChild("Text1", self.widget.modifyBtn):SetText(GetS(3952))
  self:GetChild("Text1", self.widget.NewBtn):SetText(GetS(3958))
end

function ModsLibCreateView:Update(eType)
  if eType then
    local strID = self.define.BtnDescID
    self:GetChild("Text2", self.widget.modifyBtn):SetText(GetS(3955, GetS(strID[eType])))
    self:GetChild("Text2", self.widget.NewBtn):SetText(GetS(3956, GetS(strID[eType])))
  end
end
