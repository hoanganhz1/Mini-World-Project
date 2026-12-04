local ReplayTheaterSettingNode = ClassEx("ReplayTheaterSettingNode")

function ReplayTheaterSettingNode:Create(param)
  return ClassList.ReplayTheaterSettingNode.new(param)
end

function ReplayTheaterSettingNode:Init(param)
  if not param then
    return
  end
  self.root = param.root
  self.parent = param.parent
  if self.parent then
    self.model = self.parent.model
  end
end

function ReplayTheaterSettingNode:Start()
  self:LinkUI()
  self:RegisterEvents()
  self:InitMusicSelectFrame()
  self:InitEffecsItemList()
  self:InitData()
end

function ReplayTheaterSettingNode:InitData()
  self:LensInitSet()
  self:SubtitleInitSet()
  self:EffectsInit()
  self:MusicInit()
end

function ReplayTheaterSettingNode:OnShow(type)
  self:ShowUI()
  self.settingType = type
  if self.settingType == self.model.SETTING_TYPE.LENS then
    self:LensInitSet()
    self:LensUpdate()
    self:UpdateTitleName(self.model.lensParam)
  elseif self.settingType == self.model.SETTING_TYPE.SUBTITLE then
    self:SubtitleInitSet()
    local nodedata = {}
    nodedata.start_time = math.floor(GetRecordPkgManager():getCurrentTime() / 1000) * 1000
    nodedata.continued_time = 1000
    nodedata.content = ""
    nodedata.pos = 1
    nodedata.front = 1
    self:AddSubtitle(nodedata, true)
    self:SubtitleUpdate()
    self:UpdateTitleName(self.model.subtitleParam)
  elseif self.settingType == self.model.SETTING_TYPE.EFFECT then
    self:EffectsInit()
    self:AddEffects()
    self:UpdateTitleName(self.model.specialEffectsParam)
  elseif self.settingType == self.model.SETTING_TYPE.MUSIC then
    self:MusicInit()
    self:AddMusic()
    self:UpdateTitleName(self.model.musicParam)
  end
end

function ReplayTheaterSettingNode:LinkUI()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("closeBtn")
  self.widgets.confirmBtn = self.root:getChildByPath("confirmBtn")
  self.widgets.deleteBtn = self.root:getChildByPath("deleteBtn")
  self.widgets.titleText = self.root:getChildByPath("title")
  self.settingStateController = self.root:getController("cSettingState")
  self.widgets.lensSettingFrame = self.root:getChildByPath("lensSetting")
  self.widgets.lensSliderDirX = self.widgets.lensSettingFrame:getChildByPath("slider1")
  self.widgets.lensSliderDirY = self.widgets.lensSettingFrame:getChildByPath("slider2")
  self.widgets.lensSliderSpeed = self.widgets.lensSettingFrame:getChildByPath("slider3")
  self.lensSliderTable = {
    self.widgets.lensSliderDirX,
    self.widgets.lensSliderDirY,
    self.widgets.lensSliderSpeed
  }
  self.widgets.lensSliderDirX_leftBtn = self.widgets.lensSliderDirX:getChildByPath("leftBtn")
  self.widgets.lensSliderDirX_rightBtn = self.widgets.lensSliderDirX:getChildByPath("rightBtn")
  self.widgets.lensSliderDirY_leftBtn = self.widgets.lensSliderDirY:getChildByPath("leftBtn")
  self.widgets.lensSliderDirY_rightBtn = self.widgets.lensSliderDirY:getChildByPath("rightBtn")
  self.widgets.lensSliderSpeed_leftBtn = self.widgets.lensSliderSpeed:getChildByPath("leftBtn")
  self.widgets.lensSliderSpeed_rightBtn = self.widgets.lensSliderSpeed:getChildByPath("rightBtn")
  self.widgets.lensSliderDirX_bar = self.widgets.lensSliderDirX:getChild("bar")
  self.widgets.lensSliderDirY_bar = self.widgets.lensSliderDirY:getChild("bar")
  self.widgets.lensSliderSpeed_bar = self.widgets.lensSliderSpeed:getChild("bar")
  self.widgets.timeTxt = self.widgets.lensSettingFrame:getChildByPath("timeTxt")
  self.widgets.linkSwitch = self.widgets.lensSettingFrame:getChildByPath("linkSwitch")
  self.widgets.tabList = self.root:getChildByPath("tabList")
  self.widgets.subtitleSettingFrame = self.root:getChildByPath("subtitleSetting")
  self.widgets.subtitleAlignList = self.widgets.subtitleSettingFrame:getChildByPath("alignList")
  self.widgets.subtitleSizeList = self.widgets.subtitleSettingFrame:getChildByPath("sizeList")
  self.subtitleListTable = {
    self.widgets.subtitleAlignList,
    self.widgets.subtitleSizeList
  }
  self.widgets.subtitleDescEdit = self.widgets.subtitleSettingFrame:getChildByPath("descEdit")
  self.widgets.subtitleStartTimeTxt = self.widgets.subtitleSettingFrame:getChildByPath("startTimeTxt")
  self.widgets.subtitleEndTimeTxt = self.widgets.subtitleSettingFrame:getChildByPath("endTimeTxt")
  self.widgets.effectsSettingFrame = self.root:getChildByPath("specialEffectsSetting")
  self.effectsFrameController = self.widgets.effectsSettingFrame:getController("cframeState")
  self.widgets.effectItemList = self.widgets.effectsSettingFrame:getChildByPath("effectList")
  self.widgets.effectStartTimeTxt = self.widgets.effectsSettingFrame:getChildByPath("startTimeTxt")
  self.widgets.effectEndTimeTxt = self.widgets.effectsSettingFrame:getChildByPath("endTimeTxt")
  self.widgets.musicSettingFrame = self.root:getChildByPath("musicSetting")
  self.widgets.musicBgmSelectBtn = self.widgets.musicSettingFrame:getChildByPath("bgmSelectBtn")
  self.widgets.musicLoopSwitch = self.widgets.musicSettingFrame:getChildByPath("loopSwitch")
  self.widgets.musicStartTimeTxt = self.widgets.musicSettingFrame:getChildByPath("startTimeTxt")
  self.widgets.musicEndTimeTxt = self.widgets.musicSettingFrame:getChildByPath("endTimeTxt")
  self.widgets.selectMusicFrame = self.root:getChildByPath("selectMusicFrame")
  self.widgets.selectMusicList = self.widgets.selectMusicFrame:getChildByPath("musicList")
  self.widgets.selectMusicCloseBtn = self.widgets.selectMusicFrame:getChildByPath("closeBtn")
  self.widgets.emptyFrame = self.root:getChildByPath("emptyFrame")
  self.widgets.emptyTipsTxt = self.widgets.emptyFrame:getChildByPath("txt")
end

function ReplayTheaterSettingNode:Reset()
  self.root:setVisible(false)
  ClientCurGame:setOperateUI(false)
end

function ReplayTheaterSettingNode:onRemove()
  self:UnRegisterEvents()
  self:ClearMusicList()
end

function ReplayTheaterSettingNode:GetEvents()
  local events = {}
  return events
end

