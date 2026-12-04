local activityRechargeRewardCtrl = Class("activityRechargeRewardCtrl", ClassList.UIBaseCtrl)

function activityRechargeRewardCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function activityRechargeRewardCtrl:Init(param)
  self.super.Init(self, param)
end

function activityRechargeRewardCtrl:Start()
  self.rootNode = self.view.root
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  if GetInst("MiniUIManager"):IsShown("ActivityTimeLimitRecharge") then
    local contents = GetInst("MiniUIManager"):GetCtrl("ActivityTimeLimitRecharge").view.widgets.contentArea
    local childs = contents:getChildren()
    local maxFrameLevel = 0
    for i, v in ipairs(childs) do
      local frameLevel = v:GetFrameLevel() or 0
      maxFrameLevel = math.max(frameLevel, maxFrameLevel)
    end
    self.rootNode:SetFrameStrata(FS_HIGH)
    self.rootNode:SetFrameLevel(maxFrameLevel + 1)
  else
    self.rootNode:SetFrameStrata(FS_HIGH)
    self.rootNode:SetFrameLevel(2)
  end
  self.rootNode:setOpaque(false)
end

function activityRechargeRewardCtrl:OnShow()
  local viewType = self.model:GetViewType()
  self.taskId = self.model:GetOpenTaskId()
  self.viewType = viewType
  if viewType == ActivityRechargeViewType.tipView then
    self.view:SetTipView()
  end
  if viewType == ActivityRechargeViewType.rewardView then
    self.view:SetReceiveView()
  end
  MiniLog("set reward info ", table2json(self.model:GetRewardInfo()))
  self.view:SetRewardNum(#self.model:GetRewardInfo())
end

function activityRechargeRewardCtrl:onRemove()
  self.view:OnRemove()
end

function activityRechargeRewardCtrl:Reset()
  self.super.Reset(self)
end

function activityRechargeRewardCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.sureBtn, UIEventType_Click, self.onClickSureBtn, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.closeBtn, UIEventType_Click, self.onClickClose, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.rewardList, UIEventType_ClickItem, self.rewardItemClick, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.rewardList, "GList.itemRenderer", self.renderRewardItem, self)
end

function activityRechargeRewardCtrl:onClickSureBtn()
  if self.viewType == ActivityRechargeViewType.tipView then
    activityRechargeRewardMgr:OpenCanViewRechargeView(self:getTaskEntry(), self.taskId)
  end
  self:onClickClose()
end

function activityRechargeRewardCtrl:getTaskEntry()
  local showTaskId
  if type(self.taskId) == "table" then
    showTaskId = self.taskId[1]
  elseif type(self.taskId) == "number" then
    showTaskId = self.taskId
  end
  local taskCfg = TaskApi:getTaskCfgById(showTaskId, TaskType.timeLimitRecharge)
  local groupId = taskCfg.task_group_s2c.task_group_id
  local showRechargeEntry
  for i, v in ipairs(CanViewActivity.canUseCfg) do
    local activityCfg = v.activityCfg
    if CanViewActivity:GetCfgId(activityCfg) == 1085 then
      local groupIds = string.split(activityCfg.properties.jump.imageLinkUrl, ",")
      for _, curGroupId in ipairs(groupIds or {}) do
        if tonumber(curGroupId) == groupId then
          showRechargeEntry = activityCfg.id
        end
      end
    end
  end
  if not showRechargeEntry then
    for i, activityCfg in ipairs(CanViewActivity.activityConfig) do
      if CanViewActivity:GetCfgId(activityCfg) == 1085 then
        local groupIds = string.split(activityCfg.properties.jump.imageLinkUrl, ",")
        for _, curGroupId in ipairs(groupIds or {}) do
          if tonumber(curGroupId) == groupId then
            showRechargeEntry = activityCfg.id
          end
        end
      end
    end
  end
  return showRechargeEntry
end

function activityRechargeRewardCtrl:onClickClose()
  activityRechargeRewardMgr:CloseRewardView()
end

function activityRechargeRewardCtrl:renderRewardItem(comp, idx, obj)
  idx = idx + 1
  local itemInfo = self.model:GetRewardInfo()[idx]
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderRewardItem(item, idx, itemInfo)
  item:setCustomData(idx)
end

function activityRechargeRewardCtrl:rewardItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = item:getCustomData()
  local itemInfo = self.model:GetRewardInfo()[idx]
  SetMTipsInfo(-1, item:getName(), false, itemInfo.id)
  UpdateMTipsPosForMiniUINode(item)
end
