local DisplayBoardMainCtrl = Class("DisplayBoardMainCtrl", ClassList.UIBaseCtrl)

function DisplayBoardMainCtrl:Create(param)
  return ClassList.DisplayBoardMainCtrl.new(param)
end

function DisplayBoardMainCtrl:Init(param)
end

function DisplayBoardMainCtrl:Start()
  self.view:Start()
  if CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(false)
  end
end

function DisplayBoardMainCtrl:Refresh()
  self.super:Refresh()
  local videoSwitch = self.model:GetVideoSwitch()
  local aiqiyiSwitch = self.model:GetAiqiyiSwitch()
  local soundnetSwitch = self.model:GetSoundNet()
  self.model:UpdatBoardTypeTable(videoSwitch, aiqiyiSwitch, soundnetSwitch)
end

function DisplayBoardMainCtrl:Reset()
  self.super:Reset()
  self:UnRegisterScheduler()
end

function DisplayBoardMainCtrl:RegisterScheduler()
  if not self.view.root then
    return
  end
  local repeatTime = 16777215
  if self.model.data.schedulerKey == nil then
    self.model.data.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, self.SchedulerCb, 0.1, repeatTime, 0.1, false)
  end
end

function DisplayBoardMainCtrl:UnRegisterScheduler()
  if self.model.data.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.model.data.schedulerKey)
  end
  self.model.data.schedulerKey = nil
end

function DisplayBoardMainCtrl:SchedulerCb()
  local displayBoardMain = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  if not (displayBoardMain and displayBoardMain.ctrl and displayBoardMain.ctrl.model) or not displayBoardMain.ctrl.model.data then
    return
  end
  if not displayBoardMain.ctrl.model.data.isLongPress then
    displayBoardMain.ctrl.model.data.pressTime = 0
    return
  end
  local num = 2 ^ displayBoardMain.ctrl.model.data.pressTime
  displayBoardMain.ctrl.model.data.addedValue = displayBoardMain.ctrl.model.data.addedValue + displayBoardMain.ctrl.model.data.diffValue
  displayBoardMain.ctrl.model.data.pressTime = displayBoardMain.ctrl.model.data.pressTime + 0.1
  Log("DisplayBoardMainCtrl:SchedulerCb" .. displayBoardMain.ctrl.model.data.addedValue .. ", " .. displayBoardMain.ctrl.model.data.pressTime)
  local longPressType = displayBoardMain.ctrl.model:GetLongPressBtnType()
  if longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.NONE then
    return
  end
  if longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ALPHA_ADD then
    displayBoardMain.ctrl:AlphaAddBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ALPHA_SUB then
    displayBoardMain.ctrl:AlphaSubBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_X_ADD then
    displayBoardMain.ctrl:XPosAddBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_X_SUB then
    displayBoardMain.ctrl:XPosSubBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Y_ADD then
    displayBoardMain.ctrl:YPosAddBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Y_SUB then
    displayBoardMain.ctrl:YPosSubBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Z_ADD then
    displayBoardMain.ctrl:ZPosAddBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Z_SUB then
    displayBoardMain.ctrl:ZPosSubBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_X_ADD then
    displayBoardMain.ctrl:XRotationAddBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_X_SUB then
    displayBoardMain.ctrl:XRotationSubBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Y_ADD then
    displayBoardMain.ctrl:YRotationAddBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Y_SUB then
    displayBoardMain.ctrl:YRotationSubBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Z_ADD then
    displayBoardMain.ctrl:ZRotationAddBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Z_SUB then
    displayBoardMain.ctrl:ZRotationSubBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_WIDTH_ADD then
    displayBoardMain.ctrl:WidthSizeAddBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_WIDTH_SUB then
    displayBoardMain.ctrl:WidthSizeSubBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_HEIGHT_ADD then
    displayBoardMain.ctrl:HeightSizeAddBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  elseif longPressType == displayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_HEIGHT_SUB then
    displayBoardMain.ctrl:HeightSizeSubBtnClick(nil, nil, displayBoardMain.ctrl.model.data.addedValue)
  end
end

function DisplayBoardMainCtrl:FGUIHandleEvent(eventName)
end

