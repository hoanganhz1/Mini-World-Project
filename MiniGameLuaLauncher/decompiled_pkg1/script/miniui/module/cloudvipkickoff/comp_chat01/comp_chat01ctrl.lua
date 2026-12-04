local Comp_chat01Ctrl = Class("Comp_chat01Ctrl", ClassList.UIBaseCtrl)

function Comp_chat01Ctrl:Create(param)
  return ClassList.Comp_chat01Ctrl.new(param)
end

function Comp_chat01Ctrl:Init(param)
  self.super:Init(param)
end

function Comp_chat01Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Comp_chat01Ctrl:Refresh()
  self.super:Refresh()
  self.view.root:setClickPass(true)
  self.view.root:SetFrameLevel(1005)
  local param = self.model:GetIncomingParam()
  local kickInfo, startInfo = GetInst("CloudVipKickoffDataMgr"):GetBirefInfo(param.kickUin), GetInst("CloudVipKickoffDataMgr"):GetBirefInfo(param.startVoteUin)
  self.kickInfo = kickInfo
  if not kickInfo or not startInfo then
    GetInst("MiniUIManager"):CloseUI("Comp_chat01AutoGen")
    return
  end
  self.view.widgets.title_info03:setText(kickInfo.nickname)
  local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(kickInfo.customjson)
  HeadCtrl:SetPlayerHeadIcoByUin(self.view.widgets.frame_headHeadicon, kickInfo.uin, kickInfo.model, kickInfo.accountSkinID, isHeadAvt)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.view.widgets.frame_headHeadframe, kickInfo.frameid)
  if not self.timeKey then
    self.cnt = param.voteResult and 3 or GetInst("CloudVipKickoffDataMgr").countDownTime
    self.timeKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:Update()
    end, 1, -1, 0, false)
  end
  self:Update()
end

function Comp_chat01Ctrl:Update()
  local instance = GetInst("CloudVipKickoffDataMgr")
  local param = self.model:GetIncomingParam()
  local restTime = self.cnt
  if restTime <= 0 then
    GetInst("MiniUIManager"):CloseUI("Comp_chat01AutoGen")
    return
  end
  if not param.voteResult then
    self.view.widgets.title_info02:setText(GetS(500308, restTime))
  else
    self.view.widgets.title_info02:setText("")
    self.view.widgets.title_info04:setText(GetS(500310, self.kickInfo.nickname, self.cnt))
  end
  self.cnt = self.cnt - 1
  self.view.widgets.title_info06:setText(instance:GetMinVoteNum())
  self.view.widgets.title_info08:setText(instance:GetCurVoteNum())
end

function Comp_chat01Ctrl:Reset()
  self.super:Reset()
  if self.timeKey then
    GetInst("MiniUIScheduler"):unreg(self.timeKey)
    self.timeKey = nil
  end
end

function Comp_chat01Ctrl:FGUIHandleEvent(eventName)
end
