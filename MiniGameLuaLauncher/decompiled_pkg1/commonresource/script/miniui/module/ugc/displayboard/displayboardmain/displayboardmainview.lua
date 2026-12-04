local DisplayBoardMainView = Class("DisplayBoardMainView", ClassList.UIBaseView)

function DisplayBoardMainView:Create(param)
  return ClassList.DisplayBoardMainView.new(param)
end

function DisplayBoardMainView:Init(param)
end

function DisplayBoardMainView:Start()
  self.root:makeFullScreen()
  self:InitUi()
  self:MultipleLanguage()
  self:RegisterListener()
end

function DisplayBoardMainView:InitUi()
  self.root:SetFrameLevel(6)
  self.root:setClickPass(true)
  self.widgets.propertyPanel = self.root:getChild("propertyPanel")
  self.widgets.propertyPanel:setClickPass(false)
  self.widgets.alignPanel = self.root:getChild("alignPanel")
  self.widgets.content = self.widgets.propertyPanel:getChild("content")
  self.widgets.nameEdit = self.widgets.content:getChildByPath("nameEdit.n1")
  self.widgets.alphaEditTxt = self.widgets.content:getChildByPath("alphaEditTxt.n1")
  self.widgets.videoEditTxt = self.widgets.content:getChildByPath("videoLinkEditTxt.n1")
  self.widgets.typeDropdown = self.widgets.content:getChild("typeDropdown")
  self.widgets.fillDropdown = self.widgets.content:getChild("fillDropdown")
  self.widgets.videoPlayTypeDropdown = self.widgets.content:getChild("videoPlayType")
  self.widgets.xPosEditTxt = self.widgets.content:getChildByPath("xPosEditTxt.n1")
  self.widgets.yPosEditTxt = self.widgets.content:getChildByPath("yPosEditTxt.n1")
  self.widgets.zPosEditTxt = self.widgets.content:getChildByPath("zPosEditTxt.n1")
  self.widgets.xRotationEditTxt = self.widgets.content:getChildByPath("xRotationEditTxt.n1")
  self.widgets.yRotationEditTxt = self.widgets.content:getChildByPath("yRotationEditTxt.n1")
  self.widgets.zRotationEditTxt = self.widgets.content:getChildByPath("zRotationEditTxt.n1")
  self.widgets.widthTxt = self.widgets.content:getChildByPath("widthTxt.n1")
  self.widgets.heightTxt = self.widgets.content:getChildByPath("heightTxt.n1")
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setSize(60, 60)
  end
end

function DisplayBoardMainView:ClearVideoEdit()
  if not self.widgets.videoEditTxt then
    return
  end
  self.widgets.videoEditTxt:setText("")
end

function DisplayBoardMainView:SetVideoLinkUrl(url)
  if not url then
    return
  end
  if not self.widgets.videoEditTxt then
    return
  end
  if string.match(url, "^http[s]?://") == nil then
    return
  end
  self.widgets.videoEditTxt:setText(url)
end

