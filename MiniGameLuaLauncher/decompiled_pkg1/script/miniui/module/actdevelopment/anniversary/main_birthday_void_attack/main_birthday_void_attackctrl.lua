local main_birthday_void_attackCtrl = Class("main_birthday_void_attackCtrl", ClassList.UIBaseCtrl)

function main_birthday_void_attackCtrl:Create(param)
  return ClassList.main_birthday_void_attackCtrl.new(param)
end

function main_birthday_void_attackCtrl:Init(param)
  self.super:Init(param)
end

function main_birthday_void_attackCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_birthday_void_attackCtrl:Refresh()
  self.super:Refresh()
  local mapId = GetInst("ActivityAnniversaryManager"):getVoidAttackMapId()
  GetInst("RoomService"):ReqMapSupportQuickupRent(mapId)
  self:RefreshView()
  standReportEvent("9808", "VOID_ATTACK", "-", "view")
end

function main_birthday_void_attackCtrl:Reset()
  self.super:Reset()
end

function main_birthday_void_attackCtrl:FGUIHandleEvent(eventName)
end

function main_birthday_void_attackCtrl:Btn_rulesClick(obj, context)
  GetInst("ActivityAnniversaryManager"):OpenHelpView(102618)
end

function main_birthday_void_attackCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_birthday_void_attackAutoGen", true)
end

function main_birthday_void_attackCtrl:Btn_enterClick(obj, context)
  threadpool:work(function()
    local mapId = GetInst("ActivityAnniversaryManager"):getVoidAttackMapId()
    local ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(mapId, {forceQuickUpCSRoom = true}, nil, nil, 5)
    if not ret then
      ShowGameTips(tips or GetS(35888))
    else
      GetInst("ActivityAnniversaryManager"):SetBackUI(106)
      GetInst("MiniUIManager"):CloseUI("main_birthday_void_attackAutoGen", true)
      if GetInst("MiniUIManager"):IsShown("main_hallAutoGen") then
        GetInst("MiniUIManager"):CloseUI("main_hallAutoGen", true)
      end
    end
  end)
  standReportEvent("9808", "VOID_ATTACK", "ResistButton", "click")
end

function main_birthday_void_attackCtrl:RefreshView()
  self.view:setTodayCurrency()
end
