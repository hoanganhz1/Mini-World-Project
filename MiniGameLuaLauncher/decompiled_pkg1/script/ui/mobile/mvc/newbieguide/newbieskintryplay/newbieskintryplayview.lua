local NewbieSkinTryPlayView = Class("NewbieSkinTryPlayView", ClassList.UIBaseView)

function NewbieSkinTryPlayView:Create(params)
  return ClassList.NewbieSkinTryPlayView.new(params)
end

function NewbieSkinTryPlayView:Init(param)
  self.super:Init(param)
  print("=======NewbieSkinTryPlayView:Init()=======")
  self.widget = {}
  self:InitWidgets()
end

function NewbieSkinTryPlayView:InitWidgets()
  self.widget.skinPlayView = getglobal("NewbieSkinTryPlay")
  self.widget.title = self:GetChild("Title", self.widget.skinPlayView)
  self.widget.titleBkg = self:GetChild("TitleBkg", self.widget.skinPlayView)
  self.widget.selectContainer = self:GetChild("SelectContainer", self.widget.skinPlayView)
  self.widget.closeBtn = self:GetChild("CloseBtn", self.widget.skinPlayView)
  self.widget.useContainer = self:GetChild("UseContainer", self.widget.skinPlayView)
  self.widget.researchView = getglobal("NewbieSkinResearchView")
  self.widget.researchTitle = self:GetChild("Title", self.widget.researchView)
  self.widget.researchTypeContainer = self:GetChild("TypeContainer", self.widget.researchView)
  self.widget.researchStypeContainer = self:GetChild("StypeContainer", self.widget.researchView)
  self.widget.researchSexSelectContainer = self:GetChild("SexSelectContainer", self.widget.researchView)
  self.widget.pageDesc = self:GetChild("PageDesc", self.widget.researchView)
  self.widget.nextBtn = self:GetChild("NextBtn", self.widget.researchView)
  self.widget.backBtn = self:GetChild("Back", self.widget.researchView)
end

function NewbieSkinTryPlayView:SetViewShow(widget)
  if widget and not widget:IsShown() then
    widget:Show()
  end
end

function NewbieSkinTryPlayView:SetViewHide(widget)
  if widget and widget:IsShown() then
    widget:Hide()
  end
end

function NewbieSkinTryPlayView:IsShown(widget)
  if widget then
    return widget:IsShown()
  end
  return false
end

function NewbieSkinTryPlayView:ShowCloseBt()
  self:SetViewShow(self.widget.closeBtn)
end

function NewbieSkinTryPlayView:HideCloseBt()
  self:SetViewHide(self.widget.closeBtn)
end

function NewbieSkinTryPlayView:ShowSelectView()
  self:SetViewShow(self.widget.selectContainer)
end

function NewbieSkinTryPlayView:CloseSelectView()
  self:SetViewHide(self.widget.selectContainer)
end

function NewbieSkinTryPlayView:ShowUseRoleView()
  self:SetViewShow(self.widget.useContainer)
end

function NewbieSkinTryPlayView:CloseUseRoleView()
  self:SetViewHide(self.widget.useContainer)
end

function NewbieSkinTryPlayView:ShowResearchView()
  self:SetViewShow(self.widget.researchView)
end

function NewbieSkinTryPlayView:CloseResearchView()
  self:SetViewHide(self.widget.researchView)
end

function NewbieSkinTryPlayView:ShowResearchTypeView()
  self:SetViewShow(self.widget.researchTypeContainer)
end

function NewbieSkinTryPlayView:CloseResearchTypeView()
  self:SetViewHide(self.widget.researchTypeContainer)
end

function NewbieSkinTryPlayView:ShowResearchStyleView()
  self:SetViewShow(self.widget.researchStypeContainer)
end

function NewbieSkinTryPlayView:CloseResearchStyleView()
  self:SetViewHide(self.widget.researchStypeContainer)
end

function NewbieSkinTryPlayView:ShowResearchSexSelectView()
  self:SetViewShow(self.widget.researchSexSelectContainer)
end

function NewbieSkinTryPlayView:CloseResearchSexSelectView()
  self:SetViewHide(self.widget.researchSexSelectContainer)
end

