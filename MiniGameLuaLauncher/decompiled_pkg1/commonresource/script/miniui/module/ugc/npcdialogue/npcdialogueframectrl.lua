local npcDialogueFrameCtrl = ClassEx("npcDialogueFrameCtrl", ClassList.UIBaseCtrl)

function npcDialogueFrameCtrl:Create(param)
  return ClassList.npcDialogueFrameCtrl.new(param)
end

function npcDialogueFrameCtrl:Init(param)
  self.super:Init(param)
  self.t_CurInteractData = nil
  self.t_NpcDialogueFunction = {}
  self.blockPos = {}
end

function npcDialogueFrameCtrl:Start()
  self.super:Start()
  local param = self.model:GetIncomingParam()
  self.blockId = param.itemid or 0
  self.blockPos.x = param.x or 0
  self.blockPos.y = param.y or 0
  self.blockPos.z = param.z or 0
  self.t_InteractListData = param.t_InteractListData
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
  self:RegisterHomeLandNpcDialogueFunc()
  self:InitView()
  self:NpcDialogueFrame_OnShow()
end

function npcDialogueFrameCtrl:InitView()
  self.view.widgets.title_up:setText("")
  if OpenedDialogueMob then
    local monsterDef = OpenedDialogueMob:getMonsterDef()
    if monsterDef then
      local title = DefMgr:filterString(monsterDef.Name)
      self.view.widgets.title_up:setText(title)
    end
  else
    local itemDef = ItemDefCsv:get(self.blockId) or MonsterCsv:get(self.blockId)
    if itemDef then
      self.view.widgets.title_up:setText(itemDef.Name)
    end
  end
  local t_InteractListData = self.t_InteractListData
  if 2 < #t_InteractListData then
    self:UpdateInteractListFrame()
  elseif #t_InteractListData == 2 then
    self:JoinOnlyInteract()
  else
    self:onClear()
  end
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

function npcDialogueFrameCtrl:UpdateCurInteractData(type, def, taskstate)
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
  local t_CurInteractData = self.t_CurInteractData
  local t_InteractListData = self.t_InteractListData
  if not t_CurInteractData then
    if t_InteractListData[index] then
      if t_InteractListData[index].InteractionType == PLOT_INTERACT then
        local type = TASK_INTERACT
        local taskId = 0
        local def
        def, taskId = CurMainPlayer:getTaskInfoByPlot(t_InteractListData[index].ID, taskId)
        def = def and DefMgr:getNpcTaskDef(taskId)
        if not def then
          def = DefMgr:getNpcPlotDef(t_InteractListData[index].ID)
          type = PLOT_INTERACT
        end
        if def then
          self:UpdateCurInteractData(type, def, 0)
          self:UpdateInteractFrame()
        end
      elseif t_InteractListData[index].InteractionType == TASK_INTERACT then
        if CurMainPlayer then
          local def = DefMgr:getNpcTaskDef(t_InteractListData[index].ID)
          if def then
            local state = CurMainPlayer:getTaskState(t_InteractListData[index].ID) == 1 and 2 or 1
            self:UpdateCurInteractData(TASK_INTERACT, def, state)
            self:UpdateInteractFrame()
          end
        end
      elseif t_InteractListData[index].InteractionType == EXIT_INTERACT then
        self:NpcDialogueFrame_StandReportEvent("PLOT_INTERACT_POPUP", "LeaveOption", "click")
        self:onClear()
      elseif t_InteractListData[index].InteractionType == STORE_INTERACT then
        CurMainPlayer:reqGetNpcShopInfo(t_InteractListData[index].ID)
      elseif t_InteractListData[index].InteractionType == DSTORE_INTERACT then
        if not CurWorld:isGameMakerMode() then
          if OpenedDialogueMob then
            local monsterDef = OpenedDialogueMob:getMonsterDef()
            if monsterDef then
              local config = monsterDef.OpenStoreConfig or ""
              ShowDeveloperStoreTab(config)
            else
              ShowDeveloperStore()
            end
          else
            ShowDeveloperStore()
          end
          self:NpcDialogueFrame_StandReportEvent("PLOT_INTERACT_POPUP", "DevShopOption", "click")
        else
          ShowGameTips(GetS(301119), 3)
        end
      elseif t_InteractListData[index].InteractionType == DIRECT_INTERACT then
        local def = t_InteractListData[index].def
        if def then
          self:UpdateCurInteractData(DIRECT_INTERACT, def, 0)
          self:UpdateInteractFrame()
        end
      end
    end
  else
    local t_answer = t_CurInteractData.dialogues[t_CurInteractData.curDialogueIndex].answers
    if t_answer[index] then
      self:NpcInteractAnswerOnClick(t_answer[index])
    else
      self:onClear()
    end
  end
