local NewPlayerCenterWardrobeView = Class("NewPlayerCenterWardrobeView", ClassList.UIBaseView)

function NewPlayerCenterWardrobeView:Create(param)
  return ClassList.NewPlayerCenterWardrobeView.new(param)
end

function NewPlayerCenterWardrobeView:Init()
  self.partListView = getglobal("NewPlayerCenterWardrobePartAvatarListView")
  self.skinListView = getglobal("NewPlayerCenterWardrobePartSkinListView")
  self.tipsTexture = getglobal("NewPlayerCenterWardrobePartTipsTexture")
  self.tipsText = getglobal("NewPlayerCenterWardrobePartTipsText")
  self.saveBtn = getglobal("NewPlayerCenterWardrobeActorSaveBtn")
  self.actorSkins = {}
  self.applySkinActors = {}
  self:InitCustomSkinLibPage()
end

function NewPlayerCenterWardrobeView:InitCustomSkinLibPage()
  local typeSliding = getglobal("NewPlayerCenterWardrobeTypeSliding")
  local y = self.define.dress.offsetY
  for i = 1, #self.define.dress.partTypes do
    local aPartType = self.define.dress.partTypes[i]
    local aPartBtn = self:GetChild("Btn" .. i, typeSliding)
    local aPartName = self:GetChild("Name", aPartBtn)
    local aPartIcon = self:GetChild("Icon", aPartBtn)
    local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
    aPartName:SetText(GetS(aPartType.nameID))
    aPartIcon:SetTexUV(aPartType.icon)
    aPartCheckedIcon:SetTexUV(aPartType.icon)
    aPartBtn:SetPoint("topright", "NewPlayerCenterWardrobeTypeSlidingPlane", "topright", self.define.dress.offsetX, y)
    y = y + self.define.dress.tabHeight
  end
end

function NewPlayerCenterWardrobeView:UpdatePartListView()
  local listViewDef = self.define.partListView
  listViewDef.width = self.partListView:GetRealWidth2()
  listViewDef.height = self.partListView:GetRealHeight2() + 24
  self.partListView:initData(listViewDef.width, listViewDef.height, 0, listViewDef.cellCountOfRow)
end

function NewPlayerCenterWardrobeView:GetPartListView()
  return self.partListView
end

function NewPlayerCenterWardrobeView:ShowListView(isSkin)
  if isSkin then
    self.partListView:Hide()
    self.skinListView:Show()
  else
    self.skinListView:Hide()
    self.partListView:Show()
  end
end

function NewPlayerCenterWardrobeView:InitShowActor()
  self.actorView = getglobal("NewPlayerCenterWardrobeActorPanelView")
  self.skinActor = nil
  local actorViewDef = self.define.actorView
  self.actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  self.actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  self.actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  self.actorView:setRotateAngle(actorViewDef.actorRotateAngle)
  self.saveBtn:Hide()
end

function NewPlayerCenterWardrobeView:InitDefaultAvatar()
  local actor = self.actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(self.actorView)
    end
  end
  local actorViewDef = self.define.actorView
  self.avatarActor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
  self.avatarActor:setBodyType(actorViewDef.actorBodyType)
  self.avatarActor:setScale(actorViewDef.actorScale1)
  self.avatarActor:addAnimModel(actorViewDef.actorAnimType)
  self.avatarActor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.avatarActor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.avatarActor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.avatarActor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.actorView:attachActorBody(self.avatarActor, 0, false)
  else
    self.avatarActor:attachUIModelView(self.actorView, 0, false)
  end
end

function NewPlayerCenterWardrobeView:ClearAllActor()
  local actor = self.actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(self.actorView)
    end
  end
  for k, v in pairs(self.actorSkins) do
    if v and v.actor and v.actorView and v.actorId and MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      v.actorView:detachActorBody()
    else
    end
  end
  local footPrint = UIActorBodyManager:getPointBody(2, false)
  footPrint:stopEffectParticle(true)
  self.actorSkins = {}
  self.applySkinActors = {}
  self.avatarActor = nil
end

function NewPlayerCenterWardrobeView:GetAvatarActor()
  return self.avatarActor
end

function NewPlayerCenterWardrobeView:GetActorView()
  return self.actorView
end

function NewPlayerCenterWardrobeView:initPartTypeTab(data)
  local typeSliding = getglobal("NewPlayerCenterWardrobeTypeSliding")
  for i = 1, #self.define.dress.partTypes do
    local aPartBtn = self:GetChild("Btn" .. i, typeSliding)
    local aPartMask = self:GetChild("Mask", aPartBtn)
    local aPartLock = self:GetChild("Lock", aPartBtn)
    local partType = self.define.dress.partTypes[i].partType
    if 0 < #data[partType] then
      aPartMask:Hide()
      aPartLock:Hide()
    else
      aPartMask:Show()
      aPartLock:Show()
    end
  end
