local ShopCustomSkinEditView = Class("ShopCustomSkinEditView", ClassList.UIBaseView)

function ShopCustomSkinEditView:Create(param)
  return ClassList.ShopCustomSkinEditView.new(param)
end

function ShopCustomSkinEditView:Init()
  self.titlePanel = getglobal("ShopCustomSkinEditTitle")
  self.titleText = getglobal("ShopCustomSkinEditTitleName")
  self.helpBtn = getglobal("ShopCustomSkinEditHelpBtn")
  self.closeBtn = getglobal("ShopCustomSkinEditCloseBtn")
  self.helpBtnBg = getglobal("ShopCustomSkinEditTitleBkgHelp")
  self.leftPanel = getglobal("ShopCustomSkinEditLeftPanel")
  self.remakeBtn = getglobal("ShopCustomSkinEditLeftPanelRemakeBtn")
  self.rightPanel = getglobal("ShopCustomSkinEditRightPanel")
  self.hideUIBtn = getglobal("ShopCustomSkinEditHideUIBtn")
  self.tabBg = getglobal("ShopCustomSkinEditTabBkg")
  self.centerPanel = getglobal("ShopCustomSkinEditCenterPanel")
  self.actorPanel = getglobal("ShopCustomSkinEditCenterPanelActorPanel")
  self.bottomPanel = getglobal("ShopCustomSkinEditCenterPanelBottomPanel")
  self.styleSettingPanel = getglobal("ShopCustomSkinEditRightPanelPage3StyleSettingPanel")
  self.colorBlocks = getglobal("ShopCustomSkinEditRightPanelPage1ColorBlock")
  self.colorPanel = getglobal("ShopCustomSkinEditRightPanelPage1ColorPanel")
  self.bg = getglobal("ShopCustomSkinEditBg")
  self.bg2 = getglobal("ShopCustomSkinEditBg2")
  if GetClientInfo():isPC() then
    local icon = self:GetChild("Icon", self.remakeBtn)
    icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    icon:SetTexUV("icon_open")
    icon:SetPoint("left", "ShopCustomSkinEditLeftPanelRemakeBtn", "left", 17, 0)
    local label = self:GetChild("RemakeBtnName", self.leftPanel)
    label:SetText(GetS(20340))
  end
  local canEdit = true
  if checkSafetyCustomSkinEdit and not checkSafetyCustomSkinEdit() then
    canEdit = false
  end
  local editNamePanel = self:GetChild("EditName", self.centerPanel)
  if editNamePanel then
    if canEdit then
      editNamePanel:Show()
    else
      editNamePanel:Hide()
    end
    local editBox = self:GetChild("Box", editNamePanel)
    if editBox then
      editBox:enableEdit(canEdit)
    end
  end
end

function ShopCustomSkinEditView:SetTitleText(editType)
  local title = self.define.titles[editType].content
  local offset = self.define.titles[editType].offset
  self.titleText:SetText(title)
  self.titleText:SetAnchorOffset(offset, 0)
end

function ShopCustomSkinEditView:ShowHelpBtn(editType)
  if editType == self.define.editType.arFactory then
    self.helpBtn:Show()
    self.helpBtnBg:Show()
  else
    self.helpBtn:Hide()
    self.helpBtnBg:Hide()
  end
end

function ShopCustomSkinEditView:HideHelpBtn()
  self.helpBtn:Hide()
  self.helpBtnBg:Hide()
end

function ShopCustomSkinEditView:ShowRemakeBtn(editType)
  if editType == self.define.editType.arFactory then
    self.remakeBtn:Show()
  else
    self.remakeBtn:Hide()
  end
end

function ShopCustomSkinEditView:ShowShareBtn(editType)
  if editType == self.define.editType.normal then
    self:GetChild("ShareBtn", self.bottomPanel):Show()
  else
    self:GetChild("ShareBtn", self.bottomPanel):Hide()
  end
end

function ShopCustomSkinEditView:ShowStyleTab(editType)
  if editType == self.define.editType.normal or editType == self.define.editType.plugin then
    self:GetChild("Btn3", self.leftPanel):Hide()
  else
    self:GetChild("Btn3", self.leftPanel):Show()
  end
end

