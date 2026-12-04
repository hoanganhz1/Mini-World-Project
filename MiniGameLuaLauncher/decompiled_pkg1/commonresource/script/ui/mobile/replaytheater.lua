g_IsShowVideMessageBox = false
local t_Edit_music = {
  "sounds/music/bgm1.ogg",
  "sounds/music/bgm2.ogg",
  "sounds/music/bgm3.ogg",
  "sounds/music/bgm4.ogg",
  "sounds/music/bgm5.ogg",
  "sounds/music/bgm6.ogg",
  "sounds/music/bgm7.ogg",
  "sounds/music/bgm8.ogg"
}
local m_EditMusicParam = {
  sumTime = 0,
  sumMusicNum = 0,
  curBtnIndex = 1,
  frameUI = "MusicEditFrameEditParam",
  curPlayingIndex = 0,
  paramSet = {},
  Init = function(self)
    local num = GetRecordPkgManager():getSoundNum()
    self.curBtnIndex = 1
    self.curPlayingIndex = 0
    self.sumMusicNum = num
    self.sumTime = GetRecordPkgManager():getTotalTime()
    self.paramSet = nil
    self.paramSet = {}
    for i = 1, num do
      local node = GetRecordPkgManager():getSoundByIndex(i - 1)
      table.insert(self.paramSet, {
        start_time = node.start_time,
        continued_time = node.continued_time,
        content = node.content,
        loop = node.loop
      })
    end
  end,
  update = function(self)
    ReplayLayoutTabBtns("MusicEditFrameEditorTabs", #self.paramSet, self.curBtnIndex)
    table.sort(self.paramSet, function(first, second)
      return first.start_time < second.start_time
    end)
    getglobal(self.frameUI):Hide()
    if #self.paramSet > 0 then
      getglobal(self.frameUI):Show()
      local paramSet = self.paramSet[self.curBtnIndex]
      if paramSet then
        getglobal(self.frameUI .. "SelectMusicBtnName"):SetText(GetS(594) .. paramSet.content)
        getglobal(self.frameUI .. "Time1"):SetText(os.date("%M:%S", paramSet.start_time / 1000))
        getglobal(self.frameUI .. "Time2"):SetText(os.date("%M:%S", (paramSet.start_time + paramSet.continued_time) / 1000))
        SetSwitchBtnState("MusicEditFrameEditParamLoopSwitch", paramSet.loop)
      end
    end
    SetTimeScaleTips()
  end,
  AddMusic = function(self)
    local curTime = GetRecordPkgManager():getCurrentTime()
    local needAdd = true
    self:Init()
    for i = 1, #self.paramSet do
      if curTime >= self.paramSet[i].start_time and curTime <= self.paramSet[i].start_time + self.paramSet[i].continued_time then
        needAdd = false
        curBtnIndex = i
        break
      end
    end
    if needAdd then
      local node = {}
      node.start_time = math.floor(curTime / 1000) * 1000
      node.continued_time = 5000
      node.content = "1"
      node.loop = 1
      table.insert(self.paramSet, {
        start_time = node.start_time,
        continued_time = node.continued_time,
        content = node.content,
        loop = node.loop
      })
      curBtnIndex = #self.paramSet
    end
    self:update()
  end,
  DeleteMusic = function(self)
    for i = 1, #self.paramSet do
      if i == self.curBtnIndex then
        table.remove(self.paramSet, i)
        self:update()
        break
      end
    end
  end,
  SaveMusic = function(self)
    GetRecordPkgManager():clearSound()
    for i = 1, #self.paramSet do
      local node = self.paramSet[i]
      GetRecordPkgManager():setSound(node.start_time, node.continued_time, node.content, node.loop)
    end
  end,
  CloseBtn = function(self)
    self:Init()
    self:update()
  end,
  SetMusicTime = function(self)
    local paramSet = self.paramSet[self.curBtnIndex]
    local time1Txt = getglobal(self.frameUI .. "Time1"):GetText()
    local time2Txt = getglobal(self.frameUI .. "Time2"):GetText()
    if time1Txt and 0 < #time1Txt and time2Txt and 0 < #time2Txt then
      local sumSecond = math.floor(self.sumTime / 1000)
      local time1 = ChangeString2Second(time1Txt)
      local time2 = ChangeString2Second(time2Txt)
      Log("good: sumSecond = " .. sumSecond)
      if sumSecond < time1 then
        return
      end
      if sumSecond < time2 then
        time2 = sumSecond
      end
      if time1 and time2 and 0 <= time1 and time1 <= time2 then
        Log("input OK!")
        Log("time1 = " .. time1 .. ", time2 = " .. time2)
        Log("paramSet.start_time = " .. paramSet.start_time)
        Log("paramSet.continued_time = " .. paramSet.continued_time)
        paramSet.start_time = time1 * 1000
        paramSet.continued_time = (time2 - time1) * 1000
        self:update()
      end
    end
  end,
  SetLoop = function(self, state)
    if #self.paramSet > 0 then
      if state then
        self.paramSet[self.curBtnIndex].loop = 1
      else
        self.paramSet[self.curBtnIndex].loop = 0
      end
    end
  end,
  SetContent = function(self, index)
    Log("SetContent: index = " .. index)
    local paramSet = self.paramSet[self.curBtnIndex]
    paramSet.content = tostring(index)
    local path = t_Edit_music[index]
    local loop = false
    if paramSet.loop == "1" then
      loop = true
    end
    GetMusicManager():PlayMusic(path, loop)
    self:update()
  end
}

function SetTimeScaleTips()
  Log("SetTimeScaleTips:")
  local firstUI = "TimeGridMusicTip"
  local infoList = m_EditMusicParam.paramSet
  local sumTime = m_EditMusicParam.sumTime
  for i = 1, 40 do
    local tipUI = firstUI .. i
    local tip = getglobal(tipUI)
    local bkg = getglobal(tipUI .. "Bkg")
    local txt1 = getglobal(tipUI .. "Txt1")
    local txt2 = getglobal(tipUI .. "Txt2")
    local bkgChecked = getglobal(tipUI .. "BkgChecked")
    local icon1Checked = getglobal(tipUI .. "Icon1Checked")
    local icon2Checked = getglobal(tipUI .. "Icon2Checked")
    if i <= #infoList then
      local paramSet = infoList[i]
      local x = math.floor(paramSet.start_time / 1000) * 1000 / sumTime * 996
      local width = math.floor(paramSet.continued_time / 1000) * 1000 / sumTime * 996
      Log("paramSet.start_time = " .. paramSet.start_time .. ", paramSet.continued_time = " .. paramSet.continued_time .. ", x = " .. x .. ", width = " .. width)
      tip:SetPoint("bottomleft", "TimerShaftFrameTimeScale", "bottomleft", x, -55)
      tip:Show()
      tip:SetWidth(width)
      bkg:SetWidth(width)
      txt1:SetText(i)
      txt2:SetText(i)
      if i == m_EditMusicParam.curBtnIndex and getglobal("MusicEditFrame"):IsShown() then
        bkgChecked:SetWidth(width)
        icon1Checked:Show()
        icon2Checked:Show()
        bkgChecked:Show()
      else
        icon1Checked:Hide()
        icon2Checked:Hide()
        bkgChecked:Hide()
      end
    else
      tip:Hide()
    end
  end
end

function MusicEditFrame_OnShow()
  Log("MusicEditFrame_OnShow:")
  m_EditMusicParam:Init()
  m_EditMusicParam:AddMusic()
  ClientCurGame:setOperateUI(true)
end

function MusicEditFrame_OnHide(...)
  ClientCurGame:setOperateUI(false)
end

function MusicEditFrameOkBtn_OnClick()
  m_EditMusicParam:SaveMusic()
  ShowGameTips(GetS(3940), 1)
  getglobal("MusicEditFrame"):Hide()
  getglobal("TimeGridMusicTip" .. m_EditMusicParam.curBtnIndex .. "BkgChecked"):Hide()
  getglobal("TimeGridMusicTip" .. m_EditMusicParam.curBtnIndex .. "Icon1Checked"):Hide()
  getglobal("TimeGridMusicTip" .. m_EditMusicParam.curBtnIndex .. "Icon2Checked"):Hide()
end

function MusicEditFrameDelBtn_OnClick()
  m_EditMusicParam:DeleteMusic()
end

function MusicEditFrameCloseBtn_OnClick()
  m_EditMusicParam:CloseBtn()
  getglobal("MusicEditFrame"):Hide()
  getglobal("TimeGridMusicTip" .. m_EditMusicParam.curBtnIndex .. "BkgChecked"):Hide()
  getglobal("TimeGridMusicTip" .. m_EditMusicParam.curBtnIndex .. "Icon1Checked"):Hide()
  getglobal("TimeGridMusicTip" .. m_EditMusicParam.curBtnIndex .. "Icon2Checked"):Hide()
end

function MusicEditFrame_OnLoad()
  local boxUI = "MusicEditFrameSelectMusicFrameMusicList"
  local planeUI = boxUI .. "Plane"
  local plane = getglobal(planeUI)
  local y = 20
  local n = #t_Edit_music
  for i = 1, n do
    local btnUI = boxUI .. "Btn" .. i
    if not HasUIFrame(btnUI) then
      break
    end
    local ruleId = 25
    local gameRuleDef = DefMgr:getGameRuleDef(ruleId)
    if gameRuleDef then
      local optionDef = DefMgr:getRuleOptionDef(gameRuleDef.OptionID[i])
      if optionDef then
        getglobal(btnUI .. "Item2Name"):SetText(optionDef.DefaultDesc)
      end
    end
    local btn = getglobal(btnUI)
    btn:Show()
    btn:SetPoint("top", planeUI, "top", 0, y)
    y = y + btn:GetHeight() + 15
    getglobal(btnUI):Show()
  end
  getglobal(planeUI):SetHeight(y)
end

function MusicEditFrameEditParamTime1_OnFocusLost()
  m_EditMusicParam:SetMusicTime()
end

function MusicEditFrameEditParamTime1_OnEnterPressed()
  m_EditMusicParam:SetMusicTime()
end

function MusicEditFrameEditParamTime2_OnFocusLost()
  m_EditMusicParam:SetMusicTime()
end

function MusicEditFrameEditParamTime2_OnEnterPressed()
  m_EditMusicParam:SetMusicTime()
end

function RecordMusicSelectItemBtn_OnClick()
  local index = this:GetParentFrame():GetClientID()
  m_EditMusicParam:SetContent(index)
  MusicEditFrameSelectMusicFrameCloseBtn_OnClick()
end

function MusicEditFrameSelectMusicBtn_OnClick()
  getglobal("MusicEditFrameSelectMusicFrame"):Show()
end

function MusicEditFrameSelectMusicFrameCloseBtn_OnClick()
  getglobal("MusicEditFrameSelectMusicFrame"):Hide()
end

function StartAndPauseBtn_OnClick()
  Log("StartAndPauseBtn_OnClick:")
  local index = this:GetParentFrame():GetClientID()
  for i = 1, #t_Edit_music do
    local btnUI = "MusicEditFrameSelectMusicFrameMusicListBtn" .. i .. "Item1"
    local stop = getglobal(btnUI .. "Stop")
    local Normal = getglobal(btnUI .. "Normal")
    if index == i then
      Log("index = " .. i)
      local path = t_Edit_music[i]
      if stop:IsShown() then
        Log("stop:")
        GetMusicManager():StopMusic()
        stop:Hide()
        Normal:Show()
      else
        Log("start:")
        GetMusicManager():PlayMusic(path, true)
        stop:Show()
        Normal:Hide()
      end
    else
      stop:Hide()
      Normal:Show()
    end
  end
end

function RecordBottomShortcutBtnLayout()
  local videoShortCut_Max_Num = 7
  local t_shortcut = {
    "icon_play_white",
    "icon_preview",
    "icon_video_add",
    "icon_video_edit",
    "icon_Barrage",
    "icon_sound_effect",
    "icon_special_effects"
  }
  for i = 1, videoShortCut_Max_Num do
    local pushedBG = getglobal("VideoShortcutItem" .. i .. "PushedBG")
    local normal = getglobal("VideoShortcutItem" .. i .. "Normal")
    local num = getglobal("VideoShortcutItem" .. i .. "Num")
    if i == 1 then
      pushedBG:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      normal:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      pushedBG:SetSize(35, 42)
      normal:SetSize(35, 42)
    else
      pushedBG:SetTextureHuiresXml("ui/mobile/texture2/videotape.xml")
      normal:SetTextureHuiresXml("ui/mobile/texture2/videotape.xml")
      pushedBG:SetSize(55, 55)
      normal:SetSize(55, 55)
    end
    normal:SetTexUV(t_shortcut[i])
    pushedBG:SetTexUV(t_shortcut[i])
    num:SetText(i)
  end
end

function ChangeString2Second(in_str)
  Log("ChangeString2Second:")
  local flag = string.find(in_str, ":")
  local m = 0
  local s = 0
  if flag then
    m = tonumber(string.sub(in_str, 1, flag - 1))
    s = tonumber(string.sub(in_str, flag + 1, -1))
  else
    return tonumber(in_str)
  end
  local sumSecond = 60 * m + s
  Log("m = " .. m .. ", s = " .. s .. ", sumSecond = " .. sumSecond)
  return sumSecond
end

local m_MainParam = {
  sumTime = 0,
  sumWidth = 960,
  bIsPreview = false,
  nPreviewTime = 0
}
local m_EditLensParam = {
  curLenNum = 0,
  curBtnIndex = 1,
  bDirty = false,
  paramSet = {},
  Init = function(self)
    Log("m_EditLensParam:Init:")
    self.curLenNum = GetRecordPkgManager():getCameraNum()
    Log("curLenNum = " .. self.curLenNum)
    self:InitSet()
    self:update()
  end,
  InitSet = function(self)
    Log("m_EditLensParam: InitSet:")
    self.paramSet = nil
    self.paramSet = {}
    for i = 1, self.curLenNum do
      local nodedata = GetRecordPkgManager():getCameraNodeByIndex(i - 1)
      self:AddSet(nodedata, false)
    end
    self.bDirty = false
  end,
  AddSet = function(self, nodedata, _isNew)
    Log("AddSet:")
    Log("nodedata.start_time = " .. nodedata.start_time)
    table.insert(self.paramSet, {
      slider = {
        {
          min = 0,
          max = 360,
          step = 1,
          nameId = 7528,
          curval = nodedata.yaw
        },
        {
          min = 0,
          max = 360,
          step = 1,
          nameId = 7528,
          curval = nodedata.pitch
        },
        {
          min = 0.5,
          max = 2,
          step = 0.5,
          nameId = 7510,
          ValShowType = "One_Decimal",
          curval = nodedata.speed
        }
      },
      startTime = nodedata.start_time,
      bJTGL = nodedata.relatenext
    })
    if _isNew then
      self:Init()
      self:update()
      self.bDirty = true
    end
    Log("speed = " .. nodedata.speed)
  end,
  DeleteOne = function(self)
    Log("m_EditLensParam: DeleteOne:")
    if self.curLenNum > 0 then
      for i = 1, #self.paramSet do
        if i == self.curBtnIndex then
          GetRecordPkgManager():delCameraPos(self.paramSet[i].startTime)
          table.remove(self.paramSet, i)
          self.curLenNum = self.curLenNum - 1
          self.curBtnIndex = self.curBtnIndex - 1
          if 1 > self.curBtnIndex then
            self.curBtnIndex = 1
          end
          self:update()
          self.bDirty = true
          break
        end
      end
    end
  end,
  update = function(self)
    Log("m_EditLensParam: update:")
    ReplayLayoutTabBtns("LensEditFrameLeftFrame", self.curLenNum, self.curBtnIndex)
    getglobal("LensEditFrameRightFrame"):Hide()
    if self.curLenNum > 0 then
      getglobal("LensEditFrameRightFrame"):Show()
      local paramSet = self.paramSet[self.curBtnIndex]
      local slider = paramSet.slider
      local frameUI = "LensEditFrameRightFrame"
      for i = 1, #slider do
        local sliderUI = frameUI .. "Slider" .. i
        local name = getglobal(sliderUI .. "Name")
        local desc = getglobal(sliderUI .. "Desc")
        local bar = getglobal(sliderUI .. "Bar")
        if i == 1 then
          name:SetText(GetS(slider[i].nameId) .. "(X)")
          desc:SetText(GetS(7543))
        elseif i == 2 then
          name:SetText(GetS(slider[i].nameId) .. "(Y)")
          desc:SetText(GetS(7543))
        else
          name:SetText(GetS(slider[i].nameId))
          desc:SetText("X")
        end
        bar:SetMaxValue(slider[i].max)
        bar:SetMinValue(slider[i].min)
        bar:SetValueStep(slider[i].step)
        bar:SetValue(slider[i].curval)
      end
      getglobal("LensEditFrameRightFrameTimeTxt"):SetText(os.date("%M:%S", paramSet.startTime / 1000))
      SetSwitchBtnState("LensEditFrameRightFrameJTGLSwitch", paramSet.bJTGL)
    end
    for i = 1, 40 do
      local tip = getglobal("TimeGridLenTip" .. i)
      local txt = getglobal("TimeGridLenTip" .. i .. "Txt")
      local bkg = getglobal("TimeGridLenTip" .. i .. "Bkg")
      local iconChecked = getglobal("TimeGridLenTip" .. i .. "IconChecked")
      if i <= self.curLenNum then
        local paramSet = self.paramSet[i]
        local x = paramSet.startTime / m_MainParam.sumTime * m_MainParam.sumWidth
        txt:SetText(i)
        tip:SetPoint("bottomleft", "TimerShaftFrameTimeScale", "bottomleft", x, -8)
        tip:Show()
        Log("ShowLenTip: startTime = " .. paramSet.startTime .. ", sumTime = " .. m_MainParam.sumTime .. ", x = " .. x)
        bkg:Hide()
        if i == self.curBtnIndex and getglobal("LensEditFrame"):IsShown() then
          iconChecked:Show()
        else
          iconChecked:Hide()
        end
        if paramSet.bJTGL == 1 and i < self.curLenNum then
          bkg:Show()
          local timeOffset = self.paramSet[i + 1].startTime - self.paramSet[i].startTime
          local width = timeOffset / m_MainParam.sumTime * m_MainParam.sumWidth + 20
          bkg:SetWidth(width)
        end
      else
        tip:Hide()
      end
    end
    if self.curLenNum <= 0 then
      getglobal("LensEditFrameEmptyFrame"):Show()
    else
      getglobal("LensEditFrameEmptyFrame"):Hide()
    end
  end,
  SetJTGL = function(self, state)
    Log("m_EditLensParam: SetJTGL:")
    if self.curLenNum > 0 then
      if state then
        self.paramSet[self.curBtnIndex].bJTGL = 1
      else
        self.paramSet[self.curBtnIndex].bJTGL = 0
      end
      self:update()
      self.bDirty = true
    end
  end,
  SaveSet = function(self)
    Log("m_EditLensParam: SaveSet:")
    for i = 1, #self.paramSet do
      local paramSet = self.paramSet[i]
      local slider = paramSet.slider
      local nodedata = GetRecordPkgManager():getCameraNodeByStartTime(paramSet.startTime)
      nodedata.yaw = paramSet.slider[1].curval
      nodedata.pitch = paramSet.slider[2].curval
      nodedata.speed = paramSet.slider[3].curval
      nodedata.relatenext = paramSet.bJTGL
      GetRecordPkgManager():setCameraPos(nodedata.start_time, nodedata.x, nodedata.y, nodedata.z, nodedata.yaw, nodedata.pitch, nodedata.speed, nodedata.relatenext)
    end
    self.bDirty = false
  end
}
local m_EditTextParam = {
  curBtnIndex = 1,
  curStringNum = 0,
  frameUI = "SubtitleEditFrameParam",
  paramSet = {},
  Init = function(self)
    Log("m_EditTextParam:Init:")
    self.curStringNum = GetRecordPkgManager():getCharacterNum()
    Log("curStringNum = " .. self.curStringNum)
    self:InitSet()
    self:update()
  end,
  InitSet = function(self)
    Log("m_EditTextParam: InitSet:")
    local oldNum = self.curStringNum
    self.paramSet = nil
    self.paramSet = {}
    for i = 1, self.curStringNum do
      local nodedata = GetRecordPkgManager():getCharacterByIndex(i - 1)
      self:AddSet(nodedata, false)
    end
    self.curStringNum = oldNum
  end,
  AddSet = function(self, nodedata, _isNew)
    Log("m_EditTextParam: AddSet:")
    Log("nodedata.start_time = " .. nodedata.start_time)
    if _isNew and self.curStringNum > 0 then
      Log("AddNewString: nodedata.start_time = " .. nodedata.start_time)
      for i = 1, self.curStringNum do
        local startTime = self.paramSet[i].startTime
        local stopTime = startTime + self.paramSet[i].continueTime
        if startTime <= nodedata.start_time and stopTime >= nodedata.start_time then
          Log("startTime = " .. startTime .. ", stopTime = " .. stopTime)
          Log("modifyIndex =" .. i)
          self.curBtnIndex = i
          return
        end
      end
    end
    table.insert(self.paramSet, {
      slider = {
        {
          min = 1,
          max = 3,
          step = 1,
          curval = nodedata.pos,
          nameId = 7541,
          desc = {
            7544,
            7545,
            7546
          }
        },
        {
          min = 1,
          max = 3,
          step = 1,
          curval = nodedata.front,
          nameId = 7542,
          desc = {
            7549,
            7548,
            7547
          }
        }
      },
      startTime = math.floor(nodedata.start_time / 1000) * 1000,
      continueTime = math.floor(nodedata.continued_time / 1000) * 1000,
      content = nodedata.content,
      isNew = _isNew
    })
    if _isNew then
      GetRecordPkgManager():setCharacter(nodedata.start_time, nodedata.continued_time, nodedata.content, nodedata.pos, nodedata.front)
      self:Init()
    else
    end
    self.curBtnIndex = self.curStringNum
  end,
  update = function(self)
    Log("m_EditTextParam: update:")
    ReplayLayoutTabBtns("SubtitleEditFrameTabs", self.curStringNum, self.curBtnIndex)
    getglobal("SubtitleEditFrameParam"):Hide()
    if self.curStringNum > 0 then
      getglobal("SubtitleEditFrameParam"):Show()
      local paramSet = self.paramSet[self.curBtnIndex]
      if paramSet then
        local slider = paramSet.slider
        for i = 1, #slider do
          local sliderUI = self.frameUI .. "Slider" .. i
          local name = getglobal(sliderUI .. "Name")
          name:SetText(GetS(slider[i].nameId))
          for j = 1, 3 do
            local btnName = getglobal(sliderUI .. "Btn" .. j .. "Name")
            local btnTick = getglobal(sliderUI .. "Btn" .. j .. "Tick")
            btnName:SetText(GetS(slider[i].desc[j]))
            if slider[i].curval == j then
              btnTick:Show()
            else
              btnTick:Hide()
            end
          end
        end
        getglobal(self.frameUI .. "DescEdit"):SetText(paramSet.content)
        getglobal(self.frameUI .. "Time1"):SetText(os.date("%M:%S", paramSet.startTime / 1000))
        getglobal(self.frameUI .. "Time2"):SetText(os.date("%M:%S", (paramSet.startTime + paramSet.continueTime) / 1000))
      end
    end
    for i = 1, 40 do
      local tipUI = "TimeGridString" .. i
      local tip = getglobal(tipUI)
      local bkg = getglobal(tipUI .. "Bkg")
      local txt1 = getglobal(tipUI .. "Txt1")
      local txt2 = getglobal(tipUI .. "Txt2")
      local bkgChecked = getglobal(tipUI .. "BkgChecked")
      local icon1Checked = getglobal(tipUI .. "Icon1Checked")
      local icon2Checked = getglobal(tipUI .. "Icon2Checked")
      if i <= self.curStringNum then
        local paramSet = self.paramSet[i]
        local x = paramSet.startTime / m_MainParam.sumTime * m_MainParam.sumWidth
        local width = paramSet.continueTime / m_MainParam.sumTime * m_MainParam.sumWidth
        tip:SetPoint("bottomleft", "TimerShaftFrameTimeScale", "bottomleft", x, -30)
        tip:Show()
        tip:SetWidth(width)
        bkg:SetWidth(width)
        txt1:SetText(i)
        txt2:SetText(i)
        Log("ShowLenTip: startTime = " .. paramSet.startTime .. ", sumTime = " .. m_MainParam.sumTime .. ", x = " .. x)
        if i == self.curBtnIndex and getglobal("SubtitleEditFrame"):IsShown() then
          bkgChecked:SetWidth(width)
          bkgChecked:Show()
          icon1Checked:Show()
          icon2Checked:Show()
        else
          bkgChecked:Hide()
          icon1Checked:Hide()
          icon2Checked:Hide()
        end
      else
        tip:Hide()
      end
    end
    if self.curStringNum <= 0 then
      getglobal("SubtitleEditFrameEmptyFrame"):Show()
    else
      getglobal("SubtitleEditFrameEmptyFrame"):Hide()
    end
  end,
  updateSliderDesc = function(self)
    Log("updateSliderDesc:")
    if self.curStringNum > 0 then
      getglobal("SubtitleEditFrameParam"):Show()
      local paramSet = self.paramSet[self.curBtnIndex]
      local slider = paramSet.slider
      for i = 1, #slider do
        local sliderUI = self.frameUI .. "Slider" .. i
      end
    end
  end,
  SetTime = function(self)
    Log("SubtitleEditFrameParam: SetTime:")
    local paramSet = self.paramSet[self.curBtnIndex]
    local time1Txt = getglobal(self.frameUI .. "Time1"):GetText()
    local time2Txt = getglobal(self.frameUI .. "Time2"):GetText()
    if time1Txt and 0 < #time1Txt and time2Txt and 0 < #time2Txt then
      local sumSecond = math.floor(m_MainParam.sumTime / 1000)
      local time1 = ChangeString2Second(time1Txt)
      local time2 = ChangeString2Second(time2Txt)
      Log("good: sumSecond = " .. sumSecond)
      if sumSecond < time1 then
        return
      end
      if sumSecond < time2 then
        time2 = sumSecond
      end
      if time1 and time2 and 0 <= time1 and time1 <= time2 then
        Log("input OK!")
        Log("time1 = " .. time1 .. ", time2 = " .. time2)
        Log("paramSet.startTime = " .. paramSet.startTime)
        Log("paramSet.continueTime = " .. paramSet.continueTime)
        local bDirty = false
        if math.floor(paramSet.startTime / 1000) ~= time1 then
          Log("time1 Changed!")
          paramSet.startTime = time1 * 1000
          bDirty = true
        end
        if math.floor(paramSet.continueTime / 1000) ~= time2 - time1 then
          Log("time2 Changed!")
          paramSet.continueTime = (time2 - time1) * 1000
          bDirty = true
        end
        if bDirty then
          self:update()
        end
      end
    end
  end,
  SetContent = function(self)
    Log("SubtitleEditFrameParam: SetContent:")
    local content = getglobal(self.frameUI .. "DescEdit"):GetText()
    content = ReplaceFilterString(content)
    self.paramSet[self.curBtnIndex].content = content
  end,
  SaveSet = function(self)
    Log("SubtitleEditFrameParam: SaveSet:")
    for i = 1, #self.paramSet do
      Log("i = " .. i)
      local paramSet = self.paramSet[i]
      local nodedata = {}
      nodedata.start_time = paramSet.startTime
      nodedata.continued_time = paramSet.continueTime
      nodedata.content = paramSet.content
      nodedata.pos = paramSet.slider[1].curval
      nodedata.front = paramSet.slider[2].curval
      GetRecordPkgManager():setCharacterByIndex(i - 1, nodedata.start_time, nodedata.continued_time, nodedata.content, nodedata.pos, nodedata.front)
    end
  end,
  DeleteOne = function(self)
    Log("SubtitleEditFrameParam: DeleteOne:")
    if self.curStringNum > 0 then
      for i = 1, #self.paramSet do
        if i == self.curBtnIndex then
          GetRecordPkgManager():delCharacter(self.paramSet[i].startTime)
          table.remove(self.paramSet, i)
          self.curStringNum = self.curStringNum - 1
          self.curBtnIndex = self.curBtnIndex - 1
          if 1 > self.curBtnIndex then
            self.curBtnIndex = 1
          end
          self:update()
          break
        end
      end
    end
  end
}
local SpecialEffectsList = {
  GetS(7578),
  GetS(7579),
  GetS(7580),
  GetS(7582)
}
local SpecialEffectsListIcon = {
  "luzhi_bd_bubble",
  "luzhi_bd_yunwu",
  "luzhi_bd_star",
  "luzhi_bd_flower"
}
local m_EditSpecialEffectsParam = {
  sumTime = 0,
  sumSpecialEffectsNum = 0,
  curBtnIndex = 1,
  frameUI = "SpecialEffectsEditFrameParam",
  curPlayingIndex = 0,
  paramSet = {},
  Init = function(self)
    local num = GetRecordPkgManager():getEffectNum()
    self.curBtnIndex = 1
    self.curPlayingIndex = 0
    self.sumSpecialEffectsNum = num
    self.sumTime = GetRecordPkgManager():getTotalTime()
    self.paramSet = nil
    self.paramSet = {}
    for i = 1, num do
      local node = GetRecordPkgManager():getEffectByIndex(i - 1)
      table.insert(self.paramSet, {
        start_time = node.start_time,
        continued_time = node.continued_time,
        effectid = node.effectid
      })
    end
  end,
  update = function(self)
    ReplayLayoutTabBtns("SpecialEffectsEditFrameTabs", #self.paramSet, self.curBtnIndex)
    table.sort(self.paramSet, function(first, second)
      return first.start_time < second.start_time
    end)
    getglobal(self.frameUI):Hide()
    if #self.paramSet > 0 then
      getglobal(self.frameUI):Show()
      local paramSet = self.paramSet[self.curBtnIndex]
      if paramSet then
        for i = 1, #SpecialEffectsList do
          if i == paramSet.effectid then
            getglobal("SpecialEffectsEditFrameParamBtn" .. i .. "Checked"):Show()
          else
            getglobal("SpecialEffectsEditFrameParamBtn" .. i .. "Checked"):Hide()
          end
        end
        getglobal(self.frameUI .. "Time1"):SetText(os.date("%M:%S", paramSet.start_time / 1000))
        getglobal(self.frameUI .. "Time2"):SetText(os.date("%M:%S", (paramSet.start_time + paramSet.continued_time) / 1000))
      end
    end
    SetTimeSpecialEffectsTips()
  end,
  AddSpecialEffects = function(self)
    local curTime = GetRecordPkgManager():getCurrentTime()
    local needAdd = true
    self:Init()
    for i = 1, #self.paramSet do
      if curTime >= self.paramSet[i].start_time and curTime <= self.paramSet[i].start_time + self.paramSet[i].continued_time then
        needAdd = false
        self.curBtnIndex = i
        break
      end
    end
    if needAdd then
      local node = {}
      node.start_time = math.floor(curTime / 1000) * 1000
      node.continued_time = 5000
      node.effectid = 1
      table.insert(self.paramSet, {
        start_time = node.start_time,
        continued_time = node.continued_time,
        effectid = node.effectid
      })
      table.sort(self.paramSet, function(first, second)
        return first.start_time < second.start_time
      end)
      for i = 1, #self.paramSet do
        if curTime >= self.paramSet[i].start_time and curTime <= self.paramSet[i].start_time + self.paramSet[i].continued_time then
          self.curBtnIndex = i
          break
        end
      end
    end
    self:update()
  end,
  DeleteSpecialEffects = function(self)
    for i = 1, #self.paramSet do
      if i == self.curBtnIndex then
        table.remove(self.paramSet, i)
        self:update()
        break
      end
    end
  end,
  SaveSpecialEffects = function(self)
    GetRecordPkgManager():clearEffect()
    for i = 1, #self.paramSet do
      local node = self.paramSet[i]
      GetRecordPkgManager():setEffect(node.start_time, node.continued_time, node.effectid)
    end
  end,
  CloseBtn = function(self)
    self:Init()
    self:update()
  end,
  SetSpecialEffectsTime = function(self)
    local paramSet = self.paramSet[self.curBtnIndex]
    local time1Txt = getglobal(self.frameUI .. "Time1"):GetText()
    local time2Txt = getglobal(self.frameUI .. "Time2"):GetText()
    if time1Txt and 0 < #time1Txt and time2Txt and 0 < #time2Txt then
      local sumSecond = math.floor(self.sumTime / 1000)
      local time1 = ChangeString2Second(time1Txt)
      local time2 = ChangeString2Second(time2Txt)
      Log("good: sumSecond = " .. sumSecond)
      if sumSecond < time1 then
        return
      end
      if sumSecond < time2 then
        time2 = sumSecond
      end
      if time1 and time2 and 0 <= time1 and time1 <= time2 then
        Log("input OK!")
        Log("time1 = " .. time1 .. ", time2 = " .. time2)
        Log("paramSet.start_time = " .. paramSet.start_time)
        Log("paramSet.continued_time = " .. paramSet.continued_time)
        paramSet.start_time = time1 * 1000
        paramSet.continued_time = (time2 - time1) * 1000
        self:update()
      end
    end
  end,
  SetContent = function(self, index)
    Log("SetContent: index = " .. index)
    local paramSet = self.paramSet[self.curBtnIndex]
    paramSet.effectid = tonumber(index)
    self:update()
  end
}

function ReplayTheaterFrame_OnLoad()
  this:setUpdateTime(0.1)
  RecordBottomShortcutBtnLayout()
end

function ReplayTheaterFrameCloseBtn_OnClick()
  MessageBox(5, GetS(7536), function(btn)
    if btn == "left" then
      MainMenuBtn_OnClick()
      getglobal("ReplayTheaterFrame"):Hide()
    end
  end)
end

function ReplayTheaterFrame_OnEvent()
end

function ReplayTheaterFrame_OnUpdate()
  if not GetRecordPkgManager():isPause() then
    local curTime = GetRecordPkgManager():getCurrentTime()
    local maxValue = getglobal("TimerShaftFrameTimePointerBar"):GetMaxValue()
    local curValue = curTime / m_MainParam.sumTime * maxValue
    getglobal("TimerShaftFrameTimePointerBar"):SetValue(curValue)
  end
  if PreviewVideo then
    press_btn("VideoShortcutItem2")
    PreviewVideo = false
  end
end

function ReplayTheaterFrame_OnShow()
  Log("ReplayTheaterFrame_OnShow:")
  SetBottomParseBtnState(true)
  InitTimeScaleFrame()
  if isAbroadEvn() then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc.worldid then
      setkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.LAST_PLAY_TIME .. tostring(worldDesc.worldid), os.time())
      setkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.PLAY_TIME_CHECK_POINT_TIME .. tostring(worldDesc.worldid), os.time())
      if GetInst("NewMapCommonControl") then
        GetInst("NewMapCommonControl"):StartAddupPlayTime(worldDesc.worldid)
      end
    end
    print("ReplayTheaterFrame_OnShow worldDesc.worldid", worldDesc.worldid)
  end
