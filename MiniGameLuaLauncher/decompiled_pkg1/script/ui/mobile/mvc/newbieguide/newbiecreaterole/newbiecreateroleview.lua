local NewbieCreateRoleView = Class("NewbieCreateRoleView", ClassList.UIBaseView)

function NewbieCreateRoleView:Create(params)
  return ClassList.NewbieCreateRoleView.new(params)
end

function NewbieCreateRoleView:Init(param)
  self.super:Init(param)
  Log("=======NewbieCreateRoleView:Init()=======")
  self:InitWidgets()
  self:CloseSelectPlayerTypeView()
  self:CloseSelectSexAgeView()
  self:CloseResearchView()
end

function NewbieCreateRoleView:InitWidgets()
  self.widget = {}
  self.widget.newbieCreateRole = getglobal("NewbieCreateRole")
  self.widget.selectRoleView = self:GetChild("RoleView", self.widget.newbieCreateRole)
  self.widget.selectNametView = getglobal("NewbieCreateRoleNameView")
  self.widget.nameEdit1 = self:GetChild("NameEdit", self.widget.selectNametView)
  self.widget.nameEdit2 = self:GetChild("NameEdit2", self.widget.selectNametView)
  self.widget.nameBkg1 = self:GetChild("NameBkg", self.widget.selectNametView)
  self.widget.nameBkg2 = self:GetChild("NameBkg2", self.widget.selectNametView)
  self.widget.nameDesc = self:GetChild("NameDesc", self.widget.selectNametView)
  self.widget.maleIcon = self:GetChild("MaleIcon", self.widget.selectNametView)
  self.widget.femaleIcon = self:GetChild("FemaleIcon", self.widget.selectNametView)
  self.widget.maleName = self:GetChild("MaleName", self.widget.selectNametView)
  self.widget.feMaleName = self:GetChild("FeMaleName", self.widget.selectNametView)
  self.widget.maleDesc = self:GetChild("MaleDesc", self.widget.selectNametView)
  self.widget.feMaleDesc = self:GetChild("FeMaleDesc", self.widget.selectNametView)
  self.widget.okBtn = self:GetChild("OkBtn", self.widget.selectNametView)
  self.widget.userName = self:GetChild("Name", self.widget.okBtn)
  self.widget.femaleIcon:Hide()
  self.widget.feMaleName:Hide()
  self.widget.feMaleDesc:Hide()
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
    self.widget.nameEdit2:Show()
    self.widget.nameBkg2:Show()
    self.widget.nameEdit1:Hide()
    self.widget.nameBkg1:Hide()
    self.widget.nameEdit = self.widget.nameEdit2
    self.widget.userName:SetText(GetS(100721))
    self.widget.userName:SetSize(94, 23)
    self.widget.userName:SetTextColor(55, 54, 49)
  else
    self.widget.nameDesc:Hide()
    self.widget.maleIcon:Hide()
    self.widget.maleName:Hide()
    self.widget.maleDesc:Hide()
    self.widget.nameEdit2:Hide()
    self.widget.nameBkg2:Hide()
    self.widget.nameEdit1:Show()
    self.widget.nameBkg1:Show()
    self.widget.nameEdit = self.widget.nameEdit1
    self.widget.userName:SetText(GetS(3772))
    self.widget.userName:SetSize(71, 23)
    self.widget.userName:SetTextColor(55, 54, 51)
  end
  self.widget.selectSexAgeView = getglobal("NewbieSelectSexAgeView")
  self.widget.selectSexAgeContainer = self:GetChild("Container", self.widget.selectSexAgeView)
  self.widget.selectPlayerTypeView = getglobal("NewbieSelectPlayerTypeView")
  self.widget.selectPlayerBkg1 = self:GetChild("Bkg1", self.widget.selectPlayerTypeView)
  self.widget.selectPlayerBkg2 = self:GetChild("Bkg2", self.widget.selectPlayerTypeView)
  self.widget.selectPlayerTips = self:GetChild("Tips", self.widget.selectPlayerTypeView)
  self.widget.IamPng = self:GetChild("Iam", self.widget.selectPlayerTypeView)
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
    self.widget.selectPlayerBkg1:Hide()
    self.widget.selectPlayerBkg2:Show()
    self.widget.selectPlayerTips:Hide()
    self.widget.IamPng:Show()
  else
    self.widget.selectPlayerBkg1:Show()
    self.widget.selectPlayerBkg2:Hide()
    self.widget.selectPlayerTips:Show()
    self.widget.IamPng:Hide()
  end
  self.widget.researchView = getglobal("NewbieGameTypeResearchView")
  self.widget.researchTitle = self:GetChild("Title", self.widget.researchView)
  self.widget.researchTypeContainer = self:GetChild("TypeContainer", self.widget.researchView)
  self.widget.nextBtn = self:GetChild("NextBtn", self.widget.researchView)
  getglobal("NewbieSelectSexAgeViewContainerSkip"):SetText("#L#cFF0000" .. GetS(4963))
