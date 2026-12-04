local ReplayTheaterTimeShaftNode = ClassEx("ReplayTheaterTimeShaftNode")

function ReplayTheaterTimeShaftNode:Create(param)
  return ClassList.ReplayTheaterTimeShaftNode.new(param)
end

function ReplayTheaterTimeShaftNode:Init(param)
  self.root = param.root
  self.parent = param.parent
  if self.parent then
    self.model = self.parent.model
  end
end

function ReplayTheaterTimeShaftNode:Start()
  self:LinkUI()
  self:RegisterEvents()
end

function ReplayTheaterTimeShaftNode:OnShow()
  self:RefreshTimeGridList()
  self:LensItemUpdate(false)
  self:SubtitleItemUpdate(false)
  self:EffectItemUpdate(false)
  self:MusicItemUpdate(false)
  self:SetSpeed(1)
end

function ReplayTheaterTimeShaftNode:LinkUI()
  self.widgets = {}
  self.widgets.timeGridFrame = self.root:getChildByPath("timeGridFrame")
  self.widgets.timeGridLensTipFrame = self.root:getChildByPath("timeGridLensTipFrame")
  self.widgets.timeGridSubtitleTipFrame = self.root:getChildByPath("timeGridSubtitleTipFrame")
  self.widgets.timeGridMusicTipFrame = self.root:getChildByPath("timeGridMusicTipFrame")
  self.widgets.timeGridEffectTipFrame = self.root:getChildByPath("timeGridEffectTipFrame")
  self.widgets.pointerBar = self.root:getChildByPath("pointerBar")
  self.widgets.pointerBarGrip = self.widgets.pointerBar:getChildByPath("grip")
  self.widgets.speedDesc = self.root:getChildByPath("speedDesc")
  self.widgets.addSpeedBtn = self.root:getChildByPath("addSpeedBtn")
  self.widgets.subSpeedBtn = self.root:getChildByPath("subSpeedBtn")
end

function ReplayTheaterTimeShaftNode:RegisterEvents()
  self.evKeyAddSpeedBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.addSpeedBtn, UIEventType_Click, function(obj, context)
    if self.OnAddSpeedBtnClicked then
      self:OnAddSpeedBtnClicked()
    end
  end)
  self.evKeySubSpeedBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subSpeedBtn, UIEventType_Click, function(obj, context)
    if self.OnSubSpeedBtnClicked then
      self:OnSubSpeedBtnClicked()
    end
  end)
  self.evKeyPointerBarTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.pointerBar, UIEventType_TouchBegin, function(obj, context)
    if self.OnPointerBarTouchBegin then
      context:stopPropagation()
      self:OnPointerBarTouchBegin()
    end
  end)
  self.evKeyPointerBarTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.pointerBar, UIEventType_TouchEnd, function(obj, context)
    if self.OnPointerBarTouchEnd then
      context:stopPropagation()
      self:OnPointerBarTouchEnd()
    end
  end)
  self.evKeyPointerBarGripTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.pointerBarGrip, UIEventType_TouchBegin, function(obj, context)
    if self.OnPointerBarTouchBegin then
      context:stopPropagation()
      self:OnPointerBarTouchBegin()
    end
  end)
  self.evKeyPointerBarGripTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.pointerBarGrip, UIEventType_TouchEnd, function(obj, context)
    if self.OnPointerBarTouchEnd then
      context:stopPropagation()
      self:OnPointerBarTouchEnd()
    end
  end)
end

function ReplayTheaterTimeShaftNode:UnregisterEvents()
  if self.evKeyAddSpeedBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.addSpeedBtn, self.evKeyAddSpeedBtnClicked)
    self.evKeyAddSpeedBtnClicked = nil
  end
  if self.evKeySubSpeedBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subSpeedBtn, self.evKeySubSpeedBtnClicked)
    self.evKeySubSpeedBtnClicked = nil
  end
  if self.evKeyPointerBarTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.pointerBar, self.evKeyPointerBarTouchBegin)
    self.evKeyPointerBarTouchBegin = nil
  end
  if self.evKeyPointerBarTouchEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.pointerBar, self.evKeyPointerBarTouchEnd)
    self.evKeyPointerBarTouchEnd = nil
  end
  if self.evKeyPointerBarGripTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.pointerBar, self.evKeyPointerBarGripTouchBegin)
    self.evKeyPointerBarGripTouchBegin = nil
  end
  if self.evKeyPointerBarGripTouchEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.pointerBar, self.evKeyPointerBarGripTouchEnd)
    self.evKeyPointerBarGripTouchEnd = nil
  end
end

