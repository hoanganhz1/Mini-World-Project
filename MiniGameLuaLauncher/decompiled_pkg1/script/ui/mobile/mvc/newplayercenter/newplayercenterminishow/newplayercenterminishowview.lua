local NewPlayerCenterMiniShowView = Class("NewPlayerCenterMiniShowView", ClassList.UIBaseView)

function NewPlayerCenterMiniShowView:Create(param)
  return ClassList.NewPlayerCenterMiniShowView.new(param)
end

function NewPlayerCenterMiniShowView:Init()
  self.widget = {}
  self.widget.mainView = getglobal(self.define.uiName)
  self.widget.emptyFrame = self:GetChild("EmptyFrame", self.widget.mainView)
  self.emptyTip = self:GetChild("Tip", self.widget.emptyFrame)
  if self.emptyTip then
    self.emptyTip:SetText(GetS(110098))
  end
  self.widget.horseTipFrame = getglobal("NewPlayerCenterMiniShowHorseTipFrame")
  self.widget.horseLeftView = self:GetChild("Left", self.widget.horseTipFrame)
  self.widget.horseRightView = self:GetChild("Right", self.widget.horseTipFrame)
  self.widget.horseRoleView = self:GetChild("RoleView", self.widget.horseLeftView)
  self.widget.horseRightViewShopBuy = self:GetChild("ShopBuy", self.widget.horseRightView)
  self:SetTipDlg(self.widget.horseTipFrame, 215)
  self.widget.dressTipFrame = getglobal("NewPlayerCenterMiniShowDressTipFrame")
  self.widget.dressTipFrameBg = self:GetChild("WhiteBkg", self.widget.dressTipFrame)
  self:SetTipDlg(self.widget.dressTipFrame, 3126)
  self.widget.dressRightView = self:GetChild("Right", self.widget.dressTipFrame)
  self.widget.dressRightBg = self:GetChild("Bg", self.widget.dressRightView)
  self.widget.dressRightBg:SetBlendAlpha(self.define.descBgBlendAlpha)
  self.widget.dressRoleView = self:GetChild("LeftRoleView", self.widget.dressTipFrame)
  self.widget.dressRightViewShopBuy = self:GetChild("ShopBuy", self.widget.dressRightView)
  self.widget.customTipFrame = getglobal("NewPlayerCenterMiniShowCustomTipFrame")
  self:SetTipDlg(self.widget.customTipFrame, 9250)
  self.widget.customRoleView = self:GetChild("LeftRoleView", self.widget.customTipFrame)
  self.widget.customListView = self:GetChild("ListView", self.widget.customTipFrame)
  self.skinActor = nil
  self.actors = {}
  self.avatars = {}
end

function NewPlayerCenterMiniShowView:SetPermission(permission, listType)
  if self.emptyTip then
    if not permission then
      self.emptyTip:SetText(GetS(180001))
    else
      local id_list = {
        110098,
        110098,
        180002,
        180003
      }
      local text_id = id_list[listType] or 110098
      self.emptyTip:SetText(GetS(text_id))
    end
  end
end

function NewPlayerCenterMiniShowView:SetTipDlg(parent, descId)
  if not parent then
    return
  end
  local titleName = self:GetChild("TitleName", parent)
  if titleName then
    titleName:SetPoint("left", titleName:GetParentFrame():GetName(), "left", 33, 0)
    titleName:SetText(GetS(descId))
  end
  local titleIcon = self:GetChild("TitleIcon", parent)
  if titleIcon then
    titleIcon:Hide()
  end
end

function NewPlayerCenterMiniShowView:SetEmptyFrameVisible(visible)
  if not self.widget.emptyFrame then
    return
  end
  visible = visible or false
  if visible then
    self.widget.emptyFrame:Show()
  else
    self.widget.emptyFrame:Hide()
  end
end

function NewPlayerCenterMiniShowView:SetHorseTipFrameVisible(visible)
  if not self.widget.horseTipFrame then
    return
  end
  visible = visible or false
  if visible then
    self.widget.horseTipFrame:Show()
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushUIViewToHistory("NewPlayerCenterMiniShowHorseTipFrame", {
        enableEscapeClose = true,
        onAccelKey_Escape = function()
          self:SetHorseTipFrameVisible(false)
        end
      }, true, true)
    end
  else
    self.widget.horseTipFrame:Hide()
  end
end

function NewPlayerCenterMiniShowView:SetDressTipFrameVisible(visible)
  if not self.widget.dressTipFrame then
    return
  end
  visible = visible or false
  if visible then
    self.widget.dressTipFrame:Show()
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushUIViewToHistory("NewPlayerCenterMiniShowDressTipFrame", {
        enableEscapeClose = true,
        onAccelKey_Escape = function()
          self:SetDressTipFrameVisible(false)
        end
      }, true, true)
    end
  else
    self.widget.dressTipFrame:Hide()
  end
