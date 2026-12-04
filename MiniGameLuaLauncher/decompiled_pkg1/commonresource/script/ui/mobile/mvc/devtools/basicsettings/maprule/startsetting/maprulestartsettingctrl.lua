local MapRuleStartSettingCtrl = Class("MapRuleStartSettingCtrl", ClassList.UIBaseCtrl)

function MapRuleStartSettingCtrl:Create(param)
  return ClassList.MapRuleStartSettingCtrl.new(param)
end

function MapRuleStartSettingCtrl:Init(param)
  self.define.state = 0
  self.define.MaxItem = 4
  self.define.top = 9
  self.define.itemWidth = 238
  self.define.itemDis = 13
  self.define.state = {
    normal = 0,
    move = 1,
    delete = 2
  }
  self.define.slideWidth = 853
  self.define.slideThumb = 831
  self.mainCtrl = GetInst("UIManager"):GetCtrl("BasicSetting")
  self.define.gallery = {
    {
      {
        templateType = BasicSettingTemType.templateType.switch,
        id = 1,
        widgetName = "MapRuleStartSettingSwitch",
        name = GetS(34113),
        curState = true,
        OnInit = function(self, ctrl)
          self.curState = ctrl:getMapIntroEnable()
          self:CallBack()
        end,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setMapIntroEnable(value)
          self:CallBack()
        end,
        CallBack = function(self)
          if self.curState == false then
            getglobal("MapRuleStartSettingIntroduce"):Hide()
            getglobal("MapRuleStartSettingTitle2"):SetPoint("top", "MapRuleStartSettingPlane", "top", 0, 128)
          else
            getglobal("MapRuleStartSettingIntroduce"):Show()
            getglobal("MapRuleStartSettingTitle2"):SetPoint("top", "MapRuleStartSettingPlane", "top", 0, 406)
          end
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        id = 2,
        widgetName = "MapRuleStartSettingIntroduceEditContentBodyImageCtrl",
        name = GetS(34142)
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        id = 3,
        widgetName = "MapRuleStartSettingIntroduceEditContentBodyTextCtrl",
        name = GetS(34143)
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        id = 4,
        widgetName = "MapRuleStartSettingTitle",
        name = GetS(34112)
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        id = 5,
        widgetName = "MapRuleStartSettingTitle2",
        name = GetS(6152)
      },
      {
        templateType = BasicSettingTemType.templateType.optionChoice,
        id = 6,
        ruleId = 10,
        name = GetS(6140),
        optionIds = {
          30,
          31,
          70
        },
        optionNames = {
          GetS(6154),
          GetS(6155),
          GetS(6156)
        },
        widgetName = "MapRuleStartSettingChoice",
        curIndex = 1,
        OnInit = function(self, ctrl)
          self.curIndex = ctrl:getRuleOptionIndex(self.ruleId, self.optionIds)
        end,
        OnChanged = function(self, ctrl, selIndx)
          self.curIndex = selIndx
          ctrl:setRuleOptionIndex(self.ruleId, self.optionIds, selIndx)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.switch,
        ruleId = 38,
        id = 7,
        widgetName = "MapRuleStartSettingSwitch2",
        name = GetS(8003),
        curState = true,
        OnChanged = function(self, ctrl, value)
          self.curState = value
          ctrl:setRuleOptionVal(self.ruleId, value and 1 or 2)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        widgetName = "MapRuleStartSettingTitle3",
        name = GetS(1344),
        id = 8
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        ruleId = 42,
        optionId = 8,
        name = GetS(6140),
        minValue = 1,
        maxValue = 100,
        widgetName = "MapRuleStartSettingSlider1",
        id = 9,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        ruleId = 999,
        widgetName = "MapRuleStartSettingTitle4",
        name = GetS(6198),
        id = 10
      },
      {
        templateType = BasicSettingTemType.templateType.title,
        ruleId = 999,
        widgetName = "MapRuleStartSettingTitle5",
        name = GetS(6211),
        id = 11
      },
      {
        templateType = BasicSettingTemType.templateType.slider,
        minValue = 1,
        maxValue = 40,
        valueStep = 1,
        ruleId = 11,
        optionId = 8,
        name = GetS(6140),
        widgetName = "MapRuleStartSettingSlider2",
        id = 12,
        curValue = 0,
        OnInit = function(self, ctrl)
          self.curValue = ctrl:getRuleOptionVal(self.ruleId)
        end,
        OnChanged = function(self, ctrl, value)
          self.curValue = value
          ctrl:setRuleOptionVal(self.ruleId, self.optionId, value)
        end
      }
    }
  }
  self.define.MaxWidth = 400
  self.define.MoveState = {fail = -1, itemDown = 1}
  self.define.slideAutoMoveOffset = 4
  self.lastMapId = -1
  UITemplateBaseFuncMgr:registerFunc("MapRuleStartSettingScreenShotFrameContainerCloseBtn", function()
    getglobal("MapRuleStartSettingScreenShotFrame"):Hide()
  end)