function NewbieSkinTryPlayView:ShowBackBtView()
  self:SetViewShow(self.widget.backBtn)
end

function NewbieSkinTryPlayView:HideBackBtView()
  self:SetViewHide(self.widget.backBtn)
end

function NewbieSkinTryPlayView:SetTitleText(desc)
  if self.widget.title and self.widget.titleBkg then
    self.widget.title:SetText(desc or "")
    local textLen = Utf8StringLen(self.widget.title:GetText())
    self.widget.title:SetWidth(textLen * 24)
    self.widget.titleBkg:SetWidth(textLen * 24 + 80)
  end
end

function NewbieSkinTryPlayView:SetResearchTitleText(desc)
  if self.widget.researchTitle then
    self.widget.researchTitle:SetText(desc or "")
  end
end

function NewbieSkinTryPlayView:SetResearchPageText(desc)
  if self.widget.pageDesc then
    self.widget.pageDesc:SetText(desc or "")
  end
end

function NewbieSkinTryPlayView:SetResearchNextBtText(desc, tag)
  if self.widget.nextBtn then
    self.widget.nextBtn:SetClientID(tag)
    local btTxt = self:GetChild("Text", self.widget.nextBtn)
    if btTxt then
      btTxt:SetText(desc or "")
    end
  end
end

function NewbieSkinTryPlayView:RefreshSelectView(skinCfgs, isNewPlayer)
  if not self:IsShown(self.widget.selectContainer) then
    return
  end
  skinCfgs = skinCfgs or {}
  local skinCfgsNum = #skinCfgs
  local selectRoleView
  local selectRoleViewIntervalW = 150
  local selectRoleViewW = 188
  local selectRoleViewPosX = 0
  if skinCfgsNum == 2 then
    selectRoleViewPosX = -(selectRoleViewW + selectRoleViewIntervalW) * 0.5
  elseif skinCfgsNum == 3 then
    selectRoleViewPosX = -selectRoleViewW - selectRoleViewIntervalW
  end
  for index = 1, self.define.maxSkinCfgNum do
    selectRoleView = self:GetChild("SelectRole" .. index, self.widget.selectContainer)
    if selectRoleView then
      if skinCfgs[index] then
        selectRoleView:Show()
        selectRoleView:SetPoint("center", self.widget.selectContainer:GetName(), "center", selectRoleViewPosX, 0)
        self:RefreshRoleView(selectRoleView, skinCfgs[index], not isNewPlayer, index)
        selectRoleViewPosX = selectRoleViewPosX + selectRoleViewW + selectRoleViewIntervalW
      else
        selectRoleView:Hide()
      end
    end
  end
end

function NewbieSkinTryPlayView:RefreshUseView(skinCfg, index)
  if self:IsShown(self.widget.useContainer) then
    local useRoleView = self:GetChild("UseRole", self.widget.useContainer)
    self:RefreshRoleView(useRoleView, skinCfg, false, index)
  end
end

function NewbieSkinTryPlayView:RefreshRoleView(roleFrame, skinCfg, isSelect, index)
  if not self:IsShown(roleFrame) then
    return
  end
  skinCfg = skinCfg or {}
  local lightBkgName = "LightBkg"
  local modelViewName = "ModelView"
  local playTipName = "PlayTip"
  local useBtName = "UseBt"
  local selBtnName = "SelBtn"
  local rotateView1Name = "RotateView1"
  local rotateView2Name = "RotateView2"
  local stageBkgName = "StageBkg"
  local lightBkg = self:GetChild(lightBkgName, roleFrame)
  local modelView = self:GetChild(modelViewName, roleFrame)
  local playTip = self:GetChild(playTipName, roleFrame)
  local useBt = self:GetChild(useBtName, roleFrame)
  local selBtn = self:GetChild(selBtnName, roleFrame)
  local rotateView1 = self:GetChild(rotateView1Name, roleFrame)
  local rotateView2 = self:GetChild(rotateView2Name, roleFrame)
  local stageBkg = self:GetChild(stageBkgName, roleFrame)
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
    rotateView1:Hide()
    rotateView2:Show()
  else
    rotateView1:Show()
    rotateView2:Hide()
    stageBkg:SetTexUV("img_guide_stage")
    stageBkg:SetSize(188, 46)
    stageBkg:SetPoint("bottom", roleFrame:GetName(), "bottom", 0, -159)
  end
  local lightIndex = index or 1
  if lightBkg and self.define.roleLightBg[lightIndex] then
    lightBkg:SetTextureHuiresXml("ui/mobile/texture0/noviceguide.xml")
    lightBkg:SetTexUV(self.define.roleLightBg[lightIndex])
  end
  if modelView then
    self:UpdateSkinActor(modelView, skinCfg)
  end
  if playTip and skinCfg.skinid and skinCfg.day then
    local skinDef = DefMgr:getRoleSkinDef(skinCfg.skinid)
    local playTips = string.format(GetS(100719), skinDef.Name or "")
    if not skinCfg.day or 0 < skinCfg.day then
      playTips = string.format(GetS(100718), skinDef.Name or "", skinCfg.day)
    end
    playTip:SetText(playTips)
  end
  if useBt then
    if isSelect then
      useBt:Hide()
    elseif NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
      useBt:Hide()
    else
      useBt:Show()
    end
  end
  if selBtn then
    if isSelect then
      selBtn:Show()
    else
      selBtn:Hide()
    end
  end
