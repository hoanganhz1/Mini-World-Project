local MiniUIQQMusicPlayPianoMain = Class("MiniUIQQMusicPlayPianoMain", ClassList.MiniUICommonNodeClass)

function MiniUIQQMusicPlayPianoMain:Init(param)
  if CurWorld ~= nil then
    self.mapid = CurWorld:getOWID()
  else
    self.mapid = 0
  end
  self.bolChangedViewMode = false
end

function MiniUIQQMusicPlayPianoMain:SightModeEnable(enable)
  if not CurMainPlayer or type(enable) ~= "boolean" then
    return
  end
  CurMainPlayer:setSightMode(enable)
end

function MiniUIQQMusicPlayPianoMain:SwitchViewMode(obj, context)
  local viewMode = CurMainPlayer:getViewMode()
  if viewMode == self.model.data.ViewMode.CAMERA_THIRD_SHOULDER then
    CurMainPlayer:setViewMode(self.model.data.ViewMode.CAMERA_TPS_BACK)
  elseif viewMode == self.model.data.ViewMode.CAMERA_TPS_BACK then
    CurMainPlayer:setViewMode(self.model.data.ViewMode.CAMERA_TPS_SIDE)
  elseif viewMode == self.model.data.ViewMode.CAMERA_TPS_SIDE then
    CurMainPlayer:setViewMode(self.model.data.ViewMode.CAMERA_THIRD_SHOULDER)
  end
end

function MiniUIQQMusicPlayPianoMain:ChangeViewMode()
  if self.model:IsNeedConvertFps() then
    local preViewMode = self.model:GetPreViewMode()
    CurMainPlayer:setViewMode(preViewMode)
    local preFov = self.model:GetPreFov()
    CurMainPlayer:setCameraConfigFov(preFov)
    self.model:SetNeedConvertFps(false)
    return
  end
  local viewMode = CurMainPlayer:getViewMode()
  self.model:SetPreViewMode(viewMode)
  CurMainPlayer:setViewMode(self.model.data.ViewMode.CAMERA_TPS_SIDE)
  local fov = CurMainPlayer:getCameraConfigFov()
  self.model:SetPreFov(fov)
  CurMainPlayer:setCameraConfigFov(fov - 20)
  self.model:SetNeedConvertFps(true)
end

function MiniUIQQMusicPlayPianoMain:OtherUiVisible(visible)
  if UGCModeMgr and UGCModeMgr.IsUGCMode and UGCModeMgr:IsUGCMode() then
    if not (SceneEditorUIInterface and SceneEditorUIInterface.ShowNode) or not SceneEditorUIInterface.HideNode then
      return
    end
    if visible then
      if IsUGCEditing() then
        SceneEditorUIInterface:ShowNode()
      end
    else
      SceneEditorUIInterface:HideNode()
    end
  end
  if type(visible) ~= "boolean" then
    return
  end
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  local bolHide = 0
  local state = GetIWorldConfig():getGameData("hideui")
  if state == 0 and not visible then
    bolHide = 1
    AccelKey_HideUIToggle()
  elseif state == 1 and visible then
    AccelKey_HideUIToggle()
    bolHide = 1
  end
  if bolHide == 1 then
    local pianoMain = GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain")
    if pianoMain and SceneEditorUIInterface and SceneEditorUIInterface.ShowRootNode then
      SceneEditorUIInterface:ShowRootNode()
      self.bolChangedViewMode = true
      if not visible then
        self:OnShowDeal()
      end
    end
  end
  getglobal("UIHideFrameScreenshotBtn"):Hide()
  getglobal("UIHideFrameExitBtn"):Hide()
end

function MiniUIQQMusicPlayPianoMain:onLoad()
  if not self.rootNode then
    return
  end
  self.model = ClassList.MiniUIQQMusicPlayPianoModel:new()
  self.view = ClassList.MiniUIQQMusicPlayPianoView:new()
  self.view:SetRootNode(self.rootNode)
  self.view:onLoad()
end

