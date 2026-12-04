local PackingCMCreateView = Class("PackingCMCreateView", ClassList.UIBaseView)

function PackingCMCreateView:Create(param)
  return ClassList.PackingCMCreateView.new(param)
end

function PackingCMCreateView:Init()
  print("PackingCMCreateView:Init:")
  self.nameEditBox = getglobal("PackingCMCreateNameEdit")
  self.descEditBox = getglobal("PackingCMCreateDescEdit")
end

function PackingCMCreateView:Reset()
  print("PackingCMCreateView:Reset:")
  self.nameEditBox:Clear()
  self.descEditBox:Clear()
end

function PackingCMCreateView:GetName()
  print("PackingCMAjustView:GetName:")
  return self.nameEditBox:GetText()
end

function PackingCMCreateView:SetName(name)
  print("PackingCMAjustView:SetName:")
  self.nameEditBox:SetText(name)
end

function PackingCMCreateView:GetDesc()
  print("PackingCMAjustView:GetDesc:")
  return self.descEditBox:GetText()
end

function PackingCMCreateView:SetDesc(desc)
  print("PackingCMAjustView:SetDesc:")
  self.descEditBox:SetText(desc)
end
