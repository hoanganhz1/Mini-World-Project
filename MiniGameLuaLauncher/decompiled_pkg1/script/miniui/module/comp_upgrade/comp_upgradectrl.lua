local Comp_upgradeCtrl = Class("Comp_upgradeCtrl", ClassList.UIBaseCtrl)

function Comp_upgradeCtrl:Create(param)
  return ClassList.Comp_upgradeCtrl.new(param)
end

function Comp_upgradeCtrl:Init(param)
  self.super:Init(param)
end

function Comp_upgradeCtrl:Start()
  self.super:Start()
  self.view:InitView()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dragBtn, UIEventType_TouchEnd, function(obj, context)
    if self.DragBtnOnGragEnd then
      self:DragBtnOnGragEnd(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dragBtn, UIEventType_TouchBegin, function(obj, context)
    if self.DragBtnOnGragBegin then
      self:DragBtnOnGragBegin(obj, context)
    end
  end)
end

function Comp_upgradeCtrl:Refresh()
  self.super:Refresh()
  self.view.root:setClickPass(true)
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local cfg = GetInst("BPMissionCfg")
  local beforeLevel = BPDataMgr:GetBPPlayerCurLevel()
  local upgradeLevel = cfg:GetMissionCanUpGradeLevel()
  local rewardData = BPDataMgr:GetBPConfRewardBySeasonId_New()
  rewardData = rewardData or BPDataMgr:GetBPConfRewardBySeasonId()
  standReportEvent("55", "NEW_BP_UPGRADE_POPUP", "-", "view", {standby1 = upgradeLevel})
  local iconList = {
    self.view.widgets.loader_icon01,
    self.view.widgets.loader_icon02,
    self.view.widgets.loader_icon03,
    self.view.widgets.loader_icon04,
    self.view.widgets.loader_icon05
  }
  self.view.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/img_Cardupgrade_bg.png")
  local cnt = 1
  for i = upgradeLevel, beforeLevel, -1 do
    if rewardData[i] then
      for j = 1, 3 do
        local data = rewardData[i].FreeReward
        data = data or rewardData[i].LevelReward
        if data and data[j] and cnt <= 5 then
          local tex = MiniuiGetItemIconTexture(data[j].ItemId)
          iconList[cnt]:setTexture(tex)
          cnt = cnt + 1
        end
      end
    end
  end
  for i = cnt, 5 do
    iconList[cnt]:setVisible(false)
    self.view.root:getChild("img_iconbg0" .. i):setVisible(false)
  end
  threadpool:work(function()
    threadpool:wait(5)
    GetInst("MiniUIManager"):CloseUI("Comp_upgradeAutoGen")
  end)
  self.view.widgets.title_info01:setText(tostring(upgradeLevel))
  self.view.widgets.title_info02:setText(GetS(70462, upgradeLevel))
  if get_game_lang() == 3 or get_game_lang() == 4 or get_game_lang() == 5 then
    self.view.widgets.title_info02:setFontSize(28)
  elseif get_game_lang() == 11 then
    self.view.widgets.title_info02:setFontSize(14)
  elseif get_game_lang() == 2 then
    self.view.widgets.title_info02:setFontSize(22)
  end
  if get_game_lang() == 4 then
    self.view.widgets.title_info03:setFontSize(12)
  end
end

function Comp_upgradeCtrl:Reset()
  self.super:Reset()
end

function Comp_upgradeCtrl:FGUIHandleEvent(eventName)
end

function Comp_upgradeCtrl:N18Click()
  local cfg = GetInst("BPMissionCfg")
  local upgradeLevel = cfg:GetMissionCanUpGradeLevel()
  standReportEvent("55", "NEW_BP_UPGRADE_POPUP", "GoButton", "click", {standby1 = upgradeLevel})
  GetInst("MiniUIManager"):CloseUI("Comp_upgradeAutoGen")
  threadpool:work(function()
    JumpToBattlePass(true)
  end)
end

function Comp_upgradeCtrl:DragBtnOnGragEnd(obj, context)
  if not self.startY then
    return
  end
  if context:getInput():getY() - self.startY < -20 then
    GetInst("MiniUIManager"):CloseUI("Comp_upgradeAutoGen")
  end
end

function Comp_upgradeCtrl:DragBtnOnGragBegin(obj, context)
  self.startY = context:getInput():getY()
end
