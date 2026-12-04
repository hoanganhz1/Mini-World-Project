local ShopCustomSkinEditCtrl = Class("ShopCustomSkinEditCtrl", ClassList.UIBaseCtrl)

function ShopCustomSkinEditCtrl:Create(param)
  return ClassList.ShopCustomSkinEditCtrl.new(param)
end

function ShopCustomSkinEditCtrl:Init(param)
  self.define.titles = {
    {
      content = GetS(9250),
      offset = 30
    },
    {
      content = GetS(20232),
      offset = 30
    },
    {
      content = GetS(20232),
      offset = 50
    },
    {
      content = GetS(21230),
      offset = 30
    },
    {
      content = GetS(9250),
      offset = 30
    }
  }
  self.define.editType = {
    none = 0,
    normal = 1,
    ar = 2,
    arFactory = 3,
    plugin = 4,
    wear = 5
  }
  self.define.tabType = {
    none = 0,
    dress = 1,
    anim = 2,
    style = 3
  }
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5,
    point = 8,
    advert = 9
  }
  self.define.tabs = {
    {
      index = 1,
      tag = "ShopCustomSkinEditPage1",
      bHide = false,
      nameID = 9201,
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
    },
    {
      index = 2,
      tag = "ShopCustomSkinEditPage2",
      bHide = false,
      nameID = 20214,
      icon = "icon_animation",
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
      index = 3,
      tag = "ShopCustomSkinEditPage3",
      bHide = false,
      nameID = 20215,
      icon = "icon_style",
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
  self.define.dress = {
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
    offsetY = 12,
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
  self.define.style = {
    styleTypes = {
      {
        index = 1,
        nameID = 20216,
        icon = "sdjm_icon_fgf"
      },
      {
        index = 2,
        nameID = 20217,
        icon = "sdjm_icon_hl"
      },
      {
        index = 3,
        nameID = 4544,
        icon = "sdjm_icon_zdy"
      }
    },
    offsetX = -11,
    offsetY = 5,
    tabHeight = 130,
    switchColor = {
      {
        255,
        255,
        255
      },
      {
        55,
        54,
        4
      }
    },
    barValue = {
      base = 100,
      halfBase = 50,
      offset1 = 50,
      offset2 = 10
    },
    barType = {
      none = 0,
      hue = 1,
      saturability = 2,
      lightness = 3,
      sharpen = 4,
      solid = 5,
      tinting = 6
    }
  }
  self.define.hideUIBtn = {
    {offsetX = 2, angle = 0},
    {offsetX = -2, angle = 180}
  }
  self.define.clearPartsTips = 1518
  self.define.remakeTips = 20256
  if GetClientInfo():isPC() then
    self.define.remakeTips = 20341
  end
  self.define.messageBoxType = 5
  self.define.accountTips = 762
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
  self.define.save = {
    success = 20224,
    success2 = 3940,
    failed = 3941
  }
  self.define.dayTimeBase = 86400
  self.define.leftDayTips = 9009
  self.define.specialPriceTips = 950
  self.define.hotSaleTips = 9285
  self.define.colorBlock = {blockNum = 3}
  self.define.colorPanel = {offsetX = 55, offsetY = -23}
  self.define.colorType = {
    hue = 1,
    saturability = 2,
    luminance = 3
  }
  self.define.saveinmap = false
end

function ShopCustomSkinEditCtrl:Start()
  UITemplateBaseFuncMgr:registerFunc("ShopCustomSkinEditCloseBtn", function()
    self:CloseBtnClicked()
  end)
  UITemplateBaseFuncMgr:registerFunc("ShopCustomSkinEditHelpBtn", function()
    self:HelpBtnClicked()
  end)
  self.view:InitLeftPanel()
end

function ShopCustomSkinEditCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam then
    self.model:SetCurEditType(incomingParam.editType)
    self.model:InitSeatInfo()
    self.model:OrganizeSkinPartDefs()
    self.view:ShowHelpBtn(incomingParam.editType)
    self.view:ShowRemakeBtn(incomingParam.editType)
    self.view:ShowShareBtn(incomingParam.editType)
    self.view:ShowStyleTab(incomingParam.editType)
    self.view:SetTitleText(incomingParam.editType)
    self.view:ShowBkg(incomingParam.editType)
    self:ChangeTab(self.define.tabType.dress)
    self.view:ShowActor(incomingParam.editType, self.model:GetSeatInfo())
    self.view:ShowARTag(incomingParam.editType, self.model:GetSeatInfo())
    self.finalStyleTabType = 0
    self.define.saveinmap = incomingParam.saveinmap or false
  end
end

function ShopCustomSkinEditCtrl:Reset()
  self.model:SetCurEditType(self.define.editType.normal)
  self.model:SetCurTabType(self.define.tabType.dress)
  for i = 1, #self.define.tabs do
    self.model:DeleteTabFromOpenList(i)
    self.view:HidePage(i)
  end
  self.model:SetIsShowUI(true)
  self.model:SetCurPartTabType(self.define.dress.partTypes[1].index)
  local curAnimTabType = self.model:GetCurAnimTabType()
  if curAnimTabType ~= 0 then
    local curAnimId = self.define.anim.animTypes[curAnimTabType].id
    self.view:StopAnim(curAnimId)
    self.view:PlayAnim(self.define.anim.idleId)
    self.model:SetCurAnimTabType(0)
  end
  self.model:SetCurStyleTabType(0)
  self.view:ShowScalePanel(false)
  self.finalStyleTabType = 0
  self.view:DetachView()
end

function ShopCustomSkinEditCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  local ShopARFactoryCtrl = GetInst("UIManager"):GetCtrl("ShopARFactory")
  if ShopARFactoryCtrl then
    ShopARFactoryCtrl:SetARPhotographMode(0)
  end
  local callback = self.model:GetIncomingParam().saveCallback
  if callback then
    callback(self.model:GetCurEditType())
  end
  GetMusicManager():PlayMusic("sounds/music/theme1.ogg")
  RefreshMiniLobbyExRoleView()
end

function ShopCustomSkinEditCtrl:HelpBtnClicked()
  GetInst("UIManager"):Open("ShopARFactory", {entryType = 2})
end

function ShopCustomSkinEditCtrl:HideUIBtnClicked()
  local flag = not self.model:GetIsShowUI()
  local editType = self.model:GetCurEditType()
  self.model:SetIsShowUI(flag)
  self.view:ShowUI(flag, editType)
end

function ShopCustomSkinEditCtrl:ChangeTab(tabType)
  local tabOpenList = self.model:GetTabOpenList()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    self.view:HidePage(curTabType)
  end
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType)
  if tabType ~= self.define.tabType.none then
    if not tabOpenList[tabType] then
      local editType = self.model:GetCurEditType()
      self.view:InitPage(tabType, editType)
      self.view:ShowPage(tabType)
      self.model:AddTabToOpenList(tabType)
      if tabType == self.define.tabType.dress then
        self:ChangePartTab(self.define.dress.partTypes[1].index)
      elseif tabType == self.define.tabType.anim then
        self:ChangeAnimTab(0)
      elseif tabType == self.define.tabType.style then
        self:ChangeStyleTab(0)
      end
    else
      self.view:ShowPage(tabType)
    end
  end
  statisticsInGameToStr(42030, -1, get_userset_lang(), tabType)
end

function ShopCustomSkinEditCtrl:TabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
end

function ShopCustomSkinEditCtrl:MessageBoxCallBack(btn)
  if btn == "left" then
    if AccountManager:isFreeze() then
      ShowGameTips(GetS(self.define.accountTips))
      return
    end
    self:ClearParts()
    self:ChangeAnimTab(0)
    self:ChangeStyleTab(0)
    local ShopARFactoryCtrl = GetInst("UIManager"):GetCtrl("ShopARFactory")
    if ShopARFactoryCtrl then
      self:CloseBtnClicked()
      local incomingParam = self.model:GetIncomingParam()
      local curPhotographMode = incomingParam.photographMode or 0
      ShopARFactoryCtrl:SetARPhotographMode(curPhotographMode)
      ShopARFactoryCtrl:TakePhotosAgain()
    else
      print("ShopARFactoryCtrl--\232\191\152\230\178\161\229\136\157\229\167\139\229\140\150\239\188\159")
    end
  elseif btn == "desc" then
    local ShopARFactoryCtrl = GetInst("UIManager"):GetCtrl("ShopARFactory")
    if ShopARFactoryCtrl then
      ShopARFactoryCtrl:StartTipsClicked()
    end
  end
end

function ShopCustomSkinEditCtrl:RemakeBtnClicked()
  if GetClientInfo():isPC() then
    MessageBox(self.define.messageBoxType, GetS(self.define.remakeTips))
    getglobal("MessageBoxFrame"):SetClientString("\233\135\141\230\150\176\228\184\138\228\188\160")
  else
    MessageBox(self.define.messageBoxType, GetS(self.define.remakeTips), function(btn)
      self:MessageBoxCallBack(btn)
    end)
  end
end

function ShopCustomSkinEditCtrl:SaveBtnClicked()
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
    GetInst("UIManager"):Open("ShopCustomSkinSave", {entryType = 2, tryOnSkinParts = skinParts})
  end
end

function ShopCustomSkinEditCtrl:UseCustomSkinInWorld(useSeatID)
  if ClientCurGame and ClientCurGame:isInGame() then
    local model = AccountManager:getRoleModel()
    local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), 0)
    local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
    if player then
      CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob(), useSeatID)
    end
  end
