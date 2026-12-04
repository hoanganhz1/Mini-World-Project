local ShopGainView = Class("ShopGainView", ClassList.UIBaseView)

function ShopGainView:Create(param)
  return ClassList.ShopGainView.new(param)
end

function ShopGainView:Init()
  self.panel1 = getglobal("ShopGainPanel1")
  self.panel2 = getglobal("ShopGainPanel2")
  self.bg = getglobal("ShopGainBkg")
  self.p1NameBkg = getglobal("ShopGainPanel1NameBkg")
  self.p1TipsBkg = getglobal("ShopGainPanel1TipsBkg")
  self.p1Tips = getglobal("ShopGainPanel1Tips")
  self.p2TipsBkg = getglobal("ShopGainPanel2TipsBkg")
  self.p2Tips = getglobal("ShopGainPanel2Tips")
  self.actorViewScale = 0
  self.actorViewShowUIScale = 1
  self.shareTab = {}
end

function ShopGainView:ShowPanel1(param)
  self.panel1:Show()
  self.panel2:Hide()
  local gainTypeDef = self.define.gainTypeDef[param.gainType]
  self.actorViewScale = gainTypeDef.actorViewScale
  self.shareTab = {}
  local titleText = self:GetChild("Title", self.panel1)
  local titleBkg = self:GetChild("TitleBkg", self.panel1)
  local nameText = self:GetChild("Name", self.panel1)
  local shareContent = ""
  self.p1Tips:Hide()
  self.p1TipsBkg:Hide()
  self.needSaveRideId = nil
  if param.gainType == self.define.gainType.actor then
    local genuisLv = AccountManager:getAccountData():getGenuisLv(param.id)
    local roleDef = DefMgr:getRoleDef(param.id, genuisLv < 0 and 0 or genuisLv)
    if not roleDef then
      return
    end
    shareContent = roleDef.Desc
    if not param.type or param.type == 1 then
      titleText:SetText(GetS(gainTypeDef.titleId[1]))
    else
      titleText:SetText(GetS(gainTypeDef.titleId[2]))
    end
    nameText:SetText(roleDef.Name)
    self.actor = UIActorBodyManager:getRoleBodyWithoutCache(param.id - 1)
    self.shareTab.shareType = "role"
  elseif param.gainType == self.define.gainType.mount then
    local realid = param.id + AccountManager:getAccountData():getHorseLevel(param.id)
    if param.lv then
      realid = param.id + param.lv
    end
    if param.id == 3473 or param.id == 3475 or param.id == 3477 then
      realid = param.id
    end
    local horseDef = DefMgr:getStoreHorseByID(realid)
    if not horseDef then
      return
    end
    local monsterDef = MonsterCsv:get(realid)
    if not monsterDef then
      return
    end
    shareContent = GetS(1519, monsterDef.Name)
    if not param.type or param.type == 1 then
      titleText:SetText(GetS(gainTypeDef.titleId[1]) .. monsterDef.Name .. "!")
    else
      titleText:SetText(GetS(gainTypeDef.titleId[2]) .. monsterDef.Name .. "!")
    end
    nameText:SetText(monsterDef.Name)
    self.actor = UIActorBodyManager:getHorseBodyWithoutCache(realid)
    self.shareTab.shareType = "ride"
    self.needSaveRideId = realid
  elseif param.gainType == self.define.gainType.skin or param.gainType == self.define.gainType.qrCodeSkin then
    if param.isCustomSkin then
      local seatInfo = param.seatinfo
      if seatInfo.name == "default" or seatInfo.name == GetS(9255) then
        nameText:SetText(GetS(9001))
      else
        nameText:SetText(seatInfo.name)
      end
      if seatInfo.skin[1] ~= nil then
        if seatInfo.skin[1].cfg.Sex == 0 or seatInfo.skin[1].cfg.Sex == 1 then
          shareContent = GetS(1514)
        elseif seatInfo.skin[1].cfg.Sex == 2 then
          shareContent = GetS(1515)
        end
      else
        shareContent = GetS(1514)
      end
      local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo)
      if 0 < skin_id then
        self.actor = UIActorBodyManager:getSkinBody(skin_id)
      else
        self.actor = UIActorBodyManager:getAvatarBody(param.id, false)
        self.actor:addAnimModel(2)
        self.actor:setBodyType(3)
      end
      if seatInfo and seatInfo.skin then
        GetInst("AvatarBodyManager"):DelSkinPart({
          isAll = true,
          body = self.actor
        })
        local style = seatInfo.texture
        local color = {}
        local id = {}
        for k, v in pairs(seatInfo.skin) do
          local partId = v.cfg.ModelID
          local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(tonumber(partId))
          if partDef and partDef.ownedTime == -1 then
            if v.skin and v.skin.Data and v.skin.Data.DyeInfo then
              local colorInfo = {}
              colorInfo.color = v.skin.Data.DyeInfo
              colorInfo.partId = v.skin.ModelID
              colorInfo.partType = v.skin.Part
              table.insert(color, colorInfo)
            end
            table.insert(id, partId)
          end
        end
        local styleParam
        if style then
          local param = {}
          param.styleInfo = style
          param.body = self.actor
          param.isAsyn = false
          param.asynInterval = 0.01
          styleParam = param
        end
        local colorParam
        if color then
          local param = {}
          param.colorInfo = color
          param.body = self.actor
          param.isAsyn = false
          param.asynInterval = 0.75
          colorParam = param
        end
        GetInst("AvatarBodyManager"):AddSkinPart({
          id = id,
          body = self.actor,
          isAsyn = false,
          asynInterval = 0.2,
          style = styleParam,
          color = colorParam
        })
      end
      self.shareTab.shareType = "Custom"
    else
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(param.id)
      if not skinDef then
        return
      end
      shareContent = skinDef.Desc
      local title = ""
      if param.days == nil or 0 > param.days or param.days == 3 then
        title = GetS(gainTypeDef.titleId[1], skinDef.Name)
      else
        local days = 0
        if param.days == 1 then
          days = 7
        elseif param.days == 2 then
          days = 30
        elseif param.days == 4 then
          days = 1
        end
        if param.num then
          days = days * param.num
        end
        title = GetS(gainTypeDef.titleId[2], skinDef.Name, days)
      end
      titleText:SetText(title)
      nameText:SetText(skinDef.Name)
      if param.id == 74 or param.id == 75 or param.id == 76 then
        local changeRideId = skinDef.ChangeContact and skinDef.ChangeContact[0] or 0
        self.actor = UIActorBodyManager:getHorseBodyWithoutCache(changeRideId)
      else
        self.actor = UIActorBodyManager:getSkinBodyWithoutCache(param.id)
      end
      if param.gainType == self.define.gainType.qrCodeSkin then
        self.shareTab.shareType = "qrCodeSkin"
        self.shareTab.RewardDisplay = param.RewardDisplay
      else
        self.shareTab.shareType = "skin"
      end
      if param.tips and 0 < string.len(param.tips) then
        self.p1Tips:SetText(param.tips)
        self.p1Tips:Show()
        self.p1TipsBkg:Show()
      end
    end
  elseif param.gainType == self.define.gainType.weapon then
    shareContent = param.weaponDesc
    nameText:SetText(param.weaponName)
    local zipPath = string.format("%sdata/http/weapon/2000_%d.zip", GetClientInfo():getDataDir(), param.id)
    local omodPath = string.format("2000_%d/%d.omod", param.id, param.id)
    local texPath = string.format("2000_%d/%d.png_", param.id, param.id)
    self.actor = UIActorBodyManager:getItemsBody(zipPath, omodPath, texPath, "__key4")
    self.shareTab.shareType = "weapon"
  end
  if not self.actor then
    return
  end
  local actorView = self:GetChild("View", self.panel1)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:attachActorBody(self.actor)
  else
    self.actor:attachUIModelView(actorView)
  end
  if param.gainType == self.define.gainType.mount then
    actorView:setRotateAngle(40)
  end
  actorView:stopEffect(gainTypeDef.effect.stopId, 0)
  actorView:setActorPosition(0, 0, 0)
  if self.effectPath then
    actorView:deleteBackgroundEffect(self.effectPath)
  end
  if param.gainType == self.define.gainType.weapon then
    local weaponQuality = param.weaponQuality or 1
    local weaponEffectPath = gainTypeDef.effect.path[weaponQuality] or gainTypeDef.effect.path[1]
    self.effectPath = weaponEffectPath
    actorView:addBackgroundEffect(weaponEffectPath, gainTypeDef.effect.posX, gainTypeDef.effect.posY, gainTypeDef.effect.posZ)
    local zipPath = string.format("%sdata/http/weapon/2000_%d.zip", GetClientInfo():getDataDir(), param.id)
    local resPath = string.format("2000_%d/%d.ent", param.id, param.id)
    self.actor:playCustomMotion(zipPath, resPath, true)
    if actorView and param.weaponOther then
      local viewCfg = param.weaponOther.viewCfg
      local defCfg = param.weaponOther.defCfg
      if viewCfg and defCfg then
        actorView:setActorPosition(0, 70 + defCfg.Highly, 0)
        actorView:setRotateAngle(viewCfg.actorRotateAngle)
      end
    end
  else
    self.effectPath = gainTypeDef.effect.path
    actorView:addBackgroundEffect(gainTypeDef.effect.path, gainTypeDef.effect.posX, gainTypeDef.effect.posY, gainTypeDef.effect.posZ)
  end
  self:GetChild("Effect", self.panel1):SetSize(gainTypeDef.effect.effectSizeW * self.actorViewScale, gainTypeDef.effect.effectSizeH * self.actorViewScale)
  GetMusicManager():PlaySound2D(gainTypeDef.sound, 1)
  if param.gainType == self.define.gainType.skin or param.gainType == self.define.gainType.qrCodeSkin then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(param.id)
    if skinDef.ShowTimeEffect ~= nil then
      actorView:playEffect(skinDef.ShowTimeEffect, 0)
    end
  end
  local confirmBtn = self:GetChild("ConfirmBtn", self.panel1)
  local shareBtn = self:GetChild("ShareBtn", self.panel1)
  local parentName = self.panel1:GetName()
  if param.isShare then
    self.bg:Hide()
    self.p1NameBkg:Hide()
    actorView:SetPoint("center", parentName, "center", 0, 16)
    self:GetChild("NameBkg", self.panel1):SetPoint("bottom", parentName, "bottom", 0, -30)
    confirmBtn:Hide()
    shareBtn:Hide()
    self.actorViewScale = 0.9
    if param.gainType == self.define.gainType.mount then
      self.actorViewScale = 0.5
      if self.needSaveRideId and self.needSaveRideId >= 3486 and self.needSaveRideId <= 3487 then
        self.actorViewScale = 1.2
      elseif self.needSaveRideId and self.needSaveRideId >= 3490 and self.needSaveRideId <= 3493 then
        self.actorViewScale = 0.2
      elseif self.needSaveRideId and self.needSaveRideId >= 3495 and self.needSaveRideId <= 3501 then
        self.actorViewScale = 0.3
      elseif self.needSaveRideId and self.needSaveRideId >= 3478 and self.needSaveRideId <= 3480 then
        self.actorViewScale = 0.35
      end
    elseif param.gainType == self.define.gainType.weapon then
      self.actorViewScale = 1
      local viewCfg = param.weaponOther.viewCfg
      local defCfg = param.weaponOther.defCfg
      if viewCfg and defCfg then
        self.actorViewScale = defCfg.Resize
        if defCfg.Resize and defCfg.Resize == 0 then
          self.actorViewScale = viewCfg.actorScale
        end
        self.actorViewScale = self.actorViewScale * 0.5
      end
    end
    self.actor:setScale(1 * self.actorViewScale)
    titleText:Hide()
    titleBkg:Hide()
    if param.gainType ~= self.define.gainType.weapon then
      actorView:playEffect(gainTypeDef.effect.stopId, 0)
    end
    getglobal("ShareOnGetItemShareTitleTitle1"):SetText(string.sub(shareContent, 1, string.find(shareContent, "\n")))
    local shareUrl = GetBaseShareUrl() .. "&type=" .. param.shareType .. "&i=" .. param.id
    local tShareParams = {}
    if param.isCustomSkin then
      tShareParams.shareType = t_share_data.ShareType.AVATAR
      tShareParams.avatarId = param.id
      tShareParams.seatInfo = param.seatinfo
      shareUrl = GetBaseShareUrl() .. "&type=avatar"
    elseif param.gainType == self.define.gainType.actor then
      tShareParams.shareType = t_share_data.ShareType.ROLE
      tShareParams.roleIndex = param.index or 1
      tShareParams.roleId = param.id
    elseif param.gainType == self.define.gainType.mount then
      tShareParams.shareType = t_share_data.ShareType.RIDE
      tShareParams.rideId = param.id
      tShareParams.rideLevel = AccountManager:getAccountData():getHorseLevel(tShareParams.rideId)
    elseif param.gainType == self.define.gainType.skin then
      tShareParams.shareType = t_share_data.ShareType.SKIN
      tShareParams.skinId = param.id
    elseif param.gainType == self.define.gainType.qrCodeSkin then
      tShareParams.shareType = t_share_data.ShareType.SKIN
      tShareParams.skinId = param.id
    elseif param.gainType == self.define.gainType.weapon then
      tShareParams.shareType = t_share_data.ShareType.WEAPON
      tShareParams.skinId = param.id
    end
    t_share_data:SetMiniShareParameters(tShareParams, param.RewardDisplay)
    if not param.isCustomSkin then
      shareContent = GetS(1503, nameText:GetText())
    end
    SetShareData("", shareUrl, "", shareContent)
    if tShareParams.delayTime then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:detachActorBody(self.actor)
      else
        self.actor:detachUIModelView(actorView)
      end
      actorView:deleteBackgroundEffect(gainTypeDef.effect.path)
      nameText:Hide()
      threadpool:work(function()
        threadpool:wait(tShareParams.delayTime)
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          actorView:attachActorBody(self.actor)
        else
          self.actor:attachUIModelView(actorView)
        end
        nameText:Show()
        actorView:addBackgroundEffect(gainTypeDef.effect.path, gainTypeDef.effect.posX, gainTypeDef.effect.posY, gainTypeDef.effect.posZ)
        self.actor:update(0.1)
        StartShareOnGetItem(param.shareType, param.id, shareUrl, "", shareContent)
      end)
    else
      self.actor:update(0.1)
      StartShareOnGetItem(param.shareType, param.id, shareUrl, "", shareContent)
    end
  else
    self.bg:Show()
    self.p1NameBkg:Show()
    if param.gainType == self.define.gainType.mount then
      if self.needSaveRideId and self.needSaveRideId >= 3486 and self.needSaveRideId <= 3487 then
        self.actorViewScale = 1.2
      elseif self.needSaveRideId and self.needSaveRideId >= 3490 and self.needSaveRideId <= 3493 then
        self.actorViewScale = 0.2
      elseif self.needSaveRideId and self.needSaveRideId >= 3495 and self.needSaveRideId <= 3501 then
        self.actorViewScale = 0.3
      elseif self.needSaveRideId and self.needSaveRideId >= 3478 and self.needSaveRideId <= 3480 then
        self.actorViewScale = 0.35
      end
    end
    self.actor:setScale(gainTypeDef.actorScale * self.actorViewScale)
    actorView:playActorAnim(gainTypeDef.animId, 0)
    self.shareTab.model = param.id
    self.shareTab.index = param.index or 1
    actorView:SetPoint("center", parentName, "center", 0, -70)
    self:GetChild("NameBkg", self.panel1):SetPoint("bottom", parentName, "bottom", 0, -125)
    confirmBtn:Show()
    shareBtn:Show()
    titleText:Show()
    titleBkg:Show()
  end