function ShopCustomSkinEditView:ShowBkg(editType)
  if editType == self.define.editType.arFactory then
    self.bg2:Show()
    self.bg:Hide()
  else
    self.bg:Show()
    self.bg2:Hide()
  end
end

function ShopCustomSkinEditView:InitLeftPanel()
  self.tabBg:Hide()
  for i = 1, #self.define.tabs do
    TemplateTabBtn_Init("ShopCustomSkinEditLeftPanelBtn", self.define.tabs, "ShopCustomSkinEditTitle", "topleft", self.define.tabsOffset + 56)
  end
end

function ShopCustomSkinEditView:InitScalePanel(scale)
  local scalePanel = self:GetChild("ScalePanel", self.bottomPanel)
  local var = self:GetChild("Val", scalePanel)
  local bar = self:GetChild("Bar", scalePanel)
  local scale = string.format("%.1f", scale)
  var:SetText(scale .. self.define.actorView.actorScaleSuffix)
  bar:SetValue((scale - self.define.actorView.actorScaleMin) * self.define.actorView.actorScaleBase)
end

function ShopCustomSkinEditView:InitPage(tabType, editType)
  if tabType == self.define.tabType.dress then
    self:InitDressPage(tabType, editType)
  elseif tabType == self.define.tabType.anim then
    self:InitAnimPage(tabType)
  elseif tabType == self.define.tabType.style then
    self:InitStylePage(tabType)
  end
end

function ShopCustomSkinEditView:InitDressPage(tabType, editType)
  self.dressTypeSliding = self:GetChild("Page" .. tabType .. "TypeSliding", self.rightPanel)
  local y = self.define.dress.offsetY
  for i = 1, #self.define.dress.partTypes do
    local aPartType = self.define.dress.partTypes[i]
    local aPartBtn = self:GetChild("Btn" .. i, self.dressTypeSliding)
    if aPartType.index == 2 and (editType == self.define.editType.ar or editType == self.define.editType.arFactory) then
      aPartBtn:Hide()
    else
      aPartBtn:Show()
      local aPartName = self:GetChild("Name", aPartBtn)
      local aPartIcon = self:GetChild("Icon", aPartBtn)
      local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
      aPartName:SetText(GetS(aPartType.nameID))
      aPartIcon:SetTexUV(aPartType.icon)
      aPartCheckedIcon:SetTexUV(aPartType.icon)
      aPartBtn:SetPoint("topright", "ShopCustomSkinEditRightPanelPage" .. tabType .. "TypeSlidingPlane", "topright", self.define.dress.offsetX, y)
      y = y + self.define.dress.tabHeight
    end
  end
end

function ShopCustomSkinEditView:InitAnimPage(tabType)
  local animTypeSliding = self:GetChild("Page" .. tabType .. "TypeSliding", self.rightPanel)
  local y = self.define.anim.offsetY
  for i = 1, #self.define.anim.animTypes do
    local aAnimType = self.define.anim.animTypes[i]
    local aAnimBtn = self:GetChild("Btn" .. i, animTypeSliding)
    local aAnimName = self:GetChild("Name", aAnimBtn)
    local aAnimCheckedName = self:GetChild("CheckedName", aAnimBtn)
    aAnimName:SetText(GetS(aAnimType.nameID))
    aAnimCheckedName:SetText(GetS(aAnimType.nameID))
    aAnimBtn:SetPoint("topright", "ShopCustomSkinEditRightPanelPage" .. tabType .. "TypeSlidingPlane", "topright", self.define.anim.offsetX, y)
    y = y + self.define.anim.tabHeight
  end
end

function ShopCustomSkinEditView:InitStylePage(tabType)
  local styleTypeSliding = self:GetChild("Page" .. tabType .. "TypeSliding", self.rightPanel)
  local y = self.define.style.offsetY
  for i = 1, #self.define.style.styleTypes do
    local aStyleType = self.define.style.styleTypes[i]
    local aStyleBtn = self:GetChild("Btn" .. i, styleTypeSliding)
    local aStyleName = self:GetChild("Name", aStyleBtn)
    local aStyleIcon = self:GetChild("Icon", aStyleBtn)
    aStyleName:SetText(GetS(aStyleType.nameID))
    aStyleIcon:SetTexUV(aStyleType.icon)
    aStyleBtn:SetPoint("topright", "ShopCustomSkinEditRightPanelPage" .. tabType .. "TypeSlidingPlane", "topright", self.define.style.offsetX, y)
    y = y + self.define.style.tabHeight
  end
