local activity_douluo_togetherCtrl = Class("activity_douluo_togetherCtrl", ClassList.UIBaseCtrl)

function activity_douluo_togetherCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function activity_douluo_togetherCtrl:Create(param)
  return ClassList.activity_douluo_togetherCtrl.new(param)
end

function activity_douluo_togetherCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_togetherCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_togetherCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  if param.isFull then
    self.view.widgets.confirmBtn:setTitle(GetS(103341))
    standReportEvent("9814", "MINI_DOULUO_HOMEPAGE", "DrawButton", "view")
  else
    self.view.widgets.confirmBtn:setTitle(GetS(103340))
  end
  local itemId = GetInst("ActivityDouluoManager"):GetCurrencyItemId()
  local tex = MiniuiGetItemIconTexture(itemId)
  if tex then
    self.view.widgets.priceLoader:setTexture(tex)
  end
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local num = config_parse.team_rewards.rewards[1].num
  self.view.widgets.count:setText("X" .. tostring(num))
end

function activity_douluo_togetherCtrl:Reset()
  self.super:Reset()
end

function activity_douluo_togetherCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_togetherCtrl:ReqPickRewardsCallback(msg)
  local itemId = GetInst("ActivityDouluoManager"):GetCurrencyItemId()
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  local num = config_parse.team_rewards.rewards[1].num
  GetInst("ActivityDouluoManager"):OpenGetUI(itemId, num)
  if GetInst("MiniUIManager"):GetCtrl("activity_douluo_main") then
    GetInst("MiniUIManager"):GetCtrl("activity_douluo_main"):RefreshMainView(msg)
  end
  self:closeView()
end

function activity_douluo_togetherCtrl:closeView()
  GetInst("MiniUIManager"):CloseUI("activity_douluo_togetherAutoGen", true)
end

function activity_douluo_togetherCtrl:FrameClosebtnClick(obj, context)
  self:closeView()
end

function activity_douluo_togetherCtrl:ConfirmBtnClick(obj, context)
  local param = self.model:GetIncomingParam()
  if param.isFull then
    local pick_type = 3
    GetInst("ActivityDouluoService"):ReqPickRewards(pick_type, self:handler(self, self.ReqPickRewardsCallback))
    standReportEvent("9814", "MINI_DOULUO_HOMEPAGE", "DrawButton", "click")
  else
    GetInst("ActivityDouluoManager"):OpenTeam()
    self:closeView()
  end
end