function ReplayTheaterSettingNode:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnTabListItemRenderer then
      self:OnTabListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.selectMusicList, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnSelectMusicListItemRenderer then
      self:OnSelectMusicListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeyTabListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tabList, UIEventType_ClickItem, function(obj, context)
    if self.OnTabListItemClicked then
      self:OnTabListItemClicked(obj, context)
    end
  end)
  self.evKeyLinkSwitchClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.linkSwitch, UIEventType_Click, function(obj, context)
    if self.OnLinkSwitchClicked then
      self:OnLinkSwitchClicked(obj, context)
    end
  end)
  self.evKeyConfirmBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.OnConfirmBtnClicked then
      self:OnConfirmBtnClicked(obj, context)
    end
  end)
  self.evKeyDeleteBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.deleteBtn, UIEventType_Click, function(obj, context)
    if self.OnDeleteBtnClicked then
      self:OnDeleteBtnClicked(obj, context)
    end
  end)
  self.evKeyLensSliderDirXValueChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lensSliderDirX_bar, UIEventType_Changed, function(obj, context)
    if self.OnLensSliderDirXValueChanged then
      self:OnLensSliderDirXValueChanged(obj, context)
    end
  end)
  self.evKeyLensSliderDirYValueChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lensSliderDirY_bar, UIEventType_Changed, function(obj, context)
    if self.OnLensSliderDirYValueChanged then
      self:OnLensSliderDirYValueChanged(obj, context)
    end
  end)
  self.evKeyLensSliderSpeedValueChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lensSliderSpeed_bar, UIEventType_Changed, function(obj, context)
    if self.OnLensSliderSpeedValueChanged then
      self:OnLensSliderSpeedValueChanged(obj, context)
    end
  end)
  self.evKeyLensSliderDirX_LeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lensSliderDirX_leftBtn, UIEventType_Click, function(obj, context)
    if self.OnLensSliderDirX_LeftBtnClicked then
      self:OnLensSliderDirX_LeftBtnClicked(obj, context)
    end
  end)
  self.evKeyLensSliderDirY_LeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lensSliderDirY_leftBtn, UIEventType_Click, function(obj, context)
    if self.OnLensSliderDirY_LeftBtnClicked then
      self:OnLensSliderDirY_LeftBtnClicked(obj, context)
    end
  end)
  self.evKeyLensSliderSpeed_LeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lensSliderSpeed_leftBtn, UIEventType_Click, function(obj, context)
    if self.OnLensSliderSpeed_LeftBtnClicked then
      self:OnLensSliderSpeed_LeftBtnClicked(obj, context)
    end
  end)
  self.evKeyLensSliderDirX_rightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lensSliderDirX_rightBtn, UIEventType_Click, function(obj, context)
    if self.OnLensSliderDirX_rightBtnClicked then
      self:OnLensSliderDirX_rightBtnClicked(obj, context)
    end
  end)
  self.evKeyLensSliderDirY_rightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lensSliderDirY_rightBtn, UIEventType_Click, function(obj, context)
    if self.OnLensSliderDirY_rightBtnClicked then
      self:OnLensSliderDirY_rightBtnClicked(obj, context)
    end
  end)
  self.evKeyLensSliderSpeed_rightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lensSliderSpeed_rightBtn, UIEventType_Click, function(obj, context)
    if self.OnLensSliderSpeed_rightBtnClicked then
      self:OnLensSliderSpeed_rightBtnClicked(obj, context)
    end
  end)
  self.evKeySubtitleAlignListClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subtitleAlignList, UIEventType_ClickItem, function(obj, context)
    if self.OnSubtitleAlignListClicked then
      self:OnSubtitleAlignListClicked()
    end
  end)
  self.evKeySubtitleSizeListClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subtitleSizeList, UIEventType_ClickItem, function(obj, context)
    if self.OnSubtitleSizeListClicked then
      self:OnSubtitleSizeListClicked()
    end
  end)
  self.evKeySubtitleDescEditLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subtitleDescEdit, UIEventType_LostFocus, function(obj, context)
    if self.OnSubtitleDescEditLostFocus then
      self:OnSubtitleDescEditLostFocus()
    end
  end)
  self.evKeySubtitleDescEditTextReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subtitleDescEdit, UIEventType_KeyReturn, function(obj, context)
    if self.OnSubtitleDescEditTextReturn then
      self:OnSubtitleDescEditTextReturn()
    end
  end)
  self.evKeySubtitleStartTimeTxtLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subtitleStartTimeTxt, UIEventType_LostFocus, function(obj, context)
    if self.OnSubtitleStartTimeTxtLostFocus then
      self:OnSubtitleStartTimeTxtLostFocus()
    end
  end)
  self.evKeyOnSubtitleStartTimeTxtReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subtitleStartTimeTxt, UIEventType_KeyReturn, function(obj, context)
    if self.OnSubtitleStartTimeTxtReturn then
      self:OnSubtitleStartTimeTxtReturn()
    end
  end)
  self.evKeySubtitleEndTimeTxtLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subtitleEndTimeTxt, UIEventType_LostFocus, function(obj, context)
    if self.OnSubtitleEndTimeTxtLostFocus then
      self:OnSubtitleEndTimeTxtLostFocus()
    end
  end)
  self.evKeyOnSubtitleEndTimeTxtReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subtitleEndTimeTxt, UIEventType_KeyReturn, function(obj, context)
    if self.OnSubtitleEndTimeTxtReturn then
      self:OnSubtitleEndTimeTxtReturn()
    end
  end)
  self.evKeyOnEffectItemListClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.effectItemList, UIEventType_ClickItem, function(obj, context)
    if self.OnEffectItemListClicked then
      self:OnEffectItemListClicked()
    end
  end)
  self.evKeyEffectStartTimeTxtLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.effectStartTimeTxt, UIEventType_LostFocus, function(obj, context)
    if self.OnEffectStartTimeTxtLostFocus then
      self:OnEffectStartTimeTxtLostFocus()
    end
  end)
  self.evKeyEffectStartTimeTxtReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.effectStartTimeTxt, UIEventType_KeyReturn, function(obj, context)
    if self.OnEffectStartTimeTxtReturn then
      self:OnEffectStartTimeTxtReturn()
    end
  end)
  self.evKeyEffectEndTimeTxtLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.effectEndTimeTxt, UIEventType_LostFocus, function(obj, context)
    if self.OnEffectEndTimeTxtLostFocus then
      self:OnEffectEndTimeTxtLostFocus()
    end
  end)
  self.evKeyEffectEndTimeTxtReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.effectEndTimeTxt, UIEventType_KeyReturn, function(obj, context)
    if self.OnEffectEndTimeTxtReturn then
      self:OnEffectEndTimeTxtReturn()
    end
  end)
  self.evKeyMusicBgmSelectBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.musicBgmSelectBtn, UIEventType_Click, function(obj, context)
    if self.OnMusicBgmSelectBtnClicked then
      self:OnMusicBgmSelectBtnClicked(obj, context)
    end
  end)
  self.evKeyMusicLoopSwitchClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.musicLoopSwitch, UIEventType_Click, function(obj, context)
    if self.OnMusicLoopSwitchClicked then
      self:OnMusicLoopSwitchClicked(obj, context)
    end
  end)
  self.evKeyMusicStartTimeTxtLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.musicStartTimeTxt, UIEventType_LostFocus, function(obj, context)
    if self.OnMusicStartTimeTxtLostFocus then
      self:OnMusicStartTimeTxtLostFocus()
    end
  end)
  self.evKeyMusicStartTimeTxtReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.musicStartTimeTxt, UIEventType_KeyReturn, function(obj, context)
    if self.OnMusicStartTimeTxtReturn then
      self:OnMusicStartTimeTxtReturn()
    end
  end)
  self.evKeyMusicEndTimeTxtLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.musicEndTimeTxt, UIEventType_LostFocus, function(obj, context)
    if self.OnMusicEndTimeTxtLostFocus then
      self:OnMusicEndTimeTxtLostFocus()
    end
  end)
  self.evKeyMusicEndTimeTxtReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.musicEndTimeTxt, UIEventType_KeyReturn, function(obj, context)
    if self.OnMusicEndTimeTxtReturn then
      self:OnMusicEndTimeTxtReturn()
    end
  end)
  self.evKeySelectMusicCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.selectMusicCloseBtn, UIEventType_Click, function(obj, context)
    if self.OnSelectMusicCloseBtnClicked then
      self:OnSelectMusicCloseBtnClicked(obj, context)
    end
  end)
end

