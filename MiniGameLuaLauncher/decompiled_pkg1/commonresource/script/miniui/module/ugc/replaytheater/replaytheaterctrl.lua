local ReplayTheaterCtrl = Class("ReplayTheaterCtrl", ClassList.UIBaseCtrl)

function ReplayTheaterCtrl:Create(param)
  return ClassList.ReplayTheaterCtrl.new(param)
end

function ReplayTheaterCtrl:Init(param)
  self.super:Init(param)
end

function ReplayTheaterCtrl:Start()
  self.view:InitView()
  self.widgets = self.view.widgets
  self.SHORTCUT_TYPE = {
    PLAY_OR_PAUSE = 1,
    PREVIEW = 2,
    ADD_LENS = 3,
    EDIT_LENS = 4,
    EDIT_SUBTITLE = 5,
    EDIT_MUSIC = 6,
    EDIT_EFFECT = 7
  }
  self.child = {}
  self.child.settingNode = {
    ctrl = ClassList.ReplayTheaterSettingNode.new({
      root = self.widgets.settingFrame,
      parent = self,
      model = self.model
    })
  }
  self.child.settingNode.ctrl:Start()
  self.child.timeShaftNode = {
    ctrl = ClassList.ReplayTheaterTimeShaftNode.new({
      root = self.widgets.timerShaftFrame,
      parent = self,
      model = self.model
    })
  }
  self.child.timeShaftNode.ctrl:Start()
  self.child.previewNode = {
    ctrl = ClassList.ReplayTheaterPreviewNode.new({
      root = self.widgets.previewFrame,
      parent = self,
      model = self.model
    })
  }
  self.child.previewNode.ctrl:Start()
  self:RegisterEvents()
end

function ReplayTheaterCtrl:Refresh()
  local messageBoxFrameMgr = GetInst("MessageBoxFrameMgr")
  if messageBoxFrameMgr:IsShown() then
    messageBoxFrameMgr:CloseUI()
  end
  self.view:SetVisible(true)
  self.view:Refresh(self.model.mainParam.bIsPreview)
  self.model:Refresh()
  self:InitVideoRecordStringFrame()
  if GetRecordPkgManager():isEdit() then
    if self.child and self.child.settingNode and self.child.settingNode.ctrl then
      self.child.settingNode.ctrl:InitData()
    end
    if not self.model.mainParam.bIsPreview then
      if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
        self.child.timeShaftNode.ctrl:OnShow()
      end
    elseif self.child and self.child.previewNode and self.child.previewNode.ctrl then
      self.child.previewNode.ctrl:OnShow()
    end
    self:SetParseBtnState(true)
  elseif self.child and self.child.previewNode and self.child.previewNode.ctrl then
    self.child.previewNode.ctrl:OnShow()
  end
  self:RegisterUpdate()
end

function ReplayTheaterCtrl:Reset()
  self.view:Reset()
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:Reset()
  end
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.previewNode.ctrl:Reset()
  end
  self:UnRegisterUpdate()
end

function ReplayTheaterCtrl:onRemove()
  self:UnRegisterEvents()
end

function ReplayTheaterCtrl:GetEvents()
  local events = {}
  return events
end