end

function MapRuleStartSettingCtrl:OnHandleUI(type, id, curValue)
  if id == 2 or id == 3 then
    local ctrlType = id == 2 and "TextCtrl" or "ImageCtrl"
    local ctrName = "MapRuleStartSettingIntroduceEditContentBody" .. ctrlType
    self.view:SetStartSettingSwitchState(ctrName)
    return
  end
  local gallery = self.define.gallery[1]
  if id > #gallery then
    return
  end
  local content = gallery[id]
  if content and content.OnChanged then
    if content.templateType == BasicSettingTemType.templateType.switch then
      curValue = curValue == 1 and true or false
    end
    content:OnChanged(self.mainCtrl, curValue)
  end
end

function MapRuleStartSettingCtrl:HideMvcFrame(page)
  if getglobal(page):IsShown() then
    getglobal(page):Hide()
    if ClientCurGame and ClientCurGame.setOperateUI then
      ClientCurGame:setOperateUI(false)
    end
  end
end

function MapRuleStartSettingCtrl:ShowMvcFrame(page)
  if getglobal(page):IsShown() == false then
    getglobal(page):Show()
    if ClientCurGame and ClientCurGame.setOperateUI then
      ClientCurGame:setOperateUI(false)
    end
  end
end

function MapRuleStartSettingCtrl:IntroduceEditScreenShotClick()
  self:HideUIToggle()
  frames = {
    "BasicSetting",
    "MapRuleStartSetting",
    "MapRule"
  }
  self:HideMVCFrameToggle(frames, true)
  GetInst("MiniUIManager"):HideUI("DevToolsAutoGen")
  getglobal("MapRuleStartSettingScreenShotFrame"):Show()
  getglobal("MapRuleStartSettingIntroduceEdit"):Hide()
  if GetClientInfo():isMobile() then
    getglobal("UIHideFrameScreenshotBtn"):Hide()
    getglobal("UIHideFrameExitBtn"):Hide()
    if CurMainPlayer then
      CurMainPlayer:setUIHide(false)
    end
  elseif ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function MapRuleStartSettingCtrl:ScreenShotClose()
  frames = {
    "BasicSetting",
    "MapRuleStartSetting",
    "MapRule"
  }
  self:HideMVCFrameToggle(frames, false)
  GetInst("MiniUIManager"):ShowUI("DevToolsAutoGen")
  self.view:ShowEditFrame()
  self.view:SetEditScreenShot()
  self:HideUIToggle()
  self:CloseSystemFrame()
end

function MapRuleStartSettingCtrl:HideMVCFrameToggle(ui_list, doHide)
  if not ui_list then
    return
  end
  for idx = 1, #ui_list do
    if doHide then
      self:HideMvcFrame(ui_list[idx])
    else
      self:ShowMvcFrame(ui_list[idx])
    end
  end
end

