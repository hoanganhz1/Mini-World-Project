local npcDialogueFrameCtrl = ClassEx("npcDialogueFrameCtrl", ClassList.UIBaseCtrl)

function npcDialogueFrameCtrl:Create(param)
  return ClassList.npcDialogueFrameCtrl.new(param)
end

function npcDialogueFrameCtrl:Init(param)
  self.super:Init(param)
end

function npcDialogueFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function npcDialogueFrameCtrl:StarStationSendChatMsg()
  if StarStationTransferMgr and ClientCurGame then
    local id = StarStationTransferMgr:getStarStationID(self.blockPos.x, self.blockPos.y, self.blockPos.z)
    local def = StarStationTransferMgr:getStarStationDef(id)
    if def and def.starStationName then
      local x, y, z = 0, 0, 0
      if CurMainPlayer then
        x, y, z = CurMainPlayer:getPosition(0, 0, 0)
        x, y, z = CoordDivBlock(x, y, z)
      end
      local msg = GetS(85027, def.starStationName, x .. "," .. z, y)
      SpamPreventionPresenter:requestSendChat(msg)
    end
  end
end

function npcDialogueFrameCtrl:SwitchStarstationSignPoint()
  if StarStationTransferMgr.getStarStationID and StarStationTransferMgr.switchConsoleSignPoint then
    local id = StarStationTransferMgr:getStarStationID(self.blockPos.x, self.blockPos.y, self.blockPos.z)
    StarStationTransferMgr:switchConsoleSignPoint(id)
    local answerDef = {FuncType = ANSWER_CONTINUE}
    self:NpcInteractAnswerOnClick(answerDef)
  end
end

function npcDialogueFrameCtrl:InitView()
  if self.blockId <= 0 then
    return
  end
  self.t_SpecialConvertDialogueStrFunc = nil
  local itemDef = ItemDefCsv:get(self.blockId) or MonsterCsv:get(self.blockId)
  if not itemDef then
    return
  end
  self.view.widgets.title_up:setText(itemDef.Name)
  self:LoadNpcInteractDefData()
  self:JoinOnlyInteract()
  self:registeredNpcDialogueFunction("ResetRevivePoint", function(callBack)
    local res = ClientCurGame:getMainPlayer():IsInteractSpBlockValid()
    if res then
      local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
      if starNum < GetInst("DeathFrameManager").Revive_Need_Star then
        if CurWorld and CurWorld:isGameMakerMode() then
          ClientCurGame:getMainPlayer():ResetRevivePoint()
          local answerDef = {FuncType = ANSWER_CONTINUE}
          self:NpcInteractAnswerOnClick(answerDef)
        else
          local needNum = GetInst("DeathFrameManager").Revive_Need_Star - starNum
          local lackNum = math.ceil(needNum / MiniCoin_Star_Ratio)
          local text = GetS(466, needNum, lackNum)
          StoreMsgBox(5, text, GetS(469), -2, lackNum, GetInst("DeathFrameManager").Revive_Need_Star)
          GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\232\174\190\231\189\174\229\164\141\230\180\187\231\130\185\230\152\159\230\152\159\228\184\141\232\182\179")
        end
      else
        ClientCurGame:getMainPlayer():ResetRevivePoint()
        local answerDef = {FuncType = ANSWER_CONTINUE}
        self:NpcInteractAnswerOnClick(answerDef)
      end
    else
      ShowGameTipsWithoutFilter(GetS(85007), 3)
    end
  end)
  self:registeredNpcDialogueFunction("openStarDescView", function()
    OnBlockStarStationConsoleTrigger(true)
    local answerDef = {FuncType = ANSWER_STOP}
    self:NpcInteractAnswerOnClick(answerDef)
  end)
  self:registeredNpcDialogueFunction("starStationSendChatMsg", function()
    self:StarStationSendChatMsg()
  end)
  self:registeredNpcDialogueFunction("switchStarstationSignPoint", function()
    self:SwitchStarstationSignPoint()
  end)
  local retLeave = ClientCurGame:getMainPlayer():IsInteractSpBlockValid()
  if not retLeave and self.t_CurInteractData.curDialogueIndex == 1 and self.blockId ~= 594 then
    self.t_CurInteractData.curDialogueIndex = self.t_CurInteractData.curDialogueIndex + 1
  end
  self:UpdateInteractFrame()
end

function npcDialogueFrameCtrl:LoadNpcInteractDefData()
  self.t_InteractListData = {}
  if not CurMainPlayer then
    return false
  end
  local interactPlotType = CurMainPlayer:getCurInteractPlotType()
  local num = DefMgr:getNpcPlotConfigurableDefNum()
  for i = 1, num do
    local curdef = DefMgr:getNpcPlotConfigurableDefByIndex(i - 1)
    if curdef and curdef.InteractID == self.blockId and curdef.InteractType == interactPlotType then
      table.insert(self.t_InteractListData, {
        InteractionType = DIRECT_INTERACT,
        ID = self.blockId,
        def = curdef
      })
    end
  end
  return false