function DisplayBoardMainView:MultipleLanguage()
  local title = self.widgets.propertyPanel:getChild("title")
  if title then
    title:setText(GetS(14539))
  end
  local propertySetTxt = self.widgets.content:getChild("propertySetTxt")
  if propertySetTxt then
    propertySetTxt:setText(GetS(111901))
  end
  local nameTxt = self.widgets.content:getChild("nameTxt")
  if nameTxt then
    nameTxt:setText(GetS(111902))
  end
  local typeTxt = self.widgets.content:getChild("typeTxt")
  if typeTxt then
    typeTxt:setText(GetS(111903))
  end
  local choosePicTxt = self.widgets.content:getChild("choosePicTxt")
  if choosePicTxt then
    choosePicTxt:setText(GetS(111904))
  end
  local videoPlayTypeTxt = self.widgets.content:getChild("videoPlayTypeTxt")
  if videoPlayTypeTxt then
    videoPlayTypeTxt:setText(GetS(14555))
  end
  local fillTypeTxt = self.widgets.content:getChild("fillTypeTxt")
  if fillTypeTxt then
    fillTypeTxt:setText(GetS(111907))
  end
  local alignTypeTxt = self.widgets.content:getChild("alignTypeTxt")
  if alignTypeTxt then
    alignTypeTxt:setText(GetS(111908))
  end
  local platteSetTxt = self.widgets.content:getChild("platteSetTxt")
  if platteSetTxt then
    platteSetTxt:setText(GetS(111909))
  end
  local alphaTxt = self.widgets.content:getChild("alphaTxt")
  if alphaTxt then
    alphaTxt:setText(GetS(111910))
  end
  local colorTxt = self.widgets.content:getChild("colorTxt")
  if colorTxt then
    colorTxt:setText(GetS(111911))
  end
  local collisionSwitchTxt = self.widgets.content:getChild("collisionSwitchTxt")
  if collisionSwitchTxt then
    collisionSwitchTxt:setText(GetS(111912))
  end
  local videoLinkTxt = self.widgets.content:getChild("videoLinkTxt")
  if videoLinkTxt then
    videoLinkTxt:setText(GetS(111934))
  end
  local centerPosTxt = self.widgets.content:getChild("centerPosTxt")
  if centerPosTxt then
    centerPosTxt:setText(GetS(111922))
  end
  local xPosTxt = self.widgets.content:getChild("xPosTxt")
  if xPosTxt then
    xPosTxt:setText(GetS(111923))
  end
  local yPosTxt = self.widgets.content:getChild("yPosTxt")
  if yPosTxt then
    yPosTxt:setText(GetS(111924))
  end
  local zPosTxt = self.widgets.content:getChild("zPosTxt")
  if zPosTxt then
    zPosTxt:setText(GetS(111925))
  end
  local rotationTxt = self.widgets.content:getChild("rotationTxt")
  if rotationTxt then
    rotationTxt:setText(GetS(111926))
  end
  local xRotationTxt = self.widgets.content:getChild("xRotationTxt")
  if xRotationTxt then
    xRotationTxt:setText(GetS(111927))
  end
  local yRotationTxt = self.widgets.content:getChild("yRotationTxt")
  if yRotationTxt then
    yRotationTxt:setText(GetS(111928))
  end
  local zRotationTxt = self.widgets.content:getChild("zRotationTxt")
  if zRotationTxt then
    zRotationTxt:setText(GetS(111929))
  end
  local boardSizeTxt = self.widgets.content:getChild("boardSizeTxt")
  if boardSizeTxt then
    boardSizeTxt:setText(GetS(111931))
  end
  local widthTitle = self.widgets.content:getChild("widthTitle")
  if widthTitle then
    widthTitle:setText(GetS(111932))
  end
  local heightTitle = self.widgets.content:getChild("heightTitle")
  if heightTitle then
    heightTitle:setText(GetS(111933))
  end
  local deleteTitle = self.widgets.deleteDisplayboardBtn:getChild("title")
  if deleteTitle then
    deleteTitle:setText(GetS(4002))
  end
  local addPicTxt = self.widgets.addPic:getChild("title")
  if addPicTxt then
    addPicTxt:setText(GetS(111936))
  end
end