end

function NewPlayerCenterMiniShowView:SetCustomTipFrameVisible(visible)
  if not self.widget.customTipFrame then
    return
  end
  visible = visible or false
  if visible then
    self.widget.customTipFrame:Show()
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushUIViewToHistory("NewPlayerCenterMiniShowCustomTipFrame", {
        enableEscapeClose = true,
        onAccelKey_Escape = function()
          self:SetCustomTipFrameVisible(false)
        end
      }, true, true)
    end
  else
    self.widget.customTipFrame:Hide()
  end
end

function NewPlayerCenterMiniShowView:SetDressRightViewShopBuyVisible(visible)
  if not self.widget.dressRightViewShopBuy then
    return
  end
  visible = visible or false
  if visible then
    self.widget.dressRightViewShopBuy:Show()
  else
    self.widget.dressRightViewShopBuy:Hide()
  end
end

function NewPlayerCenterMiniShowView:SetHorseRightViewShopBuy(visible)
  if not self.widget.horseRightViewShopBuy then
    return
  end
  visible = visible or false
  if visible then
    self.widget.horseRightViewShopBuy:Show()
  else
    self.widget.horseRightViewShopBuy:Hide()
  end
end

function NewPlayerCenterMiniShowView:RefreshTabDescs(stringIDs)
  if not self.widget.mainView or not stringIDs then
    return
  end
  local tabName
  for index = 1, #stringIDs do
    tabName = self:GetChild("TabBtn" .. index .. "Name", self.widget.mainView)
    if tabName then
      tabName:SetText(GetS(stringIDs[index].strID))
      tabName:GetParentFrame():SetClientID(stringIDs[index].ID)
    end
  end
end

function NewPlayerCenterMiniShowView:RefreshTabViewShow(maxTabNum, selIndex)
  if not self.widget.mainView or not maxTabNum then
    return
  end
  selIndex = selIndex or 1
  maxTabNum = maxTabNum or 3
  local tab, tabName, tabChecked
  for index = 1, maxTabNum do
    tab = self:GetChild("TabBtn" .. index, self.widget.mainView)
    if tab then
      tabName = self:GetChild("Name", tab)
      tabChecked = self:GetChild("Checked", tab)
      if index == selIndex then
        tabName:SetTextColor(76, 76, 76)
        tabChecked:Show()
      else
        tabName:SetTextColor(191, 228, 227)
        tabChecked:Hide()
      end
    end
  end
end

function NewPlayerCenterMiniShowView:RefreshListViewShow(maxListViewNum, selIndex)
  if not self.widget.mainView or not maxListViewNum then
    return
  end
  selIndex = selIndex or 1
  maxListViewNum = maxListViewNum or 3
  local listView
  for index = 1, maxListViewNum do
    listView = self:GetChild("ListView" .. index, self.widget.mainView)
    if listView then
      if selIndex == index then
        listView:Show()
      else
        listView:Hide()
      end
    end
  end
end

function NewPlayerCenterMiniShowView:RefreshListView(index, row)
  if not self.widget.mainView then
    return
  end
  index = index or 1
  row = row or 1
  local listView = self:GetChild("ListView" .. index, self.widget.mainView)
  if listView then
    local listWidth = listView:GetRealWidth2()
    local listHeight = listView:GetRealHeight2()
    listView:initData(listWidth, listHeight, row, 1)
  end
end

function NewPlayerCenterMiniShowView:UpdateSkinGroupTitle(cell, title)
  if type(title) == "number" then
    title = GetS(title)
  end
  self:GetChild("Title", cell):SetText(title)
end

function NewPlayerCenterMiniShowView:UpdateSkinGroupItem(cell, skinGroupDefs, index, avatar, uin)
  if not skinGroupDefs then
    return
  end
  local name = ""
  for i = 1, self.define.skinRowMaxNum do
    local aSkinDef = skinGroupDefs[i]
    local aSkinItem = self:GetChild("Btn" .. i, cell)
    local commonPanel = self:GetChild("Common", aSkinItem)
    local normalPanel = self:GetChild("Normal", aSkinItem)
    local customPanel = self:GetChild("Custom", aSkinItem)
    commonPanel:Show()
    normalPanel:Show()
    customPanel:Hide()
    if aSkinDef then
      aSkinItem:Show()
      aSkinItem:SetClientID(aSkinDef.ID)
      if avatar then
        name = aSkinDef.name
        if name == GetS(9255) then
          name = ""
        end
        self:UpdateAvatarActor(commonPanel, aSkinDef, uin)
      else
        self:UpdateSkinActor(commonPanel, aSkinDef)
        self:UpdateSkinTag(normalPanel, aSkinDef)
        name = aSkinDef.Name
      end
      self:UpdateSkinName(commonPanel, name)
    else
      aSkinItem:Hide()
    end
  end
