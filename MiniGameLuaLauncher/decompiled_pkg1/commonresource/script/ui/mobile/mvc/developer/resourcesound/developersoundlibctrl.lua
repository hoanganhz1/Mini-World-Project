local DeveloperSoundLibCtrl = Class("DeveloperSoundLibCtrl", ClassList.UIBaseCtrl)

function DeveloperSoundLibCtrl:Create(param)
  print("DeveloperSoundLibCtrl:Create:")
  return ClassList.DeveloperSoundLibCtrl.new(param)
end

function DeveloperSoundLibCtrl:Init(param)
  print("DeveloperSoundLibCtrl:Init:")
  self:AddGameEvent()
  self.define.uiType = {none = 0, showLoopTick = 1}
  self.define.classTypeCustomAudio = 10
end

function DeveloperSoundLibCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlaySoundFinish, function(context)
    NewEventBridgeOldEvent(GameEventType.PlaySoundFinish, context)
    arg1 = GameEventType.PlaySoundFinish
    self:OnEvent()
  end)
end

function DeveloperSoundLibCtrl:OnEvent()
  local ge = GameEventQue:getCurEvent()
  if ge and arg1 == "GE_PLAY_SOUND_FINISH" then
    getglobal("DeveloperSoundLibStopBtn"):Hide()
    getglobal("DeveloperSoundLibPlayBtn"):Show()
  end
end

function DeveloperSoundLibCtrl:Reset()
  self.view:Reset()
end

function DeveloperSoundLibCtrl:Refresh()
  print("DeveloperSoundLibCtrl:Refresh():")
  local param = self.model:GetIncomingParam()
  local LibraryType = param.useLibrary
  local UIType = param.uiType
  print("LibraryType = ", LibraryType)
  if LibraryType and 0 < LibraryType then
    local Library = self.model:SelectLibrary()
    self.view:SetCustomAudioFlag(param.ingorecustomautio)
    self:SynCustomAudioList()
    self.view:UpdateLibraryData(Library)
    self.view:UpdateTabBtnState(1)
    self:CellBtnClicked(0)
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

function DeveloperSoundLibCtrl:LoadCustomAudioList()
  GetInst("ResourceService"):reqPullUploadedResList()
end

function DeveloperSoundLibCtrl:SynCustomAudioList()
  local list = GetInst("ResourceDataManager"):GetCustomAudioList()
  self.model:SetCustomAudioData(list)
  if self.model:GetClass() == self.define.classTypeCustomAudio then
    self.view:UpdateTabBtnState(self.model:GetClass())
  end
end

function DeveloperSoundLibCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  GetMusicManager():SetMusicPause(false)
  GetMusicManager():PlayTriggerSound2D(nil)
  if FmodSoundSystemEX then
    FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
  end
end

function DeveloperSoundLibCtrl:OKBtnClicked()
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

function DeveloperSoundLibCtrl:PlayBtnClicked()
  getglobal("DeveloperSoundLibPlayBtn"):Hide()
  getglobal("DeveloperSoundLibStopBtn"):Show()
  local cellIndex = self.model:GetCurSelectIdx()
  self.view:PlayEffect(cellIndex)
end

function DeveloperSoundLibCtrl:StopBtnClicked()
  getglobal("DeveloperSoundLibStopBtn"):Hide()
  getglobal("DeveloperSoundLibPlayBtn"):Show()
  local cellIndex = self.model:GetCurSelectIdx()
  self.view:StopEffect(cellIndex)
end

function DeveloperSoundLibCtrl:TabBtnClicked(index)
  local index = this:GetClientID()
  self.model:SetClass(index)
  self.view:UpdateTabBtnState(index)
  if self.model:GetClass() ~= self.define.classTypeCustomAudio then
    self:CellBtnClicked(0)
  end
end

function DeveloperSoundLibCtrl:CellBtnClicked(index)
  print("DeveloperSoundLibCtrl:CellBtnClicked:")
  local index = index or this:GetClientID()
  if self.model:GetClass() == self.define.classTypeCustomAudio and index == 0 then
    GetInst("ResourceDataManager"):SelectUploadFile(function(retVal)
      if IsUIFrameShown("DeveloperSoundLib") and retVal == 0 then
        ShowGameTipsWithoutFilter(GetS(16166))
      end
    end)
    return
  end
  index = index + 1
  self.view:UpdateListState(index)
  self:StopBtnClicked()
  self.model:SetCurSelectIdx(index)
  
  local function playEffect()
    self.view:PlayEffect(index)
  end
  
  threadpool:delay(0.5, playEffect)
end

function DeveloperSoundLibCtrl:TickedBtnClick()
  local loopTickState = self.model:GetLoopTickState()
  self.model:SetLoopTickState(not loopTickState)
  self.view:CheckedTickedBtn(not loopTickState)
end

function DeveloperSoundLibCtrl:OnBgMaskClicked()
  self:CloseBtnClicked()
end