function DisplayBoardMainView:RefreshUi(propertyData)
  if not propertyData then
    return
  end
  self:SetDisplayBoardName(propertyData.name)
  self.widgets.nameEdit:setMaxLength(7)
  if self.widgets.alphaEditTxt then
    local alphaPercent = math.floor(propertyData.alphaPlate / 255 * 100 + 0.5)
    self.widgets.alphaEditTxt:setText(alphaPercent)
  end
  if self.widgets.xPosEditTxt then
    self.widgets.xPosEditTxt:setText(string.format("%.2f", propertyData.centerPosX / 100))
  end
  if self.widgets.yPosEditTxt then
    self.widgets.yPosEditTxt:setText(string.format("%.2f", propertyData.centerPosY / 100))
  end
  if self.widgets.zPosEditTxt then
    self.widgets.zPosEditTxt:setText(string.format("%.2f", propertyData.centerPosZ / 100))
  end
  if self.widgets.xRotationEditTxt then
    self.widgets.xRotationEditTxt:setText(string.format("%.2f", propertyData.rotationX))
  end
  if self.widgets.yRotationEditTxt then
    self.widgets.yRotationEditTxt:setText(string.format("%.2f", propertyData.rotationY))
  end
  if self.widgets.zRotationEditTxt then
    self.widgets.zRotationEditTxt:setText(string.format("%.2f", propertyData.rotationZ))
  end
  if self.widgets.widthTxt then
    self.widgets.widthTxt:setText(string.format("%.2f", propertyData.width / 100))
  end
  if self.widgets.heightTxt then
    self.widgets.heightTxt:setText(string.format("%.2f", propertyData.height / 100))
  end
  if self.widgets.videoEditTxt then
    self.widgets.videoEditTxt:setText(propertyData.pathOrLink)
  end
  local typeDropDown = self.widgets.typeDropdown:getDropdown()
  if typeDropDown then
    typeDropDown:SetFrameLevel(8)
  end
  local typeFillDropDown = self.widgets.fillDropdown:getDropdown()
  if typeFillDropDown then
    typeFillDropDown:SetFrameLevel(8)
  end
  local videoPlayTypeDropDown = self.widgets.videoPlayTypeDropdown:getDropdown()
  if videoPlayTypeDropDown then
    videoPlayTypeDropDown:SetFrameLevel(8)
  end
  self:UpdateBoardPlatteColor({
    r = propertyData.colorPlateR,
    g = propertyData.colorPlateG,
    b = propertyData.colorPlateB
  })
  self:UpdateAddPicBtnThumb(propertyData)
  local DisplayBoardMain = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  local titleName = self.widgets.typeDropdown:getTitle()
  local boardType = DisplayBoardMain.ctrl.model:TypeDropDownTitleIndexMapping(titleName)
  if boardType ~= nil then
    self:ChangePanelByBoardType(boardType)
  end
end

function DisplayBoardMainView:ChangePanelByBoardType(type)
  if not self.widgets.content then
    return
  end
  local typeControl = self.widgets.content:getController("type_control")
  if not typeControl then
    return
  end
  local DisplayBoardMain = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  if not (DisplayBoardMain and DisplayBoardMain.ctrl) or not DisplayBoardMain.ctrl.model then
    return
  end
  local boardEnum = DisplayBoardMain.ctrl.model.data.BOARDTYPE
  if type == boardEnum.TEXTURE then
    typeControl:setSelectedIndex(0)
  elseif type == boardEnum.VEDIO then
    typeControl:setSelectedIndex(1)
  elseif type == boardEnum.AIQIYI then
    typeControl:setSelectedIndex(3)
  elseif type == boardEnum.VEDIOEX then
    typeControl:setSelectedIndex(1)
  elseif type == boardEnum.VEDIOLOCALEX then
    typeControl:setSelectedIndex(1)
  elseif type == boardEnum.NETVIDEO then
    typeControl:setSelectedIndex(1)
  else
    typeControl:setSelectedIndex(2)
  end
end

function DisplayBoardMainView:UpdateTypeDropDown(selectIndex)
  if type(selectIndex) ~= "number" then
    return
  end
  if not self.widgets.typeDropdown then
    return
  end
  self.widgets.typeDropdown:setSelectedIndex(selectIndex)
end

function DisplayBoardMainView:RefreshFillTypeList(titleList)
  if not self.widgets.fillDropdown.setItems or not self.widgets.fillDropdown.refresh then
    return
  end
  if type(titleList) ~= "table" then
    return
  end
  self.widgets.fillDropdown:setItems(titleList)
  self.widgets.fillDropdown:refresh()
end

function DisplayBoardMainView:RefreshVideoPlayTypeList(titleList)
  if not self.widgets.videoPlayTypeDropdown.setItems or not self.widgets.videoPlayTypeDropdown.refresh then
    return
  end
  if type(titleList) ~= "table" then
    return
  end
  self.widgets.videoPlayTypeDropdown:setItems(titleList)
  self.widgets.videoPlayTypeDropdown:refresh()
end

function DisplayBoardMainView:RefreshTypeDropDownList(titleList)
  if not self.widgets.typeDropdown.setItems or not self.widgets.typeDropdown.refresh then
    return
  end
  if type(titleList) ~= "table" then
    return
  end
  self.widgets.typeDropdown:setItems(titleList)
  self.widgets.typeDropdown:refresh()