function MapRuleStartSettingCtrl:HideUIToggle()
  local state = GetIWorldConfig():getGameData("hideui")
  state = state == 1 and 0 or 1
  GetIWorldConfig():setGameData("hideui", state)
  if state == 1 then
    getglobal("GameSetFrame"):Hide()
    for i = 1, #t_UIName do
      local frame = getglobal(t_UIName[i])
      if frame and frame:IsShown() then
        frame:Hide()
      end
    end
    for i = 1, #t_allFrame do
      local frame = getglobal(t_allFrame[i])
      if frame and frame:IsShown() then
        frame:Hide()
      end
    end
    self:HideDungeonUIToggle(state)
    CurMainPlayer:setUIHide(true)
    if getglobal("UIHideFrame") then
      getglobal("UIHideFrame"):Show()
    end
  elseif state == 0 then
    for i = 1, #t_UIName do
      local frame = getglobal(t_UIName[i])
      if frame then
        frame:Show()
      end
    end
    getglobal("GameSetFrame"):Hide()
    getglobal("UIHideFrame"):Hide()
    CurMainPlayer:setUIHide(false)
    self:HideDungeonUIToggle(state)
    if MapEditManager:GetIsStartEdit() then
      GetInst("MiniUIManager"):ShowUI("MapEditAutoGen")
      HideAllFrameMiniUI("MapEditAutoGen", true)
    end
  end
  if ClientMgrAppalyGameSetData then
    ClientMgrAppalyGameSetData()
  end
end

function MapRuleStartSettingCtrl:HideDungeonUIToggle(state)
  if CUR_WORLD_MAPID <= 0 then
    return
  end
  if state == 1 then
    if IsUIFrameShown("BossHpFrame") then
      getglobal("BossHpFrame"):Hide()
    end
    if IsUIFrameShown("PlotFrame") then
      getglobal("PlotFrame"):Hide()
    end
  elseif state == 0 then
  end
end

function MapRuleStartSettingCtrl:ScreenShotClickBack()
  local itemIndex = self.model:CurEditId()
  local path, imageIndex = self.model:GetFitItemIndex()
  if SnapshotForGame:saveSnapshot(imageIndex) then
    GetMusicManager():PlaySound2D("sounds/ui/button/camera.ogg", 1)
    getglobal("MapRuleStartSettingScreenShotFrame"):Hide()
    self.view:ResetSnapShotPic(imageIndex, path)
    self:CloseSystemFrame()
  end
end

function MapRuleStartSettingCtrl:ScreenShotClick()
  self.saveSnap = true
  if m_nSnapshotType then
    m_nSnapshotType = -1
  end
  self.view:HideScreenShotChildFrame()
  SnapshotForGame:requestSaveSnapshot(768, 432)
end

function MapRuleStartSettingCtrl:StartSettingEditClose()
  self.view:HideEditFrame()
end

function MapRuleStartSettingCtrl:EmptySettingClick()
  if self.model:GetState() ~= self.define.state.normal then
    return
  end
  local id = this:GetParentFrame():GetClientID()
  self.model:SetCurId(id)
  local realIdx = self.model:GetCurRealId()
  local data = self.model:GetItemDataViaId(id)
  local oldText = data.textContent
  local text = GetEditorLangShowText(oldText, LangEnum.MapRuleStartIntroducePrefix .. realIdx)
  self.view:ResetEdit(data, text)
  self.view:ShowEditFrame()
  if ShowTranslateBtn("map_rule_start_desc", WorldMgr:getWorldId()) then
    ShowTranslateTextState("map_rule_start_desc", WorldMgr:getWorldId())
  end
end

function MapRuleStartSettingCtrl:ChangeViewClick()
  if CurMainPlayer then
    local mode = CurMainPlayer:getViewMode()
    CurMainPlayer:setViewMode((mode + 1) % CurMainPlayer:getViewModeNum())
  end
end

function MapRuleStartSettingCtrl:GetItemData()
  return self.model:GetItemData()
end