function DisplayBoardMainCtrl:RefreshDisplayBoard()
  local property = self.model:GetDisplayBoardProperty()
  if not property then
    return
  end
  local boardTypeTitle = self.model:GetBoardTypeTable()
  self.view:RefreshTypeDropDownList(boardTypeTitle)
  local fillTypeTitle = self.model:GetFillTypeTable()
  self.view:RefreshFillTypeList(fillTypeTitle)
  local videoPlayTypeTitle = self.model:GetVideoPlayTypeTable()
  self.view:RefreshVideoPlayTypeList(videoPlayTypeTitle)
  local selectIndex = self.model:GetBoardTypeSelectIndexMapping(property.type, property.videoType)
  self.view:UpdateTypeDropDown(selectIndex)
  self.view:UpdateScaleType(property.scaleType)
  self.view:UpdateVideoPlayType(property.commonProperty)
  self.view:RefreshUi(property)
end

function DisplayBoardMainCtrl:OpenColorPanel(obj, context)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  local param = {
    node = obj,
    oldColorVal = {
      r = displayBoardData.colorPlateR,
      g = displayBoardData.colorPlateG,
      b = displayBoardData.colorPlateB
    },
    callBack = function(colorTab)
      self.view:UpdateBoardPlatteColor(colorTab)
      if not (type(colorTab) == "table" and colorTab.r and colorTab.g) or not colorTab.b then
        return
      end
      displayBoardData.colorPlateR = colorTab.r
      displayBoardData.colorPlateG = colorTab.g
      displayBoardData.colorPlateB = colorTab.b
      TriggerObjLibMgr:RefreshDisplayBoardByUUid(displayBoardData.uuid)
      self:UGCSave2FlatBuffer()
    end
  }
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/UIEditor"
  })
  GetInst("MiniUIManager"):OpenUI("DisplayBoardColorPanel", "miniui/miniworld/ugc_displayboard", "DisplayBoardColorPanelAutoGen", param)
end

function DisplayBoardMainCtrl:OpenAlignPanel(obj, context)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  local param = {
    node = obj,
    orderIndex = displayBoardData.alignType,
    callBack = function(idx)
      displayBoardData.alignType = idx
      TriggerObjLibMgr:RefreshDisplayBoardByUUid(displayBoardData.uuid)
      self:UGCSave2FlatBuffer()
    end
  }
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/UIEditor"
  })
  GetInst("MiniUIManager"):OpenUI("DisplayBoardAlignPanel", "miniui/miniworld/ugc_displayboard", "DisplayBoardAlignPanelAutoGen", param)
end

function DisplayBoardMainCtrl:GetPropertyBoardControlState()
  local positionContro = self.view.root:getController("position")
  if not positionContro then
    return
  end
  return positionContro:getSelectedIndex()
end

function DisplayBoardMainCtrl:SwitchPicChooseContrl(isChoosed)
  if type(isChoosed) ~= "boolean" then
    return
  end
  if not self.view.widgets or not self.view.widgets.content then
    return
  end
  local picChooseControl = self.view.widgets.content:getController("pic_choose")
  if not picChooseControl then
    return
  end
  if isChoosed then
    picChooseControl:setSelectedIndex(1)
  else
    picChooseControl:setSelectedIndex(0)
  end
end

function DisplayBoardMainCtrl:ChangeNameEditLostFocus(obj, context)
  local newName = DefMgr:filterString(obj:getText() or "\230\152\190\231\164\186\230\157\191")
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  displayBoardData.name = newName
  self.view:SetDisplayBoardName(newName)
  self:UGCSave2FlatBuffer()
  if type(self.model.data.incomingParam[3]) ~= "number" then
    return
  end
  local listIndex = self.model.data.incomingParam[3] - 1
  local oldUiList = getglobal("ToolObjLibBodyList4")
  local toolObjLibCls = GetInst("UIManager"):GetCtrl("ToolObjLib")
  if oldUiList and 0 <= listIndex and toolObjLibCls then
    oldUiList:updateCellAtIndex(listIndex)
  end
end

function DisplayBoardMainCtrl:AlphaEditLostFocus(obj, context)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  local alphaValue = tonumber(obj:getText()) or 0
  self.view:ChangeDisplayBoardAlpha(0, displayBoardData, 1, alphaValue)
  self:UGCSave2FlatBuffer()
end

function DisplayBoardMainCtrl:PosEditLostFocus(axisType, obj, context)
  if type(axisType) ~= "number" or axisType < 1 or 3 < axisType then
    return
  end
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  local posValue = tonumber(obj:getText()) or 0
  self.view:ChangeDispalyBoardPos(3, axisType, displayBoardData, nil, posValue)
  self:UGCSave2FlatBuffer()
end