end

function DisplayBoardMainView:SetChoosePicName(name)
  if name == nil then
    return
  end
  if not self.root then
    return
  end
  local picName = self.root:getChildByPath("propertyPanel.content.m2_addPic.title")
  if not picName then
    return
  end
  picName:setText(name)
end

function DisplayBoardMainView:SetDisplayBoardName(name)
  if name == nil then
    return
  end
  if not self.widgets.nameEdit then
    return
  end
  self.widgets.nameEdit:setText(name)
end

function DisplayBoardMainView:UpdateBoardPlatteColor(colorValue)
  if not (type(colorValue) == "table" and colorValue.r and colorValue.g) or not colorValue.b then
    return
  end
  if not self.widgets.colorChooseBtn then
    return
  end
  local colorGraphic = self.widgets.colorChooseBtn:getChild("color")
  if not colorGraphic then
    return
  end
  colorGraphic:setColor(colorValue)
end

function DisplayBoardMainView:UpdateScaleType(scaleType)
  if type(scaleType) ~= "number" then
    return
  end
  if scaleType < 1 or 4 < scaleType then
    return
  end
  if not self.widgets.fillDropdown then
    return
  end
  self.widgets.fillDropdown:setSelectedIndex(scaleType - 1)
end

function DisplayBoardMainView:UpdateVideoPlayType(videoPlayType)
  if type(videoPlayType) ~= "number" then
    return
  end
  if videoPlayType == 0 then
    videoPlayType = 1
  end
  if videoPlayType < 1 or 2 < videoPlayType then
    return
  end
  if not self.widgets.videoPlayTypeDropdown then
    return
  end
  self.widgets.videoPlayTypeDropdown:setSelectedIndex(videoPlayType - 1)
end

function DisplayBoardMainView:ChangeDisplayBoardAlpha(changeType, propertyData, diffValue, alphaValueTemp)
  if not propertyData or propertyData.alphaPlate == nil or not self.widgets.alphaEditTxt then
    return
  end
  if diffValue == nil or type(diffValue) ~= "number" then
    diffValue = 1
  end
  local alphaValue = propertyData.alphaPlate
  local showAlphaValue = tonumber(self.widgets.alphaEditTxt:getText())
  local alphaByPercent = alphaValue / 255 * 100
  if showAlphaValue == nil then
    showAlphaValue = math.floor(alphaByPercent)
  end
  if changeType == 1 then
    showAlphaValue = showAlphaValue + diffValue
  elseif changeType == 2 then
    showAlphaValue = showAlphaValue - diffValue
  else
    alphaValueTemp = alphaValueTemp or 0
    if type(alphaValueTemp) ~= "number" then
      alphaValueTemp = 0
    end
    showAlphaValue = alphaValueTemp
  end
  if 100 < showAlphaValue then
    showAlphaValue = 100
  elseif showAlphaValue < 0 then
    showAlphaValue = 0
  end
  alphaValue = math.floor(showAlphaValue / 100 * 255)
  propertyData.alphaPlate = alphaValue
  self.widgets.alphaEditTxt:setText(showAlphaValue)
  if TriggerObjLibMgr and TriggerObjLibMgr.RefreshDisplayBoardByUUid then
    TriggerObjLibMgr:RefreshDisplayBoardByUUid(propertyData.uuid)
  end
end