end

function ShopCustomSkinEditView:ShowPage(tabType)
  self:GetChild("Page" .. tabType, self.rightPanel):Show()
end

function ShopCustomSkinEditView:HidePage(tabType)
  self:GetChild("Page" .. tabType, self.rightPanel):Hide()
end

function ShopCustomSkinEditView:UpdatePartListView()
  self.dressPartListView = self:GetChild("Page1PartListView", self.rightPanel)
  local partListViewDef = self.define.dress.partListView
  self.dressPartListView:initData(partListViewDef.width, partListViewDef.height, 0, partListViewDef.cellCountOfRow)
end

function ShopCustomSkinEditView:GetPartListView()
  return self.dressPartListView
end

function ShopCustomSkinEditView:UpdateTab(curTabType)
  for i = 1, #self.define.tabs do
    local btn, name, normal, checked, icon
    btn = self:GetChild("Btn" .. i, self.leftPanel)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    icon = self:GetChild("Icon", btn)
    icon:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
    icon:SetTexUV(self.define.tabs[i].icon)
    if i == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(self.define.tabs[i].cColor[1], self.define.tabs[i].cColor[2], self.define.tabs[i].cColor[3])
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.tabs[i].nColor[1], self.define.tabs[i].nColor[2], self.define.tabs[i].nColor[3])
    end
  end
end

function ShopCustomSkinEditView:UpdatePartTab(curPartTabType)
  for i = 1, #self.define.dress.partTypes do
    local aPartType = self.define.dress.partTypes[i]
    local aPartBtn = self:GetChild("Btn" .. i, self.dressTypeSliding)
    local aPartName = self:GetChild("Name", aPartBtn)
    local aPartIcon = self:GetChild("Icon", aPartBtn)
    local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
    local aPartNormal = self:GetChild("Normal", aPartBtn)
    local aPartChecked = self:GetChild("Checked", aPartBtn)
    if i == curPartTabType then
      aPartName:Show()
      aPartIcon:Hide()
      aPartCheckedIcon:Show()
      aPartNormal:Hide()
      aPartChecked:Show()
    else
      aPartName:Hide()
      aPartIcon:Show()
      aPartCheckedIcon:Hide()
      aPartNormal:Show()
      aPartChecked:Hide()
    end
  end
end

function ShopCustomSkinEditView:UpdateAnimTab(curAnimTabType)
  local animTypeSliding = self:GetChild("Page2TypeSliding", self.rightPanel)
  for i = 1, #self.define.anim.animTypes do
    local aAnimBtn = self:GetChild("Btn" .. i, animTypeSliding)
    local aAnimName = self:GetChild("Name", aAnimBtn)
    local aAnimCheckedName = self:GetChild("CheckedName", aAnimBtn)
    local aAnimNormal = self:GetChild("Normal", aAnimBtn)
    local aAnimChecked = self:GetChild("Checked", aAnimBtn)
    if curAnimTabType == 0 then
      aAnimName:Show()
      aAnimCheckedName:Hide()
      aAnimNormal:Show()
      aAnimChecked:Hide()
    elseif i == curAnimTabType then
      aAnimName:Hide()
      aAnimCheckedName:Show()
      aAnimNormal:Hide()
      aAnimChecked:Show()
    else
      aAnimName:Show()
      aAnimCheckedName:Hide()
      aAnimNormal:Show()
      aAnimChecked:Hide()
    end
  end
end

function ShopCustomSkinEditView:UpdateStyleTab(curStyleTabType)
  local styleTypeSliding = self:GetChild("Page3TypeSliding", self.rightPanel)
  for i = 1, #self.define.style.styleTypes do
    local aStyleBtn = self:GetChild("Btn" .. i, styleTypeSliding)
    local aStyleChecked = self:GetChild("Checked", aStyleBtn)
    if curStyleTabType == 0 then
      aStyleChecked:Hide()
    elseif i == curStyleTabType then
      aStyleChecked:Show()
    else
      aStyleChecked:Hide()
    end
  end
end

