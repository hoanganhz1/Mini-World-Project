local MultiOptionFrameView = ClassEx("MultiOptionFrameView", ClassList.UIBaseView)

function MultiOptionFrameView:Create(param)
  return ClassList.MultiOptionFrameView.new(param)
end

function MultiOptionFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3000)
end

function MultiOptionFrameView:Update(param)
  self.param = param
  self.widgets.title:setText(param.titleStr)
  self.widgets.desc:setText(param.descStr)
  self:InitListView(param.optionList)
end

function MultiOptionFrameView:InitListView(optionList)
  local count = #optionList
  self.widgets.list:setNumItems(count)
end

function MultiOptionFrameView:ListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if self.param and self.param.optionList and self.param.optionList[index] then
    local panel = tolua.cast(obj, "miniui.GComponent")
    if panel then
      local data = self.param.optionList[index]
      local title = panel:getChild("title")
      title:setText(GetS(data.NameStringId) or "")
      local btn = panel:getChild("btn")
      local state = false
      if self.param.values and self.param.values[index] then
        state = true
      end
      btn:setSelected(state)
      if not self.param.optionIds then
        self.param.optionIds = {}
      end
      self.param.optionIds[index] = state
      btn:addEventListener(UIEventType_Click, function(context)
        if not tolua.isnull(self.root) and self.OnBtnClick then
          self:OnBtnClick(btn, index)
        end
      end)
    end
  end
end

function MultiOptionFrameView:OnBtnClick(btn, index)
  local state = btn:isSelected()
  if not self.param.optionIds then
    self.param.optionIds = {}
  end
  self.param.optionIds[index] = state
end