end

function ReplayTheaterFrame_OnHide()
  if isAbroadEvn() and GetInst("NewMapCommonControl") then
    GetInst("NewMapCommonControl"):StopAddupPlayTime()
  end
end

function ShortcutTemplate_OnClick()
  Log("ShortcutTemplate_OnClick:")
  local index = this:GetClientID()
  print(index)
  if index == 1 then
    local btn = getglobal("VideoShortcutItem1")
    local userData = btn:GetClientUserData(0)
    if userData == 0 then
      SetBottomParseBtnState(true)
    else
      SetBottomParseBtnState(false)
    end
  elseif index == 2 then
    Record_EnterPreview(true)
  elseif index == 3 then
    ShowGameTips(GetS(7524), 3)
    AddNewLen()
  elseif index == 4 then
    GetRecordPkgManager():setEdit(true)
    getglobal("LensEditFrame"):Show()
  elseif index == 5 then
    getglobal("SubtitleEditFrame"):Show()
    AddString2VideoRecord()
  elseif index == 6 then
    getglobal("MusicEditFrame"):Show()
    SetBottomParseBtnState(true)
  elseif index == 7 then
    getglobal("SpecialEffectsEditFrame"):Show()
    SetBottomParseBtnState(true)
  end
  ShortcutTemp_HandleAccekey(index)
  if getglobal("ShortcutBtnTipsFrame"):IsShown() then
    getglobal("ShortcutBtnTipsFrame"):Hide()
  end
