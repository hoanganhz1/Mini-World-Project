local EditTitlePanel = ClassEx("EditTitlePanel", ClassList.EditComponentBase)

function EditTitlePanel:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function EditTitlePanel:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.line = self.root:getChild("line")
  end
end

function EditTitlePanel:OnRemove()
end

function EditTitlePanel:Refresh()
  if self.param then
    local stringId = self.param.StringId
    if stringId then
      self.widgets.title:setText(GetS(stringId))
      self.widgets.title:setVisible(true)
    else
      self.widgets.title:setVisible(false)
      self.widgets.line:setVisible(false)
    end
  end
end
