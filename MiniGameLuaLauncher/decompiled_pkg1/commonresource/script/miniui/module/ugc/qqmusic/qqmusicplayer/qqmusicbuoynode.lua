local QQMusicBuoyNode = ClassEx("QQMusicBuoyNode")

function QQMusicBuoyNode:Init(param)
  if param then
    self.parent = param.parent
    self.rootNode = param.rootNode
    self.model = param.model
  end
end

function QQMusicBuoyNode:InitUI()
  self.widget = {}
  self.data = {}
  self.controller = {}
  if self.rootNode then
    if self.rootNode.getController then
      self.controller.musicBuoy = self.rootNode:getController("MusicBuoy")
      self.controller.buoyPlay = self.rootNode:getController("BuoyPlay")
    end
    if self.rootNode.getChild then
      self.widget.record = self.rootNode:getChild("record")
      if self.widget.record then
        self.widget.musicIcon = self.widget.record:getChild("icon")
        if self.widget.musicIcon then
          self.oldIcon = "ui://QQMusicPlayer/icon_music_player_yellow1"
          self.widget.musicIcon:setIcon(self.oldIcon)
        end
      end
      self.widget.scrollText = self.rootNode:getChild("scrollText")
      if self.widget.scrollText then
        self.widget.scrollList = self.widget.scrollText:getChild("list")
        if self.widget.scrollList then
          self.widget.scrollListItem = self.widget.scrollList:getChildAt(0)
        end
      end
      self.widget.buttonVoice = self.rootNode:getChild("buttonVoice")
      if self.widget.buttonVoice then
        self.buttonVoiceController = self.widget.buttonVoice:getController("ButtonVoice")
        GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonVoice, UIEventType_Click, function(obj, context)
          self:OnButtonVoiceDown(obj, context)
        end)
      end
      self.widget.buttonScoll = self.rootNode:getChild("buttonScoll")
      if self.widget.buttonScoll then
        GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonScoll, UIEventType_TouchBegin, function(obj, context)
          self:OnTouchBegin(obj, context)
        end)
        GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonScoll, UIEventType_TouchEnd, function(obj, context)
          self:OnTouchEnd(obj, context)
        end)
        GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.buttonScoll, UIEventType_TouchMove, function(obj, context)
          self:OnTouchMove(obj, context)
        end)
      end
      self.widget.loading = self.rootNode:getChild("loading")
    end
    if self.rootNode.getWidth then
      self.data.width = self.rootNode:getWidth()
    end
    if self.rootNode.getHeight then
      self.data.height = self.rootNode:getHeight()
    end
  end
  self.STATE = {
    INSIDE = 0,
    OUTSIDE = 1,
    HIDE = 2
  }
  self.VOICESTATE = {VOICE = 0, MUTE = 1}
  self.PLAYSTATE = {STOP = 0, PLAY = 1}
  self.data.beginPos = {x = 0, y = 0}
  self.data.endPos = {x = 0, y = 0}
  self.data.minDragInterval = 20
  self.data.touchable = true
  self.data.angleSpeed = 3
  self.data.scrollTextSpeed = 3
  self.data.loadingSpeed = 10
  self:OnStopMusic()
  self:RefreshOwner()
  if GetClientInfo():isPC() then
    self.rootNode:setScale(0.8, 0.8)
  end
  self:AdjustViewPosForIos()
end

function QQMusicBuoyNode:OnRemove()
  if self.buoyTimer then
    GetInst("MiniUIScheduler"):unreg(self.buoyTimer)
    self.buoyTimer = nil
  end
  self.controller.musicBuoy:setSelectedIndex(self.STATE.INSIDE)
  self.isHandleEnterRoom = false
end

function QQMusicBuoyNode:OnUpdate(deltaTime)
  self:DealTurningRecord()
  self:DealScrollText()
end

function QQMusicBuoyNode:RefreshOwner()
end

function QQMusicBuoyNode:OnDragMove()
  self.rootNode:setPosition(0, self.rootNode:getPositionY())
end

function QQMusicBuoyNode:OnPlayMusic(info)
  if self.widget.scrollListItem then
    local titleNode = self.widget.scrollListItem:getChild("title")
    if titleNode and info.song_name and info.singer_name then
      titleNode:setAlpha(1)
      titleNode:setText("" .. info.song_name .. " - " .. info.singer_name)
    end
  end
  if self.controller.buoyPlay then
    self.controller.buoyPlay:setSelectedIndex(self.PLAYSTATE.PLAY)
  end
  if self.widget.buttonVoice then
    self.widget.buttonVoice:setVisible(true)
  end
end

function QQMusicBuoyNode:OnPauseMusic()
  if self.controller.buoyPlay then
    self.controller.buoyPlay:setSelectedIndex(self.PLAYSTATE.STOP)
  end
  if self.widget.buttonVoice then
    self.widget.buttonVoice:setVisible(true)
  end