end

function ShopGainView:ShowPanel2(param, partShowIndex)
  self.panel1:Hide()
  self.panel2:Show()
  self.bg:Show()
  local gainTypeDef = self.define.gainTypeDef[param.gainType]
  self.actorViewScale = gainTypeDef.actorViewScale
  getglobal("ShopGainPanel1TreasureSkinInfoLayer"):Hide()
  if param.gainType == self.define.gainType.customSkin then
    local partId = param.id[partShowIndex]
    local titleText = self:GetChild("Title", self.panel2)
    local titleBg = self:GetChild("TitleBkg", self.panel2)
    local iconBg = self:GetChild("IconBkg", self.panel2)
    iconBg:Show()
    titleText:Show()
    titleBg:Show()
    local lvText = self:GetChild("Lv", self.panel2)
    local lvBg = self:GetChild("LvBg", self.panel2)
    lvText:Hide()
    lvBg:Hide()
    local nameText = self:GetChild("Name", self.panel2)
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if partDef ~= nil then
      local partName = ""
      if partDef.AstringID ~= "" then
        local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
        if itemDef then
          partName = itemDef.Name
        end
      end
      local title = GetS(gainTypeDef.titleId, partName)
      titleText:SetText(title)
      nameText:SetText(partName)
    end
    if param.tips and string.len(param.tips) > 0 then
      self.p2Tips:SetText(param.tips)
      self.p2Tips:Show()
      self.p2TipsBkg:Show()
    else
      self.p2Tips:Hide()
      self.p2TipsBkg:Hide()
    end
    local tex = self:GetChild("Icon", self.panel2)
    if partDef then
      local path = string.format(gainTypeDef.texPath, partDef.ModelID)
      tex:SetTexture(path)
    end
    local actorView = self:GetChild("View", self.panel2)
    actorView:playActorAnim(gainTypeDef.animId, 0)
    actorView:stopEffect(gainTypeDef.effect.stopId, 0)
    actorView:addBackgroundEffect(gainTypeDef.effect.path, gainTypeDef.effect.posX, gainTypeDef.effect.posY, gainTypeDef.effect.posZ)
    GetMusicManager():PlaySound2D(gainTypeDef.sound, 1)
  elseif param.gainType == self.define.gainType.activeGenius then
    local titleText = self:GetChild("Title", self.panel2)
    local titleBg = self:GetChild("TitleBkg", self.panel2)
    local iconBg = self:GetChild("IconBkg", self.panel2)
    iconBg:Hide()
    titleText:Hide()
    titleBg:Hide()
    local nameText = self:GetChild("Name", self.panel2)
    local gType = param.gType
    local gLv = param.gLv or 1
    if gLv == 1 then
      nameText:SetText(GetS(111340))
    else
      nameText:SetText(GetS(111339))
    end
    if param.tips and string.len(param.tips) > 0 then
      self.p2Tips:SetText(param.tips)
      self.p2Tips:Show()
      self.p2TipsBkg:Show()
    else
      self.p2Tips:Hide()
      self.p2TipsBkg:Hide()
    end
    local tex = self:GetChild("Icon", self.panel2)
    local geniusIconPath = GetInst("GeniusMgr"):GetGeniusIconByTypeAndLv(gType, gLv)
    if geniusIconPath then
      tex:SetTexture(geniusIconPath)
    end
    local lvText = self:GetChild("Lv", self.panel2)
    local lvBg = self:GetChild("LvBg", self.panel2)
    lvText:Show()
    lvBg:Show()
    lvText:SetText("Lv" .. gLv)
    local actorView = self:GetChild("View", self.panel2)
    actorView:playActorAnim(gainTypeDef.animId, 0)
    actorView:stopEffect(gainTypeDef.effect.stopId, 0)
    actorView:addBackgroundEffect(gainTypeDef.effect.path, gainTypeDef.effect.posX, gainTypeDef.effect.posY, gainTypeDef.effect.posZ)
    GetMusicManager():PlaySound2D(gainTypeDef.sound, 1)
  end
