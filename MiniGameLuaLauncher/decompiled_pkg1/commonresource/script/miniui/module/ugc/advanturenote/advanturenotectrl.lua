local AdvantureNoteCtrl = ClassEx("AdvantureNoteCtrl", ClassList.UIBaseCtrl)

function AdvantureNoteCtrl:Create(param)
  return ClassList.AdvantureNoteCtrl.new(param)
end

function AdvantureNoteCtrl:Init(param)
  self.npcTaskData = {
    taskNum = 0,
    task = {},
    tasksIdTable = {}
  }
  local taskInfoNum = CurMainPlayer:getTaskNum()
  if taskInfoNum == nil then
    return
  end
  local index = 0
  for i = 0, taskInfoNum - 1 do
    local taskID = 0
    local taskInfo
    taskInfo, taskID = CurMainPlayer:getTaskInfoByIndex(i, taskID)
    local taskDef = DefMgr:getNpcTaskDef(taskID)
    if taskInfo == nil or taskID == nil or taskDef == nil then
      return
    end
    if taskDef.ShowInNote == true and taskInfo.state ~= 2 then
      index = index + 1
      self.npcTaskData.tasksIdTable[index] = taskID
      self:SetTask(index, taskInfo)
    end
  end
  if index ~= 0 then
    self:SetNum(index)
  end
  self.define.curTaskIndex = 1
  self.define.curTaskID = self:GetTaskIDByIndex(self.define.curTaskIndex)
end

function AdvantureNoteCtrl:SetTask(index, list)
  if index == nil or list == nil then
    return
  end
  self.npcTaskData.task[index] = list
end

function AdvantureNoteCtrl:SetNum(num)
  if num == nil then
    return
  end
  self.npcTaskData.taskNum = num
end

function AdvantureNoteCtrl:GetNum()
  if self.npcTaskData.taskNum == nil then
    return 0
  end
  return self.npcTaskData.taskNum
end

function AdvantureNoteCtrl:GetTaskIDByIndex(taskIndex)
  local id = self.npcTaskData.tasksIdTable[taskIndex]
  if id == nil then
    return
  end
  return id
end

function AdvantureNoteCtrl:GetTaskDefByIndex(index)
  local id = self.npcTaskData.tasksIdTable[index]
  if id == nil then
    return
  end
  local taskDef = DefMgr:getNpcTaskDef(id)
  if taskDef == nil then
    return
  end
  return taskDef
end

function AdvantureNoteCtrl:Start()
end

function AdvantureNoteCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.DeleteBtn, UIEventType_Click, function(obj, context)
      self:DeleteBtnClicked()
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.tabList, "GList.itemRenderer", function(comp, idx, obj)
      self:UpdateTableItem(idx + 1, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.tabList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.tabList:getSelectedIndex() + 1
      self:TabItemClicked(index, obj)
    end)
  end
end

function AdvantureNoteCtrl:Refresh()
  self.view.title:setText(GetS(11001))
  local taskNum = self:GetNum()
  if taskNum == 0 then
    self.view.nullTitle:setVisible(true)
    self.view.nullBg:setVisible(true)
    self.view.content:setVisible(false)
    return
  end
  self.view.tabList:setVisible(true)
  self.view.content:setVisible(true)
  local def = self:GetTaskDefByIndex(self.define.curTaskIndex)
  if def == nil then
    self.view.nullTitle:setVisible(true)
    self.view.nullBg:setVisible(true)
    self.view.content:setVisible(false)
    return
  end
  local defName = ConvertDialogueStr(def.Name)
  defName = DefMgr:filterString(defName)
  if defName then
    self.view.detailName:setText(defName)
  end
  self:ShowTaskDetail_ContentShow()
  self:ShowTaskDetail_ScheduleShow()
  self:ShowTaskDetail_RewardShow()
  self:ShowTaskDetail_TargetShow()
  self.view.tabList:setNumItems(taskNum)
  self.view.tabList:setSelectedIndex(self.define.curTaskIndex - 1)
end

function AdvantureNoteCtrl:Reset(param)
end

function AdvantureNoteCtrl:OnRemove()
end

function AdvantureNoteCtrl:FGUIHandleEvent(eventName)
end

function AdvantureNoteCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("AdvantureNoteAutoGen")
end

function AdvantureNoteCtrl:currentTaskDef()
  local taskDef = DefMgr:getNpcTaskDef(self.define.curTaskID)
  if taskDef == nil then
    Log("task def is nil :currentTaskDef =function() ")
    return nil
  else
    return taskDef
  end