function ReplayTheaterCtrl:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.rfCloseBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyShortcutItem_playClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_play, UIEventType_Click, function(obj, context)
    if self.OnShortcutItem_playClicked then
      self:OnShortcutItem_playClicked()
    end
  end)
  self.evKeyShortcutItem_previewClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_preview, UIEventType_Click, function(obj, context)
    if self.OnShortcutItem_previewClicked then
      self:OnShortcutItem_previewClicked()
    end
  end)
  self.evKeyShortcutItem_addLensClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_addLens, UIEventType_Click, function(obj, context)
    if self.OnShortcutItem_addLensClicked then
      self:OnShortcutItem_addLensClicked()
    end
  end)
  self.evKeyShortcutItem_editLensClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editLens, UIEventType_Click, function(obj, context)
    if self.OnShortcutItem_editLensClicked then
      self:OnShortcutItem_editLensClicked()
    end
  end)
  self.evKeyShortcutItem_editSubtitleClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editSubtitle, UIEventType_Click, function(obj, context)
    if self.OnShortcutItem_editSubtitleClicked then
      self:OnShortcutItem_editSubtitleClicked()
    end
  end)
  self.evKeyShortcutItem_editMusicClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editMusic, UIEventType_Click, function(obj, context)
    if self.OnShortcutItem_editMusicClicked then
      self:OnShortcutItem_editMusicClicked()
    end
  end)
  self.evKeyShortcutItem_editEffectClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editEffect, UIEventType_Click, function(obj, context)
    if self.OnShortcutItem_editEffectClicked then
      self:OnShortcutItem_editEffectClicked()
    end
  end)
  local isPC = GetClientInfo():isPC()
  if isPC then
    self.evKeyShortcutItem_playMouseEnter = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_play, UIEventType_RollOver, function(obj, context)
      if self.OnShortcutItemMouseEnter_PC then
        self:OnShortcutItemMouseEnter_PC(self.SHORTCUT_TYPE.PLAY_OR_PAUSE)
      end
    end)
    self.evKeyShortcutItem_playMouseLeave = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_play, UIEventType_RollOut, function(obj, context)
      if self.OnShortcutItemMouseLeave_PC then
        self:OnShortcutItemMouseLeave_PC()
      end
    end)
    self.evKeyShortcutItem_previewMouseEnter = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_preview, UIEventType_RollOver, function(obj, context)
      if self.OnShortcutItemMouseEnter_PC then
        self:OnShortcutItemMouseEnter_PC(self.SHORTCUT_TYPE.PREVIEW)
      end
    end)
    self.evKeyShortcutItem_previewMouseLeave = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_preview, UIEventType_RollOut, function(obj, context)
      if self.OnShortcutItemMouseLeave_PC then
        self:OnShortcutItemMouseLeave_PC()
      end
    end)
    self.evKeyShortcutItem_addLensMouseEnter = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_addLens, UIEventType_RollOver, function(obj, context)
      if self.OnShortcutItemMouseEnter_PC then
        self:OnShortcutItemMouseEnter_PC(self.SHORTCUT_TYPE.ADD_LENS)
      end
    end)
    self.evKeyShortcutItem_addLensMouseLeave = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_addLens, UIEventType_RollOut, function(obj, context)
      if self.OnShortcutItemMouseLeave_PC then
        self:OnShortcutItemMouseLeave_PC()
      end
    end)
    self.evKeyShortcutItem_editLensMouseEnter = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editLens, UIEventType_RollOver, function(obj, context)
      if self.OnShortcutItemMouseEnter_PC then
        self:OnShortcutItemMouseEnter_PC(self.SHORTCUT_TYPE.EDIT_LENS)
      end
    end)
    self.evKeyShortcutItem_editLensMouseLeave = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editLens, UIEventType_RollOut, function(obj, context)
      if self.OnShortcutItemMouseLeave_PC then
        self:OnShortcutItemMouseLeave_PC()
      end
    end)
    self.evKeyShortcutItem_editSubtitleMouseEnter = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editSubtitle, UIEventType_RollOver, function(obj, context)
      if self.OnShortcutItemMouseEnter_PC then
        self:OnShortcutItemMouseEnter_PC(self.SHORTCUT_TYPE.EDIT_SUBTITLE)
      end
    end)
    self.evKeyShortcutItem_editSubtitleMouseLeave = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editSubtitle, UIEventType_RollOut, function(obj, context)
      if self.OnShortcutItemMouseLeave_PC then
        self:OnShortcutItemMouseLeave_PC()
      end
    end)
    self.evKeyShortcutItem_editMusicMouseEnter = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editMusic, UIEventType_RollOver, function(obj, context)
      if self.OnShortcutItemMouseEnter_PC then
        self:OnShortcutItemMouseEnter_PC(self.SHORTCUT_TYPE.EDIT_MUSIC)
      end
    end)
    self.evKeyShortcutItem_editMusicMouseLeave = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editMusic, UIEventType_RollOut, function(obj, context)
      if self.OnShortcutItemMouseLeave_PC then
        self:OnShortcutItemMouseLeave_PC()
      end
    end)
    self.evKeyShortcutItem_editEffectMouseEnter = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editEffect, UIEventType_RollOver, function(obj, context)
      if self.OnShortcutItemMouseEnter_PC then
        self:OnShortcutItemMouseEnter_PC(self.SHORTCUT_TYPE.EDIT_EFFECT)
      end
    end)
    self.evKeyShortcutItem_editEffectMouseLeave = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shortcutItem_editEffect, UIEventType_RollOut, function(obj, context)
      if self.OnShortcutItemMouseLeave_PC then
        self:OnShortcutItemMouseLeave_PC()
      end
    end)
  end