end

function NewPlayerCenterWardrobeView:UpdatePartTypeTab(index, skinPartTypeDefs)
  local typeSliding = getglobal("NewPlayerCenterWardrobeTypeSliding")
  for i = 1, #self.define.dress.partTypes do
    local aPartBtn = self:GetChild("Btn" .. i, typeSliding)
    local aPartName = self:GetChild("Name", aPartBtn)
    local aPartIcon = self:GetChild("Icon", aPartBtn)
    local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
    local aPartNormal = self:GetChild("Normal", aPartBtn)
    local aPartChecked = self:GetChild("Checked", aPartBtn)
    if i == index then
      if 0 < #skinPartTypeDefs then
        aPartIcon:Hide()
        aPartNormal:Hide()
        aPartName:Show()
        aPartCheckedIcon:Show()
        aPartChecked:Show()
        self.tipsTexture:Hide()
        self.tipsText:Hide()
      else
        self.tipsTexture:Show()
        self.tipsText:Show()
        aPartIcon:Show()
        aPartNormal:Show()
        aPartName:Hide()
        aPartCheckedIcon:Hide()
        aPartChecked:Hide()
      end
    else
      aPartName:Hide()
      aPartCheckedIcon:Hide()
      aPartChecked:Hide()
      aPartIcon:Show()
      aPartNormal:Show()
    end
  end
end

function NewPlayerCenterWardrobeView:UpdatePartCell(index, skinPartDefs)
  local index = index + 1
  local cell, uiIndex = self.partListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.partListView:GetName() .. "Item" .. uiIndex
    local templateName = "NewPlayerCenterWardrobeAvatarItemTemplate"
    local tableViewName = self.partListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:SetClientUserData(0, index)
  cell:Show()
  self:UpdateCellAvatar(cell, skinPartDefs[index])
  return cell
end

function NewPlayerCenterWardrobeView:UpdateCellAvatar(cell, partDef)
  if partDef and partDef.ModelID then
    local icon = self:GetChild("Icon", cell)
    self:GetChild("Check", cell):Hide()
    if GetInst("ShopService"):CheckSkinPartRes(partDef.ModelID, nil, icon) == 0 then
      icon:SetTexture(string.format(self.define.part.iconPath, partDef.ModelID))
    else
      icon:SetTexture(self.define.part.defaultIconPath)
    end
  end
end

function NewPlayerCenterWardrobeView:UpdateCellPartStatus(cell, partDef, curPartType, exhibitionData)
  local lastcell = self.partListView:cellAtIndex(self.define.LastSelectIndex - 1)
  if lastcell then
    local check = self:GetChild("Check", lastcell)
    check:Hide()
  end
  if cell then
    local check = self:GetChild("Check", cell)
    check:Show()
    if not self.define.showAvatar then
      self.define.showAvatar = true
      self:InitDefaultAvatar()
    end
    self:ShowSelectActorPart(partDef)
    self:ShowSaveBtn(partDef, curPartType, exhibitionData, self.define.exhibition.showIndex)
  end
end

function NewPlayerCenterWardrobeView:UpdateSkinListView()
  local listViewDef = self.define.skinListView
  listViewDef.width = self.skinListView:GetRealWidth2()
  listViewDef.height = self.skinListView:GetRealHeight2() + 24
  self.skinListView:initData(listViewDef.width, listViewDef.height, 0, listViewDef.cellCountOfRow)
end

function NewPlayerCenterWardrobeView:GetSkinListView()
  return self.skinListView
end

function NewPlayerCenterWardrobeView:UpdateSkinCell(index, skinPartDefs)
  local index = index + 1
  local cell, uiIndex = self.skinListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.skinListView:GetName() .. "Item" .. uiIndex
    local templateName = "NewPlayerCenterWardrobeSkinItemTemplate"
    local tableViewName = self.skinListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:SetClientUserData(0, index)
  cell:Show()
  self:UpdateCellSkin(cell, skinPartDefs[index])
  return cell
end

