local ComeBackFrameView = Class("ComeBackFrameView", ClassList.UIBaseView)

function ComeBackFrameView:Create(param)
  return ClassList.ComeBackFrameView.new(param)
end

function ComeBackFrameView:Init(param)
  self.ComeBackFrame = getglobal("ComeBackFrame")
  self.EnterRoomBtn = self:GetChild("EnterRoomBtn", ComeBackFrame)
  local mail = comeback_config.mail
  if mail then
    for i = 1, #mail do
      local icon = self:GetChild("Item" .. i, self.ComeBackFram)
      SetItemIcon(icon, mail[i].itemId)
    end
  end
  local leavedays = GetInst("ComeBackSysConfig"):GetCfgByKey("leavedays") or 0
  leavedays = math.floor(leavedays / 86400)
  self.ComeBackFrameText = getglobal("ComeBackFrameText")
  self.ComeBackFrameText:SetText(GetS(35880, leavedays))
end

function ComeBackFrameView:GetEnterRoomBtn()
  return self.EnterRoomBtn
end