end

function NewbieCreateRoleView:ShowSelectPlayerTypeView()
  if self.widget.selectPlayerTypeView and not self.widget.selectPlayerTypeView:IsShown() then
    self.widget.selectPlayerTypeView:Show()
  end
end

function NewbieCreateRoleView:CloseSelectPlayerTypeView()
  if self.widget.selectPlayerTypeView and self.widget.selectPlayerTypeView:IsShown() then
    self.widget.selectPlayerTypeView:Hide()
  end
end

function NewbieCreateRoleView:ShowSelectNameView()
  if self.widget.selectNametView and not self.widget.selectNametView:IsShown() then
    self.widget.selectNametView:Show()
  end
end

function NewbieCreateRoleView:CloseSelectNameView()
  if self.widget.selectNametView and self.widget.selectNametView:IsShown() then
    self.widget.selectNametView:Hide()
  end
end

function NewbieCreateRoleView:ShowSelectSexAgeView()
  if self.widget.selectSexAgeView and not self.widget.selectSexAgeView:IsShown() then
    self.widget.selectSexAgeView:Show()
  end
end

function NewbieCreateRoleView:CloseSelectSexAgeView()
  if self.widget.selectSexAgeView and self.widget.selectSexAgeView:IsShown() then
    self.widget.selectSexAgeView:Hide()
  end
end

function NewbieCreateRoleView:ShowResearchView()
  if self.widget.researchView and not self.widget.researchView:IsShown() then
    self.widget.researchView:Show()
    self.widget.nextBtn:Disable()
  end
end

function NewbieCreateRoleView:CloseResearchView()
  if self.widget.researchView and self.widget.researchView:IsShown() then
    self.widget.researchView:Hide()
  end
end

function NewbieCreateRoleView:EnableSelectNameBt(enable)
  local sureBt = self:GetChild("OkBtn", self.widget.selectNametView)
  self:EnableBt(sureBt, enable)
end

function NewbieCreateRoleView:EnableSelectSexAgeBt(enable, grey)
  local nextBt = self:GetChild("NextBtn", self.widget.selectSexAgeContainer)
  self:EnableBt(nextBt, enable, grey)
end

function NewbieCreateRoleView:EnableSelectPlayerTypeSureBt(enable)
  local btName = "TypeBt"
  local bt
  for index = 1, #self.define.playerTypeCfg do
    if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() == false then
      bt = self:GetChild(btName .. index, self.widget.selectPlayerTypeView)
    else
      bt = self:GetChild(btName .. index + 3, self.widget.selectPlayerTypeView)
    end
    self:EnableBt(bt, enable)
  end
end