end

function AdvantureNoteCtrl:currentTaskInfo()
  local taskInfo = CurMainPlayer:getTaskInfo(self.define.curTaskID)
  if taskInfo == nil then
    Log("task info is nil :currentTaskInfo =function() ")
    return nil
  else
    return taskInfo
  end
end

function AdvantureNoteCtrl:ShowTaskDetail_ContentShow()
  local def = self:currentTaskDef()
  if def == nil then
    return
  end
  local num = def:getTaskContentDeNum()
  local content, ContentNum, ContentName, InteractName
  if def.InteractID ~= nil and def.InteractID ~= 0 then
    local monsterDef = MonsterCsv:get(def.InteractID)
    if monsterDef then
      InteractName = monsterDef.Name
      InteractName = ConvertDialogueStr(InteractName)
    end
    content = GetS(11209, InteractName) .. "\227\128\130"
  end
  if num ~= 0 then
    if def:getTaskContentDef(0).Type == 1 then
      content = GetS(11211) .. "\239\188\154"
    elseif def:getTaskContentDef(0).Type == 2 then
      content = GetS(11212) .. "\239\188\154"
    end
    for i = 0, num - 1 do
      local taskDef = def:getTaskContentDef(i)
      local id = taskDef.ID
      ContentNum = taskDef.Num
      if ContentNum ~= 0 then
        if i ~= 0 then
          content = content .. "\239\188\140"
        end
        if taskDef.Type == 1 then
          ContentName = MonsterCsv:get(id).Name
          if ContentName ~= nil then
            content = content .. ContentName .. "x" .. ContentNum
          end
        elseif taskDef.Type == 2 then
          ContentName = ItemDefCsv:get(id).Name
          if ContentName ~= nil then
            content = content .. ContentName .. "x" .. ContentNum
          end
        end
      end
    end
    local taskDef = def:getTaskContentDef(0)
    if taskDef.Type ~= 0 and def.IsDeliver == true then
      content = content .. GetS(11213, InteractName)
    elseif taskDef.Type == 0 and def.IsDeliver == false then
      content = GetS(11221)
    elseif taskDef == nil or taskDef.Type == 0 then
      content = GetS(11209, InteractName) .. "\227\128\130"
    end
  end
  if content == nil or content == "\229\135\187\232\180\165\231\148\159\231\137\169\239\188\154" or content == "\230\148\182\233\155\134\233\129\147\229\133\183\239\188\154" then
    return
  end
  content = DefMgr:filterString(content)
  self.view.detailContent:setText(content)
  self.view.detailContent:setVisible(true)
end

function AdvantureNoteCtrl:ShowTaskDetail_ScheduleShow()
  local task = self:currentTaskInfo()
  local def = self:currentTaskDef()
  local ui_frame = self.view.Schedule
  local ui_frame_tile = self.view.ScheduleTitle
  local content
  local curGetNum = 0
  local ContentNum, ContentName
  local num = def:getTaskContentDeNum()
  if num == 0 then
    return
  end
  local taskDef = def:getTaskContentDef(0)
  if taskDef.Type == 0 or num == 0 then
    ui_frame:setVisible(false)
    ui_frame_tile:setVisible(false)
    return
  end
  ui_frame_tile:setVisible(true)
  ui_frame:setVisible(true)
  if taskDef.Type == 1 then
    content = GetS(11215)
  elseif taskDef.Type == 2 then
    content = GetS(11216)
  end
  local id
  local indexComplete = 0
  local contentShowNum = 0
  for i = 0, num - 1 do
    taskDef = def:getTaskContentDef(i)
    ContentNum = taskDef.Num
    if ContentNum ~= 0 then
      if task == nil then
        curGetNum = 0
      else
        curGetNum = task:getTaskContent(i).completednum
      end
      taskDef = def:getTaskContentDef(i)
      id = taskDef.ID
      if ContentNum <= curGetNum then
        indexComplete = indexComplete + 1
      end
      if i ~= 0 then
        content = content .. "\227\128\129"
      end
      if taskDef.Type == 1 then
        ContentName = MonsterCsv:get(id).Name
        if ContentName ~= nil then
          content = content .. ContentName .. " " .. curGetNum .. "/" .. ContentNum
          contentShowNum = contentShowNum + 1
        end
      elseif taskDef.Type == 2 then
        ContentName = ItemDefCsv:get(id).Name
        if ContentName ~= nil then
          content = content .. ContentName .. " " .. curGetNum .. "/" .. ContentNum
          contentShowNum = contentShowNum + 1
        end
      end
    end
  end
  if content == nil or content == "\229\135\187\232\180\165\239\188\154" or content == "\230\148\182\233\155\134\239\188\154" then
    Log("content is nil :ShowTaskDetail_ScheduleShow()")
    return
  end
  if indexComplete >= contentShowNum and contentShowNum ~= 0 then
    ui_frame:setText(content)
    ui_frame:setColor({
      r = 0,
      g = 128,
      b = 0
    })
    ui_frame_tile:setColor({
      r = 0,
      g = 128,
      b = 0
    })
  else
    ui_frame:setText(content)
    ui_frame:setColor({
      r = 61,
      g = 69,
      b = 70
    })
    ui_frame_tile:setColor({
      r = 61,
      g = 69,
      b = 70
    })
  end
