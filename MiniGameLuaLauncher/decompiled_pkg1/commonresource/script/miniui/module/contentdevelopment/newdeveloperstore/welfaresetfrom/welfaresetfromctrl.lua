local WelfareSetFromCtrl = Class("WelfareSetFromCtrl", ClassList.UIBaseCtrl)

function WelfareSetFromCtrl:Create(param)
  return ClassList.WelfareSetFromCtrl.new(param)
end

function WelfareSetFromCtrl:Init(param)
  self.super:Init(param)
  self.define.conditionTypeTbl = {
    login = 1,
    evaluate_map = 2,
    comment = 3,
    collect_map = 4,
    consume = 5,
    new_player_welfare = 6,
    maxDefine = 6
  }
  self.define.periodTypeTbl = {
    hour = 1,
    day = 2,
    week = 3,
    month = 4,
    maxDefine = 4
  }
  self.define.consumeTypeTbl = {
    money = 1,
    minibean = 2,
    maxDefine = 2
  }
  self.define.RewardNum = {min = 1, max = 99}
  self.define.ConsumeNum = {min = 1, max = 100000}
  self.define.IndateNum = {min = 1, max = 30}
  self.define.ctypeTbl = {
    ct_login_hour = 1,
    ct_login_day = 2,
    ct_login_week = 3,
    ct_login_month = 4,
    ct_evaluate_map = 5,
    ct_comment = 6,
    ct_collect_map = 7,
    ct_consume_money = 8,
    ct_consume_minibean = 9,
    ct_consume_minidian = 10,
    ct_new_player_welfare = 11
  }
end

function WelfareSetFromCtrl:Start()
  self.super:Start()
  self.view:InitView()
  GetInst("NewDeveloperStoreInterface"):WelfareSetReport("FreeAwardManage", "view")
  standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "-", "view", {
    cid = G_GetFromMapid()
  })
end

function WelfareSetFromCtrl:Refresh()
  self.super:Refresh()
  self.model:InitData()
  self.view:RefreshView(self.model:Get())
  self:SubscibeEvents()
end

function WelfareSetFromCtrl:Reset()
  self.super:Reset()
end

function WelfareSetFromCtrl:Remove()
  self.super:Reset()
  self:UnsubscribeEvents()
end

function WelfareSetFromCtrl:SubscibeEvents()
  self.developericoCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "DEVELOPERICO_SELECT", function(context)
    local paramData = context:GetParamData()
    local itemid = paramData.itemid
    self.model:SetByKey("curItemId", itemid)
    self.view:SetItem(itemid)
  end)
end

function WelfareSetFromCtrl:UnsubscribeEvents()
  if self.developericoCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "DEVELOPERICO_SELECT", self.developericoCall)
    self.developericoCall = nil
  end
end

function WelfareSetFromCtrl:FGUIHandleEvent(eventName)
end

function WelfareSetFromCtrl:HelpClick(obj, context)
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(23176),
    textContent = GetS(23177)
  })
  standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Help", "click", {
    cid = G_GetFromMapid()
  })
  standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL_HELP", "-", "view", {
    cid = G_GetFromMapid()
  })
end

function WelfareSetFromCtrl:CloseClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("WelfareSetFromAutoGen")
end

function WelfareSetFromCtrl:btn_delete_Click(obj, context)
  MessageBox(28, GetS(23151), function(btn)
    if btn == "left" then
      local param = self.model:TransOpDataToSvrData()
      local changedate = {}
      changedate.changetype = 5
      changedate.comment = param
      local ret, senddata = pcall(JSON.encode, JSON, changedate)
      if ret then
        SandboxLua.eventDispatcher:Emit(nil, "WELFARE_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
      end
      standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Delete", "click", {
        cid = G_GetFromMapid()
      })
      self:CloseClick()
    elseif btn == "right" then
    end
  end)
end

function WelfareSetFromCtrl:btn_submit_Click(obj, context)
  if not self:CheckIsSetALL() then
    return
  end
  local param = self.model:TransOpDataToSvrData()
  if self.model:IsAdd() then
    local changedate = {}
    changedate.changetype = 4
    changedate.comment = param
    local ret, senddata = pcall(JSON.encode, JSON, changedate)
    if ret then
      SandboxLua.eventDispatcher:Emit(nil, "WELFARE_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
    end
  else
    local statechange, change = self:CheckDataIsChange()
    local changedate = {}
    if change then
      changedate.changetype = 6
    end
    if not change and statechange then
      changedate.changetype = 8
    end
    if changedate.changetype then
      changedate.comment = param
      local ret, senddata = pcall(JSON.encode, JSON, changedate)
      if ret then
        SandboxLua.eventDispatcher:Emit(nil, "WELFARE_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
      end
    end
  end
  GetInst("NewDeveloperStoreInterface"):WelfareSetReport("FreeAwardManage", "click", tostring(param.ctype - 1))
  standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Save", "click", {
    cid = G_GetFromMapid()
  })
  self:CloseClick()
end

function WelfareSetFromCtrl:btn_addItem_Click(obj, context)
  WelfareChooseOriginal()
end

function WelfareSetFromCtrl:rewardNumInput_LostFocus(obj, context)
  local num = tonumber(self.view.widgets.rewardNumInput:getText()) or 0
  self.model:SetByKey("curRewardNum", num)
  if num <= 0 then
    self.view.widgets.rewardNumInput:setText(tostring(self.define.RewardNum.min))
    self.model:SetByKey("curRewardNum", self.define.RewardNum.min)
  elseif num > self.define.RewardNum.max then
    self.view.widgets.rewardNumInput:setText(tostring(self.define.RewardNum.max))
    self.model:SetByKey("curRewardNum", self.define.RewardNum.max)
  end
