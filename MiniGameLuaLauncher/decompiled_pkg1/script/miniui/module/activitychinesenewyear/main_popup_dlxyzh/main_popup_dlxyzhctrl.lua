local main_popup_dlxyzhCtrl = Class("main_popup_dlxyzhCtrl", ClassList.UIBaseCtrl)

function main_popup_dlxyzhCtrl:Create(param)
  return ClassList.main_popup_dlxyzhCtrl.new(param)
end

function main_popup_dlxyzhCtrl:Init(param)
  self.super:Init(param)
end

function main_popup_dlxyzhCtrl:Start()
  self.super:Start()
end

function main_popup_dlxyzhCtrl:Refresh()
  self.super:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  local lantern_tasks = GetInst("TangDynastyDataManager").shangyuan_config.mission
  local hadFireNum = GetInst("TangDynastyDataManager").shangyuan_status.fire_num
  self.view:init_data(lantern_tasks[incomingParam.index].bonus[1].num, lantern_tasks[incomingParam.index].target, hadFireNum)
end

function main_popup_dlxyzhCtrl:Reset()
  self.super:Reset()
end

function main_popup_dlxyzhCtrl:FGUIHandleEvent(eventName)
end

function main_popup_dlxyzhCtrl:FrameClosebtnClick(obj, context)
  local incomingParam = self.model:GetIncomingParam()
  incomingParam.cb()
  GetInst("MiniUIManager"):CloseUI("main_popup_dlxyzhAutoGen")
end

function main_popup_dlxyzhCtrl:Btn_lightupClick(obj, context)
  local incomingParam = self.model:GetIncomingParam()
  local lantern_tasks = GetInst("TangDynastyDataManager").shangyuan_config.mission
  local hadFireNum = GetInst("TangDynastyDataManager").shangyuan_status.fire_num
  if hadFireNum < lantern_tasks[incomingParam.index].target then
    ShowGameTips(GetS(50547))
    return
  end
  local incomingParam = self.model:GetIncomingParam()
  GetInst("TangDynastyDataManager"):ReqLanternGetAward(function(ret)
    if ret.ret == 0 then
      ChineseNewYearRewardUI(12934, ret.msg.bonus.share[1].num)
      incomingParam.cb()
      GetInst("MiniUIManager"):CloseUI("main_popup_dlxyzhAutoGen")
    end
  end, {
    taskId = incomingParam.index
  })
end