function ShopCustomSkinEditView:ShowUI(isShow, editType)
  if isShow then
    self.titlePanel:Show()
    self:ShowHelpBtn(editType)
    self.closeBtn:Show()
    self.leftPanel:Show()
    self.rightPanel:Show()
    self.hideUIBtn:SetPoint("left", "ShopCustomSkinEditLeftPanel", "right", self.define.hideUIBtn[1].offsetX, 0)
    self:GetChild("Normal", self.hideUIBtn):SetAngle(self.define.hideUIBtn[1].angle)
    self:GetChild("PushedBG", self.hideUIBtn):SetAngle(self.define.hideUIBtn[1].angle)
  else
    self.titlePanel:Hide()
    self:HideHelpBtn()
    self.closeBtn:Hide()
    self.leftPanel:Hide()
    self.rightPanel:Hide()
    self.hideUIBtn:SetPoint("left", "ShopCustomSkinEditLeftPanel", "left", self.define.hideUIBtn[2].offsetX, 0)
    self:GetChild("Normal", self.hideUIBtn):SetAngle(self.define.hideUIBtn[2].angle)
    self:GetChild("PushedBG", self.hideUIBtn):SetAngle(self.define.hideUIBtn[2].angle)
  end
end

function ShopCustomSkinEditView:ShowActor(editType, seatInfo)
  local name = self:GetChild("EditNameBox", self.centerPanel)
  name:SetText(seatInfo.name)
  local actorView = self:GetChild("Role", self.actorPanel)
  local cameraWidthFov = self.define.actorView.cameraWidthFov
  local cameraLookAt = self.define.actorView.cameraLookAt
  local actorPosition = self.define.actorView.actorPosition
  actorView:setCameraWidthFov(cameraWidthFov)
  actorView:setCameraLookAt(cameraLookAt[1], cameraLookAt[2], cameraLookAt[3], cameraLookAt[4], cameraLookAt[5], cameraLookAt[6])
  actorView:setActorPosition(actorPosition[1], actorPosition[2], actorPosition[3])
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo)
  self:RefreshActor(skin_id, true)
  local actor = self:GetActor()
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:attachActorBody(actor, 0, false)
  else
    actor:attachUIModelView(actorView, 0, false)
  end
  actorView:playActorAnim(100100, 0)
  actor:addAnimModel(self.define.actorView.actorAnim)
  actor:setBodyType(self.define.actorView.actorBodyType[editType])
  actor:setScale(self.define.actorView.actorScale * 0.85)
  self:ApplyActorSkinInfo(actor, seatInfo)
  if self.titleText:GetText() == GetS(20232) then
    actor:showSkin("part1", false)
    actor:setNeedUpdateSkin(true)
  end
  self:InitScalePanel(seatInfo.scale or self.define.actorView.actorScale)
  if seatInfo.texture then
    actor:setARTexPaht(seatInfo.texture.Path)
  else
    actor:setARTexPaht(self.define.actorView.actorDefaultTexPath)
  end
  actor:resetAcotorTexture()
end

function ShopCustomSkinEditView:DetachView()
  local actorView = self:GetChild("Role", self.actorPanel)
  local body = actorView:getActorBody()
  body = tolua.cast(body, "ActorBody")
  if body then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(body)
    else
      body:detachUIModelView(actorView)
    end
  end
end

function ShopCustomSkinEditView:ShowARTag(editType, seatInfo)
  local arTag = self:GetChild("ARTag", self.bottomPanel)
  if editType == self.define.editType.ar and seatInfo and seatInfo.uploadState then
    local state = seatInfo.uploadState
    if state == 1 then
      arTag:Hide()
    elseif state == 2 then
      arTag:Show()
      arTag:SetText(GetS(20310))
    else
      local uploadState = GetInst("ShopService"):GetARUploadState(seatInfo.seatid)
      if uploadState then
        if tonumber(uploadState) == 2 then
          arTag:Show()
          arTag:SetText(GetS(20309))
        else
          arTag:Hide()
        end
      else
        arTag:Hide()
      end
    end
  else
    arTag:Hide()
  end
end