function MiniUIQQMusicPlayPianoMain:onShow()
  standReportEvent("408", "PIANO_DETAILS", "-", "view", {
    cid = self.mapid
  })
  standReportEvent("408", "PIANO_DETAILS", "ChangeCamera", "view", {
    cid = self.mapid
  })
  self:setOperateUI(true)
  if UGCModeMgr and UGCModeMgr.IsUGCMode and UGCModeMgr:IsUGCMode() then
    ClientCurGame:setOperateUI(true)
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen") and GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen").rootNode then
    local qqmusicPlayer = GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen").rootNode
    if qqmusicPlayer then
      self.model:SetShowPlayQQMusicView(qqmusicPlayer:isVisible())
      qqmusicPlayer:setVisible(false)
    end
  end
  FmodSoundSystemEX:GetSingletonPtr():setSoundVolume(100)
  self:SyncSystemSound()
  self:SightModeEnable(false)
  self.bolChangedViewMode = false
  self:OtherUiVisible(false)
end

function MiniUIQQMusicPlayPianoMain:OnShowDeal()
  self:ChangeViewMode()
  self.model:ReSetAutoPlay()
  local blackKeyVisible = self.model:GetBlackKeyVisible()
  local shortCutVisible = self.model:GetShortCutKeyVisible()
  self.view:ShortCutTipVisible(shortCutVisible, blackKeyVisible)
  self.view:RowBlackKeyVisible(blackKeyVisible, shortCutVisible)
  self:SetVocalRangeShortCutPC()
  local playMode = self.model:GetPlayRangeMode()
  local vocalRangeType = self.model:GetFirstVocalRangeType()
  self.view:MoveIndicatorToVocalRange(vocalRangeType)
  self.view:ChangeRangeIndicatorSize(playMode)
  self.view:IsSwitchShortCutBtnEnable(shortCutVisible)
  self.view:IsSwitchBlackKeyBtnEnable(blackKeyVisible)
  self.view:RowMusicRangeVisible(playMode >= self.model.data.PlayType.ONE_ROW, playMode >= self.model.data.PlayType.TWO_ROW, playMode == self.model.data.PlayType.THREE_ROW)
  self:RegisterScheduler()
  local itemid = CurMainPlayer:getCurToolID()
  if itemid ~= 0 then
    MusicClubSyncIns:sysncEquipWeapon(AccountManager:getUin(), 0)
    self.model:SetRecordItemId(itemid)
  end
end

function MiniUIQQMusicPlayPianoMain:SyncSystemSound(switch)
  local bkgMusicEnable = GetIWorldConfig():getGameData("musicopen")
  local enable = false
  if bkgMusicEnable == 1 then
    enable = true
  end
  if type(switch) == "boolean" then
    enable = not enable
    local state = 0
    if enable then
      state = 1
    end
    GetIWorldConfig():setGameData("musicopen", state)
    FmodSoundSystemEX:GetSingletonPtr():setSoundVolume(100)
  end
  if enable then
    if GetInst("QQMusicPlayerManager") then
      GetInst("QQMusicPlayerManager"):SetMusicVolume()
    end
  elseif GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):SetMusicVolume(0, true)
  end
  self.view:IsSwitchBkgMusicBtnEnble(enable)
end

function MiniUIQQMusicPlayPianoMain:RegisterScheduler()
  local schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    local pianoMain = GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain")
    if pianoMain then
      pianoMain:OnUpdateCallBack()
    end
  end, 0.02, 100000000, 0, false)
  self.model:SetScheduleKey(schedulerKey)
  if self.model:isAutoPlayOpen() then
    local schedulerAutoPlayKey = GetInst("MiniUIScheduler"):regGloabel(function()
      local pianoMain = GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain")
      if pianoMain then
        pianoMain:OnAutoPlayUpdateCallBack()
      end
    end, 1, nil, 0, false)
    self.model:SetCountStartTime(tonumber(ns_version.piano_demo.autoPlay_time))
    self.model:SetAutoPlayScheduleKey(schedulerAutoPlayKey)
  end
end

function MiniUIQQMusicPlayPianoMain:OnUpdateCallBack()
  if GetClientInfo():isAndroid() then
    local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
    print("OnUpdateCallBack call")
  end
  self.model:SubParticleObjNum()
end

function MiniUIQQMusicPlayPianoMain:OnAutoPlayUpdateCallBack()
  if GetClientInfo():isAndroid() then
    local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
    print("OnAutoPlayUpdateCallBack call")
  end
  self.model:AutoPlayNum()
end

