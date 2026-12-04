local HomelandClosetCtrl = Class("HomelandClosetCtrl", ClassList.UIBaseCtrl)

function HomelandClosetCtrl:Create(param)
  return ClassList.HomelandClosetCtrl.new(param)
end

function HomelandClosetCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.selectTypeEnum = {
    none = 0,
    type1 = 1,
    type2 = 2
  }
  self.define.tabs = {
    {
      index = 1,
      bHide = false,
      nameID = 9201,
      icon = "icon_custom_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 2,
      bHide = false,
      nameID = 3126,
      icon = "icon_dress_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    }
  }
  self.define.tabsOffset = 28
  self.define.tabType = {
    none = 0,
    custom = 1,
    dress = 2
  }
  self.define.dayTimeBase = 86400
  self.define.leftDayTips = 9009
  self.define.specialPriceTips = 950
  self.define.hotSaleTips = 9285
  self.define.defaultSeatInfo = {
    scale = 1,
    skin = {
      [1] = {
        cfg = GetInst("ShopDataManager"):GetSkinPartDefById(2)
      },
      [4] = {
        cfg = GetInst("ShopDataManager"):GetSkinPartDefById(3)
      },
      [6] = {
        cfg = GetInst("ShopDataManager"):GetSkinPartDefById(4)
      }
    },
    texture = nil,
    seatid = 0,
    status = "used",
    name = GetS(9255),
    ts = 0
  }
  self.define.custom = {
    partTypes = {
      {
        index = 1,
        nameID = 9235,
        icon = "icon_custom_head.png"
      },
      {
        index = 2,
        nameID = 9236,
        icon = "icon_custom_Expression"
      },
      {
        index = 3,
        nameID = 9237,
        icon = "icon_custom_mask.png"
      },
      {
        index = 4,
        nameID = 9238,
        icon = "icon_custom_cloth.png"
      },
      {
        index = 5,
        nameID = 9278,
        icon = "icon_custom_hands.png"
      },
      {
        index = 6,
        nameID = 9239,
        icon = "icon_custom_pants.png"
      },
      {
        index = 7,
        nameID = 9240,
        icon = "icon_custom_shoes.png"
      },
      {
        index = 8,
        nameID = 9241,
        icon = "icon_custom_back.png"
      },
      {
        index = 9,
        nameID = 9279,
        icon = "icon_custom_foot.png"
      }
    },
    offsetX = -15,
    offsetY = 10,
    tabHeight = 68,
    partListView = {
      width = 250,
      height = 540,
      cellCountOfRow = 2,
      startOffsetX = 15,
      offsetX = 116,
      offsetY = 10,
      cellWidth = 103,
      cellHeight = 106
    },
    part = {
      iconPath = "ui/roleicons/avatar_icon1000_%s.png",
      defaultIconPath = "ui/roleicons/sdjm_bd07_no.png",
      sortBase1 = 1000000,
      sortBase2 = 10000,
      sortBase3 = 100
    }
  }
  self.define.editType = {
    none = 0,
    normal = 1,
    ar = 2,
    arFactory = 3,
    plugin = 4
  }
  self.define.actorView = {
    cameraWidthFov = 40,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      85,
      -620
    },
    actorScale = 1,
    actorScaleMin = 0.9,
    actorScaleMax = 1.1,
    actorScaleBase = 500,
    actorScaleBarBase = 50,
    actorScaleBarWidth = 298,
    actorScaleSuffix = GetS(6279),
    actorId = 5000,
    actorAnim = 2,
    actorBodyType = {
      3,
      4,
      4,
      3
    },
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorDefaultTexPath = "entity/player/player12/body.png",
    actorOffsetPosX = 70,
    actorOffsetPosY = 350
  }
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5
  }
  self.define.colorBlock = {blockNum = 3}
  self.define.colorPanel = {offsetX = 55, offsetY = -23}
  self.define.colorType = {
    hue = 1,
    saturability = 2,
    luminance = 3
  }
  self.define.anim = {
    idleId = 100100,
    randomAnimId1 = 100163,
    randomAnimId2 = 100130,
    animTypes = {
      {
        index = 1,
        nameID = 20218,
        id = 100212
      },
      {
        index = 2,
        nameID = 20219,
        id = 100101
      },
      {
        index = 3,
        nameID = 20220,
        id = 100103
      },
      {
        index = 4,
        nameID = 4648,
        id = 100102
      },
      {
        index = 5,
        nameID = 20221,
        id = 100210
      },
      {
        index = 6,
        nameID = 20222,
        id = 100213
      },
      {
        index = 7,
        nameID = 20240,
        id = 100131
      },
      {
        index = 8,
        nameID = 20241,
        id = 100140
      },
      {
        index = 9,
        nameID = 20250,
        id = 100162
      },
      {
        index = 10,
        nameID = 20251,
        id = 100159
      },
      {
        index = 11,
        nameID = 20252,
        id = 100158
      },
      {
        index = 12,
        nameID = 20253,
        id = 100211
      },
      {
        index = 13,
        nameID = 270,
        id = 100155
      },
      {
        index = 14,
        nameID = 20254,
        id = 100157
      },
      {
        index = 15,
        nameID = 20255,
        id = 100133
      }
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68
  }
  self.define.clearPartsTips = 1518
  self.define.messageBoxType = 5
  self.define.skin = {
    ListView = {
      width = 376,
      height = 562,
      cellCountOfRow = 3,
      startOffsetX = 20,
      offsetX = 117,
      offsetY = 20,
      cellWidth = 102,
      cellHeight = 102
    }
  }
  self.define.saveBtn = {
    unOwnedTips1 = 21728,
    unOwnedTips2 = 21730,
    save = 9178,
    seatFull = 9183,
    sure = 9187,
    defaultScale = 1,
    defaultName = 9255,
    statisticsId = 20001,
    saveFail = 3941
  }
  self.define.skinType = {
    none = 0,
    skin = 1,
    customSkinPart = 2,
    customSkin = 3
  }
  self.define.buySkinType = {
    sevenDay = 0,
    thirtyDay = 1,
    forever = 2
  }
  self.define.days = {7, 30}
  self.define.ownedSkinTips = GetS(3119)
  self.define.ownedSkinTipsTime = 3
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5,
    exCode = 6,
    activityLimit = 7
  }
  self.define.costName = {
    coin = GetS(74),
    bean = GetS(372)
  }
  self.define.costId = {coin = 10002, bean = 10000}
  self.define.dayStr = GetS(3118)
  self.define.foreverStr = GetS(611)
  self.define.buyTips1 = 3801
  self.define.buyTips2 = 3802
  self.define.lackCoin1 = 453
  self.define.lackCoin2 = 456
  self.define.lackProp = 609
  self.define.lackBean = 4775
  self.define.lackTipsTime = 3
  self.define.partBuyFomart = 9254
  self.define.partBuyList = 9249
  self.define.partBuyLineOffset = 280
  self.define.partBuyLineHeight = 42
  self.define.partBuyErrorCode = {
    {17000, 9287},
    {4103, 9288},
    {-1, 9286}
  }
