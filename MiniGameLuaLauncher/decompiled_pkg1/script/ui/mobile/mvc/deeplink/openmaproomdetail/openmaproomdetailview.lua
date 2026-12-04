local OpenMapRoomDetailView = Class("OpenMapRoomDetailView", ClassList.UIBaseView)

function OpenMapRoomDetailView:Create(param)
  return ClassList.OpenMapRoomDetailView.new(param)
end

function OpenMapRoomDetailView:Init()
  self.funcBtn = getglobal("OpenMapRoomDetailFuncBtn")
  self.confirmFrame = getglobal("OpenMapRoomDetailConfirmFrame")
  self.confirmFuncBtn = getglobal("OpenMapRoomDetailConfirmFrameLeftBtn")
  self.desc = getglobal("OpenMapRoomDetailConfirmFrameDesc")
  self.tip = getglobal("OpenMapRoomDetailTip")
  local funcBtnName = self.funcBtn:GetName()
  getglobal(funcBtnName .. "Name1"):Hide()
  getglobal(funcBtnName .. "Name2"):Show()
  getglobal(funcBtnName .. "Name2"):SetText("\229\142\187\231\156\139\231\156\139")
  getglobal(funcBtnName .. "Name3"):Hide()
  getglobal(funcBtnName .. "Name2"):SetTextColor(51, 55, 55)
  getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg15")
  getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg15")
  getglobal(funcBtnName .. "Normal"):SetTextureTemplate("TemplateBkg2")
  getglobal(funcBtnName .. "PushedBG"):SetTextureTemplate("TemplateBkg2")
  getglobal(funcBtnName .. "ProgressBarBkg"):Hide()
  getglobal(funcBtnName .. "ProgressTex"):Hide()
  getglobal(funcBtnName .. "Size"):Hide()
end

function OpenMapRoomDetailView:setTipText(text)
  self.tip:SetText("\231\161\174\229\174\154\232\166\129\229\137\141\229\190\128\230\159\165\231\156\139" .. text .. "\229\144\151?")
end
