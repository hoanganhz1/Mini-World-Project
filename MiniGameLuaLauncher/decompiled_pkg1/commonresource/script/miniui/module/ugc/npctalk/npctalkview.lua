local NpcTalkView = ClassEx("NpcTalkView", ClassList.UIBaseView)

function NpcTalkView:Create(param)
  return ClassList.NpcTalkView.new(param)
end

function NpcTalkView:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2400)
  end
end

function NpcTalkView:GetHandleNodes()
  self.npcTalkSetFrame = self.root:getChild("Set")
  self.rightDefaultTxt = self.root:getChildByPath("Set.Right.Content.DefaultTxt")
  self.rightEdit = self.root:getChildByPath("Set.Right.Content.Edit")
  self.translateBtn = self.root:getChildByPath("Set.Right.Content.TranslateBtn")
  self.answers = {}
  self.answerBtns = {}
  for i = 1, 4 do
    local name = "Set.Right.Answer" .. i
    local answer = self.root:getChildByPath(name)
    local btn = answer:getChild("Btn")
    table.insert(self.answers, answer)
    table.insert(self.answerBtns, btn)
  end
  self.leftList = self.root:getChildByPath("Set.Left.List")
  self.title = self.root:getChildByPath("Set.Title.BkgName")
  self.closeBtn = self.root:getChildByPath("Set.Title.CloseBtn")
  self.insertBtn = self.root:getChildByPath("Set.InsertBtn")
  self.deleteBtn = self.root:getChildByPath("Set.DeleteBtn")
  self.okBtn = self.root:getChildByPath("Set.OkBtn")
  self.answerSetFrame = self.root:getChild("Answer")
  self.answerOkBtn = self.root:getChildByPath("Answer.OkBtn")
  self.funcBtn = self.root:getChildByPath("Answer.Func.Btn")
  self.funcName = self.root:getChildByPath("Answer.Func.Name")
  self.answerEdit = self.root:getChildByPath("Answer.Edit.Edit")
  self.answerTranslateBtn = self.root:getChildByPath("Answer.Edit.TranslateBtn")
  self.select = self.root:getChildByPath("Answer.Select")
  self.selectBtn = self.root:getChildByPath("Answer.Select.Btn")
  self.selectTitle = self.root:getChildByPath("Answer.Select.Name")
  self.taskEditBtn = self.root:getChildByPath("Answer.Select.TaskEdit")
  self.answerCloseBtn = self.root:getChildByPath("Answer.Title.CloseBtn")
  self.taskSetFrame = self.root:getChild("Task")
  self.taskOkBtn = self.root:getChildByPath("Task.OkBtn")
  self.taskDeleteBtn = self.root:getChildByPath("Task.DeleteBtn")
  self.taskCloseBtn = self.root:getChildByPath("Task.Title.CloseBtn")
  local list = self.root:getChildByPath("Task.List")
  self.taskList = list:getChildAt(0)
end

function NpcTalkView:UpdateTableItem(idx, obj, Dialogue, selectedIdx)
  local add = obj:getController("add")
  local select = obj:getController("select")
  if not Dialogue then
    select:setSelectedIndex(0)
    add:setSelectedIndex(1)
    return
  end
  add:setSelectedIndex(0)
  if idx == selectedIdx then
    select:setSelectedIndex(1)
  else
    select:setSelectedIndex(0)
  end
  local text = DefMgr:filterString(Dialogue.Text)
  obj:setTitle(string.sub(text, 1, 21) .. "...")
end

function NpcTalkView:UpdateDialogue(curDialogues)
  self.rightEdit:setText(DefMgr:filterString(curDialogues.Text))
  if self.rightEdit:getText() == "" then
    self.rightDefaultTxt:setVisible(true)
  else
    self.rightDefaultTxt:setVisible(false)
  end
  local Name_StringID = 11055
  for i = 1, 4 do
    local answer = self.answers[i]
    answer:setVisible(true)
    answer:getChild("Name"):setText(GetS(Name_StringID))
    Name_StringID = Name_StringID + 1
    local btnName = answer:getChild("Btn")
    local name = ""
    if i <= #curDialogues.Answers then
      name = DefMgr:filterString(curDialogues.Answers[i].Text)
    else
      name = ""
    end
    if name == "" then
      name = GetS(11096)
    end
    btnName:setTitle(name)
  end
end

function NpcTalkView:UpdateViewDisable(curDialogType)
  if curDialogType == 4 then
    for i = 2, 4 do
      local answer = self.answers[i]
      answer:setVisible(false)
    end
    self.deleteBtn:setVisible(false)
    self.insertBtn:setVisible(false)
    self.title:setText(GetS(11081))
  else
    self.deleteBtn:setVisible(true)
    self.insertBtn:setVisible(true)
    if curDialogType == 2 then
      self.title:setText(GetS(11076))
    elseif curDialogType == 3 then
      self.title:setText(GetS(11080))
    else
      self.title:setText(GetS(11053))
    end
  end
end

function NpcTalkView:GetAnswerText(i)
  local answer = self.answers[i]
  if answer then
    return answer:getChild("Btn"):getTitle()
  end
  return ""
end

function NpcTalkView:HideAnswerSetFrame()
  self.answerSetFrame:setVisible(false)
end

function NpcTalkView:ShowAnswerSetFrame(FuncType, DialoguesId, contentText, curDialogType, Dialogues, NpcTask)
  self.answerEdit:setText(contentText)
  if FuncType <= 4 then
    self.funcBtn:setTitle(GetS(self.define.funcBtn.Option[FuncType].Name_StringID))
  end
  if curDialogType == 4 then
    self.funcBtn:setTitle(GetS(11219))
    self.funcBtn:setGrayed(true)
    self.funcBtn:setTouchable(false)
  else
    self.funcBtn:setGrayed(false)
    self.funcBtn:setTouchable(true)
  end
  self:UpdateSelectBtnName(FuncType, DialoguesId, Dialogues, NpcTask)
  self.answerSetFrame:setVisible(true)
end

function NpcTalkView:UpdateSelectBtnName(FuncType, DialoguesId, Dialogues, NpcTask)
  FuncType = FuncType - 1
  if FuncType == 1 then
    self.select:setVisible(true)
    self.selectTitle:setText(GetS(11064))
    self.selectBtn:setTitle(GetS(11085))
    self.taskEditBtn:setVisible(false)
    for i = 1, #Dialogues do
      if DialoguesId == Dialogues[i].ID then
        local title = string.sub(Dialogues[i].Text, 1, 30)
        self.selectBtn:setTitle(title)
        break
      end
    end
  elseif FuncType == 3 then
    self.select:setVisible(true)
    self.selectTitle:setText(GetS(11065))
    self.selectBtn:setTitle(GetS(11085))
    self.taskEditBtn:setVisible(true)
    for i = 1, #NpcTask do
      if DialoguesId == NpcTask[i].ID then
        local title = string.sub(NpcTask[i].Name, 1, 30)
        self.selectBtn:setTitle(title)
        break
      end
    end
  else
    self.select:setVisible(false)
    self.taskEditBtn:setVisible(false)
  end
end

function NpcTalkView:HideTaskSetFrame()
  self.taskSetFrame:setVisible(false)
end

function NpcTalkView:ShowTaskSetFrame()
  self.taskSetFrame:setVisible(true)
end

function NpcTalkView:HideNpcSetFrame()
  self.npcTalkSetFrame:setVisible(false)
end

function NpcTalkView:ShowNpcSetFrame()
  self.npcTalkSetFrame:setVisible(true)
end
