local main_inviteCtrl = Class("main_inviteCtrl", ClassList.UIBaseCtrl)

function main_inviteCtrl:Create(param)
  return ClassList.main_inviteCtrl.new(param)
end

function main_inviteCtrl:Init(param)
  self.super:Init(param)
end

function main_inviteCtrl:Start()
  self.super:Start()
  self.view:InitView()
  standReportEvent("1003", "INVITE_JOIN_ROOM", "", "view")
  self.view.widgets.btn_cancel:getChild("title"):setText(GetS(190006, 10))
end

function main_inviteCtrl:UpdateView()
  g_PopUpsData.curIndex = g_PopUpsData.curIndex + 1
  local msgInfo = g_PopUpsData.msg[g_PopUpsData.curIndex]
  if not msgInfo or not next(msgInfo) then
    return
  end
  local data = msgInfo.data
  self.view.root:getChild("r_title_invite"):setText(data.InviterName .. GetS(1323, data.RoomName))
  self.view.root:getChild("r_title_noshow"):setText(GetS(190010))
end

function main_inviteCtrl:Btn_nameClick()
  local msgInfo = g_PopUpsData.msg[g_PopUpsData.curIndex]
  local data = msgInfo.data
  threadpool:work(function()
    local fridData = GetFriendDataByUin(data.uin, true)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/userInfoInteract"
    })
    GetInst("MiniUIManager"):OpenUI("main_userinfocard", "miniui/miniworld/userInfoInteract", "main_userinfocardAutoGen", fridData)
  end)
end

function main_inviteCtrl:Refresh()
  if not self.schedulerKey then
    self.view.widgets.btn_cancel:getChild("title"):setText(GetS(190006, 10))
    self.cnt = 10
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:Update()
    end, 1, -1, 0, false)
  end
  self.super:Refresh()
  self:UpdateView()
  self.view.root:setClickPass(true)
end

function main_inviteCtrl:Update()
  self.cnt = self.cnt or 10
  if self.cnt == 0 then
    if g_PopUpsData.curIndex == #g_PopUpsData.msg then
      g_PopUpsData.curIndex = 0
      g_PopUpsData.msg = {}
      GetInst("MiniUIManager"):CloseUI("main_inviteAutoGen")
      return
    else
      self:UpdateView()
      self.cnt = 10
      self.view.widgets.btn_cancel:getChild("title"):setText(GetS(190006, self.cnt))
    end
  else
    self.cnt = self.cnt - 1
    self.view.widgets.btn_cancel:getChild("title"):setText(GetS(190006, self.cnt))
  end
end

function main_inviteCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function main_inviteCtrl:FGUIHandleEvent(eventName)
end

function main_inviteCtrl:Btn_agreeClick()
  standReportEvent("1003", "CONFIRM_JOIN_ROOM", "", "view")
  MessageBox(5, GetS(190008), function(btn)
    if btn == "left" then
      if ClientCurGame and ClientCurGame:isInGame() then
        EnterMainMenuInfo.JoinQuickupRent = {}
        
        function EnterMainMenuInfo.JoinQuickupRent.func()
          GamePopUpsFrameOkBtn_OnClick()
        end
        
        HideUI2GoMainMenu()
        GetClientInfo():gotoGame("MainMenuStage")
        standReportEvent("1003", "CONFIRM_JOIN_ROOM", "Accept", "click")
        return true
      end
    else
      standReportEvent("1003", "CONFIRM_JOIN_ROOM", "Close", "click")
    end
  end)
end

function main_inviteCtrl:Checkbox01Click()
  setkv("in_game_invite_notice", os.time())
  standReportEvent("1003", "INVITE_JOIN_ROOM", "Mute", "click")
end

function main_inviteCtrl:Btn_cancelClick()
  standReportEvent("1003", "INVITE_JOIN_ROOM", "Refuse", "click")
  if g_PopUpsData.curIndex == #g_PopUpsData.msg then
    g_PopUpsData.curIndex = 0
    g_PopUpsData.msg = {}
    GetInst("MiniUIManager"):CloseUI("main_inviteAutoGen")
    return
  end
  self.cnt = 10
  self:UpdateView()
end
