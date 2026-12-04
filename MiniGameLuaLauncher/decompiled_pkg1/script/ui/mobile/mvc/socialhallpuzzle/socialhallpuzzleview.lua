local SocialHallPuzzleView = Class("SocialHallPuzzleView", ClassList.UIBaseView)

function SocialHallPuzzleView:Create(param)
  return ClassList[self.className].new(param)
end

function SocialHallPuzzleView:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function SocialHallPuzzleView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.txt_time = self.root:getChild("txt_time")
  widgets.txt_process = self.root:getChild("txt_process")
  widgets.list_puzzle = self.root:getChild("list_puzzle")
  widgets.progressBar_task = self.root:getChild("progressBar_task")
  widgets.list_fragment_reward = self.root:getChild("list_fragment_reward")
  widgets.btn_gift = self.root:getChild("btn_gift")
  widgets.btn_close = self.root:getChild("btn_close")
  widgets.list_mission = self.root:getChild("list_mission")
  widgets.btn_get_all = self.root:getChild("btn_get_all")
  widgets.btn_get_all_txt = widgets.btn_get_all:getChild("title")
  widgets.btn_questionmark = self.root:getChild("btn_questionmark")
  widgets.tipBg = self.root:getChild("tipBg")
  widgets.tipContent = self.root:getChild("tipContent")
  widgets.txt_tip = self.root:getChild("txt_tip"):getChild("txt")
  widgets.comp_tip = self.root:getChild("txt_tip")
  widgets.txt_title = self.root:getChild("txt_title")
  widgets.trans = self.root:getTransition("t0")
  widgets.puzzleAni = self.root:getChild("n52")
end

function SocialHallPuzzleView:SetTipeShow(isShow)
  self.widgets.tipBg:setVisible(isShow)
  self.widgets.tipContent:setVisible(isShow)
  self.widgets.txt_tip:setVisible(isShow)
  self.widgets.txt_title:setVisible(isShow)
  self.widgets.txt_title:setText(GetS(101309))
  local retStr = string.gsub(GetS(55626), "\\n", "\n")
  self.widgets.txt_tip:setText(retStr)
  self.widgets.comp_tip:setTouchable(isShow)
end

function SocialHallPuzzleView:OnShow()
  self.widgets.puzzleAni:setVisible(false)
end

function SocialHallPuzzleView:PuzzleItemRender(item, index)
  local transtion = item:getTransition("t2")
  if transtion:isPlaying() then
    return
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local csvCfg = ctrl:GetPuzzleCfg(index)
  local miniUIManager = GetInst("MiniUIManager")
  local fragmentNum = ctrl:GetFragmentNum(csvCfg.ID)
  if miniUIManager:IsShown("SocialHallRewardAutoGen") then
    fragmentNum = ctrl:GetOldFragmentNum(csvCfg.ID)
  end
  local puzzleImg = item:getChild("puzzleImg")
  local puzzleImgEffect = item:getChild("puzzleImgEffect")
  local url = 0 < fragmentNum and csvCfg.ImgUrl or csvCfg.GreyImgUrl
  local md5 = 0 < fragmentNum and csvCfg.ImgMd5 or csvCfg.GreyMd5
  self:SetPuzzImg(url, puzzleImg, md5)
  puzzleImgEffect:setVisible(false)
end

function SocialHallPuzzleView:SetPuzzImg(url, imgItem, md5)
  local url_list = {url}
  local cache_file_path = mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(url)
  LoadDownloadThumbnail(url_list, cache_file_path, imgItem, md5)
end

function SocialHallPuzzleView:PlayGetFragmentAnimation(item, index, _isEnd)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local csvCfg = ctrl:GetPuzzleCfg(index)
  local puzzleImg = item:getChild("puzzleImg")
  local greyUrl = csvCfg.GreyImgUrl
  local greyMd5 = csvCfg.GreyMd5
  local md5 = csvCfg.ImgMd5
  local url = csvCfg.ImgUrl
  self:SetPuzzImg(greyUrl, puzzleImg, greyMd5)
  local puzzleImgEffect = item:getChild("puzzleImgEffect")
  puzzleImgEffect:setURL(csvCfg.ImgUrl)
  puzzleImgEffect:setVisible(true)
  self:SetPuzzImg(url, puzzleImgEffect, md5)
  local transtion = item:getTransition("t2")
  local isEnd = _isEnd
  GetInst("MiniUIComponents"):run(transtion, "Transition.play", function()
    print("paly transform to end ")
    if not tolua.isnull(puzzleImgEffect) and not tolua.isnull(puzzleImg) then
      puzzleImgEffect:setVisible(false)
      self:SetPuzzImg(url, puzzleImg, md5)
      if isEnd then
        local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
        ctrl:CheckPuzzleComplete()
      end
    end
  end)
