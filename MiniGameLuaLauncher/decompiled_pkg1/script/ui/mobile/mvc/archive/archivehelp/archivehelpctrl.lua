local ArchiveHelpCtrl = Class("ArchiveHelpCtrl", ClassList.UIBaseCtrl)

function ArchiveHelpCtrl:Create(param)
  return ClassList.ArchiveHelpCtrl.new(param)
end

function ArchiveHelpCtrl:Init(param)
  self.enableEscapeClose = true
end

function ArchiveHelpCtrl:Start()
end

function ArchiveHelpCtrl:Refresh()
  self.view.Content:SetText(GetS(32007, GetHomeChestAwardArchiveNum(), GetDeveloperDeltaArchiveNum(), GetBoughtArchiveNum()), 67, 80, 82)
  self.view.btnJumpDevelopers:Hide()
end

function ArchiveHelpCtrl:Reset()
end

function ArchiveHelpCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ArchiveHelpCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ArchiveHelpCtrl:JumpHomeChest_OnClick()
  self:CloseBtn_OnClick()
  if isEnableNewLobby and isEnableNewLobby() and IsLobbyShown() then
    g_lobbyOpenHomeChest = true
    local lobbyCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
    g_lobbyShowParam.EnterWorldId = lobbyCtrl:GetCurSelectId()
    g_lobbyShowParam.MainFilter = lobbyCtrl:CurMainFilterType()
    g_lobbyShowParam.SubFilter = lobbyCtrl:CurSubType()
  end
  JumpToHomeChest()
end

function ArchiveHelpCtrl:JumpDevelopers_OnClick()
  self:CloseBtn_OnClick()
  if if_open_creator_creator_remind() then
    OpenDeveloperLink()
  end
end

function ArchiveHelpCtrl:JumpBuyArchive_OnClick()
  if IsNoArchiveLimitUser() then
    return
  end
  if IsNoArchiveLimitApiId() then
    return
  end
  if GetBoughtArchiveNum() >= GetBuyArchiveNumLimit() then
    ShowGameTips(GetS(32018), 3)
    return
  end
  self:CloseBtn_OnClick()
  g_RememberOperateBeforeBuyArchive = nil
  GetInst("UIManager"):Open("ArchiveBuy")
end
