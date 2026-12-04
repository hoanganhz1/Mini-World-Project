local OptionFrameView = ClassEx("OptionFrameView", ClassList.UIBaseView)

function OptionFrameView:Create(param)
  return ClassList.OptionFrameView.new(param)
end

function OptionFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3000)
end

function OptionFrameView:Update(param)
  self.param = param
  self.widgets.title:setText(param.txtTitle)
  self.widgets.desc:setText(param.txtDesc)
  if param.frameLevel and param.frameLevel > 0 then
    self.root:SetFrameLevel(param.frameLevel)
  end
  self.mainController:setSelectedIndex(param.descControllerIdx or 0)
  self:InitListView(param.optionList)
end

function OptionFrameView:InitListView(optionList)
  local count = #optionList
  self.widgets.list:setNumItems(count)
end

function OptionFrameView:ListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if self.param and self.param.optionList and self.param.optionList[index] then
    local btn = tolua.cast(obj, "miniui.GButton")
    if btn then
      local data = self.param.optionList[index]
      btn:setTitle(data.txtName or "")
      local btnEdit = btn:getChild("btnEdit")
      if btnEdit then
        btnEdit:setVisible(false)
        if data.callbackOnEdit and type(data.callbackOnEdit) == "function" then
          btnEdit:setVisible(true)
          if btnEdit.handle then
            GetInst("MiniUIEventDispatcher"):removeEventListener(btnEdit, btn.handle)
          end
          btnEdit.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btnEdit, UIEventType_Click, function(obj, context)
            context:stopPropagation()
            data.callbackOnEdit("ok", idx)
          end)
        end
      end
    end
  end
end
