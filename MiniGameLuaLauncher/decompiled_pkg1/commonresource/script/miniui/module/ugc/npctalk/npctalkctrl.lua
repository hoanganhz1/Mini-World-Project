local NpcTalkCtrl = ClassEx("NpcTalkCtrl", ClassList.UIBaseCtrl)

function NpcTalkCtrl:Create(param)
  return ClassList.NpcTalkCtrl.new(param)
end

function NpcTalkCtrl:Init(param)
  self:InitNpcSet(param)
  self:InitTask(param)
end

function NpcTalkCtrl:InitNpcSet(param)
  self.define.funcBtn = {
    curFuncIndex = 0,
    gotoDialoguesId = 0,
    contentText = "",
    titleStrID = 11012,
    descStrID = 11013,
    Option = {
      {
        Name_StringID = 11014,
        Color = {
          r = 54,
          g = 51,
          b = 49
        },
        Val = 0
      },
      {
        Name_StringID = 11015,
        Color = {
          r = 54,
          g = 51,
          b = 49
        },
        Val = 1
      },
      {
        Name_StringID = 11016,
        Color = {
          r = 54,
          g = 51,
          b = 49
        },
        Val = 2
      },
      {
        Name_StringID = 11017,
        Color = {
          r = 54,
          g = 51,
          b = 49
        },
        Val = 3
      }
    }
  }
  self.define.m_restore2AnswerSetFrameParam = {
    bIsOpenTalkFrameInTask = false,
    bIsNeedRestore = false,
    curDialoguesIndex = 1,
    curAnswerIndex = 1,
    contentText = ""
  }
  self.define.m_restore2AnswerSetFrameParam.bIsOpenTalkFrameInTask = param and param.bIsOpenTalkFrameInTask or false
  self.define.m_restore2AnswerSetFrameParam.bIsNeedRestore = param and param.bIsNeedRestore or false
end

function NpcTalkCtrl:Start()
  self.model:Start()
end

function NpcTalkCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.okBtn, UIEventType_Click, function(obj, context)
      self:OkBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.insertBtn, UIEventType_Click, function(obj, context)
      self:Add(true)
    end)
    miniUIEventDispatcher:addEventListener(self.view.deleteBtn, UIEventType_Click, function(obj, context)
      self:Delete()
    end)
    miniUIEventDispatcher:addEventListener(self.view.translateBtn, UIEventType_Click, function(obj, context)
      TranslateBtnTemplate_OnClick_Miniui(obj, context)
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.leftList, "GList.itemRenderer", function(comp, idx, obj)
      self:UpdateTableItem(idx, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.leftList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.leftList:getSelectedIndex() + 1
      self:TabItemClicked(index)
    end)
    for i = 1, 4 do
      miniUIEventDispatcher:addEventListener(self.view.answerBtns[i], UIEventType_Click, function(obj, context)
        self:AnswerOptionClicked(i)
      end)
    end
    setNeedFilterText(self.view.rightEdit)
    miniUIEventDispatcher:addEventListener(self.view.rightEdit, UIEventType_GainFocus, function(obj, context)
      self:EditGainFocus(obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.rightEdit, UIEventType_LostFocus, function(obj, context)
      self:EditLostFocus(obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.funcBtn, UIEventType_Click, function(obj, context)
      self:OptionTemplate_OnClick("FuncBtn")
    end)
    miniUIEventDispatcher:addEventListener(self.view.selectBtn, UIEventType_Click, function(obj, context)
      self:OptionTemplate_OnClick("SelectBtn")
    end)
    miniUIEventDispatcher:addEventListener(self.view.taskEditBtn, UIEventType_Click, function(obj, context)
      self:TaskEditBtn_OnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.answerCloseBtn, UIEventType_Click, function(obj, context)
      self:CloseAnswerSetFrame()
    end)
    miniUIEventDispatcher:addEventListener(self.view.answerOkBtn, UIEventType_Click, function(obj, context)
      self:AnswerOkBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.answerTranslateBtn, UIEventType_Click, function(obj, context)
      TranslateBtnTemplate_OnClick_Miniui(obj, context)
    end)
    setNeedFilterText(self.view.answerEdit)
    miniUIEventDispatcher:addEventListener(self.view.answerEdit, UIEventType_LostFocus, function(obj, context)
      self:SetContent()
    end)
    miniUIEventDispatcher:addEventListener(self.view.taskCloseBtn, UIEventType_Click, function(obj, context)
      self:CloseTaskSetFrame()
    end)
    miniUIEventDispatcher:addEventListener(self.view.taskOkBtn, UIEventType_Click, function(obj, context)
      self:TaskOkBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.taskDeleteBtn, UIEventType_Click, function(obj, context)
      self:TaskDeleteBtnClicked()
    end)
  end
end

function NpcTalkCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if param.taskIndex then
    self.view:HideNpcSetFrame()
    self:ShowTaskFrame(param.taskIndex)
  else
    self:UpdateLeftTabBtnLayout()
    self:HandleTranslate("mod_dialog_content")
  end
end

function NpcTalkCtrl:Reset(param)
  if param then
    self.model:SetIncomingParam(param)
    self:InitNpcSet(param)
    self.model:Start()
    self:Refresh()
    self.view:ShowNpcSetFrame()
    if param.m_isOpenNpcTalkSetFrameFromTaskFrame then
      self.view:HideTaskSetFrame()
    end
  end
end

function NpcTalkCtrl:OnRemove()
end

function NpcTalkCtrl:FGUIHandleEvent(eventName)
end

function NpcTalkCtrl:CloseBtnClicked()
  local param = self.model:GetIncomingParam()
  if param.m_isOpenNpcTalkSetFrameFromTaskFrame then
    param.m_isOpenNpcTalkSetFrameFromTaskFrame = nil
    self.view:ShowTaskSetFrame()
    self.view:HideNpcSetFrame()
  else
    GetInst("MiniUIManager"):CloseUI("NpcTalkAutoGen")
  end
end

function NpcTalkCtrl:UpdateLeftTabBtnLayout()
  local Dialogues = self.model:GetDialogues()
  local num = Dialogues and #Dialogues or 0
  if self.model.curDialogType ~= 4 then
    num = num + 1
  end
  self.view.leftList:setNumItems(num)
  local Dialogue = self.model:GetDialogue(self.model.curTabBtnIndex)
  if Dialogue then
    self.model:SetContantText(Dialogue.MultiLangText)
    self.view:UpdateDialogue(Dialogue)
  end
  self.view:UpdateViewDisable(self.model.curDialogType)
end

function NpcTalkCtrl:UpdateTableItem(idx, obj)
  idx = idx + 1
  local Dialogue = self.model:GetDialogue(idx)
  self.view:UpdateTableItem(idx, obj, Dialogue, self.model.curTabBtnIndex)
end

function NpcTalkCtrl:TabItemClicked(idx)
  if idx == self.model.curTabBtnIndex then
    return
  end
  local Dialogue = self.model:GetDialogue(idx)
  if Dialogue then
    self.model:SetCurTabBtnIndex(idx)
    self:UpdateLeftTabBtnLayout()
  else
    self:Add()
  end
end

function NpcTalkCtrl:HandleTranslate(strType)
  if Current_Edit_Mode == 4 then
    local wdesc = getCurArchiveDesc()
    if wdesc ~= nil then
      local worldid = wdesc.worldid
      if ShowTranslateBtn(strType, worldid) then
        ShowTranslateTextState(strType, worldid)
      end
    end
  end
end

function NpcTalkCtrl:Add(bIsInsert)
  local Dialogues = self.model:GetDialogues()
  local insertPos = #Dialogues + 1
  if bIsInsert then
    insertPos = self.model.curTabBtnIndex
  end
  local AnswersList = {
    {Text = "", FuncType = 0},
    {Text = "", FuncType = 0},
    {Text = "", FuncType = 0},
    {Text = "", FuncType = 0}
  }
  local newId = self.model:AllocAnswerId()
  self.model:InsertDialogues(insertPos, {
    ID = newId,
    Text = "",
    Action = 1,
    Sound = "misc.bow",
    Effect = "item_12002_2",
    Answers = AnswersList
  })
  self.model:SetCurTabBtnIndex(insertPos)
  self:UpdateLeftTabBtnLayout()
end

function NpcTalkCtrl:OkBtnClicked(dontClose)
  local txt = self.view.rightEdit:getText()
  if txt == "" then
    ShowGameTips(GetS(11090), 3)
    return
  end
  if CheckFilterString(txt) then
    return
  end
  for i = 1, 4 do
    local text = self.view:GetAnswerText(i)
    if CheckFilterString(txt) then
      return
    end
  end
  if not dontClose then
    self:CloseBtnClicked()
  end
end

function NpcTalkCtrl:AnswerOptionClicked(id)
  local Dialogues = self.model:GetDialogues()
  local curTabBtnIndex = self.model.curTabBtnIndex
  if not next(Dialogues) then
    return
  end
  self.model.curAnswerIndex = id
  local FuncType = Dialogues[curTabBtnIndex].Answers[id].FuncType
  local Val = Dialogues[curTabBtnIndex].Answers[id].Val
  local contentText = Dialogues[curTabBtnIndex].Answers[id].Text
  self.model:SetAnswerText(Dialogues[curTabBtnIndex].Answers[id].MultiLangText)
  self.define.funcBtn.curFuncIndex = FuncType + 1
  self.define.funcBtn.gotoDialoguesId = Val
  self.define.funcBtn.contentText = contentText
  self:UpdateAnswerFrame()
  self:HandleTranslate("mod_answer_content")
end

function NpcTalkCtrl:UpdateAnswerFrame()
  local curFuncIndex = self.define.funcBtn.curFuncIndex
  local gotoDialoguesId = self.define.funcBtn.gotoDialoguesId
  local contentText = self.define.funcBtn.contentText
  local curDialogType = self.model.curDialogType
  local Dialogues = self.model:GetDialogues()
  local NpcTask = self.define.m_NpcTaskParam.NpcTask
  self.view:ShowAnswerSetFrame(curFuncIndex, gotoDialoguesId, contentText, curDialogType, Dialogues, NpcTask)
end

function NpcTalkCtrl:EditGainFocus()
  self.view.rightDefaultTxt:setVisible(false)
end

function NpcTalkCtrl:EditLostFocus()
  local text = self.view.rightEdit:getText()
  if CheckFilterString(text) then
    text = ""
  end
  self.view.rightEdit:setText(text)
  self:SetContent()
  if self.view.rightEdit:getText() == "" then
    self.view.rightDefaultTxt:setVisible(true)
  else
    self.view.rightDefaultTxt:setVisible(false)
  end
end

function NpcTalkCtrl:SetContent()
  local Dialogues = self.model:GetDialogues()
  local curDialogues = Dialogues[self.model.curTabBtnIndex]
  if curDialogues then
    local content = self.view.rightEdit:getText()
    curDialogues.Text = content
    local datastruct = SignManagerGetInstance():GetDataStructForSave("mod_dialog_content")
    curDialogues.MultiLangText = JSON:encode(datastruct)
    self.model.ContantText = curDialogues.MultiLangText
    local showText = getTextFrameDataStruct(datastruct)
    if datastruct and datastruct.originalID and showText then
      self.view.rightEdit:setText(showText)
      curDialogues.Text = showText
    end
  end
end

function NpcTalkCtrl:Delete()
  self.model:DeleteDialogues()
  self:UpdateLeftTabBtnLayout()
end

function NpcTalkCtrl:GetTxt(tag)
  if tag == "mod_dialog_content" then
    return self.view.rightEdit:getText()
  elseif tag == "ContantText" then
    return self.model.ContantText
  elseif tag == "mod_answer_content" then
    return self.view.answerEdit:getText()
  elseif tag == "AnswerText" then
    return self.model.AnswerText
  elseif tag == "mod_task_name" then
    if not self.editBox1 or tolua.isnull(self.editBox1) then
      return ""
    end
    return self.editBox1:getText()
  end
  return ""
end

function NpcTalkCtrl:saveData(tag)
  if tag == "mod_dialog_content" then
    self:EditLostFocus()
    self:OkBtnClicked(true)
  elseif tag == "mod_answer_content" then
    self:AnswerOkBtnClicked(true)
    local jsonText = self.model.AnswerText
    local lang_now = get_game_lang()
    local showText = SignManagerGetInstance():parseTextFromLanguageJson(jsonText, lang_now)
    self.view.answerEdit:setText(showText)
  elseif tag == "mod_task_name" then
    if not tolua.isnull(self.editBox1) then
      self:EditBox1LostFocus(self.editBox1, 1)
    end
    self:TaskOkBtnClicked()
  end
end

function NpcTalkCtrl:CloseAnswerSetFrame()
  self.view:HideAnswerSetFrame()
end

function NpcTalkCtrl:IsShownTask()
  return self.view.taskSetFrame:isVisible()
end

function NpcTalkCtrl:IsShownAnswer()
  return self.view.answerSetFrame:isVisible()
end

function NpcTalkCtrl:IsShownNpcTalk()
  return self.view.npcTalkSetFrame:isVisible()
end

function NpcTalkCtrl:getWidgets(tag)
  if tag == "mod_answer_content" then
    return self.view.answerTranslateBtn
  elseif tag == "mod_dialog_content" then
    return self.view.translateBtn
  end
end

function NpcTalkCtrl:TaskEditBtn_OnClick()
  print("TaskEditBtn_OnClick:")
  local curSelectedTaskId = self.define.funcBtn.gotoDialoguesId
  local index = 0
  print("curSelectedTaskId = " .. curSelectedTaskId)
  if 0 < curSelectedTaskId then
    print("111:")
    for i = 1, #self.define.m_NpcTaskParam.NpcTask do
      if self.define.m_NpcTaskParam.NpcTask[i].ID == curSelectedTaskId then
        index = i
        break
      end
    end
    if 0 < index then
      self:NpcTalk_SetRestoreParam()
      self:ShowTaskFrame(index)
      self.define.funcBtn.contentText = self.view.answerEdit:getText()
    end
  end
end

function NpcTalkCtrl:AnswerOkBtnClicked(dontClose)
  local txt = self.view.answerEdit:getText()
  if CheckFilterString(txt) then
    return
  end
  self:AnswerSave()
  if not dontClose then
    self:CloseAnswerSetFrame()
  end
end

function NpcTalkCtrl:AnswerSave()
  local curAnswerIndex = self.model.curAnswerIndex
  local datastruct = SignManagerGetInstance():GetDataStructForSave("mod_answer_content")
  local jsonstr = JSON:encode(datastruct)
  self.model.AnswerText = jsonstr
  local Dialogues = self.model:GetDialogues()
  local curTabBtnIndex = self.model.curTabBtnIndex
  Dialogues[curTabBtnIndex].Answers[curAnswerIndex].MultiLangText = jsonstr
  Dialogues[curTabBtnIndex].Answers[curAnswerIndex].Text = self.view.answerEdit:getText()
  Dialogues[curTabBtnIndex].Answers[curAnswerIndex].FuncType = self.define.funcBtn.curFuncIndex - 1
  Dialogues[curTabBtnIndex].Answers[curAnswerIndex].Val = self.define.funcBtn.gotoDialoguesId
  self:UpdateLeftTabBtnLayout()
end

function NpcTalkCtrl:OptionTemplate_OnClick(btnname)
  if string.find(btnname, "FuncBtn") then
    self.m_flag_AnswerSetOption = "func"
    local option = {}
    local param = self.model:GetIncomingParam()
    if param.m_isOpenNpcTalkSetFrameFromTaskFrame then
      for i = 1, 3 do
        option[i] = self.define.funcBtn.Option[i]
      end
    else
      option = self.define.funcBtn.Option
    end
    SetEditorOptionFrame(option, GetS(self.define.funcBtn.titleStrID), GetS(self.define.funcBtn.descStrID))
    self.define.funcBtn.contentText = self.view.answerEdit:getText()
  elseif string.find(btnname, "SelectBtn") then
    self.m_TempDialoguesOptions = {}
    if self.define.funcBtn.curFuncIndex == 2 then
      print("1:LoadDialogues:")
      self.m_flag_AnswerSetOption = "dialogues"
      local Dialogues = self.model:GetDialogues()
      for i = 1, #Dialogues do
        self.m_TempDialoguesOptions[i] = {
          Val = Dialogues[i].ID,
          Name_String = string.sub(Dialogues[i].Text, 1, 40)
        }
      end
      SetEditorOptionFrame(self.m_TempDialoguesOptions, GetS(11064), GetS(11066), "PlotConditionTask")
    elseif self.define.funcBtn.curFuncIndex == 4 then
      print("3:LoadTask:")
      self.m_flag_AnswerSetOption = "task"
      local NpcTask = self.define.m_NpcTaskParam.NpcTask
      local TaskIDs = modeditor.config.plot[1].Attr[13].CurVal
      local tempTaskIDs = {}
      for k, v in pairs(TaskIDs) do
        tempTaskIDs[v] = k
      end
      TaskIDs = {}
      for k, v in pairs(tempTaskIDs) do
        table.insert(TaskIDs, k)
      end
      for i = 1, #NpcTask do
        print("task_id = " .. NpcTask[i].ID)
        for j = 1, #TaskIDs do
          if NpcTask[i].ID == TaskIDs[j] then
            table.insert(self.m_TempDialoguesOptions, {
              Val = NpcTask[i].ID,
              Name_String = string.sub(NpcTask[i].Name, 1, 40)
            })
          end
        end
      end
      table.insert(self.m_TempDialoguesOptions, {
        Val = 0,
        Name_String = GetS(11068)
      })
      SetEditorOptionFrame(self.m_TempDialoguesOptions, GetS(11049), GetS(11067), "PlotConditionTask")
    end
  end
end

function NpcTalkCtrl:TaskOptionItemClick(id)
  local t = self.define.m_NpcTaskParam.TaskAttr[self.define.m_NpcTaskParam.curHandAttrIndex]
  print("NpcTaskSingleOptionItemClidk: id = " .. id)
  if self.define.m_NpcTaskParam.curHandAttrIndex == 2 then
    print("ChangeTaskType:")
    if t.Options[id].Val ~= t.CurVal then
      for i = 1, #self.define.m_NpcTaskParam.TaskAttr[3].CurVal do
        if self.define.m_NpcTaskParam.TaskAttr[3].CurVal[i] then
          self.define.m_NpcTaskParam.TaskAttr[3].CurVal[i].id = 0
          self.define.m_NpcTaskParam.TaskAttr[3].CurVal[i].num = 0
        end
      end
    end
  end
  t.CurVal = t.Options[id].Val
  self:NpcTask_UpdateControlList()
end

function NpcTalkCtrl:AnswerOptionItemClick(id)
  if self.m_flag_AnswerSetOption == "func" then
    self.define.funcBtn.curFuncIndex = id
    self.define.funcBtn.gotoDialoguesId = 1
    self:UpdateAnswerFrame()
  elseif self.m_flag_AnswerSetOption == "dialogues" or self.m_flag_AnswerSetOption == "task" then
    local Val = self.m_TempDialoguesOptions[id].Val
    if Val == 0 then
      self:NpcTalk_SetRestoreParam()
      self:ShowTaskFrame(0)
    else
      self.define.funcBtn.gotoDialoguesId = Val
      self:UpdateAnswerFrame()
    end
  end
end

function NpcTalkCtrl:CloseTaskSetFrame()
  local param = self.model:GetIncomingParam()
  if param.taskIndex then
    GetInst("MiniUIManager"):CloseUI("NpcTalkAutoGen")
    return
  end
  self.view:HideTaskSetFrame()
  if self.define.m_restore2AnswerSetFrameParam.bIsOpenTalkFrameInTask then
    self:CloseBtnClicked()
  elseif self.define.m_restore2AnswerSetFrameParam.bIsNeedRestore then
    self:NpcTalk_Restore2AnswerFrame()
  end
end

function NpcTalkCtrl:ShowTaskFrame(index)
  if PluginInputDisabled("") then
    return
  end
  if 0 == index then
    print("AddTask:")
    local flag = false
    local newTask = {}
    for i = 1, #self.define.m_NpcTaskParam.NpcTask do
      if self.define.m_NpcTaskParam.NpcTask[i].ID == 4000 then
        newTask = copy_table(self.define.m_NpcTaskParam.NpcTask[i])
        flag = true
        break
      end
    end
    if flag then
      table.insert(self.define.m_NpcTaskParam.NpcTask, newTask)
    else
      table.insert(self.define.m_NpcTaskParam.NpcTask, {
        ID = 4000,
        Name = "",
        IsDeliver = false,
        ShowInNote = false,
        InteractID = 0,
        IsRepeat = false,
        EnglishName = "",
        TaskContents = {
          {
            Type = 0,
            ID = 0,
            Num = 0
          },
          {
            Type = 0,
            ID = 0,
            Num = 0
          },
          {
            Type = 0,
            ID = 0,
            Num = 0
          }
        },
        TaskRewards = {
          {
            Type = 0,
            ID = 0,
            Num = 0
          },
          {
            Type = 0,
            ID = 0,
            Num = 0
          },
          {
            Type = 0,
            ID = 0,
            Num = 0
          }
        },
        Plots = {},
        UnCompleteds = {},
        Completeds = {}
      })
    end
    self.define.m_NpcTaskParam.curTaskIndex = #self.define.m_NpcTaskParam.NpcTask
  else
    self.define.m_NpcTaskParam.curTaskIndex = index
  end
  local taskDef = self.define.m_NpcTaskParam.NpcTask[self.define.m_NpcTaskParam.curTaskIndex]
  self.define.m_NpcTaskParam.TaskAttr:Init(taskDef)
  self:NpcTask_UpdateControlList()
  self.view:ShowTaskSetFrame()
  g_Mod_Task_MultiLangText = taskDef.MultiLangText
end

function NpcTalkCtrl:NpcTalk_SetRestoreParam()
  if self:IsShownAnswer() then
    self.define.m_restore2AnswerSetFrameParam.curDialoguesIndex = self.model.curTabBtnIndex
    self.define.m_restore2AnswerSetFrameParam.curAnswerIndex = self.model.curAnswerIndex
    self.define.m_restore2AnswerSetFrameParam.contentText = self.view.answerEdit:getText()
  else
    self.define.m_restore2AnswerSetFrameParam.bIsNeedRestore = false
  end
end

function NpcTalkCtrl:NpcTalk_Restore2AnswerFrame()
  if self.define.m_restore2AnswerSetFrameParam.bIsNeedRestore then
    self.define.m_restore2AnswerSetFrameParam.bIsNeedRestore = false
    local t = modeditor.config.plot[1].Attr[4].Dialogues
    local param = {
      Dialogues = t,
      Type = 1,
      bIsNeedRestore = true
    }
    self:Reset(param)
    self:TabItemClicked(self.define.m_restore2AnswerSetFrameParam.curDialoguesIndex)
    self:AnswerOptionClicked(self.define.m_restore2AnswerSetFrameParam.curAnswerIndex)
    self.view.answerEdit:setText(self.define.m_restore2AnswerSetFrameParam.contentText)
  end
end

function NpcTalkCtrl:InitTask()
  self.define.m_NpcTaskParam = {
    curTaskIndex = 1,
    NpcTask = {},
    curSelBtnIndex = 1,
    curHandAttrIndex = 1,
    TaskAttr = {}
  }
  self.define.m_bIsSavePlotWhenDeleteTask = false
  local NpcTask = GetInst("NpcTalkManager"):GetNpcTask()
  if NpcTask then
    self.define.m_NpcTaskParam.curTaskIndex = 1
    self.define.m_NpcTaskParam.curHandAttrIndex = 1
    self.define.m_NpcTaskParam.curSelBtnIndex = 1
    self.define.m_NpcTaskParam.NpcTask = NpcTask
    self.define.m_NpcTaskParam.TaskAttr = modeditor.config.plot[2].Attr
  end
end

function NpcTalkCtrl:NpcTask_UpdateControlList(AttrList)
  print("NpcTask_UpdateControlList:")
  self.view.taskList:removeChildren()
  self.editBox1 = nil
  local AttrList = self.define.m_NpcTaskParam.TaskAttr
  local firstUI = "NpcTaskSetParam"
  local t = AttrList
  local t_Index = {
    sliderIndex = 0,
    switchIndex = 0,
    selectionIndex = 0,
    optionIndex = 0,
    editindex = 0
  }
  local height = 0
  local pointY = 0
  local posx = 0
  for i = 1, #t do
    if not t[i].CanShow or t[i].CanShow(nil) then
      local uiFrame
      if t[i].Type == "Slider" then
        t_Index.sliderIndex = t_Index.sliderIndex + 1
        uiFrame = UIPackage:createObject("NpcTalkSet", "SliderItem")
        uiFrame:setName("" .. t_Index.sliderIndex)
        self.view.taskList:addChild(uiFrame)
        uiFrame:setPosition(posx, height)
        uiFrame:addRelation(self.view.taskList, Top_Top_RelationType)
        height = height + 70
        local name = uiFrame:getChild("Name")
        local desc = uiFrame:getChild("Desc")
        local bar = uiFrame:getChild("slider")
        local leftBtn = uiFrame:getChild("leftBtn")
        local rightBtn = uiFrame:getChild("rightBtn")
        bar:setMin(t[i].Min)
        bar:setMax(t[i].Max)
        local curVal = t[i].CurVal
        bar:setValue(curVal)
        name:setText(GetS(t[i].Name_StringID))
        desc:setText(curVal)
        bar:addEventListener(UIEventType_Changed, function(obj, context)
          self:NpcTaskSliderTemplateBar_OnValueChanged(bar, i, desc, t[i].Step)
        end)
        leftBtn:onClick(function()
          self:NpcTaskSliderTemplateLeftBtn_OnClick(bar, i, desc, t[i].Step)
        end)
        rightBtn:onClick(function()
          self:NpcTaskSliderTemplateLeftBtn_OnClick(bar, i, desc, t[i].Step, true)
        end)
      elseif t[i].Type == "Switch" then
        t_Index.switchIndex = t_Index.switchIndex + 1
        uiFrame = UIPackage:createObject("NpcTalkSet", "SwitchItem")
        self.view.taskList:addChild(uiFrame)
        uiFrame:setName("" .. t_Index.switchIndex)
        uiFrame:setPosition(posx, height)
        uiFrame:addRelation(self.view.taskList, Top_Top_RelationType)
        height = height + 70
        local name = uiFrame:getChild("Name")
        local switchBtn = uiFrame:getChild("Btn")
        name:setText(GetS(t[i].Name_StringID))
        local state = t[i].CurVal and true or false
        switchBtn:setSelected(not state)
        switchBtn:onClick(function()
          local select = switchBtn:isSelected()
          t[i].CurVal = not select
          self:NpcTask_UpdateControlList()
        end)
      elseif t[i].Type == "Selection" then
        t_Index.selectionIndex = t_Index.selectionIndex + 1
        uiFrame = UIPackage:createObject("NpcTalkSet", "TaskItem")
        self.view.taskList:addChild(uiFrame)
        uiFrame:setName("" .. t_Index.selectionIndex)
        uiFrame:setPosition(posx, height)
        uiFrame:addRelation(self.view.taskList, Top_Top_RelationType)
        height = height + 120
        local name = uiFrame:getChild("Name")
        name:setText(GetS(t[i].Name_StringID))
        for j = 1, 3 do
          local btn = uiFrame:getChild("r" .. j)
          if j <= #t[i].Boxes then
            btn:setVisible(true)
            local del = btn:getChild("Del")
            local icon = btn:getChild("Icon")
            local numBtn = btn:getChild("Num")
            local iconbtn = btn:getChild("Btn")
            local state = btn:getController("state")
            numBtn:setVisible(false)
            local LeftBtn = numBtn:getChild("LeftBtn")
            local RightBtn = numBtn:getChild("RightBtn")
            local numVal = numBtn:getChild("Val")
            
            local function iconCallback(i, j, t_curVal)
              if t_curVal and t_curVal.id and t_curVal.id > 0 then
                state:setSelectedIndex(0)
                local id = t_curVal.id
                if t[i].Def == "TaskContentsType" then
                  if t[i - 1].CurVal == 1 then
                    local def = ModEditorMgr:getMonsterDefById(id) or MonsterCsv:get(id)
                    if def then
                      if def.ModelType == MONSTER_CUSTOM_MODEL then
                        MiniuiSetModelIcon(icon, def.Model, ACTOR_MODEL)
                      else
                        icon:setURL("ui/roleicons/" .. def.Icon .. ".png")
                      end
                    end
                  elseif t[i - 1].CurVal == 2 then
                    MiniuiSetItemIcon(id, icon)
                  end
                elseif t[i].Def == "MonsterDef" then
                  local def = ModEditorMgr:getMonsterDefById(id) or MonsterCsv:get(id)
                  if def then
                    if def.ModelType == MONSTER_CUSTOM_MODEL then
                      MiniuiSetModelIcon(icon, def.Model, ACTOR_MODEL)
                    elseif def.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
                      MiniuiSetModelIcon(icon, def.Model, FULLY_ACTOR_MODEL)
                    elseif def.ModelType == MONSTER_IMPORT_MODEL then
                      MiniuiSetModelIcon(icon, def.Model, IMPORT_ACTOR_MODEL)
                    else
                      icon:setURL("ui/roleicons/" .. def.Icon .. ".png")
                    end
                    if type(def.Icon) == "string" and string.sub(def.Icon, 1, 1) == "a" then
                      local pluginId = string.sub(def.Icon, 2, string.len(def.Icon))
                      local avatarPlugins = AvatarGetPlugins()
                      local args = FrameStack.cur()
                      if args.isMapMod then
                        MiniuiAvatarSetIconByID(def, icon)
                      else
                        MiniuiAvatarSetIconByIDEx(pluginId, icon)
                      end
                    end
                  end
                else
                  MiniuiSetItemIcon(id, icon)
                end
                if t[i].HasNumBtn and t[i].HasNumBtn() then
                  numBtn:setVisible(true)
                  numVal:setText(t_curVal.num)
                end
              else
                state:setSelectedIndex(1)
              end
            end
            
            local t_curVal = t[i].CurVal
            iconCallback(i, j, t_curVal and t_curVal[j])
            LeftBtn:onClick(function()
              self:NpcTaskSingleSelBtnTemplateNumLeftBtn_OnClick(i, j, iconCallback)
            end)
            RightBtn:onClick(function()
              self:NpcTaskSingleSelBtnTemplateNumLeftBtn_OnClick(i, j, iconCallback, true)
            end)
            iconbtn:onClick(function()
              self:NpcTaskSingleSelBtnTemplate_OnClick(i, j, iconCallback)
            end)
            numVal:addEventListener(UIEventType_LostFocus, function(obj, context)
              self:NpcTaskSingleSelBtnTemplateNumEdit_LostFocus(i, j, iconCallback, numVal)
            end)
            if t[i].Boxes[j].NotShowDel then
              del:setVisible(false)
            else
              del:onClick(function()
                self:NpcTaskSingleSelBtnTemplateDel_OnClick(i, j, iconCallback)
              end)
            end
          else
            btn:setVisible(false)
          end
        end
      elseif t[i].Type == "Option" or t[i].Type == "OptionReadOnly" then
        t_Index.optionIndex = t_Index.optionIndex + 1
        uiFrame = UIPackage:createObject("NpcTalkSet", "FuncItem")
        self.view.taskList:addChild(uiFrame)
        uiFrame:setName("" .. t_Index.optionIndex)
        uiFrame:setPosition(posx, height)
        uiFrame:addRelation(self.view.taskList, Top_Top_RelationType)
        height = height + 70
        local name = uiFrame:getChild("Name")
        name:setText(GetS(t[i].Name_StringID))
        local option = t[i].GetOption(t[i].CurVal, t[i].Options)
        if not option and t[i].DefaultVal then
          option = t[i].GetOption(t[i].DefaultVal, t[i].Options)
        end
        local btn = uiFrame:getChild("Btn")
        btn:onClick(function()
          self:NpcTaskOptionTemplateBtn_OnClick(i)
        end)
        if option then
          btn:setGrayed(t[i].Type == "OptionReadOnly")
          btn:setTitle(GetS(option.Name_StringID))
        end
      elseif t[i].Type == "MultiOption" then
      elseif t[i].Type == "EditBox" then
        t_Index.editindex = t_Index.editindex + 1
        uiFrame = UIPackage:createObject("NpcTalkSet", "EditItem")
        self.view.taskList:addChild(uiFrame)
        uiFrame:setName("" .. t_Index.editindex)
        uiFrame:setPosition(posx, height)
        uiFrame:addRelation(self.view.taskList, Top_Top_RelationType)
        height = height + 70
        local name = uiFrame:getChild("Title")
        name:setText(GetS(t[i].Name_StringID))
        local edit = uiFrame:getChild("Edit")
        edit:setText(t[i].CurVal)
        if i == 1 then
          self.editBox1 = edit
        end
        setNeedFilterText(edit)
        edit:addEventListener(UIEventType_LostFocus, function(obj, context)
          self:EditBox1LostFocus(edit, i)
        end)
      end
      if uiFrame then
        uiFrame:setCustomData(i)
        if t[i].SetShowType then
          t[i]:SetShowType()
        end
      end
    end
  end
  self.view.taskList:setHeight(height)
end

function NpcTalkCtrl:NpcTaskOptionTemplateBtn_OnClick(index)
  self.define.m_NpcTaskParam.curHandAttrIndex = index
  local t = self.define.m_NpcTaskParam.TaskAttr[index]
  if t.Def == "TaskType" then
    SetEditorOptionFrame(t.Options, GetS(t.Name_StringID), GetS(t.Desc_StringID))
  elseif t.Def == "AfterTask" then
    print("AfterTask:")
    if self.define.m_NpcTaskParam.NpcTask then
      self:CloseAnswerSetFrame()
      local taskDef = self.define.m_NpcTaskParam.NpcTask[self.define.m_NpcTaskParam.curTaskIndex]
      local param = {
        Dialogues = taskDef.Plots,
        Type = 2,
        m_isOpenNpcTalkSetFrameFromTaskFrame = true,
        bIsOpenTalkFrameInTask = true,
        bIsNeedRestore = true
      }
      self:Reset(param)
    end
  elseif t.Def == "NotCompleted" then
    if self.define.m_NpcTaskParam.NpcTask then
      self:CloseAnswerSetFrame()
      local taskDef = self.define.m_NpcTaskParam.NpcTask[self.define.m_NpcTaskParam.curTaskIndex]
      local param = {
        Dialogues = taskDef.UnCompleteds,
        Type = 3,
        m_isOpenNpcTalkSetFrameFromTaskFrame = true,
        bIsOpenTalkFrameInTask = true,
        bIsNeedRestore = true
      }
      self:Reset(param)
    end
  elseif t.Def == "Completed" and self.define.m_NpcTaskParam.NpcTask then
    self:CloseAnswerSetFrame()
    local taskDef = self.define.m_NpcTaskParam.NpcTask[self.define.m_NpcTaskParam.curTaskIndex]
    local param = {
      Dialogues = taskDef.Completeds,
      Type = 4,
      m_isOpenNpcTalkSetFrameFromTaskFrame = true,
      bIsOpenTalkFrameInTask = true,
      bIsNeedRestore = true
    }
    self:Reset(param)
  end
end

function NpcTalkCtrl:NpcTaskSingleSelBtnTemplate_OnClick(index, btnIndex, iconCallback)
  local m_NpcTaskParam = self.define.m_NpcTaskParam
  m_NpcTaskParam.curHandAttrIndex = index
  m_NpcTaskParam.curSelBtnIndex = btnIndex
  local t = m_NpcTaskParam.TaskAttr[index]
  
  local function func(type, monsterId)
    local t = m_NpcTaskParam.TaskAttr[index]
    local CurVal = t.CurVal[btnIndex]
    CurVal.id = monsterId
    CurVal.num = 1
    iconCallback(index, btnIndex, CurVal)
  end
  
  if t.ENName == "TaskContents" then
    if m_NpcTaskParam.TaskAttr[index - 1].CurVal == 1 then
      SetChooseOriginalFrame("TaskContents_Monster", func)
    elseif m_NpcTaskParam.TaskAttr[index - 1].CurVal == 2 then
      SetChooseOriginalFrame("TaskContents_Item", func)
    end
  elseif t.ENName == "TaskRewards" then
    SetChooseOriginalFrame("TaskContents_Item", func)
  elseif t.ENName == "InteractID" then
    SetChooseOriginalFrame("TaskContents_Monster", func)
  end
end

function NpcTalkCtrl:NpcTaskSingleSelBtnTemplateDel_OnClick(index, btnIndex, iconCallback)
  local m_NpcTaskParam = self.define.m_NpcTaskParam
  local t = m_NpcTaskParam.TaskAttr[index]
  t.CurVal[btnIndex].id = 0
  t.CurVal[btnIndex].num = 0
  iconCallback(index, btnIndex, t.CurVal[btnIndex])
end

function NpcTalkCtrl:NpcTaskSingleSelBtnTemplateNumLeftBtn_OnClick(index, btnIndex, iconCallback, isAdd)
  local m_NpcTaskParam = self.define.m_NpcTaskParam
  local t = m_NpcTaskParam.TaskAttr[index]
  local num = t.CurVal[btnIndex].num
  if isAdd then
    if num >= t.Max then
      return
    end
    num = num + t.Step
  else
    if num <= t.Min then
      return
    end
    num = num - t.Step
  end
  t.CurVal[btnIndex].num = num
  iconCallback(index, btnIndex, t.CurVal[btnIndex])
end

function NpcTalkCtrl:NpcTaskSingleSelBtnTemplateNumEdit_LostFocus(index, btnIndex, iconCallback, numVal)
  local num = tonumber(numVal:getText()) or 0
  local m_NpcTaskParam = self.define.m_NpcTaskParam
  local t = m_NpcTaskParam.TaskAttr[index]
  if num > t.Max then
    num = t.Max
  end
  if num < t.Min then
    num = t.Min
  end
  local a = math.mod(num, t.Step)
  num = num - a
  t.CurVal[btnIndex].num = num
  iconCallback(index, btnIndex, t.CurVal[btnIndex])
end

function NpcTalkCtrl:NpcTaskSliderTemplateLeftBtn_OnClick(this, index, desc, Step, isRight)
  local t = self.define.m_NpcTaskParam.TaskAttr[index]
  local value = this:getValue()
  local min = this:getMin()
  local max = this:getMax()
  local showValue = this:getCustomData()
  if not showValue then
    showValue = tonumber(t.CurVal)
    this:setCustomData(showValue)
  end
  if isRight then
    showValue = showValue + Step
  else
    showValue = showValue - Step
  end
  if 1.0E-6 < min - showValue or 1.0E-6 < showValue - max then
    return
  end
  this:setValue(showValue)
  self:NpcTaskSliderTemplateBar_OnValueChanged(this, index, desc, Step)
end

function NpcTalkCtrl:NpcTaskSliderTemplateBar_OnValueChanged(this, index, desc, Step)
  self.define.m_NpcTaskParam.curHandAttrIndex = index
  local t = self.define.m_NpcTaskParam.TaskAttr[index]
  local value = this:getValue()
  local min = this:getMin()
  local max = this:getMax()
  local showValue = this:getCustomData()
  if not showValue then
    showValue = tonumber(t.CurVal)
    this:setCustomData(showValue)
  end
  if math.abs(value - showValue) - Step >= -1.0E-6 then
    local nStep = math.floor(math.abs(value - showValue) / Step + 0.5)
    if nStep <= 0 then
      return
    end
    if value < showValue then
      nStep = -1 * nStep
    end
    showValue = showValue + nStep * Step
    if 1.0E-6 < min - showValue or 1.0E-6 < showValue - max then
      return
    end
    this:setCustomData(showValue)
  end
  t.CurVal = showValue
  desc:setText(showValue)
end

function NpcTalkCtrl:EditBox1LostFocus(edit, i)
  self.define.m_NpcTaskParam.curHandAttrIndex = i
  local t = self.define.m_NpcTaskParam.TaskAttr[i]
  local txt = edit:getText()
  t.CurVal = txt
  if i == 1 then
    local datastruct = SignManagerGetInstance():GetDataStructForSave("mod_task_name")
    t.MultiLangText = JSON:encode(datastruct)
    if datastruct and datastruct.originalID and t.MultiLangText then
      local showText = getTextFrameDataStruct(datastruct)
      edit:setText(showText)
      t.CurVal = showText
    end
  end
end

function NpcTalkCtrl:TaskOkBtnClicked()
  if not tolua.isnull(self.editBox1) then
    local txt = self.editBox1:getText()
    if txt == "" then
      ShowGameTips(GetS(3642), 3)
      return
    end
    if CheckFilterString(txt) then
      return
    end
    local m_NpcTaskParam = self.define.m_NpcTaskParam
    local curTask = m_NpcTaskParam.NpcTask[m_NpcTaskParam.curTaskIndex]
    for i = 1, #m_NpcTaskParam.TaskAttr do
      if m_NpcTaskParam.TaskAttr[i].SaveAttr2Task then
        m_NpcTaskParam.TaskAttr[i]:SaveAttr2Task(curTask)
      end
    end
    NpcTask_UpdateTaskList()
    self:NpcTask_Save2Json()
    self:CloseTaskSetFrame()
  end
  local param = self.model:GetIncomingParam()
  if param.taskIndex then
    GetInst("MiniUIManager"):CloseUI("NpcTalkAutoGen")
  end
end

function NpcTalkCtrl:TaskDeleteBtnClicked()
  local m_NpcTaskParam = self.define.m_NpcTaskParam
  local NpcTask = m_NpcTaskParam.NpcTask
  local index = m_NpcTaskParam.curTaskIndex
  if 0 < index then
    local TaskDef = NpcTask[index]
    local mapowid = 0
    if Current_Edit_MapOwid then
      mapowid = Current_Edit_MapOwid
    end
    ModEditorMgr:delModSlotFileById(TASK_MOD, TaskDef.ID, mapowid)
    NpcTask_ReflashTask()
    NpcTask_UpdateTaskList()
    self:NpcTalkTask_AfterDeleteTask(TaskDef.ID)
    self:CloseTaskSetFrame()
  end
end

function NpcTalkCtrl:NpcTalkTask_AfterDeleteTask(TaskId)
  local Dialogues
  if self:IsShownTask() then
    Dialogues = self.model:GetDialogues()
  else
    Dialogues = modeditor.config.plot[1].Attr[4].Dialogues
  end
  if Dialogues then
    for i = 1, #Dialogues do
      local Answers = Dialogues[i].Answers
      if Answers then
        for j = 1, #Answers do
          if Answers[j].FuncType == 3 and Answers[j].Val == TaskId then
            Answers[j].FuncType = 0
          end
        end
      end
    end
  end
  self.define.m_bIsSavePlotWhenDeleteTask = true
  if self:IsShownNpcTalk() then
    self.m_flag_AnswerSetOption = "func"
    self:TaskOptionItemClick(1)
    self:AnswerSave()
  end
  SingleEditorFrameSaveBtn_OnClick()
end

function NpcTalkCtrl:NpcTalk_IsSavePlotWhenDeleteTask()
  print("NpcTalk_IsSavePlotWhenDeleteTask:")
  return self.define.m_bIsSavePlotWhenDeleteTask
end

function NpcTalkCtrl:NpcTalk_InitIsSavePlotWhenDeleteTaskFlag()
  self.define.m_bIsSavePlotWhenDeleteTask = false
end

function NpcTalkCtrl:NpcTask_Save2Json()
  print("NpcTask_Save2Json:")
  local isCreate = false
  local m_NpcTaskParam = self.define.m_NpcTaskParam
  local NpcTask = m_NpcTaskParam.NpcTask
  local index = m_NpcTaskParam.curTaskIndex
  local TaskDef = NpcTask[index]
  local def = ModEditorMgr:getNpcTaskDefById(TaskDef.ID)
  isCreate = def == nil
  if isCreate then
    print("isCreate:")
    local fileName = tostring(os.time())
    def = ModEditorMgr:addNpcTaskDef(TaskDef.ID, true, fileName)
    def.EnglishName = fileName
    def.ModDescInfo.filename = def.EnglishName
  end
  if def == nil then
    return
  end
  if isCreate then
    print("Save TaskId to Cur Plot:")
    print("ID = " .. def.ID)
    table.insert(modeditor.config.plot[1].Attr[13].CurVal, def.ID)
  end
  modeditor.config.plot[2].Attr:Init(TaskDef)
  local dataStr = NewSingleEditorSave(def, true)
  local result = ModEditorMgr:requestCreateTask(dataStr, def.EnglishName)
  if Current_Edit_Mode == 3 or Current_Edit_Mode == 4 then
    local srcmod = ModEditorMgr:getCurrentEditMod()
    local srcmoddesc = ModEditorMgr:getCurrentEditModDesc()
    local dstmoddesc = ModMgr:getMapModDescByUUID(ModMgr:getMapDefaultModUUID())
    ModEditorMgr:copyTask(def.EnglishName, srcmoddesc, srcmod, dstmoddesc)
  end
  NpcTask_ReflashTask()
  if self:IsShownAnswer() or isCreate then
    local funcBtn = self.define.funcBtn
    funcBtn.curFuncIndex = 4
    funcBtn.gotoDialoguesId = def.ID
    self:UpdateAnswerFrame()
  end
end