end

function HomelandClosetCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  UITemplateBaseFuncMgr:registerFunc("HomelandClosetCloseBtn", function()
    GetInst("UIManager"):Close(self.define.uiName)
  end)
  self.view.titleName:SetText(GetS(3126))
  self.view:InitLeftPanel()
  self.model:SetCurTabType(self.define.tabType.custom)
end

function HomelandClosetCtrl:Refresh()
  self.model:SetCurEditType(self.define.editType.normal)
  self.model:InitSeatInfo()
  self.model:OrganizeSkinPartDefs()
  self:ChangeTab(self.define.tabType.custom)
  if self.model.others then
    self.view.saveBtn:Hide()
  else
    self.view.saveBtn:Show()
  end
end

function HomelandClosetCtrl:Reset()
end

function HomelandClosetCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function HomelandClosetCtrl:ChangeTab(tabType)
  local tabOpenList = self.model:GetTabOpenList()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    self.view:HidePage(curTabType)
  end
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType)
  if tabType ~= self.define.tabType.none then
    if tabType == self.define.tabType.custom then
      self.view:ResetActorView()
      self.view:ShowActor(self.define.editType.normal, self.model:GetSeatInfo())
    elseif tabType == self.define.tabType.dress then
      local skin = self.model:GetCurSelectSkin()
      if skin then
        self.view:ResetActorView()
        self.view:ShowSkinRole(skin)
      end
    end
    if not tabOpenList[tabType] then
      self.view:InitPage(tabType)
      self.view:ShowPage(tabType)
      self.model:AddTabToOpenList(tabType)
      if tabType == self.define.tabType.custom then
        self:ChangePartTab(self.define.custom.partTypes[1].index)
      elseif tabType == self.define.tabType.dress then
        self:ChangeDressTab()
      end
    else
      self.view:ShowPage(tabType)
    end
  end