end

function NewbieSkinTryPlayView:GetModelView(parent)
  if parent then
    return self:GetChild("ModelView", parent)
  end
  return nil
end

function NewbieSkinTryPlayView:UpdateSkinActor(actorView, skinCfg)
  if not self:IsShown(actorView) then
    return
  end
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
    actor = nil
  end
  local actorViewDef = self.define.actorView
  if skinCfg and skinCfg.skinid and actorViewDef then
    actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
    actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
    actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
    actor = UIActorBodyManager:getSkinBody(skinCfg.skinid, false)
    if actor then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(actorView, 0, false)
      end
      actor:setScale(actorViewDef.actorScale)
      actorView:Show()
    end
  end
end

function NewbieSkinTryPlayView:RefreshResearchType(cfgs)
  if not self:IsShown(self.widget.researchTypeContainer) then
    return
  end
  if not cfgs or type(cfgs) ~= "table" or #cfgs < 1 then
    return
  end
  local maxCount = self.define.typeResearchRow * self.define.typeResearchCol
  local relativeFramName = self.widget.researchTypeContainer:GetName() .. "SubTitle"
  local name = ""
  local item, itemText
  local startPosX = 0
  local startPosY = 17
  local textLen = 0
  for i = 1, maxCount do
    name = "TypeItem" .. tostring(i)
    item = self:GetChild(name, self.widget.researchTypeContainer)
    if item then
      if cfgs[i] then
        item:Show()
        itemText = self:GetChild("Text", item)
        if itemText then
          itemText:SetText(cfgs[i])
          textLen = Utf8StringLen(itemText:GetText())
          itemText:SetWidth(textLen * 20)
          item:SetWidth(textLen * 20 + 46)
        end
        item:SetPoint("topleft", relativeFramName, "bottomleft", startPosX, startPosY)
        startPosX = startPosX + item:GetWidth() + 36
        if 0 == i % self.define.typeResearchCol then
          startPosX = 0
          startPosY = startPosY + item:GetHeight() + 17
        end
      else
        item:Hide()
      end
    end
  end
end

function NewbieSkinTryPlayView:RefreshResearchStyleView(imageCfgs)
  if not self:IsShown(self.widget.researchStypeContainer) then
    return
  end
  imageCfgs = imageCfgs or {}
  local styleBt
  local styleBtIntervalW = 20
  local styleBtWidth = 165
  local styleBtPosX = -(styleBtWidth + styleBtIntervalW) * 1.5
  for index = 1, #imageCfgs do
    styleBt = self:GetChild("StyleBt" .. index, self.widget.researchStypeContainer)
    if styleBt then
      if imageCfgs[index] then
        styleBt:Show()
        styleBt:SetPoint("center", self.widget.researchStypeContainer:GetName(), "center", styleBtPosX, -20)
        self:RefreshStyleBtImg(styleBt, imageCfgs[index])
        styleBtPosX = styleBtPosX + styleBtIntervalW + styleBtWidth
      else
        styleBt:Hide()
      end
    end
  end
end

