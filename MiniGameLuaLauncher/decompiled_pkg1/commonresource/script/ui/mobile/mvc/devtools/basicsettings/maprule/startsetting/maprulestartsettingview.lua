local MapRuleStartSettingView = Class("MapRuleStartSettingView", ClassList.UIBaseView)

function MapRuleStartSettingView:Create(param)
  return ClassList.MapRuleStartSettingView.new(param)
end

function MapRuleStartSettingView:SetSwitchBtnRedTag(switchName, RedTag)
  local redtagObj = getglobal(switchName .. "RedTag")
  redtagObj:Hide()
  if RedTag and not AccountManager:getNoviceGuideState(RedTag) then
    AccountManager:setNoviceGuideState(RedTag, true)
  end
end

function MapRuleStartSettingView:InitSlider(data, langs)
  local length = #data
  local preName = "MapRuleStartSettingIntroduceSlideItem"
  local index = 1
  local len = self.define.top
  for index = 1, self.define.MaxItem do
    if index > length then
      if index == length + 1 then
        getglobal(preName .. index .. "Content"):Hide()
        getglobal(preName .. index):Show()
        getglobal(preName .. index .. "Empty"):Show()
        getglobal(preName .. index):SetPoint("left", "MapRuleStartSettingIntroduceSlidePlane", "left", len, 0)
        len = len + self.define.itemWidth
      else
        getglobal(preName .. index):Hide()
      end
    else
      getglobal(preName .. index .. "Empty"):Hide()
      getglobal(preName .. index .. "Content"):Show()
      self:SetSliderItemPage(index, index)
      self:SetSliderItemData(index, data[index], langs[index])
      getglobal(preName .. index):Show()
      getglobal(preName .. index):SetPoint("left", "MapRuleStartSettingIntroduceSlidePlane", "left", len, 0)
      len = len + self.define.itemWidth + self.define.itemDis
    end
  end
  if length >= self.define.MaxItem then
    len = len - self.define.itemDis
  end
  self:SetSliderPlaneWidth(len)
end

function MapRuleStartSettingView:UpdateSliderPos(data, empty)
  local length = #data
  local preName = "MapRuleStartSettingIntroduceSlideItem"
  local i = 1
  local len = self.define.top
  for i = 1, length do
    local index = data[i]
    self:SetSliderItemPage(index, i)
    getglobal(preName .. index):Show()
    getglobal(preName .. index):SetPoint("left", "MapRuleStartSettingIntroduceSlidePlane", "left", len, 0)
    len = len + self.define.itemWidth + self.define.itemDis
  end
  if empty ~= nil then
    getglobal(preName .. empty):Show()
    getglobal(preName .. empty .. "Empty"):Show()
    getglobal(preName .. empty .. "Content"):Hide()
    getglobal(preName .. empty):SetPoint("left", "MapRuleStartSettingIntroduceSlidePlane", "left", len, 0)
    len = len + self.define.itemWidth
  end
  if length >= self.define.MaxItem then
    len = len - self.define.itemDis
  end
  self:SetSliderPlaneWidth(len, true)
end

function MapRuleStartSettingView:ResetEdit(data, txt)
  TemplateSwitchBtn_SetState("MapRuleStartSettingIntroduceEditContentBodyImageCtrlSwitch", data.imageState == true and 1 or 0, true)
  TemplateSwitchBtn_SetState("MapRuleStartSettingIntroduceEditContentBodyTextCtrlSwitch", data.textState == true and 1 or 0, true)
  if data.imageIndex and 0 < data.imageIndex then
    local pngPath = SnapshotForGame:getSnapshotPath(data.imageIndex)
    local modify = SnapshotForGame:IsLocalFileModify(data.imageIndex)
    self.curHuires = data.imageIndex
    getglobal("MapRuleStartSettingIntroduceEditContentBodyScreenShotPic"):Show()
    if not modify then
      getglobal("MapRuleStartSettingIntroduceEditContentBodyScreenShotPicImage"):SetTexture(pngPath)
    end
  else
    self.curHuires = nil
    getglobal("MapRuleStartSettingIntroduceEditContentBodyScreenShotPic"):Hide()
  end
  if data.textContent == nil or data.textContent == "" then
    getglobal("MapRuleStartSettingIntroduceEditContentBodyDescSlideEditTip"):Show()
    getglobal("MapRuleStartSettingIntroduceEditContentBodyDescSlideEdit"):SetText("")
  else
    getglobal("MapRuleStartSettingIntroduceEditContentBodyDescSlideEdit"):SetText(txt)
    getglobal("MapRuleStartSettingIntroduceEditContentBodyDescSlideEditTip"):Hide()
  end
  if data.imageState == false and data.textState == false then
    getglobal("MapRuleStartSettingIntroduceEditContentFooterBt"):Disable()
    getglobal("MapRuleStartSettingIntroduceEditContentFooterTranslateDesc"):Disable()
  else
    getglobal("MapRuleStartSettingIntroduceEditContentFooterBt"):Enable()
    getglobal("MapRuleStartSettingIntroduceEditContentFooterTranslateDesc"):Enable()
  end