function MiniUIQQMusicPlayPianoMain:onHide()
  if CurMainPlayer:isSittingInPianoChair() then
    CurMainPlayer:dismountActor()
  end
  if self.model:GetScheduleKey() then
    GetInst("MiniUIScheduler"):unreg(self.model:GetScheduleKey())
  end
  if self.model:GetAutoPlayScheduleKey() then
    GetInst("MiniUIScheduler"):unreg(self.model:GetAutoPlayScheduleKey())
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen") then
    local qqmusicPlayer = GetInst("MiniUIManager"):GetUI("QQMusicPlayerAutoGen").rootNode
    if qqmusicPlayer then
      local isPlayQQmusicVisible = self.model:IsShowPlayQQMusicView()
      qqmusicPlayer:setVisible(isPlayQQmusicVisible)
    end
  end
  if GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):SetMusicVolume()
    if GetInst("QQMusicPlayerManager"):IsMusicPlayerOpened() and 1 == GetInst("QQMusicPlayerManager"):GetOpenStatus() then
      GetIWorldConfig():setGameData("musicopen", 0)
      FmodSoundSystemEX:GetSingletonPtr():setSoundVolume(100)
    end
  end
  GetInst("MiniUIManager"):CloseUI("MiniUIQQMusicPlayPianoMain")
end

function MiniUIQQMusicPlayPianoMain:onRemove()
  standReportEvent("408", "PIANO_DETAILS", "ClosePiano", "click", {
    cid = self.mapid
  })
  if self.model:GetScheduleKey() then
    GetInst("MiniUIScheduler"):unreg(self.model:GetScheduleKey())
  end
  if self.model:GetAutoPlayScheduleKey() then
    GetInst("MiniUIScheduler"):unreg(self.model:GetAutoPlayScheduleKey())
  end
  self.model:ReSetAutoPlay()
  self:StopPianoSound(2)
  self.model:ReSetAutoPlay()
  self.model:SaveSetData()
  self:setOperateUI(false)
  if not CurMainPlayer:isDead() then
    self:SightModeEnable(true)
  end
  self:OtherUiVisible(true)
  if self.bolChangedViewMode == false then
    self:ChangeViewMode()
  end
  self.bolChangedViewMode = false
  self.view:OnViewDestory()
  if UGCModeMgr and UGCModeMgr.IsUGCMode and UGCModeMgr:IsUGCMode() then
    ClientCurGame:setOperateUI(false)
  end
end

function MiniUIQQMusicPlayPianoMain:SetVocalRangeShortCutPC()
  if not GetClientInfo():isPC() then
    return
  end
  local config = GetInst("MiniUIQQMusicPlayPianoConfig")
  if config and config.GetShortKeyConfig then
    local keyConfig = config:GetShortKeyConfig()
    self.view:SetShortCutKeyTitle(keyConfig)
  end
end