function ReplayTheaterSettingNode:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyTabListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tabList, self.evKeyTabListItemClicked)
    self.evKeyTabListItemClicked = nil
  end
  if self.evKeyConfirmBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.confirmBtn, self.evKeyConfirmBtnClicked)
    self.evKeyConfirmBtnClicked = nil
  end
  if self.evKeyDeleteBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.deleteBtn, self.evKeyDeleteBtnClicked)
    self.evKeyDeleteBtnClicked = nil
  end
  if self.evKeyLensSliderDirXValueChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lensSliderDirX_bar, self.evKeyLensSliderDirXValueChanged)
    self.evKeyLensSliderDirXValueChanged = nil
  end
  if self.evKeyLensSliderDirYValueChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lensSliderDirY_bar, self.evKeyLensSliderDirYValueChanged)
    self.evKeyLensSliderDirYValueChanged = nil
  end
  if self.evKeyLensSliderSpeedValueChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lensSliderSpeed_bar, self.evKeyLensSliderSpeedValueChanged)
    self.evKeyLensSliderSpeedValueChanged = nil
  end
  if self.evKeyLensSliderDirX_LeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lensSliderDirX_leftBtn, self.evKeyLensSliderDirX_LeftBtnClicked)
    self.evKeyLensSliderDirX_LeftBtnClicked = nil
  end
  if self.evKeyLensSliderDirY_LeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lensSliderDirY_leftBtn, self.evKeyLensSliderDirY_LeftBtnClicked)
    self.evKeyLensSliderDirY_LeftBtnClicked = nil
  end
  if self.evKeyLensSliderSpeed_LeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lensSliderSpeed_leftBtn, self.evKeyLensSliderSpeed_LeftBtnClicked)
    self.evKeyLensSliderSpeed_LeftBtnClicked = nil
  end
  if self.OnLensSliderDirX_rightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lensSliderDirX_rightBtn, self.OnLensSliderDirX_rightBtnClicked)
    self.OnLensSliderDirX_rightBtnClicked = nil
  end
  if self.evKeyLensSliderDirY_rightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lensSliderDirY_rightBtn, self.evKeyLensSliderDirY_rightBtnClicked)
    self.evKeyLensSliderDirY_rightBtnClicked = nil
  end
  if self.evKeyLensSliderSpeed_rightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.lensSliderSpeed_rightBtn, self.evKeyLensSliderSpeed_rightBtnClicked)
    self.evKeyLensSliderSpeed_rightBtnClicked = nil
  end
  if self.evKeySubtitleAlignListClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subtitleAlignList, self.evKeySubtitleAlignListClicked)
    self.evKeySubtitleAlignListClicked = nil
  end
  if self.evKeySubtitleSizeListClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subtitleSizeList, self.evKeySubtitleSizeListClicked)
    self.evKeySubtitleSizeListClicked = nil
  end
  if self.evKeySubtitleDescEditLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subtitleDescEdit, self.evKeySubtitleDescEditLostFocus)
    self.evKeySubtitleDescEditLostFocus = nil
  end
  if self.evKeySubtitleStartTimeTxtLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subtitleStartTimeTxt, self.evKeySubtitleStartTimeTxtLostFocus)
    self.evKeySubtitleStartTimeTxtLostFocus = nil
  end
  if self.evKeySubtitleEndTimeTxtLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subtitleEndTimeTxt, self.evKeySubtitleEndTimeTxtLostFocus)
    self.evKeySubtitleEndTimeTxtLostFocus = nil
  end
  if self.evKeySubtitleDescEditTextReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subtitleDescEdit, self.evKeySubtitleDescEditTextReturn)
    self.evKeySubtitleDescEditTextReturn = nil
  end
  if self.evKeyOnSubtitleStartTimeTxtReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subtitleStartTimeTxt, self.evKeyOnSubtitleStartTimeTxtReturn)
    self.evKeyOnSubtitleStartTimeTxtReturn = nil
  end
  if self.evKeyOnSubtitleEndTimeTxtReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subtitleEndTimeTxt, self.evKeyOnSubtitleEndTimeTxtReturn)
    self.evKeyOnSubtitleEndTimeTxtReturn = nil
  end
  if self.evKeyOnEffectItemListClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.effectItemList, self.evKeyOnEffectItemListClicked)
    self.evKeyOnEffectItemListClicked = nil
  end
  if self.evKeyEffectStartTimeTxtLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.effectStartTimeTxt, self.evKeyEffectStartTimeTxtLostFocus)
    self.evKeyEffectStartTimeTxtLostFocus = nil
  end
  if self.evKeyEffectStartTimeTxtReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.effectStartTimeTxt, self.evKeyEffectStartTimeTxtReturn)
    self.evKeyEffectStartTimeTxtReturn = nil
  end
  if self.evKeyEffectEndTimeTxtLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.effectEndTimeTxt, self.evKeyEffectEndTimeTxtLostFocus)
    self.evKeyEffectEndTimeTxtLostFocus = nil
  end
  if self.evKeyEffectEndTimeTxtReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.effectEndTimeTxt, self.evKeyEffectEndTimeTxtReturn)
    self.evKeyEffectEndTimeTxtReturn = nil
  end
  if self.evKeyMusicBgmSelectBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.musicBgmSelectBtn, self.evKeyMusicBgmSelectBtnClicked)
    self.evKeyMusicBgmSelectBtnClicked = nil
  end
  if self.evKeyMusicLoopSwitchClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.musicLoopSwitch, self.evKeyMusicLoopSwitchClicked)
    self.evKeyMusicLoopSwitchClicked = nil
  end
  if self.evKeyMusicStartTimeTxtLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.musicStartTimeTxt, self.evKeyMusicStartTimeTxtLostFocus)
    self.evKeyMusicStartTimeTxtLostFocus = nil
  end
  if self.evKeyMusicStartTimeTxtReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.musicStartTimeTxt, self.evKeyMusicStartTimeTxtReturn)
    self.evKeyMusicStartTimeTxtReturn = nil
  end
  if self.evKeyMusicEndTimeTxtLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.musicEndTimeTxt, self.evKeyMusicEndTimeTxtLostFocus)
    self.evKeyMusicEndTimeTxtLostFocus = nil
  end
  if self.evKeyMusicEndTimeTxtReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.musicEndTimeTxt, self.evKeyMusicEndTimeTxtReturn)
    self.evKeyMusicEndTimeTxtReturn = nil
  end
  if self.evKeySelectMusicCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectMusicCloseBtn, self.evKeySelectMusicCloseBtnClicked)
    self.evKeySelectMusicCloseBtnClicked = nil
  end
end

function ReplayTheaterSettingNode:ShowUI()
  self.root:setVisible(true)
  ClientCurGame:setOperateUI(true)
end

function ReplayTheaterSettingNode:ClearMusicList()
  for index = 1, #self.widgets.selectMusicList:getNumItems() do
    local item = self.widgets.selectMusicList:getChildAt(index - 1)
    local musicBtn = item:getChild("musicBtn")
    musicBtn = tolua.cast(musicBtn, "miniui.GButton")
    if not musicBtn then
      return
    end
    local playBtn = item:getChild("playBtn")
    playBtn = tolua.cast(playBtn, "miniui.GButton")
    if not playBtn then
      return
    end
    if musicBtn.evKeyClicked then
      GetInst("MiniUIEventDispatcher"):removeEventListener(musicBtn, musicBtn.evKeyClicked)
      musicBtn.evKeyClicked = nil
    end
    if playBtn.evKeyClicked then
      GetInst("MiniUIEventDispatcher"):removeEventListener(playBtn, playBtn.evKeyClicked)
      playBtn.evKeyClicked = nil
    end
  end
end

function ReplayTheaterSettingNode:OnCloseBtnClicked()
  if self.settingType == self.model.SETTING_TYPE.LENS then
    if self.model.lensParam.bDirty then
      MessageBox(5, GetS(7511), function(btn)
        if btn == "left" then
          self:Reset()
          if self.parent then
            self.parent:TimeShaftLensCheckUpdate(false)
          end
        end
      end)
    else
      self:Reset()
      if self.parent then
        self.parent:TimeShaftLensCheckUpdate(false)
      end
    end
  elseif self.settingType == self.model.SETTING_TYPE.SUBTITLE then
    MessageBox(5, GetS(7512), function(btn)
      if btn == "left" then
        self:Reset()
        if self.parent then
          self.parent:TimeShaftSubtitleCheckUpdate(false)
        end
      end
    end)
  elseif self.settingType == self.model.SETTING_TYPE.MUSIC then
    self:Reset()
    self:MusicOnClose()
    if self.parent then
      self.parent:TimeShaftMusicCheckUpdate(false)
    end
  elseif self.settingType == self.model.SETTING_TYPE.EFFECT then
    MessageBox(5, GetS(7583), function(btn)
      if btn == "left" then
        self:Reset()
        self:EffectsOnClose()
        if self.parent then
          self.parent:TimeShaftEffectCheckUpdate(false)
        end
      end
    end)
  end
