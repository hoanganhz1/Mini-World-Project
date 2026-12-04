local SoundLibFrameCtrl = ClassEx("SoundLibFrameCtrl", ClassList.UIBaseCtrl)

function SoundLibFrameCtrl:Create(param)
  return ClassList.SoundLibFrameCtrl.new(param)
end

function SoundLibFrameCtrl:Init(param)
  self:AddGameEvent()
  self.define.uiType = {none = 0, showLoopTick = 1}
  self.define.classTypeCustomAudio = 10
end

function SoundLibFrameCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlaySoundFinish, function(context)
    NewEventBridgeOldEvent(GameEventType.PlaySoundFinish, context)
    arg1 = GameEventType.PlaySoundFinish
    self:OnEvent()
  end)
end

function SoundLibFrameCtrl:OnEvent()
  local ge = GameEventQue:getCurEvent()
  if ge and arg1 == "GE_PLAY_SOUND_FINISH" and not tolua.isnull(self.view.root) then
    self:ShowPlayBtn(true)
  end
end

function SoundLibFrameCtrl:Reset()
end

function SoundLibFrameCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local LibraryType = param.useLibrary
  local UIType = param.uiType
  if LibraryType and 0 < LibraryType then
    local Library = self.model:SelectLibrary()
    self:SynCustomAudioList()
    self.view:UpdateLibraryData(Library)
    self.view:UpdateTabBtnState(1)
    self:SoundBtnClicked(0)
    self:LoadCustomAudioList()
  end
  if UIType and UIType == self.define.uiType.showLoopTick then
    self.model:SetLoopTickState(false)
    self.view:CheckedTickedBtn(false)
    self.view:ShowTickedBtn(true)
  else
    self.view:ShowTickedBtn(false)
  end
end

function SoundLibFrameCtrl:ShowPlayBtn(vis)
  if self.view.widgets.playBtn then
    self.view.widgets.playBtn:setVisible(vis)
  end
  if self.view.widgets.stopBtn then
    self.view.widgets.stopBtn:setVisible(not vis)
  end
end

function SoundLibFrameCtrl:LoadCustomAudioList()
  GetInst("ResourceService"):reqPullUploadedResList()
end

function SoundLibFrameCtrl:SynCustomAudioList()
  local list = GetInst("ResourceDataManager"):GetCustomAudioList()
  self.model:SetCustomAudioData(list)
  if self.model:GetClass() == self.define.classTypeCustomAudio then
    self.view:UpdateTabBtnState(self.model:GetClass())
  end
end

function SoundLibFrameCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("SoundLibFrameAutoGen")
  GetMusicManager():SetMusicPause(false)
  GetMusicManager():PlayTriggerSound2D(nil)
  if FmodSoundSystemEX then
    FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
  end
end

function SoundLibFrameCtrl:OKBtnClicked()
  local ID = self.model:GetCurSelectID()
  if self.model:GetClass() == self.define.classTypeCustomAudio and ID ~= nil then
    ID = 0 - ID
  end
  local param = self.model:GetIncomingParam()
  local callback = param.callback
  local UIType = param.uiType
  if UIType and UIType == self.define.uiType.showLoopTick then
    local loopTickState = self.model:GetLoopTickState()
    callback({
      id = ID,
      loopTick = loopTickState and 1 or 2
    })
  else
    callback(ID)
  end
  self:CloseBtnClicked()
end

function SoundLibFrameCtrl:PlayBtnClicked()
  self:ShowPlayBtn(false)
  local cellIndex = self.model:GetCurSelectIdx()
  self.view:PlayEffect(cellIndex)
end

function SoundLibFrameCtrl:StopBtnClicked()
  self:ShowPlayBtn(true)
  local cellIndex = self.model:GetCurSelectIdx()
  self.view:StopEffect(cellIndex)
end

function SoundLibFrameCtrl:TabListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.tabList:getChildIndex(item)
  self.model:SetClass(index + 1)
  self.view:UpdateTabBtnState(index + 1)
  if self.model:GetClass() ~= self.define.classTypeCustomAudio then
    self:SoundBtnClicked(0)
  else
    self.view.widgets.soundList:setSelectedIndex(-1)
  end
end

function SoundLibFrameCtrl:SoundListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.soundList:getChildIndex(item)
  self:SoundBtnClicked(index)
end

function SoundLibFrameCtrl:SoundBtnClicked(index)
  if self.model:GetClass() == self.define.classTypeCustomAudio and index == 0 then
    GetInst("ResourceDataManager"):SelectUploadFile(function(retVal)
      if IsUIFrameShown("DeveloperSoundLib") and retVal == 0 then
        ShowGameTipsWithoutFilter(GetS(16166))
      end
    end)
    return
  end
  self.view.widgets.soundList:setSelectedIndex(index)
  index = index + 1
  self.view:UpdateListState(index)
  self:StopBtnClicked()
  self.model:SetCurSelectIdx(index)
  
  local function playEffect()
    self.view:PlayEffect(index)
  end
  
  threadpool:delay(0.5, playEffect)
end

function SoundLibFrameCtrl:TickedBtnClick()
  local loopTickState = self.model:GetLoopTickState()
  self.model:SetLoopTickState(not loopTickState)
  self.view:CheckedTickedBtn(not loopTickState)
end

function SoundLibFrameCtrl:OnBgMaskClicked()
  self:CloseBtnClicked()
end
