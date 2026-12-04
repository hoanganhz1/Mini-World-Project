local NpcTaskCtrl = ClassEx("NpcTaskCtrl", ClassList.UIBaseCtrl)

function NpcTaskCtrl:Create(param)
  return ClassList.NpcTaskCtrl.new(param)
end

function NpcTaskCtrl:Init(param)
  self.define.npcT_showType = -1
end

function NpcTaskCtrl:Start()
  local param = self.model:GetIncomingParam()
  self.define.npcT_showType = param.type
  self.define.curTaskID = param.taskid
  self.define.curPlotId = param.plotid
  self:NpcTaskFrame_ShowDetail()
end

function NpcTaskCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.cancelBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.confirmBtn, UIEventType_Click, function(obj, context)
      self:RightOnClick()
    end)
  end
end

function NpcTaskCtrl:Refresh()
end

function NpcTaskCtrl:Reset(param)
  ShowMainFrame()
  GetInst("npcDialogue"):CloseNpcDialogueFrame()
  CurMainPlayer:closePlotDialogue()
end

function NpcTaskCtrl:OnRemove()
end

function NpcTaskCtrl:FGUIHandleEvent(eventName)
end

function NpcTaskCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("NpcTaskAutoGen")
end

function NpcTaskCtrl:RightOnClick()
  self:NpcTaskFrame_HandlerTask()
  self:CloseBtnClicked()
end

function NpcTaskCtrl:currentTaskDef()
  local taskDef = DefMgr:getNpcTaskDef(self.define.curTaskID)
  if taskDef == nil then
    Log("task def is nil :currentTaskDef =function() ")
    return nil
  else
    return taskDef
  end
end

function NpcTaskCtrl:currentTaskInfo()
  local taskInfo = CurMainPlayer:getTaskInfo(self.define.curTaskID)
  if taskInfo == nil then
    Log("task info is nil :currentTaskInfo =function() ")
    return nil
  else
    return taskInfo
  end
end

function NpcTaskCtrl:NpcTaskFrame_ShowDetail()
  local npcT_showType = self.define.npcT_showType
  if npcT_showType == -1 then
    return
  end
  local def = self:currentTaskDef()
  if not def then
    return
  end
  local text = DefMgr:filterString(def.Name)
  text = ConvertDialogueStr(text)
  if text then
    self.view.detailName:setText(text)
  end
  self:ShowTaskDetail_ContentShow()
  self:ShowTaskDetail_RewardShow()
  if npcT_showType == 1 then
    self.view.title:setText(GetS(11218))
    self.view.ScheduleTitle:setVisible(false)
    self.view.Schedule:setVisible(false)
    self.view.TargetTitle:setVisible(true)
    self.view.Target:setVisible(true)
    self.view.confirmBtn:setTitle(GetS(11218))
    self:ShowTaskDetail_TargetShow()
  elseif npcT_showType == 2 then
    self.view.title:setText(GetS(11219))
    self.view.ScheduleTitle:setVisible(true)
    self.view.Schedule:setVisible(true)
    self.view.TargetTitle:setVisible(false)
    self.view.Target:setVisible(false)
    self.view.confirmBtn:setTitle(GetS(11051))
    self:ShowTaskDetail_ScheduleShow()
  end
end

function NpcTaskCtrl:NpcTaskFrame_HandlerTask()
  local npcT_showType = self.define.npcT_showType
  if npcT_showType == -1 then
    return
  end
  if npcT_showType == 1 then
    AcceptTask(self.define.curTaskID, self.define.curPlotId)
  elseif npcT_showType == 2 then
    CompleteTask(self.define.curTaskID)
  end
end

function NpcTaskCtrl:ShowTaskDetail_ContentShow()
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

function NpcTaskCtrl:ShowTaskDetail_ScheduleShow()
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

function NpcTaskCtrl:ShowTaskDetail_RewardShow()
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

function NpcTaskCtrl:ShowTaskDetail_TargetShow()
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