end

function npcDialogueFrameCtrl:ConvertDialogueStr(src)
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
  elseif answerDef.FuncType == ANSWER_SKIP then
    self.t_CurInteractData.curDialogueIndex = self:getCurDialogueIndexByID(answerDef.Val)
    if self.t_CurInteractData.dialogues[self.t_CurInteractData.curDialogueIndex] then
      self:UpdateInteractFrame()
    else
      self:onClear()
    end
  elseif answerDef.FuncType == ANSWER_TASK then
    local taskDef = DefMgr:getNpcTaskDef(answerDef.Val)
    if taskDef and taskDef.UseInteract then
      local param = {
        taskid = answerDef.Val,
        plotid = self.t_CurInteractData.def.ID,
        type = 1
      }
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/commonButton"
      })
      SceneEditorUIInterface:OpenUI("NpcTask", "miniui/miniworld/NpcTalkSet", "NpcTaskAutoGen", param)
    else
      self:AcceptTask(answerDef.Val, self.t_CurInteractData.def.ID)
    end
  elseif answerDef.FuncType == ANSWER_COMPLETE_TASK then
    if self.t_CurInteractData.def.UseInteract then
      local param = {
        taskid = self.t_CurInteractData.def.ID,
        type = 2
      }
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/commonButton"
      })
      SceneEditorUIInterface:OpenUI("NpcTask", "miniui/miniworld/NpcTalkSet", "NpcTaskAutoGen", param)
    else
      self:CompleteTask(self.t_CurInteractData.def.ID)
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
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
end

function npcDialogueFrameCtrl:Reset()
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  self:NpcDialogueFrame_OnHide()
  GetInst("npcDialogue"):Reset()
end

function npcDialogueFrameCtrl:FGUIHandleEvent(eventName)
end

function npcDialogueFrameCtrl:RegisterUIEvents()
  local Dispatcher = GetInst("MiniUIEventDispatcher")
  Dispatcher:addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    self:CloseBtnClicked()
  end)
  Dispatcher:addEventListener(self.view.widgets.arrow, UIEventType_Click, function(obj, context)
    self:NpcDialogueFrameTextFrame_OnClick()
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.listView, "GList.itemRenderer", function(comp, idx, obj)
    self:UpdateItem(idx + 1, obj)
  end)
  Dispatcher:addEventListener(self.view.widgets.listView, UIEventType_ClickItem, function(obj, context)
    local index = self.view.widgets.listView:getSelectedIndex() + 1
    self:AnswerBtnClick(index)
  end)
end

function npcDialogueFrameCtrl:NpcDialogueFrame_StandReportEvent(cID, oID, event, eventTb)
  standReportEvent("1003", cID, oID, event, eventTb)
end

function npcDialogueFrameCtrl:CloseBtnClicked()
  self:NpcDialogueFrame_StandReportEvent("PLOT_INTERACT_POPUP", "Close", "click")
  local str = self.model:getString()
  if str == "HOMELAND_NPC_HACIENDA" then
    standReportEvent("623", "MINI_MY_HOMELAND_FARM_NPC_CHAT", "Close", "click")
  elseif str == "HOMELAND_NPC_RANCH" then
    standReportEvent("624", "MINI_MY_HOMELAND_RANCH_NPC_CHAT", "Close", "click")
  elseif str == "HOMELAND_NPC_COOK" then
    standReportEvent("625", "MINI_MY_HOMELAND_COOKING_NPC_CHAT", "Close", "click")
  elseif str == "HOMELAND_NPC_SMITH" then
    standReportEvent("632", "MINI_MY_HOMELAND_CRAFTMAN_NPC_CHAT", "Close", "click")
  end
  self:onClear()