end

function HomelandClosetCtrl:ChangePartTab(partTabType)
  self.model:SetCurPartTabType(partTabType)
  self.view:UpdatePartTab(partTabType)
  self.view:UpdatePartListView()
  self:CheckIsShowColorBlocks()
end

function HomelandClosetCtrl:ChangeDressTab(tabType)
  self.view:UpdateSkinListView()
end

function HomelandClosetCtrl:CheckIsShowColorBlocks()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local partTabType = self.model:GetCurPartTabType()
  if tryOnSkinParts and tryOnSkinParts[partTabType] then
    self.view:ShowColorBlockBtns(tryOnSkinParts[partTabType])
  else
    self.view:HideColorBlockBtns()
  end
end

function HomelandClosetCtrl:TabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
end

function HomelandClosetCtrl:PartTabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurPartTabType()
  if tabType ~= curTabType then
    self:ChangePartTab(tabType)
  end
end

function HomelandClosetCtrl:GetPartCellCount()
  local curPartType = self.model:GetCurPartTabType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  return #skinPartTypeDefs
end

function HomelandClosetCtrl:UpdatePartCell(index)
  local curPartType = self.model:GetCurPartTabType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local others = self.model.others
  return self.view:UpdatePartCell(index, skinPartTypeDefs, tryOnSkinParts, others)
end

function HomelandClosetCtrl:GetPartCellSize(index)
  local def = self.define.custom.partListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function HomelandClosetRightPanelPage1PartListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandCloset"):GetPartCellCount()
end

function HomelandClosetRightPanelPage1PartListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandCloset"):UpdatePartCell(index)
end

function HomelandClosetRightPanelPage1PartListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandCloset"):GetPartCellSize(index)
end

function HomelandClosetRightPanelPage1PartListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomelandClosetCtrl:PartBtnClicked()
  local partIndex = this:GetClientID() + 1
  self.model:SetCurPartIndex(partIndex)
  local curPartType = self.model:GetCurPartTabType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinPartDef = skinPartTypeDefs[partIndex]
  if skinPartDef then
    local isTryOn = true
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    for k, v in pairs(tryOnSkinParts) do
      if v.cfg.Part == skinPartDef.Part and v.cfg.ModelID == skinPartDef.ModelID then
        isTryOn = false
        break
      end
    end
    if isTryOn then
      self:TryOnSkinPart(skinPartDef)
    else
      self:TakeOffSkinPart(skinPartDef)
    end
    self.model:SetPartsChangeType("parts", true)
  end
end

function HomelandClosetCtrl:TryOnSkinPart(partDef)
  local shieldIndexs = self.model:SetTryOnSkinPart(true, partDef.Part, partDef.ModelID)
  for i = 1, #shieldIndexs do
    local curPartIndex = shieldIndexs[i]
    local partListView = self.view:GetPartListView()
    local curPartCell = partListView:cellAtIndex(curPartIndex - 1)
    local curPartType = self.model:GetCurPartTabType()
    local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    local others = self.model.others
    if curPartCell then
      self.view:UpdatePartCellUI(curPartIndex, skinPartTypeDefs, tryOnSkinParts, curPartCell, others)
    end
  end
  local editType = self.model:GetCurEditType()
  local seatInfo = self.model:GetSeatInfo()
  if editType == self.define.editType.ar or editType == self.define.editType.arFactory then
    if seatInfo and seatInfo.texture and seatInfo.texture.Path and not string.find(seatInfo.texture.Path, "entity/player/player12") and gFunc_isFileExist(seatInfo.texture.Path) then
      GetInst("AvatarBodyManager"):AddSkinPart({
        id = partDef.ModelID,
        body = self.view:GetActor(),
        actorView = self.view:GetActorView(),
        isClearEmpty = true
      })
    else
      GetInst("AvatarBodyManager"):AddSkinPart({
        id = partDef.ModelID,
        body = self.view:GetActor(),
        actorView = self.view:GetActorView()
      })
    end
  else
    GetInst("AvatarBodyManager"):AddSkinPart({
      id = partDef.ModelID,
      body = self.view:GetActor(),
      actorView = self.view:GetActorView()
    })
  end
  self:RefreshForUseSkin()
  self:CheckIsShowColorBlocks()
end

