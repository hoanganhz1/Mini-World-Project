local VipEntrySellCtrl = Class("VipEntrySellCtrl", ClassList.UIBaseCtrl)

function VipEntrySellCtrl:Create(param)
  return ClassList.VipEntrySellCtrl.new(param)
end

function VipEntrySellCtrl:Init(param)
  self.super:Init(param)
  self.define.btnStatus = {
    BUY = 0,
    GET = 1,
    USE = 2,
    CANCEL = 3,
    UNLOCK = 4
  }
  self.define.selStatus = {UNSEL = 0, SEL = 1}
  self.define.timeStatus = {UNLIMIT = 0, LIMIT = 1}
  self.define.showType = {ALL = 0, HAS_BUY = 1}
  self.define.seqType = {
    {
      type = 1,
      title = "\228\184\138\231\186\191\230\151\182\233\151\180\230\173\163\229\186\143"
    },
    {
      type = 2,
      title = "\228\184\138\231\186\191\230\151\182\233\151\180\229\128\146\229\186\143"
    },
    {
      type = 3,
      title = "\228\187\183\230\160\188\228\187\142\233\171\152\229\136\176\229\186\149"
    },
    {
      type = 4,
      title = "\228\187\183\230\160\188\228\187\142\228\189\142\229\136\176\233\171\152"
    }
  }
  self.define.costType = {
    coin = {
      id = 10002,
      typeid = 2,
      name = GetS(74)
    },
    bean = {
      id = 10000,
      typeid = 0,
      name = GetS(372)
    }
  }
end

function VipEntrySellCtrl:Start()
  self.super:Start()
  self:InitView()
end

function VipEntrySellCtrl:Refresh()
  self.super:Refresh()
  self:InitView()
end

function VipEntrySellCtrl:Reset()
  self.super:Reset()
end

function VipEntrySellCtrl:FGUIHandleEvent(eventName)
end

function VipEntrySellCtrl:InitView()
  self.view:InitView()
  self:InitListView()
  self:InitMenulist()
end

function VipEntrySellCtrl:InitListView()
  local count = self.model:GetListCount()
  self.view:IniListView(count)
  local curSel = self.model:GetCurrentSelect()
  if curSel == 0 then
    self:OnListItemSelelct(1)
  end
end

function VipEntrySellCtrl:ListItemRender(comp, idx, obj)
  idx = idx + 1
  local data = self.model:GetCurrentSelectData(idx)
  self.view:ListItemRender(obj, data)
  self:RegisterItemEvent(idx, obj)
end

function VipEntrySellCtrl:RegisterItemEvent(idx, sender)
  sender = tolua.cast(sender, "miniui.GComponent")
  local btn_select = sender:getChild("btn_custom")
  local btn_buy = sender:getChild("btn_buy_my")
  local btn_cancel = sender:getChild("btn_buy_me")
  local btn_get = sender:getChild("btn_buy_obtain")
  local btn_use = sender:getChild("btn_buy_mb")
  local btn_unlock = sender:getChild("btn_unlock_my")
  self:RegisterUIEventOnce(btn_select, UIEventType_Click, function()
    self:OnListItemSelelct(idx)
  end)
  self:RegisterUIEventOnce(btn_buy, UIEventType_Click, function()
    self:OnBuyItem(idx)
  end)
  self:RegisterUIEventOnce(btn_cancel, UIEventType_Click, function()
    self:OnCancelItem(idx)
  end)
  self:RegisterUIEventOnce(btn_get, UIEventType_Click, function()
    self:OnGetItem(idx)
  end)
  self:RegisterUIEventOnce(btn_use, UIEventType_Click, function()
    self:OnUseItem(idx)
  end)
  self:RegisterUIEventOnce(btn_unlock, UIEventType_Click, function()
    self:OnUnLockItem(idx)
  end)
  self:SetCtrlStatus(idx, sender)
end

function VipEntrySellCtrl:SetCtrlStatus(idx, sender)
  local curUse = GetInst("BroadcastMgr"):GetCurrentUsing()
  local data = self.model:GetCurrentSelectData(idx)
  local timeSec = GetInst("BroadcastMgr"):GetExperienceTime(data.BroadcastID)
  local common_data = data.Items[1]
  local btnctl = sender:getController("btnStatus")
  if btnctl then
    local btnStatus = self.define.btnStatus.BUY
    if data.isGet then
      btnStatus = self.define.btnStatus.USE
      if curUse == data.BroadcastID then
        btnStatus = self.define.btnStatus.CANCEL
      end
    else
      if data.Type == 1 or data.Type == 3 then
        btnStatus = self.define.btnStatus.GET
      elseif data.Type == 2 then
        btnStatus = self.define.btnStatus.BUY
      end
      local bExist = GetInst("BroadcastMgr"):GetBagItemExist(common_data.ItemID)
      if bExist then
        btnStatus = self.define.btnStatus.UNLOCK
      end
    end
    btnctl:setSelectedIndex(btnStatus)
  end
  local timeCtl = sender:getController("timeStatus")
  if timeCtl then
    timeCtl:setSelectedIndex(0 < timeSec and 1 or 0)
  end
