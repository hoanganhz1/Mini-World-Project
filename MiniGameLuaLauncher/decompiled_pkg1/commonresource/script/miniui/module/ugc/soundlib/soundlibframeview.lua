local SoundLibFrameView = ClassEx("SoundLibFrameView", ClassList.UIBaseView)

function SoundLibFrameView:Create(param)
  return ClassList.SoundLibFrameView.new(param)
end

function SoundLibFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3000)
  self.curLibrary = nil
  self.curClassIndex = 1
  self.curItemIndex = 0
  self.curDownloadIndex = 0
end

function SoundLibFrameView:UpdateLibraryData(Library)
  self.curLibrary = {}
  self.curLibrary = Library
  self.curClassIndex = 1
  self.curItemIndex = 0
end

function SoundLibFrameView:UpdateTabBtnState(curSelect)
  if self.curLibrary then
    self.curClassIndex = curSelect
    local count = #self.curLibrary.Class
    if not ResourceCenterSoundLibIsOpen() then
      count = count - 1
    end
    self.widgets.tabList:setNumItems(count)
    self.widgets.tabList:setSelectedIndex(curSelect - 1)
    self.widgets.soundList:setSelectedIndex(0)
    self:UpdateSoundView()
  end
end

function SoundLibFrameView:UpdateSoundView()
  local curClass = self.curLibrary.Class[self.curClassIndex]
  if curClass and curClass.defList then
    local num = #curClass.defList
    if self.curClassIndex == self.define.classTypeCustomAudio then
      num = num + 1
    end
    self.widgets.soundList:setNumItems(num)
  end
end

function SoundLibFrameView:TabListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.curLibrary.Class[index] then
    return
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local tabBtnStrID = self.curLibrary.Class[index].TabBtnStrID
    if tabBtnStrID and 0 < tabBtnStrID then
      local name = btn:getChild("text")
      name:setText(GetS(tabBtnStrID))
    end
  end
end

function SoundLibFrameView:SoundListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if self.curClassIndex == self.define.classTypeCustomAudio then
    index = idx
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local title = btn:getChild("title")
    local icon = btn:getChild("icon")
    if self.curClassIndex == self.define.classTypeCustomAudio and index == 0 then
      title:setText("")
      icon:setIcon("ui://common/common2/icon_add_green")
    else
      local curClass = self.curLibrary.Class[self.curClassIndex]
      if curClass and curClass.defList and curClass.defList[index] then
        title:setText(index)
        local def = curClass.defList[index]
        if def.SetIconFunc then
          def:SetIconFunc(icon)
        end
      end
    end
  end
end

function SoundLibFrameView:UpdateListState(curSelect)
  if 0 < curSelect then
    local idx = curSelect
    if self.curClassIndex == self.define.classTypeCustomAudio then
      idx = curSelect - 1
    end
    local def = self.curLibrary.Class[self.curClassIndex].defList[idx]
    UpdateTipsFrame(def.Name, 0)
  end
  self.curItemIndex = curSelect
end

function SoundLibFrameView:PlayEffect(curSelect)
  local soundPath = self:getEffectNameByIndex(curSelect)
  if soundPath and gFunc_isFileExist(soundPath) then
    self:StopEffect(curSelect)
    GetMusicManager():SetMusicPause(true)
    if self.curClassIndex == self.define.classTypeCustomAudio then
      if FmodSoundSystemEX then
        FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(soundPath)
      end
    else
      GetMusicManager():PlayTriggerSound2D(soundPath)
    end
  else
    if self.curClassIndex == self.define.classTypeCustomAudio then
      local defStruct = self:getDefStructByIndex(curSelect)
      if defStruct then
        self.curDownloadIndex = curSelect
        GetInst("ResourceDataManager"):AddDownloadCustomAudioQueue(defStruct.uuid, tostring(defStruct.uuid), function(...)
          self:OnDownloadFinish(...)
        end)
      end
      return
    end
    ShowGameTips(GetS(15396), 3)
  end
end

function SoundLibFrameView:OnDownloadFinish(user_data, val)
  if val == 0 and 0 < self.curDownloadIndex then
    local defStruct = self:getDefStructByIndex(self.curDownloadIndex)
    if defStruct and defStruct.uuid == user_data.uuid then
      local soundPath = self:getEffectNameByIndex(self.curDownloadIndex)
      if soundPath and gFunc_isFileExist(soundPath) then
        GetMusicManager():SetMusicPause(true)
        GetMusicManager():PlayTriggerSound2D(nil)
        if FmodSoundSystemEX then
          FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(soundPath)
        end
      end
      self.curDownloadIndex = nil
    end
  end
end

function SoundLibFrameView:StopEffect(curSelect)
  local soundPath = self:getEffectNameByIndex(curSelect)
  if soundPath and gFunc_isFileExist(soundPath) then
    GetMusicManager():PlayTriggerSound2D(nil)
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
    end
  end
end

function SoundLibFrameView:getEffectNameByIndex(nIndex)
  if not nIndex or nIndex <= 0 then
    return
  end
  local curClassIndex = self.curClassIndex
  if curClassIndex == self.define.classTypeCustomAudio then
    nIndex = nIndex - 1
  end
  if self.curLibrary and self.curLibrary.Class[curClassIndex] then
    local defStruct = self.curLibrary.Class[curClassIndex].defList[nIndex]
    if defStruct and defStruct.SoundPath then
      if curClassIndex == self.define.classTypeCustomAudio then
        return GetInst("ResourceDataManager"):GetCustomAudioPathById(defStruct.ID)
      end
      local soundpath = defStruct.SoundPath
      soundpath = string.gsub(soundpath, "%.", "/")
      local fullpath = "sounds/" .. soundpath .. ".ogg"
      return fullpath
    end
  end
end

function SoundLibFrameView:getDefStructByIndex(nIndex)
  local curClassIndex = self.curClassIndex
  if curClassIndex == self.define.classTypeCustomAudio then
    nIndex = nIndex - 1
  end
  if self.curLibrary and self.curLibrary.Class[curClassIndex] then
    local defStruct = self.curLibrary.Class[curClassIndex].defList[nIndex]
    return defStruct
  end
  return nil
end

function SoundLibFrameView:ShowTickedBtn(isShow)
  self.widgets.tickBtn:setVisible(isShow)
end

function SoundLibFrameView:CheckedTickedBtn(isCheck)
  self.widgets.tickBtn:setSelected(isCheck)
end