function HomelandClosetCtrl:TakeOffSkinPart(partDef)
  self.model:SetTryOnSkinPart(false, partDef.Part, partDef.ModelID)
  local editType = self.model:GetCurEditType()
  local seatInfo = self.model:GetSeatInfo()
  if editType == self.define.editType.ar or editType == self.define.editType.arFactory then
    if seatInfo and seatInfo.texture and seatInfo.texture.Path and not string.find(seatInfo.texture.Path, "entity/player/player12") and gFunc_isFileExist(seatInfo.texture.Path) then
      GetInst("AvatarBodyManager"):DelSkinPart({
        type = partDef.Part,
        body = self.view:GetActor(),
        isAllEmpty = true,
        isARTexture = true
      })
    else
      GetInst("AvatarBodyManager"):DelSkinPart({
        type = partDef.Part,
        body = self.view:GetActor()
      })
    end
  else
    GetInst("AvatarBodyManager"):DelSkinPart({
      type = partDef.Part,
      body = self.view:GetActor()
    })
  end
  self:RefreshForUseSkin()
  self:CheckIsShowColorBlocks()
end

function HomelandClosetCtrl:RefreshForUseSkin()
  local curPartIndex = self.model:GetCurPartIndex()
  if curPartIndex ~= 0 then
    local partListView = self.view:GetPartListView()
    local curPartCell = partListView:cellAtIndex(curPartIndex - 1)
    local curPartType = self.model:GetCurPartTabType()
    local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    local others = self.model.others
    self.view:UpdatePartCellUI(curPartIndex, skinPartTypeDefs, tryOnSkinParts, curPartCell, others)
    self.model:SetCurPartIndex(0)
  end
end

function HomelandClosetCtrl:ColorBlockBtnClicked()
  local blockIndex = this:GetClientID()
  self.model:SetCurColorBlockIndex(blockIndex)
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local partTabType = self.model:GetCurPartTabType()
  local skinPart = tryOnSkinParts[partTabType]
  if skinPart and skinPart.skin and skinPart.skin.Data and skinPart.skin.Data.DyeInfo and next(skinPart.skin.Data.DyeInfo) ~= nil then
    local dyeInfo = skinPart.skin.Data.DyeInfo
    if dyeInfo[blockIndex] and #dyeInfo[blockIndex] == 4 then
      self.model:SetColorBlockHSB(dyeInfo[blockIndex][2], dyeInfo[blockIndex][3], dyeInfo[blockIndex][4])
    else
      self.model:SetColorBlockHSB(0.5, 0.5, 0.5)
    end
  else
    self.model:SetColorBlockHSB(0.5, 0.5, 0.5)
  end
  self.view:UpdateColorBlockBtnState(blockIndex)
  self.view:ShowColorPanel(blockIndex, self.model:GetColorBlockHSB())
end

function HomelandClosetCtrl:ColorPanelCloseBtnClicked()
  self.view:HideColorPanel()
end

function HomelandClosetCtrl:ColorPanelHueMouseDown()
  self.model:SetIsDragColorBar(true)
end

function HomelandClosetCtrl:ColorPanelHueMouseUp()
  self.model:SetIsDragColorBar(false)
end

function HomelandClosetCtrl:ColorPanelHueValueChanged()
  self:ChangePartColor(self.define.colorType.hue)
end

function HomelandClosetCtrl:ColorPanelSaturabilityMouseDown()
  self.model:SetIsDragColorBar(true)
end

function HomelandClosetCtrl:ColorPanelSaturabilityMouseUp()
  self.model:SetIsDragColorBar(false)
end

function HomelandClosetCtrl:ColorPanelSaturabilityValueChanged()
  self:ChangePartColor(self.define.colorType.saturability)
end

function HomelandClosetCtrl:ColorPanelLuminanceMouseDown()
  self.model:SetIsDragColorBar(true)
end

function HomelandClosetCtrl:ColorPanelLuminanceMouseUp()
  self.model:SetIsDragColorBar(false)
end

function HomelandClosetCtrl:ColorPanelLuminanceValueChanged()
  self:ChangePartColor(self.define.colorType.luminance)
end