end

function npcDialogueFrameCtrl:NpcDialogueFrameTextFrame_OnClick()
  local t_CurInteractData = self.t_CurInteractData
  if self.widgets.arrow:isVisible() and t_CurInteractData then
    t_CurInteractData.curDialogueIndex = t_CurInteractData.curDialogueIndex + 1
    if t_CurInteractData.dialogues[t_CurInteractData.curDialogueIndex] then
      self:UpdateInteractFrame()
    else
      self:onClear()
    end
  end
end

function npcDialogueFrameCtrl:CompleteTask(taskid)
  CurMainPlayer:completeTask(taskid)
  self:onClear()
end

function npcDialogueFrameCtrl:AcceptTask(taskid, plotid)
  CurMainPlayer:addTask(taskid, plotid)
  local def = DefMgr:getNpcTaskDef(taskid)
  if def then
    if def.ShowInNote then
      ShowGameTips(GetS(11205), 3)
    end
    self:UpdateCurInteractData(TASK_INTERACT, def, 0)
    self:UpdateInteractFrame()
  else
    self:onClear()
  end
end

function npcDialogueFrameCtrl:RegisterHomeLandNpcDialogueFunc()
  self:registeredNpcDialogueFunction("openFarmStore", OpenFarmStore)
  self:registeredNpcDialogueFunction("openProcessingManure", OpenProcessingManure)
  self:registeredNpcDialogueFunction("openExpandFarm", OpenExpandFarm)
  self:registeredNpcDialogueFunction("openRanchStore", OpenRanchStore)
  self:registeredNpcDialogueFunction("openExpandRanch", OpenExpandRanch)
  self:registeredNpcDialogueFunction("openProcessingFodder", OpenProcessingFodder)
  self:registeredNpcDialogueFunction("openCookStore", OpenCookStore)
  self:registeredNpcDialogueFunction("openCooking", OpenCooking)
  self:registeredNpcDialogueFunction("openMenuStore", OpenMenuStore)
  self:registeredNpcDialogueFunction("openMaking", OpenMaking)
  self:registeredNpcDialogueFunction("openMaterialStore", openMaterialStore)
  self:registeredNpcDialogueFunction("openDismantle", openDismantle)
  self:registeredNpcDialogueFunction("openGratiaFurniture", openGratiaFurniture)
end

function npcDialogueFrameCtrl:JoinOnlyInteract()
  if not CurMainPlayer then
    return
  end
  local t_InteractListData = self.t_InteractListData
  if t_InteractListData[1].InteractionType == PLOT_INTERACT then
    local type = TASK_INTERACT
    local taskId = 0
    local def
    def, taskId = CurMainPlayer:getTaskInfoByPlot(t_InteractListData[1].ID, taskId)
    def = def and DefMgr:getNpcTaskDef(taskId)
    if not def then
      def = DefMgr:getNpcPlotDef(t_InteractListData[1].ID)
      type = PLOT_INTERACT
    end
    if def then
      self:UpdateCurInteractData(type, def, 0)
      self:UpdateInteractFrame()
    end
  elseif t_InteractListData[1].InteractionType == TASK_INTERACT then
    local def = DefMgr:getNpcTaskDef(t_InteractListData[1].ID)
    if def then
      local state = CurMainPlayer:getTaskState(t_InteractListData[1].ID) == 1 and 2 or 1
      self:UpdateCurInteractData(TASK_INTERACT, def, state)
      self:UpdateInteractFrame()
    end
  elseif t_InteractListData[1] and t_InteractListData[1].InteractionType == DIRECT_INTERACT then
    local def = t_InteractListData[1].def
    if def then
      self:UpdateCurInteractData(DIRECT_INTERACT, def, 0)
      self:UpdateInteractFrame()
    end
  end