end

function MapRuleStartSettingView:SetStartSettingSwitchState(name)
  local state1 = TemplateSwitchBtn_GetState("MapRuleStartSettingIntroduceEditContentBodyTextCtrlSwitch")
  local state2 = TemplateSwitchBtn_GetState("MapRuleStartSettingIntroduceEditContentBodyImageCtrlSwitch")
  if state1 == 0 and state2 == 0 then
    getglobal("MapRuleStartSettingIntroduceEditContentFooterBt"):Disable()
    getglobal("MapRuleStartSettingIntroduceEditContentFooterTranslateDesc"):Disable()
  else
    getglobal("MapRuleStartSettingIntroduceEditContentFooterBt"):Enable()
    getglobal("MapRuleStartSettingIntroduceEditContentFooterTranslateDesc"):Enable()
  end
end

function MapRuleStartSettingView:SetEditScreenShot()
end

function MapRuleStartSettingView:ResetSnapShotPic(index, path)
  getglobal("MapRuleStartSettingIntroduceEditContentBodyScreenShotPic"):Show()
  getglobal("MapRuleStartSettingIntroduceEditContentBodyScreenShotPicImage"):SetTexture(path)
  self.curHuires = index
end

function MapRuleStartSettingView:GetData()
  local data = {}
  local imageState = TemplateSwitchBtn_GetState("MapRuleStartSettingIntroduceEditContentBodyImageCtrlSwitch")
  local textState = TemplateSwitchBtn_GetState("MapRuleStartSettingIntroduceEditContentBodyTextCtrlSwitch")
  data.imageState = imageState == 1 and true or false
  data.textState = textState == 1 and true or false
  data.imageIndex = self.curHuires or 0
  data.textContent = self.editText:GetText()
  return data
end

function MapRuleStartSettingView:SliderItemEmptyHide(id)
  getglobal("MapRuleStartSettingIntroduceSlideItem" .. id .. "Empty"):Hide()
  getglobal("MapRuleStartSettingIntroduceSlideItem" .. id .. "Content"):Show()
end

function MapRuleStartSettingView:SetSliderItemData(id, data, langText)
  if data == nil then
    return
  end
  local measure = getglobal("MapRuleStartSettingIntroduceSlideItem" .. id .. "EmptyText")
  local preName = "MapRuleStartSettingIntroduceSlideItem" .. id .. "Content"
  local GameMakerMgr = WorldMgr:getBaseSettingManager()
  local userda = GameMakerMgr:getMapIntro(data.id - 1)
  local isModify = SnapshotForGame:IsFileModify(userda)
  if data.imageIndex > 0 and data.imageState and not isModify then
    local picPath = SnapshotForGame:getSnapshotPath(data.imageIndex)
    local modify = SnapshotForGame:IsLocalFileModify(data.imageIndex)
    if not modify then
      getglobal(preName .. "TopImage"):SetTexture(picPath)
    end
    getglobal(preName .. "TopMask"):Hide()
  else
    getglobal(preName .. "TopMask"):Show()
  end
  if data.textContent and data.textState == true then
    local text, over = self:TailorString(langText, measure, self.define.MaxWidth - 30, self.define.MaxWidth)
    if over == true then
      text = text .. "..."
    end
    getglobal(preName .. "BottomTextarea"):SetText(text, 101, 116, 118)
    getglobal(preName .. "BottomMask"):Hide()
  else
    getglobal(preName .. "BottomMask"):Show()
  end
end

function MapRuleStartSettingView:SetSliderItemPage(id, page)
  if page == nil then
    page = 0
  end
  local preName = "MapRuleStartSettingIntroduceSlideItem" .. id .. "Content"
  getglobal(preName .. "TopPageNum"):SetText(page)
