local MidiMusicView = Class("MidiMusicView", ClassList.UIBaseView)

function MidiMusicView:Create(param)
  return ClassList.MidiMusicView.new(param)
end

function MidiMusicView:Init(param)
  self.super:Init(param)
  self.root = param.root
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(20)
  self.root:makeFullScreen()
end

function MidiMusicView:InitUI(param)
  self.data = {}
  self.parent = param.parent
  self.model = param.model
  self.data.musicAllTime = self.model:GetTime() / 1000
  self.data.musicPlayTime = 0
  self.data.interval = 0
  self.widget = {}
  self.widget.playing = self.root:getChild("m_Playing")
  self.widget.add = self.root:getChild("m_Add")
  self.widget.top = self.root:getChild("m_Top")
  self.widget.help = self.root:getChild("m_Help")
  self.widget.list = self.root:getChild("m_list")
  self.widget.buttom = self.root:getChild("m_buttom")
  self.BUTTONSTATE = {STOP = 0, PLAY = 1}
  self.PLAYTYPE = {
    ALL = 1,
    STRACK = 2,
    STOP = 3
  }
  self.MAINKEYTYPE = {EMPTY = 0, FULL = 1}
  self.PLAY_ALL_INDEX = -9
  self.selectItem = nil
  self.selectMain = nil
  self.selectDrop = nil
  self.allState = false
  self.dropbkg = nil
  if self.widget.playing:getChild("allTime") then
    self.widget.playing:getChild("allTime"):setText(self:FormatTime(self.data.musicAllTime))
  end
  local parameter = self.model:GetIncomingParam()
  if self.parent:GetPlayType() == self.PLAYTYPE.ALL then
    self.parent:midiPlay2dPreview(parameter.path)
    self.parent:midiPause2dPrevew()
  end
  self.parent:SetPlayingTrack(self.PLAY_ALL_INDEX)
  self.parent:SetPlayType(self.PLAYTYPE.STOP)
  if self.widget.help then
    local title = self.widget.help:getChild("explain")
    if title then
      title:setText(GetS(120105))
    end
    local title1 = self.widget.help:getChild("explain2")
    if title1 then
      title1:setText(GetS(120106))
    end
  end
  if self.widget.top then
    local title = self.widget.top:getChild("name")
    if title then
      title:setText(GetS(120108))
    end
  end
  if self.widget.buttom then
    local title = self.widget.buttom:getChild("title")
    if title then
      title:setText(GetS(120107))
    end
  end
  self.midiList = {}
  self.buttonPlaying = self.widget.playing:getChild("play")
  if self.buttonPlaying then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.buttonPlaying, UIEventType_Click, function(obj, context)
      local playType = self.parent:GetPlayType()
      local parameter = self.model:GetIncomingParam()
      local trackCode = self.model:GetMidiTrackCode()
      if self.buttonPlaying:getController("ButtonPlay"):getSelectedIndex() == 0 then
        local playIdx = self.parent:GetPlayingTrack()
        if playIdx == self.PLAY_ALL_INDEX then
          self.parent:midiPlay2dPreview(parameter.path)
          local position = math.floor(self.data.musicPlayTime * 1000)
          self.parent:midiSeekPos2dPreview(position)
          self.parent:SetPlayType(self.PLAYTYPE.ALL)
        else
          self.parent:midiPlay2dPreview(parameter.path, playIdx - 1, trackCode[playIdx])
          local position = math.floor(self.data.musicPlayTime * 1000)
          self.parent:midiSeekPos2dPreview(position)
          self.parent:SetPlayType(self.PLAYTYPE.STRACK)
        end
      else
        self.parent:SetPlayType(self.PLAYTYPE.STOP)
      end
      self:RefreshButtonState_2()
    end)
  end
  self:showName()
  self.buttonPlayList = self.widget.list:getChild("midiList")
  self.playAll = self.widget.buttom:getChild("buttonPlayAll")
  if self.playAll then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.playAll, UIEventType_Click, function(obj, context)
      local parameter = self.model:GetIncomingParam()
      if self.parent:GetPlayingTrack() == self.PLAY_ALL_INDEX then
        self.parent:midiPlay2dPreview(parameter.path)
        local position = math.floor(self.data.musicPlayTime * 1000)
        self.parent:midiSeekPos2dPreview(position)
      else
        self.data.musicPlayTime = 0
        self.parent:midiPlay2dPreview(parameter.path)
        if self.selectItem ~= nil then
          self.selectItem:getChild("n28"):setVisible(true)
          self.selectItem:getChild("selectbkg"):setVisible(false)
          self.selectItem:getChild("play"):getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.STOP)
        end
      end
      if self.playAll:getController("ButtonPlay"):getSelectedIndex() == self.BUTTONSTATE.STOP then
        self.parent:midiResume2dPrevew()
        self:RefreshButtonState(self.model.PLAYSTATE.PLAY)
        self.playAll:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
        self.parent:SetPlayType(self.PLAYTYPE.ALL)
        self.parent:SetPlayingTrack(self.PLAY_ALL_INDEX)
      else
        self.parent:midiPause2dPrevew()
        self:RefreshButtonState(self.model.PLAYSTATE.STOP)
        self.playAll:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.STOP)
        self.parent:SetPlayType(self.PLAYTYPE.STOP)
      end
      self:showName()
    end)
  end
  if self.buttonPlayList then
    GetInst("MiniUIComponents"):setCallback(self.buttonPlayList, "GList.itemRenderer", function(comp, idx, obj)
      self:RenderItemNode(idx, obj)
    end)
  end
  self.buttonClose = self.widget.top:getChild("buttonClose")
  if self.buttonClose then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.buttonClose, UIEventType_Click, function(obj, context)
      local parameter = self.model:GetIncomingParam()
      if parameter.callback then
        parameter.callback(false)
      end
      self.parent:midiPause2dPrevew()
      self.parent:OnClose()
    end)
  end
  self.progress = tolua.cast(self.widget.playing:getChild("progress"), "miniui.GSlider")
  if self.progress then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.progress, UIEventType_Changed, function(obj, context)
      self:ChangeTime(obj, context)
    end)
  end
  local buttonGrip = self.progress:getChild("grip")
  if buttonGrip then
    GetInst("MiniUIEventDispatcher"):addEventListener(buttonGrip, UIEventType_TouchEnd, function(obj, context)
      local position = math.floor(self.data.musicPlayTime * 1000)
      self.parent:midiSeekPos2dPreview(position)
      if not self.parent:GetPlayingTrack() or self.parent:GetPlayingTrack() == self.PLAY_ALL_INDEX then
        self.playAll:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
        self.buttonPlaying:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
      else
        self.selectItem:getChild("play"):getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
        self.buttonPlaying:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
      end
    end)
  end
  self.buttonMask = self.root:getChild("mask")
  if self.buttonMask then
    self.buttonMask:SetFrameStrata(FS_HIGH)
    self.buttonMask:SetFrameLevel(49)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.buttonMask, UIEventType_TouchBegin, function(obj, context)
      self.selectDrop:getController("buttonDrop"):setSelectedIndex(0)
      self.buttonMask:setVisible(false)
      self.dropbkg:setVisible(false)
      GRoot:getInstance():hidePopup(self:GetStateComboboxPopup())
    end)
  end
  if self.widget.add then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widget.add, UIEventType_Click, function(obj, context)
      local parameter = self.model:GetIncomingParam()
      if parameter.callback then
        parameter.callback(true)
      end
      self.parent:midiPause2dPrevew()
      self.parent:OnClose()
      standReportEvent("3403", "MIDI_UPLOAD", "ImportButton", "click")
    end)
  end
  self:RefreshTime()