end

function ReplayTheaterSettingNode:OnTabListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not item then
    return
  end
  item:setTitle(tostring(idx + 1))
end

function ReplayTheaterSettingNode:OnSelectMusicListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not item then
    return
  end
  local musicBtn = item:getChild("musicBtn")
  musicBtn = tolua.cast(musicBtn, "miniui.GButton")
  if not musicBtn then
    return
  end
  local playBtn = item:getChild("playBtn")
  playBtn = tolua.cast(playBtn, "miniui.GButton")
  if not playBtn then
    return
  end
  local ruleId = 25
  local gameRuleDef = DefMgr:getGameRuleDef(ruleId)
  if gameRuleDef and gameRuleDef.OptionID[idx + 1] then
    local optionDef = DefMgr:getRuleOptionDef(gameRuleDef.OptionID[idx + 1])
    if optionDef then
      musicBtn:setTitle(optionDef.DefaultDesc)
    end
  end
  if musicBtn.evKeyClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(musicBtn, musicBtn.evKeyClicked)
    musicBtn.evKeyClicked = nil
  end
  musicBtn.evKeyClicked = GetInst("MiniUIEventDispatcher"):addEventListener(musicBtn, UIEventType_Click, function(obj, context)
    if self.OnMusicSelectFrameMusicBtnClicked then
      self:OnMusicSelectFrameMusicBtnClicked(idx + 1)
    end
  end)
  if playBtn.evKeyClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(playBtn, playBtn.evKeyClicked)
    playBtn.evKeyClicked = nil
  end
  playBtn.evKeyClicked = GetInst("MiniUIEventDispatcher"):addEventListener(playBtn, UIEventType_Click, function(obj, context)
    if self.OnPlaySelectFramePlayBtnClicked then
      self:OnPlaySelectFramePlayBtnClicked(idx + 1, obj)
    end
  end)
end

function ReplayTheaterSettingNode:OnTabListItemClicked(obj, context)
  local index = self.widgets.tabList:getSelectedIndex()
  if self.settingType == self.model.SETTING_TYPE.LENS then
    self.model.lensParam.curBtnIndex = index + 1
    self:OnUpdateLensSetting()
  elseif self.settingType == self.model.SETTING_TYPE.SUBTITLE then
    self.model.subtitleParam.curBtnIndex = index + 1
    self:OnUpdateSubtitleSetting()
  elseif self.settingType == self.model.SETTING_TYPE.EFFECT then
    self.model.specialEffectsParam.curBtnIndex = index + 1
    self:OnUpdateEffectSetting()
  elseif self.settingType == self.model.SETTING_TYPE.MUSIC then
    self.model.musicParam.curBtnIndex = index + 1
    self:OnUpdateMusicSetting()
  end
end

function ReplayTheaterSettingNode:OnConfirmBtnClicked(obj, context)
  if self.settingType == self.model.SETTING_TYPE.LENS then
    self:SaveLensSet()
    if self.parent then
      self.parent:TimeShaftLensCheckUpdate(false)
    end
  elseif self.settingType == self.model.SETTING_TYPE.SUBTITLE then
    self:SaveSubtitleSet()
    if self.parent then
      self.parent:TimeShaftSubtitleCheckUpdate(false)
    end
  elseif self.settingType == self.model.SETTING_TYPE.EFFECT then
    self:SaveEffects()
    self:EffectsOnClose()
    if self.parent then
      self.parent:TimeShaftEffectCheckUpdate(false)
    end
  elseif self.settingType == self.model.SETTING_TYPE.MUSIC then
    self:SaveMusic()
    self:MusicOnClose()
    if self.parent then
      self.parent:TimeShaftMusicCheckUpdate(false)
    end
  end
  self:Reset()
  ShowGameTips(GetS(3940), 1)
  if self.parent then
    self.parent:OnSettingFrameConfirm()
  end
end

function ReplayTheaterSettingNode:OnDeleteBtnClicked(obj, context)
  if self.settingType == self.model.SETTING_TYPE.LENS then
    self:DeleteOneLens()
  elseif self.settingType == self.model.SETTING_TYPE.SUBTITLE then
    self:DeleteOneSubtitle()
  elseif self.settingType == self.model.SETTING_TYPE.EFFECT then
    self:DeleteOneEffect()
  elseif self.settingType == self.model.SETTING_TYPE.MUSIC then
    self:DeleteOneMusic()
  end
end

function ReplayTheaterSettingNode:OnLensSliderDirXValueChanged(obj, context)
  self:OnLensSliderValueChanged(1, self.widgets.lensSliderDirX)
end

function ReplayTheaterSettingNode:OnLensSliderDirYValueChanged(obj, context)
  self:OnLensSliderValueChanged(2, self.widgets.lensSliderDirY)
end

function ReplayTheaterSettingNode:OnLensSliderSpeedValueChanged(obj, context)
  self:OnLensSliderValueChanged(3, self.widgets.lensSliderSpeed)
end

function ReplayTheaterSettingNode:OnLensSliderDirX_LeftBtnClicked(obj, context)
  self:OnLensSliderBtnClicked(1, self.widgets.lensSliderDirX, -1)
end

function ReplayTheaterSettingNode:OnLensSliderDirY_LeftBtnClicked(obj, context)
  self:OnLensSliderBtnClicked(2, self.widgets.lensSliderDirY, -1)
end

function ReplayTheaterSettingNode:OnLensSliderSpeed_LeftBtnClicked(obj, context)
  self:OnLensSliderBtnClicked(3, self.widgets.lensSliderSpeed, -1)
end

function ReplayTheaterSettingNode:OnLensSliderDirX_rightBtnClicked(obj, context)
  self:OnLensSliderBtnClicked(1, self.widgets.lensSliderDirX, 1)
end

function ReplayTheaterSettingNode:OnLensSliderDirY_rightBtnClicked(obj, context)
  self:OnLensSliderBtnClicked(2, self.widgets.lensSliderDirY, 1)
end

function ReplayTheaterSettingNode:OnLensSliderSpeed_rightBtnClicked(obj, context)
  self:OnLensSliderBtnClicked(3, self.widgets.lensSliderSpeed, 1)
end

function ReplayTheaterSettingNode:ShowSettingFrameByType()
  if self.settingType and self.settingStateController then
    self.settingStateController:setSelectedIndex(self.settingType)
  end
end

function ReplayTheaterSettingNode:LensInitSet()
  self.model.lensParam.curLenNum = GetRecordPkgManager():getCameraNum()
  self.model.lensParam.paramSet = {}
  for i = 1, self.model.lensParam.curLenNum do
    local nodedata = GetRecordPkgManager():getCameraNodeByIndex(i - 1)
    self:LensAddSet(nodedata, false)
  end
  self.model.lensParam.bDirty = false
end

function ReplayTheaterSettingNode:LensAddSet(nodedata, _isNew)
  table.insert(self.model.lensParam.paramSet, {
    slider = {
      {
        min = 0,
        max = 360,
        step = 1,
        nameId = 7528,
        curval = nodedata.yaw
      },
      {
        min = 0,
        max = 360,
        step = 1,
        nameId = 7528,
        curval = nodedata.pitch
      },
      {
        min = 0.5,
        max = 2,
        step = 0.5,
        nameId = 7510,
        ValShowType = "One_Decimal",
        curval = nodedata.speed
      }
    },
    startTime = nodedata.start_time,
    bJTGL = nodedata.relatenext
  })
  if _isNew then
    self:LensInitSet()
    self:LensUpdate()
    self.model.lensParam.bDirty = true
  end
end

