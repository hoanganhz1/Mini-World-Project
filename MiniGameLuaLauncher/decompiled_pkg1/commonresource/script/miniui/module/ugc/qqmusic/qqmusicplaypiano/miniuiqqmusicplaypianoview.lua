local MiniUIQQMusicPlayPianoView = Class("MiniUIQQMusicPlayPianoView")

function MiniUIQQMusicPlayPianoView:SetRootNode(rootNodeTemp)
  if not rootNodeTemp then
    return
  end
  self.rootNode = rootNodeTemp
end

function MiniUIQQMusicPlayPianoView:Init()
  self.data = {}
  self.data.oneRowWidth = 134.5
  self.mapid = CurWorld:getOWID()
end

function MiniUIQQMusicPlayPianoView:GetVocalRangeById(vocalRangeIndex)
  if type(vocalRangeIndex) ~= "number" or vocalRangeIndex < 1 or 7 < vocalRangeIndex then
    return nil
  end
  return self.vocalRangeSwitchBtn:getChild("vocal_range_" .. vocalRangeIndex)
end

function MiniUIQQMusicPlayPianoView:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.rootNode:setClickPass(false)
  self.closeBtn = self.rootNode:getChild("close_btn")
  self.closeBtn:setStopMovePassNoMoveListener(true)
  self.blackKeyVisibleBtn = self.rootNode:getChild("black_key_visible_btn")
  self.blackKeyVisibleBtn:setStopMovePassNoMoveListener(true)
  self.switchBkgMusicBtn = self.rootNode:getChild("switch_bkg_music_btn")
  self.switchBkgMusicBtn:setStopMovePassNoMoveListener(true)
  self.switchShortCutVisibleBtn = self.rootNode:getChild("switch_short_cut_visible")
  self.switchShortCutVisibleBtn:setStopMovePassNoMoveListener(true)
  self.switchRangeBtn = self.rootNode:getChild("switch_range_btn")
  self.switchRangeBtn:setStopMovePassNoMoveListener(true)
  self.switchViewBtn = self.rootNode:getChild("btn_switchview")
  self.switchViewBtn:setStopMovePassNoMoveListener(true)
  self.rangeRow1 = self.rootNode:getChild("range_row_1")
  self.rangeRow1:setStopMovePassNoMoveListener(true)
  self.rangeRow2 = self.rootNode:getChild("range_row_2")
  self.rangeRow2:setStopMovePassNoMoveListener(true)
  self.rangeRow3 = self.rootNode:getChild("range_row_3")
  self.rangeRow3:setStopMovePassNoMoveListener(true)
  self.vocalRangeSwitchBtn = self.rootNode:getChild("vocal_range_switch")
  self.vocalRangeSwitchBtn:setStopMovePassNoMoveListener(true)
  self.vocalRangeIndicator = self.vocalRangeSwitchBtn:getChild("vocal_range_indicator")
  self.vocalRangeIndicator:setStopMovePassNoMoveListener(true)
  self.switchShortCutVisibleBtn:setVisible(GetClientInfo():isPC())
  self:UpdateRangeRowView()
  self:RegisterClickListener()
  self:RegisterShortCutKeyListener()
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(11)
end

function MiniUIQQMusicPlayPianoView:OnViewDestory()
  self:UnRegisterListener()
end

function MiniUIQQMusicPlayPianoView:IsSwitchBkgMusicBtnEnble(enable)
  if type(enable) ~= "boolean" then
    return
  end
  self.switchBkgMusicBtn:setSelected(not enable)
end

function MiniUIQQMusicPlayPianoView:IsSwitchShortCutBtnEnable(enable)
  if not GetClientInfo():isPC() then
    return
  end
  if type(enable) ~= "boolean" then
    return
  end
  self.switchShortCutVisibleBtn:setSelected(enable)
end

function MiniUIQQMusicPlayPianoView:IsSwitchBlackKeyBtnEnable(enable)
  if type(enable) ~= "boolean" then
    return
  end
  self.blackKeyVisibleBtn:setSelected(enable)
end

function MiniUIQQMusicPlayPianoView:BlackKeyVisibleBtnVisible(visible)
  self.blackKeyVisibleBtn:setVisible(visible)
  if not visible then
    self.switchShortCutVisibleBtn:setX(self.blackKeyVisibleBtn:getX())
  end
end