end

function VipEntrySellCtrl:OnListItemSelelct(idx)
  local data = self.model:GetCurrentSelectData(idx)
  self.model:SetCurrentSelect(idx)
  self.view:SetItemSelectSelect(idx)
  GetInst("BroadcastMgr"):GetRoleInfo(GetMiniCaptainUin(), function(userinfo)
    self.view:UpdateItemDetail(data, userinfo)
  end)
end

function VipEntrySellCtrl:OnBuyItem(idx)
  local data = self.model:GetCurrentSelectData(idx)
  local common_data = data.Items[1]
  local costInfo = {}
  local currency = 0
  if common_data.CostType == 0 then
    costInfo = self.define.costType.bean
    currency = AccountManager:getAccountData():getMiniBean()
  else
    costInfo = self.define.costType.coin
    currency = AccountManager:getAccountData():getMiniCoin()
  end
  if currency >= common_data.CostNum then
    local content = GetS(3801, costInfo.name, common_data.CostNum, common_data.Name)
    StoreMsgBox(5, content, GetS(3802), -4, common_data.CostNum, common_data.CostNum, costInfo.id, function(btnName)
      if btnName == "right" then
        GetInst("BroadcastMgr"):ReqBuyBroadcast(data.Items[1].ItemID, function()
          GetInst("UIManager"):Open("ShopGain", {
            gainType = 10,
            id = data.Items[1].ItemID
          })
          self:InitView()
        end)
      else
      end
    end, nil)
  else
    self:ShowBuyCoinMsgBox(costInfo.typeid, currency, common_data.CostNum)
  end
end

function VipEntrySellCtrl:OnUseItem(idx)
  local data = self.model:GetCurrentSelectData(idx)
  GetInst("BroadcastMgr"):ReqUseBroadcast(data.BroadcastID, function()
    ShowGameTipsWithoutFilter(GetS(171004))
    self:InitView()
  end)
end

function VipEntrySellCtrl:OnCancelItem(idx)
  GetInst("BroadcastMgr"):ReqUseBroadcast(0, function()
    self:InitView()
  end)
end

function VipEntrySellCtrl:OnGetItem(idx)
  local data = self.model:GetCurrentSelectData(idx)
  local common_data = data.Items[1]
  if common_data.Type == 3 then
    StoreMsgBox(9, common_data.Access, GetS(120259), -4)
  elseif common_data.Type == 1 then
    GetInst("MembersSysMgr"):ToMembersPayView()
  end
end

function VipEntrySellCtrl:OnUnLockItem(idx)
  local data = self.model:GetCurrentSelectData(idx)
  local common_data = data.Items[1]
  GetInst("BroadcastMgr"):ReqUseBroadcastItem(common_data.ItemID, 1, function(ret)
    if ret.ret == 0 then
      GetInst("UIManager"):Open("ShopGain", {
        gainType = 10,
        id = common_data.ItemID
      })
      self:InitView()
    end
  end)
end

function VipEntrySellCtrl:OnChangeShowType(obj, context)
  local sender = tolua.cast(obj, "miniui.GButton")
  self.model:ChangeShowType()
  local ctl = sender:getController("selStatus")
  if ctl then
    ctl:setSelectedIndex(self.model:GetShowType())
  end
  self:InitListView()
  self:OnListItemSelelct(self.model:GetCurrentSelect())
end

function VipEntrySellCtrl:ShowBuyCoinMsgBox(costType, hasNum, needNum)
  if costType == self.define.costType.bean.typeid then
    getglobal("BeanConvertFrame"):Show()
    ShowGameTips(GetS(4775))
  elseif costType == self.define.costType.coin.typeid then
    local lackNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    
    local function callback(btnName, cost)
      if btnName == "right" then
        NotEnoughMiniCoinCharge(btnName, cost)
      end
    end
    
    StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, callback, cost)
  end
end

function VipEntrySellCtrl:InitMenulist()
  local count = #self.define.seqType
  self.view:InitMenulist(count)
  self:onSelectMenuItem(self.define.seqType[1])
end

function VipEntrySellCtrl:MenulistItemRender(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GButton")
  idx = idx + 1
  local data = self.define.seqType[idx]
  self.view:MenulistItemRender(obj, data)
  self:RegisterUIEventOnce(obj, UIEventType_Click, function()
    self:onSelectMenuItem(data)
    self:ComboBoxClick()
  end)
end

function VipEntrySellCtrl:onSelectMenuItem(data)
  self.model:SetSeqType(data.type)
  self.view:SetMenuHeadTitle(data)
  self:InitListView()
end

function VipEntrySellCtrl:ComboBoxClick(obj, context)
  local ctl = self.view.widgets.comboBox.ctrl
  local selectid = ctl:getSelectedIndex()
  if selectid == 0 then
    ctl:setSelectedIndex(1)
  else
    ctl:setSelectedIndex(0)
  end
end
