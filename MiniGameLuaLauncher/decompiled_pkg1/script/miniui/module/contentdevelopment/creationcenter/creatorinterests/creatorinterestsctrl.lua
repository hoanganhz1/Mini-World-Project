local CreatorInterestsCtrl = Class("CreatorInterestsCtrl", ClassList.UIBaseCtrl)

function CreatorInterestsCtrl:Create(param)
  return ClassList.CreatorInterestsCtrl.new(param)
end

function CreatorInterestsCtrl:Init(param)
  self.super:Init(param)
end

function CreatorInterestsCtrl:Start()
  self.super:Start()
  self.showAwardNum = 0
  self.showCreate = true
  self.curLevel = GetInst("CreationCenterInterface"):GetCreatorInfo().curLvl or 0
  self.view:InitView()
  self:InitInterestsInfo()
  standReportEvent("MINI_CREATIONCENTER_CREATE_PERMISSIONS", "CREATE_PERMISSIONS", "-", "view", {
    standby1 = self.curLevel
  })
end

function CreatorInterestsCtrl:InitInterestsInfo()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_create, UIEventType_ScrollEnd, function(obj, context)
    local scroll = tolua.cast(obj, "miniui.GList"):getScrollPane()
    local index = scroll:getPageX()
    self.view:SetTopListIndex(index)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_reward, UIEventType_ScrollEnd, function(obj, context)
    local scroll = tolua.cast(obj, "miniui.GList"):getScrollPane()
    local index = scroll:getPageX()
    self.view:SetTopListIndex(index)
  end)
  local itsInfo = GetInst("CreationCenterDataMgr"):GetInterestsData()
  if itsInfo then
    self.model:InitInterestsInfo(itsInfo)
    local count = self.model:GetLevelCount()
    self.view:InitList(count)
    self:InitSelectIndex()
  end
  local lvlAsInfo = GetInst("CreatorTasksService"):GetLevelAwardState()
  if lvlAsInfo then
    self.model:SetLevelAwardState(lvlAsInfo.tasks)
    self.view:InitAwardState()
  end
end

function CreatorInterestsCtrl:Refresh()
  self.super:Refresh()
end

function CreatorInterestsCtrl:Reset()
  self.super:Reset()
end

function CreatorInterestsCtrl:ReturnBtnClick()
  GetInst("MiniUIManager"):CloseUI("CreatorInterestsAutoGen")
end

function CreatorInterestsCtrl:InitListInfo(cfg)
  self.view:InitListInfo(cfg)
end

function CreatorInterestsCtrl:InitSelectIndex()
  local maxIndex = self.model:GetLevelCount() - 1
  local curIndex = self.curLevel > 0 and self.curLevel - 1 or 0
  curIndex = maxIndex >= curIndex and curIndex or maxIndex
  self.view:SetTopListIndex(curIndex)
  standReportEvent("MINI_CREATIONCENTER_CREATE_PERMISSIONS", "CREATE_PERMISSIONS", "Level" .. curIndex, "view", {
    standby1 = self.curLevel
  })
end

function CreatorInterestsCtrl:ToplistClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item)
  self.view.widgets.list_create:scrollToView(index, true)
  self.view.widgets.list_reward:scrollToView(index, true)
  if self.showCreate then
    standReportEvent("MINI_CREATIONCENTER_CREATE_PERMISSIONS", "CREATE_PERMISSIONS", "Level" .. index, "click", {
      standby1 = self.curLevel
    })
    standReportEvent("MINI_CREATIONCENTER_CREATE_PERMISSIONS", "CREATE_PERMISSIONS", "Level" .. index, "view", {
      standby1 = self.curLevel
    })
  else
    standReportEvent("MINI_CREATIONCENTER_LEVEL_REWARD", "LEVEL_REWARD", "Level" .. index, "click", {
      standby1 = self.curLevel
    })
    standReportEvent("MINI_CREATIONCENTER_LEVEL_REWARD", "LEVEL_REWARD", "Level" .. index, "view", {
      standby1 = self.curLevel
    })
  end
end

function CreatorInterestsCtrl:ToplistItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  obj = tolua.cast(obj, "miniui.GComponent")
  local title = tolua.cast(obj:getChild("title"), "miniui.GLabel")
  title:setText(self.model:GetNameByIndex(luaidx))
end

function CreatorInterestsCtrl:List_createItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  obj = tolua.cast(obj, "miniui.GComponent")
  local cfg = self.model:GetRightsListByIndex(luaidx)
  self.view:InitRightItem(obj, cfg)
end

function CreatorInterestsCtrl:List_rewardItemRenderer(comp, idx, obj)
  local luaidx = idx + 1
  obj = tolua.cast(obj, "miniui.GComponent")
  local lveCfg = self.model:GetLevelAwardListByIndex(luaidx)
  self.view:InitLevelAwardItem(obj, lveCfg, luaidx, "")
  self.view:InitActiveAwardItem(obj)
end

function CreatorInterestsCtrl:M_btnTab1Click(obj, context)
  self.showCreate = true
  standReportEvent("MINI_CREATIONCENTER_CREATE_PERMISSIONS", "CREATE_PERMISSIONS", "-", "click", {
    standby1 = self.curLevel
  })
end

function CreatorInterestsCtrl:M_btnTab0Click(obj, context)
  self.showCreate = false
  if self.showAwardNum == 0 then
    self.showAwardNum = 1
    standReportEvent("MINI_CREATIONCENTER_LEVEL_REWARD", "LEVEL_REWARD", "-", "view", {
      standby1 = self.curLevel
    })
  end
  standReportEvent("MINI_CREATIONCENTER_LEVEL_REWARD", "LEVEL_REWARD", "-", "click", {
    standby1 = self.curLevel
  })
end

function CreatorInterestsCtrl:ReqGetAward(level)
  local taskInfo = self.model:GetLevelAwardStateByIndex(level)
  if taskInfo.status ~= 1 then
    return
  end
  local awardList = self.model:GetLevelAwardListByIndex(level)
  local awardInfo = {}
  awardInfo.bonus = {}
  for i, v in ipairs(awardList) do
    local param = {}
    param.itemId = v.id
    table.insert(awardInfo.bonus, param)
  end
  GetInst("CreatorTasksService"):ReqGetLevelAward(taskInfo.id, level, function(isSuc)
    if isSuc then
      self.model:RefreshAwardState(level)
      self.view:RefreshAwardState(level)
      GetInst("MiniUIManager"):OpenUI("TaskAward", "miniui/miniworld/CreationCenter", "TaskAwardAutoGen", {
        awardInfo = awardInfo.bonus,
        getType = 1
      })
      standReportEvent("MINI_CREATIONCENTER_LEVEL_REWARD", "LEVEL_REWARD", "LevelRewardToReceive", "view", {
        standby1 = self.curLevel
      })
    end
  end)
end
