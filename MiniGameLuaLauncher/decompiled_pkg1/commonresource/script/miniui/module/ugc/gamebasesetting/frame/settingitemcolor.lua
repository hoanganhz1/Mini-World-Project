local SettingItemColor = ClassEx("SettingItemColor", ClassList.SettingItemBase)

function SettingItemColor:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
    self._EventList = self:EventTab()
    self.msgHandler:regByEventTab(self._EventList)
  end
  self:Refresh()
end

function SettingItemColor:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.turnBtn = self.root:getChild("turnBtn")
    self.widgets.colorIcon = self.widgets.turnBtn:getChild("color")
    self.evKeyTurnBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.turnBtn, UIEventType_click, function(obj, context)
      self:OnClickBtn()
    end)
  end
end

function SettingItemColor:Refresh()
  if self.root and self.config then
    if self.widgets.title then
      self.widgets.title:setText(self.config.text or "")
    end
    self:RefreshColor()
    local controller1 = self.root:getController("c1")
    if controller1 then
      controller1:setSelectedIndex(0)
    end
    local controller2 = self.root:getController("c2")
    if controller2 then
      controller2:setSelectedIndex(0)
    end
  end
end

function SettingItemColor:OnRemove()
  if self.evKeyTurnBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.turnBtn, self.evKeyTurnBtnClick)
    self.evKeyTurnBtnClick = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemColor:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.SKY_CHANGE_TIME_NODE] = function(eventName, param)
      if self.config and self.config.refreshForChangeTime then
        self:RefreshColor()
      end
    end,
    [GameBaseSettingUIDef.common.SKY_CHANGE_TEMPLATE] = function(eventName, param)
      if self.config and self.config.refreshForSkyTemplate then
        self:RefreshColor()
      end
    end,
    [GameBaseSettingUIDef.common.POSTPROCESS_CHANGE_TEMPLATE] = function(eventName, param)
      if self.config and self.config.refreshForPostProcessTemplate then
        self:RefreshColor()
      end
    end
  }
  return switch
end

function SettingItemColor:OnClickBtn()
  if not GetInst("MiniUIManager"):IsShown("ColorBoardAutoGen") then
    local basePos = self.root:localToGlobal({x = 0, y = 0})
    local frameInterface = GetInst("GameBaseSettingUIInterface")
    local pos = {x = 0, y = 0}
    if frameInterface then
      pos = frameInterface:GetListLTGlobalPos()
    end
    local color = self.config:getValue()
    color = color or {
      r = 255,
      g = 255,
      b = 255
    }
    local title = self.widgets.title:getText()
    GetInst("MiniUIManager"):OpenUI("ColorBoardMain", "miniui/miniworld/ugc_colorboard", "ColorBoardAutoGen", {
      r = color.r,
      g = color.g,
      b = color.b,
      pos = pos,
      title = title,
      changeCallBack = function(data)
        self:OnColorPanelChanged(data)
      end,
      endCallBack = function(data)
        self:OnColorPanelChanged(data)
      end
    })
  else
    GetInst("MiniUIManager"):CloseUI("ColorBoardAutoGen")
  end
end

function SettingItemColor:RefreshColor()
  if self.widgets.colorIcon then
    local color = self.config:getValue()
    if color then
      self.widgets.colorIcon:setColor(color)
    else
      self.widgets.colorIcon:setColor({
        r = 0,
        g = 0,
        b = 0
      })
    end
  end
end

function SettingItemColor:OnColorPanelChanged(data)
  if not data then
    return
  end
  local color = data.color
  if self.widgets.colorIcon then
    self.widgets.colorIcon:setColor(color)
  end
  self.config:setValue(color)
  if self.config.refreshForSkyTemplate and EnvSetData:IsSkyTemplateNotModify() then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.SKY_PARAM_CHANGE)
  elseif self.config.refreshForPostProcessTemplate and EnvSetData:IsPostProcessTemplateNotModify() then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.POSTPROCESS_PARAM_CHANGE)
  end
end
