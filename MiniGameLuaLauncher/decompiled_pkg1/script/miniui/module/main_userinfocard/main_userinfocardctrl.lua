local main_userinfocardCtrl = Class("main_userinfocardCtrl", ClassList.UIBaseCtrl)

function main_userinfocardCtrl:Create(param)
  return ClassList.main_userinfocardCtrl.new(param)
end

function main_userinfocardCtrl:Init(param)
  print("universe main_userinfocardCtrl")
  self.super:Init(param)
end

function main_userinfocardCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_userinfocardCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self.view:ShowUserInfo(param)
  standReportEvent("59", "USER_INFO_CARD", "-", "view")
end

function main_userinfocardCtrl:Reset()
  self.super:Reset()
end

function main_userinfocardCtrl:FGUIHandleEvent(eventName)
end

function main_userinfocardCtrl:Btn_maskClick()
  RoomUIPlayerHeadHL(nil, false)
  GetInst("MiniUIManager"):CloseUI("main_userinfocardAutoGen")
end

function main_userinfocardCtrl:Btn1Click()
  local param = self.model:GetIncomingParam()
  if param and param.uin then
    GetInst("MiniUIManager"):CloseUI("main_userinfocardAutoGen")
    SearchPlayerByUin(param.uin)
    standReportEvent("59", "USER_INFO_CARD", "Homepage", "click")
  end
end

function main_userinfocardCtrl:Btn2Click()
  local param = self.model:GetIncomingParam()
  if param and param.uin and IsMyFriend(param.uin) then
    self:Btn_ChatClick()
    standReportEvent("59", "USER_INFO_CARD", "PrivateChat", "click")
  else
    self:Btn_AddfriendClick()
  end
  GetInst("MiniUIManager"):CloseUI("main_userinfocardAutoGen")
end

function main_userinfocardCtrl:Btn_AddfriendClick()
  local param = self.model:GetIncomingParam()
  if param and param.uin then
    SetStatisticIdAndSrc(59, FriendMgr.DlgType_RecentPlaymate)
    PEC_AddFriendBtn_OnClcik(param.uin)
  end
end

function main_userinfocardCtrl:Btn_ChatClick()
  local param = self.model:GetIncomingParam()
  if param and param.uin then
    FriendChat_OpenFrame(1100)
    for i = 1, #friendservice.myfriends do
      local fridData = friendservice.myfriends[i]
      if fridData.uin == param.uin then
        threadpool:work(function()
          if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() and GetInst("MiniUIManager"):GetCtrl("SocialHall") then
            GetInst("MiniUIManager"):GetCtrl("SocialHall"):FastEnterFriendChat(fridData.uin)
          else
            FriendChat_EnterChat(fridData)
          end
        end)
        break
      end
    end
    self:SetFrameLevel()
  end
end

function main_userinfocardCtrl:SetFrameLevel()
  local needSortLevel = {
    [1] = {
      "CreateRoomInviteFriend"
    },
    [2] = {
      "NewCreateRoomAutoGen"
    }
  }
  if IsUIFrameShown("FriendChatFrame") then
    local PlayerExhibitionCenter = getglobal("FriendChatFrame")
    local playerCenterLevel = PlayerExhibitionCenter:GetFrameLevel()
    local MiniUiManager = GetInst("MiniUIManager")
    for level, frameNames in pairs(needSortLevel) do
      for _, frameName in ipairs(frameNames) do
        if string.endswith(frameName, "AutoGen") then
          local code = MiniUiManager:GetUI(frameName)
          if code then
            code.ctrl.view.root:SetFrameLevel(playerCenterLevel - level)
          end
        elseif IsUIFrameShown(frameName) then
          getglobal(frameName):SetFrameLevel(playerCenterLevel - level)
        end
      end
    end
  end
end
