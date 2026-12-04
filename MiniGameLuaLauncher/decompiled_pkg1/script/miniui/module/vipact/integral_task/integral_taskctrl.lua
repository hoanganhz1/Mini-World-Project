local Integral_taskCtrl = Class("Integral_taskCtrl", ClassList.UIBaseCtrl)

function Integral_taskCtrl:Create(param)
  return ClassList.Integral_taskCtrl.new(param)
end

function Integral_taskCtrl:Init(param)
  self.super:Init(param)
end

function Integral_taskCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function Integral_taskCtrl:BindItemEvent(item, itemId)
  item.itemId = itemId
  if item.rollOverKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.rollOverKey)
  end
  item.rollOverKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_RollOver, function(obj, context)
    self:ShowItemTips(index, obj)
  end)
  if item.rollOutKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.rollOutKey)
  end
  item.rollOutKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_RollOut, function(obj, context)
    self:HideItemTips()
  end)
  if item.clickKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.clickKey)
  end
  item.clickKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
    self:ShowMobileTips_OnClick(obj, context)
  end)
end

function Integral_taskCtrl:ShowItemTips(index, obj)
  if GetClientInfo():isPC() and obj.itemId then
    SetMTipsInfo(-1, "", false, obj.itemId)
    UpdateMTipsPosForMiniUINode(obj)
  end
end

function Integral_taskCtrl:HideItemTips()
  if GetClientInfo():isPC() and getglobal("MItemTipsFrame"):IsShown() then
    getglobal("MItemTipsFrame"):Hide()
  end
end

function Integral_taskCtrl:ShowMobileTips_OnClick(obj, context)
  if GetClientInfo():isMobile() and obj.itemId then
    SetMTipsInfo(-1, "", false, obj.itemId)
    UpdateMTipsPosForMiniUINode(obj)
  end
end

function Integral_taskCtrl:Refresh()
  self.super:Refresh()
  self:RefreshAllUI()
  self:InitAvatar()
  self.prize_lst = {}
end

function Integral_taskCtrl:RefreshAllUI()
  self:RefreshTask()
  self:RefreshItem()
  self:RefreshUpgradeBtn()
  self:RefreshOneKeyGetAwardBtn()
  self.view:RefreshProgress()
end

function Integral_taskCtrl:RefreshTask()
  local info = GetInst("VipActDataManager"):GetInfo()
  if info and info.task_data then
    local task_max_times = info.task_max_times
    for i, v in ipairs(info.task_data) do
      self.view:UpdateTask(i, v.total, task_max_times[i])
    end
  end
end

function Integral_taskCtrl:RefreshItem()
  local info = GetInst("VipActDataManager"):GetInfo()
  local data = GetInst("VipActDataManager"):GetPointAwardItem()
  local normalItemTable = data[1]
  local advancedItemTable = data[2]
  for i, v in ipairs(normalItemTable) do
    local normalItem = self.view.root:getChild("comp_normal0" .. i)
    local advancedItem = self.view.root:getChild("comp_Advanced0" .. i)
    local normalItemData = normalItemTable[i].item[1]
    local advancedItemData = advancedItemTable[i].item[1]
    local progress = info.task_score
    local bUpgrade = info.update_prize == 1
    local normalGray = not (progress >= v.score)
    local advancedGray = not (progress >= v.score) or not bUpgrade
    local normalGet = hasbit(info.prize_result_1, tobit(i))
    local advancedGet = hasbit(info.prize_result_2, tobit(i))
    self.view:UpdateItem(normalItem, self.view.root:getChild("comp_normal_title_0" .. i), {
      itemId = normalItemData.id,
      num = normalItemData.num,
      bGray = normalGray,
      bGet = normalGet
    })
    self.view:UpdateItem(advancedItem, self.view.root:getChild("comp_Advanced_title_0" .. i), {
      itemId = advancedItemData.id,
      num = advancedItemData.num,
      bGray = advancedGray,
      bGet = advancedGet
    })
    self:BindItemEvent(normalItem, normalItemData.id)
    self:BindItemEvent(advancedItem, advancedItemData.id)
  end
end

function Integral_taskCtrl:RefreshUpgradeBtn()
  local info = GetInst("VipActDataManager"):GetInfo()
  if info then
    local upgradeBtn = self.view.root:getChild("btn_blue")
    if info.update_prize == 1 then
      upgradeBtn:setTouchable(false)
      upgradeBtn:setGrayed(true)
    else
      upgradeBtn:setTouchable(true)
      upgradeBtn:setGrayed(false)
    end
  end