end

function MidiMusicView:RefreshTime()
  if self.widget.playing:getChild("playingTime") then
    self.widget.playing:getChild("playingTime"):setText(self:FormatTime(self.data.musicPlayTime))
  end
end

function MidiMusicView:OnUpdata(deltaTime)
  self:DealProgress(deltaTime)
end

function MidiMusicView:FormatTime(time)
  if self.data.musicAllTime and self.data.musicAllTime >= 3600 then
    return self:FormatTimeWithHour(time)
  else
    return self:FormatTimeNoHour(time)
  end
end

function MidiMusicView:FormatTimeNoHour(time)
  time = math.floor(time)
  local hour = math.floor(time / 3600)
  time = time % 3600
  local minute = math.floor(time / 60)
  time = time % 60
  local second = time
  local minuteStr = tostring(minute)
  if minute < 10 then
    minuteStr = "0" .. tostring(minute)
  end
  local secondStr = tostring(second)
  if second < 10 then
    secondStr = "0" .. tostring(second)
  end
  return minuteStr .. ":" .. secondStr
end

function MidiMusicView:FormatTimeWithHour(time)
  time = math.floor(time)
  local hour = math.floor(time / 3600)
  time = time % 3600
  local minute = math.floor(time / 60)
  time = time % 60
  local second = time
  local minuteStr = tostring(minute)
  local hourStr = tostring(hour)
  if hour < 10 then
    hourStr = "0" .. tostring(hour)
  end
  if minute < 10 then
    minuteStr = "0" .. tostring(minute)
  end
  local secondStr = tostring(second)
  if second < 10 then
    secondStr = "0" .. tostring(second)
  end
  return hourStr .. ":" .. minuteStr .. ":" .. secondStr
