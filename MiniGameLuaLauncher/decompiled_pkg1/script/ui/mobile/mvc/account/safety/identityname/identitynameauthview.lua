local IdentityNameAuthView = Class("IdentityNameAuthView", ClassList.UIBaseView)

function IdentityNameAuthView:Create(param)
  return ClassList.IdentityNameAuthView.new(param)
end

function IdentityNameAuthView:Init(param)
  self.IdNameAuth = getglobal("IdentityNameAuth")
  self.CloseBtn = getglobal("IdentityNameAuthCloseBtn")
  self.TitleName = getglobal("IdentityNameAuthTitleFrameName")
  self.Explain = getglobal("IdentityNameAuthExplainText")
  self.PrizeTag = getglobal("IdentityNameAuthPrizeTag")
  self.Itme = "IdentityNameAuthPrizeIteme"
  self.FunTag = getglobal("IdentityNameAuthFunTag")
  self.FunNameEdit = getglobal("IdentityNameAuthFunNameEdit")
  self.FunCertificateEdit = getglobal("IdentityNameAuthFunCertificateEdit")
  self.TitleName:SetText(GetS(4986))
  self.SwitchUser = getglobal("IdentityNameAuthSwitchUser")
  self.TypeOption = getglobal("IdentityNameAuthTypeOption")
  self.TypeOptionBtn = getglobal("IdentityNameAuthFunTypeOptionBtn")
  self.TypeName = getglobal("IdentityNameAuthFunTypeName")
  self.TypeCfEdit = getglobal("IdentityNameAuthFunCertificateEdit")
  self.TypeOptionMarkIcon = getglobal("IdentityNameAuthFunTypeOptionBtnMarkIcon")
end

function IdentityNameAuthView:Refresh(typeOptionIndex)
  print("IdentityNameAuthView:Refresh1", self.define.ActivityCfg)
  if self.define.ActivityCfg then
    print("IdentityNameAuthView:Refresh2", self.define.ActivityCfg)
    local gameMode = AccountGameModeClass:GetGameMode()
    if gameMode == AccountGameModeEnum.GameType.VISITOR then
      if AccountGameModeClass:isTimeTickStop() then
        self.Explain:SetText(self.define.ActivityCfg.ui_desc.visitor_txt2)
      else
        self.Explain:SetText(self.define.ActivityCfg.ui_desc.visitor_txt1)
      end
    else
      self.Explain:SetText(self.define.ActivityCfg.ui_desc.txt1)
    end
    self.PrizeTag:SetText(self.define.ActivityCfg.ui_desc.txt2)
    self.FunTag:SetText(GetS(1055, AccountManager:get_idcard_auth_count_for_today() or 5))
    local gift = self.define.ActivityCfg.gift
    print("IdentityNameAuthView:Refresh3", gift)
    if gift and type(gift) == "table" then
      for i = 1, 3 do
        local itemDef = ItemDefCsv:get(gift[i].id)
        print("IdentityNameAuthView:Refresh4", gift[i].id, itemDef)
        if itemDef then
          g_SetItemTexture(getglobal(self.Itme .. i .. "Icon"), gift[i].id)
          getglobal(self.Itme .. i .. "Num"):SetText(gift[i].num)
        end
      end
    end
  end
  self.FunNameEdit:SetText("")
  self.FunCertificateEdit:SetText("")
  local accountSwitch = GetChannelConfig():getVersionParamInt("AccSwitch", 1) == 1
  if IsEnableNewLogin and IsEnableNewLogin() then
    accountSwitch = GetInst("AccountSysConfig"):GetNewAccountSwtichStatus()
  end
  if not accountSwitch or 56 == GetClientInfo():GetAppId() then
    self.SwitchUser:Hide()
  else
    self.SwitchUser:Show()
  end
  self.SwitchUser:SetText("#L" .. GetS(3072))
  print("IdentityNameAuthView:Refres4", IdentityNameAuthClass:GetCanOptionType())
  if not IdentityNameAuthClass:GetCanOptionType() then
    self.TypeOptionMarkIcon:Hide()
  else
    self.TypeOptionMarkIcon:Show()
  end
  self.TypeName:SetText(GetS(self.define.TypeOption[typeOptionIndex].NameID))
end

function IdentityNameAuthView:Reset()
  print("IdentityNameAuthView:Reset")
end

function IdentityNameAuthView:UpdateTypeOption(newindex, oldindex)
  if newindex == nil then
    newindex = g_enum_comm.identityauth.idtype.idcard
  end
  if oldindex == nil then
    oldindex = g_enum_comm.identityauth.idtype.idcard
  end
  self:GetChild("Btn1Name", self.TypeOption):SetText(GetS(self.define.TypeOption[oldindex].NameID))
  for i = 1, #self.define.TypeOption do
    local btnUI = self:GetChild("Btn" .. i + 1, self.TypeOption)
    local bkg = self:GetChild("Bkg", btnUI)
    local icon = self:GetChild("MarkIcon", btnUI)
    local name = self:GetChild("Name", btnUI)
    icon:Hide()
    name:SetText(GetS(self.define.TypeOption[i].NameID))
    if i == newindex then
      bkg:Show()
      name:SetTextColor(255, 255, 255)
    else
      bkg:Hide()
      name:SetTextColor(185, 185, 185)
    end
  end
end

function IdentityNameAuthPrizeTemplate_OnClick()
  IsLongPressTips = true
  local btnName = this:GetName()
  tipsItemId = GetInst("UIManager"):GetCtrl("IdentityNameAuth").define.ActivityCfg.gift[this:GetClientID()].id
  PressItemTop = this:GetTop()
  PressItemBottom = this:GetBottom()
  PressItemLeft = this:GetLeft()
  PressItemRight = this:GetRight()
  tipsGridIndex = 0
  if tipsItemId > 0 then
    getglobal("MItemTipsFrame"):SetClientString(btnName)
    if not getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):SetClientID(0)
    end
    UpdateMItemTipsFrameInfo()
  end
end

function IdentityNameAuthPrizeTemplate_OnMouseEnter_PC()
  IsLongPressTips = true
  local btnName = this:GetName()
  tipsItemId = GetInst("UIManager"):GetCtrl("IdentityNameAuth").define.ActivityCfg.gift[this:GetClientID()].id
  PressItemTop = this:GetTop()
  PressItemBottom = this:GetBottom()
  PressItemLeft = this:GetLeft()
  PressItemRight = this:GetRight()
  tipsGridIndex = 0
  if tipsItemId > 0 then
    getglobal("MItemTipsFrame"):SetClientString(btnName)
    if not getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):SetClientID(0)
    end
    UpdateMItemTipsFrameInfo()
  end
end

function IdentityNameAuthPrizeTemplate_OnMouseLeave_PC()
  HideMTipsInfo()
end

function IdentityNameAuthView:SetFrameLevel(level)
  if not self.orignLevel then
    self.orignLevel = self.IdNameAuth:GetFrameLevel()
  end
  if level then
    self.IdNameAuth:SetFrameLevel(level)
  else
    self.IdNameAuth:SetFrameLevel(self.orignLevel)
  end
end
