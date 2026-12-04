local MiniUIRiddlesMain = Class("MiniUIRiddlesMain", ClassList.MiniUICommonNodeClass)

function MiniUIRiddlesMain:init(param)
  self.param = param
  self.objId = param.objId
  local guessID = g_F3897Data[self.objId].guessID
  self:SetRiddles(guessID)
  hideOtherUI()
  self.is_answer_riddle = 0
  self.is_reward = false
  local _trans = self.view.rootNode:getTransition("effect_in")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play")
  self:RegisterScheduler()
end

function MiniUIRiddlesMain:onLoad()
  if not self.rootNode then
    return
  end
  self.view = ClassList.MiniUIRiddlesMainView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIRiddlesMain:onShow()
  self:setOperateUI(true)
end

function MiniUIRiddlesMain:onHide()
  self:setOperateUI(false)
  self:CloseSend2host()
  GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  showOtherUI()
end

function MiniUIRiddlesMain:onRemove()
  self:setOperateUI(false)
  self:CloseSend2host()
  GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  showOtherUI()
end

function MiniUIRiddlesMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIRiddlesMain")
  end)
  self.answer_btn_one_Key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_answer0, UIEventType_Click, function(obj, context)
    local actor = CurWorld:getActorMgr():findActorByWID(self.objId)
    self:setButtonClick()
    if self.right_answer == 0 then
      self.view.selectController0:setSelectedIndex(0)
      self.view.selectController1:setSelectedIndex(5)
      self.view.selectController2:setSelectedIndex(5)
      self:correctAnswer(self.view.btn_answer0, actor, 0)
    elseif self.right_answer == 1 then
      self.view.selectController0:setSelectedIndex(1)
      self.view.selectController1:setSelectedIndex(4)
      self.view.selectController2:setSelectedIndex(5)
      self:incorrectAnswer(self.view.btn_answer0, actor, 0)
    else
      self:incorrectAnswer(self.view.btn_answer0, actor, 0)
      self.view.selectController0:setSelectedIndex(1)
      self.view.selectController2:setSelectedIndex(4)
      self.view.selectController1:setSelectedIndex(5)
    end
    showOtherUI()
    GetMusicManager():PlaySound2D("sounds/ent/3897/disappear.ogg", 1)
  end)
  self.answer_btn_two_Key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_answer1, UIEventType_Click, function(obj, context)
    local actor = CurWorld:getActorMgr():findActorByWID(self.objId)
    self:setButtonClick()
    if self.right_answer == 1 then
      self:correctAnswer(self.view.btn_answer1, actor, 1)
      self.view.selectController1:setSelectedIndex(0)
      self.view.selectController0:setSelectedIndex(5)
      self.view.selectController2:setSelectedIndex(5)
    elseif self.right_answer == 0 then
      self.view.selectController0:setSelectedIndex(4)
      self.view.selectController1:setSelectedIndex(1)
      self.view.selectController2:setSelectedIndex(5)
      self:incorrectAnswer(self.view.btn_answer1, actor, 1)
    else
      self.view.selectController0:setSelectedIndex(1)
      self.view.selectController1:setSelectedIndex(5)
      self.view.selectController2:setSelectedIndex(4)
      self:incorrectAnswer(self.view.btn_answer1, actor, 1)
    end
    showOtherUI()
    GetMusicManager():PlaySound2D("sounds/ent/3897/disappear.ogg", 1)
  end)
  self.answer_btn_three_Key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_answer2, UIEventType_Click, function(obj, context)
    local actor = CurWorld:getActorMgr():findActorByWID(self.objId)
    self:setButtonClick()
    if self.right_answer == 2 then
      self:correctAnswer(self.view.btn_answer2, actor, 2)
      self.view.selectController2:setSelectedIndex(0)
      self.view.selectController1:setSelectedIndex(5)
      self.view.selectController0:setSelectedIndex(5)
    elseif self.right_answer == 0 then
      self.view.selectController0:setSelectedIndex(4)
      self.view.selectController2:setSelectedIndex(1)
      self.view.selectController1:setSelectedIndex(5)
      self:incorrectAnswer(self.view.btn_answer2, actor, 2)
    else
      self.view.selectController0:setSelectedIndex(5)
      self.view.selectController2:setSelectedIndex(1)
      self.view.selectController1:setSelectedIndex(4)
      self:incorrectAnswer(self.view.btn_answer2, actor, 2)
    end
    showOtherUI()
    GetMusicManager():PlaySound2D("sounds/ent/3897/disappear.ogg", 1)
  end)