function DisplayBoardMainView:ChangeDispalyBoardPos(changeType, axisType, propertyData, diffValue, valueTemp)
  if not propertyData or propertyData.centerPosX == nil or propertyData.centerPosY == nil or propertyData.centerPosZ == nil then
    return
  end
  if diffValue == nil or type(diffValue) ~= "number" then
    diffValue = 1
  end
  if type(axisType) ~= "number" or axisType < 1 or 3 < axisType then
    return
  end
  local changeValue
  if axisType == 1 then
    changeValue = propertyData.centerPosX
  elseif axisType == 2 then
    changeValue = propertyData.centerPosY
  else
    changeValue = propertyData.centerPosZ
  end
  if changeType == 1 then
    changeValue = changeValue + diffValue
  elseif changeType == 2 then
    changeValue = changeValue - diffValue
  else
    valueTemp = valueTemp or 0
    if type(valueTemp) ~= "number" then
      valueTemp = 0
    end
    changeValue = valueTemp * 100
  end
  if axisType == 1 then
    local offsetX = changeValue - propertyData.centerPosX
    propertyData.centerPosX = changeValue
    if self.widgets.xPosEditTxt then
      self.widgets.xPosEditTxt:setText(string.format("%.2f", changeValue / 100))
    end
    if changeType == 1 then
      propertyData.startPosX = propertyData.startPosX + diffValue
      propertyData.endPosX = propertyData.endPosX + diffValue
    elseif changeType == 2 then
      propertyData.startPosX = propertyData.startPosX - diffValue
      propertyData.endPosX = propertyData.endPosX - diffValue
    else
      propertyData.startPosX = propertyData.startPosX + offsetX
      propertyData.endPosX = propertyData.endPosX + offsetX
    end
  elseif axisType == 2 then
    local offsetY = changeValue - propertyData.centerPosY
    propertyData.centerPosY = changeValue
    if self.widgets.yPosEditTxt then
      self.widgets.yPosEditTxt:setText(string.format("%.2f", changeValue / 100))
    end
    if changeType == 1 then
      propertyData.startPosY = propertyData.startPosY + diffValue
      propertyData.endPosY = propertyData.endPosY + diffValue
    elseif changeType == 2 then
      propertyData.startPosY = propertyData.startPosY - diffValue
      propertyData.endPosY = propertyData.endPosY - diffValue
    else
      propertyData.startPosY = propertyData.startPosY + offsetY
      propertyData.endPosY = propertyData.endPosY + offsetY
    end
  else
    local offsetZ = changeValue - propertyData.centerPosZ
    propertyData.centerPosZ = changeValue
    if self.widgets.zPosEditTxt then
      self.widgets.zPosEditTxt:setText(string.format("%.2f", changeValue / 100))
    end
    if changeType == 1 then
      propertyData.startPosZ = propertyData.startPosZ + diffValue
      propertyData.endPosZ = propertyData.endPosZ + diffValue
    elseif changeType == 2 then
      propertyData.startPosZ = propertyData.startPosZ - diffValue
      propertyData.endPosZ = propertyData.endPosZ - diffValue
    else
      propertyData.startPosZ = propertyData.startPosZ + offsetZ
      propertyData.endPosZ = propertyData.endPosZ + offsetZ
    end
  end
  if TriggerObjLibMgr and TriggerObjLibMgr.RefreshDisplayBoardByUUid then
    TriggerObjLibMgr:RefreshDisplayBoardByUUid(propertyData.uuid)
  end
  self:RefreshSelectDisplayBoard()
end

function DisplayBoardMainView:ChangeDispalyBoardSize(changeType, wOrH, propertyData, diffValue, valueTemp)
  if not propertyData or propertyData.width == nil or propertyData.height == nil then
    return
  end
  if diffValue == nil or type(diffValue) ~= "number" then
    diffValue = 1
  end
  if type(wOrH) ~= "number" or wOrH < 1 or 2 < wOrH then
    return
  end
  local changeValue
  if wOrH == 1 then
    changeValue = propertyData.width
  else
    changeValue = propertyData.height
  end
  if changeType == 1 then
    changeValue = changeValue + diffValue
  elseif changeType == 2 then
    changeValue = changeValue - diffValue
  else
    valueTemp = valueTemp or 0
    if type(valueTemp) ~= "number" then
      valueTemp = 0
    end
    changeValue = valueTemp * 100
  end
  if changeValue < 0 then
    changeValue = 0
  end
  if 6400 < changeValue then
    changeValue = 6400
  end
  if wOrH == 1 then
    propertyData.width = changeValue
    if self.widgets.widthTxt then
      self.widgets.widthTxt:setText(string.format("%.2f", changeValue / 100))
    end
  else
    propertyData.height = changeValue
    if self.widgets.heightTxt then
      self.widgets.heightTxt:setText(string.format("%.2f", changeValue / 100))
    end
  end
  local toolObjLib = GetInst("UIManager"):GetCtrl("ToolObjLib")
  if toolObjLib ~= nil and toolObjLib.UpdateDisplayBoardSizeIndicator ~= nil then
    toolObjLib:UpdateDisplayBoardSizeIndicator(propertyData.width, propertyData.height)
  end
  if TriggerObjLibMgr and TriggerObjLibMgr.RefreshDisplayBoardByUUid then
    TriggerObjLibMgr:RefreshDisplayBoardByUUid(propertyData.uuid)
  end
  self:RefreshSelectDisplayBoard()