function ShopCustomSkinEditView:ApplyActorSkinInfo(actor, seatInfo)
  local style = seatInfo.texture
  local color = {}
  local id = {}
  for k, v in pairs(seatInfo.skin) do
    local partId = v.cfg.ModelID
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
  local seatID = seatInfo.seatid
  local uin = AccountManager:getUin()
  local seatType = GetInst("ShopDataManager"):GetSeatTypeById(seatID)
  local code, texPath
  local texInfo = GetInst("ShopService"):GetTextureInfo(uin, seatID)
  if seatType == 2 and seatInfo.texture and seatInfo.texture.Path then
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
  if seatType == 2 then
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
    if seatType == 2 then
      code = -1
      if texInfo then
        code = GetInst("ShopService"):GetARTexCheckResult(texInfo, seatInfo.texture and seatInfo.texture.Path or "")
      end
      if GetInst("ShopService"):IsAllDefaultPart(seatInfo, texInfo, code) then
        GetInst("AvatarBodyManager"):AddSkinPart({
          id = id,
          body = actor,
          actorView = self:GetActorView(),
          isAsyn = true,
          asynInterval = 0.5,
          style = styleParam,
          color = colorParam
        })
      else
        GetInst("AvatarBodyManager"):AddSkinPart({
          id = id,
          body = actor,
          actorView = self:GetActorView(),
          isAsyn = true,
          asynInterval = 0.5,
          style = styleParam,
          color = colorParam,
          isClearEmpty = true
        })
      end
    else
      GetInst("AvatarBodyManager"):AddSkinPart({
        id = id,
        body = actor,
        actorView = self:GetActorView(),
        isAsyn = true,
        asynInterval = 0.5,
        style = styleParam,
        color = colorParam
      })
    end
  else
    if seatType == 2 then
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

function ShopCustomSkinEditView:GetActor()
  local actorView = self:GetChild("Role", self.actorPanel)
  local body = actorView and actorView:getActorBody()
  body = body or UIActorBodyManager:getAvatarBody(self.define.actorView.actorId, false)
  return body
end

function ShopCustomSkinEditView:RefreshActor(skin_id, notAttach)
  self:DetachView()
  if 0 < skin_id then
    self.actor = UIActorBodyManager:getSkinBody(skin_id)
  else
    self.actor = UIActorBodyManager:getAvatarBody(self.define.actorView.actorId, false)
    self.actor:addAnimModel(self.define.actorView.actorAnim)
  end
  self:PlayAnim(self.define.anim.idleId)
  if not notAttach then
    local actorView = self:GetChild("Role", self.actorPanel)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(self.actor, 0, false)
    else
      self.actor:attachUIModelView(actorView, 0, false)
    end
  end
end

function ShopCustomSkinEditView:GetActorView()
  return self:GetChild("Role", self.actorPanel)
end

function ShopCustomSkinEditView:PlayAnim(animId)
  local actor = self:GetActor()
  actor:playAnimBySeqId(animId)
end

function ShopCustomSkinEditView:StopAnim(animId)
  local actor = self:GetActor()
  actor:stopAnimBySeqId(animId)
end

function ShopCustomSkinEditView:ShowStyleSettingPanel(styleParam)
  self.styleSettingPanel:Show()
  local hueBar = self:GetChild("BgHueBar", self.styleSettingPanel)
  local saturabilityBar = self:GetChild("BgSaturabilityBar", self.styleSettingPanel)
  local lightnessBar = self:GetChild("BgLightnessBar", self.styleSettingPanel)
  local sharpenBar = self:GetChild("BgSharpenBar", self.styleSettingPanel)
  local solidSwitch = self:GetChild("BgSolidSwitch", self.styleSettingPanel)
  local tintingSwitch = self:GetChild("BgTintingSwitch", self.styleSettingPanel)
  hueBar:SetValue(styleParam.hue)
  saturabilityBar:SetValue(styleParam.saturability)
  lightnessBar:SetValue(styleParam.lightness)
  sharpenBar:SetValue(styleParam.sharpen)
  self:SetStyleSwitchState("BgSolidSwitch", styleParam.solid)
  self:SetStyleSwitchState("BgTintingSwitch", styleParam.tinting)
end