function ReplayTheaterSettingNode:DeleteOneLens()
  if self.model.lensParam.curLenNum > 0 then
    for i = 1, #self.model.lensParam.paramSet do
      if i == self.model.lensParam.curBtnIndex then
        GetRecordPkgManager():delCameraPos(self.model.lensParam.paramSet[i].startTime)
        table.remove(self.model.lensParam.paramSet, i)
        self.model.lensParam.curLenNum = math.max(0, self.model.lensParam.curLenNum - 1)
        self.model.lensParam.curBtnIndex = self.model.lensParam.curBtnIndex - 1
        if 1 > self.model.lensParam.curBtnIndex then
          self.model.lensParam.curBtnIndex = 1
        end
        self:LensUpdate()
        self.model.lensParam.bDirty = true
        break
      end
    end
  end
end

function ReplayTheaterSettingNode:LensUpdate()
  self.settingStateController:setSelectedIndex(self.model.SETTING_TYPE.HIDEALL)
  if self.model.lensParam.curLenNum > 0 then
    self.widgets.tabList:setNumItems(self.model.lensParam.curLenNum)
    self.widgets.tabList:setSelectedIndex(self.model.lensParam.curBtnIndex - 1)
    self.settingStateController:setSelectedIndex(self.model.SETTING_TYPE.LENS)
  else
    self.widgets.tabList:setNumItems(0)
  end
  self:OnUpdateLensSetting()
  if self.model.lensParam.curLenNum <= 0 then
    self.settingStateController:setSelectedIndex(self.model.SETTING_TYPE.EMPTY)
    self.widgets.emptyTipsTxt:setText(GetS(7591))
  end
end

function ReplayTheaterSettingNode:AddLens()
  if self.model.lensParam.curLenNum >= self.model.itemMaxNum then
    return
  end
  self.model.lensParam.curLenNum = self.model.lensParam.curLenNum + 1
  local nodedata = GetRecordPkgManager():getCameraCurrentNode()
  nodedata.relatenext = 1
  GetRecordPkgManager():setCameraPos(nodedata.start_time, nodedata.x, nodedata.y, nodedata.z, nodedata.yaw, nodedata.pitch, nodedata.speed, nodedata.relatenext)
  self:LensAddSet(nodedata, true)
end

function ReplayTheaterSettingNode:OnUpdateLensSetting()
  local paramSet = self.model.lensParam.paramSet[self.model.lensParam.curBtnIndex]
  if paramSet then
    local slider = paramSet.slider
    for i = 1, #slider do
      local sliderUI = self.lensSliderTable[i]
      local name = sliderUI:getChild("name")
      local desc = sliderUI:getChild("desc")
      local bar = sliderUI:getChild("bar")
      local val = sliderUI:getChild("val")
      if i == 1 then
        name:setText(GetS(slider[i].nameId) .. "(X)")
        desc:setText(GetS(7543))
      elseif i == 2 then
        name:setText(GetS(slider[i].nameId) .. "(Y)")
        desc:setText(GetS(7543))
      else
        name:setText(GetS(slider[i].nameId))
        desc:setText("X")
      end
      local newMax = slider[i].max
      local newMin = slider[i].min
      if 1 > slider[i].step then
        newMax = slider[i].max / slider[i].step
        newMin = slider[i].min / slider[i].step
        slider[i].newMax = newMax
        slider[i].newMin = newMin
      end
      bar:setMax(newMax)
      bar:setMin(newMin)
      local vel = slider[i].max - slider[i].min
      vel = slider[i].step / vel
      bar:setMouseWheelVelocity(vel)
      bar:setValue(slider[i].curval / slider[i].step)
      self:UpdateLensSliderValText(slider[i], sliderUI)
    end
    self.widgets.timeTxt:setText(os.date("%M:%S", paramSet.startTime / 1000))
    self.widgets.linkSwitch:setSelected(paramSet.bJTGL ~= 0)
  end
  if self.parent then
    self.parent:TimeShaftLensUpdate(true)
  end
end

function ReplayTheaterSettingNode:UpdateLensSliderValText(sliderData, sliderUI)
  local paramIndex = self.model.lensParam.curBtnIndex
  if self.model.lensParam.curLenNum > 0 then
    local t = sliderData
    local bar = sliderUI:getChild("bar")
    local value = bar:getValue()
    if t.newMax and t.newMin then
      value = value * t.step
    end
    if t.ValShowType then
      if t.ValShowType == "One_Decimal" then
        value = string.format("%.1f", value)
      elseif t.ValShowType == "Percent" then
        value = string.format("%d", math.ceil(value))
      end
    else
      value = string.format("%d", math.ceil(value))
    end
    t.curval = value
    local valFont = sliderUI:getChild("val")
    local desc = sliderUI:getChild("desc")
    if t.ValShowType == "Percent" then
      valFont:setText(value .. "%")
    else
      valFont:setText(value)
    end
    if t.GetDesc then
      desc:setText(t.GetDesc(tonumber(value)))
    end
  end
end

function ReplayTheaterSettingNode:OnLensSliderValueChanged(sliderDataIndex, sliderUI)
  if not sliderDataIndex or not sliderUI then
    return
  end
  local paramSet = self.model.lensParam.paramSet[self.model.lensParam.curBtnIndex]
  if not paramSet or not paramSet.slider then
    return
  end
  local slider = paramSet.slider
  if slider and slider[sliderDataIndex] then
    local bar = sliderUI:getChild("bar")
    if not bar then
      return
    end
    local value = bar:getValue()
    local step = slider[sliderDataIndex].step
    if slider[sliderDataIndex].newMax and slider[sliderDataIndex].newMin then
      value = clamp(value, slider[sliderDataIndex].newMin, slider[sliderDataIndex].newMax)
    else
      value = clamp(value, slider[sliderDataIndex].min, slider[sliderDataIndex].max)
    end
    bar:setValue(value)
    self:UpdateLensSliderValText(slider[sliderDataIndex], sliderUI)
    self.model.lensParam.bDirty = true
  end
end

function ReplayTheaterSettingNode:OnLensSliderBtnClicked(sliderDataIndex, sliderUI, delta)
  if not sliderDataIndex or not sliderUI then
    return
  end
  local paramSet = self.model.lensParam.paramSet[self.model.lensParam.curBtnIndex]
  if not paramSet or not paramSet.slider then
    return
  end
  local slider = paramSet.slider
  if slider and slider[sliderDataIndex] then
    local bar = sliderUI:getChild("bar")
    if not bar then
      return
    end
    local value = bar:getValue()
    local step = slider[sliderDataIndex].step
    if slider[sliderDataIndex].newMax and slider[sliderDataIndex].newMin then
      value = clamp(value + delta, slider[sliderDataIndex].newMin, slider[sliderDataIndex].newMax)
    else
      value = clamp(value + delta * step, slider[sliderDataIndex].min, slider[sliderDataIndex].max)
    end
    bar:setValue(value)
    self:UpdateLensSliderValText(slider[sliderDataIndex], sliderUI)
    self.model.lensParam.bDirty = true
  end
end

function ReplayTheaterSettingNode:OnLinkSwitchClicked(obj, context)
  if self.model.lensParam.curLenNum > 0 then
    if self.widgets.linkSwitch:isSelected() then
      self.model.lensParam.paramSet[self.model.lensParam.curBtnIndex].bJTGL = 1
    else
      self.model.lensParam.paramSet[self.model.lensParam.curBtnIndex].bJTGL = 0
    end
    self:LensUpdate()
    self.model.lensParam.bDirty = true
  end
end

function ReplayTheaterSettingNode:SaveLensSet()
  for i = 1, #self.model.lensParam.paramSet do
    local paramSet = self.model.lensParam.paramSet[i]
    local slider = paramSet.slider
    local nodedata = GetRecordPkgManager():getCameraNodeByStartTime(paramSet.startTime)
    nodedata.yaw = paramSet.slider[1].curval
    nodedata.pitch = paramSet.slider[2].curval
    nodedata.speed = paramSet.slider[3].curval
    nodedata.relatenext = paramSet.bJTGL
    GetRecordPkgManager():setCameraPos(nodedata.start_time, nodedata.x, nodedata.y, nodedata.z, nodedata.yaw, nodedata.pitch, nodedata.speed, nodedata.relatenext)
  end
  self.model.lensParam.bDirty = false
end

function ReplayTheaterSettingNode:UpdateTitleName(settingParam)
  if settingParam and settingParam.titleName then
    self.widgets.titleText:setText(settingParam.titleName)
  end
