local BirthdayPartyLetterView = Class("BirthdayPartyLetterView", ClassList.UIBaseView)

function BirthdayPartyLetterView:Create(params)
  return ClassList.BirthdayPartyLetterView.new(params)
end

function BirthdayPartyLetterView:Init(param)
  self.super:Init(param)
  print("=======BirthdayPartyLetterView:Init()=======")
  self.widget = {}
  self:InitWidgets()
end

function BirthdayPartyLetterView:InitWidgets()
  self.widget.partyLetter = getglobal("BirthdayPartyLetter")
  self.widget.container = self:GetChild("Container", self.widget.partyLetter)
  self.widget.constellationTxt = self:GetChild("ConstellationTxt", self.widget.container)
  self.widget.monthContainer = self:GetChild("MonthContainer", self.widget.container)
  self.widget.monthListView = self:GetChild("ListView", self.widget.monthContainer)
  self.widget.monthPullBg = self:GetChild("PullBg", self.widget.monthContainer)
  self.widget.dayContainer = self:GetChild("DayContainer", self.widget.container)
  self.widget.dayListView = self:GetChild("ListView", self.widget.dayContainer)
  self.widget.dayPullBg = self:GetChild("PullBg", self.widget.dayContainer)
  self.widget.helpTipDlg = self:GetChild("HelpTipDlg", self.widget.container)
  self.widget.policyHintBg = self:GetChild("PolicyHintBg", self.widget.container)
  self.widget.policyHint = self:GetChild("PolicyHint", self.widget.container)
  self.widget.sureContainer = self:GetChild("SureContainer", self.widget.partyLetter)
  self:InitBt(self:GetChild("BackBtn", self.widget.sureContainer), "btn_med_blue", "btn_med_blue", GetS(177), {
    r = 1,
    g = 108,
    b = 152
  }, "birthdaysystem")
  self:InitBt(self:GetChild("SureBtn", self.widget.sureContainer), "btn_med_yellow", "btn_med_yellow", GetS(4012), {
    r = 174,
    g = 90,
    b = 1
  }, "battlepass")
  self.widget.inviteContainer = self:GetChild("InviteContainer", self.widget.partyLetter)
  self:InitBt(self:GetChild("SureBtn", self.widget.inviteContainer), "btn_med_yellow", "btn_med_yellow", GetS(3777), {
    r = 174,
    g = 90,
    b = 1
  }, "battlepass")
  self.widget.awardBtn = self:GetChild("AwardBtn", self.widget.container)
end

function BirthdayPartyLetterView:ClearHotShow()
  if self.widget.container then
    local guideDesc = getglobal("guideDesc")
    if guideDesc then
      self:SetViewHide(guideDesc)
    end
  end
end

function BirthdayPartyLetterView:SetPolicyHint(desc)
  if not self.widget.policyHintBg or not self.widget.policyHint then
    return
  end
  desc = desc or ""
  if desc ~= "" then
    self:SetViewShow(self.widget.policyHintBg)
    self:SetViewShow(self.widget.policyHint)
    self.widget.policyHint:SetText(desc)
  else
    self:SetViewHide(self.widget.policyHintBg)
    self:SetViewHide(self.widget.policyHint)
  end
end

function BirthdayPartyLetterView:InitBt(bt, nor, sel, desc, color, xml)
  if not bt then
    return
  end
  nor = nor or ""
  sel = sel or ""
  desc = desc or ""
  color = color or {
    r = 0,
    g = 0,
    b = 0
  }
  local norImg = self:GetChild("Normal", bt)
  local selImg = self:GetChild("PushedBG", bt)
  local descLabel = self:GetChild("Title", bt)
  local textureHuiresXml = "ui/mobile/texture0/" .. (xml or "birthdaysystem") .. ".xml"
  if norImg then
    norImg:SetTextureHuiresXml(textureHuiresXml)
    norImg:SetTexUV(nor)
  end
  if selImg then
    selImg:SetTextureHuiresXml(textureHuiresXml)
    selImg:SetTexUV(sel)
  end
  if descLabel then
    descLabel:SetText(desc)
    descLabel:SetTextColor(color.r, color.g, color.b)
  end
end

function BirthdayPartyLetterView:SetViewShow(widget)
  if widget and not widget:IsShown() then
    widget:Show()
  end
end

function BirthdayPartyLetterView:SetViewHide(widget)
  if widget and widget:IsShown() then
    widget:Hide()
  end
end

function BirthdayPartyLetterView:IsShown(widget)
  if widget then
    return widget:IsShown()
  end
  return false
end

function BirthdayPartyLetterView:ShowContainerView()
  self:SetViewShow(self.widget.container)
end

function BirthdayPartyLetterView:CloseContainerView()
  self:SetViewHide(self.widget.container)
end