function NewbieCreateRoleView:SelectRole(index)
  local tempIndex = index or 0
  if tempIndex < 0 then
    tempIndex = 0
  end
  Log("NewbieCreateRoleView:SelectRole tempIndex " .. tempIndex)
  local modelRoleView = self.widget.selectRoleView
  local defineRoleInfos = self.define.createRoleInfo
  if modelRoleView == nil then
    return
  end
  if defineRoleInfos == nil then
    return
  end
  modelRoleView:playActorAnim(100108, tempIndex)
  modelRoleView:setActorCollide(false, tempIndex)
  modelRoleView:setActorScale(1.4, 1.4, 1.4, tempIndex)
  modelRoleView:playEffect(defineRoleInfos[tempIndex + 1].effectId, tempIndex)
end

function NewbieCreateRoleView:RefreshNameShow(nickName)
  Log("NewbieCreateRoleView refreshNameShow  name = " .. nickName)
  if self.widget.nameEdit then
    self.widget.nameEdit:SetText(nickName)
  end
end

function NewbieCreateRoleView:GetNameShow()
  if self.widget.nameEdit then
    return self.widget.nameEdit:GetText()
  end
  return ""
end

function NewbieCreateRoleView:GetAgeShow()
  if self.widget.nameEdit then
    return self.widget.nameEdit:GetText()
  end
  return ""
end

function NewbieCreateRoleView:LoadSelectRoleView()
  local modelRoleView = self.widget.selectRoleView
  local defineRoleInfos = self.define.createRoleInfo
  if modelRoleView == nil then
    return
  end
  if defineRoleInfos == nil then
    return
  end
  self:initExtra()
  modelRoleView:setCameraWidthFov(30)
  modelRoleView:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  modelRoleView:setActorPosition(-220, 0, -320)
  local playRoleBody
  for i = 1, #defineRoleInfos do
    playRoleBody = UIActorBodyManager:getRoleBody(defineRoleInfos[i].Indices.index)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelRoleView:attachActorBody(playRoleBody, i - 1)
    else
      playRoleBody:attachUIModelView(modelRoleView, i - 1)
    end
    modelRoleView:bindActorToAnchor(defineRoleInfos[i].BindId, i - 1)
    modelRoleView:playActorAnim(100100, i - 1)
  end
  modelRoleView:playEffect(1038, 0)
  modelRoleView:playEffect(1038, 1)
  self:RandomName()
end

function NewbieCreateRoleView:RandomName()
  local nickname = DefMgr:getRandomName(0)
  self:RefreshNameShow(nickname)
end

function NewbieCreateRoleView:initExtra()
  GetIWorldConfig():setGameData("physxparam", 0)
  DebugMgr:setRenderInfoPhysx(false)
  local isLoadBgWorld = false
  threadpool:work(function()
    while not isLoadBgWorld do
      if ClientCurGame then
        if ClientCurGame.unloadBGWorld then
          ClientCurGame:unloadBGWorld()
        end
        ClientCurGame:loadBGWorld()
        isLoadBgWorld = true
      end
      threadpool:wait(0.1)
    end
  end)
end

function NewbieCreateRoleView:LoadSelectSexAgeView()
  if not self.widget.selectSexAgeContainer then
    return
  end
  local sexBtnName = "SexBtn"
  local sexIconName = "SexIcon"
  local ageBtnName = "AgeBtn"
  local ageTextName = "AgeText"
  local sexMaxNum = 2
  local sexBtn, sexIcon, ageBtn, ageText
  for index = 1, sexMaxNum do
    sexBtn = self:GetChild(sexBtnName .. index, self.widget.selectSexAgeContainer)
    if sexBtn then
      sexIcon = self:GetChild(sexIconName, sexBtn)
      if sexIcon then
        sexIcon:SetTexUV(index == 1 and "icon_male" or "icon_female")
      end
    end
  end
  for index = 1, #self.define.ageCfg do
    ageBtn = self:GetChild(ageBtnName .. index, self.widget.selectSexAgeContainer)
    if ageBtn then
      ageText = self:GetChild(ageTextName, ageBtn)
      if ageText then
        ageText:SetText(self.define.ageCfg[index])
      end
    end
  end
end

