local Comp_chat02Ctrl = Class("Comp_chat02Ctrl", ClassList.UIBaseCtrl)

function Comp_chat02Ctrl:Create(param)
  return ClassList.Comp_chat02Ctrl.new(param)
end

function Comp_chat02Ctrl:Init(param)
  self.super:Init(param)
end

function Comp_chat02Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Comp_chat02Ctrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameLevel(1005)
  self.view.root:setClickPass(true)
  local param = self.model:GetIncomingParam()
  local kickInfo, startInfo = GetInst("CloudVipKickoffDataMgr"):GetBirefInfo(param.kickUin), GetInst("CloudVipKickoffDataMgr"):GetBirefInfo(param.startVoteUin)
  if not kickInfo or not startInfo then
    GetInst("MiniUIManager"):CloseUI("Comp_chat02AutoGen")
    return
  end
  self.view.widgets.title_info03:setText(kickInfo.nickname)
  local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(kickInfo.customjson)
  HeadCtrl:SetPlayerHeadIcoByUin(self.view.widgets.frame_headHeadicon, kickInfo.uin, kickInfo.model, kickInfo.accountSkinID, isHeadAvt)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.view.widgets.frame_headHeadframe, kickInfo.frameid)
  self.view.widgets.title_info01:setText(GetS(500307, startInfo.nickname))
  if not self.timeKey then
    self.cnt = GetInst("CloudVipKickoffDataMgr").countDownTime
    self.timeKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:Update()
    end, 1, -1, 0, false)
  end
  self:Update()
end

function Comp_chat02Ctrl:Update()
  local instance = GetInst("CloudVipKickoffDataMgr")
  local restTime = instance.restTime or 1
  if restTime <= 0 then
    GetInst("MiniUIManager"):CloseUI("Comp_chat02AutoGen")
    return
  end
  self.view.widgets.title_info02:setText(GetS(500308, restTime))
end

function Comp_chat02Ctrl:Reset()
  self.super:Reset()
  if self.timeKey then
    GetInst("MiniUIScheduler"):unreg(self.timeKey)
    self.timeKey = nil
  end
end

function Comp_chat02Ctrl:FGUIHandleEvent(eventName)
end

function Comp_chat02Ctrl:Btn_sbClick()
  GetInst("CloudVipKickoffDataMgr"):RequestVote(0)
  GetInst("MiniUIManager"):CloseUI("Comp_chat02AutoGen")
end

function Comp_chat02Ctrl:Btn_syClick()
  GetInst("CloudVipKickoffDataMgr"):RequestVote(1)
  GetInst("MiniUIManager"):CloseUI("Comp_chat02AutoGen")
end