function HomelandClosetCtrl:ChangePartColor(colorType)
  local isDragColorBar = self.model:GetIsDragColorBar()
  if isDragColorBar then
    local value = this:GetValue()
    self.model:SetColorBlockHSBByType(colorType, value / 100)
    local hsb = self.model:GetColorBlockHSB()
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    local partTabType = self.model:GetCurPartTabType()
    local skinPart = tryOnSkinParts[partTabType]
    local colorBlockIndex = 0
    local partColor = loadstring("return " .. skinPart.cfg.RGBA)()
    if partColor and 0 < #partColor and partColor[self.model:GetCurColorBlockIndex()] then
      colorBlockIndex = partColor[self.model:GetCurColorBlockIndex()][1]
    end
    self.view:ShowColorBlockBtns(skinPart)
    self.view:SetActorPartColor(hsb, skinPart.cfg.ModelID, skinPart.cfg.Part, colorBlockIndex)
  end
end

function HomelandClosetCtrl:RotateBtnMouseDown()
  local actorView = self.view:GetActorView()
  self.model:SetActorRotateParamByKey("isDrag", false)
  self.model:SetActorRotateParamByKey("isRotate", false)
  self.model:SetActorRotateParamByKey("flag", false)
  self.model:SetActorRotateParamByKey("firstClick", true)
  self.model:SetActorRotateParamByKey("initModelViewAngle", actorView:getModelAngle())
  self.model:SetActorRotateParamByKey("posX", actorView:getActorPosX())
  self.model:SetActorRotateParamByKey("posY", actorView:getActorPosY())
  local argPosX = arg3
  local argPosY = arg4
  local posX = self.model:GetActorRotateParamByKey("posX")
  local posY = self.model:GetActorRotateParamByKey("posY")
  if argPosX > posX - self.define.actorView.actorOffsetPosX and argPosX < posX + self.define.actorView.actorOffsetPosX and argPosY < posY and argPosY > posY - self.define.actorView.actorOffsetPosY then
    local randomNum = math.random(1000)
    if randomNum % 2 == 1 then
      self.view:PlayAnim(self.define.anim.randomAnimId1)
    else
      self.view:PlayAnim(self.define.anim.randomAnimId2)
    end
  end
end

function HomelandClosetCtrl:RotateBtnMouseMove()
  local actorView = self.view:GetActorView()
  local actorRotateParam = self.model:GetActorRotateParam()
  if not actorRotateParam.initModelViewAngle then
    actorRotateParam.initModelViewAngle = actorView:getModelAngle()
  end
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  local height = actorView:GetRealHeight()
  local width = actorView:GetRealWidth()
  if actorRotateParam.firstClick and math.abs(arg4 - arg2) > math.abs(arg3 - arg1) then
    actorRotateParam.isVertical = true
    actorRotateParam.firstClick = false
  elseif actorRotateParam.firstClick and math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
    actorRotateParam.isVertical = false
    actorRotateParam.firstClick = false
  end
  if actorRotateParam.isVertical == false and arg1 > posX - height and arg1 < posX + height and arg2 > posY - width and arg2 < posY + width then
    local angleX = (arg1 - arg3) / 2
    angleX = angleX + actorRotateParam.initModelViewAngle.xAngle
    actorView:setModelAngle(true, angleX, actorRotateParam.initModelViewAngle.yAngle, 0)
    actorRotateParam.isRotate = true
  end
end

function HomelandClosetCtrl:RotateBtnMouseDownUpdate()
  if arg1 < 1 then
    return
  end
  local actorRotateParam = self.model:GetActorRotateParam()
  if not actorRotateParam.isRotate then
    if actorRotateParam.isDrag then
      actorRotateParam.isRotate = false
      actorRotateParam.isDrag = true
    else
      actorRotateParam.isRotate = false
      actorRotateParam.isDrag = true
      actorRotateParam.x = arg3
      actorRotateParam.y = arg4
    end
  end
end

function HomelandClosetCtrl:RotateBtnMouseUp()
  self.model:SetActorRotateParamByKey("isDrag", false)
  self.model:SetActorRotateParamByKey("isRotate", false)
  self.model:SetActorRotateParamByKey("isVertical", false)
  self.model:SetActorRotateParamByKey("firstClick", true)
end

function HomelandClosetCtrl:ClearPartsBtnClicked()
  MessageBox(self.define.messageBoxType, GetS(self.define.clearPartsTips), function(btn)
    if btn == "left" then
      self:ClearParts()
    end
  end)
end