end

function WelfareSetFromCtrl:btn_condition_Click(obj, context, idx)
  self.model:SetByKey("curConditionType", idx)
  self.view:SetConditionIdx(idx)
  if idx == self.define.conditionTypeTbl.login then
    standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Log", "click", {
      cid = G_GetFromMapid(),
      standby1 = self.model:GetByKey("curLoginPeriod")
    })
  elseif idx == self.define.conditionTypeTbl.evaluate_map then
    standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Evaluate", "click", {
      cid = G_GetFromMapid()
    })
  elseif idx == self.define.conditionTypeTbl.comment then
    standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Comment", "click", {
      cid = G_GetFromMapid()
    })
  elseif idx == self.define.conditionTypeTbl.collect_map then
    standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "MapCollect", "click", {
      cid = G_GetFromMapid()
    })
  elseif idx == self.define.conditionTypeTbl.consume then
    standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Expend", "click", {
      cid = G_GetFromMapid(),
      standby1 = self.model:GetByKey("curConsumeType"),
      standby2 = 2
    })
  elseif idx == self.define.conditionTypeTbl.new_player_welfare then
    standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Welfare", "click", {
      cid = G_GetFromMapid()
    })
  end
end

function WelfareSetFromCtrl:btn_period_Click(obj, context, idx)
  self.model:SetByKey("curLoginPeriod", idx)
  self.view:SetPeriodIdx(idx)
end

function WelfareSetFromCtrl:btn_consume_Click(obj, context, idx)
  self.model:SetByKey("curConsumeType", idx)
  self.view:SetConsumeTypeIdx(idx)
end

function WelfareSetFromCtrl:consumeNumInput_LostFocus(obj, context)
  local num = tonumber(self.view.widgets.consumeNumInput:getText()) or 0
  self.model:SetByKey("curConsumeNum", num)
  if num <= 0 then
    self.view.widgets.consumeNumInput:setText(tostring(self.define.ConsumeNum.min))
    self.model:SetByKey("curConsumeNum", self.define.ConsumeNum.min)
  elseif num > self.define.ConsumeNum.max then
    self.view.widgets.consumeNumInput:setText(tostring(self.define.ConsumeNum.max))
    self.model:SetByKey("curConsumeNum", self.define.ConsumeNum.max)
  end
end

function WelfareSetFromCtrl:indateNumInput_LostFocus(obj, context)
  local num = tonumber(self.view.widgets.indateNumInput:getText()) or 0
  self.model:SetByKey("curIndateNum", num)
  if num <= 0 then
    self.view.widgets.indateNumInput:setText(tostring(self.define.IndateNum.min))
    self.model:SetByKey("curIndateNum", self.define.IndateNum.min)
  elseif num > self.define.IndateNum.max then
    self.view.widgets.indateNumInput:setText(tostring(self.define.IndateNum.max))
    self.model:SetByKey("curIndateNum", self.define.IndateNum.max)
  end
end

function WelfareSetFromCtrl:UploadSwitchClick(obj, context)
  if not self.view.widgets.uploadSwitch:isSelected() then
    if self.model:GetIsUpLoad() then
      local param = self.model:GetPara()
      if param then
        if param.open == 1 then
          MessageBox(28, GetS(23152), function(btn)
            if btn == "left" then
              self.model:SetByKey("curUpdown", false)
            elseif btn == "right" then
              self.view.widgets.uploadSwitch:setSelected(true)
              self.model:SetByKey("curUpdown", true)
            end
          end)
        end
        standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Sales", "click", {
          cid = G_GetFromMapid()
        })
      end
    end
  else
    self.model:SetByKey("curUpdown", true)
    standReportEvent("6002", "PROP_AWARDMANAGE_DETAIL", "Sales", "click", {
      cid = G_GetFromMapid()
    })
  end
end

function WelfareSetFromCtrl:CheckIsSetALL()
  local param = self.model:TransOpDataToSvrData()
  if param.item_id == 0 or not param.item_id then
    return false
  end
  if param.item_num < self.define.RewardNum.min or param.item_num > self.define.RewardNum.max then
    return false
  end
  if param.ctype >= self.define.ctypeTbl.ct_consume_money and param.ctype <= self.define.ctypeTbl.ct_consume_minidian then
    if param.cost_num < self.define.ConsumeNum.min or param.cost_num > self.define.ConsumeNum.max then
      return fasle
    end
    if param.limit_day < self.define.IndateNum.min or param.limit_day > self.define.IndateNum.max then
      return fasle
    end
  end
  return true
end

function WelfareSetFromCtrl:CheckDataIsChange()
  local change = false
  local statechange = false
  if self.model:IsAdd() then
    change = true
    statechange = true
  else
    local para = self.model:GetPara()
    local param = self.model:TransOpDataToSvrData()
    if para.item_id ~= param.item_id or para.item_num ~= param.item_num or para.ctype ~= param.ctype then
      change = true
    end
    if not change and para.ctype >= self.define.ctypeTbl.ct_consume_money and para.ctype <= self.define.ctypeTbl.ct_consume_minidian and (para.cost_num ~= param.cost_num or para.limit_stime ~= param.limit_stime or para.limit_day ~= param.limit_day) then
      change = true
    end
    if param.open ~= para.open then
      statechange = true
    end
  end
  return statechange, change
end
