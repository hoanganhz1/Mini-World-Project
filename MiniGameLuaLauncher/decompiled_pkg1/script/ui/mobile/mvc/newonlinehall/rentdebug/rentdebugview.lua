local RentDebugView = Class("RentDebugView", ClassList.UIBaseView)

function RentDebugView:Create(param)
  return ClassList.RentDebugView.new(param)
end

function RentDebugView:Init()
  self.widget = {}
  self.widget.Bkg = self:GetDeepChild(self.root, "Bkg")
  self.widget.TBkg = self:GetDeepChild(self.root, "TBkg")
  self.widget.Txt = self:GetDeepChild(self.root, "Txt")
  self.widget.Tex = self:GetDeepChild(self.root, "Tex")
  self.widget.Tag = self:GetDeepChild(self.root, "Tag")
  if LuaInterface and LuaInterface:isdebug() then
    getglobal("LoadLoopFrameTag"):SetText("RentDebugView")
  else
    getglobal("LoadLoopFrameTag"):SetText("")
  end
end

function RentDebugView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function RentDebugView:ShowType(showType)
  if showType == 1 then
    self.widget.Tex:Show()
    self.widget.Bkg:Hide()
    self.widget.TBkg:Hide()
    self.widget.Txt:Hide()
  else
    self.widget.Tex:Hide()
    self.widget.Bkg:Show()
    self.widget.TBkg:Show()
    self.widget.Txt:Show()
  end
end

function RentDebugView:OnUpdateTxt(text, time)
  self.widget.Txt:SetText(tostring(text) .. string.format("(%dS)", math.floor(time)))
  local angle = self.widget.Tex:GetAngle()
  angle = angle + 10
  if 360 < angle then
    angle = 0
  end
  self.widget.Tex:SetAngle(angle)
end
