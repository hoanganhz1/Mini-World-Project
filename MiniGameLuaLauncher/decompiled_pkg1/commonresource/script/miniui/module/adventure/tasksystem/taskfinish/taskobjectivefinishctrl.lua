local TaskObjectiveFinishCtrl = Class("TaskObjectiveFinishCtrl", ClassList.MiniUICommonNodeClass)

function TaskObjectiveFinishCtrl:init(param)
  local def = param.def
  self.title_task_name_finish:setText(def.Name)
  self.loader_icon:setURL("ui/objectiveIcon/" .. def.Icon .. ".png")
  threadpool:work(function()
    threadpool:wait(5)
    print("TaskObjectiveFinishCtrl:close")
    GetInst("TaskSystemManager"):CloseObjectiveFinishView()
  end)
end

function TaskObjectiveFinishCtrl:onLoad()
  print("TaskObjectiveFinishCtrl:onLoad")
  if not self.rootNode then
    return
  end
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  self.rootNode:setPosition(width / 2 - self.rootNode:getWidth() / 2, 0)
  self.loader_icon = self.rootNode:getChild("loader_icon")
  self.title_task_name_finish = self.rootNode:getChild("title_task_name_finish")
  self.title_task_finish = self.rootNode:getChild("title_task_finish")
  self.title_task_finish:setText(GetS(90018))
  self:registerEventCallbacks()
end

function TaskObjectiveFinishCtrl:registerEventCallbacks()
end

function TaskObjectiveFinishCtrl:onShow()
  self:setOperateUI(false)
end

function TaskObjectiveFinishCtrl:onHide()
  self:setOperateUI(false)
end

function TaskObjectiveFinishCtrl:onRemove()
  self:setOperateUI(false)
end
