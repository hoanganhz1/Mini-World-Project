local BindEmailCtrl = Class("BindEmailCtrl", ClassList.UIBaseCtrl)

function BindEmailCtrl:Create(param)
  return ClassList.BindEmailCtrl.new(param)
end

function BindEmailCtrl:Init(param)
end

function BindEmailCtrl:Start()
end

function BindEmailCtrl:Refresh()
  local config = self.model:GetConfig()
  if not config or config == {} then
    GetInst("UIManager"):Close("BindEmail")
  end
  self.view:UpdatePrize(config)
end

function BindEmailCtrl:Reset()
end

function BindEmailCtrl:RegisterEvent(eventName)
end

function BindEmailCtrl:UnRegisterEvent(eventName)
end

function BindEmailCtrl:HandleEvent()
end

function BindEmailCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close("BindEmail")
end

function BindEmailCtrl:EmailEdit_OnEnterPressed()
  SetCurEditBox("BindingPhoneEmailFrameVCEdit")
end

function BindEmailCtrl:EmailEdit_OnTabPressed()
  SetCurEditBox("BindingPhoneEmailFrameVCEdit")
end

function BindEmailCtrl:CheckBtn_OnClick()
  local emailEdit = getglobal("BindEmailIdentityNameAuthFunEmailEdit")
  local email = emailEdit:GetText()
  if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
    email = emailEdit:GetPassWord()
  end
  if CheckEmailValid(email) then
    local vcEdit = getglobal("BindEmailIdentityNameAuthFunVCEdit")
    local vc = vcEdit:GetText()
    if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
      vc = vcEdit:GetPassWord()
    end
    if CheckVCValid(vc) then
      local code = AccountManager:requestVerifyEmail(email, vc, 1)
      if code == ErrorCode.OK then
        getglobal("BindEmail"):Hide()
        MiniLobbyFrameBottomBindUpShow()
        ShowGameTips(GetS(3428), 3)
        if BattlePassEventReportB then
          BattlePassEventReportB("auth_mail")
        end
      elseif t_ErrorCodeToString then
        ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3421), 3)
    end
  else
    ShowGameTips(GetS(3420), 3)
  end
  if AccountManager.data_update then
    AccountManager:data_update()
  end
end

function BindEmailCtrl:VCBtn_OnClick()
  local emailEdit = getglobal("BindEmailIdentityNameAuthFunEmailEdit")
  local email = emailEdit:GetText()
  if emailEdit.IsCoderEditMethod and emailEdit:IsCoderEditMethod() then
    email = emailEdit:GetPassWord()
  end
  if CheckEmailValid(email) then
    local result = AccountManager:requestEmailVerificationCode(email, 1)
    if result == 0 then
      getglobal("BindEmailIdentityNameAuthFunRequestVCBtn"):Disable()
      getglobal("BindingPhoneEmailFrameRequestVCBtnNormal"):SetGray(true)
      ShowGameTips(GetS(3431), 3)
      RequestCoolDown = 60
      CoolTimeUpdate(RequestCoolDown, 0)
    else
      ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
    end
  else
    ShowGameTips(GetS(3420), 3)
  end
end

function BindEmailCtrl:VCEdit_OnEnterPressed()
  self:VCBtn_OnClick()
end

function BindEmailCtrl:VCEdit_OnTabPressed()
  local edit = getglobal("BindingPhoneEmailFramePhoneEdit")
  if edit:IsShown() then
    SetCurEditBox("BindingPhoneEmailFramePhoneEdit")
  else
    SetCurEditBox("BindingPhoneEmailFrameEmailEdit")
  end
end

function BindEmailCtrl:PrizeBtn_OnClick()
  IsLongPressTips = true
  local btnName = this:GetName()
  local config = self.model:GetConfig()
  tipsItemId = config.gift[this:GetClientID()].id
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

function BindEmailCtrl:PrizeTemplate_OnMouseEnter_PC()
  IsLongPressTips = true
  local btnName = this:GetName()
  local config = self.model:GetConfig()
  tipsItemId = config.gift[this:GetClientID()].id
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

function BindEmailCtrl:PrizeTemplate_OnMouseLeave_PC()
  HideMTipsInfo()
end
