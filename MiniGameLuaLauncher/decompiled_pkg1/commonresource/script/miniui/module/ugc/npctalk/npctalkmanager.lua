local NpcTalkManager = Class("NpcTalkManager")
local instance

function NpcTalkManager:GetInst()
  if instance == nil then
    instance = ClassList.NpcTalkManager.instance()
  end
  return instance
end

function NpcTalkManager:Init()
end

function NpcTalkManager:OpenNpcTakSetFrame(Dialogues, Type)
  if PluginInputDisabled("") then
    return
  end
  local param = {Dialogues = Dialogues, Type = Type}
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/commonButton"
  })
  SceneEditorUIInterface:OpenUI("NpcTalk", "miniui/miniworld/NpcTalkSet", "NpcTalkAutoGen", param)
end

function NpcTalkManager:GetTxt(tag)
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    return GetInst("MiniUIManager"):GetCtrl("NpcTalk"):GetTxt(tag)
  end
  return ""
end

function NpcTalkManager:saveData(tag)
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    GetInst("MiniUIManager"):GetCtrl("NpcTalk"):saveData(tag)
  end
end

function NpcTalkManager:getWidgets(tag)
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    return GetInst("MiniUIManager"):GetCtrl("NpcTalk"):getWidgets(tag)
  end
end

function NpcTalkManager:IsShownTask()
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    return GetInst("MiniUIManager"):GetCtrl("NpcTalk"):IsShownTask()
  end
end

function NpcTalkManager:IsShownAnswer()
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    return GetInst("MiniUIManager"):GetCtrl("NpcTalk"):IsShownAnswer()
  end
end

function NpcTalkManager:TaskOptionItemClick(index)
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    GetInst("MiniUIManager"):GetCtrl("NpcTalk"):TaskOptionItemClick(index)
  end
end

function NpcTalkManager:AnswerOptionItemClick(index)
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    GetInst("MiniUIManager"):GetCtrl("NpcTalk"):AnswerOptionItemClick(index)
  end
end

function NpcTalkManager:GetNpcTask()
  return self.NpcTask
end

function NpcTalkManager:SetNpcTask(NpcTask)
  self.NpcTask = NpcTask
end

function NpcTaskParam_Init(NpcTask)
  GetInst("NpcTalkManager"):SetNpcTask(NpcTask)
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    GetInst("MiniUIManager"):GetCtrl("NpcTalk"):InitTask()
  end
end

function NpcTask_OpenEditFrame(index)
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    GetInst("MiniUIManager"):GetCtrl("NpcTalk"):ShowTaskFrame(index)
  else
    if PluginInputDisabled("") then
      return
    end
    local param = {taskIndex = index}
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/commonButton"
    })
    SceneEditorUIInterface:OpenUI("NpcTalk", "miniui/miniworld/NpcTalkSet", "NpcTalkAutoGen", param)
  end
end

function NpcTalk_IsSavePlotWhenDeleteTask()
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    return GetInst("MiniUIManager"):GetCtrl("NpcTalk"):NpcTalk_IsSavePlotWhenDeleteTask()
  end
end

function NpcTalk_InitIsSavePlotWhenDeleteTaskFlag()
  if GetInst("MiniUIManager"):GetCtrl("NpcTalk") then
    GetInst("MiniUIManager"):GetCtrl("NpcTalk"):NpcTalk_InitIsSavePlotWhenDeleteTaskFlag()
  end
end

function NpcTalk_OpenTaskSelectOptionFrame(t)
  print("NpcTalk_OpenTaskSelectOptionFrame:")
  Condition_LoadTaskList(t)
  SetEditorOptionFrame(t.Options, GetS(t.Name_StringID), GetS(t.Desc_StringID), "PlotConditionTask")
end

function Condition_LoadTaskList(t)
  print("Condition_LoadTaskList:")
  local Options = {}
  local allTask = NpcTask_LoadAllTask()
  Options[1] = {
    Name_String = GetS(11045),
    Val = 0,
    Color = {
      r = 54,
      g = 51,
      b = 49
    }
  }
  for i = 2, #allTask do
    if allTask[i] and not NpcPlot_IsTaskTemplate(allTask[i].ID) then
      table.insert(Options, {
        Val = allTask[i].ID,
        Name_String = allTask[i].Name,
        Color = {
          r = 54,
          g = 51,
          b = 49
        }
      })
    end
  end
  print("Options:")
  t.Options = Options
end

function ConditionOptionCallbackUI()
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl:ConditionOptionCallbackUI()
  end
end

function NpcPlot_SetPlotIcon(icon, strIcon)
  print("NpcPlot_ParseIconIdandType:")
  local index = string.find(strIcon, "_")
  if index then
    local id = string.sub(strIcon, index + 1, -1)
    print("strIcon = " .. strIcon .. ", index = " .. index .. ", id = " .. id)
    if id then
      if string.find(strIcon, "mob") then
        icon:SetTexture("ui/roleicons/" .. id .. ".png", true)
      else
        SetItemIcon(icon, id)
      end
    end
  else
    SetItemIcon(icon, 200)
  end
end

function NpcPlot_IsTaskTemplate(id)
  print("NpcPlot_IsTaskTemplate: id = " .. id)
  return id == 4000
end