function NewbieCreateRoleView:LoadSelectPlayerTypeView()
  local btName = "TypeBt"
  local bgName = "Bkg"
  local bigTipName = "BigTip"
  local smallTipName = "SmallTip"
  local bgNameStr, bt, bigText, smallText, bgTexture
  local btWidth = 0
  local btHeight = 0
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() == false then
    for index = 1, #self.define.playerTypeCfg do
      bt = self:GetChild(btName .. index, self.widget.selectPlayerTypeView)
      if bt then
        bt:Show()
        bgTexture = self:GetChild(bgName, bt)
        if bgTexture then
          bgTexture:SetTexture(self.define.playerTypeCfg[index].bgName, true)
          btWidth = bgTexture:getRelWidth()
          btHeight = bgTexture:getRelHeight()
          bt:SetWidth(btWidth)
          bt:SetHeight(btHeight)
        end
        bigText = self:GetChild(bigTipName, bt)
        if bigText then
          bigText:SetText(self.define.playerTypeCfg[index].bigTip)
        end
        smallText = self:GetChild(smallTipName, bt)
        if smallText then
          smallText:SetText(self.define.playerTypeCfg[index].smallTip)
        end
      end
    end
  else
    for index = 1, #self.define.playerTypeCfg do
      bt = self:GetChild(btName .. index + 3, self.widget.selectPlayerTypeView)
      if bt then
        bt:Show()
        bgTexture = self:GetChild(bgName, bt)
        if bgTexture then
          bgTexture:SetTexture(self.define.playerTypeCfg[index].bgName, true)
          btWidth = bgTexture:getRelWidth()
          btHeight = bgTexture:getRelHeight()
          bt:SetWidth(btWidth)
          bt:SetHeight(btHeight)
        end
        bigText = self:GetChild(bigTipName, bt)
        if bigText then
          bgNameStr = bt:GetName() .. bgName
          bigText:SetSize(281, 65)
          bigText:SetFontSize(29)
          bigText:SetPoint("bottom", bgNameStr, "bottom", 0, -16)
          bigText:SetText(self.define.playerTypeCfg[index].bigTip)
        end
      end
    end
  end
end

function NewbieCreateRoleView:RefreshSexSelectClick(index)
  if not self.widget.selectSexAgeContainer then
    return
  end
  local selIndex = index or 0
  local sexBtnName = "SexBtn"
  local sexMaxNum = 2
  local sexBtn
  for i = 1, sexMaxNum do
    sexBtn = self:GetChild(sexBtnName .. i, self.widget.selectSexAgeContainer)
    if sexBtn then
      if selIndex == i then
        self:RefreshBtClickSt(sexBtn, true)
      else
        self:RefreshBtClickSt(sexBtn, false)
      end
    end
  end
end

function NewbieCreateRoleView:RefreshAgeSelectClick(index)
  if not self.widget.selectSexAgeContainer then
    return
  end
  local selIndex = index or 0
  local ageBtnName = "AgeBtn"
  local ageBtn
  for i = 1, #self.define.ageCfg do
    ageBtn = self:GetChild(ageBtnName .. i, self.widget.selectSexAgeContainer)
    if ageBtn then
      if selIndex == i then
        self:RefreshBtClickSt(ageBtn, true)
      else
        self:RefreshBtClickSt(ageBtn, false)
      end
    end
  end
end

function NewbieCreateRoleView:RefreshBtClickSt(bt, press)
  if bt then
    local checked = self:GetChild("Checked", bt)
    if press then
      checked:Show()
    else
      checked:Hide()
    end
  end
end

function NewbieCreateRoleView:Refresh()
end

function NewbieCreateRoleView:Hide()
  DebugMgr:setRenderInfoPhysx(true)
  GetIWorldConfig():setGameData("physxparam", 1)
  local modelRoleView = self.widget.selectRoleView
  local defineRoleInfos = self.define.createRoleInfo
  if modelRoleView == nil then
    return
  end
  if defineRoleInfos == nil then
    return
  end
  self:CloseResearchView()
  local selectRoleIndex = ClientCurGame:getSelectRoleIndex()
  if selectRoleIndex ~= -1 then
    modelRoleView:setActorScale(1, 1, 1, selectRoleIndex)
    modelRoleView:stopEffect(defineRoleInfos[selectRoleIndex + 1].effectId, selectRoleIndex)
  end
  modelRoleView:stopEffect(1038, 0)
  modelRoleView:stopEffect(1038, 1)
  if ClientCurGame and ClientCurGame.unloadBGWorld ~= nil then
    ClientCurGame:unloadBGWorld()
  end
