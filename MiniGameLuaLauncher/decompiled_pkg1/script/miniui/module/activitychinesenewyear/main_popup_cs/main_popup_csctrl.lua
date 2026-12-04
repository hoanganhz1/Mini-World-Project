local main_popup_csCtrl = Class("main_popup_csCtrl", ClassList.UIBaseCtrl)

function main_popup_csCtrl:Create(param)
  return ClassList.main_popup_csCtrl.new(param)
end

function main_popup_csCtrl:Init(param)
  self.super:Init(param)
end

function main_popup_csCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.widgets.msgInput:setText("")
end

function main_popup_csCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  if param and param.code then
    self.view.widgets.msgInput:setText(param.code)
    standReportEvent("9922", "MINI_HELP_TOP", "HelpPopup", "view")
  else
    standReportEvent("9806", "WEALTH_USE_POPUP", "HelpPopup", "view")
  end
end

function main_popup_csCtrl:Reset()
  self.super:Reset()
end

function main_popup_csCtrl:FGUIHandleEvent(eventName)
end

function main_popup_csCtrl:FrameClosebtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_popup_csAutoGen")
end

function main_popup_csCtrl:ConfirmBtnClick(obj, context)
  local share_str = self.view.widgets.msgInput:getText()
  if share_str == nil or share_str == "" then
    ShowGameTipsWithoutFilter(GetS(102050))
    return
  end
  local prefix_str = GetInst("ActivityMoneyGodManager"):GetMoneyGodShareCodePrefix()
  if prefix_str then
    local s, q = string.find(share_str, prefix_str)
    if s and q then
      local clipInfos = string.split(share_str, prefix_str)
      if clipInfos[2] and string.len(clipInfos[2]) > 0 then
        share_str = clipInfos[2]
      end
    end
  end
  if share_str == nil or share_str == "" then
    ShowGameTipsWithoutFilter(GetS(102050))
    return
  end
  local param = self.model:GetIncomingParam()
  if param and param.code then
    standReportEvent("9922", "MINI_HELP_TOP", "HelpButton", "click")
  end
  GetInst("ActivityMoneyGodService"):ReqAddPower(share_str, function(rec)
    if rec then
      if rec.help_status == 0 then
        GetInst("MiniUIManager"):CloseUI("main_popup_csAutoGen")
        ShowGameTipsWithoutFilter(GetS(102047))
      elseif rec.help_status == 1 then
        ShowGameTipsWithoutFilter(GetS(102048))
      elseif rec.help_status == 2 then
        ShowGameTipsWithoutFilter(GetS(102049))
      elseif rec.help_status == 3 then
        ShowGameTipsWithoutFilter(GetS(102054))
      elseif rec.help_status == 4 then
        ShowGameTipsWithoutFilter(GetS(102055))
      elseif rec.help_status == 5 then
        ShowGameTipsWithoutFilter(GetS(102056))
      end
    end
  end)
end