end

function ReplayTheaterSettingNode:SubtitleInitSet()
  self.model.subtitleParam.curStringNum = GetRecordPkgManager():getCharacterNum()
  local oldNum = self.model.subtitleParam.curStringNum
  self.model.subtitleParam.paramSet = nil
  self.model.subtitleParam.paramSet = {}
  for i = 1, self.model.subtitleParam.curStringNum do
    local nodedata = GetRecordPkgManager():getCharacterByIndex(i - 1)
    self:AddSubtitle(nodedata, false)
  end
  self.model.subtitleParam.curStringNum = oldNum
end

function ReplayTheaterSettingNode:AddSubtitle(nodedata, _isNew)
  if _isNew and self.model.subtitleParam.curStringNum > 0 then
    for i = 1, self.model.subtitleParam.curStringNum do
      local startTime = self.model.subtitleParam.paramSet[i].startTime
      local stopTime = startTime + self.model.subtitleParam.paramSet[i].continueTime
      if startTime <= nodedata.start_time and stopTime >= nodedata.start_time then
        Log("startTime = " .. startTime .. ", stopTime = " .. stopTime)
        Log("modifyIndex =" .. i)
        self.model.subtitleParam.curBtnIndex = i
        return
      end
    end
  end
  table.insert(self.model.subtitleParam.paramSet, {
    slider = {
      {
        min = 1,
        max = 3,
        step = 1,
        curval = nodedata.pos,
        nameId = 7541,
        desc = {
          7544,
          7545,
          7546
        }
      },
      {
        min = 1,
        max = 3,
        step = 1,
        curval = nodedata.front,
        nameId = 7542,
        desc = {
          7549,
          7548,
          7547
        }
      }
    },
    startTime = math.floor(nodedata.start_time / 1000) * 1000,
    continueTime = math.floor(nodedata.continued_time / 1000) * 1000,
    content = nodedata.content,
    isNew = _isNew
  })
  if _isNew then
    GetRecordPkgManager():setCharacter(nodedata.start_time, nodedata.continued_time, nodedata.content, nodedata.pos, nodedata.front)
    self:SubtitleInitSet()
    self:SubtitleUpdate()
  else
  end
  self.model.subtitleParam.curBtnIndex = self.model.subtitleParam.curStringNum
end

function ReplayTheaterSettingNode:SubtitleUpdate()
  self.settingStateController:setSelectedIndex(self.model.SETTING_TYPE.HIDEALL)
  if self.model.subtitleParam.curStringNum > 0 then
    self.widgets.tabList:setNumItems(self.model.subtitleParam.curStringNum)
    self.widgets.tabList:setSelectedIndex(self.model.subtitleParam.curBtnIndex - 1)
    self.settingStateController:setSelectedIndex(self.model.SETTING_TYPE.SUBTITLE)
  else
    self.widgets.tabList:setNumItems(0)
  end
  self:OnUpdateSubtitleSetting()
  if self.model.subtitleParam.curStringNum <= 0 then
    self.settingStateController:setSelectedIndex(self.model.SETTING_TYPE.EMPTY)
    self.widgets.emptyTipsTxt:setText(GetS(7530))
  end
end

function ReplayTheaterSettingNode:OnUpdateSubtitleSetting()
  local paramSet = self.model.subtitleParam.paramSet[self.model.subtitleParam.curBtnIndex]
  if paramSet then
    local slider = paramSet.slider
    for i = 1, #slider do
      local listUI = self.subtitleListTable[i]
      listUI:setSelectedIndex(-1)
      for j = 1, 3 do
        local btn = listUI:getChildAt(j - 1)
        btn:setTitle(GetS(slider[i].desc[j]))
        if slider[i].curval == j then
          listUI:setSelectedIndex(j - 1)
        end
      end
    end
    self.widgets.subtitleDescEdit:setText(paramSet.content)
    self.widgets.subtitleStartTimeTxt:setText(os.date("%M:%S", paramSet.startTime / 1000))
    self.widgets.subtitleEndTimeTxt:setText(os.date("%M:%S", (paramSet.startTime + paramSet.continueTime) / 1000))
  end
  if self.parent then
    self.parent:TimeShaftSubtitleUpdate(true)
  end
end

function ReplayTheaterSettingNode:UpdateSubtitleTimeText()
  local paramSet = self.model.subtitleParam.paramSet[self.model.subtitleParam.curBtnIndex]
  local time1Txt = self.widgets.subtitleStartTimeTxt:getText()
  local time2Txt = self.widgets.subtitleEndTimeTxt:getText()
  if time1Txt and 0 < #time1Txt and time2Txt and 0 < #time2Txt then
    local sumSecond = math.floor(self.model.mainParam.sumTime / 1000)
    local time1 = ChangeString2Second(time1Txt)
    local time2 = ChangeString2Second(time2Txt)
    if not (time1 and time2) or sumSecond < time1 then
      return
    end
    if sumSecond < time2 then
      time2 = sumSecond
    end
    if time1 and time2 and 0 <= time1 and time1 <= time2 then
      local bDirty = false
      if math.floor(paramSet.startTime / 1000) ~= time1 then
        Log("time1 Changed!")
        paramSet.startTime = time1 * 1000
        bDirty = true
      end
      if math.floor(paramSet.continueTime / 1000) ~= time2 - time1 then
        Log("time2 Changed!")
        paramSet.continueTime = (time2 - time1) * 1000
        bDirty = true
      end
      if bDirty then
        self:SubtitleUpdate()
      end
    end
  end
end

function ReplayTheaterSettingNode:UpdateSubtitleContent()
  local content = self.widgets.subtitleDescEdit:getText()
  content = DefMgr:filterString(content)
  self.model.subtitleParam.paramSet[self.model.subtitleParam.curBtnIndex].content = content
end

function ReplayTheaterSettingNode:SaveSubtitleSet()
  for i = 1, #self.model.subtitleParam.paramSet do
    local paramSet = self.model.subtitleParam.paramSet[i]
    local nodedata = {}
    nodedata.start_time = paramSet.startTime
    nodedata.continued_time = paramSet.continueTime
    nodedata.content = paramSet.content
    nodedata.pos = paramSet.slider[1].curval
    nodedata.front = paramSet.slider[2].curval
    GetRecordPkgManager():setCharacterByIndex(i - 1, nodedata.start_time, nodedata.continued_time, nodedata.content, nodedata.pos, nodedata.front)
  end
end

function ReplayTheaterSettingNode:DeleteOneSubtitle()
  if self.model.subtitleParam.curStringNum > 0 then
    for i = 1, #self.model.subtitleParam.paramSet do
      if i == self.model.subtitleParam.curBtnIndex then
        GetRecordPkgManager():delCharacter(self.model.subtitleParam.paramSet[i].startTime)
        table.remove(self.model.subtitleParam.paramSet, i)
        self.model.subtitleParam.curStringNum = math.max(0, self.model.subtitleParam.curStringNum - 1)
        self.model.subtitleParam.curBtnIndex = math.max(1, self.model.subtitleParam.curBtnIndex - 1)
        self:SubtitleUpdate()
        break
      end
    end
  end
end

function ReplayTheaterSettingNode:OnSubtitleAlignListClicked()
  local value = self.widgets.subtitleAlignList:getSelectedIndex() + 1
  if self.model.subtitleParam.curStringNum > 0 then
    local t = self.model.subtitleParam.paramSet[self.model.subtitleParam.curBtnIndex].slider[1]
    t.curval = value
  end
end

function ReplayTheaterSettingNode:OnSubtitleSizeListClicked()
  local value = self.widgets.subtitleSizeList:getSelectedIndex() + 1
  if self.model.subtitleParam.curStringNum > 0 then
    local t = self.model.subtitleParam.paramSet[self.model.subtitleParam.curBtnIndex].slider[2]
    t.curval = value
  end
end

function ReplayTheaterSettingNode:OnSubtitleDescEditLostFocus()
  self:UpdateSubtitleContent()
end

function ReplayTheaterSettingNode:OnSubtitleStartTimeTxtLostFocus()
  self:UpdateSubtitleTimeText()