end

function ReplayTheaterCtrl:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.rfCloseBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyShortcutItem_playClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_play, self.evKeyShortcutItem_playClicked)
    self.evKeyShortcutItem_playClicked = nil
  end
  if self.evKeyShortcutItem_previewClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_preview, self.evKeyShortcutItem_previewClicked)
    self.evKeyShortcutItem_previewClicked = nil
  end
  if self.evKeyShortcutItem_addLensClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_addLens, self.evKeyShortcutItem_addLensClicked)
    self.evKeyShortcutItem_addLensClicked = nil
  end
  if self.evKeyShortcutItem_editLensClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editLens, self.evKeyShortcutItem_editLensClicked)
    self.evKeyShortcutItem_editLensClicked = nil
  end
  if self.evKeyShortcutItem_editSubtitleClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editSubtitle, self.evKeyShortcutItem_editSubtitleClicked)
    self.evKeyShortcutItem_editSubtitleClicked = nil
  end
  if self.evKeyShortcutItem_editMusicClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editMusic, self.evKeyShortcutItem_editMusicClicked)
    self.evKeyShortcutItem_editMusicClicked = nil
  end
  if self.evKeyShortcutItem_editEffectClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editEffect, self.evKeyShortcutItem_editEffectClicked)
    self.evKeyShortcutItem_editEffectClicked = nil
  end
  local isPC = GetClientInfo():isPC()
  if isPC then
    if self.evKeyShortcutItem_playMouseEnter then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_play, self.evKeyShortcutItem_playMouseEnter)
      self.evKeyShortcutItem_playMouseEnter = nil
    end
    if self.evKeyShortcutItem_playMouseLeave then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_play, self.evKeyShortcutItem_playMouseLeave)
      self.evKeyShortcutItem_playMouseLeave = nil
    end
    if self.evKeyShortcutItem_previewMouseEnter then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_preview, self.evKeyShortcutItem_previewMouseEnter)
      self.evKeyShortcutItem_previewMouseEnter = nil
    end
    if self.evKeyShortcutItem_previewMouseLeave then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_preview, self.evKeyShortcutItem_previewMouseLeave)
      self.evKeyShortcutItem_previewMouseLeave = nil
    end
    if self.evKeyShortcutItem_addLensMouseEnter then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_addLens, self.evKeyShortcutItem_addLensMouseEnter)
      self.evKeyShortcutItem_addLensMouseEnter = nil
    end
    if self.evKeyShortcutItem_addLensMouseLeave then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_addLens, self.evKeyShortcutItem_addLensMouseLeave)
      self.evKeyShortcutItem_addLensMouseLeave = nil
    end
    if self.evKeyShortcutItem_editLensMouseEnter then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editLens, self.evKeyShortcutItem_editLensMouseEnter)
      self.evKeyShortcutItem_editLensMouseEnter = nil
    end
    if self.evKeyShortcutItem_editLensMouseLeave then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editLens, self.evKeyShortcutItem_editLensMouseLeave)
      self.evKeyShortcutItem_editLensMouseLeave = nil
    end
    if self.evKeyShortcutItem_editSubtitleMouseEnter then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editSubtitle, self.evKeyShortcutItem_editSubtitleMouseEnter)
      self.evKeyShortcutItem_editSubtitleMouseEnter = nil
    end
    if self.evKeyShortcutItem_editSubtitleMouseLeave then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editSubtitle, self.evKeyShortcutItem_editSubtitleMouseLeave)
      self.evKeyShortcutItem_editSubtitleMouseLeave = nil
    end
    if self.evKeyShortcutItem_editMusicMouseEnter then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editMusic, self.evKeyShortcutItem_editMusicMouseEnter)
      self.evKeyShortcutItem_editMusicMouseEnter = nil
    end
    if self.evKeyShortcutItem_editMusicMouseLeave then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editMusic, self.evKeyShortcutItem_editMusicMouseLeave)
      self.evKeyShortcutItem_editMusicMouseLeave = nil
    end
    if self.evKeyShortcutItem_editEffectMouseEnter then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editEffect, self.evKeyShortcutItem_editEffectMouseEnter)
      self.evKeyShortcutItem_editEffectMouseEnter = nil
    end
    if self.evKeyShortcutItem_editEffectMouseLeave then
      GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shortcutItem_editEffect, self.evKeyShortcutItem_editEffectMouseLeave)
      self.evKeyShortcutItem_editEffectMouseLeave = nil
    end
  end
