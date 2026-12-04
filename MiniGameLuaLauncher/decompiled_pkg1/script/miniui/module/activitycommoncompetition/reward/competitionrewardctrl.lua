local ctrl = Class("CompetitionRewardCtrl", ClassList.UIBaseCtrl)

function ctrl:Create(param)
  return ClassList[self.className].new(param)
end

function ctrl:Init(param)
  self.super.Init(self, param)
end

function ctrl:RegisterUIEvent()
  local MiniUIComponents = GetInst("MiniUIComponents")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.bgBtn, UIEventType_Click, self.closeBtn, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.list, "GList.itemRenderer", self.renderRewardItem, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.list, UIEventType_ClickItem, self.clickRewardItem, self)
end

function ctrl:renderRewardItem(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local renderData = self.model:GetIncomingParam()[idx]
  self.view:RenderRewardItem(idx, item, renderData)
  item:setCustomData(idx)
end

function ctrl:clickRewardItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = item:getCustomData()
  local renderData = self.model:GetIncomingParam()[idx]
  SetMTipsInfo(-1, "", false, renderData.id)
  UpdateMTipsPosForMiniUINode(item)
end

function ctrl:refreshList()
  local incomeParam = self.model:GetIncomingParam()
  self.view:SetRenderNum(#incomeParam)
end

function ctrl:onShow()
  self:standbyOnShow()
end

function ctrl:standbyOnShow()
  local upLoadParam = self:getStandByParam()
  standReportEvent("93", "REWARD_PAGE", "-", "view", upLoadParam)
end

function ctrl:closeBtn()
  self:standbyOnHide()
  CompetitionLotteryMgr:CloseRewardView()
end

function ctrl:standbyOnHide()
  local upLoadParam = self:getStandByParam()
  standReportEvent("93", "REWARD_PAGE", "Confirm", "click", upLoadParam)
end

function ctrl:getStandByParam()
  local incomeParam = self.model:GetIncomingParam()
  local rewardIDTable = {}
  local rewardTypeTable = {}
  for i, v in ipairs(incomeParam) do
    local itemId = v.id
    local rewardType = self:getItemDefType(itemId)
    table.insert(rewardIDTable, itemId)
    table.insert(rewardTypeTable, rewardType)
  end
  local rewardIdStr = table.concat(rewardIDTable, ",")
  local rewardTypeStr = table.concat(rewardTypeTable, ",")
  local cfg = CanViewActivity:GetCfgById(1082)
  local actId = CanViewActivity:GetCfgJumpUrl(cfg)
  local upLoadParam = {
    act_id = actId,
    extra_id = rewardIdStr,
    extra_id_type = rewardTypeStr
  }
  return upLoadParam
end

function ctrl:getItemDefType(ItemID)
  local itemTypeEnum = {
    [1] = "skin",
    [2] = "rider",
    [3] = "avatar"
  }
  local itemDef = DefMgr:getItemDef(ItemID)
  if itemDef and itemDef.ShowType and itemTypeEnum[itemDef.ShowType] then
    return itemTypeEnum[itemDef.ShowType]
  end
  return "item"
end