function ShopCustomSkinEditView:SetStyleSwitchState(switchKey, state)
  local switch = self:GetChild(switchKey, self.styleSettingPanel)
  local switchName = switch:GetName()
  local bkg = self:GetChild("Bkg", switch)
  local point = self:GetChild("Point", switch)
  local switchColor = self.define.style.switchColor
  local uiName = switchName .. "Name"
  if state then
    if state == 0 then
      point:SetPoint("right", switchName, "right", 0, 0)
      if HasUIFrame(uiName) then
        getglobal(uiName):SetText(GetS(21742))
      end
    else
      point:SetPoint("left", switchName, "left", 0, 0)
      if HasUIFrame(uiName) then
        getglobal(uiName):SetText(GetS(21743))
      end
    end
  else
    point:SetPoint("right", switchName, "right", 0, 0)
    if HasUIFrame(uiName) then
      getglobal(uiName):SetText(GetS(21742))
    end
  end
end

function ShopCustomSkinEditView:HideStyleSettingPanel()
  self.styleSettingPanel:Hide()
end

function ShopCustomSkinEditView:ResetActorStyle(styleParam)
  local actor = self:GetActor()
  local barValue = self.define.style.barValue
  local hue = (styleParam.hue - barValue.offset1) / barValue.halfBase
  local saturability = (styleParam.saturability - barValue.offset1) / barValue.halfBase
  local lightness = (styleParam.lightness - barValue.offset1) / barValue.halfBase
  local sharpen = styleParam.sharpen / barValue.offset2
  if styleParam.solid == 1 then
    actor:resetAcotorTexture(true)
    actor:alterBodyStyle(hue, saturability, lightness, sharpen, true)
  else
    actor:resetAcotorTexture(false)
    actor:alterBodyStyle(hue, saturability, lightness, sharpen, false)
  end
end

function ShopCustomSkinEditView:SetActorStyle(styleParam)
  local actor = self:GetActor()
  local barValue = self.define.style.barValue
  local hue = (styleParam.hue - barValue.offset1) / barValue.halfBase
  local saturability = (styleParam.saturability - barValue.offset1) / barValue.halfBase
  local lightness = (styleParam.lightness - barValue.offset1) / barValue.halfBase
  local sharpen = styleParam.sharpen / barValue.offset2
  if styleParam.solid == 1 then
    actor:alterBodyStyle(hue, saturability, lightness, sharpen, true)
  else
    actor:alterBodyStyle(hue, saturability, lightness, sharpen, false)
  end
  print("ShopCustomSkinEditView:SetActorStyle", hue, saturability, lightness)
end

function ShopCustomSkinEditView:SetActorPartStyleColor(param)
  local actor = self:GetActor()
  actor:alterAvatarPartColor((param.hue + 1) / 2, (param.saturability + 1) / 2, (param.lightness + 1) / 2, param.partType or 0, param.partId or 0, param.blockIndex or 1)
end

function ShopCustomSkinEditView:SetActorPartColor(hsb, partId, partType, colorBlockIndex)
  local param = {}
  param.colorInfo = {}
  param.colorInfo[1] = {}
  param.colorInfo[1].color = {}
  param.colorInfo[1].color[colorBlockIndex] = {}
  param.colorInfo[1].color[colorBlockIndex][1] = colorBlockIndex
  param.colorInfo[1].color[colorBlockIndex][2] = hsb[1]
  param.colorInfo[1].color[colorBlockIndex][3] = hsb[2]
  param.colorInfo[1].color[colorBlockIndex][4] = hsb[3]
  param.colorInfo[1].partId = partId
  param.colorInfo[1].partType = partType
  param.body = self:GetActor()
  param.isAsyn = false
  GetInst("AvatarBodyManager"):SetSkinPartColor(param)
end

function ShopCustomSkinEditView:ResetActorTexture()
  local actor = self:GetActor()
  actor:resetAcotorTexture(false)
end

function ShopCustomSkinEditView:SetActorScale(scale)
  local actor = self:GetActor()
  actor:setScale(scale * 0.85)
end

function ShopCustomSkinEditView:ShowScalePanel(isShow)
  local scalePanel = self:GetChild("ScalePanel", self.bottomPanel)
  if isShow ~= nil then
    if isShow then
      scalePanel:Show()
    else
      scalePanel:Hide()
    end
  elseif scalePanel:IsShown() then
    scalePanel:Hide()
  else
    scalePanel:Show()
  end
end

function ShopCustomSkinEditView:SetScaleBarWidth(width)
  local scalePanel = self:GetChild("ScalePanel", self.bottomPanel)
  local barFront = self:GetChild("BarPro", scalePanel)
  barFront:ChangeTexUVWidth(width)
  barFront:SetWidth(width)