function MiniUIQQMusicPlayPianoView:GetVocalRangeIndicatorClickPos(pos)
  if type(pos) ~= "table" or type(pos.x) ~= "number" or type(pos.y) ~= "number" then
    return 0
  end
  local globalPos = self.vocalRangeIndicator:localToGlobal({x = 0, y = 0})
  local indicatorWidth = self.vocalRangeIndicator:getWidth()
  local indicatorHeight = self.vocalRangeIndicator:getHeight()
  if pos.x < globalPos.x or pos.x > globalPos.x + indicatorWidth or pos.y < globalPos.y or pos.y > globalPos.y + indicatorHeight then
    return 0
  end
  if pos.x > globalPos.x and pos.x < globalPos.x + indicatorWidth / 2 and pos.y > globalPos.y and pos.y < globalPos.y + indicatorHeight then
    return -1
  end
  if pos.x > globalPos.x + indicatorWidth / 2 and pos.x < globalPos.x + indicatorWidth and pos.y > globalPos.y and pos.y < globalPos.y + indicatorHeight then
    return 1
  end
end

function MiniUIQQMusicPlayPianoView:UpdateRangeRowView()
  local rowOneControll = self.rangeRow1:getController("c1")
  rowOneControll:setSelectedIndex(0)
  local rowTwoControll = self.rangeRow2:getController("c1")
  rowTwoControll:setSelectedIndex(1)
  local rowThreeControll = self.rangeRow3:getController("c1")
  rowThreeControll:setSelectedIndex(2)
  for index = 1, 3 do
    local rowName = "range_row_" .. index
    local rangeRow = self.rootNode:getChild(rowName)
    if rangeRow then
      for sIndex = 1, 7 do
        local whiteKey = rangeRow:getChild("key_" .. sIndex)
        local numberFont = whiteKey:getChild("number")
        numberFont:setText(tostring(sIndex))
      end
    end
  end
end

function MiniUIQQMusicPlayPianoView:ChangeRangeIndicatorSize(scale)
  if type(scale) ~= "number" or scale < 0 then
    return
  end
  local finishWidth = self.data.oneRowWidth * scale
  self.vocalRangeIndicator:setWidth(finishWidth)
  local texController = self.switchRangeBtn:getController("c1")
  if texController then
    texController:setSelectedIndex(scale - 1)
  end
end

function MiniUIQQMusicPlayPianoView:RowBlackKeyVisible(visible, blackShortCutVisible)
  if type(visible) ~= "boolean" or type(blackShortCutVisible) ~= "boolean" then
    return
  end
  for index = 1, 3 do
    local rowName = "range_row_" .. index
    local rangeRow = self.rootNode:getChild(rowName)
    if rangeRow then
      local bKey1 = rangeRow:getChild("black_key_1")
      bKey1:setVisible(visible)
      local bKey2 = rangeRow:getChild("black_key_2")
      bKey2:setVisible(visible)
      local bKey3 = rangeRow:getChild("black_key_3")
      bKey3:setVisible(visible)
      local bKey4 = rangeRow:getChild("black_key_4")
      bKey4:setVisible(visible)
      local bKey5 = rangeRow:getChild("black_key_5")
      bKey5:setVisible(visible)
      if blackShortCutVisible then
        rangeRow:getChild("black_short_cut_key_1"):setVisible(visible)
        rangeRow:getChild("black_short_cut_key_2"):setVisible(visible)
        rangeRow:getChild("black_short_cut_key_3"):setVisible(visible)
        rangeRow:getChild("black_short_cut_key_4"):setVisible(visible)
        rangeRow:getChild("black_short_cut_key_5"):setVisible(visible)
      end
    end
  end
end

function MiniUIQQMusicPlayPianoView:ShortCutTipVisible(visible, blackKeyVisible)
  if type(visible) ~= "boolean" or type(blackKeyVisible) ~= "boolean" then
    return
  end
  for index = 1, 3 do
    local rowName = "range_row_" .. index
    local rangeRow = self.rootNode:getChild(rowName)
    if rangeRow then
      for sIndex = 1, 7 do
        local shortCutKey = rangeRow:getChild("short_cut_key_" .. sIndex)
        shortCutKey:setVisible(visible)
      end
      for bIndex = 1, 5 do
        local shortCutKey = rangeRow:getChild("black_short_cut_key_" .. bIndex)
        if blackKeyVisible and visible then
          shortCutKey:setVisible(true)
        else
          shortCutKey:setVisible(false)
        end
      end
    end
  end
  self.rootNode:getChild("vocal_range_move_1"):setVisible(visible)
  self.rootNode:getChild("vocal_range_move_2"):setVisible(visible)