end

function ShortcutTemplate_OnClick_PC(...)
  ShortcutTemplate_OnClick()
end

function ShortcutTemplate_OnClick_Mobile(...)
  local index = this:GetClientID()
  local btnTips = {
    GetS(7572),
    GetS(7573),
    GetS(7574),
    GetS(7525),
    GetS(7540),
    GetS(7552),
    GetS(7575)
  }
  local btn = getglobal("VideoShortcutItem1")
  local userData = btn:GetClientUserData(0)
  if userData == 0 then
    btnTips[1] = GetS(4769)
  else
    btnTips[1] = GetS(7572)
  end
  getglobal("TipsFrameType1Font"):SetText(btnTips[index])
  getglobal("TipsFrame"):Show()
  getglobal("TipsFrameType2"):Hide()
  getglobal("TipsFrameType1"):Show()
  getglobal("TipsFrameType1Search"):Hide()
  getglobal("TipsFrameBan"):Hide()
  tipsDisplayTime = 1
  ShortcutTemplate_OnClick()
end

function ShortcutTemp_HandleAccekey(key_number)
  Log("ShortcutTemp_HandleAccekey:")
  local frames = {
    "LensEditFrame",
    "SubtitleEditFrame",
    "MusicEditFrame",
    "SpecialEffectsEditFrame"
  }
  if key_number == 4 or key_number == 5 or key_number == 6 or key_number == 7 then
    local curIndex = key_number - 3
    for i = 1, #frames do
      local frame = getglobal(frames[i])
      if i == curIndex then
      elseif frame:IsShown() then
        if i == 1 then
          getglobal("TimeGridLenTip" .. m_EditLensParam.curBtnIndex .. "IconChecked"):Hide()
        elseif i == 2 then
          getglobal("TimeGridString" .. m_EditTextParam.curBtnIndex .. "BkgChecked"):Hide()
          getglobal("TimeGridString" .. m_EditTextParam.curBtnIndex .. "Icon1Checked"):Hide()
          getglobal("TimeGridString" .. m_EditTextParam.curBtnIndex .. "Icon2Checked"):Hide()
        elseif i == 3 then
          getglobal("TimeGridMusicTip" .. m_EditMusicParam.curBtnIndex .. "BkgChecked"):Hide()
          getglobal("TimeGridMusicTip" .. m_EditMusicParam.curBtnIndex .. "Icon1Checked"):Hide()
          getglobal("TimeGridMusicTip" .. m_EditMusicParam.curBtnIndex .. "Icon2Checked"):Hide()
        elseif i == 4 then
          getglobal("TimeGridSpecialEffectsTip" .. m_EditSpecialEffectsParam.curBtnIndex .. "BkgChecked"):Hide()
          getglobal("TimeGridSpecialEffectsTip" .. m_EditSpecialEffectsParam.curBtnIndex .. "Icon1Checked"):Hide()
          getglobal("TimeGridSpecialEffectsTip" .. m_EditSpecialEffectsParam.curBtnIndex .. "Icon2Checked"):Hide()
        end
        frame:Hide()
      end
    end
  end