function HomelandClosetCtrl:ClearParts()
  self.model:SetTryOnSkinPart(false, nil, nil)
  local editType = self.define.editType.normal
  local seatInfo = self.model:GetSeatInfo()
  if editType == self.define.editType.ar or editType == self.define.editType.arFactory then
    if seatInfo and seatInfo.texture and seatInfo.texture.Path and not string.find(seatInfo.texture.Path, "entity/player/player12") and gFunc_isFileExist(seatInfo.texture.Path) then
      GetInst("AvatarBodyManager"):DelSkinPart({
        isAllEmpty = true,
        body = self.view:GetActor(),
        isARTexture = true
      })
    else
      GetInst("AvatarBodyManager"):DelSkinPart({
        isAll = true,
        body = self.view:GetActor()
      })
    end
  else
    GetInst("AvatarBodyManager"):DelSkinPart({
      isAll = true,
      body = self.view:GetActor()
    })
  end
  self:RefreshForUseSkin()
  self:CheckIsShowColorBlocks()
end

function HomelandClosetRightPanelPage2SkinListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandCloset"):GetSkinCellCount()
end

function HomelandClosetRightPanelPage2SkinListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandCloset"):UpdateSkinCell(index)
end

function HomelandClosetRightPanelPage2SkinListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandCloset"):GetSkinCellSize(index)
end

function HomelandClosetRightPanelPage2SkinListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomelandClosetCtrl:GetSkinCellCount()
  return self.model:GetOwnedSkinListCount()
end

function HomelandClosetCtrl:UpdateSkinCell(index)
  local skinDef = self.model:GetSkin(index + 1)
  return self.view:UpdateSkinCell(index, skinDef, self.model:GetCurSelectSkinIndex(), self:GetSkinCellCount())
end

function HomelandClosetCtrl:GetSkinCellSize(index)
  local def = self.define.skin.ListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function HomelandClosetCtrl:SkinRoleClicked()
  local clientID = this:GetClientID()
  local skinDef = self.model:GetSkin(clientID + 1)
  if skinDef then
    self.model:SetCurSelectSkin(clientID + 1)
    self.view:ShowSkinRole(skinDef)
  end
  self.view:UpdateSkinRoleSelected(clientID, self.model:GetOwnedSkinListCount(), this)
end

function HomelandClosetCtrl:SaveBtnClicked()
  if self.model:GetCurTabType() == self.define.tabType.custom then
    self:SaveCustom()
  else
    self:SaveSkin()
  end
end

function HomelandClosetCtrl:SaveCustom()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local avatarVIP = GetInst("ShopDataManager"):GetAvatarVIP()
  local isAllOwned = true
  for k, v in pairs(tryOnSkinParts) do
    if not GetInst("ShopDataManager"):IsBasePart(v.cfg.ModelID) and (not avatarVIP or not GetInst("ShopConfig"):IsAvatarVIPUse(v.cfg.Tag, v.cfg.ModelID, v.cfg.CostType)) then
      if v.cfg.ownedTime == 0 then
        isAllOwned = false
      elseif GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(v.cfg.ModelID) ~= 0 then
        isAllOwned = false
      end
    end
  end
  if isAllOwned then
    self:SaveCustomSkin()
  else
    local skinParts = {}
    for k, v in pairs(tryOnSkinParts) do
      local def = v.cfg
      table.insert(skinParts, def)
    end
    self:BuyCustomSkin(self.model:GetUnOwnedSkinParts())
  end
end

function HomelandClosetCtrl:SaveSkin()
  local skinDef = self.model:GetCurSelectSkin()
  if skinDef and AccountManager:useRoleSkinModel(skinDef.ID) then
    GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
    GetInst("UIManager"):Close(self.define.uiName)
    local model = AccountManager:getRoleModel()
    local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinDef.ID)
    local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
    if player then
      CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
    end
  end
end

function HomelandClosetCtrl:SaveCustomSkin()
  local seatId = self.model:GetSeatInfo().seatid
  local seatInfo = self.model:GetSeatInfo()
  seatInfo.scale = self.define.saveBtn.defaultScale
  seatInfo.name = GetS(self.define.saveBtn.defaultName)
  seatInfo.seatid = seatId
  local saveCode = AccountManager:avatar_seat_save(seatId, seatInfo)
  if saveCode == ErrorCode.OK then
    local code = AccountManager:avatar_seat_use(seatId)
    if code == ErrorCode.OK then
      GetInst("ShopDataManager"):SaveSkinSeatInfo(seatId, seatInfo)
      self.view:UpdatePartListView()
      GetInst("UIManager"):Close(self.define.uiName)
      if ClientCurGame and ClientCurGame:isInGame() then
        local model = AccountManager:getRoleModel()
        local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), 0)
        local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
        if player then
          CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob(), seatId + "")
        end
      end
    else
      ShowGameTips(GetS("\228\189\191\231\148\168\229\164\177\232\180\165"))
    end
  else
    ShowGameTips(GetS(self.define.saveBtn.saveFail))
  end