end

function DisplayBoardMainView:UpdateAddPicBtnThumb(displayBoardData)
  if not displayBoardData or displayBoardData.pathOrLink == nil then
    return
  end
  local picLoader = self.root:getChildByPath("propertyPanel.content.m2_addPic.select")
  if not picLoader then
    return
  end
  if displayBoardData.pathOrLink == 0 or displayBoardData.pathOrLink == "" or 0 >= displayBoardData.uuid then
    picLoader:setVisible(false)
    self:SetChoosePicName(GetS(111936))
    return
  end
  picLoader:setVisible(true)
  local picName = GetInst("UIEditorPicSelectorMgr"):getNameByInternalId(displayBoardData.pathOrLink)
  self:SetChoosePicName(picName)
  GetInst("UIEditorPicSelectorMgr"):setCellIconById(displayBoardData.pathOrLink, picLoader)
  if TriggerObjLibMgr and TriggerObjLibMgr.RefreshDisplayBoardByUUid then
    TriggerObjLibMgr:RefreshDisplayBoardByUUid(displayBoardData.uuid)
  end
end

function DisplayBoardMainView:ChangeDispalyBoardRotation(changeType, axisType, propertyData, diffValue, valueTemp)
  if not propertyData or propertyData.rotationX == nil or propertyData.rotationY == nil or propertyData.rotationZ == nil then
    return
  end
  if diffValue == nil or type(diffValue) ~= "number" then
    diffValue = 1
  end
  if type(axisType) ~= "number" or axisType < 1 or 3 < axisType then
    return
  end
  local changeValue
  if axisType == 1 then
    changeValue = propertyData.rotationX
  elseif axisType == 2 then
    changeValue = propertyData.rotationY
  else
    changeValue = propertyData.rotationZ
  end
  if changeType == 1 then
    changeValue = changeValue + diffValue
  elseif changeType == 2 then
    changeValue = changeValue - diffValue
  else
    valueTemp = valueTemp or 0
    if type(valueTemp) ~= "number" then
      valueTemp = 0
    end
    changeValue = valueTemp
  end
  local angleToNormal = math.abs(changeValue) % 360
  if changeValue < 0 then
    angleToNormal = -angleToNormal
  end
  changeValue = angleToNormal
  if axisType == 1 then
    propertyData.rotationX = changeValue
    if self.widgets.xRotationEditTxt then
      self.widgets.xRotationEditTxt:setText(changeValue)
    end
  elseif axisType == 2 then
    propertyData.rotationY = changeValue
    if self.widgets.yRotationEditTxt then
      self.widgets.yRotationEditTxt:setText(changeValue)
    end
  else
    propertyData.rotationZ = changeValue
    if self.widgets.zRotationEditTxt then
      self.widgets.zRotationEditTxt:setText(changeValue)
    end
  end
  if TriggerObjLibMgr and TriggerObjLibMgr.RefreshDisplayBoardByUUid then
    TriggerObjLibMgr:RefreshDisplayBoardByUUid(propertyData.uuid)
  end
  self:RefreshSelectDisplayBoard()
end

function DisplayBoardMainView:ChangePropertyPanelSide(whichSide)
  local positionContro = self.root:getController("position")
  if not positionContro then
    return
  end
  if type(whichSide) ~= "number" or whichSide ~= 0 and whichSide ~= 1 then
    return
  end
  self.widgets.propertyPanel:removeRelation(self.root, Left_Left_RelationType)
  self.widgets.propertyPanel:removeRelation(self.root, Right_Right_RelationType)
  positionContro:setSelectedIndex(whichSide)
  local offsetX = 5
  local rootWidth = self.root:getWidth()
  if whichSide == 0 then
    self.widgets.propertyPanel:setX(rootWidth - self.widgets.propertyPanel:getWidth() - offsetX)
    self.widgets.propertyPanel:addRelation(self.root, Right_Right_RelationType)
  else
    self.widgets.propertyPanel:setX(offsetX)
    self.widgets.propertyPanel:addRelation(self.root, Left_Left_RelationType)
  end