end

function NewPlayerCenterMiniShowView:UpdateSkinActor(commonPanel, skinDef)
  if not commonPanel then
    return
  end
  local actorViewDef = self.define.actorViewCfgs
  local actorView = self:GetChild("ActorView", commonPanel)
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
    self.actors[actorView:GetName()] = nil
  end
  if skinDef then
    actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
    actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
    actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
    actorView:Show()
    local actor = UIActorBodyManager:getSkinBody(skinDef.ID, false)
    if actor then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(actorView, 0, false)
      end
      if skinDef.WindowScale and 0 < skinDef.WindowScale then
        actor:setScale(skinDef.WindowScale)
      else
        actor:setScale(actorViewDef.actorScale)
      end
    end
    self.actors[actorView:GetName()] = {
      actor = actor,
      actorView = actorView,
      actorId = skinDef.ID
    }
    self:GetChild("ActorShadow", commonPanel):Show()
  end
end

function NewPlayerCenterMiniShowView:UpdateAvatarActor(commonPanel, seatInfo, uin)
  if not commonPanel then
    return
  end
  local actorView = self:GetChild("ActorView", commonPanel)
  self:SetAvatarView(actorView, seatInfo, uin)
  self:GetChild("ActorShadow", commonPanel):Show()
end

function NewPlayerCenterMiniShowView:ApplyAvatarParts(actView, actor, seatInfo, uin)
  local style = seatInfo.texture
  local color = {}
  local id = {}
  local skins = {}
  if seatInfo and seatInfo.skin then
    skins = seatInfo.skin
  end
  for k, v in pairs(skins) do
    local partId = v.ModelID
    if v.skin and v.skin.Data and v.skin.Data.DyeInfo then
      local colorInfo = {}
      colorInfo.color = v.skin.Data.DyeInfo
      colorInfo.partId = v.skin.ModelID
      colorInfo.partType = v.skin.Part
      table.insert(color, colorInfo)
    end
    table.insert(id, partId)
  end
  local styleParam
  if style then
    local param = {}
    param.styleInfo = style
    param.body = actor
    param.isAsyn = true
    param.asynInterval = 0.05
    styleParam = param
  end
  local colorParam
  if color then
    local param = {}
    param.colorInfo = color
    param.body = actor
    param.isAsyn = true
    param.asynInterval = 0.05
    colorParam = param
  end
  local seatID = seatInfo.ID
  local seatType = GetInst("ShopDataManager"):GetSeatTypeById(seatID)
  local code, texPath
  local texInfo = GetInst("ShopService"):GetTextureInfo(uin, seatID)
  if seatType == self.define.seatType.ar and seatInfo.texture and seatInfo.texture.Path then
    local checked = -1
    if texInfo then
      checked = GetInst("ShopService"):GetARTexCheckResult(texInfo, seatInfo.texture.Path)
    end
    if checked == -1 then
      code = 1
      texPath = seatInfo.texture.Path
    else
      code, texPath = GetInst("ShopService"):VerifyARTexture(uin, seatID)
    end
    GetInst("AvatarBodyManager"):SetARTexPaht({
      body = actor,
      code = code,
      uin = uin,
      path = texPath
    })
  end
  if seatType == self.define.seatType.ar then
    code = -1
    if texInfo then
      code = GetInst("ShopService"):GetARTexCheckResult(texInfo, seatInfo.texture and seatInfo.texture.Path or "")
    end
    if GetInst("ShopService"):IsAllDefaultPart(seatInfo, texInfo, code) then
      GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAll = true})
    else
      GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAllEmpty = true})
    end
  else
    GetInst("AvatarBodyManager"):DelSkinPart({isAll = true, body = actor})
  end
  if #id ~= 0 then
    if seatType == self.define.seatType.ar then
      code = -1
      if texInfo then
        code = GetInst("ShopService"):GetARTexCheckResult(texInfo, seatInfo.texture and seatInfo.texture.Path or "")
      end
      if GetInst("ShopService"):IsAllDefaultPart(seatInfo, texInfo, code) then
        for k, v in pairs(id) do
          if GetInst("ShopService"):CheckSkinPartRes(v, actor, nil, nil) == ErrorCode.OK then
            GetInst("AvatarBodyManager"):AddSkinPart({
              id = v,
              body = actor,
              actorView = actView,
              isAsyn = true,
              asynInterval = 0.5,
              style = styleParam,
              color = colorParam
            })
          end
        end
      else
        for k, v in pairs(id) do
          if GetInst("ShopService"):CheckSkinPartRes(v, actor, nil, nil) == ErrorCode.OK then
            GetInst("AvatarBodyManager"):AddSkinPart({
              id = v,
              body = actor,
              actorView = actView,
              isAsyn = true,
              asynInterval = 0.5,
              style = styleParam,
              color = colorParam,
              isClearEmpty = false
            })
          end
        end
      end
    else
      for k, v in pairs(id) do
        if GetInst("ShopService"):CheckSkinPartRes(v, actor, nil, nil) == ErrorCode.OK then
          GetInst("AvatarBodyManager"):AddSkinPart({
            id = v,
            body = actor,
            actorView = actView,
            isAsyn = true,
            asynInterval = 0.5,
            style = styleParam,
            color = colorParam
          })
        end
      end
    end
  else
    if seatType == self.define.seatType.ar then
      code = -1
      if texInfo then
        code = GetInst("ShopService"):GetARTexCheckResult(texInfo, seatInfo.texture and seatInfo.texture.Path or "")
      end
      if GetInst("ShopService"):IsAllDefaultPart(seatInfo, texInfo, code) then
        GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAll = true})
      else
        GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAllEmpty = true})
      end
    end
    if styleParam then
      GetInst("AvatarBodyManager"):SetSkinStyle(styleParam)
    end
  end