function BirthdayPartyLetterView:ShowSureContainerView()
  self:SetViewShow(self.widget.sureContainer)
end

function BirthdayPartyLetterView:CloseSureContainerView()
  self:SetViewHide(self.widget.sureContainer)
end

function BirthdayPartyLetterView:ShowInviteContainerView()
  self:SetViewShow(self.widget.inviteContainer)
end

function BirthdayPartyLetterView:CloseInviteContainerView()
  self:SetViewHide(self.widget.inviteContainer)
end

function BirthdayPartyLetterView:SetConstellationTxt(desc)
  if self.widget.constellationTxt then
    self.widget.constellationTxt:SetText(desc or "")
  end
end

function BirthdayPartyLetterView:RefreshListResultTxt(monDesc, dayDesc)
  local txtName = "SelTxt"
  local txt
  if self.widget.monthContainer then
    txt = self:GetChild(txtName, self.widget.monthContainer)
    if txt then
      txt:SetText(monDesc or "")
    end
  end
  if self.widget.dayContainer then
    txt = self:GetChild(txtName, self.widget.dayContainer)
    if txt then
      txt:SetText(dayDesc or "")
    end
  end
end

function BirthdayPartyLetterView:IsMonthListView(listView)
  return listView == self.widget.monthListView
end

function BirthdayPartyLetterView:SetAwardBt(bFinish)
  if not self.widget.awardBtn then
    return
  end
  if bFinish then
    self.widget.awardBtn:Disable(false)
  else
    self.widget.awardBtn:Enable(false)
  end
end

function BirthdayPartyLetterView:EnableBt(bt, enable, grey)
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

function BirthdayPartyLetterView:GetListViewName(frame)
  if not frame then
    return ""
  end
  return frame:GetName()
end

function BirthdayPartyLetterView:RefreshMonthCfgs(row)
  if not self.widget.monthListView then
    return
  end
  local listWidth = self.widget.monthListView:GetRealWidth2()
  local listHeight = self.widget.monthListView:GetRealHeight2()
  self.widget.monthListView:initData(listWidth, listHeight, row, 1)
  self.widget.monthListView:setCurOffsetY(0)
end

function BirthdayPartyLetterView:RefreshDayCfgs(row, bRefresh)
  if not self:IsShown(self.widget.dayListView) then
    return
  end
  bRefresh = bRefresh or false
  local listWidth = self.widget.dayListView:GetRealWidth2()
  local listHeight = self.widget.dayListView:GetRealHeight2()
  self.widget.dayListView:initData(listWidth, listHeight, row, 1, bRefresh)
  self.widget.dayListView:setCurOffsetY(0)
end

function BirthdayPartyLetterView:SetMonListViewShow()
  self:SetViewShow(self.widget.monthListView)
  self:SetViewShow(self.widget.monthPullBg)
end

function BirthdayPartyLetterView:CloseMonListViewShow()
  self:SetViewHide(self.widget.monthListView)
  self:SetViewHide(self.widget.monthPullBg)
end

function BirthdayPartyLetterView:SetDayListViewShow()
  self:SetViewShow(self.widget.dayListView)
  self:SetViewShow(self.widget.dayPullBg)
end

function BirthdayPartyLetterView:ClosDayListViewShow()
  self:SetViewHide(self.widget.dayListView)
  self:SetViewHide(self.widget.dayPullBg)
end

function BirthdayPartyLetterView:ClickListView(container)
  local bShow = false
  local bt
  if container == self.widget.monthContainer then
    if self:IsShown(self.widget.monthListView) then
      self:CloseMonListViewShow()
    else
      self:SetMonListViewShow()
      if self:IsShown(self.widget.dayListView) then
        self:ClickListView(self.widget.dayContainer)
      end
      bShow = true
    end
  elseif container == self.widget.dayContainer then
    if self:IsShown(self.widget.dayListView) then
      self:ClosDayListViewShow()
    else
      self:SetDayListViewShow()
      if self:IsShown(self.widget.monthListView) then
        self:ClickListView(self.widget.monthContainer)
      end
      bShow = true
    end
  end
  bt = self:GetChild("PullBtn", container)
  if bt then
    if bShow then
      self:SetPullBtBgAngle(bt, 0)
    else
      self:SetPullBtBgAngle(bt, 180)
    end
  end
end

function BirthdayPartyLetterView:SetPullBtBgAngle(bt, angle)
  if not bt then
    return
  end
  bt:SetAngle(angle)
end

function BirthdayPartyLetterView:ClickHelpView()
  if self:IsShown(self.widget.helpTipDlg) then
    self:SetViewHide(self.widget.helpTipDlg)
  else
    self:SetViewShow(self.widget.helpTipDlg)
  end
end

