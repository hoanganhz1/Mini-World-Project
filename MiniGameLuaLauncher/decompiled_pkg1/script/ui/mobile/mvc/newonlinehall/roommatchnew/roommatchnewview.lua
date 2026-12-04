local RoomMatchNewView = Class("RoomMatchNewView", ClassList.UIBaseView)

function RoomMatchNewView:Create(param)
  return ClassList.RoomMatchNewView.new(param)
end

function RoomMatchNewView:Init()
  self.widget = {}
  self.widget.Bkg = self:GetDeepChild(self.root, "Bkg")
  self.widget.TBkg = self:GetDeepChild(self.root, "TBkg")
  self.widget.Txt = self:GetDeepChild(self.root, "Txt")
  self.widget.Tex = self:GetDeepChild(self.root, "Tex")
  self.widget.Tag = self:GetDeepChild(self.root, "Tag")
  if LuaInterface and LuaInterface:isdebug() then
    getglobal("LoadLoopFrameTag"):SetText("RoomMatchNewView")
  else
    getglobal("LoadLoopFrameTag"):SetText("")
  end
end

function RoomMatchNewView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function RoomMatchNewView:ShowType(showType)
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

function RoomMatchNewView:OnUpdateTxt(time)
  self.widget.Txt:SetText(GetS(26004) .. string.format("(%dS)", math.floor(time)))
  local angle = self.widget.Tex:GetAngle()
  angle = angle + 10
  if 360 < angle then
    angle = 0
  end
  self.widget.Tex:SetAngle(angle)
end