end

function NewPlayerCenterMiniShowView:UpdateSkinName(commonPanel, name)
  if not commonPanel then
    return
  end
  if name and name ~= "" then
    self:GetChild("NameBg", commonPanel):Show()
    self:GetChild("Name", commonPanel):Show()
    self:GetChild("Name", commonPanel):SetText(name)
  else
    self:GetChild("NameBg", commonPanel):Hide()
    self:GetChild("Name", commonPanel):Hide()
  end
end

function NewPlayerCenterMiniShowView:UpdateSkinTag(normalPanel, skinDef)
  if not normalPanel then
    return
  end
  local tag = self:GetChild("Tag", normalPanel)
  local tagDef = GetInst("ShopDataManager").define
  local tagTypeDef = GetInst("ShopConfig").define.skinTagType
  local limitTag = self:GetChild("LimitTag", normalPanel)
  local limitName = self:GetChild("Name", limitTag)
  local discount = 0
  local days = 0
  local startTime = 0
  if MiniLobby_FindLimitSkinDiscount then
    discount, days, startTime = MiniLobby_FindLimitSkinDiscount(skinDef.ID)
  end
  if discount ~= 0 then
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime == 0 then
      limitTag:Show()
    else
      limitTag:Hide()
    end
    self:ShowLimitDiscountDays(limitName, days, startTime)
    tag:Hide()
  else
    limitTag:Hide()
    if skinDef.Tag == tagDef.skinLimitSaleTag then
      local curTime = AccountManager:getSvrTime()
      if 0 < skinDef.LimitBeginTime and curTime < skinDef.LimitEndTime and curTime > skinDef.LimitBeginTime then
        tag:Show()
        local limitTime = skinDef.LimitEndTime - curTime
        local day = math.floor(limitTime / self.define.dayTimeBase)
        self:GetChild("Bg", tag):SetTexUV(tagTypeDef[skinDef.Tag].pic)
        self:GetChild("Name", tag):SetText(GetS(tagTypeDef[skinDef.Tag].nameId, day))
      else
        tag:Hide()
      end
    elseif skinDef.Tag == tagDef.skinHotSaleTag then
      tag:Show()
      self:GetChild("Bg", tag):SetTexUV(tagTypeDef[skinDef.Tag].pic)
      self:GetChild("Name", tag):SetText(GetS(tagTypeDef[skinDef.Tag].nameId))
    elseif skinDef.Tag == tagDef.skinSpecialPriceTag then
      tag:Show()
      self:GetChild("Bg", tag):SetTexUV(tagTypeDef[skinDef.Tag].pic)
      self:GetChild("Name", tag):SetText(GetS(tagTypeDef[skinDef.Tag].nameId))
    elseif skinDef.Tag == tagDef.skinCollectionTag then
      tag:Show()
      self:GetChild("Bg", tag):SetTexUV(tagTypeDef[skinDef.Tag].pic)
      self:GetChild("Name", tag):SetText(GetS(tagTypeDef[skinDef.Tag].nameId))
    else
      tag:Hide()
    end
  end
end