function MapRuleStartSettingCtrl:IntroduceUpdate()
  if self.moveAnimation == true then
    self:UpdateAnimation()
  end
  if self.sliderAutoMove == true and self.sliderMoveDir then
    local id = self.model:CurEditId()
    local CmpId
    local move = self:GetSlideOffset(self.sliderMoveDir, self.define.slideAutoMoveOffset)
    if self.sliderMoveDir == 0 then
      self.sliderMoveOffset = self.sliderMoveOffset - move
      self.curPos = self.curPos - move
      CmpId = self.model:GetPreItemId(id)
    elseif self.sliderMoveDir == 1 then
      self.sliderMoveOffset = self.sliderMoveOffset + move
      self.curPos = self.curPos + move
      CmpId = self.model:GetNextItemId(id)
    end
    self.view:SlideAutoMove(self.sliderMoveDir, move)
    self:Animation(id, CmpId, self.sliderMoveDir, self.curPos)
    self.view:SetItemPos(id, self.curPos)
    self.view:UpdateIntroduceNum(self.model:GetItemNum())
  end
end

function MapRuleStartSettingCtrl:GetSlideOffset(dir, offset)
  local offsetX = self.view:GetPlaneOffset()
  local width = self.view:GetPlaneWidth()
  if dir == 0 and offsetX < 0 then
    if 0 < offsetX + offset then
      offset = -offsetX
    else
      return offset
    end
  end
  local right = width - self.define.slideWidth
  if dir == 1 and right > -offsetX then
    if right < -offsetX + offset then
      return right + offsetX
    else
      return offset
    end
  end
  return 0
end

function MapRuleStartSettingCtrl:UpdateAnimation()
  if self.direction == 0 then
    self.startPos = self.startPos + 95
    if self.startPos > self.endPos then
      self.startPos = self.endPos
      self.moveAnimation = false
    end
  else
    self.startPos = self.startPos - 95
    if self.startPos < self.endPos then
      self.startPos = self.endPos
      self.moveAnimation = false
    end
  end
  self.view:SetItemPos(self.moveId, self.startPos)
end

function MapRuleStartSettingCtrl:StopAnimation()
  self.view:SetItemPos(self.moveId, self.endPos)
  self.moveAnimation = false
end

function MapRuleStartSettingCtrl:EditBtClick()
  self.view:HideEditFrame()
  local data = self.view:GetData()
  local id = self.model:CurEditId()
  if self.model:CurItemIsNil() == true then
    self.model:AppendData(data)
    self.view:SliderItemEmptyHide(id)
    self.view:SetSliderItemPage(id, self.model:GetItemPage(id))
    local nextId = self.model:GetUnUseItemId()
    if nextId then
      self.view:ShowEmptyItem(nextId, self.model:GetItemNum())
    end
    self.view:UpdateIntroduceNum(self.model:GetItemNum())
  else
    self.model:SetCurData(data)
  end
  local cdata = self.model:GetCurData()
  local oldText = cdata.textContent
  local text = GetEditorLangShowText(oldText, LangEnum.MapRuleStartIntroducePrefix .. cdata.id)
  if data.textContent ~= text then
    local langDesc = self.model:GetStartIntroduceLangDesc()
    langDesc.val = ""
    text = data.textContent
  end
  self.view:SetSliderItemData(id, cdata, text)
end

function MapRuleStartSettingCtrl:SightClick()
  self.model:ToggleStateToMove()
  self.model:SaveOrigin()
  self.view:ShowAllMoveMask(self.model:GetUseItem())
  self.view:ShowTopButtons()
  self.view:HideIcon()
  self.view:SightClick()
end

function MapRuleStartSettingCtrl:TrashClick()
  self.model:ToggleStateToDelete()
  self.view:ShowAllCheckMask(self.model:GetUseItem())
  self.view:ShowTopButtons()
  self.view:HideIcon()
end

function MapRuleStartSettingCtrl:BarMaskClick()
  self.view:BarThumbDownMove(arg3)
end

function MapRuleStartSettingCtrl:BarMove()
  self.view:BarThumbMove(arg3 - arg1)
end

function MapRuleStartSettingCtrl:BarUp()
end

function MapRuleStartSettingCtrl:UnCheckBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local PreName = this:GetParentFrame():GetName()
  self.view:ShowCheckBt(PreName)
  self.model:AddDelete(id)
end