end

function ShortcutTemplate_OnMouseEnter_PC(...)
  local index = this:GetClientID()
  local btnName = this:GetName()
  local tips = getglobal("ShortcutBtnTipsFrame")
  local tipsBkg = getglobal("ShortcutBtnTipsFrameBkg")
  local tipsDesc = getglobal("ShortcutBtnTipsFrameDesc")
  local btnTips = {
    GetS(7572),
    GetS(7573),
    GetS(7574),
    GetS(7525),
    GetS(7540),
    GetS(7552),
    GetS(7575)
  }
  local btn = getglobal("VideoShortcutItem1")
  local userData = btn:GetClientUserData(0)
  if userData == 0 then
    btnTips[1] = GetS(4769)
  else
    btnTips[1] = GetS(7572)
  end
  if index == 1 or index == 2 then
    tipsDesc:SetWidth(90)
  else
    tipsDesc:SetWidth(150)
  end
  tipsDesc:SetText(btnTips[index])
  if not CurMainPlayer:isSightMode() then
    tips:Show()
  else
    return
  end
end

function ShortcutTemplate_OnMouseLeave_PC(...)
  getglobal("ShortcutBtnTipsFrame"):Hide()
end

function SetBottomParseBtnState(bIsParse)
  Log("SetBottomParseBtnState:")
  local pushedBG = getglobal("VideoShortcutItem1PushedBG")
  local normal = getglobal("VideoShortcutItem1Normal")
  local btn = getglobal("VideoShortcutItem1")
  if bIsParse then
    Log("Parse...")
    GetRecordPkgManager():setPause(true)
    pushedBG:SetTexUV("icon_play_white")
    normal:SetTexUV("icon_play_white")
    btn:SetClientUserData(0, 1)
  else
    Log("Play...")
    GetRecordPkgManager():setPause(false)
    pushedBG:SetTexUV("icon_pause_white")
    normal:SetTexUV("icon_pause_white")
    btn:SetClientUserData(0, 0)
  end
end

function InitTimeScaleFrame()
  Log("InitTimeScaleFrame:")
  local sumTime = m_MainParam.sumTime
  local sumSecond = sumTime / 1000
  local sumWidth = m_MainParam.sumWidth
  local singleTime = 1
  if sumSecond <= 60 then
    singleTime = 1
  else
    singleTime = math.ceil(sumSecond / 60)
  end
  local sumScale = sumSecond / singleTime
  local singleWidth = sumWidth / sumScale
  Log("sumScale = " .. sumScale .. ", singleWidth = " .. singleWidth .. ", singleTime = " .. singleTime)
  for i = 1, 61 do
    local itemUI = "TimeGrid" .. i
    local item = getglobal(itemUI)
    local long = getglobal(itemUI .. "UV1")
    local short = getglobal(itemUI .. "UV2")
    local time2 = getglobal(itemUI .. "Time2")
    item:SetPoint("bottomleft", "TimerShaftFrameTimeScale", "bottomleft", (i - 1) * singleWidth, -75)
    if i <= sumScale + 1 then
      item:Show()
      if i % 5 == 1 then
        long:Show()
        short:Hide()
        time2:Show()
        time2:SetText(os.date("%M:%S", singleTime * (i - 1)))
        item:SetPoint("bottomleft", "TimerShaftFrameTimeScale", "bottomleft", (i - 1) * singleWidth, -64)
      else
        long:Hide()
        short:Show()
        time2:Hide()
      end
    else
      item:Hide()
    end
  end
  local timeBar = getglobal("TimerShaftFrameTimePointerBar")
  timeBar:SetMinValue(0)
  timeBar:SetMaxValue(sumSecond)
  timeBar:SetValueStep(1)
  local curTime = GetRecordPkgManager():getCurrentTime()
  local maxValue = getglobal("TimerShaftFrameTimePointerBar"):GetMaxValue()
  local curValue = curTime / m_MainParam.sumTime * maxValue
  timeBar:SetValue(curValue)
end

function RecordGoForwardOrBack(gotoTime)
  Log("RecordGoForwardOrBack:")
  local sumTime = m_MainParam.sumTime
  local curTime = GetRecordPkgManager():getCurrentTime()
  Log("sumTime = " .. sumTime .. ", curTime = " .. curTime .. ", gotoTime = " .. gotoTime)
  if gotoTime > curTime then
    Log("go forward...")
    if GetRecordPkgManager():isPause() then
      SetBottomParseBtnState(false)
    end
    GetRecordPkgManager():executePkgToTick(gotoTime)
  elseif gotoTime < curTime then
    Log("go back...")
    local worldDesc = AccountManager:getCurWorldDesc()
    GetClientGameManagerPtr():gotoGame("none")
    RequestEnterWorld(worldDesc.worldid, false, function(succeed)
      if succeed then
        GetRecordPkgManager():setEdit(true)
        ShowLoadingFrame()
        HideLobby()
        GetRecordPkgManager():executePkgToTick(gotoTime)
      end
    end)
  end
end

function TimePointBar_OnValueChanged(...)
  local value = this:GetValue()
end

function TimePointBar_OnMouseUp()
  local value = this:GetValue()
  Log("TimePointBar_OnMouseUp: value = " .. value)
  RecordGoForwardOrBack(value * 1000)
end

function TimePointBar_OnMouseDown()
  if not GetRecordPkgManager():isPause() then
    SetBottomParseBtnState(true)
  end
end

function Record_EnterPreview(bEnter)
  Log("Record_EnterPreview:")
  local worldDesc = AccountManager:getCurWorldDesc()
  GetClientGameManagerPtr():gotoGame("none")
  RequestEnterWorld(worldDesc.worldid, false, function(succeed)
    if succeed then
      if bEnter then
        Log("Enter:")
        m_MainParam.bIsPreview = true
        m_MainParam.nPreviewTime = GetRecordPkgManager():getCurrentTime()
        GetRecordPkgManager():setEdit(false)
        ShowLoadingFrame()
        HideLobby()
        GetRecordPkgManager():executePkgToTick(500)
      else
        Log("Quit")
        m_MainParam.bIsPreview = false
        GetRecordPkgManager():setEdit(true)
        ShowLoadingFrame()
        HideLobby()
        local gotoTime = m_MainParam.nPreviewTime
        if gotoTime <= 0 then
          gotoTime = 500
        end
        Log("gotoTime = " .. gotoTime)
        GetRecordPkgManager():executePkgToTick(gotoTime)
      end
    end
  end)
  getglobal("VideoHandleFramePlayBtnTipsTime"):Hide()