end

function MiniUIQQMusicPlayPianoView:SetShortCutKeyTitle(playKeyTable)
  if type(playKeyTable) ~= "table" or #playKeyTable ~= 3 then
    return
  end
  for index = 1, 3 do
    local rowName = "range_row_" .. index
    local playKey = playKeyTable[index]
    local rangeRow = self.rootNode:getChild(rowName)
    if rangeRow and type(playKey) == "table" and #playKey == 2 then
      local whiteKeyShortCut = playKey[1]
      for sIndex = 1, #whiteKeyShortCut do
        local shortCutKey = rangeRow:getChild("short_cut_key_" .. sIndex)
        local shortCutKeyTitle = shortCutKey:getChild("title")
        shortCutKeyTitle:setText(whiteKeyShortCut[sIndex])
        shortCutKey:getChild("arrow"):setVisible(false)
      end
      local blackKeyShortCut = playKey[2]
      local isBlackShowTip = #blackKeyShortCut == 5
      for bIndex = 1, 5 do
        local shortCutKey = rangeRow:getChild("black_short_cut_key_" .. bIndex)
        shortCutKey:setVisible(isBlackShowTip)
        local shortCutKeyTitle = shortCutKey:getChild("title")
        if isBlackShowTip then
          shortCutKeyTitle:setText(blackKeyShortCut[bIndex])
        end
        shortCutKey:getChild("arrow"):setVisible(false)
      end
    end
  end
  local moveLeftShortCutKey = self.rootNode:getChild("vocal_range_move_1")
  moveLeftShortCutKey:getChild("title"):setVisible(false)
  local leftArrow = moveLeftShortCutKey:getChild("arrow")
  leftArrow:setScaleX(-1)
  local moveRightShortCutKey = self.rootNode:getChild("vocal_range_move_2")
  moveRightShortCutKey:getChild("title"):setVisible(false)
end

function MiniUIQQMusicPlayPianoView:RowMusicRangeVisible(visibleOne, visibleTwo, visibleThree)
  if type(visibleOne) ~= "boolean" or type(visibleTwo) ~= "boolean" or type(visibleThree) ~= "boolean" then
    return
  end
  self.rangeRow1:setVisible(visibleOne)
  self.rangeRow2:setVisible(visibleTwo)
  self.rangeRow3:setVisible(visibleThree)
end

function MiniUIQQMusicPlayPianoView:MoveIndicatorToVocalRange(vocalRangeIndex)
  local vocalRangeHolder = self:GetVocalRangeById(vocalRangeIndex)
  if vocalRangeHolder then
    self.vocalRangeIndicator:setX(vocalRangeHolder:getX())
  end
end

function MiniUIQQMusicPlayPianoView:ChangeRangeIndicatorAnchorX(anchorX)
  if type(anchorX) ~= "number" or anchorX < 0 or 1 < anchorX then
    return
  end
  self.vocalRangeIndicator:setPivot(anchorX, 0)
end

function MiniUIQQMusicPlayPianoView:KeyTouchEffect(rowIndex, isBlack, keyIndex, isDown)
  if type(rowIndex) ~= "number" or rowIndex < 0 or 3 < rowIndex then
    return
  end
  if type(isBlack) ~= "boolean" then
    return
  end
  if type(keyIndex) ~= "number" then
    return
  end
  if type(isDown) ~= "boolean" then
    return
  end
  local parent = self.rangeRow1
  if rowIndex == 2 then
    parent = self.rangeRow2
  elseif rowIndex == 3 then
    parent = self.rangeRow3
  end
  if isBlack then
    keyIndex = keyIndex - 7
  end
  local keyName = "key_" .. keyIndex
  if isBlack then
    keyName = "black_" .. keyName
  end
  local keyComponent = parent:getChild(keyName)
  if not keyComponent then
    return
  end
  if isBlack then
    if isDown then
      keyComponent:setScale(0.8, 0.8)
    else
      keyComponent:setScale(1, 1)
    end
  else
    local btnControll = keyComponent:getController("button")
    if isDown then
      btnControll:setSelectedIndex(1)
    else
      btnControll:setSelectedIndex(0)
    end
  end
