local ResourceCenterSoundLibView = Class("ResourceCenterSoundLibView", ClassList.UIBaseView)

function ResourceCenterSoundLibView:Create(param)
  return ClassList.ResourceCenterSoundLibView.new(param)
end

function ResourceCenterSoundLibView:Init(param)
  self.pageNum = 8
  self.start = 2
  self:InitSelectContent()
  self:InitView()
end

function ResourceCenterSoundLibView:InitView()
  self.ui_MidiGuide = getglobal("ResourceCenterSoundLibFooterGuideAreaMidiGuide")
  self.ui_midiGuideArea = getglobal("ResourceCenterSoundLibFooterGuideArea")
  if self.ui_MidiGuide then
    self.ui_MidiGuide:SetText(GetS(120113))
  end
  self.m_tabBtn = {
    getglobal("ResourceCenterSoundLibTopTabCheckBtnAudio"),
    getglobal("ResourceCenterSoundLibTopTabCheckBtnMidi")
  }
end

function ResourceCenterSoundLibView:SetMidiGuideShow(isVisible)
  if isVisible then
    self.ui_midiGuideArea:Show()
    standReportEvent("3403", "MIDI_LIBRARY_MAIN", "MidiTipsButton", "view")
  else
    self.ui_midiGuideArea:Hide()
  end
end

function ResourceCenterSoundLibView:ShowBts(selectNum)
  self:HideAllHandleButtons()
  getglobal("ResourceCenterSoundLibFooterHandleAreaBts"):Show()
  local left = self.define.BtOffset
  local haveChange = false
  if selectNum and 0 < selectNum then
    self:ShowHandleButton(1, left)
    haveChange = true
  end
  if haveChange then
    getglobal("ResourceCenterSoundLibFooterHandleAreaGuide"):Hide()
  else
    getglobal("ResourceCenterSoundLibFooterHandleAreaGuide"):Show()
  end
end

function ResourceCenterSoundLibView:HideAllHandleButtons()
  for index = 1, self.define.HandleBtNum do
    self:HideHandleButton(index)
  end
end

function ResourceCenterSoundLibView:HideHandleButton(index)
  local name = self.define.HandleBtNames[index]
  if name then
    local bt = getglobal(name)
    if bt then
      bt:Hide()
    end
  end
end

function ResourceCenterSoundLibView:ShowHandleButton(index, left)
  local name = self.define.HandleBtNames[index]
  if name then
    local bt = getglobal(name)
    if bt then
      bt:Show()
      bt:SetPoint("left", "ResourceCenterSoundLibFooterHandleAreaBts", "left", left, 0)
      if name == "ResourceCenterSoundLibFooterHandleAreaBtsSyn" then
      end
    end
  end
end

function ResourceCenterSoundLibView:GetSearchInputText()
  local input = getglobal("ResourceCenterSoundLibTopSearchEdit"):GetText()
  return input
end

function ResourceCenterSoundLibView:UpdateSearchInput(roleMaxCount, mapMaxCount)
  local input = getglobal("ResourceCenterSoundLibTopSearchEdit"):GetText()
  if input == nil or input == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  input = LuaReomve(input, " ")
  input = LuaReomve(input, "\r")
  input = LuaReomve(input, "\n")
  if CheckFilterString(input) and not getglobal("ResourceCenterSoundLibTopSearchBtn"):IsShown() then
    return
  end
  if not CanUseNet() then
    return
  end
end

