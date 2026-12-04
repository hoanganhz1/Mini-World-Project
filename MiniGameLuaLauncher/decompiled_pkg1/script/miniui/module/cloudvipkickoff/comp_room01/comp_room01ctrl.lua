local Comp_room01Ctrl = Class("Comp_room01Ctrl", ClassList.UIBaseCtrl)

function Comp_room01Ctrl:Create(param)
  return ClassList.Comp_room01Ctrl.new(param)
end

function Comp_room01Ctrl:Init(param)
  self.super:Init(param)
end

function Comp_room01Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Comp_room01Ctrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  local data = self.model:GetIncomingParam()
  local uin = data.uin
  local userinfo = {}
  for _, v in pairs(RoomInteractiveData.m_BriefInfos) do
    if v.uin == uin then
      userinfo.name = v.nickname
      userinfo.uin = v.uin
      userinfo.model = v.model
      userinfo.skin = v.accountSkinID
      userinfo.frameid = v.frameid
      local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(v.customjson)
      userinfo.hasAvatar = isHeadAvt
      break
    end
  end
  self.view.widgets.title_info04:setText(userinfo.name)
  HeadCtrl:SetPlayerHeadIcoByUin(self.view.widgets.comp_headHeadicon, userinfo.uin, userinfo.model, userinfo.skin, userinfo.hasAvatar)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.view.widgets.comp_headHeadframe, userinfo.frameid)
  local restTimes = GetInst("CloudVipKickoffDataMgr").serverData.left_times
  self.view.widgets.title_info03:setText(GetS(500306, restTimes))
end

function Comp_room01Ctrl:Reset()
  self.super:Reset()
end

function Comp_room01Ctrl:FGUIHandleEvent(eventName)
end

function Comp_room01Ctrl:FrameCloseButtonClick()
  GetInst("MiniUIManager"):CloseUI("Comp_room01AutoGen")
end

function Comp_room01Ctrl:Btn_BBClick()
  self:FrameCloseButtonClick()
end

function Comp_room01Ctrl:Btn_BYClick()
  threadpool:work(function()
    local instance = GetInst("CloudVipKickoffDataMgr")
    local data = self.model:GetIncomingParam()
    local code = instance:CanVote(data.uin)
    if code == instance.resultCode.OK then
      instance:RequestStartVote(data.uin)
    elseif code == instance.resultCode.NOT_VIP then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/MINI_Membership_privileges"
      })
      GetInst("MiniUIManager"):OpenUI("Comp_room02", "miniui/miniworld/MINI_Membership_privileges", "Comp_room02AutoGen")
    elseif code == instance.resultCode.TIMES_LIMIT then
      ShowGameTipsWithoutFilter(GetS(500304))
    elseif code == instance.resultCode.VOTE_START then
      ShowGameTipsWithoutFilter(GetS(500303))
    elseif code == instance.resultCode.NUM_LIMIT then
      ShowGameTipsWithoutFilter(GetS(500302))
    elseif code == instance.resultCode.CD_LIMIT then
      ShowGameTipsWithoutFilter(GetS(500305))
    elseif code == instance.resultCode.LEAVE then
      local ctrl = self.view.root:getController("c1")
      ctrl:setSelectedIndex(1)
      return
    end
    GetInst("MiniUIManager"):CloseUI("Comp_room01AutoGen")
  end)
end