end

function ShopCustomSkinEditCtrl:SaveCustomSkin()
  local editType = self.model:GetIncomingParam().editType
  local seatId = self.model:GetIncomingParam().seatId
  local seatInfo = self.model:GetSeatInfo()
  local actorViewDef = self.define.actorView
  local texturePath = self.model:GetIncomingParam().texturePath
  if editType == self.define.editType.normal then
    seatInfo.texture = nil
  elseif editType == self.define.editType.ar or editType == self.define.editType.arFactory then
    if not seatInfo.texture then
      seatInfo.texture = {}
    end
    if not seatInfo.texture.Path then
      seatInfo.texture.Path = texturePath
    end
    seatInfo.texture.seatid = seatId
  elseif editType == self.define.editType.plugin then
    seatInfo.texture = nil
  end
  local styleTabType = self.finalStyleTabType
  local styleParam = self.model:GetStyleParam(styleTabType)
  if styleParam then
    if not seatInfo.texture then
      seatInfo.texture = {}
      seatInfo.texture.Path = nil
    end
    local barValue = self.define.style.barValue
    seatInfo.texture.Style = {
      Acutance = styleParam.sharpen / barValue.offset2,
      Brightness = (styleParam.lightness - barValue.offset1) / barValue.halfBase,
      Hue = (styleParam.hue - barValue.offset1) / barValue.halfBase,
      Saturability = (styleParam.saturability - barValue.offset1) / barValue.halfBase,
      Tinting = styleParam.tinting,
      Solid = styleParam.solid
    }
  else
    if not seatInfo.texture then
      seatInfo.texture = {}
      seatInfo.texture.Path = nil
    end
    seatInfo.texture.Style = nil
  end
  seatInfo.name = self.view:GetName()
  if CheckFilterString(seatInfo.name) then
    return
  end
  local scaleBarValue = self.view:GetScaleBarValue()
  seatInfo.scale = actorViewDef.actorScaleMin + string.format("%.1f", scaleBarValue / actorViewDef.actorScaleBarBase) * 0.1
  if editType == self.define.editType.wear then
    local code = GetInst("ShopDataManager"):SetCurrentWearSeat(seatInfo.skin)
    if code == ErrorCode.OK then
      ShowGameTips(GetS(self.define.save.success))
      self:CloseBtnClicked()
      HeadCtrl:MiniwMainHead()
      local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
      if shopCtrl then
        shopCtrl:UseCustomSkinInWorld(gb_currentWearSeatId)
      end
      local callback = self.model:GetIncomingParam().saveCallback
      if callback then
        callback(self.model:GetCurEditType())
      end
      local parts, color, style = self:isPartsChanged()
      if parts then
        statisticsInGameToStr(42031, -1, get_userset_lang())
      end
      if color then
        statisticsInGameToStr(42032, -1, get_userset_lang())
      end
      if style then
        statisticsInGameToStr(42033, -1, get_userset_lang())
      end
    else
      ShowGameTips(GetS(self.define.save.failed))
    end
  elseif editType ~= self.define.editType.plugin then
    local code = GetInst("ShopDataManager"):SaveSkinSeatInfo(seatId, seatInfo)
    if code == ErrorCode.OK then
      local uin = AccountManager:getUin()
      local texInfo = GetInst("ShopService"):GetTextureInfo(uin, seatId)
      local uploadState = GetInst("ShopService"):GetARUploadState(seatId)
      if not texInfo and not uploadState then
        GetInst("ShopService"):SetARUploadState(seatId, "1")
      end
      if AccountManager:avatar_seat_current() == seatId then
        self:UseCustomSkinInWorld(seatId)
      end
      ShowGameTips(GetS(self.define.save.success))
      self:CloseBtnClicked()
      local curSeatID = AccountManager:avatar_seat_current()
      if curSeatID == seatId then
        HeadCtrl:MiniwMainHead()
      end
      local callback = self.model:GetIncomingParam().saveCallback
      if callback then
        callback(self.model:GetCurEditType())
      end
      local parts, color, style = self:isPartsChanged()
      if parts then
        statisticsInGameToStr(42031, -1, get_userset_lang())
      end
      if color then
        statisticsInGameToStr(42032, -1, get_userset_lang())
      end
      if style then
        statisticsInGameToStr(42033, -1, get_userset_lang())
      end
    else
      ShowGameTips(GetS(self.define.save.failed))
    end
  else
    if self.define.saveinmap == true then
      local miniId = AccountManager:getUin()
      seatInfo.id = miniId .. "-" .. tostring(os.time())
      local curSaveData = deep_copy_table(seatInfo)
      local data = JSON:encode(curSaveData)
      ChangeModelManager:saveAvatorDataInMap(curSaveData.id, data)
    else
      local miniId = AccountManager:getUin()
      local avatarPlugins = AvatarGetPlugins()
      local id = 1
      if avatarPlugins and 0 < #avatarPlugins then
        id = avatarPlugins[#avatarPlugins].id + 1
      else
        avatarPlugins = {}
      end
      seatInfo.id = id
      local curSaveData = deep_copy_table(seatInfo)
      table.insert(avatarPlugins, curSaveData)
      AvatarSetPlugins(avatarPlugins)
    end
    ShowGameTips(GetS(self.define.save.success2))
    self:CloseBtnClicked()
    local callback = self.model:GetIncomingParam().saveCallback
    if callback then
      callback(self.model:GetCurEditType())
    else
      SaveAvatarCallback()
    end
  end
end

function ShopCustomSkinEditCtrl:ScaleBtnClicked()
  self.view:ShowScalePanel()
end

function ShopCustomSkinEditCtrl:ScaleBarValueChanged()
  local value = this:GetValue()
  local width = math.floor(self.define.actorView.actorScaleBarWidth * (value / 100))
  self.view:SetScaleBarWidth(width)
  value = self.define.actorView.actorScaleMin + string.format("%.1f", value / self.define.actorView.actorScaleBarBase) * 0.1
  if value < self.define.actorView.actorScaleMin then
    value = self.define.actorView.actorScaleMin
  elseif value > self.define.actorView.actorScaleMax then
    value = self.define.actorView.actorScaleMax
  end
  self.view:SetScaleBarVal(value)
  self.view:SetActorScale(value)
end

function ShopCustomSkinEditCtrl:ShareBtnClicked()
  local seatInfo = self.model:GetSeatInfo()
  GetInst("UIManager"):GetCtrl("Shop"):PopShareView({
    shareType = "Custom",
    model = self.model:GetIncomingParam().seatId,
    seatinfo = seatInfo,
    ids = getAvatarShareIds(seatInfo)
  })
end

function ShopCustomSkinEditCtrl:RotateBtnMouseDown()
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
    local animTabType = self.model:GetCurAnimTabType()
    self:ChangeAnimTab(0)
    if self.animTag then
      threadpool:kick(self.animTag)
      self.animTag = nil
    end
    if not self.animTag then
      self.animTag = threadpool:delay(4, function()
        local curAnimTabType = self.model:GetCurAnimTabType()
        if curAnimTabType == 0 then
          self.view:StopAnim(self.define.anim.randomAnimId1)
          self.view:StopAnim(self.define.anim.randomAnimId2)
          self:ChangeAnimTab(animTabType)
        end
      end)
    end
  end
end

function ShopCustomSkinEditCtrl:RotateBtnMouseMove()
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

function ShopCustomSkinEditCtrl:RotateBtnMouseDownUpdate()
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

function ShopCustomSkinEditCtrl:RotateBtnMouseUp()
  self.model:SetActorRotateParamByKey("isDrag", false)
  self.model:SetActorRotateParamByKey("isRotate", false)
  self.model:SetActorRotateParamByKey("isVertical", false)
  self.model:SetActorRotateParamByKey("firstClick", true)
end

function ShopCustomSkinEditCtrl:ChangePartTab(partTabType)
  self.model:SetCurPartTabType(partTabType)
  self.view:UpdatePartTab(partTabType)
  self.view:UpdatePartListView()
  self:CheckIsShowColorBlocks()
end

function ShopCustomSkinEditCtrl:CheckIsShowColorBlocks()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local partTabType = self.model:GetCurPartTabType()
  if tryOnSkinParts and tryOnSkinParts[partTabType] and partTabType ~= 10 then
    local isShield = false
    local skin = tryOnSkinParts[partTabType].cfg
    if skin and skin.ModelID then
      isShield = GetInst("ShopDataManager"):ShieldPartsColorBlock(skin.ModelID)
      if skin.ModelID == 2 or skin.ModelID == 3 or skin.ModelID == 4 then
        isShield = true
      end
    end
    if isShield then
      self.view:HideColorBlockBtns()
    else
      self.view:ShowColorBlockBtns(tryOnSkinParts[partTabType])
    end
  else
    self.view:HideColorBlockBtns()
  end
end

function ShopCustomSkinEditCtrl:PartTabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurPartTabType()
  if tabType ~= curTabType then
    self:ChangePartTab(tabType)
  end
end

function ShopCustomSkinEditCtrl:PartBtnClicked()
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

function ShopCustomSkinEditCtrl:TryOnSkinPart(partDef)
  local shieldIndexs = self.model:SetTryOnSkinPart(true, partDef.Part, partDef.ModelID)
  for i = 1, #shieldIndexs do
    local curPartIndex = shieldIndexs[i]
    local partListView = self.view:GetPartListView()
    local curPartCell = partListView:cellAtIndex(curPartIndex - 1)
    local curPartType = self.model:GetCurPartTabType()
    local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    if curPartCell then
      self.view:UpdatePartCellUI(curPartIndex, skinPartTypeDefs, tryOnSkinParts, curPartCell)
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

function ShopCustomSkinEditCtrl:TakeOffSkinPart(partDef)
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

function ShopCustomSkinEditCtrl:RefreshForUseSkin()
  local curPartIndex = self.model:GetCurPartIndex()
  if curPartIndex ~= 0 then
    local partListView = self.view:GetPartListView()
    local curPartCell = partListView:cellAtIndex(curPartIndex - 1)
    local curPartType = self.model:GetCurPartTabType()
    local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    self.view:UpdatePartCellUI(curPartIndex, skinPartTypeDefs, tryOnSkinParts, curPartCell)
    self.model:SetCurPartIndex(0)
  end
end

function ShopCustomSkinEditCtrl:UpdatePartCell(index)
  local curPartType = self.model:GetCurPartTabType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  return self.view:UpdatePartCell(index, skinPartTypeDefs, tryOnSkinParts)
end

function ShopCustomSkinEditCtrl:GetPartCellCount()
  local curPartType = self.model:GetCurPartTabType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  if skinPartTypeDefs and type(skinPartTypeDefs) == "table" then
    return #skinPartTypeDefs
  end
  return 0
end

function ShopCustomSkinEditCtrl:GetPartCellSize(index)
  local def = self.define.dress.partListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function ShopCustomSkinEditCtrl:ClearPartsBtnClicked()
  MessageBox(self.define.messageBoxType, GetS(self.define.clearPartsTips), function(btn)
    if btn == "left" then
      self:ClearParts()
    end
  end)
end

function ShopCustomSkinEditCtrl:ClearParts()
  self.model:SetTryOnSkinPart(false, nil, nil)
  local editType = self.model:GetIncomingParam().editType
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

function ShopCustomSkinEditCtrl:ColorBlockBtnClicked()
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

function ShopCustomSkinEditCtrl:ColorPanelCloseBtnClicked()
  self.view:HideColorPanel()
end

function ShopCustomSkinEditCtrl:ColorPanelHueMouseDown()
  self.model:SetIsDragColorBar(true)
end

function ShopCustomSkinEditCtrl:ColorPanelHueMouseUp()
  self.model:SetIsDragColorBar(false)
end

function ShopCustomSkinEditCtrl:ColorPanelHueValueChanged()
  self:ChangePartColor(self.define.colorType.hue)
end

function ShopCustomSkinEditCtrl:ColorPanelSaturabilityMouseDown()
  self.model:SetIsDragColorBar(true)
end

function ShopCustomSkinEditCtrl:ColorPanelSaturabilityMouseUp()
  self.model:SetIsDragColorBar(false)
end

function ShopCustomSkinEditCtrl:ColorPanelSaturabilityValueChanged()
  self:ChangePartColor(self.define.colorType.saturability)
end

function ShopCustomSkinEditCtrl:ColorPanelLuminanceMouseDown()
  self.model:SetIsDragColorBar(true)
end

function ShopCustomSkinEditCtrl:ColorPanelLuminanceMouseUp()
  self.model:SetIsDragColorBar(false)
end

function ShopCustomSkinEditCtrl:ColorPanelLuminanceValueChanged()
  self:ChangePartColor(self.define.colorType.luminance)
end

function ShopCustomSkinEditCtrl:ChangePartColor(colorType)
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

function ShopCustomSkinEditCtrl:ChangeAnimTab(animTabType)
  local curTabType = self.model:GetCurAnimTabType()
  if curTabType ~= 0 then
    local curAnimId = self.define.anim.animTypes[curTabType].id
    self.view:StopAnim(curAnimId)
    self.view:PlayAnim(self.define.anim.idleId)
    self.model:SetCurAnimTabType(0)
  end
  if curTabType ~= animTabType and animTabType ~= 0 then
    local nextAnimId = self.define.anim.animTypes[animTabType].id
    self.view:PlayAnim(nextAnimId)
    self.model:SetCurAnimTabType(animTabType)
  end
  curTabType = self.model:GetCurAnimTabType()
  self.view:UpdateAnimTab(curTabType)
end

function ShopCustomSkinEditCtrl:AnimTabBtnClicked()
  local tabType = this:GetClientID()
  self:ChangeAnimTab(tabType)
end

function ShopCustomSkinEditCtrl:ChangeStyleTab(styleTabType)
  if styleTabType == 0 then
    self.finalStyleTabType = self.model:GetCurStyleTabType()
    self.view:HideStyleSettingPanel()
  else
    local styleParam = self.model:GetStyleParam(styleTabType)
    self.view:ShowStyleSettingPanel(styleParam)
    self.view:ResetActorStyle(styleParam)
  end
  self.model:SetCurStyleTabType(styleTabType)
  self.view:UpdateStyleTab(styleTabType)
end

function ShopCustomSkinEditCtrl:StyleTabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurStyleTabType()
  if tabType ~= curTabType then
    self:ChangeStyleTab(tabType)
    self.model:SetPartsChangeType("style", true)
  else
    self:ChangeStyleTab(0)
  end
end

function ShopCustomSkinEditCtrl:ClearStylesBtnClicked()
  self.view:ResetActorTexture()
  self:StyleSettingPanelCloseBtnClicked()
  self.model:SetCurStyleTabType(0)
  self.finalStyleTabType = 0
end

function ShopCustomSkinEditCtrl:HueSliderBarMouseDown()
  self:StyleBarMouseDown()
end

function ShopCustomSkinEditCtrl:HueSliderBarMouseUp()
  self:StyleBarMouseUp()
end

function ShopCustomSkinEditCtrl:HueSliderBarValueChanged()
  local value = this:GetValue()
  self:StyleBarValueChanged(self.define.style.barType.hue, value)
  self.model:SetPartsChangeType("color", true)
end

function ShopCustomSkinEditCtrl:SaturabilitySliderBarMouseDown()
  self:StyleBarMouseDown()
end

function ShopCustomSkinEditCtrl:SaturabilitySliderBarMouseUp()
  self:StyleBarMouseUp()
end

function ShopCustomSkinEditCtrl:SaturabilitySliderBarValueChanged()
  local value = this:GetValue()
  self:StyleBarValueChanged(self.define.style.barType.saturability, value)
  self.model:SetPartsChangeType("color", true)
end

function ShopCustomSkinEditCtrl:LightnessSliderBarMouseDown()
  self:StyleBarMouseDown()
end

function ShopCustomSkinEditCtrl:LightnessSliderBarMouseUp()
  self:StyleBarMouseUp()
end

function ShopCustomSkinEditCtrl:LightnessSliderBarValueChanged()
  local value = this:GetValue()
  self:StyleBarValueChanged(self.define.style.barType.lightness, value)
  self.model:SetPartsChangeType("color", true)
end

function ShopCustomSkinEditCtrl:SharpenSliderBarMouseDown()
  self:StyleBarMouseDown()
end

function ShopCustomSkinEditCtrl:SharpenSliderBarMouseUp()
  self:StyleBarMouseUp()
end

function ShopCustomSkinEditCtrl:SharpenSliderBarValueChanged()
  local value = this:GetValue()
  self:StyleBarValueChanged(self.define.style.barType.sharpen, value)
  self.model:SetPartsChangeType("color", true)
end

function ShopCustomSkinEditCtrl:SolidSwitchBtnMouseDown()
  self:StyleSwitchBtnMouseDown(self.define.style.barType.solid)
end

function ShopCustomSkinEditCtrl:TintingSwitchBtnMouseDown()
  self:StyleSwitchBtnMouseDown(self.define.style.barType.tinting)
end

function ShopCustomSkinEditCtrl:StyleSwitchBtnMouseDown(barType)
  local value = 0
  local switchKey = ""
  local key = ""
  local styleTabType = self.model:GetCurStyleTabType()
  local styleParam = self.model:GetStyleParam(styleTabType)
  if barType == self.define.style.barType.solid then
    value = styleParam.solid
    key = "solid"
    switchKey = "BgSolidSwitch"
  elseif barType == self.define.style.barType.tinting then
    value = styleParam.tinting
    key = "tinting"
    switchKey = "BgTintingSwitch"
  end
  if value == 1 then
    value = 0
  else
    value = 1
  end
  self.model:SetStyleParamByKey(styleTabType, key, value)
  self.view:SetStyleSwitchState(switchKey, value)
  self.view:ResetActorStyle(styleParam)
end

function ShopCustomSkinEditCtrl:StyleBarMouseDown()
  local curStyleTabType = self.model:GetCurStyleTabType()
  local customStyleTabType = self.define.style.styleTypes[3].index
  if curStyleTabType ~= customStyleTabType then
    self.model:CopyStyleParamToCustom()
    self:ChangeStyleTab(customStyleTabType)
  end
  self.model:SetIsStyleModifying(true)
end

function ShopCustomSkinEditCtrl:StyleBarMouseUp()
  self.model:SetIsStyleModifying(false)
end

function ShopCustomSkinEditCtrl:StyleBarValueChanged(barType, value)
  local isStyleModifying = self.model:GetIsStyleModifying()
  local calculatedValue = 0
  local key = ""
  if isStyleModifying then
    local styleTabType = self.model:GetCurStyleTabType()
    if barType == self.define.style.barType.hue then
      calculatedValue = value
      key = "hue"
    elseif barType == self.define.style.barType.saturability then
      calculatedValue = value
      key = "saturability"
    elseif barType == self.define.style.barType.lightness then
      calculatedValue = value
      key = "lightness"
    elseif barType == self.define.style.barType.sharpen then
      calculatedValue = value
      key = "sharpen"
    end
    local lastParam = self.model:GetStyleParam(styleTabType)
    self.model:SetStyleParamByKey(styleTabType, key, calculatedValue)
    local styleParam = self.model:GetStyleParam(styleTabType)
    local reTinting = 0
    if styleParam.tinting == 0 then
      reTinting = 1
    else
      reTinting = 0
    end
    if reTinting == 1 then
      self.view:SetActorPartStyleColor(styleParam)
    else
      self.view:SetActorStyle(styleParam)
    end
  end
end

function ShopCustomSkinEditCtrl:StyleSettingPanelCloseBtnClicked()
  self:ChangeStyleTab(0)
end

function ShopCustomSkinEditCtrl:isPartsChanged()
  local parts = self.model:GetPartsChangeType("parts")
  local color = self.model:GetPartsChangeType("color")
  local style = self.model:GetPartsChangeType("style")
  self.model:ClearPartsChange()
  return parts, color, style
end