end

function SocialHallPuzzleView:CheckAllTansComplete()
  for key, transtion in pairs(self.playIngTrans) do
    if transtion:isPlaying() then
      return false
    end
  end
  return true
end

function SocialHallPuzzleView:RefreshFragmentProcess()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local csvCfg = SocialHallPuzzleLoader:GetData()
  local completeNum = ctrl:GetFragmentProcess()
  self.widgets.progressBar_task:setMax(#csvCfg)
  self.widgets.progressBar_task:setMin(0)
  self.widgets.progressBar_task:setValue(completeNum)
end

function SocialHallPuzzleView:RefreshBigReward()
  local uiCtrl = self.widgets.btn_gift:getController("c1")
  local canReceiveCtrl = self.widgets.btn_gift:getController("c2")
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local fragmentTask = ctrl:GetFragmentTask()
  local bigRewardTask = fragmentTask[#fragmentTask]
  local taskStatus = TaskApi:GetTasksStatus(bigRewardTask.task_id, SocialHallActivityManager.taskStatus)
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskRewardReceived then
    uiCtrl:setSelectedIndex(0)
  else
    uiCtrl:setSelectedIndex(1)
  end
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskCompleted then
    canReceiveCtrl:setSelectedIndex(1)
  else
    canReceiveCtrl:setSelectedIndex(0)
  end
  print("SocialHallPuzzleView:RefreshBigReward complete")
end

function SocialHallPuzzleView:RefreshReceiveAllBtn()
  local gray = true
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local taskCfgs = ctrl:GetShowTaskInfo()
  for _, cfg in ipairs(taskCfgs) do
    local taskStatus = TaskApi:GetTasksStatus(cfg.task_id, SocialHallActivityManager.taskStatus)
    if taskStatus.task_status == TaskStatueTreasureEnum.TaskCompleted then
      gray = false
      break
    end
  end
  self.widgets.btn_get_all:setGrayed(gray)
  self.widgets.btn_get_all_txt:setGrayed(gray)
end

function SocialHallPuzzleView:FragmentRewardItemRender(item, index)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local taskCfg = ctrl:GetFragmentTask()[index]
  local taskStatus = TaskApi:GetTasksStatus(taskCfg.task_id, SocialHallActivityManager.taskStatus)
  local limitNum = TaskApi:GetTaskConditionLimit(taskCfg) or 0
  local giftInfo = taskCfg.gifts[1]
  local id = giftInfo.id
  local txt_num = item:getChild("txt_num")
  local img = item:getChild("loader")
  local txt_can_receive = item:getChild("txt_can_receive")
  local itemCtrl = item:getController("\229\143\175\233\162\134\229\143\150")
  txt_can_receive:setText(GetS(90011))
  txt_num:setText(tonumber(limitNum))
  local itemDef = DefMgr:getItemDef(id)
  if itemDef.ShowType == 6 or itemDef.ShowType == 7 then
    if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, img, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
      img:setURL(path)
    else
      img:setURL("ui/gunicons/weapon_default.png")
    end
  else
    img:setTexture(MiniuiGetItemIconTexture(giftInfo.id))
  end
  local isGray = false
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskCompleted then
    itemCtrl:setSelectedIndex(1)
  else
    itemCtrl:setSelectedIndex(0)
  end
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskRewardReceived then
    isGray = true
  end
  img:setGrayed(isGray)
end

function SocialHallPuzzleView:SetFragmentTip(typeNum, repeatNum, allNum)
  local process = string.format(GetS(55620), typeNum, allNum, repeatNum)
  self.widgets.txt_process:setText(process)
end

function SocialHallPuzzleView:SetTimeRange(startTime, endTime)
  self.widgets.txt_time:setText(string.format(GetS(55624), startTime, endTime))
end

function SocialHallPuzzleView:TaskItemRender(item, idx)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local taskCfg = ctrl:GetShowTaskInfo()[idx]
  local taskStatus = TaskApi:GetTasksStatus(taskCfg.task_id, SocialHallActivityManager.taskStatus)
  local txt_title = item:getChild("txt_title")
  local txt_progress = item:getChild("txt_progress")
  local btn_action = item:getChild("btn_action")
  local btnCtrl = btn_action:getController("c1")
  txt_title:setText(taskCfg.task_title)
  local limit = TaskApi:GetTaskConditionLimit(taskCfg)
  local currentProcess = TaskApi:GetTaskProcess(taskStatus)
  local progressStr = string.format("%s/%s", currentProcess, limit)
  if tonumber(limit) == 0 then
    txt_progress:setVisible(false)
  else
    txt_progress:setVisible(true)
    txt_progress:setText(progressStr)
  end
  local btnCtrlIndex = 0
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskReceived then
    btnCtrlIndex = 0
  end
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskCompleted then
    btnCtrlIndex = 1
  end
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskRewardReceived then
    btnCtrlIndex = 2
  end
  btnCtrl:setSelectedIndex(btnCtrlIndex)
  local list_reward = item:getChild("list_reward")
  local dataIdx = list_reward:getCustomData()
  if tonumber(dataIdx) == nil then
    MiniLog("not list_reward:getCustomData() add listener")
    local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
    local MiniUIComponents = GetInst("MiniUIComponents")
    MiniUIComponents:setCallbackWithCaller(list_reward, "GList.itemRenderer", self.RenderRewardItem, self)
    MiniUIEventDispatcher:addEventListenerWithCaller(list_reward, UIEventType_ClickItem, self.RewardItemClick, self)
    MiniUIEventDispatcher:addEventListenerWithCaller(btn_action, UIEventType_Click, self.OnTaskActionClick, self)
  end
  list_reward:setCustomData(idx)
  btn_action:setCustomData(idx)
  list_reward:setNumItems(#taskCfg.gifts)
end

function SocialHallPuzzleView:RenderRewardItem(comp, idx, obj)
  MiniLog("SocialHallPuzzleView RenderRewardItem Invoke")
  local item = tolua.cast(obj, "miniui.GComponent")
  local itemIndex = idx + 1
  local idx = item:getParent():getCustomData()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local taskCfg = ctrl:GetShowTaskInfo()[idx]
  local giftInfo = taskCfg.gifts[itemIndex]
  local img = item:getChild("img")
  local txt = item:getChild("txt")
  local itemDef = DefMgr:getItemDef(giftInfo.id)
  if giftInfo.type == 4 then
    img:setTexture(MiniuiGetItemIconTexture(525065))
  elseif itemDef.ShowType == 6 or itemDef.ShowType == 7 then
    if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, img, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
      img:setURL(path)
    else
      img:setURL("ui/gunicons/weapon_default.png")
    end
  else
    img:setTexture(MiniuiGetItemIconTexture(giftInfo.id))
  end
  txt:setText("x" .. giftInfo.num)
end

function SocialHallPuzzleView:OnTaskActionClick(obj, context)
  local item = tolua.cast(context:getSender(), "miniui.GObject")
  local idx = item:getCustomData()
  MiniLog("SocialHallPuzzleView idx is", idx)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHallPuzzle")
  local taskCfg = ctrl:GetShowTaskInfo()[idx]
  local taskStatus = TaskApi:GetTasksStatus(taskCfg.task_id, SocialHallActivityManager.taskStatus)
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskReceived then
    global_jump_ui(77)
  end
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskCompleted then
    taskService:CreateTaskSendMsg(TaskType.socialevent)
    taskService:SetReceiveGift(taskCfg.task_id)
    taskService:SendTaskMsg()
  end
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskRewardReceived then
    ShowGameTips(GetS(42306))
  end
end

function SocialHallPuzzleView:RewardItemClick()
end

function SocialHallPuzzleView:SetRewardNum()
end

function SocialHallPuzzleView:ShowRewardInfo(itemCfg)
end

function SocialHallPuzzleView:OnStart()
end

function SocialHallPuzzleView:OnRemove()
end