end

function MapRuleStartSettingView:SetSliderPlaneWidth(width, force)
  if width < self.define.slideWidth then
    width = self.define.slideWidth
    self.introduceSlider:resetOffsetPos()
  end
  self.introduceSliderPlane:SetWidth(width)
  self.planeWidth = width
  self:CalSliderThumbWidth(width)
end

function MapRuleStartSettingView:CalSliderThumbWidth(planeWidth)
  local width = 0
  if planeWidth < self.define.slideWidth then
    width = self.define.slideThumb
  else
    width = self.define.slideThumb - (planeWidth - self.define.slideWidth) * (self.define.slideThumb / self.define.slideWidth) / 3
  end
  self.sliderThumb:SetWidth(width)
  self.sliderThumb:SetHeight(6)
  self:SynOffset()
end

function MapRuleStartSettingView:ShowEmptyItem(id, num)
  if id == nil then
    return
  end
  local pos = self.define.top + num * self.define.itemWidth
  pos = pos + num * self.define.itemDis
  self:SetSliderPlaneWidth(pos + self.define.itemWidth)
  local name = "MapRuleStartSettingIntroduceSlideItem" .. id
  getglobal(name):Show()
  getglobal(name):SetPoint("left", "MapRuleStartSettingIntroduceSlidePlane", "left", pos, 0)
  getglobal(name .. "Empty"):Show()
  getglobal(name .. "Content"):Hide()
end

function MapRuleStartSettingView:HideEditFrame()
  getglobal("MapRuleStartSettingIntroduceEdit"):Hide()
  getglobal("MapRuleStartSetting"):setDealMsg(true)
end

function MapRuleStartSettingView:ShowEditFrame()
  getglobal("MapRuleStartSettingIntroduceEdit"):Show()
  getglobal("MapRuleStartSettingIntroduceSlide"):setDealMsg(false)
  getglobal("MapRuleStartSetting"):setDealMsg(false)
end

function MapRuleStartSettingView:ShowCheckBt(preName)
  getglobal(preName .. "UnCheckBt"):Hide()
  getglobal(preName .. "CheckBt"):Show()
end

function MapRuleStartSettingView:HideCheckBt(preName)
  getglobal(preName .. "CheckBt"):Hide()
  getglobal(preName .. "UnCheckBt"):Show()
end

function MapRuleStartSettingView:HideAllCheckBt(data)
  for index = 1, self.define.MaxItem do
    local name = "MapRuleStartSettingIntroduceSlideItem" .. index .. "DeleteMask"
    self:HideCheckBt(name)
  end
end

function MapRuleStartSettingView:ShowAllCheckMask(ids)
  if ids == nil then
    return
  end
  local preName = "MapRuleStartSettingIntroduceSlideItem"
  for index, value in ipairs(ids) do
    getglobal(preName .. value .. "DeleteMask"):Show()
    self:HideCheckBt(preName .. value .. "DeleteMask")
  end
end

function MapRuleStartSettingView:HideAllCheckMask(ids)
  if ids == nil then
    return
  end
  local preName = "MapRuleStartSettingIntroduceSlideItem"
  for index, value in ipairs(ids) do
    getglobal(preName .. value .. "DeleteMask"):Hide()
    self:HideCheckBt(preName .. value .. "DeleteMask")
  end
end

function MapRuleStartSettingView:HideAllEmptyItem(data)
  local preName = "MapRuleStartSettingIntroduceSlideItem"
  for index, value in ipairs(data) do
    getglobal(preName .. value):Hide()
  end
end

function MapRuleStartSettingView:ShowAllMoveMask(ids)
  if ids == nil then
    return
  end
  local preName = "MapRuleStartSettingIntroduceSlideItem"
  for index, value in ipairs(ids) do
    getglobal(preName .. value .. "MoveMask"):Show()
  end
end

function MapRuleStartSettingView:HideAllMoveMask(ids)
  if ids == nil then
    return
  end
  local preName = "MapRuleStartSettingIntroduceSlideItem"
  for index, value in ipairs(ids) do
    getglobal(preName .. value .. "MoveMask"):Hide()
  end
end

