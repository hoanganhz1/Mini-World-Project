local Comp_Game01Ctrl = Class("Comp_Game01Ctrl", ClassList.UIBaseCtrl)

function Comp_Game01Ctrl:Create(param)
  return ClassList.Comp_Game01Ctrl.new(param)
end

function Comp_Game01Ctrl:Init(param)
  self.super:Init(param)
end

function Comp_Game01Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Comp_Game01Ctrl:Refresh()
  self.super:Refresh()
  self.view.root:setClickPass(true)
  local param = self.model:GetIncomingParam()
  local kickInfo, startInfo = GetInst("CloudVipKickoffDataMgr"):GetBirefInfo(param.kickUin), GetInst("CloudVipKickoffDataMgr"):GetBirefInfo(param.startVoteUin)
  if not kickInfo or not startInfo then
    GetInst("MiniUIManager"):CloseUI("Comp_Game01AutoGen")
    return
  end
  self.view.widgets.title_info01:setText(kickInfo.nickname)
  local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(kickInfo.customjson)
  HeadCtrl:SetPlayerHeadIcoByUin(self.view.widgets.frame_headHeadicon, kickInfo.uin, kickInfo.model, kickInfo.accountSkinID, isHeadAvt)
  HeadFrameCtrl:SetPlayerheadFrame_FGUI(self.view.widgets.frame_headHeadframe, kickInfo.frameid)
  self.view.widgets.title_info03:setText(GetS(500307, startInfo.nickname))
  if not self.timeKey then
    self.cnt = 30
    self.timeKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:Update()
    end, 1, -1, 0, false)
  end
  self:Update()
end

function Comp_Game01Ctrl:Update()
  if self.cnt == 0 then
    GetInst("MiniUIManager"):CloseUI("Comp_Game01AutoGen")
    return
  end
  self.view.widgets.title_info02:setText(self.cnt .. "\231\167\146")
  self.cnt = self.cnt - 1
end

function Comp_Game01Ctrl:Reset()
  self.super:Reset()
  if self.timeKey then
    GetInst("MiniUIScheduler"):unreg(self.timeKey)
    self.timeKey = nil
  end
end

function Comp_Game01Ctrl:FGUIHandleEvent(eventName)
end

function Comp_Game01Ctrl:Btn_sbClick()
  GetInst("CloudVipKickoffDataMgr"):RequestVote(0)
  GetInst("MiniUIManager"):CloseUI("Comp_Game01AutoGen")
end

function Comp_Game01Ctrl:Btn_syClick()
  GetInst("CloudVipKickoffDataMgr"):RequestVote(1)
  GetInst("MiniUIManager"):CloseUI("Comp_Game01AutoGen")
end