function ReplayTheaterTimeShaftNode:Reset()
  self.widgets.timeGridFrame:removeChildren()
  self.widgets.timeGridLensTipFrame:removeChildren()
  self.widgets.timeGridSubtitleTipFrame:removeChildren()
  self.widgets.timeGridMusicTipFrame:removeChildren()
  self.widgets.timeGridEffectTipFrame:removeChildren()
end

function ReplayTheaterTimeShaftNode:onRemove()
  self:UnregisterEvents()
  self.widgets.timeGridFrame:removeChildren()
  self.widgets.timeGridLensTipFrame:removeChildren()
  self.widgets.timeGridSubtitleTipFrame:removeChildren()
  self.widgets.timeGridMusicTipFrame:removeChildren()
  self.widgets.timeGridEffectTipFrame:removeChildren()
end

function ReplayTheaterTimeShaftNode:OnAddSpeedBtnClicked()
  self:OnSpeedChangeBtnClick(0.5)
end

function ReplayTheaterTimeShaftNode:OnSubSpeedBtnClicked()
  self:OnSpeedChangeBtnClick(-0.5)
end

function ReplayTheaterTimeShaftNode:OnPointerBarTouchBegin()
  if not GetRecordPkgManager():isPause() and self.parent then
    self.parent:SetParseBtnState(true)
  end
end

function ReplayTheaterTimeShaftNode:OnPointerBarTouchEnd()
  local value = self.widgets.pointerBar:getValue()
  if self.parent then
    self.parent:RecordGoForwardOrBack(value * 1000)
  end
end

function ReplayTheaterTimeShaftNode:OnSpeedChangeBtnClick(delta)
  self.model.videoRecodParam.curSpeed = self.model.videoRecodParam.curSpeed + delta
  if self.model.videoRecodParam.curSpeed < 0.5 then
    self.model.videoRecodParam.curSpeed = 0.5
  end
  if self.model.videoRecodParam.curSpeed > 2 then
    self.model.videoRecodParam.curSpeed = 2
  end
  GetRecordPkgManager():setSpeed(self.model.videoRecodParam.curSpeed)
  self:SetSpeed(self.model.videoRecodParam.curSpeed)
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridList()
  local sumTime = self.model.mainParam.sumTime
  local sumSecond = sumTime / 1000
  local sumWidth = self.model.mainParam.sumWidth
  self.singleTime = 1
  if sumSecond <= 60 then
    self.singleTime = 1
  else
    self.singleTime = math.ceil(sumSecond / 60)
  end
  local sumScale = math.floor(sumSecond / self.singleTime)
  self.singleWidth = sumWidth / sumScale
  self:RefreshTimeGridItem(sumScale + 1)
  local timeBar = self.widgets.pointerBar
  timeBar:setMin(0)
  timeBar:setMax(sumSecond)
  timeBar:setMouseWheelVelocity(1)
  local curTime = GetRecordPkgManager():getCurrentTime()
  local maxValue = sumSecond
  local curValue = curTime / sumTime * maxValue
  timeBar:setValue(curValue)
end

