local BuySkinMsgBoxCtrl = Class("BuySkinMsgBoxCtrl", ClassList.UIBaseCtrl)

function BuySkinMsgBoxCtrl:Create(param)
  return ClassList.BuySkinMsgBoxCtrl.new(param)
end

function BuySkinMsgBoxCtrl:Init(param)
  self.super:Init(param)
  self.selectDiscountData = nil
  self.define.costId = {coin = 10002, bean = 10000}
end

function BuySkinMsgBoxCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function BuySkinMsgBoxCtrl:Refresh()
  self.super:Refresh()
  local parm = self.model:GetIncomingParam() and self.model:GetIncomingParam().parm or nil
  self.view:RefreshMsgView(parm.title, parm.note, parm.costNum, parm.replaceId)
  GetInst("SkinDiscountManager"):SortSkinDiscountByCost(parm.costNum)
  local dicountData = GetInst("SkinDiscountManager"):GetSkinDiscountData()
  local discountLength = #dicountData
  if 0 < discountLength then
    self.view:ShowCombobox()
    self.selectDiscountData = dicountData[1]
  end
  if 1 < discountLength then
    self.view:ListViewEnale()
    self.view.widgets.comboxboxList:setNumItems(discountLength)
    self.view.widgets.comboxboxList:setViewHeight(50 * discountLength)
  end
  local bgHight = 0 < discountLength and 408 or 358
  self.view.widgets.bg:setHeight(bgHight)
  self.view:ComboxboxListSelect(self.selectDiscountData)
end

function BuySkinMsgBoxCtrl:Reset()
  self.super:Reset()
end

function BuySkinMsgBoxCtrl:FGUIHandleEvent(eventName)
end

function BuySkinMsgBoxCtrl:Button_closeClick()
  local param = self.model:GetIncomingParam() and self.model:GetIncomingParam().parm or nil
  if param and param.callback then
    threadpool:work(function()
      param.callback("close", param.callback_data)
    end)
  end
  GetInst("MiniUIManager"):CloseUI("BuySkinMsgBoxAutoGen")
end

function BuySkinMsgBoxCtrl:Button_cancelClick()
  local param = self.model:GetIncomingParam() and self.model:GetIncomingParam().parm or nil
  if param and param.callback then
    threadpool:work(function()
      param.callback("left", param.callback_data)
    end)
  end
  GetInst("MiniUIManager"):CloseUI("BuySkinMsgBoxAutoGen")
end

function BuySkinMsgBoxCtrl:Button_sureClick()
  local param = self.model:GetIncomingParam() and self.model:GetIncomingParam().parm or nil
  if not param then
    return
  end
  local isCostEnough = self:IsCostEnough(param.replaceId)
  if isCostEnough and param.callback then
    threadpool:work(function()
      param.callback("right", param.callback_data)
    end)
  end
  GetInst("MiniUIManager"):CloseUI("BuySkinMsgBoxAutoGen")
end

function BuySkinMsgBoxCtrl:Button_discountClick()
  local isChecked = self.view.widgets.button_discount:isSelected()
  self.view.widgets.button_discount:setSelected(isChecked)
  self.view:RefreshDiscountNum(self.selectDiscountData)
end

function BuySkinMsgBoxCtrl:Button_comboboxClick()
  local isVisible = self.view.widgets.comboxbox:isVisible()
  self.view.widgets.comboxbox:setVisible(not isVisible)
  self.view.widgets.comboxboxIcon:setScaleY(isVisible and 1 or -1)
end

function BuySkinMsgBoxCtrl:ComboxboxListItemRenderer(comp, idx, obj)
  idx = idx + 1
  local dicountData = GetInst("SkinDiscountManager"):GetSkinDiscountData()
  if not dicountData or next(dicountData) == nil then
    return
  end
  self.view:ComboxboxListItemRenderer(obj, dicountData[idx])
  local item = tolua.cast(obj, "miniui.GComponent")
  self:RemoveListener(item)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
    self.selectDiscountData = dicountData[idx]
    self.view:ComboxboxListSelect(dicountData[idx], idx)
    self.view.widgets.comboxbox:setVisible(false)
  end)
  item:setCustomData({
    eventKey = tonumber(key)
  })
end

function BuySkinMsgBoxCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function BuySkinMsgBoxCtrl:IsCostEnough(costId)
  costId = costId or 0
  local isEnough = false
  local discountId, needNum = GetInst("SkinDiscountManager"):GetSkinDiscountId()
  local hasNum = 0
  local costName = ""
  local costTypeDef = self.define.costType
  if costId == self.define.costId.coin then
    hasNum = AccountManager:getAccountData():getMiniCoin()
  elseif costId == self.define.costId.bean then
    hasNum = AccountManager:getAccountData():getMiniBean()
  else
    hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
  end
  if needNum > hasNum then
    if costId == self.define.costId.coin then
      local lackNum = needNum - hasNum
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(453, cost, buyNum)
      
      local function callback(btnName, cost)
        if btnName == "right" then
          NotEnoughMiniCoinCharge(btnName, cost)
        end
      end
      
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, callback, cost)
    elseif costId == self.define.costId.bean then
      ShowGameTips(GetS(4775), 3)
      getglobal("BeanConvertFrame"):Show()
    end
    GetInst("MiniUIManager"):CloseUI("BuySkinMsgBoxAutoGen")
    isEnough = false
  else
    isEnough = true
  end
  return isEnough
end