end

function HomelandClosetCtrl:BuyCustomSkin(ids, otherInfo)
  local partIds = {}
  for i = 1, #ids do
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(ids[i])
    if partDef and partDef.ownedTime ~= -1 then
      table.insert(partIds, ids[i])
    end
  end
  if type(partIds) == "table" and 0 < #partIds then
    local costCoin, costBean = self:GetCustomSkinTotalCost(partIds)
    local content = ""
    local lineNum = 0
    local CostCoinSum = 0
    local CostBeanSum = 0
    for i = 1, #partIds do
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds[i])
      local costTypeDef = self.define.costType
      if partDef then
        local partName = self:GetCustomSkinPartName(partDef)
        if partDef.CostType == costTypeDef.coin then
          content = content .. GetS(self.define.partBuyFomart, partName, self.define.costName.coin, partDef.Num)
          lineNum = lineNum + 1
          CostCoinSum = CostCoinSum + partDef.Num
        elseif partDef.CostType == costTypeDef.bean then
          content = content .. GetS(self.define.partBuyFomart, partName, self.define.costName.bean, partDef.Num)
          lineNum = lineNum + 1
          CostBeanSum = CostBeanSum + partDef.Num
        end
      end
    end
    local amountTxt = ""
    if 0 < CostBeanSum or 0 < CostCoinSum then
      amountTxt = GetS(30052)
      if 0 < CostBeanSum then
        amountTxt = amountTxt .. "#c01AA10" .. self.define.costName.bean .. "x" .. CostBeanSum .. "#n"
        lineNum = lineNum + 1
      end
      if 0 < CostCoinSum then
        if 0 < CostBeanSum then
          amountTxt = amountTxt .. ", " .. "#c01AA10" .. self.define.costName.coin .. "x" .. CostCoinSum .. "#n"
        else
          amountTxt = amountTxt .. "#c01AA10" .. self.define.costName.coin .. "x" .. CostCoinSum .. "#n"
        end
        lineNum = lineNum + 1
      end
      amountTxt = amountTxt .. "#r"
    end
    content = amountTxt .. content
    content = GetS(self.define.partBuyList, content)
    getglobal("AvatarStoreMsgboxFrameChenDi1"):SetHeight(self.define.partBuyLineHeight * lineNum + self.define.partBuyLineOffset)
    local hasCoin = AccountManager:getAccountData():getMiniCoin()
    local hasBean = AccountManager:getAccountData():getMiniBean()
    self.model:SetCommendAutoPlayUploadInfo(otherInfo)
    if costCoin <= hasCoin and costBean <= hasBean then
      local function callback(btnName, partIds)
        self:BuyCustomSkinCallback(btnName, partIds)
      end
      
      AvatarStoreMsgBox(6, content, GetS(self.define.buyTips2), -4, 0, 0, self.define.costId.coin, callback, partIds, 38 * lineNum + 70)
      local rBtn = getglobal("AvatarStoreMsgboxFrameRightBtn")
      rBtn:SetPoint(rBtn:GetPoint(), "AvatarStoreMsgboxFrameChenDi1", "bottomright", -80, -23)
    elseif costCoin > hasCoin then
      local lackNum = costCoin - hasCoin
      local cost, buyNum = GetPayRealCost(lackNum)
      
      local function callback(btnName, partIds)
        self:BuyCustomSkinCallback(btnName, partIds)
      end
      
      AvatarStoreMsgBox(6, content, GetS(self.define.buyTips2), -4, costCoin, costCoin, self.define.costId.coin, callback, partIds, 38 * lineNum + 70)
    elseif costBean > hasBean then
      local function callback(btnName, partIds)
        self:BuyCustomSkinCallback(btnName, partIds)
      end
      
      AvatarStoreMsgBox(6, content, GetS(self.define.buyTips2), -4, costBean, costBean, self.define.costId.coin, callback, partIds, 38 * lineNum + 70)
    end
  else
    ShowGameTipsWithoutFilter(self.define.ownedSkinTips, self.define.ownedSkinTipsTime)
  end