end

function Integral_taskCtrl:RefreshOneKeyGetAwardBtn()
  local info = GetInst("VipActDataManager"):GetInfo()
  if info then
    local btn = self.view.root:getChild("btn_yellow")
    if info.has_prize == 0 then
      btn:setTouchable(false)
      btn:setGrayed(true)
    else
      btn:setTouchable(true)
      btn:setGrayed(false)
    end
  end
end

function Integral_taskCtrl:InitAvatar()
  self.bodyData = UIActorBodyManager:getSkinBodyWithoutCache(193)
  if not self.view.root:getChild("loader3d_model01").getOrInitModelView then
    return
  end
  local modelView = self.view.root:getChild("loader3d_model01"):getOrInitModelView()
  if modelView then
    modelView:attachActorBody(self.bodyData, 0, false)
    modelView:setRotateAngle(-5)
  end
  self.bodyData2 = UIActorBodyManager:getSkinBodyWithoutCache(192)
  if not self.view.root:getChild("loader3d_model02").getOrInitModelView then
    return
  end
  local modelView2 = self.view.root:getChild("loader3d_model02"):getOrInitModelView()
  if modelView2 then
    modelView2:attachActorBody(self.bodyData2, 0, false)
    modelView2:setRotateAngle(5)
  end
end

function Integral_taskCtrl:ResetAvatar()
  if self.bodyData then
    self.view.root:getChild("loader3d_model01"):getOrInitModelView():detachActorBody(self.bodyData, 0)
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.bodyData)
    self.bodyData = nil
  end
  if self.bodyData2 then
    self.view.root:getChild("loader3d_model02"):getOrInitModelView():detachActorBody(self.bodyData2, 0)
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.bodyData2)
    self.bodyData2 = nil
  end
end

function Integral_taskCtrl:Reset()
  self.super:Reset()
  self:ResetAvatar()
end

function Integral_taskCtrl:FGUIHandleEvent(eventName)
end

function Integral_taskCtrl:Btn_Upgrade_Click()
  self.view.root:getController("c1"):setSelectedIndex(2)
  self.view:RefreshUpgradeView()
end

function Integral_taskCtrl:Btn_Upgrade_Confirm_Click()
  GetInst("VipActDataManager"):PointUpgrade(function(msg)
    if not GetInst("MiniUIManager"):IsShown("Integral_task") then
      return
    end
    self:RefreshAllUI()
    self.view.root:getController("c1"):setSelectedIndex(0)
  end)
end

function Integral_taskCtrl:Btn_close02Click()
  self.view.root:getController("c1"):setSelectedIndex(0)
end

function Integral_taskCtrl:List_box01ItemRenderer(comp, idx, obj)
  idx = idx + 1
  local data = self.prize_lst[idx]
  local item = tolua.cast(obj, "miniui.GButton")
  self.view:UpdateItem(item, item:getChild("title"), {
    itemId = data.id,
    num = data.num,
    bGray = false
  })
end

function Integral_taskCtrl:Btn_Get_Award_Click()
  GetInst("VipActDataManager"):PointOneKeyGetAward(function(msg)
    if not GetInst("MiniUIManager"):IsShown("Integral_task") then
      return
    end
    if msg.prize_lst then
      self.prize_lst = msg.prize_lst
      self.view.root:getController("c1"):setSelectedIndex(1)
      local list = self.view.root:getChild("list_box01")
      list:setVirtual()
      list:setNumItems(#self.prize_lst)
    end
  end)
end

function Integral_taskCtrl:Btn_Get_Award_Confirm_Click()
  self:RefreshAllUI()
  self.view.root:getController("c1"):setSelectedIndex(0)
end

function Integral_taskCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("Integral_taskAutoGen", true)
end

function Integral_taskCtrl:Btn_ShareClick()
  GetInst("VipActDataManager"):ReportShare(function()
    GetInst("VipActDataManager"):GetGroupInfo(function(msg)
      if not GetInst("MiniUIManager"):IsShown("Integral_task") then
        return
      end
      self:RefreshAllUI()
    end)
  end)
  local tShareParams = {}
  tShareParams.shareType = t_share_data.ShareType.TEXT
  tShareParams.content = GetS(171206)
  t_share_data:SetMiniShareParameters(tShareParams)
  SetShareScene("IntegralTask", "")
  MiniwShare()
end

return Integral_taskCtrl