end

function npcDialogueFrameCtrl:UpdateInteractListFrame()
  local t_InteractListData = self.t_InteractListData
  self.view.widgets.listFrame:setVisible(true)
  self.view.widgets.title_down:setText("")
  if OpenedDialogueMob then
    local monsterDef = OpenedDialogueMob:getMonsterDef()
    if monsterDef then
      local text = self:ConvertDialogueStr(monsterDef.Dialogue)
      text = DefMgr:filterString(text)
      text = GenerateUBBStr(text)
      self.view.widgets.title_down:setText(text)
    end
  end
  self.view.widgets.arrow:setVisible(false)
  local num = #t_InteractListData
  local sizeCtrl = self.view.widgets.listFrame:getController("size")
  if sizeCtrl then
    local size = 4 < num and 4 or num
    sizeCtrl:setSelectedIndex(size - 1)
  end
  self.view.widgets.listView:setNumItems(num)
end

function npcDialogueFrameCtrl:UpdateInteractFrame()
  self.view.widgets.listFrame:setVisible(false)
  local t_CurInteractData = self.t_CurInteractData
  if not t_CurInteractData then
    return
  end
  self.view.widgets.listFrame:setVisible(true)
  local curIndex = t_CurInteractData.curDialogueIndex
  if t_CurInteractData.dialogues[curIndex] and t_CurInteractData.dialogues[curIndex].def then
    local text = self:ConvertDialogueStr(t_CurInteractData.dialogues[curIndex].def.Text)
    text = DefMgr:filterString(text)
    text = GenerateUBBStr(text)
    self.view.widgets.title_down:setText(text)
  else
    self.view.widgets.title_down:setText("")
  end
  if t_CurInteractData and t_CurInteractData.curDialogueIndex > 0 then
    self.view.widgets.arrow:setVisible(false)
    local text_tmp = ""
    if self.blockId == 594 and (curIndex == 2 or curIndex == 3) then
      text_tmp = self:StarStationConvertDialogueStr(t_CurInteractData.dialogues[curIndex].def.Text)
    else
      text_tmp = self:ConvertDialogueStr(t_CurInteractData.dialogues[curIndex].def.Text)
    end
    text_tmp = DefMgr:filterString(text_tmp)
    text_tmp = GenerateUBBStr(text_tmp)
    self.view.widgets.title_down:setText(text_tmp)
    if 0 < #t_CurInteractData.dialogues[curIndex].answers then
      local num = #t_CurInteractData.dialogues[curIndex].answers
      local sizeCtrl = self.view.widgets.listFrame:getController("size")
      if sizeCtrl then
        local size = 4 < num and 4 or num
        sizeCtrl:setSelectedIndex(size - 1)
      end
      self.view.widgets.listView:setNumItems(num)
    end
  else
    self.view.widgets.arrow:setVisible(true)
  end
end

function npcDialogueFrameCtrl:NpcDialogueFrame_OnShow()
  PlayMainFrameUIHide()
  self:NpcDialogueFrame_StandReportEvent("PLOT_INTERACT_POPUP", "-", "view")
  self:NpcDialogueFrame_StandReportEvent("PLOT_INTERACT_POPUP", "Close", "view")
  self:ShowNpcFrame(true)
end

function npcDialogueFrameCtrl:NpcDialogueFrame_OnHide()
  ShowMainFrame()
  CurMainPlayer:closePlotDialogue()
  self:ShowNpcFrame(false)
end

function npcDialogueFrameCtrl:ShowNpcFrame(bShow)
  if CurWorld and CurWorld:getActorMgr() and OpenedDialogueHomeNpc and CurWorld:getActorMgr():isActorExist(OpenedDialogueHomeNpc) and OpenedDialogueHomeNpc.getDefID and OpenedDialogueHomeNpc:getDefID() == self.blockId and OpenedDialogueHomeNpc.setShowNpcFrame then
    OpenedDialogueHomeNpc:setShowNpcFrame(bShow)
    if not bShow then
      OpenedDialogueHomeNpc = nil
    end
  end
end