function DisplayBoardMainCtrl:RotationEditLostFocus(axisType, obj, context)
  if type(axisType) ~= "number" or axisType < 1 or 3 < axisType then
    return
  end
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  local rotationValue = tonumber(obj:getText()) or 0
  self.view:ChangeDispalyBoardRotation(3, axisType, displayBoardData, nil, rotationValue)
  self:UGCSave2FlatBuffer()
end

function DisplayBoardMainCtrl:VideoEditLostFocus(obj, context)
  if not obj or not obj.getText then
    return
  end
  local videoLinkUrl = obj:getText()
  if videoLinkUrl == nil or videoLinkUrl == "" then
    return
  end
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  if string.match(videoLinkUrl, "^http[s]?://") == nil then
    videoLinkUrl = "http://" .. videoLinkUrl
    self.view:SetVideoLinkUrl(videoLinkUrl)
  end
  if not GetInst("ResourceDataManager"):IsValidUrl(videoLinkUrl, true) then
    return
  end
  displayBoardData.pathOrLink = videoLinkUrl
  if TriggerObjLibMgr and TriggerObjLibMgr.RefreshDisplayBoardByUUid then
    TriggerObjLibMgr:RefreshDisplayBoardByUUid(displayBoardData.uuid)
  end
  self:UGCSave2FlatBuffer()
end

function DisplayBoardMainCtrl:SizeEditLostFocus(wOrH, obj, context)
  if type(wOrH) ~= "number" or wOrH < 1 or 2 < wOrH then
    return
  end
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  local sizeValue = tonumber(obj:getText()) or 0
  self.view:ChangeDispalyBoardSize(3, wOrH, displayBoardData, nil, sizeValue)
  self:UGCSave2FlatBuffer()
end

function DisplayBoardMainCtrl:RootBtnClick()
  GetInst("MiniUIManager"):CloseUI("DisplayBoardColorPanelAutoGen")
end

function DisplayBoardMainCtrl:TypeDropDownClick(obj, context)
  if not obj or not obj.getSelectedIndex then
    return
  end
  local titleName = obj:getTitle()
  local boardType = self.model:TypeDropDownTitleIndexMapping(titleName)
  if boardType == nil then
    return
  end
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  local videoBoardNum = 0
  if TriggerObjLibMgr and TriggerObjLibMgr.GetVideoBoardNum then
    videoBoardNum = TriggerObjLibMgr:GetVideoBoardNum()
  end
  local isOriginalVedioType = displayBoardData.type == self.model.data.BOARDTYPE.VEDIOLOCALEX or displayBoardData.type == self.model.data.BOARDTYPE.NETVIDEO
  if not isOriginalVedioType and (boardType == self.model.data.BOARDTYPE.VEDIOLOCALEX or boardType == self.model.data.BOARDTYPE.NETVIDEO) and videoBoardNum >= DisplayBoard_GetVideoBoardMaxNum() then
    ShowGameTipsWithoutFilter(GetS(14549, videoBoardNum), 3)
    local titleIndex = self.model:GetBoardTypeSelectIndexMapping(displayBoardData.type, displayBoardData.videoType)
    local strTable = self.model:GetBoardTypeTable()
    if titleIndex >= #strTable then
      return
    end
    if type(strTable) == "table" and 0 < #strTable then
      self.view.widgets.typeDropdown:setTitle(strTable[titleIndex + 1])
    end
    return
  end
  self.view:ChangePanelByBoardType(boardType)
  local videoType = self.model.data.VIDEOTYPE.LOCAL
  if boardType == self.model.data.BOARDTYPE.AIQIYI then
    videoType = self.model.data.VIDEOTYPE.AIQIYI
  end
  local actualBoardType = boardType
  if boardType == self.model.data.BOARDTYPE.AIQIYI then
    actualBoardType = self.model.data.BOARDTYPE.VEDIO
  end
  if actualBoardType == self.model.data.BOARDTYPE.VEDIO or actualBoardType == self.model.data.BOARDTYPE.VEDIOLOCALEX then
    self.view:ClearVideoEdit()
  end
  if TriggerObjLibMgr and TriggerObjLibMgr.ChangeDisplayBoardType then
    TriggerObjLibMgr:ChangeDisplayBoardType(displayBoardData.uuid, actualBoardType, videoType)
  end
  if actualBoardType == self.model.data.BOARDTYPE.TEXTURE then
    self.view:UpdateAddPicBtnThumb(displayBoardData)
  end
  self:UGCSave2FlatBuffer()
end