end

function MidiMusicView:DealProgress(deltaTime)
  if self.model:IsPlaying() then
    self.data.musicPlayTime = self.data.musicPlayTime + deltaTime
    if self.data.musicPlayTime > self.data.musicAllTime then
      self.data.musicPlayTime = 0
      self.widget.playing:getChild("playingTime"):setText(self:FormatTime(self.data.musicPlayTime))
      self:RefreshButtonState_2()
    end
    self.data.interval = self.data.interval + 0.1
    if self.data.interval >= 1 then
      self:RefreshTime()
      self.data.interval = 0
    end
    local number = self.data.musicPlayTime / self.data.musicAllTime
    self.progress:setValue(number * 100)
  end
end

function MidiMusicView:ChangeTime(obj, context)
  local percentage = obj:getValue() / 100
  self.data.musicPlayTime = percentage * self.data.musicAllTime
  if self.widget.playing:getChild("playingTime") then
    self.widget.playing:getChild("playingTime"):setText(self:FormatTime(self.data.musicPlayTime))
    if self.widget.playing:getChild("play"):getController("ButtonPlay"):getSelectedIndex() == 0 then
      self.parent:midiPause2dPrevew()
    end
  end
end

function MidiMusicView:RefreshButtonState(state)
  local parameter = self.model:GetIncomingParam()
  if self.allState == false and self.parent:GetPlayType() == self.PLAYTYPE.ALL then
    self.parent:midiPlay2dPreview(parameter.path)
    self.allState = true
  end
  if state == self.model.PLAYSTATE.PLAY then
    self.buttonPlaying:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
    self.parent:midiResume2dPrevew()
    self.model:SetPlayState(self.model.PLAYSTATE.PLAY)
  else
    self.buttonPlaying:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.STOP)
    self.parent:midiPause2dPrevew()
    self.model:SetPlayState(self.model.PLAYSTATE.STOP)
  end
  self.parent:OnButtonStateChange(state)
end

function MidiMusicView:RefreshButtonState_2()
  local playType = self.parent:GetPlayType()
  local playIdx = self.parent:GetPlayingTrack()
  if self.buttonPlaying:getController("ButtonPlay"):getSelectedIndex() == self.BUTTONSTATE.STOP then
    self:RefreshButtonState(self.model.PLAYSTATE.PLAY)
    if playIdx == self.PLAY_ALL_INDEX then
      self.playAll:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
    else
      self.selectItem:getChild("play"):getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
    end
  else
    self:RefreshButtonState(self.model.PLAYSTATE.STOP)
    if playIdx == self.PLAY_ALL_INDEX then
      self.playAll:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.STOP)
    else
      self.selectItem:getChild("play"):getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.STOP)
    end
  end