function MapRuleStartSettingView:BarThumbDownMove(mouseDown)
  local barLeft = getglobal("MapRuleStartSettingIntroduceBar"):GetRealLeft()
  local thumbLeft = self.sliderThumb:GetRealLeft()
  local thumbRight = self.sliderThumb:GetRealRight()
  self.lastOffset = 0
  if mouseDown <= thumbRight and mouseDown >= thumbLeft then
    return
  end
  local offset = 0
  if mouseDown < thumbLeft then
    offset = mouseDown - barLeft
  else
    offset = mouseDown - (thumbRight - thumbLeft) - barLeft
  end
  self.sliderThumb:SetPoint("left", "MapRuleStartSettingIntroduceBar", "left", offset, 0)
  self:MoveIntroduceSlide(offset)
end

function MapRuleStartSettingView:BarThumbMove(offset)
  self.lastOffset = self.lastOffset or 0
  local CurOffset = offset - self.lastOffset
  self.lastOffset = offset
  local left = self.sliderThumb:GetAnchorOffsetX()
  local width = self.sliderThumb:GetWidth()
  left = left + CurOffset
  if left < 0 then
    left = 0
  end
  if left + width > self.define.slideThumb then
    left = self.define.slideThumb - width
  end
  self.sliderThumb:SetPoint("left", "MapRuleStartSettingIntroduceBar", "left", left, 0)
  self:MoveIntroduceSlide(left)
end

function MapRuleStartSettingView:MoveIntroduceSlide(Baroffset, IsAll)
  local offset = Baroffset * self.ratio
  self.introduceSlider:setCurOffsetX(-offset)
end

function MapRuleStartSettingView:SynOffset()
  local offset = self.introduceSlider:getCurOffsetX()
  local width = self.sliderThumb:GetWidth()
  local Baroffset = -offset / self.ratio
  if Baroffset < 0 then
    Baroffset = 0
  end
  if Baroffset > self.define.slideThumb - width then
    Baroffset = self.define.slideThumb - width
  end
  self.sliderThumb:SetPoint("left", "MapRuleStartSettingIntroduceBar", "left", Baroffset, 0)
end

function MapRuleStartSettingView:ShowTopButtons()
  getglobal("MapRuleStartSettingIntroduceRightTopButtons"):Show()
end

function MapRuleStartSettingView:HideTopButtons()
  getglobal("MapRuleStartSettingIntroduceRightTopButtons"):Hide()
end

function MapRuleStartSettingView:ShowIcon()
  getglobal("MapRuleStartSettingIntroduceTrash"):Show()
  getglobal("MapRuleStartSettingIntroduceSight"):Show()
end

function MapRuleStartSettingView:HideIcon()
  getglobal("MapRuleStartSettingIntroduceTrash"):Hide()
  getglobal("MapRuleStartSettingIntroduceSight"):Hide()
end

function MapRuleStartSettingView:SetItemPos(id, left)
  local preName = "MapRuleStartSettingIntroduceSlideItem"
  getglobal(preName .. id):SetPoint("left", "MapRuleStartSettingIntroduceSlidePlane", "left", left, 0)
end

function MapRuleStartSettingView:InitText()
  getglobal("MapRuleStartSettingTitleLine"):SetWidth(851)
  getglobal("MapRuleStartSettingTitle2Line"):SetWidth(851)
  local preName = "MapRuleStartSettingIntroduceEditContentBody"
  getglobal(preName .. "ImageCtrlSwitchTitle"):SetWidth(80)
  getglobal(preName .. "ImageCtrlSwitchTitle"):SetPoint("left", preName .. "ImageCtrl", "left", 12, 3)
  getglobal(preName .. "ImageCtrlSwitch"):SetPoint("left", preName .. "ImageCtrlSwitchTitle", "right", 25, -2)
  getglobal(preName .. "TextCtrlSwitchTitle"):SetWidth(80)
  getglobal(preName .. "TextCtrlSwitchTitle"):SetPoint("left", preName .. "TextCtrl", "left", 12, 3)
  getglobal(preName .. "TextCtrlSwitch"):SetPoint("left", preName .. "TextCtrlSwitchTitle", "right", 25, -2)
  getglobal("MapRuleStartSettingIntroduceEditContentBodyDescSlideEdit"):SetDefaultText(GetS(3493))
  getglobal("MapRuleStartSettingChoiceBtn3"):SetPoint("left", "MapRuleStartSettingChoice", "left", 685, -2)
  getglobal("MapRuleStartSettingChoiceBtn2"):SetPoint("left", "MapRuleStartSettingChoice", "left", 477, -2)
end

