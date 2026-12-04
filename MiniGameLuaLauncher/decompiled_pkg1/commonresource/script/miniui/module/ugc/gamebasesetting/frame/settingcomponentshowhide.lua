local SettingComponentShowHide = ClassEx("SettingComponentShowHide", ClassList.SettingComponentBase)

function SettingComponentShowHide:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
end

function SettingComponentShowHide:InitView()
  if self.root and self.config then
    self.widgets = {}
    self.widgets.list = self.root:getChild("list")
    self.widgets.title = self.root:getChild("title")
    self.widgets.shrinkBtn = self.root:getChild("shrinkBtn")
    self.widgets.line = self.root:getChild("line")
    if not self.shrinkBtnKey then
      self.shrinkBtnKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shrinkBtn, UIEventType_Click, function(obj, context)
        if self.OnShrinkBtnClick then
          self:OnShrinkBtnClick(obj, context)
        end
      end)
    end
    if not self.config.bShrink then
      self.config.bShrink = false
    end
    self:Refresh()
    self:DealShrink(self.config.bShrink, false)
  end
end

function SettingComponentShowHide:Refresh()
  self:RefreshComponentList(self.widgets.list, self.config, self.param, self.navigation)
  self.widgets.shrinkBtn:setSelected(self.config.bShrink)
  if self.widgets.title then
    self.widgets.title:setText(self.config.text or "")
  end
  if self.widgets.line then
    self.widgets.line:setVisible(not self.param.isLastItem)
  end
end

function SettingComponentShowHide:OnRemove()
  if self.shrinkBtnKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shrinkBtn, self.shrinkBtnKey)
    self.shrinkBtnKey = nil
  end
end

function SettingComponentShowHide:OnShrinkBtnClick(obj, context)
  if self.widgets.shrinkBtn then
    local isSelected = self.widgets.shrinkBtn:isSelected()
    self:DealShrink(isSelected, true)
    if self.config then
      self.config.bShrink = isSelected
    end
    if self.msgHandler then
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshMain)
    end
  end
end

function SettingComponentShowHide:DealShrink(bShrink, bAnimate)
  if self.widgets.list then
    if bShrink then
      if bAnimate then
        self:SetHeightAnimate(0)
        self.widgets.list:setVisible(true)
      else
        self.widgets.list:setHeight(0)
        if self.listExitKey then
          GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.listExitKey)
          self.listExitKey = nil
        end
        self.listExitKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_Exit, function(obj, context)
          if self.listVisibleKey then
            GetInst("MiniUIScheduler"):unreg(self.listVisibleKey)
            self.listVisibleKey = nil
          end
        end)
        if self.listVisibleKey then
          GetInst("MiniUIScheduler"):unreg(self.listVisibleKey)
          self.listVisibleKey = nil
        end
        self.listVisibleKey = GetInst("MiniUIScheduler"):regGloabel(function()
          self.widgets.list:setVisible(false)
        end, 0.1, 1, 0.1, false)
      end
    elseif self.height then
      if bAnimate then
        self:SetHeightAnimate(self.height)
        self.widgets.list:setVisible(true)
      else
        self.widgets.list:setHeight(self.height)
        self.widgets.list:setVisible(true)
      end
    end
  end
end

function SettingComponentShowHide:OnAnimateEnd(dir)
  if dir == 0 then
    if self.param and self.param.isLastItem then
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_ScrollToBottom)
    end
    if self.widgets.list then
      self.widgets.list:setVisible(true)
    end
  elseif self.widgets.list then
    self.widgets.list:setVisible(false)
  end
end