function NewPlayerCenterMiniShowView:UpdateMountGroupItem(cell, horseIds, rideHorseTagList)
  if not rideHorseTagList then
    return
  end
  for i = 1, self.define.mountRowMaxNum do
    local mountItem = self:GetChild("Btn" .. i, cell)
    local horseId = horseIds[i]
    if horseId then
      mountItem:Show()
      local level = 1
      level = AccountManager:getAccountData():getHorseLevel(horseId)
      if level == -1 then
        level = 1
      end
      mountItem:SetClientUserData(0, horseId)
      mountItem:SetClientUserData(1, level)
      local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
      if storeHorseDef ~= nil then
        local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
        local icon = self:GetChild("Icon", mountItem)
        local name = self:GetChild("Name", mountItem)
        print("storeHorseDef.HeadID", storeHorseDef.HeadID)
        icon:SetTexture("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
        name:SetText(monsterDef.Name)
        local maxTag = self:GetHorseMaxTag(horseId, rideHorseTagList)
        self:UpdateHorseTag(mountItem, horseId, rideHorseTagList, maxTag)
        local HorseIdAndLv = storeHorseDef.BaseHorseID + level
        local HorseTag = storeHorseDef.HorseTag or nil
        self:UpdateHorseQua(mountItem, HorseIdAndLv, rideHorseTagList, HorseTag)
      end
    else
      mountItem:Hide()
    end
  end
end

function NewPlayerCenterMiniShowView:FindHorseTag(horseId, rideHorseTagList)
  for i = 1, #rideHorseTagList do
    if rideHorseTagList[i].horseid == horseId then
      return true, rideHorseTagList[i]
    end
  end
  return false, nil
end

function NewPlayerCenterMiniShowView:GetHorseMaxTag(horseId, rideHorseTagList)
  local maxTag = 0
  local tagTab = {}
  for i = 1, self.define.horselevelCount do
    local newHorseID = horseId + i
    local storeHorseDef = DefMgr:getStoreHorseByID(newHorseID)
    if storeHorseDef and horseId == storeHorseDef.BaseHorseID then
      local ishow, tagInfo = self:FindHorseTag(newHorseID, rideHorseTagList)
      if ishow then
        local tag = tagInfo.tag
        if tag == 2 then
          tag = 104
        elseif tag == 3 then
          tag = 103
        elseif tag == 4 then
          tag = 102
        elseif tag == 1 then
          tag = 101
        end
        table.insert(tagTab, tag)
      end
    end
  end
  if tagTab and next(tagTab) then
    table.sort(tagTab, function(a, b)
      return b < a
    end)
    maxTag = tagTab[1]
    if maxTag == 104 then
      maxTag = 2
    elseif maxTag == 103 then
      maxTag = 3
    elseif maxTag == 102 then
      maxTag = 4
    elseif maxTag == 101 then
      maxTag = 1
    end
  end
  return maxTag
end

function NewPlayerCenterMiniShowView:UpdateHorseTag(item, horseId, rideHorseTagList, maxTag)
  local tagFrame = self:GetChild("Tag", item)
  local tag
  if maxTag then
    tag = maxTag
    if tag == 1 or tag == 2 or tag == 3 or tag == 4 then
      tagFrame:Show()
      self:GetChild("TagBg", tagFrame):SetTexUV(self.define.HorseTag[tag].uvName)
      self:GetChild("Name", tagFrame):SetText(self.define.HorseTag[tag].name)
    else
      tagFrame:Hide()
    end
  else
    local ishow, tagInfo = self:FindHorseTag(horseId, rideHorseTagList)
    if ishow then
      local tag = tagInfo.tag
      if tag == 1 or tag == 2 or tag == 3 or tag == 4 then
        tagFrame:Show()
        self:GetChild("TagBg", tagFrame):SetTexUV(self.define.HorseTag[tag].uvName)
        self:GetChild("Name", tagFrame):SetText(self.define.HorseTag[tag].name)
      else
        tagFrame:Hide()
      end
    else
      tagFrame:Hide()
    end
  end
end

function NewPlayerCenterMiniShowView:UpdateHorseQua(item, HorseIdAndLv, rideHorseTagList, HorseTag)
  local tag = self:FindHorseQua(HorseIdAndLv, rideHorseTagList) or HorseTag
  local quaFrame = self:GetChild("Qua", item)
  if not tag or tag < 1 or 4 < tag then
    quaFrame:Hide()
  else
    quaFrame:Show()
    self:GetChild("QuaBg", quaFrame):SetTexUV(self.define.HorseQua[tag].uvName)
    self:GetChild("Name", quaFrame):SetText(self.define.HorseQua[tag].name)
  end
end

function NewPlayerCenterMiniShowView:FindHorseQua(horseIdAndLv, rideHorseTagList)
  local qua = 0
  for i = 1, #rideHorseTagList do
    if rideHorseTagList[i].horseid == horseIdAndLv then
      qua = rideHorseTagList[i].horseTag
      break
    end
  end
  return qua
end

function NewPlayerCenterMiniShowView:UpdateRideTipFrameShowState(horseId, previewLevel)
  if not self.widget.horseRightView then
    return
  end
  local level = previewLevel
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if storeHorseDef then
    local horseDef = DefMgr:getHorseDef(storeHorseDef.BaseHorseID + level)
    local hp = self:GetChild("Hp", self.widget.horseRightView)
    local speed = self:GetChild("Speed", self.widget.horseRightView)
    local jump = self:GetChild("Jump", self.widget.horseRightView)
    hp:SetText(horseDef.MinHP)
    speed:SetText(horseDef.MinLandSpeed)
    jump:SetText(horseDef.MinJumpHeight)
    local skillList = self:GetChild("SkillList", self.widget.horseRightView)
    skillList:resetOffsetPos()
    local PanelNeedShowItemCount = 0
    local y = 0
    for i = 1, 4 do
      local skill = self:GetChild("Skill" .. i, skillList)
      if 0 < storeHorseDef.Skill[i - 1] then
        skill:Show()
        skill:SetPoint("topleft", self:GetChild("Plane", skillList):GetName(), "topleft", 0, y)
        PanelNeedShowItemCount = PanelNeedShowItemCount + 1
        local normal = self:GetChild("Normal", skill)
        local desc = self:GetChild("Desc", skill)
        local horseAbilityDef = DefMgr:getHorseAbilityDef(storeHorseDef.Skill[i - 1])
        if horseAbilityDef ~= nil then
          normal:SetTexture("ui/rideskillicons/" .. horseAbilityDef.Icon .. ".png")
        end
        local text = "" .. horseAbilityDef.Name .. "\239\188\154" .. horseAbilityDef.Desc
        desc:SetText(text)
        local width = desc:GetTextExtentWidth(text)
        local height = desc:GetTextExtentHeight(text)
        local scale = height / 19
        local sizeHeight = math.ceil(width / 260 / scale) * 19
        desc:SetSize(260, sizeHeight)
        y = PanelNeedShowItemCount * 110
      else
        skill:Hide()
      end
    end
    if PanelNeedShowItemCount == 4 then
      self:GetChild("Plane", skillList):SetSize(378, PanelNeedShowItemCount * 90 + 60)
      self:GetChild("Plane", skillList):SetPoint("top", skillList:GetName(), "top", 0, 0)
    else
      self:GetChild("Plane", skillList):SetSize(378, 335)
    end
  end
end

function NewPlayerCenterMiniShowView:UpdateWeaponGroupItem(cell, weaponGroupDefs, index, avatar, uin)
  if not weaponGroupDefs then
    return
  end
  for i = 1, self.define.weaponRowMaxNum do
    local weaponItem = self:GetChild("Btn" .. i, cell)
    local weaponDef = weaponGroupDefs[i]
    if weaponDef then
      weaponItem:Show()
      weaponItem:SetClientID(weaponDef.SkinID)
      local name = self:GetChild("Name", weaponItem)
      name:SetText(weaponDef.Name)
      local bg = self:GetChild("Bg", weaponItem)
      if self.define.weaponCellBg[weaponDef.Level] then
        bg:SetTexUV(self.define.weaponCellBg[weaponDef.Level])
      else
        bg:SetTexUV(self.define.weaponCellBg[1])
      end
      local icon = self:GetChild("Icon", weaponItem)
      local path = string.format(self.define.weaponSort.iconPath, weaponDef.Photo)
      icon:SetTexture(path)
      local experienceLimit = self:GetChild("ExperienceLimit", weaponItem)
      local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
      if 0 < weaponSkinTime then
        local leftTime = weaponSkinTime - AccountManager:getSvrTime()
        if 0 < leftTime then
          experienceLimit:Show()
        else
          experienceLimit:Hide()
        end
      else
        experienceLimit:Hide()
      end
    else
      weaponItem:Hide()
    end
  end
end

function NewPlayerCenterMiniShowView:GetTipHorseRoleView()
  return self.widget.horseRoleView
end

function NewPlayerCenterMiniShowView:GetTipDressRoleView()
  return self.widget.dressRoleView
end

function NewPlayerCenterMiniShowView:GetTipCustomRoleView()
  return self.widget.customRoleView
end

function NewPlayerCenterMiniShowView:GetTipWeaponRoleView()
  return self.widget.dressTipFrame
end

function NewPlayerCenterMiniShowView:DetachUIModelView(horseId, haveUseLevel)
  if not self.widget.horseRoleView then
    return
  end
  if not horseId then
    return
  end
  haveUseLevel = haveUseLevel or 1
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + haveUseLevel)
  if storeHorseDef then
    local horse = UIActorBodyManager:getHorseBody(horseId + haveUseLevel, false)
    if horse then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.widget.horseRoleView:detachActorBody(horse)
      else
        horse:detachUIModelView(self.widget.horseRoleView)
      end
    end
  end