end

function MidiMusicView:RefreshMidiList(midiList)
  local count = #midiList
  self.buttonPlayList:setNumItems(count)
end

function MidiMusicView:RenderItemNode(idx, obj)
  idx = idx or arg1
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  local itemNode = obj or tolua.cast(arg2, "miniui.GButton")
  if self.parent then
    local data = self.parent:GetMidiDataByIndex(idx)
    self:RefreshMidiListItem(itemNode, idx, data)
  end
end

function MidiMusicView:RefreshMidiListItem(itemNode, idx, data)
  local parameter = self.model:GetIncomingParam()
  if itemNode then
    local selectbkg = itemNode:getChild("selectbkg")
    local buttonmain = itemNode:getChild("main")
    local buttonplay = itemNode:getChild("play")
    local number = itemNode:getChild("number")
    local Icon = itemNode:getChild("icon")
    local Name = itemNode:getChild("name")
    local Drop = itemNode:getChild("drop")
    local normalbkg = itemNode:getChild("n28")
    local dropbkg = itemNode:getChild("n31")
    local Mask = itemNode:getChild("n33")
    local unUse = itemNode:getChild("n34")
    if buttonplay then
      if buttonplay.buttonkey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(buttonplay, buttonplay.buttonkey)
        buttonplay.buttonkey = nil
      end
      buttonplay.buttonkey = GetInst("MiniUIEventDispatcher"):addEventListener(buttonplay, UIEventType_Click, function(obj, context)
        local trackCode = self.model:GetMidiTrackCode()
        if self.selectItem ~= nil and self.selectItem:getChild("play") ~= obj then
          self.data.musicPlayTime = 0
          self.selectItem:getChild("n28"):setVisible(true)
          self.selectItem:getChild("selectbkg"):setVisible(false)
          self.selectItem:getChild("play"):getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.STOP)
        end
        if self.parent:GetPlayType() == self.PLAYTYPE.ALL then
          self.data.musicPlayTime = 0
          self.playAll:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.STOP)
        end
        if buttonplay:getController("ButtonPlay"):getSelectedIndex() == self.BUTTONSTATE.STOP then
          self.parent:SetPlayType(self.PLAYTYPE.STRACK)
          self.parent:midiPlay2dPreview(parameter.path, idx - 1, trackCode[idx])
          if self.parent:GetPlayingTrack() == idx then
            self.parent:midiSeekPos2dPreview(self.data.musicPlayTime * 1000)
          else
            self.data.musicPlayTime = 0
          end
          self:RefreshButtonState(self.model.PLAYSTATE.PLAY)
          self.parent:SetPlayingTrack(idx)
          self.selectItem = itemNode
          self.selectItem:getChild("selectbkg"):setVisible(true)
          self.selectItem:getChild("n28"):setVisible(false)
          self.selectItem:getChild("play"):getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
          buttonplay:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
        else
          self:RefreshButtonState(self.model.PLAYSTATE.STOP)
          self.parent:SetPlayType(self.PLAYTYPE.STOP)
          buttonplay:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.STOP)
        end
        self:showName(idx, data)
        standReportEvent("3403", "MIDI_UPLOAD", "SingleTrackPlayButton", "click")
      end)
    end
    if buttonmain then
      if idx - 1 == self.model.data.MainTrack then
        buttonmain:getController("c1"):setSelectedIndex(self.MAINKEYTYPE.FULL)
        self.selectMain = buttonmain
      end
      if buttonmain.buttonkey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(buttonmain, buttonmain.buttonkey)
        buttonmain.buttonkey = nil
      end
      buttonmain.buttonkey = GetInst("MiniUIEventDispatcher"):addEventListener(buttonmain, UIEventType_Click, function(obj, context)
        if self.selectMain ~= nil then
          self.selectMain:getController("c1"):setSelectedIndex(self.MAINKEYTYPE.EMPTY)
        end
        local mainState = g_MidiFileInfo:setThemeTrackID(parameter.path, idx - 1)
        if mainState then
        end
        buttonmain:getController("c1"):setSelectedIndex(self.MAINKEYTYPE.FULL)
        self.selectMain = buttonmain
        standReportEvent("3403", "MIDI_UPLOAD", "MainTrackMarkButton", "click")
      end)
      if self.model.data.TrackCode[idx] == -1 then
        buttonmain:getController("c1"):setSelectedIndex(2)
      end
    end
    if number and idx then
      number:setText(idx)
    end
    local suppuortTrack = self.model:IsSupportInstrumentCode(self.model.data.TrackCode[idx])
    if self.model.data.TrackCode[idx] == -1 then
      if Icon then
        Icon:setIcon("ui://MIDIMusic/icon_nothing")
        Icon:setAlpha(0.5)
      end
      if Mask then
        Mask:setVisible(true)
        if Mask.buttonkey then
          GetInst("MiniUIEventDispatcher"):removeEventListener(Mask, buttonplay.buttonkey)
          Mask.buttonkey = nil
        end
        Mask.buttonkey = GetInst("MiniUIEventDispatcher"):addEventListener(Mask, UIEventType_Click, function(obj, context)
          ShowGameTips(GetS(120117))
        end)
      end
      if unUse and buttonplay then
        unUse:setVisible(true)
        buttonplay:setVisible(false)
      end
      if data and idx and Name then
        local str = GetS(120118)
        if str then
          Name:setText(data[idx] .. str)
        end
        Name:setColor({
          r = 199,
          b = 199,
          g = 199
        })
      end
      if normalbkg then
        normalbkg:setColor({
          r = 230,
          b = 229,
          g = 229
        })
      end
      if number then
        number:setColor({
          r = 199,
          b = 199,
          g = 199
        })
      end
    end
    if suppuortTrack then
      if Icon then
        Icon:setAlpha(1)
        local trackIcon = self.model:GetMidiTrackIcon()
        if trackIcon[idx] then
          Icon:setIcon("ui://MIDIMusic/" .. trackIcon[idx])
        end
      end
      if data and idx and Name then
        Name:setColor({
          r = 55,
          b = 54,
          g = 51
        })
        Name:setText(data[idx])
      end
    else
      if Icon then
        Icon:setIcon("ui://MIDIMusic/icon_nothing")
        Icon:setAlpha(0.5)
        if self.model.data.TrackCode[idx] ~= -1 then
          Icon:setColor({
            r = 199,
            b = 199,
            g = 199
          })
        end
      end
      if data and idx and Name then
        local str = GetS(120118)
        if str then
          Name:setText(data[idx] .. str)
        end
        Name:setColor({
          r = 117,
          b = 117,
          g = 117
        })
        if self.model.data.TrackCode[idx] == -1 then
          Name:setColor({
            r = 199,
            b = 199,
            g = 199
          })
        end
      end
    end
    if Drop then
      if Drop.buttonkey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(Drop, Drop.buttonkey)
        Drop.buttonkey = nil
      end
      if self.model.data.TrackCode[idx] == -1 then
        Drop:getController("buttonDrop"):setSelectedIndex(2)
      end
      Drop.buttonkey = GetInst("MiniUIEventDispatcher"):addEventListener(Drop, UIEventType_Click, function(obj, context)
        local supportNum = self.model:CountSupportInstrument()
        self.buttonMask:setVisible(true)
        GRoot:getInstance():showPopup(self:GetStateComboboxPopup())
        Drop:getController("buttonDrop"):setSelectedIndex(1)
        dropbkg:setVisible(true)
        self.selectDrop = Drop
        self.dropbkg = dropbkg
        local pupUp = self:GetStateComboboxPopup():getContentPane()
        if pupUp then
          local list = pupUp:getChild("list")
          if list then
            list:removeChildren()
            local datas, b_sort = self.model:GetSupportInstrumentList(data[idx])
            local log = false
            for i, value in ipairs(datas) do
              if self.model.data.oldTrackList[idx].TrackCode == value.TrackCode then
                log = true
              end
            end
            if log == false then
              if self.model.data.TrackCode[idx] == self.model.data.oldTrackList[idx].TrackCode then
                table.insert(datas, 1, self.model.data.oldTrackList[idx])
              else
                table.insert(datas, 2, self.model.data.oldTrackList[idx])
              end
            end
            for key, value in ipairs(datas) do
              local item = list:addItemFromPool()
              local begini = string.find(value.Name, "%(")
              local tmpStr = begini == nil and value.Name or string.sub(value.Name, 1, begini - 1)
              local begini1 = string.find(data[idx], "%(")
              local tmpStr2 = begini1 == nil and data[idx] or string.sub(data[idx], 1, begini1 - 1)
              if tmpStr == tmpStr2 then
                item:getChild("yes"):setVisible(true)
                item:getChild("bkg"):setVisible(false)
              end
              local support = self.model:IsSupportInstrumentCode(value.TrackCode)
              if support == false then
                item:getChild("icon"):setColor({
                  r = 199,
                  b = 199,
                  g = 199
                })
              end
              if item.buttonkey then
                GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.buttonkey)
                item.buttonkey = nil
              end
              item.buttonkey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
                if value.Name then
                  Name:setColor({
                    r = 55,
                    b = 54,
                    g = 51
                  })
                  Name:setText(value.Name)
                  self.model.data.MidiList[idx] = value.Name
                  if self.parent:GetPlayingTrack() == idx and self.parent:GetPlayType() == self.PLAYTYPE.STRACK then
                    self.widget.playing:getChild("name"):setText(GetS(120119) .. idx)
                    self.parent:midiPlay2dPreview(parameter.path, idx - 1, value.TrackCode)
                    local position = math.floor(self.data.musicPlayTime * 1000)
                    self.parent:midiSeekPos2dPreview(position)
                    if self.parent:GetPlayType() == self.PLAYTYPE.STRACK then
                      self.buttonPlaying:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
                      buttonplay:getController("ButtonPlay"):setSelectedIndex(self.BUTTONSTATE.PLAY)
                    end
                  end
                end
                if value.Icon then
                  Icon:setIcon("ui://MIDIMusic/" .. value.Icon)
                  Icon:setAlpha(1)
                  self.model.data.TrackIcon[idx] = value.Icon
                end
                if value.TrackCode then
                  self.model.data.TrackCode[idx] = value.TrackCode
                  local setState = g_MidiFileInfo:setTrackInstrument(parameter.path, idx - 1, value.TrackCode)
                end
                local suppuortDropTrack = self.model:IsSupportInstrumentCode(value.TrackCode)
                if suppuortDropTrack == false then
                  if Icon then
                    Icon:setIcon("ui://MIDIMusic/icon_nothing")
                    Icon:setAlpha(0.5)
                    if self.model.data.TrackCode[idx] ~= -1 then
                      Icon:setColor({
                        r = 199,
                        b = 199,
                        g = 199
                      })
                    end
                  end
                  if data and idx and Name then
                    local str = GetS(120118)
                    if str then
                      Name:setText(value.Name)
                    end
                    Name:setColor({
                      r = 117,
                      b = 117,
                      g = 117
                    })
                    if self.model.data.TrackCode[idx] == -1 then
                      Name:setColor({
                        r = 199,
                        b = 199,
                        g = 199
                      })
                    end
                  end
                end
                if self.parent:GetPlayType() == self.PLAYTYPE.ALL and self.buttonPlaying:getController("ButtonPlay"):getSelectedIndex() == 1 then
                  local parameter = self.model:GetIncomingParam()
                  self.parent:midiPlay2dPreview(parameter.path)
                  local position = math.floor(self.data.musicPlayTime * 1000)
                  self.parent:midiSeekPos2dPreview(position)
                  local textname = parameter.name
                  if DefMgr then
                    textname = DefMgr:filterString(textname)
                  end
                  self.widget.playing:getChild("name"):setText(textname)
                end
                self.selectDrop:getController("buttonDrop"):setSelectedIndex(0)
                self.buttonMask:setVisible(false)
                self.dropbkg:setVisible(false)
                GRoot:getInstance():hidePopup(self:GetStateComboboxPopup())
              end)
              local title = item:getChild("title")
              local icon = item:getChild("icon")
              if value.Name then
                title:setText(value.Name)
              end
              if value.Icon then
                icon:setIcon("ui://MIDIMusic/" .. value.Icon)
              end
            end
            local pos = obj:getParent():localToGlobal(obj:getParent():getPosition())
            if pos then
              local height = obj:getParent():getHeight()
              local y = pos.y - height * (idx - 1)
              local root = GRoot:getInstance()
              local winSize = root:getSize()
              local h = winSize.height - (y + itemNode:getHeight())
              local pos2 = obj:getPosition()
              local itemHeight = list:getChildAt(0):getHeight()
              if 200 < h then
                if itemHeight then
                  if h >= itemHeight * supportNum then
                    list:setHeight(itemHeight * supportNum)
                  else
                    list:setHeight(h + 5)
                  end
                end
                if pos2 then
                  local xx = pos.x + pos2.x
                  local yy = y
                  self:GetStateComboboxPopup():setPosition(xx + 10, yy + height - pos2.y - 6)
                end
              else
                local xx1 = pos.x + pos2.x
                local pos5 = obj:localToGlobal(obj:getPosition())
                local pos3 = self.widget.list:getPosition()
                local playHeight = self.widget.playing:getHeight()
                local pos4 = obj:getPosition()
                local h2 = pos3.y + playHeight - pos2.y
                local helpHeight = self.widget.help:getHeight()
                if itemHeight then
                  if h2 >= itemHeight * supportNum then
                    list:setHeight(itemHeight * supportNum)
                  else
                    list:setHeight(y - pos3.y + pos2.y + helpHeight - 20)
                  end
                end
                self:GetStateComboboxPopup():setPosition(xx1 + 10, y + pos2.y - list:getHeight() + 1)
              end
            end
          end
        end
        standReportEvent("3403", "MIDI_UPLOAD", "InstrumentChoosingButton", "click")
      end)
    end
  end
