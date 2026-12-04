local main_addfriendCtrl = Class("main_addfriendCtrl", ClassList.UIBaseCtrl)

function main_addfriendCtrl:Create(param)
  return ClassList.main_addfriendCtrl.new(param)
end

function main_addfriendCtrl:Init(param)
  self.super:Init(param)
  self.define.showTime = 15
end

function main_addfriendCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_addfriendCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self:ShowInfo(param)
  self.view.root:setClickPass(true)
end

function main_addfriendCtrl:Reset()
  self.super:Reset()
  self:KillThread()
  RemoveAskAddFriendPop()
end

function main_addfriendCtrl:FGUIHandleEvent(eventName)
end

function main_addfriendCtrl:Btn_agreeClick()
  if self.view:GetCheckState() then
    setkv("noShowAddFriendFrameDate", os.date("*t", getServerTime()))
  end
  GetInst("MiniUIManager"):CloseUI("main_addfriendAutoGen")
  local param = self.model:GetIncomingParam()
  local fridData
  for _, value in pairs(friendservice.askingAddFriendUsers) do
    if value.uin == param.uin then
      fridData = value
      break
    end
  end
  if fridData then
    local targetUin = fridData.uin or 0
    
    local function doAgreeFriendCallback()
      local usingNewVersion = friendservice.UserVersionList[targetUin] == 2
      if usingNewVersion and IsOpenGotoNewVersionGame() then
        MessageBox(60, GetS(110111), function(btn)
          if btn == "right" then
            GotoDownloadNewVersionGame(7)
          end
        end)
      else
        ReqAgreeAddFriend(targetUin, function()
          standReportEvent("1003", "ADD_FRIENDS", "Accept", "friend_accept", {
            object_uin = targetUin,
            cid = G_GetFromMapid(),
            game_session_id = get_game_session_id() or "nil",
            standby1 = 1
          })
        end)
      end
    end
    
    if not IsOpenGotoNewVersionGame() or friendservice.UserVersionList[targetUin] then
      doAgreeFriendCallback()
    else
      ReqPlayerDatas({targetUin}, doAgreeFriendCallback, {targetUin}, {usecache = false})
    end
  end
  standReportEvent("1003", "ADD_FRIENDS", "Accept", "click")
end

function main_addfriendCtrl:Btn_ignoreClick()
  if self.view:GetCheckState() then
    setkv("noShowAddFriendFrameDate", os.date("*t", getServerTime()))
  end
  GetInst("MiniUIManager"):CloseUI("main_addfriendAutoGen")
  standReportEvent("1003", "ADD_FRIENDS", "Refuse", "click")
end

function main_addfriendCtrl:Btn_checkClick()
  standReportEvent("1003", "ADD_FRIENDS", "Mute", "click")
end

function main_addfriendCtrl:KillThread()
  if self.showTimeThread then
    threadpool:kick(self.showTimeThread)
    self.showTimeThread = nil
  end
end

function main_addfriendCtrl:ShowInfo(data)
  if data == nil then
    return
  end
  self.view:SetCheckState(false)
  self.view:ShowAskaddfriendText(data.name, data.uin)
  local curTime = AccountManager:getSvrTime() + self.define.showTime
  local leftTime = 0
  
  local function func()
    leftTime = curTime - AccountManager:getSvrTime()
    self.view:ShowIgnoreText(leftTime)
    if leftTime <= 0 then
      if self.view:GetCheckState() then
        setkv("noShowAddFriendFrameDate", os.date("*t", getServerTime()))
      end
      GetInst("MiniUIManager"):CloseUI("main_addfriendAutoGen")
    end
  end
  
  self.showTimeThread = threadpool:timer(self.define.showTime + 1, 1, func, nil)
end
