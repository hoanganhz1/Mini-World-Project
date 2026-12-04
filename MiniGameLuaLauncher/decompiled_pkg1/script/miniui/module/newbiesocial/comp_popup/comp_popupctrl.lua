local Comp_PopupCtrl = Class("Comp_PopupCtrl", ClassList.UIBaseCtrl)

function Comp_PopupCtrl:Create(param)
  return ClassList.Comp_PopupCtrl.new(param)
end

function Comp_PopupCtrl:Init(param)
  self.super:Init(param)
end

function Comp_PopupCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Comp_PopupCtrl:Refresh()
  self.super:Refresh()
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(10)
  local data = self.model:GetIncomingParam()
  self.view.widgets.title_info01:setText(data.title1)
  self.view.widgets.title_info02:setText(data.title2)
  self.view.widgets.title_info04:setText(data.title4)
  HeadCtrl:SetPlayerHeadByUin(self.view.widgets.loader_head, data.uin, data.playerProfile.Model, data.playerProfile.SkinID)
  local frameFile = PEC_GetHeadFrameName(data.playerProfile.head_id)
  self.view.widgets.loader_frame:setIcon(frameFile)
  self.view.root:setClickPass(true)
  if not self.schedulerKey then
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self.cnt = self.cnt - 1
      if self.cnt < 0 then
        GetInst("MiniUIManager"):CloseUI("Comp_PopupAutoGen")
        return
      end
      self:UpdateTime()
    end, 1, nil, 0, false)
  end
  self.cnt = 10
  self:UpdateTime()
  standReportEvent("9932", "NEWUSER_SOCIAL", "", "view", self:GetStandby())
  local ins = GetInst("NewbieSocialDataMgr")
  local hit2 = ins:AB_Test_Hit("exp_growth_new_user_match_02", ins.data.abTestCfg)
  if hit2 then
    self.view.widgets.title_info01:setText(GetS(500086))
    self.view.widgets.loader_new:setURL("ui://c_Novicesocial/img_excellent")
  end
end

function Comp_PopupCtrl:UpdateTime()
  self.view.widgets.btn_middle_blue:getChild("title"):setText(string.format("%s(%d)", GetS(500088), self.cnt))
end

function Comp_PopupCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function Comp_PopupCtrl:FGUIHandleEvent(eventName)
end

function Comp_PopupCtrl:Btn_middle_blueClick()
  GetInst("MiniUIManager"):CloseUI("Comp_PopupAutoGen")
  standReportEvent("9932", "NEWUSER_SOCIAL", "NSReject", "click", self:GetStandby())
end

function Comp_PopupCtrl:Btn_middle_yellowClick()
  local data = self.model:GetIncomingParam()
  if data.confirmFunc then
    data.confirmFunc()
  end
  GetInst("MiniUIManager"):CloseUI("Comp_PopupAutoGen")
  standReportEvent("9932", "NEWUSER_SOCIAL", "NSPlaytogether", "click", self:GetStandby())
end

function Comp_PopupCtrl:GetStandby()
  local t = {}
  t.standby1 = getkv("newbiesocialpoptimes") - 1
  return t
end