function NewbieSkinTryPlayView:RefreshResearchSexSelectView(imageCfgs)
  if not self:IsShown(self.widget.researchSexSelectContainer) then
    return
  end
  imageCfgs = imageCfgs or {}
  local sexBt
  local sexBtIntervalW = 20
  local sexBtWidth = 165
  local sexBtPosX = -(sexBtWidth + sexBtIntervalW) * 0.5
  for index = 1, #imageCfgs do
    sexBt = self:GetChild("SexBt" .. index, self.widget.researchSexSelectContainer)
    if sexBt then
      if imageCfgs[index] then
        sexBt:Show()
        sexBt:SetPoint("center", self.widget.researchSexSelectContainer:GetName(), "center", sexBtPosX, -20)
        self:RefreshStyleBtImg(sexBt, imageCfgs[index])
        sexBtPosX = sexBtPosX + sexBtIntervalW + sexBtWidth
      else
        sexBt:Hide()
      end
    end
  end
end

function NewbieSkinTryPlayView:RefreshStyleBtImg(bt, img)
  if not bt then
    return
  end
  local bkgName = "Bkg"
  local bkg = self:GetChild(bkgName, bt)
  if bkg then
    bkg:SetTexture(img, true)
  end
end

function NewbieSkinTryPlayView:RefreshStyleBtSel(bt, sel)
  if not bt then
    return
  end
  local selBgName = "SelBg"
  local selBg = self:GetChild(selBgName, bt)
  if selBg then
    if sel then
      self:SetViewShow(selBg)
    else
      self:SetViewHide(selBg)
    end
  end
end

function NewbieSkinTryPlayView:RefreshStyleBtSelectView(selId, maxNum)
  if not self:IsShown(self.widget.researchStypeContainer) then
    return
  end
  local styleBt
  for index = 1, maxNum do
    styleBt = self:GetChild("StyleBt" .. index, self.widget.researchStypeContainer)
    if styleBt then
      if selId == index then
        self:RefreshStyleBtSel(styleBt, true)
      else
        self:RefreshStyleBtSel(styleBt, false)
      end
    end
  end
end

function NewbieSkinTryPlayView:RefreshSexBtSelectView(selId, maxNum)
  if not self:IsShown(self.widget.researchSexSelectContainer) then
    return
  end
  local sexBt
  for index = 1, maxNum do
    sexBt = self:GetChild("SexBt" .. index, self.widget.researchSexSelectContainer)
    if sexBt then
      if selId == index then
        self:RefreshStyleBtSel(sexBt, true)
      else
        self:RefreshStyleBtSel(sexBt, false)
      end
    end
  end
end

function NewbieSkinTryPlayView:ClickResearchBt(index)
  local bPress = false
  if not self.widget.researchTypeContainer then
    return bPress
  end
  local bt = self:GetChild("TypeItem" .. tostring(index), self.widget.researchTypeContainer)
  if bt then
    local checkedFrame = self:GetChild("Checked", bt)
    if checkedFrame then
      if checkedFrame:IsShown() then
        checkedFrame:Hide()
      else
        checkedFrame:Show()
        bPress = true
      end
    end
  end
  return bPress
end

function NewbieSkinTryPlayView:SetResearchNCBtEnable(enabel, grey)
  if not self.widget.nextBtn then
    return
  end
  self:EnableBt(self.widget.nextBtn, enabel, grey)
end

function NewbieSkinTryPlayView:SetAllSelectBtGrey()
  local function setBtGrey(roleView)
    self:EnableBt(self:GetChild("UseBt", roleView), false, true)
  end
  
  local selectRoleView
  for index = 1, self.define.maxSkinCfgNum do
    selectRoleView = self:GetChild("SelectRole" .. index, self.widget.selectContainer)
    setBtGrey(selectRoleView)
  end
  local useRoleView = self:GetChild("UseRole", self.widget.useContainer)
  setBtGrey(useRoleView)
end

function NewbieSkinTryPlayView:EnableBt(bt, enable, grey)
  grey = grey or false
  if bt then
    enable = enable or false
    if enable then
      bt:Enable(grey)
    else
      bt:Disable(grey)
    end
  end
end

function NewbieSkinTryPlayView:Show()
end

function NewbieSkinTryPlayView:Refresh()
end