end

function ReplayLayoutTabBtns(boxUI, btnNum, selectIndex)
  Log(debug.traceback())
  Log("ReplayLayoutTabBtns: boxUI = " .. boxUI .. ", btnNum = " .. btnNum .. ",selectIndex=" .. selectIndex)
  local planeUI = boxUI .. "Plane"
  local plane = getglobal(planeUI)
  local y = 20
  for i = 1, 99 do
    local btnUI = boxUI .. "Btn" .. i
    if not HasUIFrame(btnUI) then
      break
    end
    local btn = getglobal(btnUI)
    local index = btn:GetClientID() or 0
    if btnNum >= i then
      btn:Show()
      getglobal(btnUI .. "Num"):SetText(index)
      btn:SetPoint("top", planeUI, "top", 0, y)
      y = y + btn:GetHeight() + 15
      local checked = getglobal(btnUI .. "Checked")
      local num = getglobal(btnUI .. "Num")
      checked:Hide()
      if i == selectIndex then
        checked:Show()
      end
    else
      btn:Hide()
    end
  end
  if y < 370 then
    y = 370
  end
  getglobal(planeUI):SetHeight(y)
end

function LensEditFrame_OnLoad()
end

function LensEditFrame_OnShow()
  m_EditLensParam:Init()
  m_EditLensParam:update()
  ClientCurGame:setOperateUI(true)
end

function LensEditFrame_OnHide()
  ClientCurGame:setOperateUI(false)
end

function LensEditFrameCloseBtn_OnClick()
  if m_EditLensParam.bDirty then
    MessageBox(5, GetS(7511), function(btn)
      if btn == "left" then
        getglobal("LensEditFrame"):Hide()
        getglobal("TimeGridLenTip" .. m_EditLensParam.curBtnIndex .. "IconChecked"):Hide()
      end
    end)
  else
    getglobal("LensEditFrame"):Hide()
    getglobal("TimeGridLenTip" .. m_EditLensParam.curBtnIndex .. "IconChecked"):Hide()
  end
end

function EditTabTemplate_OnClick()
  local index = this:GetClientID()
  local frame = this:GetName()
  print("frameTable:", frame, " index:", index)
  if string.find(frame, "SubtitleEdit") then
    m_EditTextParam.curBtnIndex = index
    m_EditTextParam:update()
  elseif string.find(frame, "MusicEdit") then
    m_EditMusicParam.curBtnIndex = index
    m_EditMusicParam:update()
  elseif string.find(frame, "SpecialEffectsEdit") then
    m_EditSpecialEffectsParam.curBtnIndex = index
    m_EditSpecialEffectsParam:update()
  else
    m_EditLensParam.curBtnIndex = index
    m_EditLensParam:update()
  end
end

function AddNewLen()
  Log("AddNewLen:")
  m_EditLensParam.curLenNum = m_EditLensParam.curLenNum + 1
  Log("m_EditLensParam.curLenNum = " .. m_EditLensParam.curLenNum)
  SetBottomParseBtnState(true)
  local nodedata = GetRecordPkgManager():getCameraCurrentNode()
  nodedata.relatenext = 1
  GetRecordPkgManager():setCameraPos(nodedata.start_time, nodedata.x, nodedata.y, nodedata.z, nodedata.yaw, nodedata.pitch, nodedata.speed, nodedata.relatenext)
  m_EditLensParam:AddSet(nodedata, true)
  local num = GetRecordPkgManager():getCameraNum()
  Log("num = " .. num)
end

function AddString2VideoRecord()
  Log("AddString2VideoRecord:")
  SetBottomParseBtnState(true)
  local nodedata = {}
  nodedata.start_time = math.floor(GetRecordPkgManager():getCurrentTime() / 1000) * 1000
  nodedata.continued_time = 1000
  nodedata.content = ""
  nodedata.pos = 1
  nodedata.front = 1
  m_EditTextParam:AddSet(nodedata, true)
  m_EditTextParam:update()
end

function LensEditFrameDelBtn_OnClick()
  m_EditLensParam:DeleteOne()
end

function LensEditFrameOkBtn_OnClick()
  m_EditLensParam:SaveSet()
  ShowGameTips(GetS(3940), 1)
  getglobal("LensEditFrame"):Hide()
  getglobal("TimeGridLenTip" .. m_EditLensParam.curBtnIndex .. "IconChecked"):Hide()
end