end

function npcDialogueFrameCtrl:JoinOnlyInteract()
  if not CurMainPlayer then
    return
  end
  if self.t_InteractListData[1] and self.t_InteractListData[1].InteractionType == DIRECT_INTERACT then
    local def = self.t_InteractListData[1].def
    if def then
      self:UpdateCurInteractData(DIRECT_INTERACT, def, 0)
    end
  end
end

function npcDialogueFrameCtrl:UpdateCurInteractData(type, def, taskstate)
  print("kekeke UpdateCurInteractData", type, taskstate, def.ID)
  self.t_CurInteractData = {}
  local dialogueNum = 0
  if type == PLOT_INTERACT or type == DIRECT_INTERACT then
    dialogueNum = DefMgr:getDialogueNum(type, def.ID)
  elseif type == TASK_INTERACT then
    dialogueNum = DefMgr:getDialogueNum(type, def.ID, taskstate)
  end
  local t_dialogue = {}
  for i = 1, dialogueNum do
    local dialogueDef = DefMgr:getDialogueDef(type, def.ID, i - 1, taskstate)
    if dialogueDef then
      local t_answer = {}
      for j = 1, 4 do
        local answerDef = DefMgr:getAnswerDefByDialogue(dialogueDef, j - 1)
        if answerDef and answerDef.Text and answerDef.Text ~= "" then
          table.insert(t_answer, answerDef)
        end
      end
      table.insert(t_dialogue, {answers = t_answer, def = dialogueDef})
    end
  end
  self.t_CurInteractData = {
    curDialogueIndex = 1,
    type = type,
    def = def,
    dialogues = t_dialogue
  }
end

function npcDialogueFrameCtrl:AnswerBtnClick(index)
  if self.t_CurInteractData and self.t_CurInteractData.curDialogueIndex > 0 and self.t_InteractListData[1].InteractionType == DIRECT_INTERACT then
    local t_answer = self.t_CurInteractData.dialogues[self.t_CurInteractData.curDialogueIndex].answers
    if t_answer[index] then
      self:NpcInteractAnswerOnClick(t_answer[index])
    end
  end
end

function npcDialogueFrameCtrl:setNpcSpecialConvertDialogueStrFunc(fun)
  self.t_SpecialConvertDialogueStrFunc = fun
end

function npcDialogueFrameCtrl:SpecialConvertDialogueStr(str)
  if type(self.t_SpecialConvertDialogueStrFunc) == "function" then
    return self.t_SpecialConvertDialogueStrFunc(str)
  end
  return str
end

function npcDialogueFrameCtrl:ConvertDialogueStr(src)
  src = self:SpecialConvertDialogueStr(src)
  if string.sub(src, 1, 1) == "@" then
    local stringId = tonumber(string.sub(src, 2, -1))
    if stringId and type(stringId) == "number" then
      return GetS(stringId)
    end
  end
  return src
end

function npcDialogueFrameCtrl:getCurDialogueIndexByID(id)
  if not self.t_CurInteractData then
    return 0
  end
  for i = 1, #self.t_CurInteractData.dialogues do
    if self.t_CurInteractData.dialogues[i].def.ID == id then
      return i
    end
  end
  return 0
end

function npcDialogueFrameCtrl:StarStationConvertDialogueStr(str)
  if not StarStationTransferMgr.getStarStationID or not StarStationTransferMgr.getStarStationDef then
    return str
  end
  local convertStrTab
  local stringId = 0
  local id = StarStationTransferMgr:getStarStationID(self.blockPos.x, self.blockPos.y, self.blockPos.z)
  local def = StarStationTransferMgr:getStarStationDef(id)
  if def then
    convertStrTab = {
      [1] = {
        id = 85015,
        arry = {}
      },
      [2] = {
        id = 85020,
        arry = {}
      },
      [3] = {
        id = 85022,
        arry = {}
      }
    }
    if def.isActive then
      table.insert(convertStrTab[1].arry, "@85016")
    else
      table.insert(convertStrTab[1].arry, "@85017")
    end
    if def.getCabinCount then
      local num = def:getCabinCount()
      table.insert(convertStrTab[1].arry, num)
    end
    if def.isSign then
      table.insert(convertStrTab[1].arry, "@85018")
      table.insert(convertStrTab[2].arry, "@85019")
      table.insert(convertStrTab[3].arry, "@85018")
    else
      table.insert(convertStrTab[1].arry, "@85019")
      table.insert(convertStrTab[2].arry, "@85018")
      table.insert(convertStrTab[3].arry, "@85019")
    end
    if string.sub(str, 1, 1) == "@" then
      stringId = tonumber(string.sub(str, 2, -1))
      if not stringId or type(stringId) ~= "number" then
        stringId = 0
        return GetS(stringId)
      end
    end
    for k, v in pairs(convertStrTab) do
      if v.id == stringId then
        str = GetS(stringId)
        for i = 1, #v.arry do
          local tmpStr = ""
          if type(v.arry[i]) == "string" and string.sub(v.arry[i], 1, 1) == "@" then
            tmpStr = GetS(tonumber(string.sub(v.arry[i], 2, -1))) or ""
          else
            tmpStr = tostring(v.arry[i]) or ""
          end
          str = string.gsub(str, "@" .. i, tmpStr)
        end
      end
    end
  end
  return str