end

function HomelandClosetCtrl:BuyCustomSkinCallback(btnName, partIds)
  if btnName == "right" then
    local costCoin, costBean = self:GetCustomSkinTotalCost(partIds)
    if CheckMiniCoin(costCoin) == 0 then
      local hasCoin = AccountManager:getAccountData():getMiniCoin()
      local lackNum = costCoin - hasCoin
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(self.define.lackCoin1, cost, buyNum)
      
      local function callback(btnName, cost)
        self:BuySkinLackCoinCallback(btnName, cost)
      end
      
      StoreMsgBox(6, text, GetS(self.define.lackCoin2), -1, lackNum, costCoin, nil, callback, cost)
    elseif CheckMiniBean(costBean) == 0 then
      self:BuySkinLackBeanCallback()
    else
      local needRefresh = false
      local ownedData = {}
      for i = 1, #partIds do
        local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds[i])
        if partDef then
          local code, param1, param2 = AccountManager:avatar_skin_buy(partDef.Uin, partDef.ModelID)
          if code == ErrorCode.OK then
            local aOwnedData = {
              AuthorUin = partDef.Uin,
              ModelID = partDef.ModelID,
              Part = partDef.Part,
              ExpireTime = -1
            }
            table.insert(ownedData, aOwnedData)
            needRefresh = true
            local otherInfo = self.model:GetCommendAutoPlayUploadInfo()
            if otherInfo and otherInfo.groupIndex ~= nil and otherInfo.seatIndex ~= nil then
              self.model:SetCommendAutoPlayUploadInfo(nil)
            end
          elseif code == self.define.partBuyErrorCode[1][1] then
            ShowGameTips(GetS(self.define.partBuyErrorCode[1][2]))
          elseif code == self.define.partBuyErrorCode[2][1] then
            ShowGameTips(GetS(self.define.partBuyErrorCode[2][2]))
          else
            ShowGameTips(GetS(self.define.partBuyErrorCode[3][2]))
          end
        end
      end
      if needRefresh then
        GetInst("ShopDataManager"):SetSkinPartOwnedFlag(ownedData)
        self:PopGetCustomSkinView(partIds)
        self.view:UpdatePartListView()
        GetInst("ShopDataManager"):UpdateSkinPartOwnedFlag(partIds)
      end
    end
  elseif btnName == "left" then
    local customSkinSaveCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinSave", "uiCtrlOpenList")
    if not customSkinSaveCtrl then
      self.view:UpdatePartListView()
    end
    ShowGameTips(GetS(9275))
  end
  self.model:SetCommendAutoPlayUploadInfo(nil)
end

function HomelandClosetCtrl:GetCustomSkinTotalCost(partIds)
  local costCoin = 0
  local costBean = 0
  for i = 1, #partIds do
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds[i])
    local costTypeDef = self.define.costType
    if partDef and partDef.CostType == costTypeDef.coin then
      costCoin = costCoin + partDef.Num
    elseif partDef and partDef.CostType == costTypeDef.bean then
      costBean = costBean + partDef.Num
    end
  end
  return costCoin, costBean
end

function HomelandClosetCtrl:GetCustomSkinPartName(partDef)
  local gameVersion = LuaInterface:getCltVersion()
  local partName = ""
  if partDef and partDef.AstringID ~= "" then
    local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
    if itemDef then
      partName = itemDef.Name
    end
  end
  partName = partName .. "(" .. self.define.foreverStr .. ")"
  return partName
end

function HomelandClosetCtrl:GetCustomSkinPartDesc(partDef)
  local gameVersion = LuaInterface:getCltVersion()
  local Desc = ""
  if partDef then
    if partDef.Desc and partDef.Desc ~= "" then
      Desc = GetS(tonumber(partDef.Desc))
    else
      local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
      if itemDef then
        Desc = itemDef.Desc
      end
    end
  end
  return Desc
end

function HomelandClosetCtrl:PopGetCustomSkinView(partIds)
  if 1 < #partIds then
    ShowMoreRewardExhibition(self.REFrom.SHOP_BUY, partIds)
  else
    GetInst("UIManager"):Open("ShopGain", {gainType = 4, id = partIds})
  end
end

function HomelandClosetCtrl:BuySkinLackBeanCallback()
  ShowGameTips(GetS(self.define.lackBean), self.define.lackTipsTime)
  getglobal("BeanConvertFrame"):Show()
end
