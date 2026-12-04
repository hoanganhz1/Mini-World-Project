local TimeLimitAddUpRechargeCtrl = Class("TimeLimitAddUpRechargeCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function TimeLimitAddUpRechargeCtrl:Create(param)
  return ClassList.TimeLimitAddUpRechargeCtrl.new(param)
end

function TimeLimitAddUpRechargeCtrl:Init(param)
  self.NewMapCommonControl = GetInst("NewMapCommonControl")
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
end

function TimeLimitAddUpRechargeCtrl:Start()
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeCtrl:Start", self.model.define ~= nil)
  self.model = self.model
  self.view = self.view
  self.rootNode = self.view.root
  local param = self.model:GetIncomingParam()
  self.model:Start()
  self.view:Start(param.index)
  self.define = self.model.define
  self.settingConfigTabDataList = {}
  self.rootNode:SetFrameStrata(FS_HIGH)
  self.rootNode:SetFrameLevel(1)
end

function TimeLimitAddUpRechargeCtrl:OnUpdate(dt)
  if self.view.componentList then
    for key, component in pairs(self.view.componentList) do
      if component.OnUpdate then
        component:OnUpdate(dt)
      end
    end
  end
  self.view:UpdateArrowBtn()
end

function TimeLimitAddUpRechargeCtrl:StopBaseUpdate()
  if self.baseUpdate then
    GetInst("MiniUIScheduler"):unreg(self.baseUpdate)
  end
end

function TimeLimitAddUpRechargeCtrl:onRemove()
  self.view:ChildOnremove()
  self:StopBaseUpdate()
end

function TimeLimitAddUpRechargeCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local activityCfg = param.activityCfg
  local index = param.index
  local itemConfig = activityCfg.itemConfig
  self.model:SetTaskConfig(itemConfig)
  self.view:Refresh(self.model)
  local targetItem = self.model:GetTaskTargetItemID()
  self.view:SetTaskTargetItem(targetItem)
  local meta = self.model:GetProgressGranularity(activityCfg)
  self.view:SetProgressGranularity(meta)
  local maxProgress = self.model:GetProgressMax()
  local curProgress = self.model:GetTaskProgress()
  self.view:SetProgressValue(curProgress, 0, maxProgress)
  local giftData = self.model:GiftListData()
  self.view:addAllProgressGift(giftData)
  local alreadyRecharge = curProgress
  self.view:SetAddupChargeValue(alreadyRecharge)
  local remain = self.model:getRemainChargeNum(alreadyRecharge)
  self.view:SetRemainChargeValue(remain)
  if remain <= 0 then
    self.view:SetIsUnlockAll(true)
  else
    self.view:SetIsUnlockAll(false)
  end
  self:UpdateMainButtonStatus()
  local adAmount = self.model:GetAdImageAmount()
  self.view:SetADImageNum(adAmount)
  local conditionTypeId = self.model:GetTaskGroupMainTargetID()
  if conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew or conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew1 then
    self.view:UpdateTargetString(1)
  elseif conditionTypeId == UserTaskReportType.UserTaskReportType_CostCoin then
    self.view:UpdateTargetString(2)
  else
    self.view:UpdateTargetString(3)
  end
  local taskIds = self.ActivityTimeLimitRechargeManager:CheckWhichTaskIsCompletedByTaskCfg(itemConfig)
  if taskIds[1] then
    if 0 < taskIds[1] then
      DebugRechargeActivityPrint("Refresh try to auto scroll, taskIds[1]:", taskIds[1])
      self.view:ClickAdImageAutoScollToItem(taskIds[1])
    end
  else
    local taskReceivedIds = self.ActivityTimeLimitRechargeManager:GetWhichTaskIsFitByTaskCfgAndStatus(itemConfig, TaskStatueTreasureEnum.TaskReceived)
    if taskReceivedIds[1] and 0 < taskReceivedIds[1] then
      DebugRechargeActivityPrint("Refresh try to auto scroll, taskReceivedIds[1]:", taskReceivedIds[1])
      self.view:ClickAdImageAutoScollToItem(taskReceivedIds[1])
    end
  end
end

function TimeLimitAddUpRechargeCtrl:RelationDisplayArea(displayArea)
  self.view:RelationDisplayArea(displayArea)
end

function TimeLimitAddUpRechargeCtrl:onLeftButtonClick(obj, context)
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeCtrl:onLeftButtonClick")
end

function TimeLimitAddUpRechargeCtrl:onRightButtonClick(obj, context)
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeCtrl:onRightButtonClick")
end

function TimeLimitAddUpRechargeCtrl:onMainButtonClick(obj, context)
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeCtrl:onMainButtonClick")
  if not self.model.CommonModel:checkActivityOK() then
    ShowGameTips(GetS(55464))
    return
  end
  local taskStatus = self.model:GetTaskGroupStatus()
  local button_state = gb_EnumActivityRecharge.Report.Button_state.Error
  if taskStatus == TaskStatueTreasureEnum.TaskCompleted then
    button_state = gb_EnumActivityRecharge.Report.Button_state.GetAward
    self:GetAllTaskGift()
  elseif taskStatus == TaskStatueTreasureEnum.TaskReceived then
    button_state = gb_EnumActivityRecharge.Report.Button_state.DoTask
    local param = self.model:GetIncomingParam()
    local activityCfg = param.activityCfg
    local buttonCode, buttonUrl = self.ActivityTimeLimitRechargeManager:GetButtonCodeByActivityCfg(activityCfg)
    if tonumber(buttonCode) then
      self.ActivityTimeLimitRechargeManager:JumpToUIAndCloseActivityPanel(buttonCode, buttonUrl)
    else
      local conditionTypeId = self.model:GetTaskGroupMainTargetID()
      if conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew or conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew1 then
        local maxNeed = self.model.CommonModel:GetMaxNeedQuantity() or 0
        if 1 < maxNeed then
          self.ActivityTimeLimitRechargeManager:GoToRecharge()
        else
          self.ActivityTimeLimitRechargeManager:GoToRechargeMinimunCoin()
        end
      elseif conditionTypeId == UserTaskReportType.UserTaskReportType_CostCoin then
        self.ActivityTimeLimitRechargeManager:GoToShop()
      else
        DebugRechargeActivityPrint("error, \228\187\187\229\138\161\231\155\174\230\160\135\233\148\153\232\175\175 conditionTypeId", conditionTypeId, " buttonCode:", buttonCode)
      end
    end
  elseif taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
  end
  local activityID = self.model:GetActivityID()
  local index = self.model:GetIndexInPanel()
  standReportEvent(93, "ROADMAP_PAGE", "ToFinishOrGetAll", "click", {
    act_id = activityID,
    slot = index,
    extra_id = self.model:GetTaskString(),
    extra_id_type = "mission",
    button_state = button_state
  })
end

function TimeLimitAddUpRechargeCtrl:GetAllTaskGift()
  local cfg = self.model:GetTaskConfig()
  local taskIds = self.ActivityTimeLimitRechargeManager:CheckWhichTaskIsCompletedByTaskCfg(cfg)
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeCtrl:GetAllTaskGift taskIds = ", unpack(taskIds))
  self.ActivityTimeLimitRechargeManager:GetAllAwardByTaskID(taskIds)
end

function TimeLimitAddUpRechargeCtrl:RefreshADImageItem(comp, index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  itemObj:setCustomData(index)
  local itemData = {
    imgPath = "ui/mobile/texture2/bigtex/img_noroom.png"
  }
  local param = self.model:GetIncomingParam()
  local activityCfg = param.activityCfg
  local langcfg = GetInst("ActivityTimeLimitRechargeManager"):GetLangConfigFromList(activityCfg.basicConfig.langConfig)
  local adImageUrl = langcfg.pics[index]
  self:UpdateAdImage(index, itemObj, adImageUrl)
end

local emptyPath = "ui/mobile/texture2/bigtex/img_noroom.png"

function TimeLimitAddUpRechargeCtrl:UpdateAdImage(index, itemObj, adImageUrl)
  if type(adImageUrl) == "table" then
    adImageUrl = adImageUrl.img
  end
  if type(adImageUrl) == "string" and not string.find(adImageUrl, "/.png") then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(adImageUrl)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    local gName = ns_advert.func.trimUrlFile(adImageUrl)
    DownloadThumbnail({adImageUrl}, thumbnail_, nil, nil, nil, {}, function(retCode, imgPath, callbackData)
      if retCode == 0 then
        self.view:UpdateADImageItem(index, itemObj, {imgPath = imgPath})
      else
        self.view:UpdateADImageItem(index, itemObj, {imgPath = emptyPath})
      end
    end)
  else
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeCtrl:UpdateAdImage adImageUrl format error :", adImageUrl)
  end
end

function TimeLimitAddUpRechargeCtrl:OnAdCellClick(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = itemNode:getCustomData() or 0
  DebugRechargeActivityPrint("OnAdCellClick itemNode:getCustomData()", itemNode:getCustomData())
  local param = self.model:GetIncomingParam()
  local activityCfg = param.activityCfg
  local langcfg = GetInst("ActivityTimeLimitRechargeManager"):GetLangConfigFromList(activityCfg.basicConfig.langConfig)
  local adImageData = langcfg.pics[idx]
  local linkIndexCode = adImageData.index
  if linkIndexCode and 0 < linkIndexCode then
    DebugRechargeActivityPrint("OnAdCellClick try to auto scroll, linkIndexCode:", linkIndexCode)
    self.view:ClickAdImageAutoScollToItem(linkIndexCode)
  else
    DebugRechargeActivityPrint("OnAdCellClick no need auto scroll, linkIndexCode:", linkIndexCode)
  end
end

function TimeLimitAddUpRechargeCtrl:UpdateMainButtonStatus()
  local conditionTypeId = self.model:GetTaskGroupMainTargetID()
  local taskStatus = self.model:GetTaskGroupStatus()
  self.view:ShowMainButton(true)
  self.view:ShowButtonEffect(false)
  if taskStatus == TaskStatueTreasureEnum.TaskCompleted then
    self.view:SetMainButtonText(GetS(70419))
    self.view:ShowButtonEffect(true)
  elseif taskStatus == TaskStatueTreasureEnum.TaskReceived then
    if conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew or conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew1 then
      self.view:SetMainButtonText(GetS(55471))
    elseif conditionTypeId == UserTaskReportType.UserTaskReportType_CostCoin then
      self.view:SetMainButtonText(GetS(55472))
    else
      local param = self.model:GetIncomingParam()
      local activityCfg = param.activityCfg
      local langcfg = self.ActivityTimeLimitRechargeManager:GetLangConfigFromList(activityCfg.basicConfig.langConfig)
      self.view:SetMainButtonText(langcfg.buttonName)
      local buttonCode = self.ActivityTimeLimitRechargeManager:GetButtonCodeByActivityCfg(activityCfg)
      if tonumber(buttonCode) then
      else
        DebugRechargeActivityPrint("error, \228\187\187\229\138\161\231\155\174\230\160\135\233\148\153\232\175\175 conditionTypeId", conditionTypeId, " buttonCode:", buttonCode)
      end
    end
  elseif taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
    self.view:ShowMainButton(false)
  end
end