end

function DisplayBoardMainView:RegisterListener()
  local DisplayBoardMain = GetInst("MiniUIManager"):GetUI("DisplayBoardMainAutoGen")
  if not DisplayBoardMain or not DisplayBoardMain.ctrl then
    return
  end
  self.rootKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_Click, function(obj, context)
    if DisplayBoardMain and DisplayBoardMain.ctrl then
      DisplayBoardMain.ctrl:RootBtnClick()
    end
  end)
  if self.widgets.propertyPanel then
    self.propertyPanelKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.propertyPanel, UIEventType_Click, function(obj, context)
      context:preventDefault()
      context:stopPropagation()
    end)
  end
  if self.widgets.typeDropdown then
    self.typeDropDownKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeDropdown, UIEventType_Changed, function(obj, context)
      if DisplayBoardMain and DisplayBoardMain.ctrl then
        DisplayBoardMain.ctrl:TypeDropDownClick(obj, context)
      end
    end)
  end
  if self.widgets.fillDropdown then
    self.fillDropDownKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.fillDropdown, UIEventType_Changed, function(obj, context)
      if DisplayBoardMain and DisplayBoardMain.ctrl then
        DisplayBoardMain.ctrl:FillDropDownClick(obj, context)
      end
    end)
  end
  if self.widgets.videoPlayTypeDropdown then
    self.videoPlayTypeDropDownKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.videoPlayTypeDropdown, UIEventType_Changed, function(obj, context)
      if DisplayBoardMain and DisplayBoardMain.ctrl then
        DisplayBoardMain.ctrl:VideoPlayTypeDropDownClick(obj, context)
      end
    end)
  end
  if self.widgets.nameEdit then
    self.nameEditKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.nameEdit, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:ChangeNameEditLostFocus(obj, context)
    end)
  end
  if self.widgets.alphaEditTxt then
    self.alphaEditTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.alphaEditTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:AlphaEditLostFocus(obj, context)
    end)
  end
  if self.widgets.videoEditTxt then
    self.videoEditTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.videoEditTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:VideoEditLostFocus(obj, context)
    end)
  end
  if self.widgets.xPosEditTxt then
    self.xPosEditTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xPosEditTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:PosEditLostFocus(1, obj, context)
    end)
  end
  if self.widgets.yPosEditTxt then
    self.yPosEditTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yPosEditTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:PosEditLostFocus(2, obj, context)
    end)
  end
  if self.widgets.zPosEditTxt then
    self.zPosEditTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zPosEditTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:PosEditLostFocus(3, obj, context)
    end)
  end
  if self.widgets.xRotationEditTxt then
    self.xRotationEditTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xRotationEditTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:RotationEditLostFocus(1, obj, context)
    end)
  end
  if self.widgets.yRotationEditTxt then
    self.yRotationEditTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yRotationEditTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:RotationEditLostFocus(2, obj, context)
    end)
  end
  if self.widgets.zRotationEditTxt then
    self.zRotationEditTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zRotationEditTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:RotationEditLostFocus(3, obj, context)
    end)
  end
  if self.widgets.widthTxt then
    self.widthTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.widthTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:SizeEditLostFocus(1, obj, context)
    end)
  end
  if self.widgets.heightTxt then
    self.heightTxtKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.heightTxt, UIEventType_LostFocus, function(obj, context)
      DisplayBoardMain.ctrl:SizeEditLostFocus(2, obj, context)
    end)
  end
  if self.widgets.alphaAddBtn then
    self.alphaAddBtnTouchStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.alphaAddBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ALPHA_ADD)
    end)
    self.alphaAddBtnTouchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.alphaAddBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ALPHA_ADD)
    end)
  end
  if self.widgets.alphaSubBtn then
    self.alphaSubBtnTouchStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.alphaSubBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ALPHA_SUB)
    end)
    self.alphaSubBtnTouchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.alphaSubBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ALPHA_SUB)
    end)
  end
  if self.widgets.xPosAddBtn then
    self.xPosAddBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xPosAddBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_X_ADD)
    end)
    self.xPosAddBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xPosAddBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_X_ADD)
    end)
  end
  if self.widgets.xPosSubBtn then
    self.xPosSubBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xPosSubBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_X_SUB)
    end)
    self.xPosSubBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xPosSubBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_X_SUB)
    end)
  end
  if self.widgets.yPosAddBtn then
    self.yPosAddBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yPosAddBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Y_ADD)
    end)
    self.yPosAddBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yPosAddBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Y_ADD)
    end)
  end
  if self.widgets.yPosSubBtn then
    self.yPosSubBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yPosSubBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Y_SUB)
    end)
    self.yPosSubBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yPosSubBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Y_SUB)
    end)
  end
  if self.widgets.zPosAddBtn then
    self.zPosAddBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zPosAddBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Z_ADD)
    end)
    self.zPosAddBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zPosAddBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Z_ADD)
    end)
  end
  if self.widgets.zPosSubBtn then
    self.zPosSubBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zPosSubBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Z_SUB)
    end)
    self.zPosSubBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zPosSubBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.POS_Z_SUB)
    end)
  end
  if self.widgets.xRotationAddBtn then
    self.xRotationAddBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xRotationAddBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_X_ADD)
    end)
    self.xRotationAddBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xRotationAddBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_X_ADD)
    end)
  end
  if self.widgets.xRotationSubBtn then
    self.xRotationSubBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xRotationSubBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_X_SUB)
    end)
    self.xRotationSubBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.xRotationSubBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_X_SUB)
    end)
  end
  if self.widgets.yRotationAddBtn then
    self.yRotationAddBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yRotationAddBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Y_ADD)
    end)
    self.yRotationAddBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yRotationAddBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Y_ADD)
    end)
  end
  if self.widgets.yRotationSubBtn then
    self.yRotationSubBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yRotationSubBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Y_SUB)
    end)
    self.yRotationSubBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.yRotationSubBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Y_SUB)
    end)
  end
  if self.widgets.zRotationAddBtn then
    self.zRotationAddBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zRotationAddBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Z_ADD)
    end)
    self.zRotationAddBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zRotationAddBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Z_ADD)
    end)
  end
  if self.widgets.zRotationSubBtn then
    self.zRotationSubBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zRotationSubBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Z_SUB)
    end)
    self.zRotationSubBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.zRotationSubBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.ROTATION_Z_SUB)
    end)
  end
  if self.widgets.widthSizeAddBtn then
    self.widthSizeAddBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.widthSizeAddBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_WIDTH_ADD)
    end)
    self.widthSizeAddBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.widthSizeAddBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_WIDTH_ADD)
    end)
  end
  if self.widgets.widthSizeSubBtn then
    self.widthSizeSubBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.widthSizeSubBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_WIDTH_SUB)
    end)
    self.widthSizeSubBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.widthSizeSubBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_WIDTH_SUB)
    end)
  end
  if self.widgets.heightSizeAddBtn then
    self.heightSizeAddBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.heightSizeAddBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_HEIGHT_ADD)
    end)
    self.heightSizeAddBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.heightSizeAddBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_HEIGHT_ADD)
    end)
  end
  if self.widgets.heightSizeSubBtn then
    self.heightSizeSubBtnStartKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.heightSizeSubBtn, UIEventType_TouchBegin, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchStart(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_HEIGHT_SUB)
    end)
    self.heightSizeSubBtnEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.heightSizeSubBtn, UIEventType_TouchEnd, function(obj, context)
      DisplayBoardMain.ctrl:BtnLongPressTouchEnd(DisplayBoardMain.ctrl.model.data.LONGPRESSBTNTYPE.SIZE_HEIGHT_SUB)
    end)
  end
end

function DisplayBoardMainView:RefreshSelectDisplayBoard()
  if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
    ClientGameMgr:getCurGame():RefreshSelectObj()
  end
end