end

function ReplayTheaterSettingNode:OnSubtitleEndTimeTxtLostFocus()
  self:UpdateSubtitleTimeText()
end

function ReplayTheaterSettingNode:OnSubtitleDescEditTextReturn()
  self:UpdateSubtitleContent()
end

function ReplayTheaterSettingNode:OnSubtitleStartTimeTxtReturn()
  self:UpdateSubtitleTimeText()
end

function ReplayTheaterSettingNode:OnSubtitleEndTimeTxtReturn()
  self:UpdateSubtitleTimeText()
end

function ReplayTheaterSettingNode:InitEffecsItemList()
  for index = 1, #self.model.specialEffectsList do
    local effectItem = self.widgets.effectItemList:getChildAt(index - 1)
    if effectItem then
      effectItem:setTitle(self.model.specialEffectsList[index])
      effectItem:setIcon("ui://ugc_replayTheaterFrame/" .. self.model.specialEffectsListIcon[index])
    end
  end
end

function ReplayTheaterSettingNode:EffectsInit()
  local num = GetRecordPkgManager():getEffectNum()
  self.model.specialEffectsParam.curBtnIndex = 1
  self.model.specialEffectsParam.curPlayingIndex = 0
  self.model.specialEffectsParam.sumSpecialEffectsNum = num
  self.model.specialEffectsParam.sumTime = GetRecordPkgManager():getTotalTime()
  self.model.specialEffectsParam.paramSet = nil
  self.model.specialEffectsParam.paramSet = {}
  for i = 1, num do
    local node = GetRecordPkgManager():getEffectByIndex(i - 1)
    table.insert(self.model.specialEffectsParam.paramSet, {
      start_time = node.start_time,
      continued_time = node.continued_time,
      effectid = node.effectid
    })
  end
end

function ReplayTheaterSettingNode:EffectsUpdate()
  self.settingStateController:setSelectedIndex(self.model.SETTING_TYPE.EFFECT)
  if self.model.specialEffectsParam.sumSpecialEffectsNum > 0 then
    table.sort(self.model.specialEffectsParam.paramSet, function(first, second)
      return first.start_time < second.start_time
    end)
    self.widgets.tabList:setNumItems(self.model.specialEffectsParam.sumSpecialEffectsNum)
    self.widgets.tabList:setSelectedIndex(self.model.specialEffectsParam.curBtnIndex - 1)
    self.effectsFrameController:setSelectedIndex(self.model.EFFECTSETTING_STATE.NORMAL)
  else
    self.widgets.tabList:setNumItems(0)
  end
  self:OnUpdateEffectSetting()
  if self.model.specialEffectsParam.sumSpecialEffectsNum <= 0 then
    self.effectsFrameController:setSelectedIndex(self.model.EFFECTSETTING_STATE.EMPTY)
  end
end

function ReplayTheaterSettingNode:OnUpdateEffectSetting()
  local paramSet = self.model.specialEffectsParam.paramSet[self.model.specialEffectsParam.curBtnIndex]
  if paramSet then
    self.widgets.effectItemList:setSelectedIndex(paramSet.effectid - 1)
    self.widgets.effectStartTimeTxt:setText(os.date("%M:%S", paramSet.start_time / 1000))
    self.widgets.effectEndTimeTxt:setText(os.date("%M:%S", (paramSet.start_time + paramSet.continued_time) / 1000))
  end
  if self.parent then
    self.parent:TimeShaftEffectUpdate(true)
  end
end

function ReplayTheaterSettingNode:AddEffects()
  if self.model.specialEffectsParam.sumSpecialEffectsNum >= self.model.itemMaxNum then
    return
  end
  local curTime = GetRecordPkgManager():getCurrentTime()
  local needAdd = true
  self:EffectsInit()
  for i = 1, #self.model.specialEffectsParam.paramSet do
    if curTime >= self.model.specialEffectsParam.paramSet[i].start_time and curTime <= self.model.specialEffectsParam.paramSet[i].start_time + self.model.specialEffectsParam.paramSet[i].continued_time then
      needAdd = false
      self.model.specialEffectsParam.curBtnIndex = i
      break
    end
  end
  if needAdd then
    local node = {}
    node.start_time = math.floor(curTime / 1000) * 1000
    node.continued_time = 5000
    node.effectid = 1
    table.insert(self.model.specialEffectsParam.paramSet, {
      start_time = node.start_time,
      continued_time = node.continued_time,
      effectid = node.effectid
    })
    table.sort(self.model.specialEffectsParam.paramSet, function(first, second)
      return first.start_time < second.start_time
    end)
    for i = 1, #self.model.specialEffectsParam.paramSet do
      if curTime >= self.model.specialEffectsParam.paramSet[i].start_time and curTime <= self.model.specialEffectsParam.paramSet[i].start_time + self.model.specialEffectsParam.paramSet[i].continued_time then
        self.model.specialEffectsParam.curBtnIndex = i
        break
      end
    end
    self.model.specialEffectsParam.sumSpecialEffectsNum = self.model.specialEffectsParam.sumSpecialEffectsNum + 1
  end
  self:EffectsUpdate()
end

function ReplayTheaterSettingNode:DeleteOneEffect()
  for i = 1, #self.model.specialEffectsParam.paramSet do
    if i == self.model.specialEffectsParam.curBtnIndex then
      self.model.specialEffectsParam.sumSpecialEffectsNum = math.max(0, self.model.specialEffectsParam.sumSpecialEffectsNum - 1)
      self.model.specialEffectsParam.curBtnIndex = math.max(1, self.model.specialEffectsParam.curBtnIndex - 1)
      table.remove(self.model.specialEffectsParam.paramSet, i)
      self:EffectsUpdate()
      break
    end
  end
end

function ReplayTheaterSettingNode:SaveEffects()
  GetRecordPkgManager():clearEffect()
  for i = 1, #self.model.specialEffectsParam.paramSet do
    local node = self.model.specialEffectsParam.paramSet[i]
    GetRecordPkgManager():setEffect(node.start_time, node.continued_time, node.effectid)
  end
end

function ReplayTheaterSettingNode:EffectsOnClose()
  self:EffectsInit()
  self:EffectsUpdate()
end

function ReplayTheaterSettingNode:EffectsSetTime()
  local paramSet = self.model.specialEffectsParam.paramSet[self.model.specialEffectsParam.curBtnIndex]
  local time1Txt = self.widgets.effectStartTimeTxt:getText()
  local time2Txt = self.widgets.effectEndTimeTxt:getText()
  if time1Txt and 0 < #time1Txt and time2Txt and 0 < #time2Txt then
    local sumSecond = math.floor(self.model.specialEffectsParam.sumTime / 1000)
    local time1 = ChangeString2Second(time1Txt)
    local time2 = ChangeString2Second(time2Txt)
    if not (time1 and time2) or sumSecond < time1 then
      return
    end
    if sumSecond < time2 then
      time2 = sumSecond
    end
    if time1 and time2 and 0 <= time1 and time1 <= time2 then
      paramSet.start_time = time1 * 1000
      paramSet.continued_time = (time2 - time1) * 1000
      self:EffectsUpdate()
    end
  end
end

function ReplayTheaterSettingNode:EffectSetContent(index)
  local paramSet = self.model.specialEffectsParam.paramSet[self.model.specialEffectsParam.curBtnIndex]
  paramSet.effectid = tonumber(index)
  self:EffectsUpdate()
end

function ReplayTheaterSettingNode:OnEffectItemListClicked()
  local selectedIndex = self.widgets.effectItemList:getSelectedIndex()
  self:EffectSetContent(selectedIndex + 1)
end

function ReplayTheaterSettingNode:OnEffectStartTimeTxtLostFocus()
  self:EffectsSetTime()
end

function ReplayTheaterSettingNode:OnEffectStartTimeTxtReturn()
  self:EffectsSetTime()
end

function ReplayTheaterSettingNode:OnEffectEndTimeTxtLostFocus()
  self:EffectsSetTime()
end

function ReplayTheaterSettingNode:OnEffectEndTimeTxtReturn()
  self:EffectsSetTime()
end