end

function MiniUIRiddlesMain:incorrectAnswer(btn_answer, actor, answer)
  GetMusicManager():PlaySound2D("sounds/ui/button/buttonWronganswer.ogg", 1)
  actor:playAnimById(100810)
  local _btneffect = btn_answer:getTransition("error")
  GetInst("MiniUIComponents"):run(_btneffect, "Transition.play")
  self.is_answer_riddle = 2
  threadpool:delay(2, function()
    local _trans = self.rootNode:getTransition("effect_out")
    GetInst("MiniUIComponents"):run(_trans, "Transition.play")
    GetInst("MiniUIManager"):CloseUI("MiniUIRiddlesMain")
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    ShowGameTips(GetS(86017))
  end)
  local actor = CurWorld:getActorMgr():findActorByWID(self.objId)
  RiddleBird_PlayerAnswer(CurMainPlayer, actor, answer)
end

function MiniUIRiddlesMain:correctAnswer(btn_answer, actor, answer)
  self.view.ribbon:setVisible(true)
  GetMusicManager():PlaySound2D("sounds/ui/button/buttonCorrectanswer.ogg", 1)
  actor:playAnimById(100809)
  threadpool:delay(2, function()
    local _trans = self.rootNode:getTransition("effect_out")
    GetInst("MiniUIComponents"):run(_trans, "Transition.play")
    GetInst("MiniUIManager"):CloseUI("MiniUIRiddlesMain")
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end)
  ShowGameTips(GetS(86015))
  self.is_answer_riddle = 1
  local actor = CurWorld:getActorMgr():findActorByWID(self.objId)
  RiddleBird_PlayerAnswer(CurMainPlayer, actor, answer)
end

function MiniUIRiddlesMain:setButtonClick()
  self.view.btn_answer0:setTouchable(false)
  self.view.btn_answer1:setTouchable(false)
  self.view.btn_answer2:setTouchable(false)
end

function MiniUIRiddlesMain:SetRiddles(guessID)
  local config = FesivialActivity:GetMidAutumnConfig().riddles
  print("\231\129\175\232\176\156\233\184\159config ", config)
  local riddleData = config[guessID]
  local riddleText = riddleData.quest
  local answer0Text = riddleData.choice0
  local answer1Text = riddleData.choice1
  local answer2Text = riddleData.choice2
  self.right_answer = riddleData.rightAnswer
  self.view.riddle_text:setText(riddleText)
  self.view.btn_answer0_text:setText(answer0Text)
  self.view.btn_answer1_text:setText(answer1Text)
  self.view.btn_answer2_text:setText(answer2Text)
end

function MiniUIRiddlesMain:RegisterScheduler()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    if not CurWorld then
      return
    end
    local actor = CurWorld:getActorMgr():findActorByWID(self.objId)
    if not actor then
      GetInst("MiniUIManager"):CloseUI("MiniUIRiddlesMain")
      return
    end
  end, 2, 100000000, 0, false)
end

function MiniUIRiddlesMain:CloseSend2host()
  FestivalMgr:playerCloseUI(CurMainPlayer, "MiniUIRiddlesMain", JSON:encode({
    objId = self.objId
  }))
  PlayerCloseUI(CurMainPlayer, "MiniUIRiddlesMain", JSON:encode({
    objId = self.objId
  }))
end