function MiniUIQQMusicPlayPianoMain:BtnClickedCallback(obj, context)
  local btnId = obj:getCustomData()
  if btnId == 1 then
    standReportEvent("408", "PIANO_DETAILS", "HideBlackButton", "click", {
      cid = self.mapid
    })
    local blackKeyVisible = self.model:GetBlackKeyVisible()
    local blackShortCutVisible = self.model:GetShortCutKeyVisible()
    self.model:SetBlackKeyVisible(not blackKeyVisible)
    blackShortCutVisible = false
    self.view:RowBlackKeyVisible(not blackKeyVisible, blackShortCutVisible)
  elseif btnId == 2 then
    self:SyncSystemSound(true)
  elseif btnId == 3 then
    standReportEvent("408", "PIANO_DETAILS", "DisplayTipsButton", "click", {
      cid = self.mapid
    })
    if not GetClientInfo():isPC() then
      return
    end
    local shortCutVisible = self.model:GetShortCutKeyVisible()
    local blackKeyVisible = self.model:GetBlackKeyVisible()
    shortCutVisible = not shortCutVisible
    self.model:SetShortCutKeyVisible(shortCutVisible)
    blackKeyVisible = false
    self.view:ShortCutTipVisible(shortCutVisible, blackKeyVisible)
  elseif btnId == 4 then
    standReportEvent("408", "PIANO_DETAILS", "SwitchRowNumButton", "click", {
      cid = self.mapid
    })
    local playMode = self.model:GetPlayRangeMode()
    local firstVocalRangeType = self.model:GetFirstVocalRangeType()
    local maxVocalRange = self.model:GetMaxVocalRange()
    local anchorX = 0.5
    local maxPlayMode = self.model.data.PlayType.THREE_ROW
    local nextPlayMode = playMode + 1
    local nextFirstVocalRangeType
    local isShrinkRange = false
    if maxPlayMode < nextPlayMode then
      nextPlayMode = self.model.data.PlayType.ONE_ROW
      nextFirstVocalRangeType = firstVocalRangeType + 1
      isShrinkRange = true
    else
      nextFirstVocalRangeType = firstVocalRangeType - 1
    end
    local anchorOne = playMode ~= self.model.data.PlayType.THREE_ROW and firstVocalRangeType == maxVocalRange
    anchorOne = anchorOne or playMode == self.model.data.PlayType.ONE_ROW
    local anchorZero = not isShrinkRange and playMode ~= self.model.data.PlayType.THREE_ROW and firstVocalRangeType == self.model.data.VocalRange.BIG_WORD_ONE
    anchorZero = anchorZero or playMode == self.model.data.PlayType.TWO_ROW and firstVocalRangeType ~= maxVocalRange
    if anchorOne then
      anchorX = 1
    end
    if anchorZero then
      anchorX = 0
    end
    self.view:ChangeRangeIndicatorAnchorX(anchorX)
    self.model:SetPlayRangeMode(nextPlayMode)
    self.view:ChangeRangeIndicatorSize(nextPlayMode)
    if anchorX == 1 then
      self.model:SetFirstVocalRangeType(nextFirstVocalRangeType)
    end
    if anchorX == 0.5 then
      self.model:SetFirstVocalRangeType(firstVocalRangeType + 1)
    end
    if playMode == self.model.data.PlayType.ONE_ROW then
      self.view:RowMusicRangeVisible(true, true, false)
    elseif playMode == self.model.data.PlayType.TWO_ROW then
      self.view:RowMusicRangeVisible(true, true, true)
    elseif playMode == self.model.data.PlayType.THREE_ROW then
      self.view:RowMusicRangeVisible(true, false, false)
    end
  end
end

function MiniUIQQMusicPlayPianoMain:KeyBtnClickedCallback(isDown, isBlack, obj, context)
  local btnId = obj:getCustomData()
  local parentComponent = obj:getParent()
  if not parentComponent then
    return
  end
  local parentName = parentComponent:getName()
  local rowType
  if parentName == "range_row_1" then
    rowType = 1
  elseif parentName == "range_row_2" then
    rowType = 2
  elseif parentName == "range_row_3" then
    rowType = 3
  end
  if isDown then
    self.view:KeyTouchEffect(rowType, isBlack, btnId, isDown)
    self:PlayPianoSoundAndParticleEffect(btnId, rowType, 1)
  else
    self.view:KeyTouchEffect(rowType, isBlack, btnId, isDown)
  end
end

function MiniUIQQMusicPlayPianoMain:GetVocalRangeSwitchClickType(pos)
  if type(pos) ~= "table" or type(pos.x) ~= "number" or type(pos.y) ~= "number" then
    return -1
  end
  for index = 1, 7 do
    local vocalRangeView = self.view:GetVocalRangeById(index)
    if vocalRangeView then
      local worldPos = vocalRangeView:localToGlobal({x = 0, y = 0})
      local viewWidth = vocalRangeView:getWidth()
      local viewHeight = vocalRangeView:getHeight()
      if pos.x > worldPos.x and pos.x < worldPos.x + viewWidth and pos.y > worldPos.y and pos.y < worldPos.y + viewHeight then
        return index
      end
    end
  end
  return 0
end