end

function ReplayTheaterCtrl:OnCloseBtnClicked()
  MessageBox(5, GetS(7536), function(btn)
    if btn == "left" then
      self.view:SetVisible(false)
      self:Reset()
      MainMenuBtn_OnClick()
      getglobal("PlayMainFrame"):Hide()
    end
  end)
end

function ReplayTheaterCtrl:OnShortcutItem_playClicked()
  self:ShortcutItemOnClick(self.SHORTCUT_TYPE.PLAY_OR_PAUSE)
end

function ReplayTheaterCtrl:OnShortcutItem_previewClicked()
  self:ShortcutItemOnClick(self.SHORTCUT_TYPE.PREVIEW)
end

function ReplayTheaterCtrl:OnShortcutItem_addLensClicked()
  self:ShortcutItemOnClick(self.SHORTCUT_TYPE.ADD_LENS)
end

function ReplayTheaterCtrl:OnShortcutItem_editLensClicked()
  self:ShortcutItemOnClick(self.SHORTCUT_TYPE.EDIT_LENS)
end

function ReplayTheaterCtrl:OnShortcutItem_editSubtitleClicked()
  self:ShortcutItemOnClick(self.SHORTCUT_TYPE.EDIT_SUBTITLE)
end

function ReplayTheaterCtrl:OnShortcutItem_editMusicClicked()
  self:ShortcutItemOnClick(self.SHORTCUT_TYPE.EDIT_MUSIC)
end

function ReplayTheaterCtrl:OnShortcutItem_editEffectClicked()
  self:ShortcutItemOnClick(self.SHORTCUT_TYPE.EDIT_EFFECT)
end

function ReplayTheaterCtrl:OnTimeShaftAddItem(type)
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:OnAddItem(type)
  end
end

function ReplayTheaterCtrl:ShowSettingFrame(type)
  if self.child and self.child.settingNode and self.child.settingNode.ctrl then
    self.child.settingNode.ctrl:OnShow(type)
  end
end

function ReplayTheaterCtrl:SetParseBtnState(isPause)
  local icon = self.widgets.shortcutItem_play:getChild("icon")
  if isPause then
    GetRecordPkgManager():setPause(true)
    icon:setURL("ui://common/icon_play_white")
    self.model.mainParam.bIsPause = true
  else
    GetRecordPkgManager():setPause(false)
    icon:setURL("ui://common/icon_pause_white")
    self.model.mainParam.bIsPause = false
  end
end

function ReplayTheaterCtrl:RecordGoForwardOrBack(gotoTime)
  local sumTime = self.model.mainParam.sumTime
  local curTime = GetRecordPkgManager():getCurrentTime()
  if gotoTime > curTime then
    if GetRecordPkgManager():isPause() then
      self:SetParseBtnState(false)
    end
    GetRecordPkgManager():executePkgToTick(gotoTime)
  elseif gotoTime < curTime then
    local worldDesc = AccountManager:getCurWorldDesc()
    GetClientGameManagerPtr():gotoGame("none")
    RequestEnterWorld(worldDesc.worldid, false, function(succeed)
      if succeed then
        GetRecordPkgManager():setEdit(true)
        ShowLoadingFrame()
        HideLobby()
        GetRecordPkgManager():executePkgToTick(gotoTime)
      end
    end)
  end
