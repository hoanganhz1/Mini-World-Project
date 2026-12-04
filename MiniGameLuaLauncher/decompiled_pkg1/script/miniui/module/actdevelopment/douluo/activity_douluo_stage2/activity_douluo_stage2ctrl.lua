local activity_douluo_stage2Ctrl = Class("activity_douluo_stage2Ctrl", ClassList.UIBaseCtrl)

function activity_douluo_stage2Ctrl:Create(param)
  return ClassList.activity_douluo_stage2Ctrl.new(param)
end

function activity_douluo_stage2Ctrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_stage2Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_stage2Ctrl:Refresh()
  self.super:Refresh()
  local maps = GetInst("ActivityDouluoManager").config_stage[2].map
  GetInst("RoomService"):ReqMapSupportQuickupRent(maps[1].mapID)
  standReportEvent("9814", "MINI_DOULUO_LEGEND_LAND", "-", "view")
end

function activity_douluo_stage2Ctrl:Reset()
  self.super:Reset()
end

function activity_douluo_stage2Ctrl:FGUIHandleEvent(eventName)
end

function activity_douluo_stage2Ctrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_stage2AutoGen", true)
end

function activity_douluo_stage2Ctrl:Btn_videoClick(obj, context)
  standReportEvent("9814", "MINI_DOULUO_LEGEND_LAND", "VideoButton", "click")
  GetInst("ActivityDouluoManager"):OpenVideo(2)
end

function activity_douluo_stage2Ctrl:Btn_gameClick(obj, context)
  local mapArr = GetInst("ActivityDouluoManager").config_stage[2].map
  threadpool:work(function()
    ReqMapInfo({
      mapArr[1].mapID
    }, function(maps)
      EnterMap(maps, nil, function(ret)
        if not ret then
          ShowGameTips(GetS(35888))
        else
          GetInst("MiniUIManager"):CloseUI("activity_douluo_stage2AutoGen", true)
          GetInst("MiniUIManager"):CloseUI("activity_douluo_mainAutoGen", true)
          GetInst("ActivityDouluoManager"):SetBackUI(302)
        end
      end)
    end)
  end)
  standReportEvent("9814", "MINI_DOULUO_LEGEND_LAND", "GoButton", "click")
end

function activity_douluo_stage2Ctrl:Btn_shopClick(obj, context)
  GetInst("ActivityDouluoManager"):OpenShop()
end