function MapRuleStartSettingView:Init()
  self.introduceTitleText = getglobal("MapRuleStartSettingIntroduceTitleName")
  self.introduceSlider = getglobal("MapRuleStartSettingIntroduceSlide")
  self.introduceSliderPlane = getglobal("MapRuleStartSettingIntroduceSlidePlane")
  self.sliderThumb = getglobal("MapRuleStartSettingIntroduceBarThumbTexture")
  self.editText = getglobal("MapRuleStartSettingIntroduceEditContentBodyDescSlideEdit")
  self.curHuires = nil
  self.moveBeginLeft = 0
  self.planeWidth = self.define.slideWidth
  self.ratio = self.define.slideWidth / self.define.slideThumb * 3
  BasicSetting_InitWidgetsTemplate(self.define.gallery)
  self:InitText()
end

function MapRuleStartSettingView:Refresh()
  BasicSetting_InitWidgetsTemplate(self.define.gallery)
end

function MapRuleStartSettingView:SightClick()
  getglobal("MapRuleStartSettingIntroduce"):setUpdateTime(0.05)
  getglobal("MapRuleStartSettingIntroduceSlide"):setDealMsg(false)
  getglobal("MapRuleStartSetting"):setDealMsg(false)
end

function MapRuleStartSettingView:SetSliderEnable()
  getglobal("MapRuleStartSetting"):setDealMsg(true)
end

function MapRuleStartSettingView:SetSliderDisable()
  getglobal("MapRuleStartSettingIntroduceSlide"):setDealMsg(false)
end

function MapRuleStartSettingView:HideScreenShotChildFrame()
  getglobal("MapRuleStartSettingScreenShotFrameContainer"):Hide()
end

function MapRuleStartSettingView:ShowScreenShotChildFrame()
  getglobal("MapRuleStartSettingScreenShotFrameContainer"):Show()
end

function MapRuleStartSettingView:IsOnBoard(pos)
  local offset = self.introduceSlider:getCurOffsetX()
  if pos + offset <= 0 then
    return true, 0
  end
  if pos + offset + self.define.itemWidth >= self.define.slideWidth then
    return true, 1
  end
  return false
end

function MapRuleStartSettingView:SlideAutoMove(dir, offset)
  if offset == 0 then
    return
  end
  local offsetX = self.introduceSlider:getCurOffsetX()
  if dir == 0 and offsetX < 0 then
    self.introduceSlider:setCurOffsetX(offsetX + offset)
  end
  if dir == 1 then
    self.introduceSlider:setCurOffsetX(offsetX - offset)
  end
  self:SynOffset()
end

function MapRuleStartSettingView:GetPlaneWidth()
  return self.introduceSliderPlane:GetWidth()
end

function MapRuleStartSettingView:GetPlaneOffset()
  return self.introduceSlider:getCurOffsetX()
end

function MapRuleStartSettingView:UpdateIntroduceNum(num1)
  self.introduceTitleText:SetText("  " .. GetS(34140) .. "         ( " .. num1 .. "/" .. self.define.MaxItem .. " )")
end

local bit = require("bit")

function MapRuleStartSettingView:TailorString(convertStr, item, width, cutWidth)
  if type(convertStr) ~= "string" then
    return convertStr
  end
  local num1 = string.byte(convertStr, i)
  local ret = ""
  local j = 1
  local curWidth = 0
  local ret_word
  local get = false
  local over = false
  
  function getString(s)
    if curWidth > cutWidth and get == false then
      get = true
      ret_word = s
    end
  end
  
  while num1 ~= nil do
    if 0 <= num1 and num1 <= 127 then
      local str = string.sub(convertStr, j, j)
      curWidth = curWidth + item:GetTextExtentWidth(str)
      getString(ret)
      if width < curWidth then
        over = true
        break
      end
      ret = ret .. str
      j = j + 1
    elseif bit.band(num1, 224) == 192 then
      local str = string.sub(convertStr, j, j + 1)
      curWidth = curWidth + item:GetTextExtentWidth(str)
      getString(ret)
      if width < curWidth then
        over = true
        break
      end
      ret = ret .. str
      j = j + 2
    elseif bit.band(num1, 240) == 224 then
      local str = string.sub(convertStr, j, j + 2)
      curWidth = curWidth + item:GetTextExtentWidth(str)
      getString(ret)
      if width < curWidth then
        over = true
        break
      end
      ret = ret .. str
      j = j + 3
    end
    num1 = string.byte(convertStr, j)
  end
  return ret_word or ret, over
end
