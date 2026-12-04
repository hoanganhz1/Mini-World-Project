local MiniUITaskMain = Class("MiniUITaskMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUITaskMain")

function MiniUITaskMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self:updateTaskInfo()
end

function MiniUITaskMain:onLoad()
  if not self.rootNode then
    return
  end
  self.model = ClassList.MiniUITaskModel:new()
  self.view = ClassList.MiniUITaskView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUITaskMain:onShow()
  self:setOperateUI(true)
end

function MiniUITaskMain:onHide()
  self:setOperateUI(false)
end

function MiniUITaskMain:onRemove()
  self:setOperateUI(false)
end

function MiniUITaskMain:updateListData()
  local data = self.model:getListData()
  local list = self.view:getlist()
  if not list then
    return
  end
  list:setNumItems(#data)
end

function MiniUITaskMain:unRegister()
  GetInst("MiniUIComponents"):clearCallback(self.view.list, "GList.itemRenderer", nil)
end

function MiniUITaskMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUITaskMain")
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.list, "GList.itemRenderer", function(comp, idx, obj)
    self:renderTabListItem(comp, idx, obj)
  end)
end

function MiniUITaskMain:updateTaskInfo()
  local listData = {}
  local data = GetInst("HomeLandGuideTaskManager"):GetTaskInfo()
  local finish = GetInst("HomeLandGuideTaskManager"):GetTaskFinishData()
  local commit = GetInst("HomeLandGuideTaskManager"):GetTaskCommitData()
  for k, v in pairs(data) do
    if v.flag == 0 then
      table.insert(listData, {
        id = v.id
      })
    end
  end
  for k, v in pairs(finish) do
    table.insert(listData, {id = v})
  end
  for k, v in pairs(commit) do
    table.insert(listData, {id = v})
  end
  self.model:setListData(listData)
  self:updateListData()
end

function MiniUITaskMain:renderTabListItem(comp, idx, obj)
  local data = self.model:getListData()
  self.view:renderTabListItem(comp, idx, obj, data)
end