function MapRuleStartSettingCtrl:CheckBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local PreName = this:GetParentFrame():GetName()
  self.view:HideCheckBt(PreName)
  self.model:CancelDelete(id)
end

function MapRuleStartSettingCtrl:CancelBtClick()
  if self.model:GetState() == self.define.state.delete then
    self.view:HideAllCheckMask(self.model:GetUseItem())
    self.model:ClearDelete()
  elseif self.model:GetState() == self.define.state.move then
    self.view:HideAllMoveMask(self.model:GetUseItem())
    self.view:SetSliderEnable()
    self.model:Resume()
    self.view:UpdateSliderPos(self.model:GetItemOrder(), self.model:GetUnUseItemId())
  end
  local PreName = this:GetParentFrame():GetName()
  self.view:HideTopButtons()
  self.view:ShowIcon()
  self.model:ToggleStateToNormal()
end

function MapRuleStartSettingCtrl:ConfirmBtClick()
  if self.model:GetState() == self.define.state.move then
    self.view:SetSliderEnable()
    self.view:HideAllMoveMask(self.model:GetUseItem())
    self.model:UpdateToC()
  else
    self.view:HideAllCheckMask(self.model:GetUseItem())
    self.model:DeleteCheckedItem()
    self.view:HideAllEmptyItem(self.model:GetAllUnUseItem())
    self.view:UpdateSliderPos(self.model:GetItemOrder(), self.model:GetUnUseItemId())
    self.model:ClearDelete()
    self.view:UpdateIntroduceNum(self.model:GetItemNum())
  end
  self.view:HideTopButtons()
  self.view:ShowIcon()
  self.model:ToggleStateToNormal()
end

function MapRuleStartSettingCtrl:SlideMove()
  local ctrl = self
  threadpool:work(function()
    threadpool:wait(0.05)
    ctrl.view:SynOffset()
    self.view:UpdateIntroduceNum(self.model:GetItemNum())
  end)
end

function MapRuleStartSettingCtrl:SlideStop()
end

function MapRuleStartSettingCtrl:ItemDown()
  local id = this:GetParentFrame():GetClientID()
  this:GetParentFrame():SetFrameLevel(2000)
  self.model:SetCurId(id)
  self.model:BeginMove()
  self.sliderAutoMove = false
  self.sliderMoveOffset = 0
end

function MapRuleStartSettingCtrl:GetItemPos(id)
  if id <= 0 then
    return -1
  end
  local pos = self.model:GetItemPage(id)
  return self.define.top + (pos - 1) * self.define.itemWidth + (pos - 1) * self.define.itemDis
end

function MapRuleStartSettingCtrl:GetItemOldPos(id)
  local pos = self.model:GetItemOldPage(id)
  return self.define.top + (pos - 1) * self.define.itemWidth + (pos - 1) * self.define.itemDis
end

function MapRuleStartSettingCtrl:ItemMove()
  if self.model:GetMoveState() == self.define.MoveState.fail then
    return
  end
  local id = this:GetParentFrame():GetClientID()
  local curOffset = arg3 - arg1
  local itemPos = self.model:GetItemPage(id)
  local lastOffset = self.model:GetLastOffset()
  if curOffset == lastOffset then
    return
  end
  if curOffset - lastOffset > self.define.itemWidth / 2 then
    self.view:SetItemPos(id, self.endPos)
    self.model:SetMoveState(self.define.MoveState.fail)
    self.sliderAutoMove = false
    return
  end
  local CurPos = self:GetItemOldPos(id) + curOffset + self.sliderMoveOffset
  local CmpId = 0
  local direction = 0
  if curOffset < lastOffset then
    CmpId = self.model:GetPreItemId(id)
    direction = 0
  else
    CmpId = self.model:GetNextItemId(id)
    direction = 1
  end
  local onBoard, dir = self.view:IsOnBoard(CurPos)
  if onBoard then
    self.sliderAutoMove = true
    self.curPos = CurPos
    self.sliderMoveDir = dir
  else
    self.sliderAutoMove = false
    self:Animation(id, CmpId, direction, CurPos)
    self.view:SetItemPos(id, CurPos)
  end
  self.model:SetLastOffset(curOffset)