end

function ReplayTheaterCtrl:ShortcutItemOnClick(type)
  if GetClientInfo():isMobile() then
    self:ShortcutItemOnClick_Mobile()
  end
  if self.SHORTCUT_TYPE.PLAY_OR_PAUSE == type then
    if not GetRecordPkgManager():isEdit() or self.model.mainParam.bIsPreview then
      if self.child and self.child.previewNode and self.child.previewNode.ctrl then
        self.child.previewNode.ctrl:TogglePlayState()
      end
    elseif self.model.mainParam.bIsPause then
      self:SetParseBtnState(false)
    else
      self:SetParseBtnState(true)
    end
  elseif self.SHORTCUT_TYPE.PREVIEW == type then
    self:EnterPreview(true)
  elseif self.SHORTCUT_TYPE.ADD_LENS == type then
    ShowGameTips(GetS(7524), 3)
    self:AddLens()
  elseif self.SHORTCUT_TYPE.EDIT_LENS == type then
    GetRecordPkgManager():setEdit(true)
    self.curSettingType = self.model.SETTING_TYPE.LENS
    self:ShowSettingFrame(self.curSettingType)
  elseif self.SHORTCUT_TYPE.EDIT_SUBTITLE == type then
    self.curSettingType = self.model.SETTING_TYPE.SUBTITLE
    self:ShowSettingFrame(self.curSettingType)
    self:SetParseBtnState(true)
  elseif self.SHORTCUT_TYPE.EDIT_MUSIC == type then
    self.curSettingType = self.model.SETTING_TYPE.MUSIC
    self:ShowSettingFrame(self.curSettingType)
    self:SetParseBtnState(true)
  elseif self.SHORTCUT_TYPE.EDIT_EFFECT == type then
    self.curSettingType = self.model.SETTING_TYPE.EFFECT
    self:ShowSettingFrame(self.curSettingType)
    self:SetParseBtnState(true)
  end
  if not tolua.isnull(self.widgets.shortcutTipsFrame) then
    self.widgets.shortcutTipsFrame:setVisible(false)
  end
end

function ReplayTheaterCtrl:ShortcutItemOnClick_Mobile(type)
  local index = type
  local btnTips = {
    GetS(7572),
    GetS(7573),
    GetS(7574),
    GetS(7525),
    GetS(7540),
    GetS(7552),
    GetS(7575)
  }
  if self.model.mainParam.bIsPause then
    btnTips[1] = GetS(4769)
  else
    btnTips[1] = GetS(7572)
  end
  tipsDisplayTime = 1
  self:ShowShortItemClickTips(btnTips[index])
end

function ReplayTheaterCtrl:OnShortcutItemMouseEnter_PC(type)
  local index = type
  local tips = self.widgets.shortcutTipsFrame
  local tipsDesc = tips:getChild("desc")
  local btnTips = {
    GetS(7572),
    GetS(7573),
    GetS(7574),
    GetS(7525),
    GetS(7540),
    GetS(7552),
    GetS(7575)
  }
  tipsDesc:setText(btnTips[index])
  if not CurMainPlayer:isSightMode() then
    tips:setVisible(true)
  else
    tips:setVisible(false)
  end
end

function ReplayTheaterCtrl:OnShortcutItemMouseLeave_PC()
  self.widgets.shortcutTipsFrame:setVisible(false)
end

function ReplayTheaterCtrl:ShowShortItemClickTips(text)
  getglobal("TipsFrameType1Font"):SetText(text)
  getglobal("TipsFrame"):Show()
  getglobal("TipsFrameType2"):Hide()
  getglobal("TipsFrameType1"):Show()
  getglobal("TipsFrameType1Search"):Hide()
  getglobal("TipsFrameBan"):Hide()
end

