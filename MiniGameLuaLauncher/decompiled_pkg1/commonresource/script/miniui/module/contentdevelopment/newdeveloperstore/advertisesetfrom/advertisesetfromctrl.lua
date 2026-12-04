local AdvertiseSetFromCtrl = Class("AdvertiseSetFromCtrl", ClassList.UIBaseCtrl)

function AdvertiseSetFromCtrl:Create(param)
  return ClassList.AdvertiseSetFromCtrl.new(param)
end

function AdvertiseSetFromCtrl:Init(param)
  self.super:Init(param)
end

function AdvertiseSetFromCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegEvent()
  self.view:SetParam(self.model:GetPara())
  GetInst("NewDeveloperStoreInterface"):WelfareSetReport("AdsAwardManage", "view")
end

function AdvertiseSetFromCtrl:RegEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.itemnum, UIEventType_LostFocus, function(obj, context)
    local num = tonumber(self.view.widgets.itemnum:getText()) or 0
    if num <= 0 then
      self.view.widgets.itemnum:setText("1")
    elseif 99 < num then
      self.view.widgets.itemnum:setText("99")
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.itemnumLeftButton, UIEventType_Click, function(obj, context)
    local num = tonumber(self.view.widgets.itemnum:getText())
    if 1 < num then
      num = num - 1
      self.view.widgets.itemnum:setText(tostring(num))
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.itemnumRightButton, UIEventType_Click, function(obj, context)
    local num = tonumber(self.view.widgets.itemnum:getText())
    if num < 99 then
      num = num + 1
      self.view.widgets.itemnum:setText(tostring(num))
    end
  end)
  local code = 1001
  local cfg
  if g_DeveloperInfo then
    code = ErrorCode.OK
    cfg = g_DeveloperInfo
  else
    code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
  end
  local max = 0
  local min = 5
  if code == ErrorCode.OK then
    max = cfg.LimitMapStoreItemMiniPointPrice
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.priceNum, UIEventType_LostFocus, function(obj, context)
    local num = tonumber(self.view.widgets.priceNum:getText()) or min
    if type(num) == "number" then
      if num <= min then
        self.view.widgets.priceNum:setText(min .. "")
      elseif num > max then
        self.view.widgets.priceNum:setText(max .. "")
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.priceNumLeftButton, UIEventType_Click, function(obj, context)
    local num = tonumber(self.view.widgets.priceNum:getText())
    if num > min then
      num = num - 1
      self.view.widgets.priceNum:setText(tostring(num))
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.priceNumRightButton, UIEventType_Click, function(obj, context)
    local num = tonumber(self.view.widgets.priceNum:getText())
    if num < max then
      num = num + 1
      self.view.widgets.priceNum:setText(tostring(num))
    end
  end)
  self.developericoCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "DEVELOPERICO_SELECT", function(context)
    local paramData = context:GetParamData()
    local itemid = paramData.itemid
    self.view:SetItem(itemid)
  end)
end

function AdvertiseSetFromCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("6002", "PROP_ADAWARD_DETAIL", "-", "view", {
    cid = G_GetFromMapid()
  })
end

function AdvertiseSetFromCtrl:Reset()
  self.super:Reset()
end

function AdvertiseSetFromCtrl:Remove()
  self.super:Reset()
  if self.developericoCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "DEVELOPERICO_SELECT", self.developericoCall)
    self.developericoCall = nil
  end
end

function AdvertiseSetFromCtrl:FGUIHandleEvent(eventName)
end

function AdvertiseSetFromCtrl:HelpClick(obj, context)
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(23178),
    textContent = GetS(23179)
  })
  standReportEvent("6002", "PROP_ADAWARD_DETAIL", "Help", "click", {
    cid = G_GetFromMapid()
  })
  standReportEvent("6002", "PROP_ADAWARD_DETAIL_HELP", "-", "view", {
    cid = G_GetFromMapid()
  })
end

function AdvertiseSetFromCtrl:CloseClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("AdvertiseSetFromAutoGen")
end

function AdvertiseSetFromCtrl:N3N4Click(obj, context)
  MessageBox(28, GetS(23151), function(btn)
    if btn == "left" then
      local param = {}
      local itemnum, cost_num, open, itemId = self.view:GetPara()
      param.cost_num = cost_num
      param.item_id = itemId
      param.item_num = itemnum
      param.open = open
      local changedate = {}
      changedate.changetype = 2
      changedate.comment = param
      local ret, senddata = pcall(JSON.encode, JSON, changedate)
      if ret then
        SandboxLua.eventDispatcher:Emit(nil, "WELFARE_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
      end
      self:CloseClick()
    elseif btn == "right" then
    end
  end)
end

function AdvertiseSetFromCtrl:N3N5Click(obj, context)
  if not self:CheckIsSetALL() then
    return
  end
  if self.model:IsAdd() then
    local param = {}
    local itemnum, cost_num, open, itemId = self.view:GetPara()
    param.cost_num = cost_num
    param.item_id = itemId
    param.item_num = itemnum
    param.open = open
    local changedate = {}
    changedate.changetype = 1
    changedate.comment = param
    local ret, senddata = pcall(JSON.encode, JSON, changedate)
    if ret then
      SandboxLua.eventDispatcher:Emit(nil, "WELFARE_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
    end
  else
    local statechange, change = self:CheckDataIsChange()
    local changedate = {}
    if change then
      changedate.changetype = 3
    end
    if not change and statechange then
      changedate.changetype = 7
    end
    if changedate.changetype then
      local itemnum, cost_num, open, itemId = self.view:GetPara()
      local param = {}
      param.cost_num = cost_num
      param.item_id = itemId
      param.item_num = itemnum
      param.open = open
      changedate.comment = param
      local ret, senddata = pcall(JSON.encode, JSON, changedate)
      if ret then
        SandboxLua.eventDispatcher:Emit(nil, "WELFARE_CHANGE", MNSandbox.SandboxContext():SetData_String("data", senddata))
      end
    end
  end
  GetInst("NewDeveloperStoreInterface"):WelfareSetReport("AdsAwardManage", "click")
  self:CloseClick()
  standReportEvent("6002", "PROP_ADAWARD_DETAIL", "AdsAwardManage", "click", {
    cid = G_GetFromMapid()
  })
end

function AdvertiseSetFromCtrl:N3ItemAddButtonClick(obj, context)
  WelfareChooseOriginal()
end

function AdvertiseSetFromCtrl:N3UpLoadSwitchClick(obj, context)
  if not self.view.widgets.n3UpLoadSwitch:isSelected() and self.model:GetIsUpLoad() then
    local param = self.model:GetPara()
    if param and param.open == 1 then
      MessageBox(28, GetS(23152), function(btn)
        if btn == "left" then
        elseif btn == "right" then
          self.view.widgets.n3UpLoadSwitch:setSelected(true)
        end
      end)
    end
  end
end

function AdvertiseSetFromCtrl:CheckIsSetALL()
  local itemnum, cost_num, open, itemId = self.view:GetPara()
  if itemId == 0 then
    return false
  end
  return true
end

function AdvertiseSetFromCtrl:CheckDataIsChange()
  local change = false
  local statechange = false
  if self.model:IsAdd() then
    change = true
    statechange = true
  else
    local para = self.model:GetPara()
    local itemnum, cost_num, open, itemId = self.view:GetPara()
    if para.cost_num ~= cost_num or para.item_id ~= itemId or para.item_num ~= itemnum then
      change = true
    end
    if open ~= para.open then
      statechange = true
    end
  end
  return statechange, change
end
