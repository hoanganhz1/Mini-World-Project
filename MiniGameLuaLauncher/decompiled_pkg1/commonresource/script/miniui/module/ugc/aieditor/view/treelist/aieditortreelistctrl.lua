local AIEditorTreeListCtrl = ClassEx("AIEditorTreeListCtrl")

function AIEditorTreeListCtrl:Create(param)
  return ClassList.AIEditorTreeListCtrl.new(param)
end

function AIEditorTreeListCtrl:Init(param)
  self.define = {}
  self.incomingParam = param.incomingParam
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function AIEditorTreeListCtrl:Start()
  self:InitView()
end

function AIEditorTreeListCtrl:OnRefresh()
  local datas = self.model:getData()
  self.view:RenderList(#datas)
  self.view.widgets.search:setText("")
  self.view:RefreshTips(true)
end

function AIEditorTreeListCtrl:OnReset()
end

function AIEditorTreeListCtrl:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self._bindList:OnRemove()
end

function AIEditorTreeListCtrl:InitView()
  self.view:InitView()
  self:RegisetEvent()
  local bindList = ClassList.AIEditorProjectBindList.new({
    root = self.view.root:getChild("bindList")
  })
  self._bindList = bindList
end

function AIEditorTreeListCtrl:ListRender(comp, idx, obj)
  local data = self.model:GetCurListData()[idx + 1]
  self.view:ListRender(data, idx, obj)
  local more = obj:getChild("more")
  more:addEventListener(UIEventType_Click, function(context)
    context:stopPropagation()
    local data = {
      pos = context:getInput():getPosition(),
      uuid = data.uuid,
      name = data.name,
      bindNum = data.bindNum,
      bindtext = data.bindtext,
      cellgPos = obj:localToGlobal({x = 0, y = 0})
    }
    self._msgHandler:dispatcher(AIDefine.msg.SHOW_TREELIST_ITEMMENU, data)
  end, 101)
  obj:addEventListener(UIEventType_Click, function(context)
    GetInst("AIEditorUIHelper"):ChooseProject(data.uuid)
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.CLOSE_TREE_LIST)
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.RESET_WORKSPACE)
  end, 101)
end

function AIEditorTreeListCtrl:RegisetEvent()
  local widgets = self.view.widgets
  GetInst("AIEditorFunction"):SetCallBack(widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:ListRender(comp, idx, obj)
  end)
  self.view.root:addEventListener(UIEventType_TouchBegin, function(context)
    if GetInst("AIEditorFunction"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_ITEMMENU)
  end)
  widgets.newTree:addEventListener(UIEventType_Click, function()
    GetInst("AIEditorUIHelper"):CreateAndChooseProject()
    self._msgHandler:dispatcher(AIDefine.msg.OPEN_TREE_LIST)
    self._msgHandler:dispatcher(AIDefine.msg.RESET_WORKSPACE)
    GetInst("AIEditorInterface"):StandReportEventEditor("GLOBAL_CARD", "NewTree", "click")
  end)
  widgets.search:addEventListener(UIEventType_GainFocus, function(context)
    self.view:RefreshTips(false)
  end)
  widgets.search:addEventListener(UIEventType_LostFocus, function(context)
    local text = widgets.search:getText()
    if text == "" then
      self.view:RefreshTips(true)
    else
      self.view:RefreshTips(false)
      local datas = self.model:getData(text)
      self.view:RenderList(#datas)
    end
  end)
  widgets.closeSearch:addEventListener(UIEventType_TouchBegin, function(context)
    context:stopPropagation()
  end)
  widgets.closeSearch:addEventListener(UIEventType_Click, function(context)
    self._msgHandler:dispatcher(AIDefine.msg.CLOSE_ITEMMENU)
    local datas = self.model:getData()
    self.view:RenderList(#datas)
    widgets.search:setText("")
    self.view:RefreshTips(true)
    context:stopPropagation()
  end)
end

function AIEditorTreeListCtrl:EventTab()
  local switch = {
    [AIDefine.msg.SWITCH_TREE_LIST] = function()
      local eventTb = {}
      if self.view.root:isVisible() then
        self._msgHandler:dispatcher(AIDefine.msg.CLOSE_TREE_LIST)
        eventTb.standby1 = 0
      else
        self._msgHandler:dispatcher(AIDefine.msg.OPEN_TREE_LIST)
        eventTb.standby1 = 1
      end
      GetInst("AIEditorInterface"):StandReportEventEditor("LEFT_BAR", "GlobalButton", "click", eventTb)
    end,
    [AIDefine.msg.OPEN_TREE_LIST] = function()
      self:OnRefresh()
      self.view.root:setVisible(true)
    end,
    [AIDefine.msg.CLOSE_TREE_LIST] = function()
      self.view.root:setVisible(false)
    end,
    [AIDefine.msg.BLOCK_TEMPLETE_LIST_OPEND] = function()
      self.view.root:setVisible(false)
    end,
    [AIDefine.msg.CLICK_EMPTY] = function()
      self.view.root:setVisible(false)
    end,
    [AIDefine.msg.UPDATE_PROJECT_NAME] = function(eventName, params)
      self.view:UpdateName(params.uuid, params.name)
    end
  }
  return switch
end