function ResourceCenterSoundLibView:SelectEnter(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterSoundLibTopSelectContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterSoundLibTopSelectContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Show()
    end
    local txt = getglobal("ResourceCenterSoundLibTopSelectContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(255, 255, 255)
    end
  end
end

function ResourceCenterSoundLibView:SelectLeave(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterSoundLibTopSelectContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterSoundLibTopSelectContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Hide()
    end
    local txt = getglobal("ResourceCenterSoundLibTopSelectContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(185, 185, 185)
    end
  end
end

function ResourceCenterSoundLibView:UpdateSelectTop(id)
  if id == nil then
    return
  end
  local txt = self.define.SelectTypeName[id]
  if txt ~= nil then
    getglobal("ResourceCenterSoundLibTopSelectTopText"):SetText(txt)
    if self.define.isLockMidi then
      getglobal("ResourceCenterSoundLibTopSelectTopText"):SetTextColor(185, 185, 185)
    else
      getglobal("ResourceCenterSoundLibTopSelectTopText"):SetTextColor(255, 255, 255)
    end
    return true
  end
  return false
end

function ResourceCenterSoundLibView:UpdateSelectContent(CurType, hide)
  if getglobal("ResourceCenterSoundLibTopSelectContent"):IsShown() or hide == true then
    getglobal("ResourceCenterSoundLibTopSelectContent"):Hide()
    getglobal("ResourceCenterSoundLibTopSelectTopIconUp"):Hide()
    getglobal("ResourceCenterSoundLibTopSelectTopIconDown"):Show()
    getglobal("ResourceCenterSoundLibTopSelect"):SetHeight(46)
  else
    getglobal("ResourceCenterSoundLibTopSelectContent"):Show()
    getglobal("ResourceCenterSoundLibTopSelectTopIconDown"):Hide()
    getglobal("ResourceCenterSoundLibTopSelectTopIconUp"):Show()
    getglobal("ResourceCenterSoundLibTopSelect"):SetHeight(self.selectHeight)
    for index = 1, self.define.SelectContentNum do
      local ui = getglobal("ResourceCenterSoundLibTopSelectContentItem" .. index)
      if ui ~= nil and ui:IsShown() then
        if index == CurType then
          self:SelectEnter(index)
        else
          self:SelectLeave(index)
        end
      end
    end
  end
  if self.define.isLockMidi then
    getglobal("ResourceCenterSoundLibTopSelectTopIconUp"):Hide()
    getglobal("ResourceCenterSoundLibTopSelectTopIconDown"):Hide()
    getglobal("ResourceCenterSoundLibTopSelectTop"):Disable()
  else
    getglobal("ResourceCenterSoundLibTopSelectTopIconUp"):Show()
    getglobal("ResourceCenterSoundLibTopSelectTopIconDown"):Show()
    getglobal("ResourceCenterSoundLibTopSelectTop"):Enable()
  end
end

function ResourceCenterSoundLibView:GetKb(num)
  if num == nil then
    return
  end
  num = num / 1024
  local ret = tonumber(string.format("%0.2f", num))
  if ret <= 0 then
    ret = tonumber(string.format("%0.2f", 0.01))
  end
  return ret
end

function ResourceCenterSoundLibView:GetMb(num)
  if num == nil then
    return
  end
  local orignal = num
  local kb = false
  num = num / 1048576
  local ret = tonumber(string.format("%0.2f", num))
  if ret <= 0 then
    kb = true
    ret = self:GetKb(orignal)
  end
  return ret, kb
end

function ResourceCenterSoundLibView:GetMbString(num)
  local num, kb = self:GetMb(num)
  if num == nil then
    return GetS(4896) .. "M"
  else
    local str = kb and "kb" or "M"
    return num .. str
  end
end

function ResourceCenterSoundLibView:GetTimeString(time)
  time = time or 0
  local hour, min, sec = 0, 0, 0
  if 0 < time then
    hour = math.floor(time / 3600)
  end
  time = time - hour * 3600
  if 0 < time then
    min = math.floor(time / 60)
  end
  time = time - min * 60
  if 0 < time then
    sec = time
  end
  if 0 < hour then
    return string.format("%02d:%02d:%02d", hour, min, sec)
  else
    return string.format("%02d:%02d", min, sec)
  end
end

function ResourceCenterSoundLibView:SetItem(data, uiName, ItemState, IsTotal)
  function ItemShow(uiName)
    local ui = getglobal(uiName)
    
    if ui then
      ui:Show()
      getglobal(uiName .. "CheckMask"):Hide()
      getglobal(uiName .. "Forbidden"):Hide()
      getglobal(uiName .. "Empty"):Hide()
      getglobal(uiName .. "Use"):Hide()
      getglobal(uiName .. "Tip"):Hide()
      getglobal(uiName .. "RTag"):Hide()
      getglobal(uiName .. "RedDot"):Hide()
      return true
    end
    return false
  end
  
  ItemState = ItemState or {}
  local ui = getglobal(uiName)
  if ItemState.Empty == true then
    if ItemShow(uiName) then
      getglobal(uiName .. "Empty"):Show()
      getglobal(uiName .. "Content"):Hide()
    end
    return false
  else
    if data ~= nil then
      ItemShow(uiName)
      getglobal(uiName .. "Content"):Show()
      local label = getglobal(uiName .. "ContentTopLabel")
      local author = getglobal(uiName .. "ContentTopMessageAuthor")
      local size = getglobal(uiName .. "ContentTopMessageSize")
      local image = getglobal(uiName .. "ContentTopImage")
      local name = getglobal(uiName .. "ContentBottomText")
      local playbtn = getglobal(uiName .. "ContentPlayBtn")
      local stopbtn = getglobal(uiName .. "ContentStopBtn")
      local tip = getglobal(uiName .. "Tip")
      local tipText = getglobal(uiName .. "TipText")
      local brklaw = getglobal(uiName .. "ContentInfoBreakLaw")
      local chkMsg = getglobal(uiName .. "ContentInfoChkMsg")
      local newtag = getglobal(uiName .. "ContentInfoNew")
      if self.define.playingMusicUUID == data.uuid then
        playbtn:Hide()
        stopbtn:Show()
      else
        playbtn:Show()
        stopbtn:Hide()
      end
      if data.type == CUSTOM_MIDI_TYPE then
        image:SetTextureHuiresXml("ui/mobile/texture0/ingame2.xml")
        image:SetTexUV("img_resourcelibrary_music_bak_midi.png")
      elseif data.type == CUSTOM_SOUND_TYPE then
        image:SetTextureHuiresXml("ui/mobile/texture0/ingame2.xml")
        image:SetTexUV("img_resourcelibrary_music_bak.png")
      else
        brklaw:Hide()
        chkMsg:Hide()
        newtag:Hide()
      end
      local code, msg = GetInst("ResourceDataManager"):GetServerCheckResult(data.open_svr, data.open_svr_msg)
      if data.type == CUSTOM_SOUND_TYPE and not data.open_svr then
        code = 1
      end
      chkMsg:SetText(msg or "")
      if code == 1 then
        chkMsg:Hide()
      else
        chkMsg:Show()
        chkMsg:SetBlendAlpha(0.8)
      end
      if 2 <= code then
        brklaw:Show()
        playbtn:Hide()
        stopbtn:Hide()
      else
        brklaw:Hide()
      end
      if GetInst("ResourceDataManager"):IsShowMidiNewTag(data.uuid) then
        newtag:Show()
      else
        newtag:Hide()
      end
      local fname = data.name or GetS(4896)
      local strlen, bdef = getStringLength(fname, 36)
      if bdef then
        fname = string.sub(fname, 1, strlen) .. "..."
      end
      if DefMgr then
        fname = DefMgr:filterString(fname)
      end
      name:SetText(fname)
      author:SetText(data.showName or "")
      if data.type == CUSTOM_MIDI_TYPE then
        size:SetText(self:GetTimeString(math.floor((data.duration or 0) / 1000)))
      else
        size:SetText(self:GetMbString(data.size))
      end
      label:Hide()
    else
      ui:Hide()
    end
    return true
  end
end

function ResourceCenterSoundLibView:UpdateTabSelectBtn(type)
  for i = 1, 2 do
    local ui_checked = self:GetChild("Checked", self.m_tabBtn[i])
    if i == type then
      ui_checked:Show()
    else
      ui_checked:Hide()
    end
  end
  if self.define.isLockMidi then
    self.m_tabBtn[1]:Disable()
  else
    self.m_tabBtn[1]:Enable()
  end
end

function ResourceCenterSoundLibView:ShowTabSelectBtn()
  local audioOpen = ResourceCenterSoundLibIsOpen()
  local midiOpen = ResourceCenterMidiEntryIsOpen()
  if audioOpen then
    self.m_tabBtn[1]:Show()
  else
    self.m_tabBtn[1]:Hide()
  end
  if midiOpen then
    self.m_tabBtn[2]:Show()
  else
    self.m_tabBtn[2]:Hide()
  end
  if audioOpen then
    self.m_tabBtn[2]:SetPoint("left", "ResourceCenterSoundLibTop", "left", 160, 0)
  else
    self.m_tabBtn[2]:SetPoint("left", "ResourceCenterSoundLibTop", "left", 20, 0)
  end
end

function ResourceCenterSoundLibView:SetListItem(data, uiName)
  local label = getglobal(uiName .. "ContentTopLabel")
  local author = getglobal(uiName .. "ContentTopMessageAuthor")
  local size = getglobal(uiName .. "ContentTopMessageSize")
  local image = getglobal(uiName .. "ContentTopImage")
  local name = getglobal(uiName .. "ContentBottomText")
  label:Hide()
  if data.rootDir and ModEditorMgr:checkFileExist(data.rootDir .. "/icon.png_") then
    image:SetTexture(data.rootDir .. "/icon.png_")
  else
    image:SetTextureHuiresXml("ui/mobile/texture0/ingame2.xml")
    image:SetTexUV("img_resourcelibrary_music_bak.png")
  end
  name:SetText(data.name or GetS(4896))
  author:SetText(data.author or GetS(352))
  size:SetText(self:GetMbString(data.size))
end

function ResourceCenterSoundLibView:UpdatePage(datas, page, IsTotal, pageNum, curType, maxPage)
  local index = (page - 1) * pageNum + 1
  if index == 0 then
    index = 1
  end
  self:SetPageIndex(page, maxPage)
  local start = 2
  self.start = start
  for i = 1, self.define.pageSize do
    local data = datas[index]
    local uiName = "ResourceCenterSoundLibPageItem" .. i
    if i == 1 then
      self:SetItem(data, uiName, {Empty = true}, IsTotal)
    else
      self:SetItem(data, uiName, nil, IsTotal)
      index = index + 1
    end
  end
  getglobal("ResourceCenterSoundLibEmpty"):Hide()
end

function ResourceCenterSoundLibView:SetPageIndex(index, maxPage)
  local pageText = tostring(index) .. "/" .. maxPage
  getglobal("ResourceCenterSoundLibFooterPageIndexText"):SetText(pageText)
end

function ResourceCenterSoundLibView:CancelBtClick()
  getglobal("ResourceCenterSoundLibTopBt"):Show()
  getglobal("ResourceCenterSoundLibTopRightTopButtons"):Hide()
  getglobal("ResourceCenterSoundLibFooterHandleArea"):Hide()
  getglobal("ResourceCenterSoundLibFooterHandleAreaBts"):Hide()
  getglobal("ResourceCenterSoundLibFooterHandleAreaGuide"):Show()
  for index = self.start, self.define.pageSize do
    local ui = getglobal("ResourceCenterSoundLibPageItem" .. index .. "CheckMask")
    if ui then
      ui:Hide()
    end
  end
end

function ResourceCenterSoundLibView:ManageBtClick()
  getglobal("ResourceCenterSoundLibTopBt"):Hide()
  getglobal("ResourceCenterSoundLibTopRightTopButtons"):Show()
  getglobal("ResourceCenterSoundLibFooterHandleArea"):Show()
  for index = self.start, self.define.pageSize do
    local ui = getglobal("ResourceCenterSoundLibPageItem" .. index .. "CheckMask")
    if ui then
      ui:Show()
      self:ItemUnCheck(index)
    end
  end
end

function ResourceCenterSoundLibView:ShowCheckMask(index, check)
  local ui = getglobal("ResourceCenterSoundLibPageItem" .. index .. "CheckMask")
  if ui then
    ui:Show()
    if check == true then
      self:ItemCheck(index)
    else
      self:ItemUnCheck(index)
    end
  end
end

function ResourceCenterSoundLibView:ItemUnCheck(index)
  local unCheck = getglobal("ResourceCenterSoundLibPageItem" .. index .. "CheckMaskUnCheckBt")
  local check = getglobal("ResourceCenterSoundLibPageItem" .. index .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Show()
  end
  if check then
    check:Hide()
  end
end

function ResourceCenterSoundLibView:ItemCheck(index)
  local unCheck = getglobal("ResourceCenterSoundLibPageItem" .. index .. "CheckMaskUnCheckBt")
  local check = getglobal("ResourceCenterSoundLibPageItem" .. index .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Hide()
  end
  if check then
    check:Show()
  end
end

function ResourceCenterSoundLibView:ItemForbidden(index)
  local forbidden = getglobal("ResourceCenterSoundLibPageItem" .. index .. "Forbidden")
  local use = getglobal("ResourceCenterSoundLibPageItem" .. index .. "Use")
  if use then
    use:Hide()
  end
  if forbidden then
    forbidden:Show()
  end
end

function ResourceCenterSoundLibView:ItemUse(index)
  local forbidden = getglobal("ResourceCenterSoundLibPageItem" .. index .. "Forbidden")
  local use = getglobal("ResourceCenterSoundLibPageItem" .. index .. "Use")
  if use then
    use:Show()
  end
  if forbidden then
    forbidden:Hide()
  end
end

function ResourceCenterSoundLibView:SetMessageText1(text)
  getglobal("SoundMessageBoxFrameContentTitle1"):SetText(text)
end

function ResourceCenterSoundLibView:SetMessageText2(text)
  getglobal("SoundMessageBoxFrameContentTitle2"):SetText(text)
end

function ResourceCenterSoundLibView:MessageBoxShow()
  getglobal("SoundMessageBoxFrame"):Show()
end

function ResourceCenterSoundLibView:ResetCellItemData(cellItem, index)
  local cellname = cellItem:GetName()
  self.listData = self.listData or {}
  local data = self.listData[index]
  if data == nil then
    cellItem:Hide()
    return
  else
    self:SetListItem(data, cellname)
  end
  cellItem:SetClientString(data.uuid or "")
end

function ResourceCenterSoundLibView:GetPartCellCount()
  return self.SelectNum or 0
end

function ResourceCenterSoundLibView:TipsShow(id, time1, time2, type)
  local pname = "Plugin" .. type .. "Item"
  local frame = getglobal(pname .. id .. "Tips")
  if frame and frame:IsShown() == false then
    frame:Show()
    local frameTime1 = getglobal(pname .. id .. "TipsTime1")
    local frameTime2 = getglobal(pname .. id .. "TipsTime2")
    frameTime1:SetText(GetS(16101) .. ":        " .. self:TransTime(time1))
    frameTime2:SetText(GetS(16100) .. ":     " .. self:TransTime(time2))
  end
end

function ResourceCenterSoundLibView:TipsHide(id, type)
  local frame = getglobal("Plugin" .. type .. "Item" .. id .. "Tips")
  if frame and frame:IsShown() == true then
    frame:Hide()
  end
end

function ResourceCenterSoundLibView:TransTime(time)
  local time = os.date("%Y/%m/%d/%H:%M:%S", time)
  return time or ""
end

function ResourceCenterSoundLibView:MessageBoxHide()
  getglobal("SoundMessageBoxFrame"):Hide()
end

function ResourceCenterSoundLibView:InitSelectContent()
  local has = 0
  for index = 1, self.define.SelectContentNum do
    local ui = getglobal("ResourceCenterSoundLibTopSelectContentItem" .. index)
    if ui ~= nil then
      ui:Show()
      local txt = getglobal("ResourceCenterSoundLibTopSelectContentItem" .. index .. "Text")
      if txt ~= nil and self.define.SelectTypeName[index] ~= nil then
        txt:SetText(self.define.SelectTypeName[index])
        has = has + 1
      else
        ui:Hide()
      end
    end
  end
  self.selectHeight = has * 50 + 46
end

function ResourceCenterSoundLibView:SetDelBtnState(state)
  local delBtn = self:GetChild("TopSearchDelBtn")
  if state then
    delBtn:Show()
  else
    delBtn:Hide()
  end
end

function ResourceCenterSoundLibView:SetPlayBtnView(index, isPlay)
  local playbtn = getglobal("ResourceCenterSoundLibPageItem" .. index .. "ContentPlayBtn")
  local stopbtn = getglobal("ResourceCenterSoundLibPageItem" .. index .. "ContentStopBtn")
  if stopbtn and playbtn then
    if isPlay then
      stopbtn:Show()
      playbtn:Hide()
    else
      stopbtn:Hide()
      playbtn:Show()
    end
  end
end

function ResourceCenterSoundLibView:SetGuidePanelVisible(isVisible)
  if isVisible then
    getglobal("SoundGuideTipsFrame"):Show()
    getglobal("SoundGuideTipsFrameEventPanel"):SetPoint("topleft", "$parent", "topleft", 213, 514)
    getglobal("SoundGuideTipsFrameTipRect"):SetPoint("topleft", "$parent", "topleft", 213, 514)
    standReportEvent("3403", "MIDI_LIBRARY_MAIN", "MidiWikiButton", "view")
  else
    getglobal("SoundGuideTipsFrame"):Hide()
  end
end

function ResourceCenterSoundLibView:RefreshPlayBarProgress(value)
  local ratio = (value or 0) / 100
  local barwidth = 340
  local width = math.floor(barwidth * ratio)
  width = math.min(barwidth, width + 4)
  print("widthwidthwidth=", width, value)
  getglobal("SoundMidiPlayBarRectProgressTex"):SetWidth(width)
end

function ResourceCenterSoundLibView:RefreshPlayBar(midiInfo, extra)
  local ui_name = getglobal("SoundMidiPlayBarRectName")
  local ui_rect = getglobal("SoundMidiPlayBarRect")
  local ui_curTime = getglobal("SoundMidiPlayBarRectCurTime")
  local ui_totalTime = getglobal("SoundMidiPlayBarRectTotalTime")
  local ui_play = getglobal("SoundMidiPlayBarRectPlayBtn")
  local ui_stop = getglobal("SoundMidiPlayBarRectStopBtn")
  ui_rect:SetPoint("topleft", "$parent", "topleft", 189, 640)
  if midiInfo then
    local fname = midiInfo.name or GetS(4896)
    local strlen, bdef = getStringLength(fname, 21)
    if bdef then
      fname = string.sub(fname, 1, strlen) .. "..."
    end
    if DefMgr then
      fname = DefMgr:filterString(fname)
    end
    ui_name:SetText(fname)
  end
  local cur = self.define.playingMidiCurTime
  local total = self.define.playingMidiTotalTime
  ui_curTime:SetText(self:GetTimeString(cur))
  ui_totalTime:SetText(self:GetTimeString(total))
  if extra and extra.value then
    self:RefreshPlayBarProgress(extra.value)
    getglobal("SoundMidiPlayBarRectProgressBall"):SetValue(extra.value)
  end
  if self.define.playingMidiStatus == self.define.PlayState.PLAY then
    ui_stop:Show()
    ui_play:Hide()
  else
    ui_stop:Hide()
    ui_play:Show()
  end
end

function ResourceCenterSoundLibView:SetShowPlayBar(isVisible)
  local barframe = getglobal("SoundMidiPlayBar")
  if isVisible then
    barframe:Show()
  else
    barframe:Hide()
  end
end
