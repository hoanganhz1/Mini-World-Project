local PhtoneBindingAwardView = Class("PhtoneBindingAwardView", ClassList.UIBaseView)

function PhtoneBindingAwardView:Create(param)
  return ClassList.PhtoneBindingAwardView.new(param)
end

function PhtoneBindingAwardView:Init(param)
  self.CloseBtn = getglobal("PhtoneBindingAwardCloseBtn")
  self.TitleName = getglobal("PhtoneBindingAwardTitleFrameName")
  self.Explain = getglobal("PhtoneBindingAwardExplainText")
  self.PrizeTag = getglobal("PhtoneBindingAwardPrizeTag")
  self.Itme = "PhtoneBindingAwardPrizeIteme"
  self.FunPhoneNumEdit = getglobal("PhtoneBindingAwardFunPhoneNumEdit")
  self.FunCodeEdit = getglobal("PhtoneBindingAwardFunCodeEdit")
  self.FunSendCodeBtn = getglobal("PhtoneBindingAwardFunSendCode")
  self.FunSendCodeBtnNor = getglobal("PhtoneBindingAwardFunSendCodeNormal")
  self.FunSendCodeBtnName = getglobal("PhtoneBindingAwardFunSendCodeName")
  self.TitleName:SetText(GetS(22017))
  self.ToEmail = getglobal("PhtoneBindingAwardToEmailBinding")
end

function PhtoneBindingAwardView:Refresh()
  if self.define.ActivityCfg then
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
    local gift = self.define.ActivityCfg.gift
    print("PhtoneBindingAwardView:Refresh3", gift)
    if gift and type(gift) == "table" then
      for i = 1, 3 do
        local itemDef = ItemDefCsv:get(gift[i].id)
        print("PhtoneBindingAwardView:Refresh4", gift[i].id, itemDef)
        if itemDef then
          g_SetItemTexture(getglobal(self.Itme .. i .. "Icon"), gift[i].id)
          getglobal(self.Itme .. i .. "Num"):SetText(gift[i].num)
        end
      end
    end
  end
  self.FunPhoneNumEdit:SetText("")
  self.FunCodeEdit:SetText("")
  self.ToEmail:SetText("#L" .. GetS(22013))
  self.ToEmail:Show()
end

function PhtoneBindingAwardView:Reset()
end

function PhtoneBindingAwardPrizeTemplate_OnClick()
  IsLongPressTips = true
  local btnName = this:GetName()
  tipsItemId = GetInst("UIManager"):GetCtrl("PhtoneBindingAward").define.ActivityCfg.gift[this:GetClientID()].id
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

function PhtoneBindingAwardPrizeTemplate_OnMouseEnter_PC()
  print("PhtoneBindingAwardPrizeTemplate_OnMouseEnter_PC")
  IsLongPressTips = true
  local btnName = this:GetName()
  tipsItemId = GetInst("UIManager"):GetCtrl("PhtoneBindingAward").define.ActivityCfg.gift[this:GetClientID()].id
  print("PhtoneBindingAwardPrizeTemplate_OnMouseEnter_PC", btnName, this:GetClientID())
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

function PhtoneBindingAwardPrizeTemplate_OnMouseLeave_PC()
  HideMTipsInfo()
end