function DisplayBoardMainCtrl:FillDropDownClick(obj, context)
  if not obj or not obj.getSelectedIndex then
    return
  end
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  local selectTitle = obj:getTitle()
  local fillType = self.model:GetFilltypeSelectIndexMapping(selectTitle)
  if fillType == -1 then
    return
  end
  displayBoardData.scaleType = fillType
  if TriggerObjLibMgr and TriggerObjLibMgr.RefreshDisplayBoardByUUid then
    TriggerObjLibMgr:RefreshDisplayBoardByUUid(displayBoardData.uuid)
  end
end

function DisplayBoardMainCtrl:VideoPlayTypeDropDownClick(obj, context)
  if not obj or not obj.getSelectedIndex then
    return
  end
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  local selectTitle = obj:getTitle()
  local videoPlayType = self.model:GetVideoPlayTypeSelectIndexMapping(selectTitle)
  if videoPlayType == -1 then
    return
  end
  displayBoardData.commonProperty = videoPlayType
  if TriggerObjLibMgr and TriggerObjLibMgr.RefreshDisplayBoardByUUid then
    TriggerObjLibMgr:RefreshDisplayBoardByUUid(displayBoardData.uuid)
  end
  self:UGCSave2FlatBuffer()
end

function DisplayBoardMainCtrl:AddPicClick(obj, context)
  if not UIEditorDef then
    return
  end
  local choosePicParam = {}
  choosePicParam.openType = 2
  choosePicParam.title = GetS(111904)
  choosePicParam.isDisplayBoard = true
  
  function choosePicParam.callbackSelectItem(_type, _url, b_add, resid)
    if resid == nil then
      return
    end
    local DisplayBoardMainTemp = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
    if not (DisplayBoardMainTemp and DisplayBoardMainTemp.ctrl and DisplayBoardMainTemp.ctrl.model) or not DisplayBoardMainTemp.ctrl.view then
      return
    end
    local displayBoardData = DisplayBoardMainTemp.ctrl.model:GetDisplayBoardProperty()
    if not displayBoardData then
      return
    end
    displayBoardData.pathOrLink = resid
    DisplayBoardMainTemp.ctrl.view:UpdateAddPicBtnThumb(displayBoardData)
    self:UGCSave2FlatBuffer()
  end
  
  UIEditorDef:openUI(1, choosePicParam)
  self:SwitchPicChooseContrl(true)
end

function DisplayBoardMainCtrl:AddNewUIClick(obj, context)
end

function DisplayBoardMainCtrl:UiEditBtnClick(obj, context)
end

function DisplayBoardMainCtrl:ChooseBtnClick(obj, context)
  self:OpenAlignPanel(obj)
end

