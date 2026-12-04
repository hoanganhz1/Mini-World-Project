local ReplayTheaterView = Class("ReplayTheaterView", ClassList.UIBaseView)

function ReplayTheaterView:Create(param)
  return ClassList.ReplayTheaterView.new(param)
end

function ReplayTheaterView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
  end
end

function ReplayTheaterView:Refresh(isPreview)
  self.widgets.settingFrame:setVisible(false)
  if GetRecordPkgManager():isEdit() then
    if isPreview ~= nil then
      self.widgets.replayFrame:setVisible(not isPreview)
      self.widgets.previewFrame:setVisible(isPreview)
    end
  else
    self.widgets.replayFrame:setVisible(false)
    self.widgets.previewFrame:setVisible(true)
  end
end

function ReplayTheaterView:Reset()
end

function ReplayTheaterView:InitView()
  self.widgets = {}
  self.widgets.replayFrame = self.root:getChildByPath("replayFrame")
  self.widgets.previewFrame = self.root:getChildByPath("previewFrame")
  self.widgets.previewFrame:setVisible(false)
  self.widgets.rfCloseBtn = self.widgets.replayFrame:getChildByPath("CloseBtn")
  self.widgets.timerShaftFrame = self.widgets.replayFrame:getChildByPath("TimerShaftFrame")
  self.widgets.videoShortcut = self.widgets.replayFrame:getChildByPath("VideoShortcut")
  self.widgets.settingFrame = self.widgets.replayFrame:getChildByPath("SettingFrame")
  self.widgets.settingFrame:setVisible(false)
  self.widgets.stringFrame = self.root:getChildByPath("StringFrame")
  self.widgets.stringFrame:setVisible(true)
  self.widgets.shortcutItem_play = self.widgets.videoShortcut:getChildByPath("VideoShortcutItem1")
  self.widgets.shortcutItem_preview = self.widgets.videoShortcut:getChildByPath("VideoShortcutItem2")
  self.widgets.shortcutItem_addLens = self.widgets.videoShortcut:getChildByPath("VideoShortcutItem3")
  self.widgets.shortcutItem_editLens = self.widgets.videoShortcut:getChildByPath("VideoShortcutItem4")
  self.widgets.shortcutItem_editSubtitle = self.widgets.videoShortcut:getChildByPath("VideoShortcutItem5")
  self.widgets.shortcutItem_editMusic = self.widgets.videoShortcut:getChildByPath("VideoShortcutItem6")
  self.widgets.shortcutItem_editEffect = self.widgets.videoShortcut:getChildByPath("VideoShortcutItem7")
  self.widgets.shortcutTipsFrame = self.widgets.videoShortcut:getChildByPath("tipsFrame")
  self.widgets.addSpeedBtn = self.widgets.timerShaftFrame:getChildByPath("addSpeedBtn")
  self.widgets.subSpeedBtn = self.widgets.timerShaftFrame:getChildByPath("subSpeedBtn")
  self.widgets.speedDesc = self.widgets.timerShaftFrame:getChildByPath("speedDesc")
  self:InitShortcutItemForPlatform()
end

function ReplayTheaterView:SetVisible(flag)
  self.root:setVisible(flag)
end

function ReplayTheaterView:InitShortcutItemForPlatform()
  local shortcutItemList = {
    self.widgets.shortcutItem_play,
    self.widgets.shortcutItem_preview,
    self.widgets.shortcutItem_addLens,
    self.widgets.shortcutItem_editLens,
    self.widgets.shortcutItem_editSubtitle,
    self.widgets.shortcutItem_editMusic,
    self.widgets.shortcutItem_editEffect
  }
  local isMobile = GetClientInfo():isMobile()
  for index, value in ipairs(shortcutItemList) do
    if value then
      local valueControl = value:getController("cPlatform")
      if valueControl then
        valueControl:setSelectedIndex(isMobile and 1 or 0)
      end
    end
  end
end