end

function ShopCustomSkinEditView:SetScaleBarVal(value)
  local scalePanel = self:GetChild("ScalePanel", self.bottomPanel)
  local barVal = self:GetChild("Val", scalePanel)
  barVal:SetText(value .. self.define.actorView.actorScaleSuffix)
end

function ShopCustomSkinEditView:UpdatePartCell(index, skinPartDefs, tryOnSkinParts)
  local index = index + 1
  local cell, uiIndex = self.dressPartListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.dressPartListView:GetName() .. "Item" .. uiIndex
    local templateName = "ShopCustomSkinEditPartBtn"
    local tableViewName = self.dressPartListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdatePartCellUI(index, skinPartDefs, tryOnSkinParts, cell)
  return cell
end

function ShopCustomSkinEditView:UpdatePartCellUI(index, skinPartDefs, tryOnSkinParts, cell)
  local partDef = skinPartDefs[index]
  if partDef then
    self:UpdatePartCellIcon(cell, partDef)
    self:UpdatePartCellExperienceState(cell, partDef)
    self:UpdatePartCellTag(cell, partDef)
    self:UpdatePartCellCost(cell, partDef)
    self:UpdatePartCellCheckState(cell, partDef, tryOnSkinParts)
  end
end

function ShopCustomSkinEditView:UpdatePartCellIcon(cell, partDef)
  local icon = self:GetChild("Icon", cell)
  if GetInst("ShopService"):CheckSkinPartRes(partDef.ModelID, nil, icon) == 0 then
    icon:SetTexture(string.format(self.define.dress.part.iconPath, partDef.ModelID))
  else
    icon:SetTexture(self.define.dress.part.defaultIconPath)
  end
end

function ShopCustomSkinEditView:UpdatePartCellExperienceState(cell, partDef)
  if partDef.serverTag == GetInst("ShopDataManager").define.skinPartExperienceTag then
    local leftTime = partDef.ownedTime - AccountManager:getSvrTime()
    if partDef.ownedTime > 0 and 0 < leftTime then
      self:GetChild("ExperienceLimit", cell):Show()
    else
      self:GetChild("ExperienceLimit", cell):Hide()
    end
  else
    self:GetChild("ExperienceLimit", cell):Hide()
  end
end

function ShopCustomSkinEditView:UpdatePartCellTag(cell, partDef)
  local tag = self:GetChild("Tag", cell)
  if partDef.Tag == GetInst("ShopDataManager").define.skinPartLimitSaleTag then
    if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(partDef.ModelID) then
      local leftTime = partDef.EndTime - AccountManager:getSvrTime()
      local day = math.floor(leftTime / self.define.dayTimeBase)
      self:GetChild("Bg", tag):SetTexUV("label_shop_time")
      self:GetChild("Name", tag):SetText(GetS(self.define.leftDayTips, day))
      tag:Show()
    else
      tag:Hide()
    end
  elseif partDef.Tag == GetInst("ShopDataManager").define.skinPartSpecialPriceTag then
    self:GetChild("Bg", tag):SetTexUV("label_shop_sale")
    self:GetChild("Name", tag):SetText(GetS(self.define.specialPriceTips))
    tag:Show()
  elseif partDef.Tag == GetInst("ShopDataManager").define.skinPartHotSaleTag then
    self:GetChild("Bg", tag):SetTexUV("label_shop_hot")
    self:GetChild("Name", tag):SetText(GetS(self.define.hotSaleTips))
    tag:Show()
  else
    tag:Hide()
  end
end

function ShopCustomSkinEditView:UpdatePartCellCost(cell, partDef)
  local cost = self:GetChild("Cost", cell)
  
  local function showCost()
    local icon = self:GetChild("Icon", cost)
    local text = self:GetChild("Text", cost)
    local advert = self:GetChild("Advert", cost)
    if partDef.CostType == self.define.costType.advert then
      icon:Hide()
      text:Hide()
      advert:Show()
    else
      icon:Show()
      text:Show()
      advert:Hide()
      icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      if partDef.CostType == self.define.costType.bean then
        icon:SetTexUV("icon_bean")
      elseif partDef.CostType == self.define.costType.point then
        icon:SetTexUV("icon10009")
      else
        icon:SetTexUV("icon_coin")
      end
      text:SetText(partDef.Num)
    end
  end
  
  if partDef.ownedTime ~= 0 then
    if GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(partDef.ModelID) == 0 then
      cost:Hide()
    else
      cost:Show()
      showCost()
    end
  else
    cost:Show()
    showCost()
  end
