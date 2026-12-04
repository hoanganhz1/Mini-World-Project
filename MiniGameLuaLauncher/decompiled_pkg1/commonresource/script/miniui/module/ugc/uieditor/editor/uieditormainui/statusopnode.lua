local StatusOpNode = ClassEx("StatusOpNode", ClassList.UIEditorBaseNode)

function StatusOpNode:Init(param)
  self:initData(param)
  self:initUI()
end

function StatusOpNode:initData(param)
  self.parent = param.parent
  self.model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self.multNode = self.model:GetMultNode()
  self.curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
  self.visible = true
  self.data = {}
  self.data.maxStateNum = 6
end

function StatusOpNode:OnExit()
  self.model = nil
  self.parent = nil
  print("StatusOpNode:OnExit")
end

function StatusOpNode:initUI()
  local rootNode = UIPackage:createObject("UIEditor", "statusMain")
  rootNode:setName("StatusOpNode")
  self.parent:addChild(rootNode)
  rootNode:makeFullScreen()
  rootNode:addRelation(self.parent, Width_RelationType)
  rootNode:addRelation(self.parent, Height_RelationType)
  self.rootNode = rootNode
  self:registerMsg()
  self:Hotfix()
  self.content = self.rootNode:getChild("n0")
  self.list = self.content:getChild("list")
  self.button_add = self.content:getChild("button_add")
  self.button_sure = self.content:getChild("button_sure")
  self.close_button = self.content:getChild("closeButton")
  self.question = self.content:getChild("question")
  self:AddEventListener(self.close_button, UIEventType_Click, function(context)
    self:setVisible(false)
  end)
  self:AddEventListener(self.button_sure, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_exit_clicked, {ok = true})
  end)
  self:AddEventListener(self.button_add, UIEventType_Click, function(context)
    self:OnStateCopyDown()
  end)
  self:SetCallBack(self.list, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderItemNode(idx, obj)
  end)
  self:AddEventListener(self.list, UIEventType_ClickItem, function(context)
    self:OnClickItem(context)
  end)
  self:AddEventListener(self.question, UIEventType_Click, function(context)
    local gpos = self.question:localToGlobal({
      x = self.question:getWidth() / 2,
      y = self.question:getHeight()
    })
    local param = {
      pos = gpos,
      text = GetS(120016),
      width = 392,
      height = 176
    }
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_help_tip, param)
    context:stopPropagation()
  end)
  self.content:setTouchable(true)
  self:AddEventListener(self.content, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
  end)
  self:RefreshUI()
end

function StatusOpNode:RefreshUI()
  self:ConfirmControlller()
  self:RefreshList()
end

function StatusOpNode:ConfirmControlller()
  local controller = self.content:getController("c1")
  if controller then
    local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
    if UIEditorDef.UIEDITOR_STATUS.stateChoose == curEditorModel then
      controller:setSelectedIndex(1)
    else
      local stateList = self.model:GetAllStates()
      if #stateList >= self.data.maxStateNum or UIEditorDef.UIEDITOR_STATUS.choose == curEditorModel then
        controller:setSelectedIndex(2)
      else
        controller:setSelectedIndex(0)
      end
    end
  end
end

function StatusOpNode:RefreshList()
  self.data.uiList = {}
  self.data.stateList = self.model:GetAllStates()
  self.list:setNumItems(#self.data.stateList)
  local stateIndex = self.model:GetCurrentState() or -1
  self:RefreshListSelect(stateIndex)
end

function StatusOpNode:OnClickItem(context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local itemIdx = itemNode:getCustomData() or -1
  if -1 < itemIdx then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_set, {stateIndex = itemIdx})
  end
end

function StatusOpNode:RenderItemNode(idx, obj)
  local itemNode = tolua.cast(obj, "miniui.GButton")
  if itemNode then
    itemNode:setCustomData(idx + 1)
    local stateInfo = self.data.stateList[idx + 1]
    itemNode:getChild("n1"):setText(stateInfo.name)
    local btn_more = itemNode:getChild("n2")
    if UIEditorDef.UIEDITOR_STATUS.stateChoose == self.curEditorModel then
      btn_more:setVisible(false)
    elseif idx == 0 then
      btn_more:setVisible(false)
    else
      self:AddEventListener(btn_more, UIEventType_Click, function(context)
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_set, {
          stateIndex = idx + 1
        })
        threadpool:work(function()
          threadpool:wait(0)
          local pos = btn_more:localToGlobal({x = 0, y = 0})
          local param = {
            pos = pos,
            index = idx + 1,
            oldName = stateInfo.name
          }
          self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_status_menu, param)
        end)
        context:stopPropagation()
      end)
    end
    self.data.uiList[itemNode] = 1
  end
end

function StatusOpNode:RefreshListSelect(selectIdx)
  for itemNode, _ in pairs(self.data.uiList or {}) do
    if not tolua.isnull(itemNode) then
      local itemIdx = itemNode:getCustomData() or -1
      if -1 < itemIdx then
        if itemIdx == selectIdx then
          itemNode:setIcon("ui://UIEditor/tab_select_2")
        else
          itemNode:setIcon("ui://UIEditor/tab_normal_2")
        end
      end
    end
  end
end

function StatusOpNode:RenameState(stateIndex, name)
  for itemNode, _ in pairs(self.data.uiList or {}) do
    if not tolua.isnull(itemNode) then
      local itemIdx = itemNode:getCustomData() or -1
      if itemIdx == stateIndex then
        itemNode:getChild("n1"):setText(name)
      end
    end
  end
end

function StatusOpNode:OnStateCopyDown()
  local stateNum = #self.data.stateList
  if stateNum >= self.data.maxStateNum then
    return
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_copy_ctl, {
    stateIndex = self.model:GetCurrentState()
  })
end

function StatusOpNode:CopyEndSelectNewState()
  if self.model.GetAllStates and self.model.GetCurrentState then
    local stateList = self.model:GetAllStates()
    local stateNum = #stateList
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_set, {stateIndex = stateNum})
  end
end

function StatusOpNode:escKeyboardTouch()
  self:setVisible(false)
  return true
end

function StatusOpNode:setVisible(flg)
  self.rootNode:setVisible(flg)
  self.visible = flg
  if flg then
    self:RefreshUI()
  end
end

function StatusOpNode:isVisible()
  local bShow = self.visible
  return bShow
end

function StatusOpNode:OnMoveStart()
  if self.content then
    self.content:setAlpha(0.2)
  end
end

function StatusOpNode:OnMoveEnd()
  if self.content then
    self.content:setAlpha(1)
  end
end

function StatusOpNode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_set] = function(eventName, param)
      if not self.visible then
        return
      end
      self:RefreshListSelect(param.stateIndex or -1)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_delete_complete] = function(eventName, param)
      if not self.visible then
        return
      end
      self:RefreshList()
      self:ConfirmControlller()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_copy] = function(eventName, param)
      self:CopyEndSelectNewState()
      if not self.visible then
        return
      end
      self:RefreshList()
      self:ConfirmControlller()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_rename] = function(eventName, param)
      if not self.visible then
        return
      end
      if param.stateIndex and param.name then
        self:RenameState(param.stateIndex, param.name)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_start] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_end] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveEnd()
    end
  }
  return switch
end