end

function MiniUIQQMusicPlayPianoView:RegisterClickListener()
  self.rootNodeTouchKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode, UIEventType_TouchMove, function(obj, context)
  end)
  self.closeBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):StopPianoSound(2)
    GetInst("MiniUIManager"):HideUI("MiniUIQQMusicPlayPianoMain")
  end)
  self.blackKeyVisibleBtn:setCustomData(1)
  self.blackKeyVisibleBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.blackKeyVisibleBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):BtnClickedCallback(obj, context)
  end)
  self.switchBkgMusicBtn:setCustomData(2)
  self.switchBkgMusicBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.switchBkgMusicBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):BtnClickedCallback(obj, context)
  end)
  self.switchShortCutVisibleBtn:setCustomData(3)
  self.switchShortCutVisibleBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.switchShortCutVisibleBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):BtnClickedCallback(obj, context)
  end)
  self.switchRangeBtn:setCustomData(4)
  self.switchRangeBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.switchRangeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):BtnClickedCallback(obj, context)
  end)
  self.vocalRangeSwitchBtnBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.vocalRangeSwitchBtn, UIEventType_TouchBegin, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):VocalRangeIndicatorSlided(1, obj, context)
  end)
  self.vocalRangeSwitchBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.vocalRangeSwitchBtn, UIEventType_TouchEnd, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):VocalRangeIndicatorSlided(2, obj, context)
  end)
  self.switchViewBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.switchViewBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):SwitchViewMode(obj, context)
    standReportEvent("408", "PIANO_DETAILS", "ChangeCamera", "click", {
      cid = self.mapid
    })
  end)
  self.pianoWhiteBtnTouchStartKey = {}
  self.pianoWhiteBtnTouchEndKey = {}
  self.pianoBlackBtnTouchStartKey = {}
  self.pianoBlackBtnTouchEndKey = {}
  for index = 1, 3 do
    self.pianoWhiteBtnTouchStartKey[index] = {}
    self.pianoWhiteBtnTouchEndKey[index] = {}
    self.pianoBlackBtnTouchStartKey[index] = {}
    self.pianoBlackBtnTouchEndKey[index] = {}
    self:RegisterRangeRowKeyClick(index)
  end
end

function MiniUIQQMusicPlayPianoView:RegisterRangeRowKeyClick(rowIndex)
  local rowName = "range_row_" .. rowIndex
  local rangeRow = self.rootNode:getChild(rowName)
  if not rangeRow then
    return
  end
  for index = 1, 7 do
    local keyName = "key_" .. index
    local key = rangeRow:getChild(keyName)
    key:setCustomData(index)
    key:setStopMovePassNoMoveListener(true)
    local obj = tolua.cast(key, "miniui.GButton")
    if obj.setSoundVolumeScale then
      obj:setSoundVolumeScale(0)
    end
    self.pianoWhiteBtnTouchStartKey[rowIndex][keyName] = GetInst("MiniUIEventDispatcher"):addEventListener(key, UIEventType_TouchBegin, function(obj, context)
      GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):KeyBtnClickedCallback(true, false, obj, context)
      standReportEvent("408", "PIANO_DETAILS", "PressWhiteKeys", "click", {
        cid = self.mapid
      })
    end)
    self.pianoWhiteBtnTouchEndKey[rowIndex][keyName] = GetInst("MiniUIEventDispatcher"):addEventListener(key, UIEventType_TouchEnd, function(obj, context)
      GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):KeyBtnClickedCallback(false, false, obj, context)
    end)
  end
  for index = 1, 5 do
    local keyName = "black_key_" .. index
    local blackKey = rangeRow:getChild(keyName)
    blackKey:setPivot(0.5, 0)
    blackKey:setCustomData(index + 7)
    blackKey:setStopMovePassNoMoveListener(true)
    local obj = tolua.cast(blackKey, "miniui.GButton")
    if obj.setSoundVolumeScale then
      obj:setSoundVolumeScale(0)
    end
    self.pianoBlackBtnTouchStartKey[rowIndex][keyName] = GetInst("MiniUIEventDispatcher"):addEventListener(blackKey, UIEventType_TouchBegin, function(obj, context)
      GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):KeyBtnClickedCallback(true, true, obj, context)
    end)
    self.pianoBlackBtnTouchEndKey[rowIndex][keyName] = GetInst("MiniUIEventDispatcher"):addEventListener(blackKey, UIEventType_TouchEnd, function(obj, context)
      GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):KeyBtnClickedCallback(false, true, obj, context)
      standReportEvent("408", "PIANO_DETAILS", "PressBlackKeys", "click", {
        cid = self.mapid
      })
    end)
  end