function ReplayTheaterTimeShaftNode:OnAddItem(type)
  if type == self.model.SETTING_TYPE.LENS then
  end
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridItem(numItem)
  for index = 1, numItem do
    local item = UIPackage:createObject("ugc_replayTheaterFrame", "TimeGrid")
    if not item then
      break
    end
    item = tolua.cast(item, "miniui.GComponent")
    if not item then
      break
    end
    self.widgets.timeGridFrame:addChild(item)
    local long = item:getChild("uv1")
    local short = item:getChild("uv2")
    local txt = item:getChild("txt")
    if not (long and short) or not txt then
      return
    end
    if index % 5 == 1 then
      long:setVisible(true)
      short:setVisible(false)
      txt:setVisible(true)
      txt:setText(os.date("%M:%S", self.singleTime * (index - 1)))
      item:setPosition((index - 1) * self.singleWidth, 0)
    else
      long:setVisible(false)
      short:setVisible(true)
      txt:setVisible(false)
      item:setPosition((index - 1) * self.singleWidth, 0)
    end
  end
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridLensItemPosition(numItem, showCheck)
  for index = 1, numItem do
    local isNew = false
    local childNum = self.widgets.timeGridLensTipFrame:numChildren()
    local item
    if index <= childNum then
      item = self.widgets.timeGridLensTipFrame:getChildAt(index - 1)
      item:setVisible(true)
    end
    if not item then
      item = UIPackage:createObject("ugc_replayTheaterFrame", "TimeGridLenTip")
      item:setVisible(true)
      isNew = true
    end
    item = tolua.cast(item, "miniui.GComponent")
    if not item then
      break
    end
    if isNew then
      self.widgets.timeGridLensTipFrame:addChild(item)
    end
    local txt = item:getChild("title")
    local bkg = item:getChild("bkg")
    local iconChecked = item:getChild("checked")
    local paramSet = self.model.lensParam.paramSet[index]
    local x = paramSet.startTime / self.model.mainParam.sumTime * self.model.mainParam.sumWidth
    txt:setText(index)
    item:setPosition(x, 0)
    bkg:setVisible(false)
    if paramSet.bJTGL == 1 and index < self.model.lensParam.curLenNum then
      bkg:setVisible(true)
      local timeOffset = self.model.lensParam.paramSet[index + 1].startTime - self.model.lensParam.paramSet[index].startTime
      local width = timeOffset / self.model.mainParam.sumTime * self.model.mainParam.sumWidth + 20
      bkg:setWidth(width)
    end
    if showCheck and index == self.model.lensParam.curBtnIndex and self.parent and self.parent.curSettingType == self.model.SETTING_TYPE.LENS then
      iconChecked:setVisible(true)
    else
      iconChecked:setVisible(false)
    end
  end
  local childNum = self.widgets.timeGridLensTipFrame:numChildren() - 1
  if childNum < 0 or numItem < 0 then
    return
  end
  for index = numItem, childNum do
    local item
    if index <= childNum then
      item = self.widgets.timeGridLensTipFrame:getChildAt(index)
    end
    if item then
      item:setVisible(false)
    end
  end
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridSubtitleItemPosition(numItem, showCheck)
  for index = 1, numItem do
    local isNew = false
    local childNum = self.widgets.timeGridSubtitleTipFrame:numChildren()
    local item
    if index <= childNum then
      item = self.widgets.timeGridSubtitleTipFrame:getChildAt(index - 1)
      item:setVisible(true)
    end
    if not item then
      item = UIPackage:createObject("ugc_replayTheaterFrame", "TimeGridString")
      item:setVisible(true)
      isNew = true
    end
    item = tolua.cast(item, "miniui.GComponent")
    if not item then
      break
    end
    if isNew then
      self.widgets.timeGridSubtitleTipFrame:addChild(item)
    end
    local txt1 = item:getChild("txt1")
    local txt2 = item:getChild("txt2")
    local bkg = item:getChild("bkg")
    local bkgChecked = item:getChild("bkgChecked")
    local icon1Checked = item:getChild("icon1Checked")
    local icon2Checked = item:getChild("icon2Checked")
    local paramSet = self.model.subtitleParam.paramSet[index]
    local x = paramSet.startTime / self.model.mainParam.sumTime * self.model.mainParam.sumWidth
    local width = paramSet.continueTime / self.model.mainParam.sumTime * self.model.mainParam.sumWidth
    item:setPosition(x, 0)
    item:setWidth(width)
    txt1:setText(index)
    txt2:setText(index)
    if showCheck and index == self.model.subtitleParam.curBtnIndex and self.parent and self.parent.curSettingType == self.model.SETTING_TYPE.SUBTITLE then
      bkgChecked:setVisible(true)
      icon1Checked:setVisible(true)
      icon2Checked:setVisible(true)
    else
      bkgChecked:setVisible(false)
      icon1Checked:setVisible(false)
      icon2Checked:setVisible(false)
    end
  end
  local childNum = self.widgets.timeGridSubtitleTipFrame:numChildren() - 1
  if childNum < 0 or numItem < 0 then
    return
  end
  for index = numItem, childNum do
    local item
    if index <= childNum then
      item = self.widgets.timeGridSubtitleTipFrame:getChildAt(index)
    end
    if item then
      item:setVisible(false)
    end
  end
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridMusicItemPosition(numItem, showCheck)
  for index = 1, numItem do
    local isNew = false
    local childNum = self.widgets.timeGridMusicTipFrame:numChildren()
    local item
    if index <= childNum then
      item = self.widgets.timeGridMusicTipFrame:getChildAt(index - 1)
      item:setVisible(true)
    end
    if not item then
      item = UIPackage:createObject("ugc_replayTheaterFrame", "TimeGridMusicTip")
      item:setVisible(true)
      isNew = true
    end
    item = tolua.cast(item, "miniui.GComponent")
    if not item then
      break
    end
    if isNew then
      self.widgets.timeGridMusicTipFrame:addChild(item)
    end
    local txt1 = item:getChild("txt1")
    local txt2 = item:getChild("txt2")
    local bkg = item:getChild("bkg")
    local bkgChecked = item:getChild("bkgChecked")
    local icon1Checked = item:getChild("icon1Checked")
    local icon2Checked = item:getChild("icon2Checked")
    local paramSet = self.model.musicParam.paramSet[index]
    local x = math.floor(paramSet.start_time / 1000) * 1000 / self.model.musicParam.sumTime * 996
    local width = math.floor(paramSet.continued_time / 1000) * 1000 / self.model.musicParam.sumTime * 996
    item:setPosition(x, 0)
    item:setWidth(width)
    txt1:setText(index)
    txt2:setText(index)
    if showCheck and index == self.model.musicParam.curBtnIndex and self.parent and self.parent.curSettingType == self.model.SETTING_TYPE.MUSIC then
      bkgChecked:setVisible(true)
      icon1Checked:setVisible(true)
      icon2Checked:setVisible(true)
    else
      bkgChecked:setVisible(false)
      icon1Checked:setVisible(false)
      icon2Checked:setVisible(false)
    end
  end
  local childNum = self.widgets.timeGridMusicTipFrame:numChildren() - 1
  if childNum < 0 or numItem < 0 then
    return
  end
  for index = numItem, childNum do
    local item
    if index <= childNum then
      item = self.widgets.timeGridMusicTipFrame:getChildAt(index)
    end
    if item then
      item:setVisible(false)
    end
  end
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridEffectItemPosition(numItem, showCheck)
  local curTime = GetRecordPkgManager():getCurrentTime()
  for index = 1, numItem do
    local isNew = false
    local childNum = self.widgets.timeGridEffectTipFrame:numChildren()
    local item
    if index <= childNum then
      item = self.widgets.timeGridEffectTipFrame:getChildAt(index - 1)
      item:setVisible(true)
    end
    if not item then
      item = UIPackage:createObject("ugc_replayTheaterFrame", "TimeGridSpecialEffectsTip")
      item:setVisible(true)
      isNew = true
    end
    item = tolua.cast(item, "miniui.GComponent")
    if not item then
      break
    end
    if isNew then
      self.widgets.timeGridEffectTipFrame:addChild(item)
    end
    local txt1 = item:getChild("txt1")
    local txt2 = item:getChild("txt2")
    local bkg = item:getChild("bkg")
    local bkgChecked = item:getChild("bkgChecked")
    local icon1Checked = item:getChild("icon1Checked")
    local icon2Checked = item:getChild("icon2Checked")
    local paramSet = self.model.specialEffectsParam.paramSet[index]
    local x = math.floor(paramSet.start_time / 1000) * 1000 / self.model.specialEffectsParam.sumTime * 996
    local width = math.floor(paramSet.continued_time / 1000) * 1000 / self.model.specialEffectsParam.sumTime * 996
    if paramSet.start_time + paramSet.continued_time >= self.model.specialEffectsParam.sumTime then
      if curTime <= self.model.specialEffectsParam.sumTime then
        width = math.floor((self.model.specialEffectsParam.sumTime - paramSet.start_time) / 1000) * 1000 / self.model.specialEffectsParam.sumTime * 996
      else
        width = math.floor((curTime - self.model.specialEffectsParam.sumTime + 1000) / 1000) * 1000 / self.model.specialEffectsParam.sumTime * 996
      end
    end
    item:setPosition(x, 0)
    item:setWidth(width)
    txt1:setText(index)
    txt2:setText(index)
    if showCheck and index == self.model.specialEffectsParam.curBtnIndex and self.parent and self.parent.curSettingType == self.model.SETTING_TYPE.EFFECT then
      bkgChecked:setVisible(true)
      icon1Checked:setVisible(true)
      icon2Checked:setVisible(true)
    else
      bkgChecked:setVisible(false)
      icon1Checked:setVisible(false)
      icon2Checked:setVisible(false)
    end
  end
  local childNum = self.widgets.timeGridEffectTipFrame:numChildren() - 1
  if childNum < 0 or numItem < 0 then
    return
  end
  for index = numItem, childNum do
    local item
    if index <= childNum then
      item = self.widgets.timeGridEffectTipFrame:getChildAt(index)
    end
    if item then
      item:setVisible(false)
    end
  end
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridLensItemCheck(showCheck)
  if not self.model.lensParam.curBtnIndex or self.model.lensParam.curBtnIndex <= 0 then
    return
  end
  if self.model.lensParam.curBtnIndex > self.widgets.timeGridLensTipFrame:numChildren() then
    return
  end
  local item = self.widgets.timeGridLensTipFrame:getChildAt(self.model.lensParam.curBtnIndex - 1)
  item = tolua.cast(item, "miniui.GComponent")
  if not item then
    return
  end
  local iconChecked = item:getChild("checked")
  iconChecked:setVisible(showCheck)
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridSubtitleItemCheck(showCheck)
  if not self.model.subtitleParam.curBtnIndex then
    return
  end
  if self.model.subtitleParam.curBtnIndex > self.widgets.timeGridSubtitleTipFrame:numChildren() then
    return
  end
  local item = self.widgets.timeGridSubtitleTipFrame:getChildAt(self.model.subtitleParam.curBtnIndex - 1)
  item = tolua.cast(item, "miniui.GComponent")
  if not item then
    return
  end
  self:SetLongItemCheckState(item, showCheck)
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridMusicItemCheck(showCheck)
  if not self.model.musicParam.curBtnIndex or self.model.musicParam.curBtnIndex <= 0 then
    return
  end
  if self.model.musicParam.curBtnIndex > self.widgets.timeGridMusicTipFrame:numChildren() then
    return
  end
  local item = self.widgets.timeGridMusicTipFrame:getChildAt(self.model.musicParam.curBtnIndex - 1)
  item = tolua.cast(item, "miniui.GComponent")
  if not item then
    return
  end
  self:SetLongItemCheckState(item, showCheck)