function NewPlayerCenterWardrobeView:UpdateCellSkin(cell, skinDef)
  local actorViewDef = self.define.actorView
  local actorView = self:GetChild("ActorView", cell)
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
  end
  if skinDef then
    actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
    actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
    actorView:setActorPosition(actorViewDef.actorPosition1[1], actorViewDef.actorPosition1[2], actorViewDef.actorPosition1[3])
    actorView:Show()
    local actor = UIActorBodyManager:getSkinBodyWithoutCache(skinDef.ID)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(actorView, 0, false)
    end
    if skinDef.WindowScale and 0 < skinDef.WindowScale then
      actor:setScale(actorViewDef.actorScale4)
    else
      actor:setScale(actorViewDef.actorScale3)
    end
    self:GetChild("NameBg", cell):Show()
    self:GetChild("Name", cell):Show()
    self:GetChild("Name", cell):SetText(skinDef.Name)
    self:GetChild("Check", cell):Hide()
    self.actorSkins[actorView:GetName()] = {
      actor = actor,
      actorView = actorView,
      actorId = skinDef.ID
    }
  end
end

function NewPlayerCenterWardrobeView:UpdateCellSkinStatus(cell, skinDef, curPartType, exhibitionData)
  local lastcell = self.skinListView:cellAtIndex(self.define.LastSelectIndex - 1)
  if lastcell then
    local check = self:GetChild("Check", lastcell)
    check:Hide()
  end
  if cell then
    local check = self:GetChild("Check", cell)
    check:Show()
    self:ShowSelectActor(skinDef)
    self:ShowSaveBtn(skinDef, curPartType, exhibitionData, self.define.exhibition.showIndex)
  end
end

function NewPlayerCenterWardrobeView:ShowSelectActor(skinDef)
  local actorViewDef = self.define.actorView
  local actor = self.actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(self.actorView)
    end
  end
  local footPrint = UIActorBodyManager:getPointBody(2, false)
  footPrint:stopEffectParticle(true)
  if self.skinActor then
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.skinActor)
    self.skinActor = nil
  end
  self.skinActor = UIActorBodyManager:getSkinBodyWithoutCache(skinDef.ID)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.actorView:attachActorBody(self.skinActor, 0, false)
  else
    self.skinActor:attachUIModelView(self.actorView, 0, false)
  end
  if skinDef.WindowScale and 0 < skinDef.WindowScale then
    self.skinActor:setScale(actorViewDef.actorScale2)
  else
    self.skinActor:setScale(actorViewDef.actorScale1)
  end
end

function NewPlayerCenterWardrobeView:ShowSelectActorPart(partDef)
  GetInst("AvatarBodyManager"):AddSkinPart({
    actorView = self.actorView,
    id = partDef.ModelID,
    asynInterval = 0.1,
    body = self.avatarActor
  })
end

function NewPlayerCenterWardrobeView:ShowSaveBtn(param, curPartType, exhibitionData, showIndex)
  local roleID = AccountManager:getRoleModel()
  local skinID = AccountManager:getRoleSkinModel()
  local seatID = AccountManager:avatar_seat_current()
  if showIndex == 1 then
    if 0 < seatID then
      self.saveBtn:Show()
    elseif 0 < skinID then
      if curPartType == self.define.skinPartType.skin then
        if self.define.curSkinDef.ID == skinID then
          self.saveBtn:Hide()
        else
          self.saveBtn:Show()
        end
      else
        self.saveBtn:Show()
      end
    else
      self.saveBtn:Show()
    end
  elseif exhibitionData then
    local curData = exhibitionData[self.define.exhibition.showIndex]
    if curData then
      if curData.type and curData.type == 0 and curData.infoid and curData.infoid == 0 then
        self.saveBtn:Show()
      elseif curData.type and curData.type == 1 then
        if curPartType == self.define.skinPartType.skin or curPartType == self.define.skinPartType.avatar then
          if curData.infoid == param.ID then
            self.saveBtn:Hide()
          else
            self.saveBtn:Show()
          end
        else
          self.saveBtn:Show()
        end
      elseif curData.type and curData.type == 2 then
        if curPartType == self.define.skinPartType.skin or curPartType == self.define.skinPartType.avatar then
          if skinID == 0 then
            self.saveBtn:Show()
          elseif self.define.curSkinDef.ID == skinID then
            self.saveBtn:Hide()
          else
            self.saveBtn:Show()
          end
        else
          self.saveBtn:Show()
        end
      end
    end
  end
end

function NewPlayerCenterWardrobeView:HideSaveBtn()
  self.saveBtn:Hide()
end