end

function MiniUIQQMusicPlayPianoView:RegisterShortCutKeyListener()
  if not GetClientInfo():isPC() then
    return
  end
  Log("RegisterShortCutKeyListener:" .. self.rootNode:getName())
  local root = self.rootNode:getRoot()
  if not root then
    return
  end
  self.keyDownKey = GetInst("MiniUIEventDispatcher"):addEventListener(root, UIEventType_KeyDown, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):ShortCutKeyCallbackPc(obj, context)
  end)
  self.keyUpKey = GetInst("MiniUIEventDispatcher"):addEventListener(root, UIEventType_KeyUp, function(obj, context)
    GetInst("MiniUIManager"):GetUI("MiniUIQQMusicPlayPianoMain"):ShortCutKeyCallbackPc(obj, context)
  end)
end

function MiniUIQQMusicPlayPianoView:UnRegisterListener()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.rootNode, self.rootNodeTouchKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.closeBtn, self.closeBtnKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.blackKeyVisibleBtn, self.blackKeyVisibleBtnKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.switchBkgMusicBtn, self.switchBkgMusicBtnKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.switchShortCutVisibleBtn, self.switchShortCutVisibleBtnKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.switchRangeBtn, self.switchRangeBtnKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.vocalRangeSwitchBtn, self.vocalRangeSwitchBtnBeginKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.vocalRangeSwitchBtn, self.vocalRangeSwitchBtnEndKey)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.switchViewBtn, self.switchViewBtnKey)
  for index = 1, 3 do
    local rowName = "range_row_" .. index
    local rangeRow = self.rootNode:getChild(rowName)
    local whiteBtnTouchStartListeners = self.pianoWhiteBtnTouchStartKey[index]
    local whiteBtnTouchEndListeners = self.pianoWhiteBtnTouchEndKey[index]
    local blackBtnTouchStartListeners = self.pianoBlackBtnTouchStartKey[index]
    local blackBtnTouchEndListeners = self.pianoBlackBtnTouchEndKey[index]
    if rangeRow and type(whiteBtnTouchStartListeners) == "table" and type(whiteBtnTouchEndListeners) == "table" and type(blackBtnTouchStartListeners) == "table" and type(blackBtnTouchEndListeners) == "table" then
      for whiteIndex = 1, 7 do
        local keyName = "key_" .. whiteIndex
        local key = rangeRow:getChild(keyName)
        local touchStartListenKey = whiteBtnTouchStartListeners[keyName]
        local touchEndListenKey = whiteBtnTouchEndListeners[keyName]
        GetInst("MiniUIEventDispatcher"):removeEventListener(key, touchStartListenKey)
        GetInst("MiniUIEventDispatcher"):removeEventListener(key, touchEndListenKey)
      end
      for blackIndex = 1, 5 do
        local keyName = "black_key_" .. blackIndex
        local blackKey = rangeRow:getChild(keyName)
        local touchStartListenKey = blackBtnTouchStartListeners[keyName]
        local touchEndListenKey = blackBtnTouchEndListeners[keyName]
        GetInst("MiniUIEventDispatcher"):removeEventListener(blackKey, touchStartListenKey)
        GetInst("MiniUIEventDispatcher"):removeEventListener(blackKey, touchEndListenKey)
      end
    end
  end
  self.pianoWhiteBtnTouchStartKey = {}
  self.pianoWhiteBtnTouchEndKey = {}
  self.pianoBlackBtnTouchStartKey = {}
  self.pianoBlackBtnTouchEndKey = {}
  local root = self.rootNode:getRoot()
  if GetClientInfo():isPC() and self.keyDownKey and root then
    GetInst("MiniUIEventDispatcher"):removeEventListener(root, self.keyDownKey)
  end
  if GetClientInfo():isPC() and self.keyUpKey and root then
    GetInst("MiniUIEventDispatcher"):removeEventListener(root, self.keyUpKey)
  end
end