function MiniUIQQMusicPlayPianoMain:VocalRangeIndicatorSlided(touchType, obj, context)
  local inputInfo = context:getInput()
  local position = inputInfo:getPosition()
  if touchType == 1 then
    self.model:SetStartPos(position)
  elseif touchType == 2 then
    standReportEvent("408", "PIANO_DETAILS", "SwitchRangeUI", "click", {
      cid = self.mapid
    })
    local startPos = self.model:GetStartPos()
    if not startPos then
      return
    end
    local posDelty = position.x - startPos.x
    local moveDis = math.abs(posDelty)
    local clickPos = self.view:GetVocalRangeIndicatorClickPos(position)
    if moveDis < self.model:GetSlideLimit() and clickPos == 0 then
      local vocalRangeType = self:GetVocalRangeSwitchClickType(position)
      local maxVocalRange = self.model:GetMaxVocalRange()
      if vocalRangeType > maxVocalRange then
        vocalRangeType = maxVocalRange
      end
      if vocalRangeType < 1 then
        vocalRangeType = 1
      end
      self.view:MoveIndicatorToVocalRange(vocalRangeType)
      self.model:SetFirstVocalRangeType(vocalRangeType)
      return
    end
    local direction = 1
    if 0 < posDelty or clickPos == 1 then
      direction = 0
    end
    self:DoVocalRangeIndicatorSlide(direction)
  end
end

function MiniUIQQMusicPlayPianoMain:DoVocalRangeIndicatorSlide(direction)
  if type(direction) ~= "number" or direction ~= 0 and direction ~= 1 then
    return
  end
  local vocalRangeType = self.model:GetFirstVocalRangeType()
  local newVocalRangeType
  local maxVocalRange = self.model:GetMaxVocalRange()
  if direction == 0 then
    if vocalRangeType >= maxVocalRange then
      newVocalRangeType = maxVocalRange
    else
      newVocalRangeType = vocalRangeType + 1
    end
  elseif vocalRangeType <= self.model.data.VocalRange.BIG_WORD_ONE then
    newVocalRangeType = self.model.data.VocalRange.BIG_WORD_ONE
  else
    newVocalRangeType = vocalRangeType - 1
  end
  self.view:MoveIndicatorToVocalRange(newVocalRangeType)
  self.model:SetFirstVocalRangeType(newVocalRangeType)
end

