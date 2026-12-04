local SettingListItem = ClassEx("SettingListItem", ClassList.SettingItemBase)

function SettingListItem:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  end
  self:Refresh()
end

function SettingListItem:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.cloudflag = self.root:getChild("cloudflag")
    self.cloudflagkey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.cloudflag, UIEventType_click, function(obj, context)
      context:stopPropagation()
      self:OnFlagClick()
    end)
    self.rootclickkey = GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_click, function(obj, context)
      self:OnSelect()
    end)
  end
end

function SettingListItem:OnRemove()
  if self.cloudflagkey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.cloudflag, self.cloudflagkey)
    self.cloudflagkey = nil
  end
  if self.rootclickkey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.root, self.rootclickkey)
    self.rootclickkey = nil
  end
end

function SettingListItem:Refresh()
  if self.root and self.config then
    local values = self.config:getValue(self.idx)
    if self.widgets.title and self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankVaridInfo then
      self.widgets.title:setText(values.name)
    end
    if self.widgets.cloudflag and self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankVaridInfo then
      local curController = self.widgets.cloudflag:getController("c1")
      if curController then
        curController:setSelectedIndex(values.iscloud and 0 or 1)
      end
    end
  end
end

function SettingListItem:OnFlagClick()
  if self.config then
    local values = self.config:getValue(self.idx)
    if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankVaridInfo then
      if not GetInst("VisualCodeSelectorVarlibData"):IsCanNewCloudVar(2) then
        return
      end
      local param = {
        ix = self.idx,
        values = not values.iscloud
      }
      local curController = self.widgets.cloudflag:getController("c1")
      if curController then
        curController:setSelectedIndex(param.values and 0 or 1)
      end
      self.config:setValue(param)
    end
  end
end

function SettingListItem:OnSelect()
  if self.config then
    local values = self.config:getValue(self.idx)
    if values then
      if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankVaridInfo and self.config.setParantValue then
        local ret = self.config:setParantValue({
          ix = self.param.idx,
          value = values.id,
          iscloud = values.iscloud
        })
        if ret == 1 then
          ShowGameTips(GetS(301110), 3)
          return
        end
      end
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToBranch, {isBack = true})
      threadpool:work(function()
        threadpool:wait(0.2)
        self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshBranch)
      end)
    end
  end
end
