local exchangeStoreCtrl = Class("exchangeStoreCtrl", ClassList.UIBaseCtrl)

function exchangeStoreCtrl:Create(param)
  return ClassList.exchangeStoreCtrl.new(param)
end

function exchangeStoreCtrl:Init(param)
end

function exchangeStoreCtrl:Start()
end

function exchangeStoreCtrl:Refresh()
  self.view.widgets.txtGrouponDesc:setText(GetS(1001419))
  self.view.widgets.txtGrouponNum:setText("x" .. GetInst("developerDataMgr"):GetExchangeNum())
  self.view.widgets.exchangeList:setNumItems(GetInst("developerDataMgr"):getStoreLen())
  self.exchangeTime = 0
end

function exchangeStoreCtrl:RefreshList()
  self.view.widgets.exchangeList:setNumItems(GetInst("developerDataMgr"):getStoreLen())
end

function exchangeStoreCtrl:Reset()
end

function exchangeStoreCtrl:FGUIHandleEvent(eventName)
end

function exchangeStoreCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("exchangeStoreAutoGen")
end

function exchangeStoreCtrl:ExchangeListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local exchangeData = GetInst("developerDataMgr"):getStoreConfig()[index]
  local item = tolua.cast(obj, "miniui.GComponent")
  local loaderProp = item:getChild("loaderProp")
  local txtNum = item:getChild("txtNum")
  local btnBuy = item:getChild("btnBuy")
  local btnBuyNum = btnBuy:getChild("n2")
  local txtPropName = item:getChild("txtPropName")
  local itemDef = DefMgr:getItemDef(exchangeData.items[1].id)
  txtPropName:setText(itemDef.Name)
  txtNum:setText("x" .. exchangeData.items[1].num)
  btnBuyNum:setText(exchangeData.price)
  local tex = MiniuiGetItemIconTexture(itemDef.ID)
  loaderProp:setTexture(tex)
  if exchangeData.limit == 1 then
    if exchangeData.haveSkin and exchangeData.haveSkin == 1 then
      local btn = btnBuy:getController("button")
      btn:setSelectedIndex(2)
      btnBuy:getChild("n2"):setVisible(false)
      btnBuy:getChild("n3"):setVisible(false)
      btnBuy:setTouchable(false)
      return
    else
      local itemDef = DefMgr:getItemDef(exchangeData.items[1].id)
      if itemDef and itemDef.ShowId then
        local partDes = GetInst("ShopDataManager"):GetSkinPartDefById(itemDef.ShowId)
        if partDes.ownedTime == -1 then
          local btn = btnBuy:getController("button")
          btn:setSelectedIndex(2)
          btnBuy:getChild("n2"):setVisible(false)
          btnBuy:getChild("n3"):setVisible(false)
          btnBuy:setTouchable(false)
          return
        end
      end
    end
  end
  self:AddItemBtnsEvent(index, item, exchangeData)
end

function exchangeStoreCtrl:AddItemBtnsEvent(itemIdx, itemObj, taskData)
  itemObj:setCustomData(itemIdx)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("btnBuy"), UIEventType_Click, function(obj, context)
    self:OnBuyBtnClick(obj, context)
  end)
end

function exchangeStoreCtrl:OnBuyBtnClick(obj, context)
  local customData = obj:getParent():getCustomData()
  local exchangeData = GetInst("developerDataMgr"):getStoreConfig()[customData]
  if GetInst("developerDataMgr"):GetExchangeNum() < exchangeData.price then
    if GetInst("developerDataMgr"):GetActivityStage() == 1 then
      ShowGameTips(GetS(1001438))
    else
      ShowGameTips(GetS(1001439))
    end
    return
  end
  if self.exchangeTime == 0 then
    self.exchangeTime = getServerTime()
  else
    if (getServerTime() - self.exchangeTime) * 1000 < 1500 then
      ShowGameTips(GetS(1001553, 1.5))
      return
    end
    self.exchangeTime = getServerTime()
  end
  GetInst("developerDataMgr"):ReqExchangeProp(GetInst("developerDataMgr"):GetActivityType(), customData, 1, function()
    self.view.widgets.txtGrouponNum:setText(GetInst("developerDataMgr"):GetExchangeNum())
    if exchangeData.limit == 1 then
      exchangeData.haveSkin = 1
      if GetInst("ShopService") then
        GetInst("ShopService"):ReqOwnedPartInfo()
      end
      self:RefreshList()
    end
  end)
end
