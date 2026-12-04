local QQMusicBuoyNodeRight = ClassEx("QQMusicBuoyNodeRight")

function QQMusicBuoyNodeRight:Init(param)
  if param then
    self.parent = param.parent
    self.rootNode = param.rootNode
    self.model = param.model
  end
end

function QQMusicBuoyNodeRight:InitUI()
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
          self.oldIcon = self.widget.musicIcon:getIcon()
          self.widget.musicIcon:setMaskTexture("miniui/miniworld/QQMusicPlayer_Mask.png")
        end
      end
      self.widget.scrollText = self.rootNode:getChild("scrollText")
      if self.widget.scrollText then
        self.widget.scrollList = self.widget.scrollText:getChild("list")
        if self.widget.scrollList then
          self.widget.scrollListItem = self.widget.scrollList:getChildAt(0)
        end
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
    end
    if self.rootNode.getWidth then
      self.data.width = self.rootNode:getWidth()
    end
    if self.rootNode.getHeight then
      self.data.height = self.rootNode:getHeight()
    end
  end
  self.STATE = {INSIDE = 0, OUTSIDE = 1}
  self.VOICESTATE = {VOICE = 0, MUTE = 1}
  self.PLAYSTATE = {STOP = 0, PLAY = 1}
  self.data.beginPos = {x = 0, y = 0}
  self.data.endPos = {x = 0, y = 0}
  self.data.minDragInterval = 20
  self.data.touchable = true
  self.data.angleSpeed = 3
  self.data.scrollTextSpeed = 3
  self.data.loadingSpeed = 10
  self.controller.musicBuoy:setSelectedIndex(self.STATE.OUTSIDE)
  self:OnStopMusic()
  self:RefreshOwner()
  if GetClientInfo():isPC() then
    self.rootNode:setScale(0.8, 0.8)
  end
  self:AdjustViewPosForIos()
end

function QQMusicBuoyNodeRight:OnRemove()
end

function QQMusicBuoyNodeRight:OnUpdate(deltaTime)
  self:DealTurningRecord()
  self:DealScrollText()
end

function QQMusicBuoyNodeRight:RefreshOwner()
end

function QQMusicBuoyNodeRight:OnDragMove()
  self.rootNode:setPosition(0, self.rootNode:getPositionY())
end

function QQMusicBuoyNodeRight:OnPlayMusic(info)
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
end

function QQMusicBuoyNodeRight:OnPauseMusic()
  if self.controller.buoyPlay then
    self.controller.buoyPlay:setSelectedIndex(self.PLAYSTATE.STOP)
  end
end

function QQMusicBuoyNodeRight:OnStopMusic()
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
end

function QQMusicBuoyNodeRight:OnTouchBegin(obj, context)
  if self.data.touchable and context.getInput then
    local evt = context:getInput()
    context:captureTouch()
    if evt and evt.getPosition then
      self.data.beginPos = evt:getPosition()
      self.data.lastPos = evt:getPosition()
    end
  end
end

function QQMusicBuoyNodeRight:OnTouchEnd(obj, context)
  if self.data.touchable and context.getInput then
    local evt = context:getInput()
    if evt and evt.getPosition then
      self.data.endPos = evt:getPosition()
      self:DealAdjuster()
    end
  end
end

function QQMusicBuoyNodeRight:OnTouchMove(obj, context)
  if self.data.touchable and context and context.getInput then
    local evt = context:getInput()
    if evt and evt.getPosition then
      local pos = evt:getPosition()
      if self.data.beginPos and math.abs(self.data.beginPos.y - pos.y) > 12 then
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
        self.rootNode:setPosition(GetScreenWidth(), y)
      end
      self.data.lastPos = evt:getPosition()
    end
  end
end

function QQMusicBuoyNodeRight:DealAdjuster()
  local chaX = self.data.endPos.x - self.data.beginPos.x
  local chaY = self.data.endPos.y - self.data.beginPos.y
  if not self.draging then
    self:OpenMusicPlayer()
  end
  self.draging = false
end

function QQMusicBuoyNodeRight:Shrink()
  if self.controller.musicBuoy and self.STATE.INSIDE ~= self.controller.musicBuoy:getSelectedIndex() then
    self.controller.musicBuoy:setSelectedIndex(self.STATE.INSIDE)
    if self.parent and self.parent.HideMask then
      self.parent:HideMask()
    end
  end
end

function QQMusicBuoyNodeRight:Stretch()
  if self.controller.musicBuoy and self.STATE.OUTSIDE ~= self.controller.musicBuoy:getSelectedIndex() then
    self.controller.musicBuoy:setSelectedIndex(self.STATE.OUTSIDE)
    if self.parent and self.parent.ShowMaskRight then
      self.parent:ShowMaskRight()
    end
  end
  GetInst("QQMusicPlayerManager"):StandReportEvent("SUAPENSION_WINDOW", "UnfoldWindows", "click")
  local volume = self.model:GetVolume()
  if self.PLAYSTATE.PLAY == self.controller.buoyPlay:getSelectedIndex() then
    if 0 == volume then
      GetInst("QQMusicPlayerManager"):StandReportEvent("SUAPENSION_WINDOW", "CloseMute", "view")
    else
      GetInst("QQMusicPlayerManager"):StandReportEvent("SUAPENSION_WINDOW", "OpenMute", "view")
    end
  end
end

function QQMusicBuoyNodeRight:OnMaskDown()
end

function QQMusicBuoyNodeRight:DealTurningRecord()
  if self.model and self.model:IsPlaying() and not self.model:IsLoading() and self.widget.record then
    local angle = self.widget.record:getRotation()
    angle = angle + self.data.angleSpeed
    if 360 < angle then
      angle = angle - 360
    end
    self.widget.record:setRotation(angle)
  end
end

function QQMusicBuoyNodeRight:DealScrollText()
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

function QQMusicBuoyNodeRight:OpenMusicPlayer()
  if self.parent and self.parent.OpenMusicPlayer then
    GetInst("QQMusicPlayerManager"):StandReportEventWithParam("MUSIC_PLAYER_CONTAINER", "RoomMusicPlay", "click")
    self.parent:OpenMusicPlayer()
  end
end

function QQMusicBuoyNodeRight:RefreshRecord(filePath)
  if self.widget.musicIcon then
    if filePath then
      self.widget.musicIcon:setIcon(filePath)
    elseif self.oldIcon then
      self.widget.musicIcon:setIcon(self.oldIcon)
    end
  end
end

function QQMusicBuoyNodeRight:AdjustViewPosForIos()
  if not GetClientInfo():isApple() then
    return
  end
  local iOSNotchHeight = 44
  local bckView = self.rootNode:getChild("n11")
  if bckView then
    bckView:setWidth(iOSNotchHeight + 358)
  end
  self.widget.record:setX(iOSNotchHeight + 8)
  self.widget.record:updateGearXYByPageId(0, iOSNotchHeight + 8, self.widget.record:getY())
  self.widget.record:updateGearXYByPageId(1, iOSNotchHeight + 255, self.widget.record:getY())
end

function QQMusicBuoyNodeRight:SetLoading(state)
  local titleNode = self.widget.scrollListItem:getChild("title")
  if state then
    self.oldText = titleNode:getText()
    titleNode:setText(GetS(25781))
  elseif self.oldText then
    titleNode:setText(self.oldText)
  end
end
