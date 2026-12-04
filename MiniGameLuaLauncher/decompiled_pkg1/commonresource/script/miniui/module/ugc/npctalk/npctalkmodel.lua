local NpcTalkModel = ClassEx("NpcTalkModel", ClassList.UIBaseModel)

function NpcTalkModel:Create(param)
  return ClassList.NpcTalkModel.new(param)
end

function NpcTalkModel:Init(param)
  self.curTabBtnIndex = 0
  self.curAnswerIndex = 1
  self.ContantText = ""
  self.AnswerText = ""
end

function NpcTalkModel:Start(param)
  self.Dialogues = self:GetIncomingParam().Dialogues or {}
  self.curDialogType = self:GetIncomingParam().Type
  if #self.Dialogues > 0 then
    self.curTabBtnIndex = 1
  end
end

function NpcTalkModel:GetDialogues()
  return self.Dialogues
end

function NpcTalkModel:GetDialogue(i)
  return self.Dialogues[i]
end

function NpcTalkModel:InsertDialogues(insertPos, Dialogues)
  table.insert(self.Dialogues, insertPos, Dialogues)
end

function NpcTalkModel:DeleteDialogues()
  local Dialogues = self.Dialogues
  local sum = #self.Dialogues
  local index = self.curTabBtnIndex
  if 0 < index and sum >= index then
    table.remove(self.Dialogues, index)
    if index == sum then
      self.curTabBtnIndex = index - 1
    end
  end
end

function NpcTalkModel:SetCurTabBtnIndex(i)
  self.curTabBtnIndex = i
end

function NpcTalkModel:SetContantText(MultiLangText)
  self.ContantText = MultiLangText
end

function NpcTalkModel:SetAnswerText(MultiLangText)
  self.AnswerText = MultiLangText
end

function NpcTalkModel:AllocAnswerId()
  local maxId = 0
  for i = 1, #self.Dialogues do
    if maxId < self.Dialogues[i].ID then
      maxId = self.Dialogues[i].ID
    end
  end
  maxId = maxId + 1
  return maxId
end
