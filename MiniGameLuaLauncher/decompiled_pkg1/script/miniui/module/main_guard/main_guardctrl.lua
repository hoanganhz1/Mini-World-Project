local main_guardCtrl = Class("main_guardCtrl", ClassList.UIBaseCtrl)

function main_guardCtrl:Create(param)
  return ClassList.main_guardCtrl.new(param)
end

function main_guardCtrl:Init(param)
end

function main_guardCtrl:Start()
end

function main_guardCtrl:Refresh()
end

function main_guardCtrl:Reset()
end

function main_guardCtrl:FGUIHandleEvent(eventName)
end

function main_guardCtrl:Btn_guardClick(obj, context)
  local main_guardModel = ClassList.main_guardModel
  local status = GetInst("MainGuardManager").status or {}
  if not status.join_status then
    standReportEvent("9803", "BUTTON", "Start", "click")
    main_guardModel:ReqOpenGuard(nil, main_guardModel:handler(main_guardModel, main_guardModel.onGuardOpenBack))
  elseif status.join_status == 2 then
    standReportEvent("9803", "BUTTON", "Receive", "click")
    main_guardModel:ReqGetReward(nil, main_guardModel:handler(main_guardModel, main_guardModel.onGetRewardBack))
  elseif status.join_status == 1 then
    if status.sign_status == 1 then
      standReportEvent("9803", "BUTTON", "IEncrease", "click")
      main_guardModel:ReqSignUp(nil, main_guardModel:handler(main_guardModel, main_guardModel.onSignUpBack))
    else
      ShowGameTips(GetS(101307))
    end
  elseif status.join_status == 0 then
    standReportEvent("9803", "BUTTON", "Start", "click")
    main_guardModel:ReqOpenGuard(nil, main_guardModel:handler(main_guardModel, main_guardModel.onGuardOpenBack))
  end
end

function main_guardCtrl:Btn_not_clickableClick(obj, context)
  ShowGameTips(GetS(101307))
end

function main_guardCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_guardAutoGen")
end

function main_guardCtrl:Btn_rulesClick(obj, context)
  standReportEvent("9803", "BUTTON", "Help", "click")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("main_guard_rules", "miniui/miniworld/signin", "main_guard_rulesAutoGen")
end

function main_guardCtrl:ShowItemTips(index, obj, select_grid_index)
  if GetClientInfo():isPC() and obj.itemId then
    SetMTipsInfo(-1, "", false, obj.itemId)
  end
end

function main_guardCtrl:HideItemTips()
  if GetClientInfo():isPC() and getglobal("MItemTipsFrame"):IsShown() then
    getglobal("MItemTipsFrame"):Hide()
  end
end

function main_guardCtrl:ShowMobileTips_OnClick(obj, context)
  if GetClientInfo():isMobile() and obj.itemId then
    SetMTipsInfo(-1, "", false, obj.itemId)
  end
end