end

function QQMusicBuoyNode:OnStopMusic()
  if tolua.isnull(self.rootNode) then
    return
  end
  self.oldText = nil
  self:SetLoading(false)
  local titleNode = self.widget.scrollListItem:getChild("title")
  if titleNode then
    titleNode:setAlpha(0.5)
    titleNode:setText(GetS(37002))
  end
  if self.widget.record then
    self.widget.record:setRotation(0)
  end
  if self.controller.buoyPlay then
    self.controller.buoyPlay:setSelectedIndex(self.PLAYSTATE.STOP)
  end
  if self.widget.buttonVoice then
    self.widget.buttonVoice:setVisible(false)
  end
end

function QQMusicBuoyNode:OnTouchBegin(obj, context)
  if self.data.touchable and context.getInput then
    local evt = context:getInput()
    context:captureTouch()
    if evt and evt.getPosition then
      self.data.beginPos = evt:getPosition()
      self.data.lastPos = evt:getPosition()
    end
  end
end

function QQMusicBuoyNode:OnTouchEnd(obj, context)
  if self.data.touchable and context.getInput then
    local evt = context:getInput()
    if evt and evt.getPosition then
      self.data.endPos = evt:getPosition()
      self:DealAdjuster()
    end
  end
end

function QQMusicBuoyNode:OnTouchMove(obj, context)
  if self.data.touchable and context and context.getInput then
    local evt = context:getInput()
    if evt and evt.getPosition then
      local pos = evt:getPosition()
      if self.data.beginPos and math.abs(self.data.beginPos.y - pos.y) > 12 and self.STATE.INSIDE == self.controller.musicBuoy:getSelectedIndex() then
        self.draging = true
      end
      if self.data.lastPos and self.draging then
        local y = self.rootNode:getPosition().y - self.data.lastPos.y + pos.y
        local miny = 0
        if y < miny then
          y = miny
        end
        local maxy = GetScreenHeight() - (self.data.height or 0)
        if y > maxy then
          y = maxy
        end
        self.rootNode:setPosition(0, y)
      end
      self.data.lastPos = evt:getPosition()
    end
  end
end

function QQMusicBuoyNode:DealAdjuster()
  local chaX = self.data.endPos.x - self.data.beginPos.x
  local chaY = self.data.endPos.y - self.data.beginPos.y
  if math.abs(chaX) > self.data.minDragInterval and math.abs(chaX) > math.abs(chaY) then
    if 0 < chaX then
      self:Stretch()
    else
      self:Shrink()
      GetInst("QQMusicPlayerManager"):StandReportEvent("SUAPENSION_WINDOW", "PackUpWindows", "click")
    end
  elseif not self.draging then
    if self.controller.musicBuoy and self.STATE.INSIDE == self.controller.musicBuoy:getSelectedIndex() then
      self:Stretch()
    else
      self:OpenMusicPlayer()
      self:Shrink()
    end
  end
  self.draging = false
end

function QQMusicBuoyNode:Shrink()
  if self.controller.musicBuoy and self.STATE.INSIDE ~= self.controller.musicBuoy:getSelectedIndex() then
    self.controller.musicBuoy:setSelectedIndex(self.STATE.INSIDE)
    if self.parent and self.parent.HideMask then
      self.parent:HideMask()
    end
  end
end

function QQMusicBuoyNode:Stretch()
  if self.controller.musicBuoy and self.STATE.OUTSIDE ~= self.controller.musicBuoy:getSelectedIndex() then
    self.controller.musicBuoy:setSelectedIndex(self.STATE.OUTSIDE)
    if self.parent and self.parent.ShowMask then
      self.parent:ShowMask()
    end
  end
  GetInst("QQMusicPlayerManager"):StandReportEvent("SUAPENSION_WINDOW", "UnfoldWindows", "click")
  local volume = self.model:GetVolume()
end

function QQMusicBuoyNode:OnMaskDown()
  self:Shrink()
end

function QQMusicBuoyNode:DealTurningRecord()
  if self.model and self.model:IsPlaying() and not self.model:IsLoading() and self.widget.record then
    local angle = self.widget.record:getRotation()
    angle = angle + self.data.angleSpeed
    if 360 < angle then
      angle = angle - 360
    end
    self.widget.record:setRotation(angle)
  end
  if self.widget.loading and self.widget.loading:isVisible() then
    local angle = self.widget.loading:getRotation()
    angle = angle + self.data.loadingSpeed
    if 360 < angle then
      angle = angle - 360
    end
    self.widget.loading:setRotation(angle)
  end
end