end

function MidiMusicView:showName(idx, data)
  local playType = self.parent:GetPlayType()
  local name = self.widget.playing:getChild("name")
  local parameter = self.model:GetIncomingParam()
  if playType == self.PLAYTYPE.ALL then
    local textname = parameter.name
    if DefMgr then
      textname = DefMgr:filterString(textname)
    end
    name:setText(textname)
  elseif idx and data then
    name:setText(GetS(120119) .. idx)
  else
    local textname = parameter.name
    if DefMgr then
      textname = DefMgr:filterString(textname)
    end
    name:setText(textname)
  end
end

function MidiMusicView:ResetScreenSize()
  self.root:makeFullScreen()
end

function MidiMusicView:changeName()
end

function MidiMusicView:OnReset()
  if self.stateComboboxPopup then
    self.stateComboboxPopup:release()
    self.stateComboboxPopup = nil
  end
end

function MidiMusicView:GetStateComboboxPopup()
  if not self.stateComboboxPopup then
    self.stateComboboxPopup = Window:create()
    self.stateComboboxPopup:retain()
    self.stateComboboxPopup:setContentPane(UIPackage:createObject("MIDIMusic", "ComboBox1_popup"))
    self.stateComboboxPopup:SetFrameStrata(FS_HIGH)
    self.stateComboboxPopup:SetFrameLevel(50)
  end
  return self.stateComboboxPopup
end
