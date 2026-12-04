local activity_douluo_videoCtrl = Class("activity_douluo_videoCtrl", ClassList.UIBaseCtrl)

function activity_douluo_videoCtrl:Create(param)
  return ClassList.activity_douluo_videoCtrl.new(param)
end

function activity_douluo_videoCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_videoCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_videoCtrl:Refresh()
  self.super:Refresh()
  self.videoIsFinsh = false
  self:PlayVideo()
  GetClientInfo():setMusicPause(true)
end

function activity_douluo_videoCtrl:Reset()
  self.super:Reset()
  GetClientInfo():setMusicPause(false)
  local param = self.model:GetIncomingParam()
  local stage = param and param.stage
  if stage == 1 then
    if self.videoIsFinsh then
      standReportEvent("9814", "MINI_DOULUO_SOUL_STRIKE", "VideoPopup", "view", {standby1 = 1})
    else
      standReportEvent("9814", "MINI_DOULUO_SOUL_STRIKE", "VideoPopup", "view", {standby1 = 0})
    end
  elseif stage == 2 then
    if self.videoIsFinsh then
      standReportEvent("9814", "MINI_DOULUO_LEGEND_LAND", "VideoPopup", "view", {standby1 = 1})
    else
      standReportEvent("9814", "MINI_DOULUO_LEGEND_LAND", "VideoPopup", "view", {standby1 = 0})
    end
  elseif stage == 3 then
    if self.videoIsFinsh then
      standReportEvent("9814", "MINI_DOULUO_ULTIMATE_BATTLE", "VideoPopup", "view", {standby1 = 1})
    else
      standReportEvent("9814", "MINI_DOULUO_ULTIMATE_BATTLE", "VideoPopup", "view", {standby1 = 0})
    end
  end
end

function activity_douluo_videoCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_videoCtrl:VideoPlayFinshCallBack(videoType)
  self.videoIsFinsh = true
end

function activity_douluo_videoCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_videoAutoGen", true)
end

function activity_douluo_videoCtrl:PlayVideo()
  local param = self.model:GetIncomingParam()
  local inType = param.inType
  local url
  if inType and inType == 1 then
    self.view.widgets.title:setText(GetS(103408))
    url = GetInst("ActivityDouluoManager"):GetPlayUrl()
  elseif inType and inType == 2 then
    self.view.widgets.title:setText(GetS(103408))
    url = GetInst("ActivityDouluoManager"):GetRaiderVideoUrl()
  else
    local stage = param and param.stage
    local key = "url_" .. get_game_lang() or 0
    local config_stage = GetInst("ActivityDouluoManager").config_stage
    url = config_stage[stage][key] and config_stage[stage][key] or config_stage[stage].url
    self.view.widgets.title:setText(GetS(103325 + stage - 1))
  end
  threadpool:delay(0.2, function()
    if GetInst("MiniUIManager"):IsShown("activity_douluo_video") then
      VideoControlMgrLua:PlayInGLoader(self.view.widgets.loader_video, url, 666)
    end
  end)
end

function activity_douluo_videoCtrl:Btn_playClick(obj, context)
end
