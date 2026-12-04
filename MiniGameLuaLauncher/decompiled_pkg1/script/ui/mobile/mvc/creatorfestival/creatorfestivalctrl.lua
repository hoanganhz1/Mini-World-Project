local CreatorFestivalCtrl = Class("CreatorFestivalCtrl", ClassList.UIBaseCtrl)

function CreatorFestivalCtrl:Create(param)
  return ClassList.CreatorFestivalCtrl.new(param)
end

function CreatorFestivalCtrl:Init(param)
end

function CreatorFestivalCtrl:Reset()
  GetInst("UIManager"):Close("CreatorFestivalLottery")
end

function CreatorFestivalCtrl:Refresh()
  self:SwitchTabBtn_OnClicked(1)
  standReportEvent("9910", "CREATIVE2021_CONTAINER", "-", "view")
  standReportEvent("9910", "CREATIVE2021_CONTAINER", "Activitiestab", "view")
  standReportEvent("9910", "CREATIVE2021_CONTAINER", "Rulestab", "view")
end

function CreatorFestivalCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function CreatorFestivalCtrl:OnClickCloseBtn()
  local CFL = GetInst("UIManager"):GetCtrl("CreatorFestivalLottery")
  if CFL and CFL:IsPlayingRotate() then
    ShowGameTips("\230\138\189\229\165\150\228\184\173\239\188\140\232\175\183\231\168\141\229\144\142", 3)
    return
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function CreatorFestivalCtrl:SwitchTabBtn_OnClicked(tabId)
  if tabId == nil then
    tabId = this:GetClientID()
    if tabId == 1 then
      standReportEvent("9910", "CREATIVE2021_CONTAINER", "Activitiestab", "click")
    elseif tabId == 2 then
      standReportEvent("9910", "CREATIVE2021_CONTAINER", "Rulestab", "click")
    end
  end
  self.view:SetTabSelected(tabId)
  if tabId == 1 then
    GetInst("UIManager"):Open("CreatorFestivalLottery")
    self.view:ShowHelp(false)
  elseif tabId == 2 then
    GetInst("UIManager"):Close("CreatorFestivalLottery")
    self.view:ShowHelp(true)
    standReportEvent("9910", "RULES_ACTIVITY", "-", "view")
    standReportEvent("9910", "RULES_ACTIVITY", "Gobutton", "view")
  end
end

function CreatorFestivalCtrl:JumpCreate_OnClick()
  local url = ClientUrl:GetUrlString("HttpsJumpCreate", "")
  open_http_link(url, nil)
  standReportEvent("9910", "RULES_ACTIVITY", "Gobutton", "click")
end
