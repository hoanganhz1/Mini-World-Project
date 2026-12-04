local main_popup_csjlCtrl = Class("main_popup_csjlCtrl", ClassList.UIBaseCtrl)

function main_popup_csjlCtrl:Create(param)
  return ClassList.main_popup_csjlCtrl.new(param)
end

function main_popup_csjlCtrl:Init(param)
  self.super:Init(param)
end

function main_popup_csjlCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_popup_csjlCtrl:Refresh()
  self.super:Refresh()
  local msg = self.model:GetIncomingParam()
  self:updatePoolNum(msg.award_pool)
end

function main_popup_csjlCtrl:updatePoolNum(num)
  local nums = {
    math.floor(num / 10000000 % 10),
    math.floor(num / 1000000 % 10),
    math.floor(num / 100000 % 10),
    math.floor(num / 10000 % 10),
    math.floor(num / 1000 % 10),
    math.floor(num / 100 % 10),
    math.floor(num / 10 % 10),
    math.floor(num % 10)
  }
  for i = 1, 8 do
    local key = string.format("count%dTxt", i)
    self.view.widgets[key]:setText(nums[i])
  end
end

function main_popup_csjlCtrl:Reset()
  self.super:Reset()
end

function main_popup_csjlCtrl:FGUIHandleEvent(eventName)
end

function main_popup_csjlCtrl:ConfirmBtnClick(obj, context)
  standReportEvent("1003", "WEALTH_POPUP", "DivideButton", "click")
  GetInst("chinesenewyearMgr"):SetBackUI(nil)
  if CurWorld then
    GoToMainMenu()
  end
  GetInst("MiniUIScheduler"):regGloabel(function()
    if MiniWorksFrameCloseBtn_OnClick then
      MiniWorksFrameCloseBtn_OnClick()
    end
    if InFunc_HideRoomFrame then
      InFunc_HideRoomFrame()
    end
    getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
    if getglobal("RoomFrameCloseBtn") then
      getglobal("RoomFrameCloseBtn"):Hide()
    end
    GetInst("MiniUIManager"):HideAllUI()
    GetInst("chinesenewyearMgr"):openMainMapUI()
    GetInst("chinesenewyearMgr"):openMoneyGodUI(function()
    end)
  end, 0.2, 0, nil, false)
  GetInst("MiniUIManager"):CloseUI("main_popup_csjlAutoGen")
end

function main_popup_csjlCtrl:FrameClosebtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_popup_csjlAutoGen")
end