function NpcTask_CreateDialoguesJsonTable(Dialogues)
  if not Dialogues then
    return
  end
  print("NpcTask_CreateDialoguesJsonTable:", Dialogues)
  local content = {}
  for i = 1, #Dialogues do
    print("i = " .. i)
    content[i] = {}
    content[i].id = Dialogues[i].ID
    content[i].text = Dialogues[i].Text
    content[i].multilangtext = Dialogues[i].MultiLangText
    content[i].action = Dialogues[i].Action
    content[i].sound = Dialogues[i].Sound
    content[i].effect = Dialogues[i].Effect
    content[i].answer = {}
    for j = 1, #Dialogues[i].Answers do
      print("j = " .. j)
      content[i].answer[j] = {}
      content[i].answer[j].text = Dialogues[i].Answers[j].Text
      content[i].answer[j].func_type = Dialogues[i].Answers[j].FuncType
      content[i].answer[j].val = Dialogues[i].Answers[j].Val
      content[i].answer[j].multilangtext = Dialogues[i].Answers[j].MultiLangText
    end
  end
  return content
end

function NpcTask_CreateDialogueFromUserdata(dialoguesDef)
  print("NpcTask_CreateDialogueFromUserdata:")
  local Dialogue = {}
  if dialoguesDef then
    local AnswersList = {}
    local numAnswers = dialoguesDef:getAnswerNum()
    for j = 1, 4 do
      local answerDef = dialoguesDef:getAnswerDef(j - 1)
      if answerDef then
        table.insert(AnswersList, {
          Text = ConvertDialogueStr(answerDef.Text),
          FuncType = answerDef.FuncType,
          Val = answerDef.Val,
          MultiLangText = answerDef.MultiLangText
        })
      else
        table.insert(AnswersList, {
          Text = "",
          FuncType = 0,
          Val = 0
        })
      end
    end
    Dialogue = {
      ID = dialoguesDef.ID,
      Text = ConvertDialogueStr(dialoguesDef.Text),
      MultiLangText = dialoguesDef.MultiLangText,
      Action = dialoguesDef.Action,
      Sound = dialoguesDef.Sound,
      Effect = dialoguesDef.Effect,
      Answers = AnswersList
    }
  end
  return Dialogue
end

function NpcTask_LoadAllTask()
  print("NpcTask_LoadAllTask:")
  local outTaskList = {}
  local num = DefMgr:getNpcTaskDefNum()
  print("num1 = " .. num)
  for i = 1, num do
    print(" i = " .. i)
    local def = DefMgr:getNpcTaskDefByIndexAnyway(i - 1)
    if def then
      print("OK: ID = " .. def.ID)
      local contentNum = def:getTaskContentDeNum()
      local content = {}
      content[1] = {
        Type = 0,
        ID = 0,
        Num = 0
      }
      content[2] = {
        Type = 0,
        ID = 0,
        Num = 0
      }
      content[3] = {
        Type = 0,
        ID = 0,
        Num = 0
      }
      for j = 1, contentNum do
        local contentDef = def:getTaskContentDef(j - 1)
        if contentDef then
          content[j] = {}
          content[j].Type = contentDef.Type
          content[j].ID = contentDef.ID
          content[j].Num = contentDef.Num
        end
      end
      local rewordNum = def:getTaskRewardDeNum() + 1
      local reword = {}
      reword[1] = {
        Type = 0,
        ID = 0,
        Num = 0
      }
      reword[2] = {
        Type = 0,
        ID = 0,
        Num = 0
      }
      reword[3] = {
        Type = 0,
        ID = 0,
        Num = 0
      }
      reword[4] = {
        Type = 0,
        ID = 0,
        Num = 0
      }
      local rewordIndex = 1
      for j = 1, rewordNum do
        local rewordDef = def:getTaskRewardDef(j - 1)
        if rewordDef then
          if rewordDef.Type == 0 then
            reword[rewordIndex].Type = rewordDef.Type
            reword[rewordIndex].ID = rewordDef.ID
            reword[rewordIndex].Num = rewordDef.Num
            rewordIndex = rewordIndex + 1
          else
            reword[4].Type = rewordDef.Type
            reword[4].ID = rewordDef.ID
            reword[4].Num = rewordDef.Num
          end
        end
      end
      local _Plots = {}
      for Type = 0, 2 do
        local num = def:getDialogueNum(Type)
        local temp = {}
        if 0 < num then
          for i = 1, num do
            local dialoguesDef = def:getDialogueDef(Type, i - 1)
            local Dialogue = NpcTask_CreateDialogueFromUserdata(dialoguesDef)
            table.insert(temp, Dialogue)
          end
          table.insert(_Plots, temp)
        end
      end
      print("_Plots:")
      table.insert(outTaskList, {
        ID = def.ID,
        CopyID = def.CopyID,
        Name = ConvertDialogueStr(def.Name),
        MultiLangText = def.MultiLangText,
        IsDeliver = def.IsDeliver,
        ShowInNote = def.ShowInNote,
        InteractID = def.InteractID,
        IsRepeat = def.IsRepeat,
        EnglishName = def.EnglishName,
        UseInteract = def.UseInteract,
        TaskContents = content,
        TaskRewards = reword,
        Plots = _Plots[1],
        UnCompleteds = _Plots[2],
        Completeds = _Plots[3]
      })
    else
      print("error: ")
    end
  end
  return outTaskList
end

function NpcTask_SetSingleDesc(objDesc, tTask)
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl.view:NpcTask_SetSingleDesc(objDesc, tTask)
  end
end

function NpcTask_UpdateTaskList()
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl.view:NpcTask_UpdateTaskList()
  end
end

function NpcTask_SaveCreateTaskId2Plot(createTaskId)
  print("NpcTask_SaveCreateTaskId2Plot: createTaskId = " .. createTaskId)
  local plotCreateIds = modeditor.config.plot[1].Attr[13].CurVal
  if plotCreateIds then
    print("111:")
    for i = 1, #plotCreateIds do
      if plotCreateIds[i] == createTaskId then
        print("222")
        return
      end
    end
    print("333")
    table.insert(plotCreateIds, createTaskId)
  end
end
