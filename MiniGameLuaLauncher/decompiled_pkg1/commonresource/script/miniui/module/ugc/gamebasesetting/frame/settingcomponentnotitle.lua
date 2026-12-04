local SettingComponentNoTitle = ClassEx("SettingComponentNoTitle", ClassList.SettingComponentBase)

function SettingComponentNoTitle:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function SettingComponentNoTitle:InitView()
  if self.root and self.config then
    self.widgets = {}
    self.widgets.list = self.root:getChild("list")
    self.widgets.line = self.root:getChild("line")
  end
end

function SettingComponentNoTitle:Refresh()
  self:RefreshComponentList(self.widgets.list, self.config, self.param, self.navigation)
  if self.widgets.list and self.height then
    self.widgets.list:setHeight(self.height)
  end
  if self.widgets.line then
    self.widgets.line:setVisible(not self.param.isLastItem)
  end
end
