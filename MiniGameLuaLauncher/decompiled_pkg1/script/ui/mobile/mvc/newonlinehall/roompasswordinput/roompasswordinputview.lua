local RoomPassWordInputView = Class("RoomPassWordInputView", ClassList.UIBaseView)

function RoomPassWordInputView:Create(param)
  return ClassList.RoomPassWordInputView.new(param)
end

function RoomPassWordInputView:Init()
  self.widget = {}
  self.widget.editbox = self:GetDeepChild(self.root, "PasswordEdit")
  self.widget.title = self:GetDeepChild(self.root, "TitleFrameName")
  self.widget.CheckBtn = self:GetDeepChild(self.root, "CheckBtn")
  self.widget.CheckBtnName = self:GetChild("Name", self.widget.CheckBtn)
end

function RoomPassWordInputView:Reset()
  self.widget.editbox:Clear()
end

function RoomPassWordInputView:UpdateView()
  SetCurEditBox(self.widget.editbox:GetName())
  self.widget.title:SetText(GetS(581))
end

function RoomPassWordInputView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function RoomPassWordInputView:GetInputWord()
  return self.widget.editbox:GetText()
end

function RoomPassWordInputView:SetInputWord(str)
  return self.widget.editbox:SetText(str)
end

function RoomPassWordInputView:ReportEvent(oID, event)
  if self.define.ReportFunc then
    self.define.ReportFunc(oID, event)
  end
end

function RoomPassWordInputView:ShowCheckBtn(isShow, btnText)
  self.widget.CheckBtn:Show()
  self.widget.CheckBtnName:SetText(btnText)
end

function RoomPassWordInputView:SetCheckBtnState(isShow)
  local Tick = self:GetChild("Tick", self.widget.CheckBtn)
  if isShow then
    Tick:Show()
  else
    Tick:Hide()
  end
end

function RoomPassWordInputView:updateTitleAndDefaultText(title, defaultText)
  if title then
    self.widget.title:SetText(title)
  end
  if defaultText then
    self.widget.editbox:SetDefaultText(defaultText)
  end
end
