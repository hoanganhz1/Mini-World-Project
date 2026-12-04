local ArchiveAppealCtrl = Class("ArchiveAppealCtrl", ClassList.UIBaseCtrl)

function ArchiveAppealCtrl:Create(param)
  return ClassList.ArchiveAppealCtrl.new(param)
end

function ArchiveAppealCtrl:Init(param)
end

function ArchiveAppealCtrl:Start()
end

function ArchiveAppealCtrl:Refresh()
  self.view:Reset()
end

function ArchiveAppealCtrl:Reset()
  self.view:Reset()
end

function ArchiveAppealCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ArchiveAppealCtrl:OnEditEnterPressed()
  if self.view.root:IsShown() then
    self:CommitBtnClicked()
  end
end

function ArchiveAppealCtrl:OnEditFocusGained()
  self.view:ShowReasonDefault(false)
end

function ArchiveAppealCtrl:OnEditFocusLost()
  local txt = self.view:GetReasonText()
  self.view:ShowReasonDefault(txt == "")
end

function ArchiveAppealCtrl:CommitBtnClicked()
  local str = self.view:GetReasonText()
  local len = string.len(str)
  local strTips = GetS(10628)
  if IsOverseasVer() or isAbroadEvn() then
    strTips = GetS(10632)
    if len < 50 then
      ShowGameTips(strTips, 3)
      return
    end
  elseif len < 90 then
    ShowGameTips(strTips, 3)
    return
  end
  local data = self.model:GetIncomingParam()
  if data and data.callback then
    data.callback(str)
  end
  self:CloseBtnClicked()
end

function ArchiveAppealCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end