end

function NewPlayerCenterMiniShowView:UpdateRideLeftUI(horseId, haveUseLevel)
  if not self.widget.horseRoleView then
    return
  end
  if not horseId then
    return
  end
  haveUseLevel = haveUseLevel or 1
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + haveUseLevel)
  local StoreFrameRoleView = self.widget.horseRoleView
  if storeHorseDef then
    local horse = UIActorBodyManager:getHorseBody(horseId + haveUseLevel, false)
    repeat
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        StoreFrameRoleView:attachActorBody(horse, 0, false)
      else
        horse:attachUIModelView(StoreFrameRoleView, 0, false)
      end
      StoreFrameRoleView:setRotateAngle(40)
      StoreFrameRoleView:playActorAnim(100108, 0)
      GetMusicManager():PlayStoreSound2D("sounds/storehorse/" .. storeHorseDef.Sound .. ".ogg")
      do break end -- pseudo-goto
      StoreFrameRoleView:playActorAnim(100100, 0)
    until true
    local monsterDef = MonsterCsv:get(horseId + haveUseLevel)
    if monsterDef ~= nil and monsterDef.Effect ~= nil and monsterDef.Effect ~= "" then
      StoreFrameRoleView:playEffect(monsterDef.Effect, 0)
    else
      StoreFrameRoleView:playEffect(1038, 0)
    end
    local def_scale = 0.5
    horse:setScale(def_scale)
  end
