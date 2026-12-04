activity_home_help_type = {
  GetMiniBeanReward = "GetMiniBeanReward",
  Sgin = "Sgin",
  Time_limited_gift = "Time_limited_gift"
}
activity_home_help_server_time = nil
activity_Time_limited_gift_time = nil
activity_Time_limited_gift_time_change = nil
activity_Time_limited_gift_zone = nil
local activity_home_helpAutoGen = Class("activity_home_helpAutoGen", ClassList.MiniUICommonNodeClass)
print("activity_home_helpAutoGen has been requiere")

function activity_home_helpAutoGen:init(param)
  print("activity_home_helpAutoGen:init")
  self.root = self.rootNode
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(30)
  self.root:setOpaque(false)
  if not self.firstInit then
    self:GetHandleNodes()
    self:RegisterUIEvents()
  end
  self.firstInit = 0
  self.helpType = param and param.helpType
  print("activity_home_helpAutoGen:init complete")
end

function activity_home_helpAutoGen:RegisterUIEvents()
  print("has regist event ")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnClose, UIEventType_Click, function(obj, context)
    print("activity_home_helpAutoGen invoke close ")
    GetInst("MiniUIManager"):CloseUI("activity_home_helpAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnReset, UIEventType_Click, function(obj, context)
    print("activity_home_helpAutoGen invoke ReqReset ")
    local param = self.widgets.inputReset:getText()
    if self.helpType == activity_home_help_type.GetMiniBeanReward then
      ShowGameTipsWithoutFilter("\230\154\130\228\184\141\230\148\175\230\140\129\229\189\147\229\137\141\230\181\139\232\175\149")
    else
      activity_home_patService:ReqReset(param)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnSetTime, UIEventType_Click, function(obj, context)
    local param = self.widgets.inputTime:getText()
    if self.helpType == activity_home_help_type.GetMiniBeanReward then
      if tonumber(param) then
        ShowGameTipsWithoutFilter("\232\174\190\231\189\174\230\151\182\233\151\180\230\136\144\229\138\159")
        activity_home_help_server_time = tonumber(param)
      else
        ShowGameTipsWithoutFilter("\232\174\190\231\189\174\230\151\182\233\151\180\229\164\177\232\180\165")
      end
    elseif self.helpType == activity_home_help_type.Time_limited_gift then
      if get_game_env() == 11 then
        activity_Time_limited_gift_time = tonumber(param)
        local timeStr = os.date("%Y-%m-%d %H:%M:%S", activity_Time_limited_gift_time)
        ShowGameTipsWithoutFilter("\229\145\168\230\156\171\233\153\144\230\151\182\229\165\189\231\164\188\230\156\141\229\138\161\229\153\168\230\151\182\233\151\180\232\174\190\231\189\174\228\184\186" .. timeStr)
        activity_Time_limited_gift_time_change = true
      else
        ShowGameTipsWithoutFilter("\232\175\165\231\142\175\229\162\131\228\184\141\230\148\175\230\140\129\228\191\174\230\148\185\230\151\182\233\151\180_" .. tostring(get_game_env()))
      end
    else
      activity_home_patService:ReqSetTime(param)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.btnSetTimeZone, UIEventType_Click, function(obj, context)
    local param = self.widgets.inputTimeZone:getText()
    if self.helpType == activity_home_help_type.GetMiniBeanReward then
      ShowGameTipsWithoutFilter("\230\154\130\228\184\141\230\148\175\230\140\129\229\189\147\229\137\141\230\181\139\232\175\149")
    elseif self.helpType == activity_home_help_type.Time_limited_gift then
      if get_game_env() == 11 then
        activity_Time_limited_gift_zone = tonumber(param)
        activity_Time_limited_gift_zone = activity_Time_limited_gift_zone or 0
        ShowGameTipsWithoutFilter("\229\145\168\230\156\171\233\153\144\230\151\182\229\165\189\231\164\188\232\174\190\231\189\174\230\151\182\229\140\186\230\136\144\229\138\159:" .. tostring(activity_Time_limited_gift_zone))
        activity_Time_limited_gift_time_change = true
      else
        ShowGameTipsWithoutFilter("\232\175\165\231\142\175\229\162\131\228\184\141\230\148\175\230\140\129\228\191\174\230\148\185\230\151\182\229\140\186_" .. tostring(get_game_env()))
      end
    else
      activity_home_patService:ReqSetTimeZone(param)
    end
  end)
end

function activity_home_helpAutoGen:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnClose = self.root:getChild("btn_close")
  self.widgets.btnReset = self.root:getChild("reset_sign_btn_sure")
  self.widgets.btnSetTime = self.root:getChildByPath("time_sign_btn_sure")
  self.widgets.btnSetTimeZone = self.root:getChildByPath("time_zone_btn_sure")
  self.widgets.inputReset = self.root:getChild("reset_sign_input")
  self.widgets.inputTime = self.root:getChildByPath("time_sign_input")
  self.widgets.inputTimeZone = self.root:getChildByPath("time_zone_input")
end