function MiniUIQQMusicPlayPianoMain:ShortCutKeyCallbackPc(obj, context)
  if not GetClientInfo():isPC() then
    return
  end
  if context:getType() ~= UIEventType_KeyDown and context:getType() ~= UIEventType_KeyUp then
    return
  end
  local playMode = self.model:GetPlayRangeMode()
  local keyCode = context:getDataValue()
  local isStop = false
  local keyRowIndex, isBlack, keyIndex, keyId
  local isDown = false
  if context:getType() == UIEventType_KeyDown then
    isDown = true
  end
  if keyCode == InputKeyCode.SDLK_ESCAPE then
    isStop = true
    if isDown then
      if CurMainPlayer:isSittingInPianoChair() then
        CurMainPlayer:dismountActor()
      end
      GetInst("MiniUIManager"):CloseUI("MiniUIQQMusicPlayPianoMain")
    end
  elseif keyCode == InputKeyCode.SDLK_z then
    keyRowIndex = self.model.data.PlayType.ONE_ROW
    isBlack = false
    keyIndex = 1
    keyId = 1
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_x then
    keyRowIndex = self.model.data.PlayType.ONE_ROW
    isBlack = false
    keyIndex = 2
    keyId = 2
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_c then
    keyRowIndex = self.model.data.PlayType.ONE_ROW
    isBlack = false
    keyIndex = 3
    keyId = 3
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_v then
    keyRowIndex = self.model.data.PlayType.ONE_ROW
    isBlack = false
    keyIndex = 4
    keyId = 4
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_b then
    keyRowIndex = self.model.data.PlayType.ONE_ROW
    isBlack = false
    keyIndex = 5
    keyId = 5
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_n then
    keyRowIndex = self.model.data.PlayType.ONE_ROW
    isBlack = false
    keyIndex = 6
    keyId = 6
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_m then
    keyRowIndex = self.model.data.PlayType.ONE_ROW
    isBlack = false
    keyIndex = 7
    keyId = 7
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_a then
    keyRowIndex = self.model.data.PlayType.TWO_ROW
    isBlack = false
    keyIndex = 1
    keyId = 1
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_s then
    keyRowIndex = self.model.data.PlayType.TWO_ROW
    isBlack = false
    keyIndex = 2
    keyId = 2
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_d then
    keyRowIndex = self.model.data.PlayType.TWO_ROW
    isBlack = false
    keyIndex = 3
    keyId = 3
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_f then
    keyRowIndex = self.model.data.PlayType.TWO_ROW
    isBlack = false
    keyIndex = 4
    keyId = 4
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_g then
    keyRowIndex = self.model.data.PlayType.TWO_ROW
    isBlack = false
    keyIndex = 5
    keyId = 5
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_h then
    keyRowIndex = self.model.data.PlayType.TWO_ROW
    isBlack = false
    keyIndex = 6
    keyId = 6
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_j then
    keyRowIndex = self.model.data.PlayType.TWO_ROW
    isBlack = false
    keyIndex = 7
    keyId = 7
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_q then
    keyRowIndex = self.model.data.PlayType.THREE_ROW
    isBlack = false
    keyIndex = 1
    keyId = 1
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_w then
    keyRowIndex = self.model.data.PlayType.THREE_ROW
    isBlack = false
    keyIndex = 2
    keyId = 2
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_e then
    keyRowIndex = self.model.data.PlayType.THREE_ROW
    isBlack = false
    keyIndex = 3
    keyId = 3
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_r then
    keyRowIndex = self.model.data.PlayType.THREE_ROW
    isBlack = false
    keyIndex = 4
    keyId = 4
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_t then
    keyRowIndex = self.model.data.PlayType.THREE_ROW
    isBlack = false
    keyIndex = 5
    keyId = 5
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_y then
    keyRowIndex = self.model.data.PlayType.THREE_ROW
    isBlack = false
    keyIndex = 6
    keyId = 6
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_u then
    keyRowIndex = self.model.data.PlayType.THREE_ROW
    isBlack = false
    keyIndex = 7
    keyId = 7
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_LEFT then
    if isDown then
      self:DoVocalRangeIndicatorSlide(1)
    end
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_RIGHT then
    if isDown then
      self:DoVocalRangeIndicatorSlide(0)
    end
    isStop = true
  elseif keyCode == InputKeyCode.SDLK_SHIFT or keyCode == InputKeyCode.SDLK_f or keyCode == InputKeyCode.SDLK_i or keyCode == InputKeyCode.SDLK_o or keyCode == InputKeyCode.SDLK_p or keyCode == InputKeyCode.SDLK_l or keyCode == InputKeyCode.SDLK_TILDE or keyCode == InputKeyCode.SDLK_F5 or keyCode == InputKeyCode.SDLK_F1 or keyCode == InputKeyCode.SDLK_LEFTBRACKET or keyCode == InputKeyCode.SDLK_SPACE or keyCode == InputKeyCode.SDLK_RETURN or keyCode == InputKeyCode.SDLK_F9 then
    isStop = true
  end
  if isStop then
    context:preventDefault()
  end
  local blackKeyVisible = self.model:GetBlackKeyVisible()
  if isBlack and not blackKeyVisible then
    return
  end
  if keyRowIndex ~= nil and isBlack ~= nil and keyIndex ~= nil and playMode >= keyRowIndex then
    self.view:KeyTouchEffect(keyRowIndex, isBlack, keyIndex, isDown)
  end
  if isDown and type(keyId) == "number" and 0 < keyId and keyId <= 12 and keyRowIndex ~= nil and playMode >= keyRowIndex then
    self:PlayPianoSoundAndParticleEffect(keyId, keyRowIndex, 1)
  end
end