end

function AdvantureNoteCtrl:ShowTaskDetail_RewardShow()
  local def = self:currentTaskDef()
  local rewardNum = def:getTaskRewardDeNum()
  local showIndex = 1
  for i = 1, 4 do
    local ui_frame = self.view.RewardBtns[i]
    ui_frame:setVisible(false)
    if i <= rewardNum then
      ui_frame = self.view.RewardBtns[showIndex]
      local rewardDef = def:getTaskRewardDef(i - 1)
      if rewardDef.Type == 0 then
        if rewardDef.ID ~= nil and rewardDef.ID ~= 0 then
          local iconName = ItemDefCsv:get(rewardDef.ID).Icon
          if iconName == nil then
            Log("iconName is nil :ShowTaskDetail_RewardShow()")
          else
            MiniuiSetItemIcon(rewardDef.ID, ui_frame:getChild("icon"))
          end
        end
      elseif rewardDef.Type == 1 then
        ui_frame:setIcon("ui://common/icon_exp")
      end
      ui_frame:setTitle(rewardDef.Num)
      if rewardDef.Num ~= 0 then
        ui_frame:setVisible(true)
        showIndex = showIndex + 1
      end
    end
  end
end

function AdvantureNoteCtrl:ShowTaskDetail_TargetShow()
  local def = self:currentTaskDef()
  local ui_frame = self.view.Target
  local ui_text = self.view.TargetTitle
  ui_frame:setVisible(false)
  ui_text:setVisible(false)
  ui_frame:setTouchable(false)
  if def == nil then
    Log("def is nil :ShowTaskDetail_TargetShow()")
    return
  end
  if def.IsDeliver == true then
    ui_text:setText(GetS(11078))
    ui_frame:setVisible(true)
    ui_text:setVisible(true)
    MiniuiSetActorIcon(ui_frame:getChild("icon"), def.InteractID)
  else
    ui_text:setText(GetS(11217))
    ui_text:setVisible(true)
  end
end

function AdvantureNoteCtrl:DeleteBtnClicked()
  MessageBox(5, GetS(11089), function(btn)
    if btn == "left" then
      CurMainPlayer:removeTask(self.define.curTaskID)
      self:Init()
      self:Refresh()
    end
  end)
end

function AdvantureNoteCtrl:TabItemClicked(idx, obj)
  self.define.curTaskIndex = idx
  self.define.curTaskID = self:GetTaskIDByIndex(idx)
  if self.define.curTaskID == nil then
    return
  end
  self:Refresh()
end

function AdvantureNoteCtrl:UpdateTableItem(i, obj)
  local def = self:GetTaskDefByIndex(i)
  if def == nil then
    return
  end
  local defName = ConvertDialogueStr(def.Name)
  defName = DefMgr:filterString(defName)
  if defName then
    obj:setTitle(defName)
  end
  local TaskType
  if def:getTaskContentDeNum() > 0 then
    TaskType = def:getTaskContentDef(0).Type
  end
  if def:getTaskContentDeNum() == 0 then
    TaskType = 0
  end
  if TaskType == 0 or TaskType == nil then
    obj:setIcon("ui/mobile/texture2/friend/icon_chat.png")
  elseif TaskType == 1 then
    obj:setIcon("ui/mobile/texture0/common_icon/icon_attack.png")
  elseif TaskType == 2 then
    obj:setIcon("ui/mobile/texture0/common_icon/icon_collect.png")
  end
end
