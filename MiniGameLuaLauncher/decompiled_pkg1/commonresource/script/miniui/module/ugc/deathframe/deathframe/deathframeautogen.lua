local DeathFrameAutoGen = Class("DeathFrameAutoGen", ClassList.MiniUICommonNodeClass)
local DeathFrameCtrl, DeathFrameModel, DeathFrameView = GetInst("MiniUIManager"):GetMVC("DeathFrameAutoGen")

function DeathFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DeathFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function DeathFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function DeathFrameAutoGen:onHide()
  if self.ctrl.schId then
    GetInst("MiniUIScheduler"):unreg(self.ctrl.schId)
    self.ctrl.schId = nil
  end
  self.ctrl:Reset()
end

function DeathFrameAutoGen:onRemove()
  if self.ctrl.schId then
    GetInst("MiniUIScheduler"):unreg(self.ctrl.schId)
    self.ctrl.schId = nil
  end
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DeathFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameReviveBtn, UIEventType_Click, function(obj, context)
    if self.DeathFrameReviveBtnClick then
      self:DeathFrameReviveBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameContinueBtn, UIEventType_Click, function(obj, context)
    if self.DeathFrameContinueBtnClick then
      self:DeathFrameContinueBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameADFrameReward, UIEventType_Click, function(obj, context)
    if self.DeathFrameADFrameRewardClick then
      self:DeathFrameADFrameRewardClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameADFrameADContinueBox, UIEventType_Click, function(obj, context)
    if self.DeathFrameADFrameADContinueBoxClick then
      self:DeathFrameADFrameADContinueBoxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameADFrameADContinueBtn, UIEventType_Click, function(obj, context)
    if self.DeathFrameADFrameADContinueBtnClick then
      self:DeathFrameADFrameADContinueBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameNewADFrameADContinueBox, UIEventType_Click, function(obj, context)
    if self.DeathFrameNewADFrameADContinueBoxClick then
      self:DeathFrameNewADFrameADContinueBoxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameNewADFrameBoxBtn, UIEventType_Click, function(obj, context)
    if self.DeathFrameNewADFrameBoxBtnClick then
      self:DeathFrameNewADFrameBoxBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameNewADFrameGetRewardBtn, UIEventType_Click, function(obj, context)
    if self.DeathFrameNewADFrameGetRewardBtnClick then
      self:DeathFrameNewADFrameGetRewardBtnClick(obj, context)
    end
  end)
  if self.view.widgets.deathFrameOverSea2023ReviveAdBtn then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.deathFrameOverSea2023ReviveAdBtn, UIEventType_Click, function(obj, context)
      if self.DeathChooseFrameNewADContinueBtn_OnClick then
        self:DeathChooseFrameNewADContinueBtn_OnClick(obj, context)
      end
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_note, UIEventType_Click, function(obj, context)
    if self.view.widgets.starNoteFrame:isVisible() == true then
      self.view.widgets.starNoteFrame:setVisible(false)
    else
      self.view.widgets.starNoteFrame:setVisible(true)
      self:showStarNoteFrame(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_remove_punish, UIEventType_Click, function(obj, context)
    self:RemoveStarPunish(obj, context)
  end)
  self.LostFocus = SubscribeGameEvent(nil, GameEventType.LostFocus, function(context)
    if GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") and self.view.widgets.starNoteFrame:isVisible() == true then
      self.view.widgets.starNoteFrame:setVisible(false)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_bg, UIEventType_Click, function(obj, context)
    if GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") and self.view.widgets.starNoteFrame:isVisible() == true then
      self.view.widgets.starNoteFrame:setVisible(false)
    end
  end)
end

function DeathFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.deathFrameCause = self.root:getChild("m2_DeathFrameCause")
  self.widgets.deathFrameWarningTips = self.root:getChild("m2_DeathFrameWarningTips")
  self.widgets.deathFrameReviveBtn = self.root:getChild("m2_DeathFrameReviveBtn")
  self.widgets.deathFrameRBtnMessageTime = self.root:getChild("m2_DeathFrameRBtnMessageTime")
  self.widgets.deathFrameRBtnMessageText = self.root:getChild("m2_DeathFrameRBtnMessageText")
  self.widgets.deathFrameContinueBtn = self.root:getChild("m2_DeathFrameContinueBtn")
  self.widgets.deathFrameADFrame = self.root:getChild("m2_DeathFrameADFrame")
  self.widgets.deathFrameADFrameReward = self.root:getChild("m2_DeathFrameADFrameReward")
  self.widgets.deathFrameADFrameADContinueBox = self.root:getChild("m2_DeathFrameADFrameADContinueBox")
  self.widgets.deathFrameADFrameADContinueBtn = self.root:getChild("m2_DeathFrameADFrameADContinueBtn")
  self.widgets.deathFrameADFrameDetailsIcon = self.root:getChildByPath("m2_DeathFrameADFrameDetails.m2_DeathFrameADFrameDetailsIcon")
  self.widgets.deathFrameADFrameDetailsName = self.root:getChildByPath("m2_DeathFrameADFrameDetails.m2_DeathFrameADFrameDetailsName")
  self.widgets.deathFrameADFrameDetailsType = self.root:getChildByPath("m2_DeathFrameADFrameDetails.m2_DeathFrameADFrameDetailsType")
  self.widgets.deathFrameADFrameDetailsDesc = self.root:getChildByPath("m2_DeathFrameADFrameDetails.m2_DeathFrameADFrameDetailsDesc")
  self.widgets.deathFrameADFrameDetails = self.root:getChild("m2_DeathFrameADFrameDetails")
  self.widgets.deathFrameNewADFrameTitle = self.root:getChildByPath("m2_DeathFrameNewADFrame.m2_DeathFrameNewADFrameTitle")
  self.widgets.deathFrameNewADFrameADContinueBox = self.root:getChildByPath("m2_DeathFrameNewADFrame.m2_DeathFrameNewADFrameADContinueBox")
  self.widgets.deathFrameNewADFrameBoxBtn = self.root:getChildByPath("m2_DeathFrameNewADFrame.m2_DeathFrameNewADFrameBoxBtn")
  self.widgets.deathFrameNewADFrameGetRewardBtn = self.root:getChildByPath("m2_DeathFrameNewADFrame.m2_DeathFrameNewADFrameGetRewardBtn")
  self.widgets.deathFrameNewADFrame = self.root:getChild("m2_DeathFrameNewADFrame")
  self.widgets.deathFrameOverSea2023ReviveAdBtn = self.root:getChild("m2_DeathFrame2023ReviveAdBtn")
  self.widgets.frame_StarPunishClock = self.root:getChild("StarPunishClockFrame")
  self.widgets.frame_StarPunishClock:setVisible(false)
  self.widgets.text_starTime = self.widgets.frame_StarPunishClock:getChild("text_time")
  self.widgets.btn_note = self.widgets.frame_StarPunishClock:getChild("btn_note")
  self.widgets.starNoteFrame = self.widgets.frame_StarPunishClock:getChild("noteFrame")
  self.widgets.richtext_note = self.widgets.starNoteFrame:getChild("richtext_note")
  self.widgets.btn_remove_punish = self.widgets.starNoteFrame:getChild("btn_remove_punish")
  self.widgets.text_remove = self.widgets.btn_remove_punish:getChild("text_remove")
  self.widgets.btn_bg = self.widgets.starNoteFrame:getChild("btn_bg")
end

return DeathFrameAutoGen
