local AIEditorProjectBindList = ClassEx("AIEditorProjectBindList")

function AIEditorProjectBindList:Create(param)
  return ClassList.AIEditorProjectBindList.new(param)
end

function AIEditorProjectBindList:Init(param)
  self.root = param.root
  self:InitView()
  self:RegisterEvent()
  self.root:setVisible(false)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function AIEditorProjectBindList:InitView()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("close")
  self.widgets.list = self.root:getChild("list")
end

function AIEditorProjectBindList:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function AIEditorProjectBindList:OnRefresh()
  local uuid = self._uuid
  local actorList = GetInst("AILibDBManager"):GetProjectBindedActor(uuid)
  local actors = {}
  for i, v in ipairs(actorList) do
    local actorId = v.actorid
    local def = ModEditorMgr:getMonsterDefById(actorId) or MonsterCsv:get(actorId)
    if def then
      table.insert(actors, {
        name = def.Name,
        actorid = actorId
      })
    end
  end
  self._actors = actors
  self.widgets.list:setNumItems(#actors)
  local y = self.pos.y
  local screenSize = GRoot:getInstance():getSize()
  if y + self.root:getHeight() > screenSize.height then
    y = screenSize.height - self.root:getHeight()
  end
  self.root:setY(y)
end

function AIEditorProjectBindList:RegisterEvent()
  self.widgets.closeBtn:addEventListener(UIEventType_Click, function(context)
    self:CloseCallBack()
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:ListRender(comp, idx, obj)
  end)
end

function AIEditorProjectBindList:ListRender(comp, idx, obj)
  local data = self._actors[idx + 1]
  obj = tolua.cast(obj, "miniui.GComponent")
  obj:getChild("title"):setText(data.name)
  MiniuiSetActorIcon(obj:getChild("icon"), data.actorid)
end

function AIEditorProjectBindList:CloseCallBack()
  self.root:setVisible(false)
end

function AIEditorProjectBindList:EventTab()
  local switch = {
    [AIDefine.msg.SHOW_PROJECT_BIND_LIST] = function(eventName, param)
      self._uuid = param.uuid
      self.root:setVisible(true)
      self.pos = param.inputParam and param.inputParam.cellgPos
      self:OnRefresh()
    end,
    [AIDefine.msg.CLOSE_TREE_LIST] = function()
      self.root:setVisible(false)
    end,
    [AIDefine.msg.CLICK_EMPTY] = function()
      self.root:setVisible(false)
    end,
    [AIDefine.msg.SHOW_TOP_MENU] = function()
      self.root:setVisible(false)
    end,
    [AIDefine.msg.SHOW_TREELIST_ITEMMENU] = function()
      self.root:setVisible(false)
    end
  }
  return switch
end