end

function npcDialogueFrameCtrl:NpcInteractAnswerOnClick(answerDef)
  if answerDef.FuncType == ANSWER_CONTINUE then
    self.t_CurInteractData.curDialogueIndex = self.t_CurInteractData.curDialogueIndex + 1
    if self.t_CurInteractData.dialogues[self.t_CurInteractData.curDialogueIndex] then
      self:UpdateInteractFrame()
    else
      self:onClear()
    end
  elseif answerDef.FuncType == ANSWER_STOP then
    self:onClear()
  elseif answerDef.FuncType == ANSWER_SCRIPT then
    local functionStr = answerDef.ScriptName or ""
    local fun = self:getNpcDialogueFunctionByName(functionStr)
    if fun and type(fun) == "function" then
      fun()
    end
  else
    if answerDef.FuncType == ANSWER_SKIP then
      self.t_CurInteractData.curDialogueIndex = self:getCurDialogueIndexByID(answerDef.Val)
      if self.t_CurInteractData.dialogues[self.t_CurInteractData.curDialogueIndex] then
        self:UpdateInteractFrame()
      else
        self:onClear()
      end
    else
    end
  end
end

function npcDialogueFrameCtrl:UpdateInteractFrame()
  if self.t_CurInteractData and self.t_CurInteractData.curDialogueIndex > 0 then
    local curIndex = self.t_CurInteractData.curDialogueIndex
    local text_tmp
    if self.blockId == 594 and (curIndex == 2 or curIndex == 3) then
      text_tmp = self:StarStationConvertDialogueStr(self.t_CurInteractData.dialogues[curIndex].def.Text)
    else
      text_tmp = self:ConvertDialogueStr(self.t_CurInteractData.dialogues[curIndex].def.Text)
    end
    self.view.widgets.title_down:setText(text_tmp)
    if 0 < #self.t_CurInteractData.dialogues[curIndex].answers then
      local num = #self.t_CurInteractData.dialogues[curIndex].answers
      local bkg_y = self.view.widgets.bkg_small_right:getY()
      for i = 1, 4 do
        local text_btn = self.view.widgets.btn_right[i]:getChild("text_btn")
        if i <= num then
          local t = self.t_CurInteractData.dialogues[curIndex].answers[i]
          local text
          if self.blockId == 594 and curIndex == 2 and i == 1 then
            text = self:StarStationConvertDialogueStr(t.Text)
          else
            text = self:ConvertDialogueStr(t.Text)
          end
          text = DefMgr:filterString(text)
          text_btn:setText(text)
          self.view.widgets.btn_right[i]:setY(bkg_y - 10 - (num - i) * 70)
          self.view.widgets.btn_right[i]:setVisible(true)
        else
          self.view.widgets.btn_right[i]:setVisible(false)
        end
      end
      local pixelCount = (4 - num) * 2
      self.view.widgets.bkg_small_right:setHeight(num * 73 + pixelCount)
    end
  end
end

function npcDialogueFrameCtrl:getNpcDialogueFunctionByName(funcName)
  if type(funcName) == "string" then
    return self.t_NpcDialogueFunction[funcName]
  end
end

function npcDialogueFrameCtrl:registeredNpcDialogueFunction(funcName, fun)
  if type(funcName) == "string" and type(fun) == "function" then
    self.t_NpcDialogueFunction[funcName] = fun
  end
end

function npcDialogueFrameCtrl:onClear()
  GetInst("MiniUIManager"):CloseUI("npcDialogueFrameAutoGen")
end

function npcDialogueFrameCtrl:Refresh()
  self.super:Refresh()
end

function npcDialogueFrameCtrl:Reset()
  self.super:Reset()
end

function npcDialogueFrameCtrl:FGUIHandleEvent(eventName)
end