function BirthdayPartyLetterView:RefreshAllDressView(dressCfgs)
  if not self:IsShown(self.widget.container) then
    return
  end
  if not self.widget.awardBtn then
    return
  end
  dressCfgs = dressCfgs or {}
  local dressCfgsNum = #dressCfgs
  local dresShowCfgs = self.define.dressShowCfgs[dressCfgsNum] or {}
  local bg1ShowStatus = false
  local flipStatus = false
  local nameBgOffsetX = 0
  local dressRoleView
  local dressRoleViewIntervalW = 87
  local dressRoleViewW = 177
  local dressRoleViewPosX = 0
  if dressCfgsNum == 2 then
    dressRoleViewPosX = -(dressRoleViewW + dressRoleViewIntervalW) * 0.5
    dressRoleViewIntervalW = 110
  elseif dressCfgsNum == 3 then
    dressRoleViewIntervalW = 90
    dressRoleViewPosX = -dressRoleViewW - dressRoleViewIntervalW
  elseif dressCfgsNum == 4 then
    dressRoleViewIntervalW = 70
    dressRoleViewPosX = -(dressRoleViewW + dressRoleViewIntervalW) * 1.5
  end
  for index = 1, self.define.maxDressCfgNum do
    dressRoleView = self:GetChild("Dress" .. index, self.widget.container)
    if dressRoleView then
      if dressCfgs[index] then
        if dresShowCfgs.bg1Show then
          bg1ShowStatus = dresShowCfgs.bg1Show[index] or false
        end
        if dresShowCfgs.flip then
          flipStatus = dresShowCfgs.flip[index] or false
        end
        if dresShowCfgs.bgOffX then
          nameBgOffsetX = dresShowCfgs.bgOffX[index] or false
        end
        dressRoleView:Show()
        dressRoleView:SetClientID(index)
        dressRoleView:SetPoint("bottom", dressRoleView:GetParentFrame():GetName(), "bottom", dressRoleViewPosX, -100)
        self:RefreshDressView(dressRoleView, dressCfgs[index], bg1ShowStatus, flipStatus, nameBgOffsetX)
        dressRoleViewPosX = dressRoleViewPosX + dressRoleViewW + dressRoleViewIntervalW
      else
        dressRoleView:Hide()
      end
    end
  end
end

function BirthdayPartyLetterView:SelectDressView(selIndex, dressNum)
  local bSel = false
  if not self:IsShown(self.widget.container) then
    return bSel
  end
  local dresShowCfgs = self.define.dressShowCfgs[dressNum] or {}
  local dressRoleView
  local bShowBg1 = false
  local idx = 1
  local nameBgOffsetX = 0
  for index = 1, self.define.maxDressCfgNum do
    dressRoleView = self:GetChild("Dress" .. index, self.widget.container)
    if dresShowCfgs.bgOffX then
      nameBgOffsetX = dresShowCfgs.bgOffX[index] or false
    end
    if self:IsShown(dressRoleView) then
      idx = dressRoleView:GetClientID()
      bShowBg1 = idx == 1 or idx == self.define.maxDressCfgNum
      if idx == selIndex then
        self:SelectDressItem(dressRoleView, true, bShowBg1, nameBgOffsetX)
        bSel = true
      else
        self:SelectDressItem(dressRoleView, false, bShowBg1, nameBgOffsetX)
      end
    end
  end
  return bSel
end

function BirthdayPartyLetterView:RefreshDressView(roleFrame, dressCfg, bg1Show, bFlipX, nameBgOffsetX)
  if not self:IsShown(roleFrame) then
    return
  end
  dressCfg = dressCfg or {}
  local nameBgName = "NameBkg"
  local nameName = "Name"
  local stageBkgName = "StageBkg"
  local nameBg = self:GetChild(nameBgName, roleFrame)
  local name = self:GetChild(nameName, roleFrame)
  local stageBkg = self:GetChild(stageBkgName, roleFrame)
  local modelView = self:GetModelView(roleFrame)
  if stageBkg then
    if bg1Show then
      stageBkg:SetTexUV("img_Platform_side")
    else
      stageBkg:SetTexUV("img_Platform_pos")
    end
    if bFlipX then
      stageBkg:setUvType(4)
    end
    if nameBg then
      nameBg:SetPoint("bottom", stageBkg:GetName(), "bottom", nameBgOffsetX or 0, -36)
    end
  end
  if name and dressCfg.skinID then
    local skinName = DefMgr:getRoleSkinDef(dressCfg.skinID).Name or ""
    name:SetText(skinName)
  end
  if modelView then
    self:UpdateDressActor(modelView, dressCfg)
    self:SetActorViewSale(modelView, 1)
  end
end

function BirthdayPartyLetterView:UpdateDressActor(actorView, dressCfg)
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
  if dressCfg and dressCfg.skinID and actorViewDef then
    actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
    actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
    actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
    actor = UIActorBodyManager:getSkinBodyWithoutCache(dressCfg.skinID)
    if actor then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(actorView, 0, false)
      end
      actorView:Show()
    end
  end