end

function ShopCustomSkinEditView:UpdatePartCellCheckState(cell, partDef, tryOnSkinParts)
  local check = self:GetChild("Check", cell)
  if tryOnSkinParts and tryOnSkinParts[partDef.Part] and tryOnSkinParts[partDef.Part].cfg and tryOnSkinParts[partDef.Part].cfg.ModelID and tryOnSkinParts[partDef.Part].cfg.ModelID == partDef.ModelID then
    check:Show()
  else
    check:Hide()
  end
end

function ShopCustomSkinEditView:GetScaleBarValue()
  local scalePanel = self:GetChild("ScalePanel", self.bottomPanel)
  local scaleBar = self:GetChild("Bar", scalePanel)
  return scaleBar:GetValue()
end

function ShopCustomSkinEditView:GetName()
  local name = self:GetChild("EditNameBox", self.centerPanel)
  return name:GetText()
end

function ShopCustomSkinEditView:ShowColorBlockBtns(skinPart)
  self.colorBlocks:Show()
  if skinPart and skinPart.cfg and skinPart.cfg.RGBA then
    for i = 1, self.define.colorBlock.blockNum do
      local blockBtn = self:GetChild("Btn" .. i, self.colorBlocks)
      local partColor = loadstring("return " .. skinPart.cfg.RGBA)()
      if partColor and 0 < #partColor and partColor[i] then
        blockBtn:Show()
        if skinPart.skin and skinPart.skin.Data and skinPart.skin.Data.DyeInfo and 0 < #skinPart.skin.Data.DyeInfo and skinPart.skin.Data.DyeInfo[i] and #skinPart.skin.Data.DyeInfo[i] == 4 then
          local dyeInfo = skinPart.skin.Data.DyeInfo
          local useSingleColor = {}
          useSingleColor[1] = math.floor(dyeInfo[i][2] * 255)
          useSingleColor[2] = math.floor(dyeInfo[i][3] * 255)
          useSingleColor[3] = math.floor(dyeInfo[i][4] * 255)
          self:GetChild("Icon", blockBtn):SetColor(useSingleColor[1], useSingleColor[2], useSingleColor[3])
        else
          local useSingleColor = {}
          if #partColor[i] == 4 then
            useSingleColor[1] = partColor[i][2]
            useSingleColor[2] = partColor[i][3]
            useSingleColor[3] = partColor[i][4]
          else
            useSingleColor[1] = 255
            useSingleColor[2] = 255
            useSingleColor[3] = 255
          end
          self:GetChild("Icon", blockBtn):SetColor(useSingleColor[1], useSingleColor[2], useSingleColor[3])
        end
      else
        blockBtn:Hide()
      end
    end
  end
end

function ShopCustomSkinEditView:HideColorBlockBtns()
  self.colorBlocks:Hide()
end

function ShopCustomSkinEditView:UpdateColorBlockBtnState(blockIndex)
  for i = 1, self.define.colorBlock.blockNum do
    local blockBtn = self:GetChild("Btn" .. i, self.colorBlocks)
    if blockIndex == i then
      self:GetChild("Check", blockBtn):Show()
    else
      self:GetChild("Check", blockBtn):Hide()
    end
  end
end

function ShopCustomSkinEditView:ShowColorPanel(blockIndex, blockHSB)
  self:GetChild("ModulationHueBar", self.colorPanel):SetValue(blockHSB[1] * 100)
  self:GetChild("ModulationSaturabilityBar", self.colorPanel):SetValue(blockHSB[2] * 100)
  self:GetChild("ModulationLuminanceBar", self.colorPanel):SetValue(blockHSB[3] * 100)
  local blockBtn = self:GetChild("Btn" .. blockIndex, self.colorBlocks)
  self.colorPanel:SetPoint("topleft", blockBtn:GetName(), "topleft", self.define.colorPanel.offsetX, self.define.colorPanel.offsetY)
  self.colorPanel:Show()
end

function ShopCustomSkinEditView:HideColorPanel()
  self.colorPanel:Hide()
end
