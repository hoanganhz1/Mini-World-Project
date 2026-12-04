local SettingItemFlatTitle = ClassEx("SettingItemFlatTitle", ClassList.SettingItemBase)

function SettingItemFlatTitle:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  end
  self:Refresh()
end

function SettingItemFlatTitle:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.button = self.root:getChild("button")
    self.widgets.title = self.root:getChild("title")
    if self.config.id == "GameTotalExp" then
      local txt = self.widgets.button:getChild("title")
      local icon = self.widgets.button:getChild("n4")
      icon:setVisible(false)
      txt:setVisible(true)
    end
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button, UIEventType_Click, function(obj, context)
      if self.OnButtonClick then
        self:OnButtonClick(obj, context)
      end
    end)
  end
end

function SettingItemFlatTitle:Refresh()
  if self.config then
    self.widgets.title:setText(self.config.text or "")
    if self.config and self.config.getValue and self.config.id == "GameTotalExp" then
      local value = self.config:getValue()
      self.widgets.title:setText(GetS(34200, value))
    end
  end
end

function SettingItemFlatTitle:OnButtonClick(obj, context)
  if self.widgets.button and self.config and self.config and self.config.reSetValue and self.config.id == "GameTotalExp" then
    self.config:reSetValue()
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshBranch)
  end
end
