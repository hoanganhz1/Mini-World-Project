local EmailBindingAwardView = Class("EmailBindingAwardView", ClassList.UIBaseView)

function EmailBindingAwardView:Create(param)
  return ClassList.EmailBindingAwardView.new(param)
end

function EmailBindingAwardView:Init(param)
  self.CloseBtn = getglobal("EmailBindingAwardCloseBtn")
  self.TitleName = getglobal("EmailBindingAwardTitleFrameName")
  self.Explain = getglobal("EmailBindingAwardExplainText")
  self.ExplainUnameTxt = getglobal("EmailBindingAwardExplainTextUname")
  self.ExplainUnameBtn = getglobal("EmailBindingAwardExplainUname")
  self.PrizeTag = getglobal("EmailBindingAwardPrizeTag")
  self.Itme = "EmailBindingAwardPrizeIteme"
  self.FunEmailStrEdit = getglobal("EmailBindingAwardFunEmailStrEdit")
  self.FunCodeEdit = getglobal("EmailBindingAwardFunCodeEdit")
  self.FunSendCodeBtn = getglobal("EmailBindingAwardFunSendCode")
  self.FunSendCodeBtnNor = getglobal("EmailBindingAwardFunSendCodeNormal")
  self.FunSendCodeBtnName = getglobal("EmailBindingAwardFunSendCodeName")
  self.TitleName:SetText(GetS(35570))
  self.ToEmail = getglobal("EmailBindingAwardToEmailBinding")
  self.bindingEmailPanel = getglobal("EmailBindingAwardFun")
  self.bindingSelectPanel = getglobal("EmailBindingSelectItem")
  self.bindingCheckBtn = getglobal("EmailBindingAwardCheckBtn")
  self.bindingCheckBtnTxt = getglobal("EmailBindingAwardCheckBtnText")
  self.hasBindedEmailCheckBox = getglobal("EmailBindingSelectItemBindedEmailBinded")
  self.hasBindedFaceBookCheckBox = getglobal("EmailBindingSelectItemBindedFaceBookBinded")
  self.bindedSelectEmail = getglobal("EmailBindingSelectItemBindedEmail")
  self.bindedSelectFaceBook = getglobal("EmailBindingSelectItemBindedFaceBook")
  self.FunSwitchBtnIcon = getglobal("EmailBindingAwardFunCloseBtn")
end

function EmailBindingAwardView:Refresh()
  if self.define.ActivityCfg then
    local gameMode = AccountGameModeClass:GetGameMode()
    if gameMode == AccountGameModeEnum.GameType.VISITOR then
    end
    local gift = self.define.ActivityCfg.gift
    print("EmailBindingAwardView:Refresh3", gift)
    if gift and type(gift) == "table" then
      local giftSize = #gift
      for i = 1, 4 do
        local itemDef = gift[i] and ItemDefCsv:get(gift[i].id) or nil
        print("EmailBindingAwardView:Refresh4", gift[i] and gift[i].id, itemDef)
        if itemDef then
          if giftSize == 3 then
            if i == 1 then
              getglobal(self.Itme .. i):SetAnchorOffset(63, 110)
            else
              getglobal(self.Itme .. i):SetAnchorOffset(27, 0)
            end
          elseif i == 1 then
            getglobal(self.Itme .. i):SetAnchorOffset(20, 110)
          else
            getglobal(self.Itme .. i):SetAnchorOffset(20, 0)
          end
          getglobal(self.Itme .. i):Show()
          g_SetItemTexture(getglobal(self.Itme .. i .. "Icon"), gift[i].id)
          getglobal(self.Itme .. i .. "Num"):SetText(gift[i].num)
          local awardState = EmailBindingAwardGetAwardState()
          if awardState == 5 then
            getglobal(self.Itme .. i):SetGray(true)
            getglobal(self.Itme .. i .. "Name"):SetText(GetS(3720))
          else
            getglobal(self.Itme .. i):SetGray(false)
            getglobal(self.Itme .. i .. "Name"):SetText("")
          end
        else
          getglobal(self.Itme .. i):Hide()
        end
      end
    end
  end
  self.FunEmailStrEdit:SetText("")
  self.FunCodeEdit:SetText("")
  self:refreshUIByStatus()
