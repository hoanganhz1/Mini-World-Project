local NewBPSeasonShowCtrl = Class("NewBPSeasonShowCtrl", ClassList.UIBaseCtrl)

function NewBPSeasonShowCtrl:Create(param)
  return ClassList.NewBPSeasonShowCtrl.new(param)
end

function NewBPSeasonShowCtrl:Init(param)
end

function NewBPSeasonShowCtrl:Start()
end

function NewBPSeasonShowCtrl:Refresh()
  self.define.ShowSkinSetting = {
    actorScale = 0.75,
    actorAnim = 100108,
    actorEffect = 1038,
    soundPath = "sounds/skin/%s.ogg",
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.view:Refresh()
  self.view:GetActorPanel():Hide()
  self.view:SetBkg(1)
  self.model:SetShowStep(2)
  self:SetViewByStep()
  self:StartTimer(10)
  self.enableEscapeClose = true
  self:AddEventListener()
end

function NewBPSeasonShowCtrl:Reset()
  self.model:Reset()
  GetInst("UIManager"):GetCtrl("NewBattlePass"):StopRoleSkinSound()
  if GetNewBpABResult() then
    GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl"):StopRoleSkinSound()
  end
  self:RemoveEventListener()
end

function NewBPSeasonShowCtrl:StartTimer(interval)
  threadpool:work(function()
    while true do
      local code = threadpool:wait("BPShow", interval)
      if code == ErrorCode.TIMEOUT then
        self:UpdateBPSeasonShowUI()
        break
      end
    end
  end)
end

function NewBPSeasonShowCtrl:CloseBPSeasonShow()
  if threadpool:waitting("BPShow") then
    threadpool:notify("BPShow", ErrorCode.TIMEOUT)
  end
end

function NewBPSeasonShowCtrl:UpdateBPSeasonShowUI()
  local step = self.model:GetShowStep()
  self.model:SetShowStep(step + 1)
  self:SetViewByStep()
end

function NewBPSeasonShowCtrl:SetViewByStep()
  local step = self.model:GetShowStep()
  if step == 1 then
    self.view:SetBkg(1)
    self.view:SetActorVisible(false)
    self.view:SetActorVisible_Right(false)
    self.view:GetActorPanel():Hide()
  end
  if step == 2 then
    self.view:SetBkg(2)
    self.view:SetActorVisible(true)
    self.view:SetActorVisible_Right(true)
    self.view:GetActorPanel():Show()
    self:StartTimer(3600)
  end
  if step == 3 then
    self.view:SetActorVisible(false)
    self.view:SetActorVisible_Right(false)
    GetInst("UIManager"):Close(self.define.uiName)
    JumpToBattlePass()
  end
end

function NewBPSeasonShowCtrl:RotateBtnMouseDown()
  local angle = self.view:GetActorPanelView():getRotateAngle()
  self.model:SetActorViewAngle(angle)
end

function NewBPSeasonShowCtrl:RotateBtnMouseMove()
  local ActorPanelView = self.view:GetActorPanelView()
  local posX = ActorPanelView:getActorPosX()
  local posY = ActorPanelView:getActorPosY()
  local def = self.define.ShowSkinSetting
  if arg1 > posX - def.actorComparePos1 and arg1 < posX + def.actorComparePos1 and arg2 > posY - def.actorComparePos2 and arg2 < posY + def.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > def.actorCompareAngle then
      angle = angle - def.actorCompareAngle
    end
    if angle < -def.actorCompareAngle then
      angle = angle + def.actorCompareAngle
    end
    angle = angle + self.model:GetActorViewAngle()
    ActorPanelView:setRotateAngle(angle)
  end
end

function NewBPSeasonShowCtrl:RotateBtnMouseDown_Right()
  local angle = self.view:GetActorPanelView_Right():getRotateAngle()
  self.model:SetActorViewAngle_Right(angle)
end

function NewBPSeasonShowCtrl:RotateBtnMouseMove_Right()
  local ActorPanelView = self.view:GetActorPanelView_Right()
  local posX = ActorPanelView:getActorPosX()
  local posY = ActorPanelView:getActorPosY()
  local def = self.define.ShowSkinSetting
  if arg1 > posX - def.actorComparePos1 and arg1 < posX + def.actorComparePos1 and arg2 > posY - def.actorComparePos2 and arg2 < posY + def.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > def.actorCompareAngle then
      angle = angle - def.actorCompareAngle
    end
    if angle < -def.actorCompareAngle then
      angle = angle + def.actorCompareAngle
    end
    angle = angle + self.model:GetActorViewAngle_Right()
    ActorPanelView:setRotateAngle(angle)
  end
end

function NewBPSeasonShowCtrl:AddEventListener()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.BattlePass_OnImgDownLoaded, self.OnImgDownLoad, self)
end

function NewBPSeasonShowCtrl:RemoveEventListener()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.BattlePass_OnImgDownLoaded, self.OnImgDownLoad, self)
end

function NewBPSeasonShowCtrl:OnImgDownLoad()
  self.view:onRefreshBg()
end
