local activity_douluo_stage3Ctrl = Class("activity_douluo_stage3Ctrl", ClassList.UIBaseCtrl)

function activity_douluo_stage3Ctrl:Create(param)
  return ClassList.activity_douluo_stage3Ctrl.new(param)
end

function activity_douluo_stage3Ctrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_stage3Ctrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_stage3Ctrl:Refresh()
  self.super:Refresh()
  local maps = GetInst("ActivityDouluoManager").config_stage[3].map
  GetInst("RoomService"):ReqMapSupportQuickupRent(maps[1].mapID)
  self:RefreshActivityTime()
  standReportEvent("9814", "MINI_DOULUO_ULTIMATE_BATTLE", "-", "view")
end

function activity_douluo_stage3Ctrl:RefreshActivityTime()
  local config_parse = GetInst("ActivityDouluoManager").config_parse
  if config_parse then
    local sm = string.sub(config_parse.stage[3].startTime, 6, 7)
    local sd = string.sub(config_parse.stage[3].startTime, 9, 10)
    local em = string.sub(config_parse.stage[3].endTime, 6, 7)
    local ed = string.sub(config_parse.stage[3].endTime, 9, 10)
    local time = string.format("%s/%s-%s/%s", sm, sd, em, ed)
    self.view.widgets.time:setText(GetS(103420, time))
  end
end

function activity_douluo_stage3Ctrl:Reset()
  self.super:Reset()
end

function activity_douluo_stage3Ctrl:FGUIHandleEvent(eventName)
end

function activity_douluo_stage3Ctrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_stage3AutoGen", true)
end

function activity_douluo_stage3Ctrl:Btn_videoClick(obj, context)
  GetInst("ActivityDouluoManager"):OpenVideo(3)
  standReportEvent("9814", "MINI_DOULUO_ULTIMATE_BATTLE", "VideoButton", "click")
end

function activity_douluo_stage3Ctrl:Btn_gameClick(obj, context)
  local mapArr = GetInst("ActivityDouluoManager").config_stage[3].map
  threadpool:work(function()
    ReqMapInfo({
      mapArr[1].mapID
    }, function(maps)
      EnterMap(maps, nil, function(ret)
        if not ret then
          ShowGameTips(GetS(35888))
        else
          GetInst("MiniUIManager"):CloseUI("activity_douluo_stage3AutoGen", true)
          GetInst("MiniUIManager"):CloseUI("activity_douluo_mainAutoGen", true)
          GetInst("ActivityDouluoManager"):SetBackUI(303)
        end
      end)
    end)
  end)
  standReportEvent("9814", "MINI_DOULUO_ULTIMATE_BATTLE", "GoButton", "click")
end
