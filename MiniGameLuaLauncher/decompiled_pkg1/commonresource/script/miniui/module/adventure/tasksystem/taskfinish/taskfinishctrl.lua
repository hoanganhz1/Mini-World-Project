local TaskFinishCtrl = Class("TaskFinishCtrl", ClassList.MiniUICommonNodeClass)

function TaskFinishCtrl:init(param)
  local taskDef = param.def
  print("TaskFinishCtrl:init", param, taskDef)
  self.m_TaskDef = taskDef
  self.txt_content:setText(taskDef.Name)
  self.txt_num:setText("X " .. taskDef.RewardNum)
  if taskDef.RewardID == 0 then
    self.loader_star:setVisible(true)
    self.loader_item:setVisible(false)
  else
    self.loader_item:setTexture(MiniuiGetItemIconTexture(taskDef.RewardID))
    self.loader_star:setVisible(false)
    self.loader_item:setVisible(true)
  end
  if string.find(taskDef.Icon, "#") then
    local str = taskDef.Icon
    self.loader_icon:setURL("ui/roleicons/" .. string.sub(str, 2) .. ".png")
  elseif taskDef.Icon ~= "" then
    self.loader_icon:setTexture(MiniuiGetItemIconTexture(taskDef.Icon))
  end
  self.m_Tick = param.time or 50
  threadpool:work(function()
    while self.m_Tick > 0 do
      threadpool:wait(0.1)
      self.m_Tick = self.m_Tick - 1
    end
    GetInst("TaskSystemManager"):CloseTaskFinishView()
  end)
end

function TaskFinishCtrl:onLoad()
  print("TaskFinishCtrl:onLoad")
  if not self.rootNode then
    return
  end
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  self.rootNode:setPosition(width / 2 - self.rootNode:getWidth() / 2, 0)
  self.rootNode:getChild("txt_title"):setText(GetS(648))
  self.txt_content = self.rootNode:getChild("txt_content")
  self.rootNode:getChild("txt_reward"):setText(GetS(90005))
  self.txt_num = self.rootNode:getChild("txt_num")
  self.loader_star = self.rootNode:getChild("loader_star")
  self.rootNode:getChild("txt_gain"):setText(GetS(90024))
  self.loader_icon = self.rootNode:getChild("loader_icon")
  self.loader_item = self.rootNode:getChild("loader_item")
  self:registerEventCallbacks()
end

function TaskFinishCtrl:registerEventCallbacks()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  self.m_EventList = {}
  local pair = {}
  pair.key = MiniUIEventDispatcher:addEventListener(self.rootNode, UIEventType_Click, function(obj, context)
    self:rootNodeOnClick(obj, context)
  end)
  pair.obj = self.rootNode
  table.insert(self.m_EventList, pair)
end

function TaskFinishCtrl:onShow()
  self:setOperateUI(false)
  GetMusicManager():PlaySound2D("sounds/ui/info/achievement_complete.ogg", 1)
end

function TaskFinishCtrl:onHide()
  self:setOperateUI(false)
end

function TaskFinishCtrl:onRemove()
  self:setOperateUI(false)
  self:unRegisterEventCallbacks()
end

function TaskFinishCtrl:unRegisterEventCallbacks()
  local size = #self.m_EventList
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  for i = 1, size do
    local event = self.m_EventList[i]
    MiniUIEventDispatcher:removeEventListener(event.obj, event.key)
  end
end

function TaskFinishCtrl:rootNodeOnClick(obj, context)
  self.m_Tick = 0
  if CurMainPlayer and self.m_TaskDef and TaskSubSystem:GetTaskRewardState(CurMainPlayer:getObjId(), self.m_TaskDef.ID) == TASK_CAN_RECEIVE then
    TaskSubSystem:GetTaskReward(CurMainPlayer:getObjId(), self.m_TaskDef.ID)
  end
  GetMusicManager():PlaySound2D("sounds/ui/info/achievement_complete.ogg", 1)
end