end

function NewPlayerCenterMiniShowView:SetActorViewWithoutCache(roleView, skinDef)
  if not skinDef or not roleView then
    return
  end
  local actorView = roleView
  local actorViewDef = self.define.actorViewCfgs
  local body = actorView:getActorBody()
  body = tolua.cast(body, "ActorBody")
  if body then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(body, 0)
    else
      body:detachUIModelView(actorView, 0)
    end
  end
  if self.skinActor then
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.skinActor)
    self.skinActor = nil
  end
  actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  self.skinActor = UIActorBodyManager:getSkinBodyWithoutCache(skinDef.ID)
  if self.skinActor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(self.skinActor, 0, false)
    else
      self.skinActor:attachUIModelView(actorView, 0, false)
    end
    self.skinActor:setAnimSwitchIsCall(true)
    self.skinActor:setScale(actorViewDef.actorScale1)
  end
  threadpool:work(function()
    threadpool:wait(0.01)
    actorView:playActorAnim(100108, 0)
  end)
  actorView:playEffect(1038, 0)
  if skinDef.ShowTimeEffect ~= nil then
    actorView:playEffect(skinDef.ShowTimeEffect, 0)
  end
  self:setPlayingEnterAnim(true)
end

function NewPlayerCenterMiniShowView:SetAvatarView(roleView, seatInfo, uin, isTip)
  if not roleView then
    return
  end
  local actorView = roleView
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
    self.avatars[actorView:GetName()] = nil
  end
  local actorViewDef = self.define.actorViewCfgs
  if seatInfo then
    actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
    actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
    actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
    actorView:Show()
    local actor
    local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo)
    if 0 < skin_id then
      actor = UIActorBodyManager:getSkinBody(skin_id)
    elseif isTip then
      actor = UIActorBodyManager:getAvatarBody(self.define.actorViewCfgs.actorId, false)
    else
      actor = UIActorBodyManager:getAvatarBody(seatInfo.ID, false)
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actor, 0, false)
      actor:playAnimBySeqId(0)
    else
      actor:attachUIModelView(actorView, 0, false)
    end
    actor:addAnimModel(2)
    actor:setBodyType(3)
    self:ApplyAvatarParts(actorView, actor, seatInfo, uin)
    actor:setScale(actorViewDef.actorScale1)
    if isTip then
      self.avatars[actorView:GetName()] = {
        actor = actor,
        actorView = actorView,
        actorId = self.define.actorViewCfgs.actorId
      }
    else
      self.avatars[actorView:GetName()] = {
        actor = actor,
        actorView = actorView,
        actorId = seatInfo.ID
      }
    end
  end
end

function NewPlayerCenterMiniShowView:SetDressActorView(skinDef)
  self:SetActorViewWithoutCache(self.widget.dressRoleView, skinDef)
end