function DisplayBoardMainCtrl:AlphaAddBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDisplayBoardAlpha(1, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:AlphaSubBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDisplayBoardAlpha(2, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:ColorChooseBtnClick(obj, context)
  self:OpenColorPanel(obj, context)
  context:preventDefault()
  context:stopPropagation()
end

function DisplayBoardMainCtrl:CollisionSwitchClick(obj, context)
end

function DisplayBoardMainCtrl:OrderAddBtnClick(obj, context)
end

function DisplayBoardMainCtrl:OrderSubBtnClick(obj, context)
end

function DisplayBoardMainCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
  if GetInst("MiniUIManager"):IsShown("ResourceSidebar") then
    return
  end
  if GetInst("MiniUIManager"):IsShown("SelectObj") then
    return
  end
  if not IsUIFrameShown("ToolObjLib") then
    if GetInst("UGCCommon") and GetInst("UGCCommon"):IsToolMode() then
      if TriggerObjLibMgr and TriggerObjLibMgr.getDisplayBoardMgr then
        local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
        if boardmgr and boardmgr.ShowDisplayBoardSelectView then
          boardmgr:ShowDisplayBoardSelectView()
        end
      end
      return
    end
    local param = {}
    param.useType = 1
    param.tapType = 4
    
    function param.callback(strOpType, tabIndex, iscreate)
      local toolModeFrameObj = GetInst("UIManager"):GetCtrl("ToolModeFrame")
      if not toolModeFrameObj then
        return
      end
      if strOpType and string.find(strOpType, "CreateClick") and toolModeFrameObj.ToolBtnClick then
        toolModeFrameObj:ToolBtnClick(tabIndex)
      end
      if tabIndex and tabIndex == 3 then
        if iscreate and toolModeFrameObj.ActorCreateClick then
          toolModeFrameObj:ActorCreateClick()
        elseif toolModeFrameObj.ActorSelect then
          toolModeFrameObj:ActorSelect()
        end
      end
    end
    
    GetInst("UIManager"):Open("ToolObjLib", param)
  end
end

function DisplayBoardMainCtrl:SetSelectViewVisible(visible)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  if not TriggerObjLibMgr or not TriggerObjLibMgr.getDisplayBoardMgr then
    return
  end
  local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
  if not boardmgr or not boardmgr.ShowDisplayBoardSelectView then
    return
  end
  if visible then
    boardmgr:ShowDisplayBoardSelectView(displayBoardData.uuid)
  else
    boardmgr:ShowDisplayBoardSelectView()
  end
end

function DisplayBoardMainCtrl:ChangeSideClick()
  local positionContro = self.view.root:getController("position")
  if not positionContro then
    return
  end
  if positionContro:getSelectedIndex() == 0 then
    self.view:ChangePropertyPanelSide(1)
  else
    self.view:ChangePropertyPanelSide(0)
  end
end

function DisplayBoardMainCtrl:XPosAddBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardPos(1, 1, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:XPosSubBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardPos(2, 1, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:YPosAddBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardPos(1, 2, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:YPosSubBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardPos(2, 2, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:ZPosAddBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardPos(1, 3, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:ZPosSubBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardPos(2, 3, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:XRotationAddBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardRotation(1, 1, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:XRotationSubBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardRotation(2, 1, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:YRotationAddBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardRotation(1, 2, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:YRotationSubBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardRotation(2, 2, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:ZRotationAddBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardRotation(1, 3, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:ZRotationSubBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardRotation(2, 3, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:WidthSizeAddBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardSize(1, 1, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:WidthSizeSubBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardSize(2, 1, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:HeightSizeAddBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardSize(1, 2, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:HeightSizeSubBtnClick(obj, context, diffValue)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData then
    return
  end
  self.view:ChangeDispalyBoardSize(2, 2, displayBoardData, diffValue)
end

function DisplayBoardMainCtrl:BtnLongPressTouchStart(btnType)
  self.model.data.isLongPress = true
  self.model.data.pressTime = 0
  self.model.data.addedValue = 0
  self.model.data.diffValue = 1
  self.model:SetLongPressBtnType(btnType)
  self:RegisterScheduler()
end

function DisplayBoardMainCtrl:BtnLongPressTouchEnd(btnType)
  self.model.data.isLongPress = false
  self.model.data.addedValue = 0
  self.model.data.diffValue = 0
  self.model.data.pressTime = 0
  self.model.data.longPressBtnType = self.model.data.LONGPRESSBTNTYPE.NONE
  self:UnRegisterScheduler()
  self:UGCSave2FlatBuffer()
end

function DisplayBoardMainCtrl:DeleteDisplayboardBtnClick(obj, context)
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData or not displayBoardData.name then
    return
  end
  g_developerUI:ShowMessageBox(2, nil, GetS(14528, displayBoardData.name), {
    GetS(969),
    GetS(970)
  }, self, {
    self.DeleteDisplayboardSureCb,
    self.DeleteDisplayboardCancelCb
  })
end

function DisplayBoardMainCtrl:DeleteDisplayboardSureCb()
  local displayBoardData = self.model:GetDisplayBoardProperty()
  if not displayBoardData or not displayBoardData.name then
    return
  end
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    TriggerObjLibMgr:DeleteDisplayBoard(displayBoardData.uuid)
    TriggerObjLibMgr:SaveByType(4)
    GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
    g_developerUI:HideMessageBox()
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    NotifyWorldObjCreate(0, 6)
  else
    local toolObjLibCls = GetInst("UIManager"):GetCtrl("ToolObjLib")
    if toolObjLibCls and toolObjLibCls.model and toolObjLibCls.model.LoadDisplayBoard then
      local toolObjDisplayBoardList = getglobal("ToolObjLibBodyList4")
      TriggerObjLibMgr:DeleteDisplayBoard(displayBoardData.uuid)
      toolObjLibCls.model:LoadDisplayBoard()
      if toolObjDisplayBoardList then
        toolObjDisplayBoardList:initData(442, 485, 7, 1, true)
        toolObjDisplayBoardList:scrollToBottom()
      end
      GetInst("MiniUIManager"):CloseUI("DisplayBoardMainAutoGen")
      g_developerUI:HideMessageBox()
    end
  end
end

function DisplayBoardMainCtrl:DeleteDisplayboardCancelCb()
  g_developerUI:HideMessageBox()
end

function DisplayBoardMainCtrl:UGCSave2FlatBuffer()
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    TriggerObjLibMgr:SaveByType(4)
  end
end