function MiniUIQQMusicPlayPianoMain:PlayPianoSoundAndParticleEffect(btnId, rowNumber, musicType)
  if musicType == 1 then
    if type(btnId) ~= "number" or btnId < 1 or 12 < btnId then
      return
    end
    if type(rowNumber) ~= "number" or rowNumber < self.model.data.PlayType.ONE_ROW or rowNumber > self.model.data.PlayType.THREE_ROW then
      return
    end
    self:StopPianoSound(1)
    self.model:ReSetAutoPlay()
  elseif musicType == 2 then
  end
  if not CurMainPlayer then
    return
  end
  local x = 0
  local y = 0
  local z = 0
  local getPosResult, x, y, z = CurMainPlayer:getUsingPianoPos(x, y, z)
  if not getPosResult then
    return
  end
  local systemVolume = GetIWorldConfig():getGameData("volume") / 100
  local itemById
  if musicType == 1 then
    local vocalRangeType = self.model:GetFirstVocalRangeType()
    vocalRangeType = vocalRangeType + rowNumber - 1
    if vocalRangeType < self.model.data.VocalRange.BIG_WORD_ONE or vocalRangeType > self.model.data.VocalRange.SMALL_WORD_FOUR then
      return
    end
    local soundResConfig = GetInst("MiniUIQQMusicPlayPianoConfig"):GetPlayPianoSoundResConfig()
    if not soundResConfig then
      return
    end
    local itemByRangeType = soundResConfig[vocalRangeType]
    if not itemByRangeType then
      return
    end
    itemById = itemByRangeType[btnId]
    if not itemById then
      return
    end
  elseif musicType == 2 then
    local soundResConfig = GetInst("MiniUIQQMusicPlayPianoConfig"):GetAutoPlayPianoSoundResConfig()
    if not soundResConfig then
      return
    end
    itemById = soundResConfig[1][btnId]
    if not itemById then
      return
    end
  end
  local posX, posY, posZ = CurMainPlayer:getPosition(0, 0, 0)
  local rotateYaw = CurMainPlayer:getPlayerYaw()
  local deltyX = 0
  local deltyZ = 0
  if rotateYaw == -90 then
    deltyX = 100
    deltyZ = -50
  elseif rotateYaw == 90 then
    deltyX = -100
    deltyZ = -50
  elseif rotateYaw == -180 then
    deltyX = -50
    deltyZ = 100
  else
    deltyX = -50
    deltyZ = -100
  end
  posX = posX + deltyX
  posY = posY + 130
  posZ = posZ + deltyZ
  posX, posY, posZ = CoordDivBlock(posX, posY, posZ)
  local particleName = ""
  local isAdd = self.model:AddParticleObj()
  local bolLoop = false
  local particleTime = 0
  if isAdd then
    if musicType == 1 then
      bolLoop = false
      particleName = "particles/music01.ent"
      particleTime = 20
      g_MusicItemLogical:setAutoPianoPlayState(-1)
    elseif musicType == 2 then
      bolLoop = true
      particleName = itemById.particle
      particleTime = 0
      itemById.posX = posX
      itemById.posY = posY
      itemById.posZ = posZ
      g_MusicItemLogical:setAutoPianoPlayState(0)
      standReportEvent("408", "PIANO_DETAILS", "Demo", "view", {
        cid = self.mapid
      })
      ShowGameTips(GetS(29034))
    end
  end
  if CurWorld ~= nil then
    CurWorld:playSoundAndParticleEffect(x, y, z, itemById.path, systemVolume, itemById.pitch, bolLoop, posX, posY, posZ, particleName, 1, particleTime)
  end
end

function MiniUIQQMusicPlayPianoMain:StopPianoSound(stopType)
  if self.model:GetBolAutoPlay() then
    local x = 0
    local y = 0
    local z = 0
    local getPosResult, x, y, z = CurMainPlayer:getUsingPianoPos(x, y, z)
    if not getPosResult then
      return
    end
    local soundResConfig = GetInst("MiniUIQQMusicPlayPianoConfig"):GetAutoPlayPianoSoundResConfig()
    if not soundResConfig then
      return
    end
    local itemById = soundResConfig[1][self.model:GetAutoPlayID()]
    if stopType == 2 then
      self.model:ReSetAutoPlay()
      if 0 < self.model:GetRecordItemId() then
        MusicClubSyncIns:sysncEquipWeapon(AccountManager:getUin(), self.model:GetRecordItemId())
        self.model:SetRecordItemId(0)
      end
    end
    if CurWorld ~= nil then
      CurWorld:stopSoundAndParticleEffect(x, y, z, itemById.path, itemById.posX, itemById.posY, itemById.posZ, itemById.particle)
    end
    if stopType == 1 and self.model:isAutoPlayOpen() then
      ShowGameTips(GetS(29035))
    end
  end
end

function MiniUIQQMusicPlayPianoMain:GetScheduleKey()
  return self.model:GetScheduleKey()
end

function OpenPianoFrame()
  if GetRecordPkgManager():isRecordPlaying() then
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common2",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("QQMusicPlayTool", "miniui/miniworld/qqmusic_piano", "MiniUIQQMusicPlayPianoMain", {})
end

function ClosePianoFrame()
  if GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain") then
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):StopPianoSound(2)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):onRemove()
    GetInst("MiniUIManager"):CloseUI("MiniUIQQMusicPlayPianoMain")
  end
end