end

function ShopGainView:ShowPanel3(param)
  self.panel1:Hide()
  self.panel2:Show()
  self.bg:Show()
  if param.gainType == self.define.gainType.adCustomSkin then
    local gainTypeDef = self.define.gainTypeDef[param.gainType]
    local titleText = self:GetChild("Title", self.panel2)
    local titleBg = self:GetChild("TitleBkg", self.panel2)
    local iconBg = self:GetChild("IconBkg", self.panel2)
    iconBg:Show()
    titleText:Show()
    titleBg:Show()
    local lvText = self:GetChild("Lv", self.panel2)
    local lvBg = self:GetChild("LvBg", self.panel2)
    lvText:Hide()
    lvBg:Hide()
    local nameText = self:GetChild("Name", self.panel2)
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(param.partId)
    if partDef ~= nil then
      local partName = ""
      if partDef.AstringID ~= "" then
        local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
        if itemDef then
          partName = itemDef.Name
        end
      end
      local title = ""
      if param.days == nil or param.days < 0 or param.days == 3 then
        title = GetS(gainTypeDef.titleId[1], partName)
      else
        local days = 0
        if param.days == 1 then
          days = 7
        elseif param.days == 2 then
          days = 30
        elseif param.days == 4 then
          days = 1
        end
        if param.num then
          days = days * param.num
        end
        title = GetS(gainTypeDef.titleId[2], partName, days)
      end
      titleText:SetText(title)
      nameText:SetText(partName)
    end
    local tex = self:GetChild("Icon", self.panel2)
    if partDef then
      local path = string.format(gainTypeDef.texPath, partDef.ModelID)
      tex:SetTexture(path)
    end
    local actorView = self:GetChild("View", self.panel2)
    actorView:playActorAnim(gainTypeDef.animId, 0)
    actorView:stopEffect(gainTypeDef.effect.stopId, 0)
    actorView:addBackgroundEffect(gainTypeDef.effect.path, gainTypeDef.effect.posX, gainTypeDef.effect.posY, gainTypeDef.effect.posZ)
    GetMusicManager():PlaySound2D(gainTypeDef.sound, 1)
  end