end

function ReplayTheaterTimeShaftNode:RefreshTimeGridEffectItemCheck(showCheck)
  if not self.model.specialEffectsParam.curBtnIndex or self.model.specialEffectsParam.curBtnIndex <= 0 then
    return
  end
  if self.model.specialEffectsParam.curBtnIndex > self.widgets.timeGridEffectTipFrame:numChildren() then
    return
  end
  local item = self.widgets.timeGridEffectTipFrame:getChildAt(self.model.specialEffectsParam.curBtnIndex - 1)
  item = tolua.cast(item, "miniui.GComponent")
  if not item then
    return
  end
  self:SetLongItemCheckState(item, showCheck)
end

function ReplayTheaterTimeShaftNode:SetSpeed(speed)
  local nSpeed = tonumber(speed)
  self.model.videoRecodParam.curSpeed = nSpeed
  self.widgets.speedDesc:setText(GetS(7510) .. " X" .. tostring(nSpeed))
end

function ReplayTheaterTimeShaftNode:LensItemUpdate(showCheck)
  self:RefreshTimeGridLensItemPosition(self.model.lensParam.curLenNum, showCheck)
end

function ReplayTheaterTimeShaftNode:SubtitleItemUpdate(showCheck)
  self:RefreshTimeGridSubtitleItemPosition(self.model.subtitleParam.curStringNum, showCheck)