function ReplayTheaterSettingNode:InitMusicSelectFrame()
  self.widgets.selectMusicList:setNumItems(#self.model.t_Edit_music)
end

function ReplayTheaterSettingNode:MusicInit()
  local num = GetRecordPkgManager():getSoundNum()
  self.model.musicParam.curBtnIndex = 1
  self.model.musicParam.curPlayingIndex = 0
  self.model.musicParam.sumMusicNum = num
  self.model.musicParam.sumTime = GetRecordPkgManager():getTotalTime()
  self.model.musicParam.paramSet = nil
  self.model.musicParam.paramSet = {}
  for i = 1, num do
    local node = GetRecordPkgManager():getSoundByIndex(i - 1)
    table.insert(self.model.musicParam.paramSet, {
      start_time = node.start_time,
      continued_time = node.continued_time,
      content = node.content,
      loop = node.loop
    })
  end
end

function ReplayTheaterSettingNode:MusicUpdate()
  self.settingStateController:setSelectedIndex(self.model.SETTING_TYPE.HIDEALL)
  if self.model.musicParam.sumMusicNum > 0 then
    table.sort(self.model.musicParam.paramSet, function(first, second)
      return first.start_time < second.start_time
    end)
    self.widgets.tabList:setNumItems(self.model.musicParam.sumMusicNum)
    self.widgets.tabList:setSelectedIndex(self.model.musicParam.curBtnIndex - 1)
    self.settingStateController:setSelectedIndex(self.model.SETTING_TYPE.MUSIC)
  else
    self.widgets.tabList:setNumItems(0)
  end
  self:OnUpdateMusicSetting()
end

function ReplayTheaterSettingNode:OnUpdateMusicSetting()
  local paramSet = self.model.musicParam.paramSet[self.model.musicParam.curBtnIndex]
  if paramSet then
    self.widgets.musicBgmSelectBtn:setTitle(GetS(594) .. paramSet.content)
    self.widgets.musicStartTimeTxt:setText(os.date("%M:%S", paramSet.start_time / 1000))
    self.widgets.musicEndTimeTxt:setText(os.date("%M:%S", (paramSet.start_time + paramSet.continued_time) / 1000))
    self.widgets.musicLoopSwitch:setSelected(paramSet.loop == 1)
  end
  if self.parent then
    self.parent:TimeShaftMusicUpdate(true)
  end
end

function ReplayTheaterSettingNode:AddMusic()
  if self.model.musicParam.sumMusicNum >= self.model.itemMaxNum then
    return
  end
  local curTime = math.max(0, GetRecordPkgManager():getCurrentTime())
  local needAdd = true
  self:MusicInit()
  for i = 1, #self.model.musicParam.paramSet do
    if curTime >= self.model.musicParam.paramSet[i].start_time and curTime <= self.model.musicParam.paramSet[i].start_time + self.model.musicParam.paramSet[i].continued_time then
      needAdd = false
      self.model.musicParam.curBtnIndex = i
      break
    end
  end
  if needAdd then
    local node = {}
    node.start_time = math.floor(curTime / 1000) * 1000
    node.continued_time = 5000
    node.content = "1"
    node.loop = 1
    table.insert(self.model.musicParam.paramSet, {
      start_time = node.start_time,
      continued_time = node.continued_time,
      content = node.content,
      loop = node.loop
    })
    self.model.musicParam.sumMusicNum = self.model.musicParam.sumMusicNum + 1
    self.model.musicParam.curBtnIndex = #self.model.musicParam.paramSet
  end
  self:MusicUpdate()
end

function ReplayTheaterSettingNode:DeleteOneMusic()
  for i = 1, #self.model.musicParam.paramSet do
    if i == self.model.musicParam.curBtnIndex then
      self.model.musicParam.sumMusicNum = math.max(0, self.model.musicParam.sumMusicNum - 1)
      self.model.musicParam.curBtnIndex = math.max(1, self.model.musicParam.sumMusicNum - 1)
      table.remove(self.model.musicParam.paramSet, i)
      self:MusicUpdate()
      break
    end
  end
end

function ReplayTheaterSettingNode:SaveMusic()
  GetRecordPkgManager():clearSound()
  for i = 1, #self.model.musicParam.paramSet do
    local node = self.model.musicParam.paramSet[i]
    GetRecordPkgManager():setSound(node.start_time, node.continued_time, node.content, node.loop)
  end
end

function ReplayTheaterSettingNode:MusicOnClose()
  self:MusicInit()
  self:MusicUpdate()
end

function ReplayTheaterSettingNode:MusicSetTime()
  local paramSet = self.model.musicParam.paramSet[self.model.musicParam.curBtnIndex]
  local time1Txt = self.widgets.musicStartTimeTxt:getText()
  local time2Txt = self.widgets.musicEndTimeTxt:getText()
  if time1Txt and 0 < #time1Txt and time2Txt and 0 < #time2Txt then
    local sumSecond = math.floor(self.model.musicParam.sumTime / 1000)
    local time1 = ChangeString2Second(time1Txt)
    local time2 = ChangeString2Second(time2Txt)
    if not (time1 and time2) or sumSecond < time1 then
      return
    end
    if sumSecond < time2 then
      time2 = sumSecond
    end
    if time1 and time2 and 0 <= time1 and time1 <= time2 then
      paramSet.start_time = time1 * 1000
      paramSet.continued_time = (time2 - time1) * 1000
      self:MusicUpdate()
    end
  end
end

function ReplayTheaterSettingNode:MusicSetLoop(state)
  if #self.model.musicParam.paramSet > 0 then
    if state then
      self.model.musicParam.paramSet[self.model.musicParam.curBtnIndex].loop = 1
    else
      self.model.musicParam.paramSet[self.model.musicParam.curBtnIndex].loop = 0
    end
  end
end

function ReplayTheaterSettingNode:MusicSetContent(index)
  local paramSet = self.model.musicParam.paramSet[self.model.musicParam.curBtnIndex]
  paramSet.content = tostring(index)
  local path = self.model.t_Edit_music[index]
  local loop = false
  if paramSet.loop == "1" then
    loop = true
  end
  GetMusicManager():PlayMusic(path, loop)
  self:MusicUpdate()
end

function ReplayTheaterSettingNode:OnMusicBgmSelectBtnClicked(obj, context)
  self.curSelectBGMCheck = nil
  self.widgets.selectMusicFrame:setVisible(true)
end

function ReplayTheaterSettingNode:OnMusicLoopSwitchClicked(obj, context)
  local isSelected = self.widgets.musicLoopSwitch:isSelected()
  self:MusicSetLoop(isSelected)
end

function ReplayTheaterSettingNode:OnMusicStartTimeTxtLostFocus()
  self:MusicSetTime()
end

function ReplayTheaterSettingNode:OnMusicStartTimeTxtReturn()
  self:MusicSetTime()
end

function ReplayTheaterSettingNode:OnMusicEndTimeTxtLostFocus()
  self:MusicSetTime()
end

function ReplayTheaterSettingNode:OnMusicEndTimeTxtReturn()
  self:MusicSetTime()
end

function ReplayTheaterSettingNode:OnSelectMusicCloseBtnClicked()
  if self.curSelectBGMCheck then
    self.curSelectBGMCheck:setSelected(false)
    self.curSelectBGMCheck = nil
  end
  self.widgets.selectMusicFrame:setVisible(false)
end

function ReplayTheaterSettingNode:OnMusicSelectFrameMusicBtnClicked(index)
  self:MusicSetContent(index)
  if self.curSelectBGMCheck then
    self.curSelectBGMCheck:setSelected(false)
    self.curSelectBGMCheck = nil
  end
  self.widgets.selectMusicFrame:setVisible(false)
end

function ReplayTheaterSettingNode:OnPlaySelectFramePlayBtnClicked(index, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not item then
    return
  end
  local isSelected = item:isSelected()
  if isSelected then
    local path = self.model.t_Edit_music[index]
    if path then
      GetMusicManager():PlayMusic(path, true)
      if self.curSelectBGMCheck then
        self.curSelectBGMCheck:setSelected(false)
      end
      self.curSelectBGMCheck = item
    end
  else
    GetMusicManager():StopMusic()
  end
end