end

function ShopGainView:UpdateActorView(gainType)
  local actorView
  if gainType ~= self.define.gainType.customSkin then
    actorView = self:GetChild("View", self.panel1)
  else
    actorView = self:GetChild("View", self.panel2)
  end
  local gainTypeDef = self.define.gainTypeDef[gainType]
  if gainType == self.define.gainType.mount then
    if self.needSaveRideId and self.needSaveRideId >= 3486 and self.needSaveRideId <= 3487 then
      actorView:setActorScale(self.actorViewScale, self.actorViewScale, self.actorViewScale)
    elseif self.needSaveRideId and self.needSaveRideId >= 3490 and self.needSaveRideId <= 3493 then
      actorView:setActorScale(self.actorViewScale, self.actorViewScale, self.actorViewScale)
    elseif self.needSaveRideId and self.needSaveRideId >= 3495 and self.needSaveRideId <= 3501 then
      actorView:setActorScale(self.actorViewScale, self.actorViewScale, self.actorViewScale)
    elseif self.needSaveRideId and self.needSaveRideId >= 3478 and self.needSaveRideId <= 3480 then
      actorView:setActorScale(self.actorViewScale, self.actorViewScale, self.actorViewScale)
    else
      if self.actorViewScale < 1 then
        self.actorViewScale = self.actorViewScale + 0.1
      end
      if self.actorViewScale > 1 then
        self.actorViewScale = 1
      end
      local scale = gainTypeDef.actorScale * self.actorViewShowUIScale
      actorView:setActorScale(scale, scale, scale)
    end
  elseif gainType == self.define.gainType.weapon then
    local angle = actorView:getRotateAngle() - 1
    actorView:setRotateAngle(angle)
  else
    if self.actorViewScale < 1 then
      self.actorViewScale = self.actorViewScale + 0.1
    end
    if self.actorViewScale > 1 then
      self.actorViewScale = 1
    end
    local scale = gainTypeDef.actorScale * self.actorViewScale
    actorView:setActorScale(scale, scale, scale)
  end