end

function MapRuleStartSettingCtrl:Animation(id, CmpId, direction, CurPos)
  local startPos = self:GetItemPos(CmpId)
  local endPos = self:GetItemPos(id)
  if 1 <= CmpId and (direction == 0 and CurPos < startPos + self.define.itemWidth / 2 or direction == 1 and CurPos > startPos - self.define.itemWidth / 2) then
    if self.moveAnimation == true then
      self:StopAnimation()
    end
    self.model:ItemTransposition(id, CmpId)
    self.moveAnimation = true
    self.startPos = startPos
    self.endPos = endPos
    self.moveId = CmpId
    self.direction = direction
    self.view:SetSliderItemPage(id, self.model:GetItemPage(id))
    self.view:SetSliderItemPage(CmpId, self.model:GetItemPage(CmpId))
  end
end

function MapRuleStartSettingCtrl:ItemMoveUp()
  if self.model:GetMoveState() == self.define.MoveState.fail then
    return
  end
  this:GetParentFrame():SetFrameLevel(950)
  local id = self.model:CurEditId()
  self.sliderAutoMove = false
  self.view:UpdateSliderPos(self.model:GetItemOrder(), self.model:GetUnUseItemId())
  self.model:SaveOrder()
  self.model:SetMoveState(self.define.MoveState.fail)
end

function MapRuleStartSettingCtrl:SlideEditOnFocusGained()
  getglobal("MapRuleStartSettingIntroduceEditContentBodyDescSlideEditTip"):Hide()
end

function MapRuleStartSettingCtrl:SlideEditOnFocusLost()
end

function MapRuleStartSettingCtrl:ScreenShotUpdate()
  if self.saveSnap == true and SnapshotForGame:isSnapshotFinished() then
    self.view:ShowScreenShotChildFrame()
    self.saveSnap = false
    self:ScreenShotClickBack()
  end
end

function MapRuleStartSettingCtrl:CloseSystemFrame()
  if IsUIFrameShown("CreateBackpackFrame") then
    getglobal("CreateBackpackFrame"):Hide()
  end
  if IsUIFrameShown("MapFrame") then
    getglobal("MapFrame"):Hide()
    if getkv("Sleep_Notice_Frame_Show") then
      getglobal("SleepNoticeFrame"):Show()
      setkv("Sleep_Notice_Frame_Show", false)
    end
  end
end

function MapRuleStartSettingCtrl:Start()
end

function MapRuleStartSettingCtrl:Refresh()
  self.view:SetSliderDisable()
  local mapId = CurWorld:getOWID()
  self.view:Refresh()
  local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
  if devCtrl then
    devCtrl:SetMusicBtnName()
  end
  if mapId == self.lastMapId then
  end
  self.lastMapId = mapId
  self.model:ResetData()
  self.view:InitSlider(self.model:GetItemData(), self:SelectLangContext(self.model:GetItemData()))
  self.view:UpdateIntroduceNum(self.model:GetItemNum())
end

function MapRuleStartSettingCtrl:SelectLangContext(datas)
  local langTable = {}
  for key, value in pairs(datas) do
    local oldText = value.textContent
    local text = GetEditorLangShowText(oldText, LangEnum.MapRuleStartIntroducePrefix .. value.id)
    langTable[key] = text
  end
  return langTable
end

function MapRuleStartSettingCtrl:Reset()
  if self.model:GetState() ~= self.define.state.normal then
    self:CancelBtClick()
  end
end

function MapRuleStartSettingCtrl:MusicBtnClicked()
  local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
  if devCtrl then
    devCtrl:ShowOptionMusic()
  end
end

function MapRuleStartSettingCtrl:IntroduceLeftBtnClicked()
  self.view:SlideAutoMove(0, self.define.itemWidth)
end

function MapRuleStartSettingCtrl:IntroduceRightBtnClicked()
  self.view:SlideAutoMove(1, self.define.itemWidth)
end