end

function BirthdayPartyLetterView:SetActorViewSale(actorView, scale)
  if not self:IsShown(actorView) then
    return
  end
  scale = scale or 1
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    actor:setScale(scale)
  end
end

function BirthdayPartyLetterView:SelectDressItem(roleFrame, isSelect, bShowBg1, nameBgOffsetX)
  if not self:IsShown(roleFrame) then
    return
  end
  local selLightName = "SelLight"
  local stageBkgName = "StageBkg"
  local nameBgName = "NameBkg"
  local nameName = "Name"
  local selLight = self:GetChild(selLightName, roleFrame)
  local stageBkg = self:GetChild(stageBkgName, roleFrame)
  local nameBg = self:GetChild(nameBgName, roleFrame)
  local name = self:GetChild(nameName, roleFrame)
  local modelView = self:GetModelView(roleFrame)
  if nameBg and stageBkg and name then
    if isSelect then
      nameBg:SetWidth(108)
      nameBg:SetHeight(29)
      name:SetFontType("BlackFont22")
      nameBg:SetPoint("bottom", stageBkg:GetName(), "bottom", nameBgOffsetX or 0, -36)
    else
      nameBg:SetWidth(90)
      nameBg:SetHeight(24)
      name:SetFontType("BlackFont18")
      nameBg:SetPoint("bottom", stageBkg:GetName(), "bottom", nameBgOffsetX or 0, -36)
    end
  end
  if stageBkg and self:IsShown(stageBkg) then
    if bShowBg1 then
      if isSelect then
        stageBkg:SetTexUV("img_Platform_side2")
      else
        stageBkg:SetTexUV("img_Platform_side")
      end
    elseif isSelect then
      stageBkg:SetTexUV("img_Platform_pos2")
    else
      stageBkg:SetTexUV("img_Platform_pos")
    end
  end
  if selLight then
    if isSelect then
      self:SetViewShow(selLight)
    else
      self:SetViewHide(selLight)
    end
  end
  if modelView then
    self:SetActorViewSale(modelView, isSelect and 1.2 or 1)
  end
end

function BirthdayPartyLetterView:RefreshListItem(cell, data)
  if not cell then
    return
  end
  local text = self:GetChild("Txt", cell)
  if text then
    text:SetText(data or "")
  end
end

function BirthdayPartyLetterView:RefreshListItemFontColor(cell, sel)
  if not cell then
    return
  end
  sel = sel or false
  local text = self:GetChild("Txt", cell)
  if text then
    if sel then
      text:SetTextColor(255, 255, 255)
    else
      text:SetTextColor(219, 216, 216)
    end
  end
end

function BirthdayPartyLetterView:GetModelView(parent)
  if parent then
    return self:GetChild("ModelView", parent)
  end
  return nil
end

function BirthdayPartyLetterView:RefreshSureContainerView(dressCfg)
  if not self:IsShown(self.widget.sureContainer) then
    return
  end
  dressCfg = dressCfg or {}
  local descName = "Desc"
  local nameName = "Name"
  local desc = self:GetChild(descName, self.widget.sureContainer)
  local name = self:GetChild(nameName, self.widget.sureContainer)
  local skinName = ""
  if dressCfg.skinID then
    skinName = DefMgr:getRoleSkinDef(dressCfg.skinID).Name or ""
  end
  if name then
    name:SetText(skinName)
  end
  if desc then
    desc:SetText(GetS(110067, skinName))
  end
  self:UpdateDressActor(self:GetModelView(self.widget.sureContainer), dressCfg)
  self:SetActorViewSale(self:GetModelView(self.widget.sureContainer), 1.5)
end

function BirthdayPartyLetterView:Show()
end

function BirthdayPartyLetterView:Refresh()
end

function BirthdayPartyLetterContainerMonthContainerListView_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):TableCellAtIndex(tableview, idx)
end

function BirthdayPartyLetterContainerMonthContainerListView_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):NumberOfCellsInTableView(tableview)
end

function BirthdayPartyLetterContainerMonthContainerListView_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):TableCellSizeForIndex(tableview, idx)
end

function BirthdayPartyLetterContainerMonthContainerListView_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):TableCellWillRecycle(tableview, cell)
end

function BirthdayPartyLetterContainerDayContainerListView_tableCellAtIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):TableCellAtIndex(tableview, idx)
end

function BirthdayPartyLetterContainerDayContainerListView_numberOfCellsInTableView(tableview)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):NumberOfCellsInTableView(tableview)
end

function BirthdayPartyLetterContainerDayContainerListView_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):TableCellSizeForIndex(tableview, idx)
end

function BirthdayPartyLetterContainerDayContainerListView_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("BirthdayPartyLetter"):TableCellWillRecycle(tableview, cell)
end
