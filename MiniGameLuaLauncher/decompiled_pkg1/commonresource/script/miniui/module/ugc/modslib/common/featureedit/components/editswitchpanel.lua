local EditSwitchPanel = ClassEx("EditSwitchPanel", ClassList.EditComponentBase)

function EditSwitchPanel:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function EditSwitchPanel:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.switch = self.root:getChild("btn")
    self:OnRemove()
    self.widgets.switch:addEventListener(UIEventType_Click, function(context)
      self:OnSwitchClick()
    end)
  end
end

function EditSwitchPanel:OnRemove()
end

function EditSwitchPanel:Refresh()
  if self.param then
    local stringId = self.param.StringId
    if stringId then
      self.widgets.title:setText(GetS(stringId))
    end
    local CurValue = self.param.CurValue
    if self.widgets.switch then
      self.widgets.switch:setSelected(CurValue ~= 0 and true or false)
    end
  end
end

function EditSwitchPanel:OnSwitchClick()
  local state = self.widgets.switch:isSelected()
  local index = self.idx
  self.model:SaveUIWidgetData(index, state and 1 or 0)
end