function NewPlayerCenterWardrobeView:ShowExhibition(data)
  local count = 2
  if data then
    count = #data
  end
  local posStarx = 0
  for index = 1, count do
    local itemName = "NewPlayerCenterWardrobeActorExhibitionItem" .. index
    local item = getglobal(itemName)
    if not item then
      item = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, "NewPlayerCenterWardrobeShowTemplate", "NewPlayerCenterWardrobeActorExhibition")
      item:SetClientID(index)
      item:Show()
    end
    if index <= count then
      item:Show()
      item:SetPoint("left", "NewPlayerCenterWardrobeActorExhibition", "left", posStarx, 0)
      local icon = getglobal("NewPlayerCenterWardrobeActorExhibitionItem" .. index .. "Icon")
      if index == self.define.exhibition.showIndex then
        icon:SetTexUV("img_label_page_yellow")
      else
        icon:SetTexUV("img_label_page")
      end
      posStarx = posStarx + self.define.exhibition.itemWidth + self.define.exhibition.offsetX
    else
      item:Hide()
    end
  end
  local allWidth = count * self.define.exhibition.itemWidth + (count - 1) * self.define.exhibition.offsetX
  local offsetX = -allWidth / 2
  getglobal("NewPlayerCenterWardrobeActorExhibition"):SetPoint("bottom", "NewPlayerCenterWardrobeActorSaveBtn", "top", offsetX, -20)
end

function NewPlayerCenterWardrobeView:ShowCurActor(data)
  if data then
    local curData = data[self.define.exhibition.showIndex]
    if next(curData) then
      if curData.type and curData.type == 0 and curData.infoid and curData.infoid == 0 then
        local actor = self.actorView:getActorBody()
        actor = tolua.cast(actor, "ActorBody")
        if actor then
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            self.actorView:detachActorBody(actor)
          else
            actor:detachUIModelView(self.actorView)
          end
        end
        self:InitDefaultAvatar()
      elseif curData.type and curData.type == 1 then
        local actorViewDef = self.define.actorView
        local actor = self.actorView:getActorBody()
        actor = tolua.cast(actor, "ActorBody")
        if actor then
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            self.actorView:detachActorBody(actor)
          else
            actor:detachUIModelView(self.actorView)
          end
        end
        local footPrint = UIActorBodyManager:getPointBody(2, false)
        footPrint:stopEffectParticle(true)
        if self.skinActor then
          UIActorBodyManager:releaseSkinBodyWithoutCache(self.skinActor)
          self.skinActor = nil
        end
        self.skinActor = UIActorBodyManager:getSkinBodyWithoutCache(curData.infoid)
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          self.actorView:attachActorBody(self.skinActor, 0, false)
        else
          self.skinActor:attachUIModelView(self.actorView, 0, false)
        end
        local skinDef = DefMgr:getRoleSkinDef(curData.infoid)
        if skinDef.WindowScale and 0 < skinDef.WindowScale then
          self.skinActor:setScale(actorViewDef.actorScale2)
        else
          self.skinActor:setScale(actorViewDef.actorScale1)
        end
      elseif curData.type and curData.type == 2 then
        local seatId = curData.infoid
        local code, seatInfo = AccountManager:avatar_seat_info(seatId)
        local modelID = {}
        if code == ErrorCode.OK then
          local skinData = seatInfo.skin
          for k, v in pairs(skinData) do
            table.insert(modelID, v.skin.ModelID)
          end
          local actor = self.actorView:getActorBody()
          actor = tolua.cast(actor, "ActorBody")
          if actor then
            if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
              self.actorView:detachActorBody(actor)
            else
              actor:detachUIModelView(self.actorView)
            end
          end
          self:InitDefaultAvatar()
          GetInst("AvatarBodyManager"):AddSkinPart({
            actorView = self.actorView,
            id = modelID,
            asynInterval = 0.1,
            body = self.avatarActor
          })
        end
      end
    else
      self:SetActorBody()
    end
  end
end

function NewPlayerCenterWardrobeView:SetActorBody()
  local actorViewDef = self.define.actorView
  local actor = self.actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(self.actorView)
    end
  end
  local player = GetPlayer2Model()
  if player then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:attachActorBody(player, 0, false)
    else
      player:attachUIModelView(self.actorView, 0, false)
    end
    local skinID = AccountManager:getRoleSkinModel()
    if 0 < skinID then
      local skinDef = DefMgr:getRoleSkinDef(skinID)
      if skinDef.WindowScale and 0 < skinDef.WindowScale then
        player:setScale(actorViewDef.actorScale2)
      else
        player:setScale(actorViewDef.actorScale1)
      end
    else
      player:setScale(actorViewDef.actorScale1)
    end
    player:playAnimBySeqId(actorViewDef.actorAnimId)
  end
end
