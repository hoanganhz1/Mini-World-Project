local MiniUITaskView = Class("MiniUITaskView")

function MiniUITaskView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.giveNum = 0
  self.list = tolua.cast(self.rootNode:getChild("list"), "miniui.GList")
  self.closeBtn = self.rootNode:getChildByPath("frame2.closeButton")
  self.titleText = self.rootNode:getChild("r_title_prompt")
  self.name = self.rootNode:getChildByPath("frame2.title")
  self.name:setText(GetS(101094))
end

function MiniUITaskView:init()
end

function MiniUITaskView:getlist()
  return self.list
end

function MiniUITaskView:renderTabListItem(comp, idx, obj, data)
  local taskId = data[idx + 1].id or 0
  if taskId == 0 then
    return
  end
  obj = tolua.cast(obj, "miniui.GComponent")
  local title = obj:getChild("r_title_task")
  local pageController = obj:getController("c1")
  local guidBtn = tolua.cast(obj:getChild("n18"), "miniui.GButton")
  local giveBtn = tolua.cast(obj:getChild("n19"), "miniui.GButton")
  guidBtn:setText(GetS(101096))
  guidBtn:setVisible(false)
  giveBtn:setVisible(false)
  local keydata = guidBtn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(guidBtn, keydata.key)
  end
  keydata = giveBtn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(giveBtn, keydata.key)
  end
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(guidBtn, UIEventType_Click, function(obj, context)
    GetInst("HomeLandService"):ReqHomelandTaskSetDaily(obj:getCustomData().taskId)
  end)
  guidBtn:setCustomData({
    taskId = taskId,
    key = tonumber(key)
  })
  key = GetInst("MiniUIEventDispatcher"):addEventListener(giveBtn, UIEventType_Click, function(obj, context)
    GetInst("HomeLandGuideTaskManager"):ShowGiveupMessage(obj:getCustomData().taskId)
  end)
  giveBtn:setCustomData({
    taskId = taskId,
    key = tonumber(key)
  })
  local itemIcon = obj:getChild("loader_item")
  local iconBg = obj:getChild("n4")
  local title_reward = obj:getChild("title_reward")
  title_reward:setText(GetS(3020))
  iconBg:setAlpha(1)
  local rewardNodes = {}
  local container = obj:getChild("n13")
  local cnt = container:numChildren()
  for i = 1, cnt do
    local node = container:getChildAt(i - 1)
    node:setVisible(false)
    rewardNodes[i] = node
  end
  local taskDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTaskDef", taskId)
  local conditionid = 0
  local data = GetInst("HomeLandGuideTaskManager"):GetTaskByData(taskId)
  local state = 0
  local dailyData = GetInst("HomeLandGuideTaskManager"):GetTaskDailyData()
  if GetInst("HomeLandGuideTaskManager"):IsComplete(taskId) then
    pageController:setSelectedIndex(2)
    state = 2
  else
    pageController:setSelectedIndex(0)
    if data then
      if data.is_show == 1 then
        if dailyData.task_giveuped_num < dailyData.can_giveup_num then
          pageController:setSelectedIndex(1)
          giveBtn:setVisible(true)
        else
          pageController:setSelectedIndex(3)
        end
      elseif data.flag == 0 then
        guidBtn:setVisible(true)
      else
        state = 1
      end
    end
  end
  if taskDef then
    local task = class.HomeLandGuideTaskItem.new(taskDef)
    local descStr = task:getTaskTitle() or ""
    local total = task:getCompleteTimes() or 0
    local progress = 0
    if state == 0 or state == 1 then
      progress = data.progress
    elseif state == 2 then
      progress = total
    end
    if 0 < total then
      descStr = string_trim(descStr)
      if task:getAppearProcess() == 1 then
        descStr = descStr .. "(#c0AAA1A" .. tostring(progress) .. "#n/" .. tostring(total) .. ")"
      end
    end
    title:setText(GenerateUBBStr(descStr))
    local rewardList = task:getRewardList() or {}
    for k, v in ipairs(rewardList) do
      local item = rewardNodes[k]
      if item then
        item:setVisible(true)
        local text = item:getChild("title_numericalvalue")
        local textss = item:getChild("n14")
        local icon = tolua.cast(item:getChild("loader_homecoin"), "miniui.GLoader")
        if v.type == 2 then
          icon:setIcon("items/minihomecoin.png")
        end
        if v.type == 777 then
          icon:setIcon("items/icon_exp2.png")
        end
        if v.type == 5 then
          icon:setTexture(MiniuiGetItemIconTexture(v.id))
        end
        text:setText("x" .. tostring(v.num))
      end
    end
    local appearIcon = task:getAppearIcon()
    if appearIcon == 1 then
      local conditionid = task:getCondition()
      if 0 < conditionid then
        local tex = MiniuiGetItemIconTexture(conditionid)
        itemIcon:setTexture(tex)
      else
        itemIcon:setIcon("items/icon_hometask.png")
        iconBg:setAlpha(0.4)
      end
    else
      itemIcon:setIcon("items/icon_hometask.png")
      iconBg:setAlpha(0.4)
    end
  end
  if dailyData then
    local totalNum = GetInst("HomeLandGuideTaskManager"):GetDailyTaskNum()
    local tetx = GetS(101095, dailyData.task_num, dailyData.task_completed_num, dailyData.can_complete_num, dailyData.task_giveuped_num, dailyData.can_giveup_num)
    self.titleText:setText(GenerateUBBStr(tetx))
  else
    self.titleText:setText("")
  end
  standReportEvent("631", "MINI_MY_HOMELAND_DAILYTASKLIST", "Task", "view", {standby1 = taskId})
end