end

function EmailBindingAwardView:refreshUIByStatus()
  local state = EmailBindingAwardGetBindingState()
  if state == 1 then
    self.hasBindedFaceBookCheckBox:Hide()
    self.hasBindedEmailCheckBox:Show()
  elseif state == 2 then
    self.hasBindedFaceBookCheckBox:Show()
    self.hasBindedEmailCheckBox:Hide()
  elseif state == 3 then
    self.hasBindedFaceBookCheckBox:Show()
    self.hasBindedEmailCheckBox:Show()
  else
    self.hasBindedFaceBookCheckBox:Hide()
    self.hasBindedEmailCheckBox:Hide()
  end
  self.bindingEmailPanel:Hide()
  self.bindingSelectPanel:Show()
  self.FunSwitchBtnIcon:SetBlendAlpha(0.5)
  local award = EmailBindingAwardGetAwardState()
  if award == 4 or award == 6 then
    self.bindingCheckBtnTxt:SetText(GetS(3710))
    self.bindingCheckBtn:Show()
  else
    self.bindingCheckBtn:Hide()
  end
  local maInfo = EmailBindingAwardClass.maConfigs
  if maInfo and maInfo.task_conditions then
    if maInfo.task_conditions.binded_email == 1 and maInfo.task_conditions.binded_facebook == 1 then
      self.bindedSelectEmail:SetAnchorOffset(100, 110)
      self.bindedSelectFaceBook:SetAnchorOffset(100, 0)
    else
      if maInfo.task_conditions.binded_email == 1 then
        self.bindedSelectEmail:Show()
        self.bindedSelectEmail:SetAnchorOffset(197, 110)
      else
        self.bindedSelectEmail:Hide()
        self.bindedSelectEmail:SetAnchorOffset(100, 110)
      end
      if maInfo.task_conditions.binded_facebook == 1 then
        self.bindedSelectFaceBook:Show()
        self.bindedSelectFaceBook:SetAnchorOffset(21, 0)
      else
        self.bindedSelectFaceBook:Hide()
        self.bindedSelectFaceBook:SetAnchorOffset(100, 0)
      end
    end
  else
    self.bindedSelectEmail:Hide()
    self.bindedSelectFaceBook:Hide()
  end
  standReportEvent("9999", "MINI_HOMEPAGE_ACCSAFE_1", "-", "view")
end

function EmailBindingAwardView:Reset()
end

function EmailBindingAwardPrizeTemplate_OnClick()
  IsLongPressTips = true
  local btnName = this:GetName()
  tipsItemId = GetInst("UIManager"):GetCtrl("EmailBindingAward").define.ActivityCfg.gift[this:GetClientID()].id
  PressItemTop = this:GetTop()
  PressItemBottom = this:GetBottom()
  PressItemLeft = this:GetLeft()
  PressItemRight = this:GetRight()
  tipsGridIndex = 0
  if tipsItemId and tipsItemId > 0 then
    getglobal("MItemTipsFrame"):SetClientString(btnName)
    if not getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):SetClientID(0)
    end
    UpdateMItemTipsFrameInfo()
  end
end

function EmailBindingAwardPrizeTemplate_OnMouseEnter_PC()
  print("EmailBindingAwardPrizeTemplate_OnMouseEnter_PC")
  IsLongPressTips = true
  local btnName = this:GetName()
  tipsItemId = GetInst("UIManager"):GetCtrl("EmailBindingAward").define.ActivityCfg.gift[this:GetClientID()].id
  print("EmailBindingAwardPrizeTemplate_OnMouseEnter_PC", btnName, this:GetClientID())
  PressItemTop = this:GetTop()
  PressItemBottom = this:GetBottom()
  PressItemLeft = this:GetLeft()
  PressItemRight = this:GetRight()
  tipsGridIndex = 0
  if tipsItemId and tipsItemId > 0 then
    getglobal("MItemTipsFrame"):SetClientString(btnName)
    if not getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):SetClientID(0)
    end
    UpdateMItemTipsFrameInfo()
  end
end

function EmailBindingAwardPrizeTemplate_OnMouseLeave_PC()
  HideMTipsInfo()
end