function ReplayTheaterCtrl:EnterPreview(bEnter)
  local worldDesc = AccountManager:getCurWorldDesc()
  GetClientGameManagerPtr():gotoGame("none")
  RequestEnterWorld(worldDesc.worldid, false, function(succeed)
    if succeed then
      if bEnter then
        self.model.mainParam.bIsPreview = true
        self.model.mainParam.nPreviewTime = GetRecordPkgManager():getCurrentTime()
        GetRecordPkgManager():setEdit(false)
        ShowLoadingFrame()
        HideLobby()
        GetRecordPkgManager():executePkgToTick(500)
      else
        self.model.mainParam.bIsPreview = false
        GetRecordPkgManager():setEdit(true)
        ShowLoadingFrame()
        HideLobby()
        local gotoTime = self.model.mainParam.nPreviewTime
        if gotoTime <= 0 then
          gotoTime = 500
        end
        GetRecordPkgManager():executePkgToTick(gotoTime)
      end
    end
  end)
end

function ReplayTheaterCtrl:AddLens()
  self:SetParseBtnState(true)
  if self.child and self.child.settingNode and self.child.settingNode.ctrl then
    self.child.settingNode.ctrl:AddLens()
  end
end

function ReplayTheaterCtrl:TimeShaftLensUpdate(showCheck)
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:LensItemUpdate(showCheck)
  end
end

function ReplayTheaterCtrl:TimeShaftLensCheckUpdate(showCheck)
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:RefreshTimeGridLensItemCheck(showCheck)
  end
end

function ReplayTheaterCtrl:TimeShaftSubtitleUpdate(showCheck)
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:SubtitleItemUpdate(showCheck)
  end
end

function ReplayTheaterCtrl:TimeShaftSubtitleCheckUpdate(showCheck)
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:RefreshTimeGridSubtitleItemCheck(showCheck)
  end
end

function ReplayTheaterCtrl:TimeShaftMusicUpdate(showCheck)
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:MusicItemUpdate(showCheck)
  end
end

function ReplayTheaterCtrl:TimeShaftMusicCheckUpdate(showCheck)
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:RefreshTimeGridMusicItemCheck(showCheck)
  end
end

function ReplayTheaterCtrl:OnSettingFrameConfirm()
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:OnSettingFrameConfirm()
  end
end

function ReplayTheaterCtrl:TimeShaftEffectUpdate(showCheck)
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:EffectItemUpdate(showCheck)
  end
end

function ReplayTheaterCtrl:TimeShaftEffectCheckUpdate(showCheck)
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:RefreshTimeGridEffectItemCheck(showCheck)
  end
end

function ReplayTheaterCtrl:OnSettingFrameConfirm()
  if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
    self.child.timeShaftNode.ctrl:OnSettingFrameConfirm()
  end
end

function ReplayTheaterCtrl:UnRegisterUpdate()
  if self.updateHandle then
    GetInst("MiniUIScheduler"):unreg(self.updateHandle)
  end
  self.updateHandle = nil
end

function ReplayTheaterCtrl:RegisterUpdate()
  self:UnRegisterUpdate()
  self.updateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    self:OnUpdate()
  end, 1, -1, 1, false)
end

function ReplayTheaterCtrl:OnUpdate()
  if not GetRecordPkgManager():isPause() then
    if GetRecordPkgManager():isEdit() then
      if self.child and self.child.timeShaftNode and self.child.timeShaftNode.ctrl then
        self.child.timeShaftNode.ctrl:OnUpdatePointerBar()
      end
    elseif self.child and self.child.previewNode and self.child.previewNode.ctrl then
      self.child.previewNode.ctrl:OnUpdate()
    end
    self:VideoRecordStringFrameOnUpdate()
  else
    self:VideoRecordStringFrameOnUpdate()
    if self.widgets.previewFrame:isVisible() and self.child and self.child.previewNode and self.child.previewNode.ctrl then
      self.child.previewNode.ctrl:OnUpdate()
    end
  end
  if self.isPreviewVideoByAccelKey then
    self:ShortcutItemOnClick(2)
    self.isPreviewVideoByAccelKey = false
  end
end

function ReplayTheaterCtrl:InitVideoRecordStringFrame()
  self.model.videoRecordStringParam:Init()
end