function QQMusicBuoyNode:DealScrollText()
  if self.widget.scrollListItem then
    local width = self.widget.scrollListItem:getWidth()
    local listwidth = self.widget.scrollList:getWidth()
    if width < listwidth then
      self.widget.scrollListItem:setPosition(0, 0)
      return
    end
    local pos = self.widget.scrollListItem:getPosition()
    local x = pos.x - self.data.scrollTextSpeed
    if x < -width then
      x = listwidth
    end
    self.widget.scrollListItem:setPosition(x, pos.y)
  end
end

function QQMusicBuoyNode:OnButtonVoiceDown()
  if self.buttonVoiceController and self.model then
    if self.VOICESTATE.VOICE == self.buttonVoiceController:getSelectedIndex() then
      self.buttonVoiceController:setSelectedIndex(self.VOICESTATE.MUTE)
      self.model:SetVolume(0)
    else
      self.buttonVoiceController:setSelectedIndex(self.VOICESTATE.VOICE)
      self.model:SetVolume(1)
    end
    if self.parent then
      self.parent:OnButtonVoice()
    end
  end
end

function QQMusicBuoyNode:OpenMusicPlayer()
  if self.parent and self.parent.OpenMusicPlayer then
    if self.buoyTimer then
      GetInst("QQMusicPlayerManager"):StandReportEventWithParam("SUAPENSION_WINDOW", "PlayingPush", "click")
    else
      GetInst("QQMusicPlayerManager"):StandReportEventWithParam("SUAPENSION_WINDOW", "EntermMusicPlayer", "click")
    end
    self.parent:OpenMusicPlayer()
  end
end

function QQMusicBuoyNode:RefreshRecord(filePath)
  if self.widget.musicIcon then
    if filePath then
      self.widget.musicIcon:setIcon(filePath)
    elseif self.oldIcon then
      self.widget.musicIcon:setIcon(self.oldIcon)
    end
  end
end

function QQMusicBuoyNode:AdjustViewPosForIos()
end

function QQMusicBuoyNode:SetLoading(state)
  self.widget.buttonVoice:setVisible(not state)
  self.widget.loading:setVisible(state)
  local titleNode = self.widget.scrollListItem:getChild("title")
  if state then
    self.oldText = titleNode:getText()
    titleNode:setText(GetS(25781))
  elseif self.oldText then
    titleNode:setText(self.oldText)
  end
end

function QQMusicBuoyNode:RefreshEnterRoom()
  if self.model and self.parent and self.parent:GetOpenStatus() == 1 then
    local gameLeaderUin = ClientCurGame:getGameLeaderUin() or 0
    if 0 < gameLeaderUin and not self.isHandleEnterRoom then
      self.isHandleEnterRoom = true
      if not self.model:IsMusicListEmpty() then
        self:PopupBuoy()
        GetInst("QQMusicPlayerManager"):StandReportEvent("SUAPENSION_WINDOW", "PackUpWindows", "click")
      else
        local canShow = self.parent:GetIsAllowAddMusic() or not self.parent:IsClientPlayer()
        if canShow then
          self.controller.musicBuoy:setSelectedIndex(self.STATE.INSIDE)
        else
          self.controller.musicBuoy:setSelectedIndex(self.STATE.HIDE)
        end
      end
    end
  end
end

function QQMusicBuoyNode:OnLeaderRefreshNotify()
  if self.model and self.parent and self.parent:GetOpenStatus() == 1 and not self.isHandleEnterRoom then
    self.isHandleEnterRoom = true
    self:PopupBuoy()
  end
end

function QQMusicBuoyNode:PopupBuoy()
  self.rootNode:setVisible(true)
  if self.buoyTimer then
    GetInst("MiniUIScheduler"):unreg(self.buoyTimer)
    self.buoyTimer = nil
  end
  self.controller.musicBuoy:setSelectedIndex(self.STATE.OUTSIDE)
  self.buoyTimer = GetInst("MiniUIScheduler"):regGloabel(function()
    local canShow = self.parent:GetIsAllowAddMusic() or not self.parent:IsClientPlayer()
    if canShow then
      self.controller.musicBuoy:setSelectedIndex(self.STATE.INSIDE)
    else
      self.controller.musicBuoy:setSelectedIndex(self.STATE.HIDE)
    end
  end, 5, 1, nil, false)
end

function QQMusicBuoyNode:OnChangeMusic()
  if self.model and self.parent and self.parent:GetOpenStatus() == 1 then
    self:PopupBuoy()
  end
end

function QQMusicBuoyNode:RefreshAllowInset()
  if self.model and self.parent and self.parent:GetOpenStatus() == 1 then
    local canShow = self.parent:GetIsAllowAddMusic() or not self.parent:IsClientPlayer()
    if not canShow then
      self.controller.musicBuoy:setSelectedIndex(self.STATE.HIDE)
    else
      self.controller.musicBuoy:setSelectedIndex(self.STATE.INSIDE)
      self.rootNode:setVisible(true)
    end
  end
end