function npcDialogueFrameCtrl:NpcDialogueSetString(str)
  self.model:setString(str)
end

function npcDialogueFrameCtrl:UpdateItem(i, obj)
  if self.t_CurInteractData then
    local curIndex = self.t_CurInteractData.curDialogueIndex
    local t = self.t_CurInteractData.dialogues[curIndex].answers[i]
    local text = ""
    if self.blockId == 594 and curIndex == 2 and i == 1 then
      text = self:StarStationConvertDialogueStr(t.Text)
    else
      text = self:ConvertDialogueStr(t.Text)
    end
    text = DefMgr:filterString(text)
    obj:setTitle(text)
    local iconCtrl = obj:getController("icon")
    if iconCtrl then
      iconCtrl:setSelectedIndex(0)
    end
  else
    local iconCtrl = obj:getController("icon")
    if iconCtrl then
      iconCtrl:setSelectedIndex(1)
    end
    local t_InteractListData = self.t_InteractListData
    if t_InteractListData[i].InteractionType == PLOT_INTERACT then
      local taskId = 0
      local def = CurMainPlayer:getTaskInfoByPlot(t_InteractListData[i].ID, taskId)
      if def then
        obj:setIcon("ui/mobile/texture0/operate/npchat_icon_juqing_d.png")
      else
        obj:setIcon("ui/mobile/texture0/operate/npchat_icon_juqing.png")
      end
      local plotDef = DefMgr:getNpcPlotDef(t_InteractListData[i].ID)
      if plotDef then
        local text = self:ConvertDialogueStr(plotDef.Name)
        obj:setTitle(text)
      end
    elseif t_InteractListData[i].InteractionType == TASK_INTERACT then
      local def = CurMainPlayer:getTaskInfo(t_InteractListData[i].ID)
      if def and def.state == TASK_CAN_COMPLETE then
        obj:setIcon("ui/mobile/texture0/operate/npchat_icon_jrw.png")
      else
        obj:setIcon("ui/mobile/texture0/operate/npchat_icon_jrw_d.png")
      end
      local taskDef = DefMgr:getNpcTaskDef(t_InteractListData[i].ID)
      if taskDef then
        local text = self:ConvertDialogueStr(taskDef.Name)
        text = DefMgr:filterString(text)
        obj:setTitle(text)
      end
    elseif t_InteractListData[i].InteractionType == STORE_INTERACT then
      local def = DefMgr:getNpcShopDef(t_InteractListData[i].ID)
      obj:setTitle(def.sShopName)
      obj:setIcon("ui/mobile/texture0/operate/npcshop_icon.png")
    elseif t_InteractListData[i].InteractionType == DSTORE_INTERACT then
      local nickname
      if IsRoomClient() then
        if g_ScreenshotShareRoomDesc and g_ScreenshotShareRoomDesc.realNickName then
          nickname = g_ScreenshotShareRoomDesc.realNickName
        else
          local map = GetMapInfoFromCache and GetMapInfoFromCache(G_GetFromMapid()) or mapservice.mapInfoCache[G_GetFromMapid()]
          if map then
            nickname = map.author_name
          else
            nickname = nil
          end
        end
      else
        nickname = AccountManager:getCurWorldDesc().realNickName
      end
      nickname = nickname or GetS(23001)
      obj:setTitle(GetS(21658, nickname))
      obj:setIcon("ui/mobile/texture2/minilobby/icon_shop_hall.png")
      self:NpcDialogueFrame_StandReportEvent("PLOT_INTERACT_POPUP", "DevShopOption", "view")
    elseif t_InteractListData[i].InteractionType == DIRECT_INTERACT then
      local plotDef = t_InteractListData[i].def
      if plotDef then
        local text = self:ConvertDialogueStr(plotDef.Name)
        obj:setTitle(text)
      end
    else
      obj:setIcon("ui/mobile/texture0/operate/icon_track.png")
      obj:setTitle(GetS(8041))
      self:NpcDialogueFrame_StandReportEvent("PLOT_INTERACT_POPUP", "LeaveOption", "view")
    end
  end
end