function ReplaySliderTemplateBar_OnValueChanged()
  local value = this:GetValue()
  local ratio = (value - this:GetMinValue()) / (this:GetMaxValue() - this:GetMinValue())
  if 1 < ratio then
    ratio = 1
  end
  if ratio < 0 then
    ratio = 0
  end
  local width = math.floor(327 * ratio)
  getglobal(this:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(this:GetName() .. "Pro"):SetWidth(width)
  local index = this:GetParentFrame():GetClientID()
  local paramIndex = m_EditLensParam.curBtnIndex
  if 0 < m_EditLensParam.curLenNum then
    local t = m_EditLensParam.paramSet[paramIndex].slider[index]
    if t.ValShowType then
      if t.ValShowType == "One_Decimal" then
        value = string.format("%.1f", value)
      elseif t.ValShowType == "Percent" then
        value = string.format("%d", math.ceil(value))
      end
    end
    t.curval = value
    local valFont = getglobal(this:GetParent() .. "Val")
    local desc = getglobal(this:GetParent() .. "Desc")
    if t.ValShowType == "Percent" then
      valFont:SetText(value .. "%")
    else
      valFont:SetText(value)
    end
    if t.GetDesc then
      desc:SetText(t.GetDesc(tonumber(value)))
    end
  end
end

function ReplaySliderTemplateLeftBtn_OnClick()
  local bar = getglobal(this:GetParent() .. "Bar")
  local value = bar:GetValue()
  local index = this:GetParentFrame():GetClientID()
  local step = bar:GetValueStep()
  value = value - step
  bar:SetValue(value)
  m_EditLensParam.bDirty = true
end

function ReplaySliderTemplateRightBtn_OnClick()
  local bar = getglobal(this:GetParent() .. "Bar")
  local value = bar:GetValue()
  local index = this:GetParentFrame():GetClientID()
  local step = bar:GetValueStep()
  value = value + step
  bar:SetValue(value)
  m_EditLensParam.bDirty = true
end

function ReplaySliderTemplateBar_OnMouseUp()
  m_EditLensParam.bDirty = true
end

function ReplaySliderTemplate2_OnClick()
  local value = this:GetClientID()
  local index = this:GetParentFrame():GetClientID()
  if m_EditTextParam.curStringNum > 0 then
    local t = m_EditTextParam.paramSet[m_EditTextParam.curBtnIndex].slider[index]
    if value ~= t.curval then
      getglobal(this:GetName() .. "Tick"):Show()
      getglobal(this:GetParent() .. "Btn" .. t.curval .. "Tick"):Hide()
    end
    t.curval = value
  end
  m_EditTextParam:updateSliderDesc()
end

function ReplaySwitchTemplate_OnMouseDown()
  local switchName = this:GetName()
  local state = false
  local bkg = getglobal(this:GetName() .. "Bkg")
  local point = getglobal(switchName .. "Point")
  if point:GetRealLeft() - bkg:GetRealLeft() > 33 then
    point:SetPoint("left", this:GetName(), "left", 0, 0)
    state = false
  else
    point:SetPoint("right", this:GetName(), "right", 0, 0)
    state = true
  end
  if string.find(switchName, "JTGLSwitch") then
    m_EditLensParam:SetJTGL(state)
  elseif string.find(switchName, "LoopSwitch") then
    m_EditMusicParam:SetLoop(state)
  end
end

function SubtitleEditFrame_OnLoad()
end

function SubtitleEditFrame_OnShow()
  m_EditTextParam:Init()
  ClientCurGame:setOperateUI(true)
end

function SubtitleEditFrame_OnHide()
  ClientCurGame:setOperateUI(false)
end

function SubtitleEditFrameEditParamDescEdit_OnFocusLost()
  m_EditTextParam:SetContent()
end

function SubtitleEditFrameEditParamDescEdit_OnEnterPressed()
  SubtitleEditFrameEditParamDescEdit_OnFocusLost()
end

function SubtitleEditFrameEditParamTime1_OnFocusLost()
  m_EditTextParam:SetTime()
end

function SubtitleEditFrameEditParamTime1_OnEnterPressed()
  SubtitleEditFrameEditParamTime1_OnFocusLost()
end

function SubtitleEditFrameEditParamTime2_OnFocusLost()
  m_EditTextParam:SetTime()
end

function SubtitleEditFrameEditParamTime2_OnEnterPressed()
  SubtitleEditFrameEditParamTime2_OnFocusLost()
end

function SubtitleEditFrameOkBtn_OnClick()
  m_EditTextParam:SaveSet()
  ShowGameTips(GetS(3940), 1)
  getglobal("SubtitleEditFrame"):Hide()
  getglobal("TimeGridString" .. m_EditTextParam.curBtnIndex .. "BkgChecked"):Hide()
  getglobal("TimeGridString" .. m_EditTextParam.curBtnIndex .. "Icon1Checked"):Hide()
  getglobal("TimeGridString" .. m_EditTextParam.curBtnIndex .. "Icon2Checked"):Hide()
end

function SubtitleEditFrameDelBtn_OnClick()
  m_EditTextParam:DeleteOne()
end

function SubtitleEditFrameCloseBtn_OnClick()
  MessageBox(5, GetS(7512), function(btn)
    if btn == "left" then
      getglobal("SubtitleEditFrame"):Hide()
      getglobal("TimeGridString" .. m_EditTextParam.curBtnIndex .. "BkgChecked"):Hide()
      getglobal("TimeGridString" .. m_EditTextParam.curBtnIndex .. "Icon1Checked"):Hide()
      getglobal("TimeGridString" .. m_EditTextParam.curBtnIndex .. "Icon2Checked"):Hide()
    end
  end)
end

local m_VideoRecordStringParam = {
  curSpeed = 1,
  Init = function(self)
    self.curSpeed = 1
  end
}

function VideoRecordStringFrame_OnLoad()
  this:setUpdateTime(1)
end

function VideoRecordStringFrame_OnShow()
  m_VideoRecordStringParam:Init()
  SetTimeScaleTips()
  SetTimeSpecialEffectsTips()
end

function VideoRecordStringFrame_OnUpdate()
  local string1 = getglobal("VideoRecordStringFrameContent1")
  local string2 = getglobal("VideoRecordStringFrameContent2")
  local string3 = getglobal("VideoRecordStringFrameContent3")
  local nFont = 0
  if 0 < m_EditTextParam.curStringNum then
    local paramSet = m_EditTextParam.paramSet
    local curTime = GetRecordPkgManager():getCurrentTime()
    if paramSet then
      Log("VideoRecordStringFrame_OnUpdate: ")
      for i = 1, #paramSet do
        if paramSet[i] then
          local startTime = paramSet[i].startTime
          local stopTime = startTime + paramSet[i].continueTime
          if curTime >= startTime and curTime < stopTime then
            Log("showString: i = " .. i)
            Log("curTime = " .. curTime .. ", startTime = " .. startTime .. ", stopTime = " .. stopTime)
            local content = paramSet[i].content
            local pos = paramSet[i].slider[1].curval
            local front = paramSet[i].slider[2].curval
            nFont = front
            local stringUI = "VideoRecordStringFrameContent" .. front
            local string = getglobal(stringUI)
            Log("stringUI =" .. stringUI)
            if front == 1 then
              string2:SetText("")
              string3:SetText("")
            elseif front == 2 then
              string1:SetText("")
              string3:SetText("")
            else
              string1:SetText("")
              string2:SetText("")
            end
            if pos == 1 then
              string:SetPoint("top", "VideoRecordStringFrame", "top", 0, 50)
            elseif pos == 2 then
              string:SetPoint("center", "VideoRecordStringFrame", "center", 0, 0)
            else
              string:SetPoint("bottom", "VideoRecordStringFrame", "bottom", 0, -50)
            end
            string:SetText(content)
            break
          end
        end
      end
    end
  end
  if nFont <= 0 then
    string3:SetText("")
    string1:SetText("")
    string2:SetText("")
  end
  if not getglobal("MusicEditFrame"):IsShown() then
    local pauseState = GetRecordPkgManager():isPause()
    if pauseState then
      GetMusicManager():StopMusic()
    else
      local curtime = GetRecordPkgManager():getCurrentTime()
      local paramSet = m_EditMusicParam.paramSet
      local bIsPlay = false
      for i = 1, #paramSet do
        if curtime >= paramSet[i].start_time and curtime <= paramSet[i].start_time + paramSet[i].continued_time then
          local index = tonumber(paramSet[i].content)
          bIsPlay = true
          if index ~= m_EditMusicParam.curPlayingIndex then
            local path = t_Edit_music[index]
            local loop = false
            if paramSet[i].loop == "1" then
              loop = true
            end
            GetMusicManager():PlayMusic(path, loop)
            m_EditMusicParam.curPlayingIndex = index
            break
          end
        end
      end
      if not bIsPlay then
        m_EditMusicParam.curPlayingIndex = 0
        GetMusicManager():StopMusic()
      end
    end
  end
end

local isRecordComplete = false
local m_VideoRecodParam = {
  bIsRecording = false,
  recordingTime = 0,
  curSpeed = 1,
  Init = function(self)
    self.bIsRecording = GetRecordPkgManager():isRecordStarted()
    self.recordingTime = 0
    self.curSpeed = 1
  end,
  Start = function(self)
    self:Init()
    self.bIsRecording = true
  end,
  Stop = function(self)
    self.bIsRecording = false
  end
}

function GongNengFrameVideoRecordBtn_OnClick()
  Log("GongNengFrameVideoRecordBtn_OnClick:")
  local stopTexture = getglobal("GongNengFrameStartRecordBtnStop")
  local startTexture = getglobal("GongNengFrameStartRecordBtnStart")
  local bkgTexture = getglobal("GongNengFrameStartRecordBtnBk")
  local timeRecord = getglobal("GongNengFrameStartRecordBtnRecordTime")
  isRecordComplete = false
  if startTexture:IsShown() then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc.canrecord == 0 and worldDesc.owneruin ~= worldDesc.realowneruin then
      ShowGameTips(GetS(7566), 3)
      return
    end
    local curNum = GetCreateArchiveNum()
    local sumNum = CreateArchiveMaxNum()
    Log("curNum = " .. curNum .. ", sumNum = " .. sumNum)
    if curNum >= sumNum then
      if CanShowNotEnoughArchiveWithOperate(function()
        GongNengFrameVideoRecordBtn_OnClick()
      end) then
        return
      end
      ShowGameTips(GetS(7504), 3)
      return
    end
    if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
      ShowGameTips(GetS(7522), 3)
      startTexture:Hide()
      stopTexture:Show()
      bkgTexture:Show()
      timeRecord:Show()
      OWorldList:getInstance():createWorldRecord()
      m_VideoRecodParam:Start()
    else
      ShowGameTips(GetS(7501), 3)
      return
    end
  else
    local contentStr = GetS(7523)
    if not isAbroadEvn() then
      contentStr = GetS(7592)
    end
    MessageBox(5, contentStr, function(btn)
      if btn == "left" then
        getglobal("GongNengFrameStartRecordBtnRecordTime"):SetText("00:00")
        ShowGameTips(GetS(7503), 3)
        SafeCallFunc(GetInst("ArchiveLobbyDataManager").worldListChangeCallback, GetInst("ArchiveLobbyDataManager"))
        OWorldList:getInstance():stopGameRecord()
        m_VideoRecodParam:Stop()
        startTexture:Show()
        stopTexture:Hide()
        timeRecord:Hide()
        bkgTexture:Hide()
      else
      end
    end)
  end
end

function VideoRecordStop()
  local stopTexture = getglobal("GongNengFrameStartRecordBtnStop")
  local startTexture = getglobal("GongNengFrameStartRecordBtnStart")
  local bkgTexture = getglobal("GongNengFrameStartRecordBtnBk")
  local timeRecord = getglobal("GongNengFrameStartRecordBtnRecordTime")
  getglobal("GongNengFrameStartRecordBtnRecordTime"):SetText("00:00")
  OWorldList:getInstance():stopGameRecord()
  m_VideoRecodParam:Stop()
  startTexture:Show()
  stopTexture:Hide()
  timeRecord:Hide()
  bkgTexture:Hide()
end

function ShowVideoRecordBtn()
  local isRecording = GetRecordPkgManager():isRecordStarted()
  m_VideoRecodParam:Init()
  m_VideoRecodParam.bIsRecording = isRecording
  local roomType = AccountManager:getMultiPlayer()
  local recordState = AccountManager:getCurWorldRecordButton()
  if recordState == true and 2 ~= roomType then
    if isRecording then
      getglobal("GongNengFrameStartRecordBtn"):Show()
      getglobal("GongNengFrameStartRecordBtnStop"):Show()
      getglobal("GongNengFrameStartRecordBtnStart"):Hide()
      getglobal("GongNengFrameStartRecordBtnBk"):Show()
      getglobal("GongNengFrameStartRecordBtnRecordTime"):Show()
    else
      getglobal("GongNengFrameStartRecordBtn"):Show()
      getglobal("GongNengFrameStartRecordBtnStop"):Hide()
      getglobal("GongNengFrameStartRecordBtnStart"):Show()
      getglobal("GongNengFrameStartRecordBtnBk"):Hide()
      getglobal("GongNengFrameStartRecordBtnRecordTime"):Hide()
      getglobal("GongNengFrameStartRecordBtnRecordTime"):SetText("00:00")
    end
  else
    Log("recordingInterface_state = false")
    Log("multi = " .. AccountManager:getMultiPlayer())
    getglobal("GongNengFrameStartRecordBtn"):Hide()
  end
end

function IsVideoRecording()
  if ClientCurGame and ClientCurGame:isInGame() and m_VideoRecodParam.bIsRecording then
    return true
  else
    return false
  end
end

function UpdateVideoRecordTime()
  m_VideoRecodParam.recordingTime = GetRecordPkgManager():getCurrentTime()
  local time = m_VideoRecodParam.recordingTime
  local timeUI = getglobal("GongNengFrameStartRecordBtnRecordTime")
  local text = os.date("%M:%S", time / 1000)
  timeUI:SetText(text)
  if 900000 <= time and not isRecordComplete then
    ShowGameTips(GetS(7535), 3)
    isRecordComplete = true
  end
end

function GameSurviveRecord_Enter()
  Log("GameSurviveRecord_Enter:")
  m_MainParam.sumTime = GetRecordPkgManager():getTotalTime()
  Log("sumTime = " .. m_MainParam.sumTime)
  m_EditLensParam:Init()
  m_EditTextParam:Init()
  m_EditMusicParam:Init()
  m_EditSpecialEffectsParam:Init()
  GetInst("UGCEnvInterface"):OnEnterWorld()
  getglobal("VideoRecordStringFrame"):Show()
  if GetRecordPkgManager():isEdit() then
    RecordUpdateSpeedUI(1)
    getglobal("ReplayTheaterFrame"):Show()
    getglobal("VideoHandleFrame"):Hide()
    getglobal("VideoHandleReplayTheaterFrame"):Hide()
  else
    if IsUserOuterChecker(AccountManager:getUin()) then
      getglobal("VideoHandleReplayTheaterFrame"):Show()
    else
      getglobal("VideoHandleReplayTheaterFrame"):Hide()
    end
    getglobal("VideoHandleFrame"):Show()
    getglobal("ReplayTheaterFrame"):Hide()
  end
  if GetRecordPkgManager():canRecordVideo() and not m_MainParam.bIsPreview then
    getglobal("VideoHandleFrameExportBtn"):Show()
    getglobal("VideoHandleFramePlayBtn"):Show()
  else
    getglobal("VideoHandleFrameExportBtn"):Hide()
  end
  local tipsTime = getglobal("LoadingFrameTips")
  if GetRecordPkgManager():isRecordVideo() then
    getglobal("VideoHandleFrameExportBtn"):Hide()
    getglobal("VideoHandleFramePlayBtn"):Hide()
    tipsTime:SetText(GetS(7587, formatTime(m_MainParam.sumTime / 1000)))
    tipsTime:Show()
  else
    tipsTime:Hide()
  end
  getglobal("GameVideoConversionFrame"):Hide()
end

function GameSurviveRecord_Quit()
  Log("GameSurviveRecord_Quit:")
  getglobal("VideoHandleFrame"):Hide()
  getglobal("VideoRecordStringFrame"):Hide()
  GetInst("UGCEnvInterface"):QuitWorld()
  local frames = {
    "LensEditFrame",
    "SubtitleEditFrame",
    "MusicEditFrame"
  }
  for i = 1, #frames do
    if getglobal(frames[i]):IsShown() then
      getglobal(frames[i]):Hide()
    end
  end
  getglobal("ReplayTheaterFrame"):Hide()
  getglobal("VideoHandleReplayTheaterFrame"):Hide()
end

function VideoRecordEscCloseFrame()
  Log("VideoRecordEscCloseFrame:")
  local frames = {
    "LensEditFrame",
    "SubtitleEditFrame",
    "MusicEditFrame"
  }
  if IsUIFrameShown("GameVideoConversionFrame") then
    getglobal("GameVideoConversionFrame"):Hide()
  elseif IsUIFrameShown("VideoHandleFrame") then
    VideoHandleFramePlayCloseBtn_OnClick()
    return
  end
  if IsUIFrameShown("LensEditFrame") then
    LensEditFrameCloseBtn_OnClick()
  elseif IsUIFrameShown("SubtitleEditFrame") then
    SubtitleEditFrameCloseBtn_OnClick()
  elseif IsUIFrameShown("MusicEditFrame") then
    MusicEditFrameCloseBtn_OnClick()
  elseif IsUIFrameShown("SpecialEffectsEditFrame") then
    SpecialEffectsEditFrameCloseBtn_OnClick()
  elseif IsUIFrameShown("ReplayTheaterFrame") then
    ReplayTheaterFrameCloseBtn_OnClick()
  end
end

function TimerShaftFrameAddSpeed_OnClick(id)
  Log("m_VideoRecodParam.curSpeed = " .. m_VideoRecodParam.curSpeed)
  if id and id == 1 then
    m_VideoRecodParam.curSpeed = m_VideoRecodParam.curSpeed - 0.5
  else
    m_VideoRecodParam.curSpeed = m_VideoRecodParam.curSpeed + 0.5
  end
  if m_VideoRecodParam.curSpeed < 0.5 then
    m_VideoRecodParam.curSpeed = 0.5
  end
  if m_VideoRecodParam.curSpeed > 2 then
    m_VideoRecodParam.curSpeed = 2
  end
  GetRecordPkgManager():setSpeed(m_VideoRecodParam.curSpeed)
  RecordUpdateSpeedUI(m_VideoRecodParam.curSpeed)
end

function RecordUpdateSpeedUI(_speed)
  if _speed then
    local speed = tonumber(_speed)
    Log("RecordUpdateSpeedUI: speed = " .. speed)
    m_VideoRecodParam.curSpeed = speed
    getglobal("TimerShaftFrameSpeedDesc"):SetText(GetS(7510) .. " X" .. m_VideoRecodParam.curSpeed)
  end
end

local isLoadingFrameShow = false

function VideoFrameScreenShow()
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc then
    getglobal("VideoExportLogoFrameVideoAuthor"):SetText(GetS(7563) .. ReplaceFilterString(AccountManager:getNickName()))
    getglobal("VideoExportLogoFrameUin1"):SetText(GetS(359) .. GetMyUin())
    getglobal("VideoExportLogoFrameMapAuthor"):SetText(GetS(7564) .. worldDesc.realNickName)
    getglobal("VideoExportLogoFrameUin2"):SetText(GetS(359) .. worldDesc.realowneruin)
  else
    Log("VideoFrameScreenShow worldDesc is nil")
  end
  if g_IsShowVideMessageBox then
    GetInst("MessageBoxFrameMgr"):CloseUI()
  end
  getglobal("VideoHandleFrame"):Hide()
  getglobal("VideoExportLogoFrame"):Show()
  if getglobal("LoadingFrame"):IsShown() then
    getglobal("LoadingFrame"):Hide()
    isLoadingFrameShow = true
  end
end

function VideoFrameScreenHide()
  if g_IsShowVideMessageBox then
    GetInst("MessageBoxFrameMgr"):OpenUI()
  end
  getglobal("VideoHandleFrame"):Show()
  getglobal("VideoExportLogoFrame"):Hide()
  if isLoadingFrameShow and GetRecordPkgManager():isRecordVideo() then
    getglobal("LoadingFrame"):Show()
    isLoadingFrameShow = false
  end
end

local m_VideoHandleParam = {
  bIsPlaying = true,
  sumTime = 0,
  curTime = 0,
  Init = function(self)
    Log("m_VideoHandleParam:Init:")
    self.sumTime = GetRecordPkgManager():getTotalTime()
    self.curTime = 0
    self.bIsPlaying = true
  end,
  SetTimeView = function(self, _curTime)
    local curTime = os.date("%M:%S", _curTime / 1000)
    local sumTime = os.date("%M:%S", self.sumTime / 1000)
    local text = curTime .. "/" .. sumTime
    getglobal("VideoHandleFramePlayBtnTime"):SetText(text)
  end
}

function VideoHandleFrame_OnLoad()
  this:setUpdateTime(1)
end

function VideoHandleFrame_OnShow()
  Log("VideoHandleFrame_OnShow:")
  m_VideoHandleParam:Init()
  m_VideoHandleParam:SetTimeView(0)
  VideoHandleFrame_SetPlayBtnState(false)
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc.realowneruin > 1 and worldDesc.owneruin ~= worldDesc.realowneruin then
    RequestCheckMapsComment(worldDesc.fromowid)
  end
  MapRewardClass:SetMapsReward(worldDesc.fromowid, worldDesc.realowneruin, worldDesc.RealNickName, worldDesc.ownerIconFrame)
end

function VideoHandleFramePlayBtn_OnClick()
  local startBkg = getglobal("VideoHandleFramePlayBtnStart")
  if startBkg:IsShown() then
    VideoHandleFrame_SetPlayBtnState(false)
  else
    VideoHandleFrame_SetPlayBtnState(true)
  end
end

function VideoHandleFrameExportBtn_OnClick()
  if getglobal("GameVideoConversionFrame"):IsShown() then
    getglobal("GameVideoConversionFrame"):Hide()
  else
    getglobal("GameVideoConversionFrame"):Show()
  end
end

function VideoHandleFrame_SetPlayBtnState(bIsPause)
  Log("VideoHandleFrame_SetPlayBtnState:")
  local startBkg = getglobal("VideoHandleFramePlayBtnStart")
  local stopBkg = getglobal("VideoHandleFramePlayBtnStop")
  if bIsPause then
    startBkg:Show()
    stopBkg:Hide()
    GetRecordPkgManager():setPause(true)
    m_VideoHandleParam.bIsPlaying = false
  else
    startBkg:Hide()
    stopBkg:Show()
    GetRecordPkgManager():setPause(false)
    m_VideoHandleParam.bIsPlaying = true
  end
end

function VideoHandleFrame_OnUpdate()
  if isEducationalVersion then
    return
  end
  if m_VideoHandleParam.bIsPlaying or GetRecordPkgManager():isRecordVideo() then
    local sumTime = os.date("%M:%S", m_VideoHandleParam.sumTime / 1000)
    local nCurTime = GetRecordPkgManager():getCurrentTime()
    Log("VideoHandleFrame_OnUpdate = nCurTime = " .. nCurTime)
    if nCurTime > m_VideoHandleParam.sumTime then
      nCurTime = m_VideoHandleParam.sumTime
    end
    local curTime = os.date("%M:%S", nCurTime / 1000)
    local text = curTime .. "/" .. sumTime
    getglobal("VideoHandleFramePlayBtnTime"):SetText(text)
    if nCurTime >= m_VideoHandleParam.sumTime then
      VideoHandleFrame_SetPlayBtnState(true)
      if not m_MainParam.bIsPreview then
        if GetRecordPkgManager():isRecordVideo() then
          if GetRecordPkgManager():getEncodeVideoRate() == 100 then
            g_IsShowVideMessageBox = false
            MessageBox(4, GetS(7588), function(btn)
              MainMenuBtn_OnClick()
            end)
          end
        else
          MessageBox(5, GetS(7560), function(btn)
            if btn == "left" then
              local worldDesc = AccountManager:getCurWorldDesc()
              GetClientGameManagerPtr():gotoGame("none")
              RequestEnterWorld(worldDesc.worldid, false, function(succeed)
                if succeed then
                  GetRecordPkgManager():setEdit(false)
                  ShowLoadingFrame()
                  HideLobby()
                  GetRecordPkgManager():executePkgToTick(0)
                end
              end)
            elseif btn == "right" then
              MainMenuBtn_OnClick()
            end
          end)
        end
      end
    end
  end
end

function VideoHandleFramePlayCloseBtn_OnClick()
  Log("VideoHandleFramePlayCloseBtn_OnClick:")
  local text = GetS(7555)
  if GetRecordPkgManager():isRecordVideo() then
    text = GetS(7586)
  end
  g_IsShowVideMessageBox = true
  if m_MainParam.bIsPreview then
    Log("go out preview")
    MessageBox(5, text, function(btn)
      if btn == "left" then
        g_IsShowVideMessageBox = false
        if GetRecordPkgManager():isRecordVideo() then
          MainMenuBtn_OnClick()
        else
          Record_EnterPreview(false)
        end
      elseif btn == "right" then
        g_IsShowVideMessageBox = false
      end
    end)
  else
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc.realowneruin > 1 and worldDesc.owneruin ~= worldDesc.realowneruin then
      Log("other")
      RecordQuitOtherMapShowCommentFrame()
    else
      Log("myself")
      MessageBox(5, text, function(btn)
        if btn == "left" then
          local nCurTime = GetRecordPkgManager():getCurrentTime()
          if nCurTime < m_VideoHandleParam.sumTime then
            GetRecordPkgManager():stopRecordVedio(true)
          else
            GetRecordPkgManager():stopRecordVedio(false)
          end
          g_IsShowVideMessageBox = false
          MainMenuBtn_OnClick()
          getglobal("LoadingFrame"):SetFrameStrataInt(9)
          getglobal("LoadingFrame"):Hide()
        elseif btn == "right" then
          g_IsShowVideMessageBox = false
        end
      end)
    end
  end
end

function GameVideoConversionFrameAgreeBtn_OnClick()
  local worldDesc = AccountManager:getCurWorldDesc()
  if GetRecordPkgManager():getLeftSize() > 0 and GetRecordPkgManager():getLeftSize() < 200 + GetRecordPkgManager():getTotalTime() / 1000 then
    MessageBox(4, GetS(7505), function(btn)
      MainMenuBtn_OnClick()
    end)
  elseif not GetRecordPkgManager():isNewRecordVedioExist(worldDesc.worldid) then
    GetClientGameManagerPtr():gotoGame("none")
    RequestEnterWorld(worldDesc.worldid, false, function(succeed)
      if succeed then
        GetRecordPkgManager():setEdit(false)
        ShowLoadingFrame()
        HideLobby()
        GetRecordPkgManager():executePkgToTick(0)
        GetRecordPkgManager():startRecordVedio(worldDesc.worldid)
        getglobal("LoadingFrame"):SetFrameStrataInt(5)
        getglobal("LoadingFrame"):Show()
      end
    end)
  else
    ShowGameTips(GetS(7589), 3)
  end
  getglobal("GameVideoConversionFrame"):Hide()
end

function GameVideoConversionFrameRefuseBtn_OnClick()
  getglobal("GameVideoConversionFrame"):Hide()
end

function GameVideoConversionFrame_OnShow()
  local worldDesc = AccountManager:getCurWorldDesc()
  local time = GetRecordPkgManager():getTotalTime() / 1000
  getglobal("GameVideoConversionFrameContentText"):SetText(GetS(7584, worldDesc.worldname, string.format("%d", time) .. "M", formatTime(time), GetRecordPkgManager():getVedioPath()))
end

function RecordQuitOtherMapShowCommentFrame()
  Log("RecordQuitOtherMapShowCommentFrame:")
  local worldDesc = AccountManager:getCurWorldDesc()
  if GetRecordPkgManager():isRecordVideo() then
    MessageBox(5, GetS(7586), function(btn)
      if btn == "left" then
        g_IsShowVideMessageBox = false
        GetRecordPkgManager():stopRecordVedio(true)
        MainMenuBtn_OnClick()
        getglobal("LoadingFrame"):SetFrameStrataInt(9)
        if isAbroadEvn() then
          gb_HideLoadingFrame()
        else
          getglobal("LoadingFrame"):Hide()
        end
      elseif btn == "right" then
        g_IsShowVideMessageBox = false
      end
    end)
  elseif not IsCommended then
    getglobal("SetMenuFrame"):Hide()
    MessageBox(23, GetS(3860), nil, nil, true, nil, true)
    GetInst("MessageBoxFrameMgr"):SetClientString("\231\166\187\229\188\128\229\156\176\229\155\190\230\151\182\232\175\132\229\136\134")
  elseif MapRewardClass:IsOpen() and worldDesc and worldDesc.fromowid and MapRewardClass:GetRewardState(worldDesc.fromowid) == 0 then
    getglobal("SetMenuFrame"):Hide()
    MessageBox(33, GetS(21786), nil, nil, true, nil, true)
    GetInst("MessageBoxFrameMgr"):SetClientString("\230\148\175\230\140\129\228\184\128\228\184\139")
  else
    GoToMainMenu()
  end
end

local SPECIAL_EFFECTS_NUM_MAX = 4

function SpecialEffectsEditFrame_OnLoad()
  for i = 1, SPECIAL_EFFECTS_NUM_MAX / 2 do
    for j = 1, 2 do
      local item = getglobal("SpecialEffectsEditFrameParamBtn" .. (i - 1) * 2 + j)
      local name = getglobal("SpecialEffectsEditFrameParamBtn" .. (i - 1) * 2 + j .. "Name")
      local Icon = getglobal("SpecialEffectsEditFrameParamBtn" .. (i - 1) * 2 + j .. "Normal")
      item:SetPoint("bottomleft", "SpecialEffectsEditFrameParamSpecialEffect", "bottomleft", (j - 1) * 270 + 113, (i - 1) * 150 + 55)
      name:SetText(SpecialEffectsList[(i - 1) * 2 + j])
      Icon:SetTexUV(SpecialEffectsListIcon[(i - 1) * 2 + j])
    end
  end
end

function SpecialEffectsEditFrame_OnShow()
  m_EditSpecialEffectsParam:Init()
  m_EditSpecialEffectsParam:AddSpecialEffects()
  ClientCurGame:setOperateUI(true)
end

function SpecialEffectsEditFrame_OnHide()
  ClientCurGame:setOperateUI(false)
end

function SpecialEffectsEditFrameCloseBtn_OnClick()
  MessageBox(5, GetS(7583), function(btn)
    if btn == "left" then
      m_EditSpecialEffectsParam:CloseBtn()
      getglobal("SpecialEffectsEditFrame"):Hide()
      getglobal("TimeGridSpecialEffectsTip" .. m_EditSpecialEffectsParam.curBtnIndex .. "BkgChecked"):Hide()
      getglobal("TimeGridSpecialEffectsTip" .. m_EditSpecialEffectsParam.curBtnIndex .. "Icon1Checked"):Hide()
      getglobal("TimeGridSpecialEffectsTip" .. m_EditSpecialEffectsParam.curBtnIndex .. "Icon2Checked"):Hide()
    end
  end)
end

function SpecialEffectsBtnTemplate_OnClick()
  local num = this:GetClientID()
  for i = 1, #SpecialEffectsList do
    if i == num then
      getglobal("SpecialEffectsEditFrameParamBtn" .. num .. "Checked"):Show()
    else
      getglobal("SpecialEffectsEditFrameParamBtn" .. i .. "Checked"):Hide()
    end
  end
  m_EditSpecialEffectsParam:SetContent(num)
end

function SpecialEffectsEditFrameEditParamTime1_OnFocusLost()
  m_EditSpecialEffectsParam:SetSpecialEffectsTime()
end

function SpecialEffectsEditFrameEditParamTime1_OnEnterPressed()
  SpecialEffectsEditFrameEditParamTime1_OnFocusLost()
end

function SpecialEffectsEditFrameEditParamTime2_OnFocusLost()
  m_EditSpecialEffectsParam:SetSpecialEffectsTime()
end

function SpecialEffectsEditFrameEditParamTime2_OnEnterPressed()
  SpecialEffectsEditFrameEditParamTime2_OnFocusLost()
end

function SpecialEffectsEditFrameOkBtn_OnClick()
  m_EditSpecialEffectsParam:SaveSpecialEffects()
  ShowGameTips(GetS(3940), 1)
  getglobal("SpecialEffectsEditFrame"):Hide()
end

function SpecialEffectsEditFrameDelBtn_OnClick()
  m_EditSpecialEffectsParam:DeleteSpecialEffects()
end

function SetTimeSpecialEffectsTips()
  Log("SetTimeScaleTips:")
  local firstUI = "TimeGridSpecialEffectsTip"
  local infoList = m_EditSpecialEffectsParam.paramSet
  local sumTime = m_EditSpecialEffectsParam.sumTime
  local curTime = GetRecordPkgManager():getCurrentTime()
  for i = 1, 40 do
    local tipUI = firstUI .. i
    local tip = getglobal(tipUI)
    local bkg = getglobal(tipUI .. "Bkg")
    local txt1 = getglobal(tipUI .. "Txt1")
    local txt2 = getglobal(tipUI .. "Txt2")
    local bkgChecked = getglobal(tipUI .. "BkgChecked")
    local icon1Checked = getglobal(tipUI .. "Icon1Checked")
    local icon2Checked = getglobal(tipUI .. "Icon2Checked")
    if i <= #infoList then
      local paramSet = infoList[i]
      local x = math.floor(paramSet.start_time / 1000) * 1000 / sumTime * 996
      local width = math.floor(paramSet.continued_time / 1000) * 1000 / sumTime * 996
      if sumTime <= paramSet.start_time + paramSet.continued_time then
        if sumTime >= curTime then
          width = math.floor((sumTime - paramSet.start_time) / 1000) * 1000 / sumTime * 996
        else
          width = math.floor((curTime - sumTime + 1000) / 1000) * 1000 / sumTime * 996
        end
      end
      Log("paramSet.start_time = " .. paramSet.start_time .. ", paramSet.continued_time = " .. paramSet.continued_time .. ", x = " .. x .. ", width = " .. width)
      tip:SetPoint("bottomleft", "TimerShaftFrameTimeScale", "bottomleft", x, 20)
      tip:Show()
      tip:SetWidth(width)
      bkg:SetWidth(width)
      txt1:SetText(i)
      txt2:SetText(i)
      if i == m_EditSpecialEffectsParam.curBtnIndex and getglobal("SpecialEffectsEditFrame"):IsShown() then
        bkgChecked:SetWidth(width)
        icon1Checked:Show()
        icon2Checked:Show()
        bkgChecked:Show()
      else
        icon1Checked:Hide()
        icon2Checked:Hide()
        bkgChecked:Hide()
      end
    else
      tip:Hide()
    end
  end
end

function formatTime(time)
  local minute = math.fmod(math.floor(time / 60), 60)
  local second = math.fmod(time, 60)
  local rtTime = string.format("%d:%d", minute, second)
  return rtTime
end

function VideoHandleReplayTheaterFrame_OnLoad()
  this:setUpdateTime(0.1)
end

function VideoHandleReplayTheaterFrameCloseBtn_OnClick()
  MessageBox(5, GetS(7536), function(btn)
    if btn == "left" then
      MainMenuBtn_OnClick()
      getglobal("VideoHandleReplayTheaterFrame"):Hide()
    end
  end)
end

function VideoHandleReplayTheaterFrame_OnEvent()
end

function VideoHandleReplayTheaterFrame_OnUpdate()
  if not GetRecordPkgManager():isPause() then
    local curTime = GetRecordPkgManager():getCurrentTime()
    local maxValue = getglobal("VideoHandleTimerShaftFrameTimePointerBar"):GetMaxValue()
    local curValue = curTime / m_MainParam.sumTime * maxValue
    getglobal("VideoHandleTimerShaftFrameTimePointerBar"):SetValue(curValue)
  end
end

function VideoHandleReplayTheaterFrame_OnShow()
  Log("VideoHandleReplayTheaterFrame_OnShow:")
  GetRecordPkgManager():setSpeed(m_VideoRecodParam.curSpeed)
  VideoHandle_RecordUpdateSpeedUI(m_VideoRecodParam.curSpeed)
  VideoHandleFrame_SetPlayBtnState(false)
  VideoHandle_InitTimeScaleFrame()
end

function VideoHandleReplayTheaterFrame_OnHide()
end

function VideoHandle_InitTimeScaleFrame()
  Log("VideoHandle_InitTimeScaleFrame:")
  local sumTime = m_MainParam.sumTime
  local sumSecond = sumTime / 1000
  local sumWidth = m_MainParam.sumWidth
  local singleTime = 1
  if sumSecond <= 60 then
    singleTime = 1
  else
    singleTime = math.ceil(sumSecond / 60)
  end
  local sumScale = sumSecond / singleTime
  local singleWidth = sumWidth / sumScale
  Log("sumScale = " .. sumScale .. ", singleWidth = " .. singleWidth .. ", singleTime = " .. singleTime)
  for i = 1, 61 do
    local itemUI = "VideoHandleTimerShaftFrameTimeScaleTimeGrid" .. i
    local item = getglobal(itemUI)
    local long = getglobal(itemUI .. "UV1")
    local short = getglobal(itemUI .. "UV2")
    local time2 = getglobal(itemUI .. "Time2")
    item:SetPoint("bottomleft", "VideoHandleTimerShaftFrameTimeScale", "bottomleft", (i - 1) * singleWidth, -75)
    if i <= sumScale + 1 then
      item:Show()
      if i % 5 == 1 then
        long:Show()
        short:Hide()
        time2:Show()
        time2:SetText(os.date("%M:%S", singleTime * (i - 1)))
        item:SetPoint("bottomleft", "VideoHandleTimerShaftFrameTimeScale", "bottomleft", (i - 1) * singleWidth, -64)
      else
        long:Hide()
        short:Show()
        time2:Hide()
      end
    else
      item:Hide()
    end
  end
  local timeBar = getglobal("VideoHandleTimerShaftFrameTimePointerBar")
  timeBar:SetMinValue(0)
  timeBar:SetMaxValue(sumSecond)
  timeBar:SetValueStep(1)
  local curTime = GetRecordPkgManager():getCurrentTime()
  local maxValue = getglobal("VideoHandleTimerShaftFrameTimePointerBar"):GetMaxValue()
  local curValue = curTime / m_MainParam.sumTime * maxValue
  timeBar:SetValue(curValue)
end

function VideoHandleTimerShaftFrameTimePointBar_OnValueChanged(...)
  local value = this:GetValue()
end

function VideoHandleTimerShaftFrameTimePointBar_OnMouseUp()
  local value = this:GetValue()
  Log("TimePointBar_OnMouseUp: value = " .. value)
  VideoHandle_RecordGoForwardOrBack(value * 1000)
end

function VideoHandleTimerShaftFrameTimePointBar_OnMouseDown()
  if not GetRecordPkgManager():isPause() then
    VideoHandleFrame_SetPlayBtnState(true)
  end
end

function VideoHandleTimerShaftFrameAddSpeed_OnClick(id)
  Log("m_VideoRecodParam.curSpeed = " .. m_VideoRecodParam.curSpeed)
  if id and id == 1 then
    m_VideoRecodParam.curSpeed = m_VideoRecodParam.curSpeed - 1
  else
    m_VideoRecodParam.curSpeed = m_VideoRecodParam.curSpeed + 1
  end
  if m_VideoRecodParam.curSpeed < 1 then
    m_VideoRecodParam.curSpeed = 1
  end
  if m_VideoRecodParam.curSpeed > 4 then
    m_VideoRecodParam.curSpeed = 4
  end
  GetRecordPkgManager():setSpeed(m_VideoRecodParam.curSpeed)
  VideoHandle_RecordUpdateSpeedUI(m_VideoRecodParam.curSpeed)
end

function VideoHandle_RecordUpdateSpeedUI(_speed)
  if _speed then
    local speed = tonumber(_speed)
    Log("RecordUpdateSpeedUI: speed = " .. speed)
    m_VideoRecodParam.curSpeed = speed
    getglobal("VideoHandleTimerShaftFrameSpeedDesc"):SetText(GetS(7510) .. " X" .. m_VideoRecodParam.curSpeed)
  end
end

function VideoHandle_RecordGoForwardOrBack(gotoTime)
  Log("VideoHandle_RecordGoForwardOrBack:")
  local sumTime = m_MainParam.sumTime
  local curTime = GetRecordPkgManager():getCurrentTime()
  Log("sumTime = " .. sumTime .. ", curTime = " .. curTime .. ", gotoTime = " .. gotoTime)
  if gotoTime > curTime then
    Log("go forward...")
    if GetRecordPkgManager():isPause() then
      VideoHandleFrame_SetPlayBtnState(false)
    end
    GetRecordPkgManager():executePkgToTick(gotoTime)
  elseif gotoTime < curTime then
    Log("go back...")
    local worldDesc = AccountManager:getCurWorldDesc()
    GetClientGameManagerPtr():gotoGame("none")
    RequestEnterWorld(worldDesc.worldid, false, function(succeed)
      if succeed then
        GetRecordPkgManager():setEdit(false)
        ShowLoadingFrame()
        HideLobby()
        GetRecordPkgManager():executePkgToTick(gotoTime)
      end
    end)
  end
end