end

function ShopGainView:ReleaseActor(param)
  if self.actor then
    local actorView = self:GetChild("View", self.panel1)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(self.actor)
    else
      self.actor:detachUIModelView(actorView)
    end
    if param.gainType ~= self.define.gainType.weapon then
      UIActorBodyManager:releaseSkinBodyWithoutCache(self.actor)
    end
    self.actor = nil
  end
end

function ShopGainView:ShowPaintGain(param)
  self.panel1:Hide()
  self.panel2:Show()
  self.bg:Show()
  local gainTypeDef = self.define.gainTypeDef[param.gainType]
  self.actorViewScale = gainTypeDef.actorViewScale
  local titleText = self:GetChild("Title", self.panel2)
  local titleBg = self:GetChild("TitleBkg", self.panel2)
  local iconBg = self:GetChild("IconBkg", self.panel2)
  iconBg:Show()
  titleText:Show()
  titleBg:Show()
  local lvText = self:GetChild("Lv", self.panel2)
  local lvBg = self:GetChild("LvBg", self.panel2)
  lvText:Hide()
  lvBg:Hide()
  local nameText = self:GetChild("Name", self.panel2)
  local itemDef = ItemDefCsv:get(tonumber(param.id))
  if itemDef then
    local title = GetS(gainTypeDef.titleId, itemDef.Name)
    titleText:SetText(title)
    nameText:SetText(itemDef.Name)
  end
  if param.tips and string.len(param.tips) > 0 then
    self.p2Tips:SetText(param.tips)
    self.p2Tips:Show()
    self.p2TipsBkg:Show()
  else
    self.p2Tips:Hide()
    self.p2TipsBkg:Hide()
  end
  local tex = self:GetChild("Icon", self.panel2)
  if itemDef then
    SetItemIcon(tex, param.id)
  end
  local actorView = self:GetChild("View", self.panel2)
  actorView:playActorAnim(gainTypeDef.animId, 0)
  actorView:stopEffect(gainTypeDef.effect.stopId, 0)
  actorView:addBackgroundEffect(gainTypeDef.effect.path, gainTypeDef.effect.posX, gainTypeDef.effect.posY, gainTypeDef.effect.posZ)
  GetMusicManager():PlaySound2D(gainTypeDef.sound, 1)