end

function ReplayTheaterTimeShaftNode:MusicItemUpdate(showCheck)
  self:RefreshTimeGridMusicItemPosition(self.model.musicParam.sumMusicNum, showCheck)
end

function ReplayTheaterTimeShaftNode:EffectItemUpdate(showCheck)
  self:RefreshTimeGridEffectItemPosition(self.model.specialEffectsParam.sumSpecialEffectsNum, showCheck)
end

function ReplayTheaterTimeShaftNode:OnSettingFrameConfirm()
  local curSettingType = self.parent and self.parent.curSettingType or self.model.SETTING_TYPE.LENS
  if curSettingType == self.model.SETTING_TYPE.LENS then
    self:RefreshTimeGridLensItemCheck(false)
  elseif curSettingType == self.model.SETTING_TYPE.SUBTITLE then
    self:RefreshTimeGridSubtitleItemCheck(false)
  elseif curSettingType == self.model.SETTING_TYPE.MUSIC then
    self:RefreshTimeGridMusicItemCheck(false)
  elseif curSettingType == self.model.SETTING_TYPE.EFFECT then
    self:RefreshTimeGridEffectItemCheck(false)
  end
end

function ReplayTheaterTimeShaftNode:SetLongItemCheckState(item, check)
  local bkgChecked = item:getChild("bkgChecked")
  local icon1Checked = item:getChild("icon1Checked")
  local icon2Checked = item:getChild("icon2Checked")
  bkgChecked:setVisible(check)
  icon1Checked:setVisible(check)
  icon2Checked:setVisible(check)
end

function ReplayTheaterTimeShaftNode:OnUpdatePointerBar()
  local curTime = GetRecordPkgManager():getCurrentTime()
  local maxValue = self.widgets.pointerBar:getMax()
  local curValue = curTime / self.model.mainParam.sumTime * maxValue
  if maxValue < curValue then
    curValue = maxValue
  end
  self.widgets.pointerBar:setValue(curValue)
end