end

function NewbieCreateRoleView:updateNameDesc()
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
    if ClientCurGame and ClientCurGame:getSelectRoleIndex() == 0 then
      self.widget.maleIcon:Show()
      self.widget.maleName:Show()
      self.widget.maleDesc:Show()
      self.widget.femaleIcon:Hide()
      self.widget.feMaleName:Hide()
      self.widget.feMaleDesc:Hide()
    else
      self.widget.maleIcon:Hide()
      self.widget.maleName:Hide()
      self.widget.maleDesc:Hide()
      self.widget.femaleIcon:Show()
      self.widget.feMaleName:Show()
      self.widget.feMaleDesc:Show()
    end
  end
end

function NewbieCreateRoleView:RefreshResearchType(cfgs)
  self:CloseSelectPlayerTypeView()
  self:ShowResearchView()
  if not cfgs or type(cfgs) ~= "table" or #cfgs < 1 then
    return
  end
  local maxCount = self.define.typeResearchRow * self.define.typeResearchCol
  local relativeFramName = self.widget.researchTypeContainer:GetName() .. "SubTitle"
  local name = ""
  local item, itemText, itemIcon
  local startPosX = -50
  local startPosY = 80
  local textLen = 0
  for i = 1, maxCount do
    name = "TypeItem" .. tostring(i)
    item = self:GetChild(name, self.widget.researchTypeContainer)
    if item then
      if cfgs[i] then
        itemIcon = self:GetChild("BtnIcon", item)
        if itemIcon then
          itemIcon:SetTexUV(cfgs[i].uvname)
          itemIcon:SetSize(cfgs[i].w, cfgs[i].h)
          itemIcon:SetPoint("topleft", relativeFramName, "bottomleft", startPosX + cfgs[i].posX, startPosY + cfgs[i].posY)
        end
        itemText = self:GetChild("Text", item)
        if itemText then
          itemText:SetText(GetS(cfgs[i].nameId))
          textLen = Utf8StringLen(itemText:GetText())
          if textLen == 2 then
            itemText:SetPoint("topleft", relativeFramName, "bottomleft", startPosX + 98, startPosY + 22)
          elseif textLen == 4 then
            itemText:SetPoint("topleft", relativeFramName, "bottomleft", startPosX + 64, startPosY + 22)
          end
        end
        item:SetPoint("topleft", relativeFramName, "bottomleft", startPosX, startPosY)
        startPosX = startPosX + 188 + 22
        if 0 == i % self.define.typeResearchCol then
          startPosX = -50
          startPosY = startPosY + 73 + 44
        end
      else
        item:Hide()
      end
    end
  end
end

function NewbieCreateRoleView:ClickResearchBt(index)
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
      elseif GetInst("UIManager"):GetCtrl("NewbieCreateRole"):GetSelectTypeNums() < 3 then
        checkedFrame:Show()
        bPress = true
      else
        ShowGameTips(GetS(100727))
      end
    end
  end
  return bPress
end

function NewbieCreateRoleView:UpdateNextBtn(bol)
  if bol then
    local selectNum = GetInst("UIManager"):GetCtrl("NewbieCreateRole"):GetSelectTypeNums()
    if selectNum == 0 then
      self.widget.nextBtn:Disable()
    else
      self.widget.nextBtn:Enable()
    end
  else
    self.widget.nextBtn:Disable()
  end
end

function NewbieCreateRoleView:EnableBt(bt, enable, grey)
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

function NewbieCreateRoleView:isEnableBt(bt)
  if bt then
    return bt:IsEnable()
  end
end