function ReplayTheaterCtrl:VideoRecordStringFrameOnUpdate()
  local string1 = self.widgets.stringFrame:getChild("txt1")
  local string2 = self.widgets.stringFrame:getChild("txt2")
  local string3 = self.widgets.stringFrame:getChild("txt3")
  local nFont = 0
  if 0 < self.model.subtitleParam.curStringNum then
    local paramSet = self.model.subtitleParam.paramSet
    local curTime = GetRecordPkgManager():getCurrentTime()
    if paramSet then
      for i = 1, #paramSet do
        if paramSet[i] then
          local startTime = paramSet[i].startTime
          local stopTime = startTime + paramSet[i].continueTime
          if curTime >= startTime and curTime < stopTime then
            local content = paramSet[i].content
            local pos = paramSet[i].slider[1].curval
            local front = paramSet[i].slider[2].curval
            nFont = front
            local stringItem = string1
            if front == 1 then
              stringItem = string1
              string2:setText("")
              string3:setText("")
            elseif front == 2 then
              stringItem = string2
              string1:setText("")
              string3:setText("")
            else
              stringItem = string3
              string1:setText("")
              string2:setText("")
            end
            if pos == 1 then
              stringItem:addRelation(self.widgets.stringFrame, Top_Top_RelationType)
              stringItem:removeRelation(self.widgets.stringFrame, Middle_Middle_RelationType)
              stringItem:removeRelation(self.widgets.stringFrame, Bottom_Bottom_RelationType)
              stringItem:setPosition(140, 50)
            elseif pos == 2 then
              stringItem:addRelation(self.widgets.stringFrame, Middle_Middle_RelationType)
              stringItem:removeRelation(self.widgets.stringFrame, Top_Top_RelationType)
              stringItem:removeRelation(self.widgets.stringFrame, Bottom_Bottom_RelationType)
              local centerH = (self.widgets.stringFrame:getHeight() - stringItem:getHeight()) / 2
              stringItem:setPosition(140, centerH)
            else
              stringItem:addRelation(self.widgets.stringFrame, Bottom_Bottom_RelationType)
              stringItem:removeRelation(self.widgets.stringFrame, Top_Top_RelationType)
              stringItem:removeRelation(self.widgets.stringFrame, Middle_Middle_RelationType)
              local bottomH = self.widgets.stringFrame:getHeight() - 50
              stringItem:setPosition(140, bottomH)
            end
            stringItem:setText(content)
            break
          end
        end
      end
    end
  end
  if nFont <= 0 then
    string3:setText("")
    string1:setText("")
    string2:setText("")
  end
  if not self.widgets.settingFrame:isVisible() and self.curSettingType ~= self.model.SETTING_TYPE.MUSIC then
    local pauseState = GetRecordPkgManager():isPause()
    if pauseState then
      GetMusicManager():StopMusic()
    else
      local curtime = GetRecordPkgManager():getCurrentTime()
      local paramSet = self.model.musicParam.paramSet
      local bIsPlay = false
      for i = 1, #paramSet do
        if curtime >= paramSet[i].start_time and curtime <= paramSet[i].start_time + paramSet[i].continued_time then
          local index = tonumber(paramSet[i].content)
          bIsPlay = true
          if index ~= self.model.musicParam.curPlayingIndex then
            local path = self.model.t_Edit_music[index]
            local loop = false
            if paramSet[i].loop == "1" then
              loop = true
            end
            GetMusicManager():PlayMusic(path, loop)
            self.model.musicParam.curPlayingIndex = index
            break
          end
        end
      end
      if not bIsPlay then
        self.model.musicParam.curPlayingIndex = 0
        GetMusicManager():StopMusic()
      end
    end
  end
end

function ReplayTheaterCtrl:OnAccelKeyPreviewVideo()
  self.isPreviewVideoByAccelKey = true
end

function ReplayTheaterCtrl:OnEscapeKeyPressed()
  if self.widgets.settingFrame and self.widgets.settingFrame:isVisible() then
    if self.child and self.child.settingNode and self.child.settingNode.ctrl then
      self.child.settingNode.ctrl:OnCloseBtnClicked()
    end
  elseif self.widgets.previewFrame and self.widgets.previewFrame:isVisible() then
    if self.child and self.child.previewNode and self.child.previewNode.ctrl then
      self.child.previewNode.ctrl:OnCloseBtnClicked()
    end
  else
    self:OnCloseBtnClicked()
  end
end