function NewPlayerCenterMiniShowView:SetDressSkinDesc(skinDef)
  if not self.widget.dressRightView then
    return
  end
  local bgPath = self.define.bgDefaultPath
  if skinDef and skinDef.BackgroundPic ~= "" then
    bgPath = string.format(self.define.bgConfigPath, skinDef.BackgroundPic)
  end
  self.widget.dressTipFrameBg:SetTexture(bgPath)
  local descDef = self.define.dressTipDesc
  self:GetChild("Name", self.widget.dressRightView):SetText(skinDef.Name)
  self:GetChild("Desc", self.widget.dressRightView):SetText(skinDef.Desc, descDef.descColor[1], descDef.descColor[2], descDef.descColor[3])
  local gifLogo = self.define.gifLogoPath .. "/" .. skinDef.GifLogo .. ".gif"
  if skinDef.GifLogo and skinDef.GifLogo ~= "" then
    self:GetChild("IP1", self.widget.dressRightView):SetTexture(gifLogo)
    self:GetChild("IP1", self.widget.dressRightView):Show()
  else
    self:GetChild("IP1", self.widget.dressRightView):Hide()
  end
  local effectNum = 0
  local height = descDef.featureHeight
  local y = descDef.featureOffset
  for i = 1, descDef.maxFeatureNum do
    local tips = self:GetChild("FeatureTips" .. i, self.widget.dressRightView)
    tips:SetPoint("topleft", self.widget.dressRightView:GetName() .. "FeatureTips", "topleft", 0, y)
    y = y + height
    local iconName, effectDesc = skinDef["EffectIcon" .. i], skinDef["EffectDesc" .. i]
    if iconName ~= nil and iconName ~= "" then
      effectNum = effectNum + 1
      tips:Show()
      local icon = self:GetChild("Icon", tips)
      local desc = self:GetChild("Desc", tips)
      icon:SetTexture("ui/skineffecticons/" .. iconName .. ".png")
      desc:SetText(effectDesc)
    else
      tips:Hide()
    end
  end
end

function NewPlayerCenterMiniShowView:SetCustomActorView(seatInfo, uin)
  self:SetAvatarView(self.widget.customRoleView, seatInfo, uin, true)
end

function NewPlayerCenterMiniShowView:RefreshCustomListView(row)
  if not self.widget.customListView then
    return
  end
  row = row or 1
  local listWidth = self.widget.customListView:GetRealWidth2()
  local listHeight = self.widget.customListView:GetRealHeight2()
  self.widget.customListView:initData(listWidth, listHeight, row, 1)
end

function NewPlayerCenterMiniShowView:UpdateCustomGroupItem(cell, customCfgs)
  if not customCfgs then
    return
  end
  for i = 1, self.define.customRowMaxNum do
    local customDef = customCfgs[i]
    local aSkinItem = self:GetChild("Btn" .. i, cell)
    if customDef then
      aSkinItem:Show()
      self:UpdatePartCellIcon(aSkinItem, customDef)
      self:UpdatePartCellTag(aSkinItem, customDef)
    else
      aSkinItem:Hide()
    end
  end
end

function NewPlayerCenterMiniShowView:UpdatePartCellIcon(item, partDef)
  local icon = self:GetChild("Icon", item)
  if GetInst("ShopService"):CheckSkinPartRes(partDef.ModelID, nil, icon) == 0 then
    icon:SetTexture(string.format(self.define.customCfgs.part.iconPath, tostring(partDef.ModelID)))
  else
    icon:SetTexture(self.define.customCfgs.part.defaultIconPath)
  end
end

function NewPlayerCenterMiniShowView:UpdatePartCellTag(item, partDef)
  local buyLimitTips = self:GetChild("BuyLimit", item)
  if not buyLimitTips then
    return
  end
  buyLimitTips:Show()
  local def = GetInst("ShopDataManager").define
  local limitState = GetInst("ShopDataManager"):GetSkinPartLimitSaveState(partDef.ModelID)
  if partDef.Tag == def.skinPartActivityGetTag then
    buyLimitTips:SetText(GetS(self.define.activityGetTips))
  else
    buyLimitTips:SetText(GetS(self.define.shopBuyTips))
  end
end

function NewPlayerCenterMiniShowView:DetachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actor and v.actorView and v.actorId then
      local body = v.actorView:getActorBody()
      if body then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          v.actorView:detachActorBody(body)
        else
          body:detachUIModelView(v.actorView)
        end
      end
    end
  end
  for k, v in pairs(self.avatars) do
    if v and v.actor and v.actorView and v.actorId then
      local body = v.actorView:getActorBody()
      if body then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          v.actorView:detachActorBody(body)
        else
          body:detachUIModelView(v.actorView)
        end
      end
    end
  end
  self.actors = {}
  self.avatars = {}
  local actorView = self.widget.dressRoleView
  local body = actorView:getActorBody()
  if body then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(body, 0)
    else
      body:detachUIModelView(actorView, 0)
    end
  end
  if self.skinActor then
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.skinActor)
    self.skinActor = nil
  end
end

function NewPlayerCenterMiniShowView:isPlayingEnterAnim()
  return self.m_isPlayingEnterAnim
end

function NewPlayerCenterMiniShowView:setPlayingEnterAnim(bValue)
  self.m_isPlayingEnterAnim = bValue
end
