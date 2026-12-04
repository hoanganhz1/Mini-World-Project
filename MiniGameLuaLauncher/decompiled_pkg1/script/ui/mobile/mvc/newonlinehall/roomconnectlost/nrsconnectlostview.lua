local NRSConnectLostView = Class("NRSConnectLostView", ClassList.UIBaseView)

function NRSConnectLostView:Create(param)
  return ClassList.NRSConnectLostView.new(param)
end

function NRSConnectLostView:Init()
  self.widget = {}
  self.widget.desc = self:GetDeepChild(self.root, "Desc")
  self.widget.leftBtn = self:GetDeepChild(self.root, "LeftBtn")
  self.widget.rightBtn = self:GetDeepChild(self.root, "RightBtn")
  self.widget.middleBtn = self:GetDeepChild(self.root, "MiddleBtn")
  self.widget.middleBtn:Hide()
  self.widget.leftBtnTxt = self:GetDeepChild(self.widget.leftBtn, "Name")
  self.widget.rightBtnTxt = self:GetDeepChild(self.widget.rightBtnTxt, "Name")
  self.widget.middleBtnTxt = self:GetDeepChild(self.widget.middleBtn, "Name")
end

function NRSConnectLostView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function NRSConnectLostView:UpdateDesc(text)
  self.widget.desc:SetText(text or "", 55, 54, 47)
end

function NRSConnectLostView:UpdateView(txt, type)
  self:UpdateDesc(txt)
  if type == 0 then
    self.widget.leftBtn:Show()
    self.widget.rightBtn:Show()
    self.widget.middleBtn:Hide()
    self.widget.leftBtnTxt:SetText(GetS(26012))
    self.widget.rightBtn:SetText(GetS(26011))
  elseif type == 2 then
    self.widget.leftBtn:Show()
    self.widget.rightBtn:Show()
    self.widget.middleBtn:Hide()
    self.widget.leftBtnTxt:SetText(GetS(26101))
    self.widget.rightBtn:SetText(GetS(9848))
  else
    self.widget.leftBtn:Hide()
    self.widget.rightBtn:Hide()
    self.widget.middleBtn:Show()
  end
end