end

function ShopGainView:ShowBubbleOrEntrySell(param)
  self.panel1:Hide()
  self.panel2:Show()
  self.bg:Show()
  local gainTypeDef = self.define.gainTypeDef[param.gainType]
  self.actorViewScale = gainTypeDef.actorViewScale
  local titleText = self:GetChild("Title", self.panel2)
  local titleBg = self:GetChild("TitleBkg", self.panel2)
  local iconBg = self:GetChild("IconBkg", self.panel2)
  iconBg:Show()
  titleText:Show()
  titleBg:Show()
  local lvText = self:GetChild("Lv", self.panel2)
  local lvBg = self:GetChild("LvBg", self.panel2)
  lvText:Hide()
  lvBg:Hide()
  local nameText = self:GetChild("Name", self.panel2)
  local itemDef = ItemDefCsv:get(tonumber(param.id))
  if itemDef then
    local title = GetS(gainTypeDef.titleId, itemDef.Name)
    titleText:SetText(title)
    nameText:SetText(itemDef.Name)
  end
  if param.tips and string.len(param.tips) > 0 then
    self.p2Tips:SetText(param.tips)
    self.p2Tips:Show()
    self.p2TipsBkg:Show()
  else
    self.p2Tips:Hide()
    self.p2TipsBkg:Hide()
  end
  local tex = self:GetChild("Icon", self.panel2)
  if itemDef then
    SetItemIcon(tex, param.id)
  end
  local actorView = self:GetChild("View", self.panel2)
  actorView:playActorAnim(gainTypeDef.animId, 0)
  actorView:stopEffect(gainTypeDef.effect.stopId, 0)
  actorView:addBackgroundEffect(gainTypeDef.effect.path, gainTypeDef.effect.posX, gainTypeDef.effect.posY, gainTypeDef.effect.posZ)
  GetMusicManager():PlaySound2D(gainTypeDef.sound, 1)
end

function ShopGainView:UpdateTreasureSkinInfo(skinId)
  local ShopDataManager = GetInst("ShopDataManager")
  if ShopDataManager and ShopDataManager.GetTreasureSkinData then
    local data = GetInst("ShopDataManager"):GetTreasureSkinData()
    if data[skinId] then
      getglobal("ShopGainPanel1TreasureSkinInfoLayer"):Show()
      getglobal("ShopGainPanel1TitleBkg"):Hide()
      getglobal("ShopGainPanel1Title"):Hide()
      getglobal("ShopGainPanel1TreasureSkinInfoLayerUuid"):SetText(GetS(30401) .. data[skinId].uuid32)
      getglobal("ShopGainPanel1TreasureSkinInfoLayerUuidBg"):SetTexture("ui/mobile/texture0/bigtex/img_treasure_board.gif")
    else
      getglobal("ShopGainPanel1TreasureSkinInfoLayer"):Hide()
      getglobal("ShopGainPanel1TitleBkg"):Show()
      getglobal("ShopGainPanel1Title"):Show()
    end
  end
end

return ShopGainView
