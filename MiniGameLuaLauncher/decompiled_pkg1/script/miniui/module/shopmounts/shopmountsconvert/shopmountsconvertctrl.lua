local shopMountsConvertCtrl = Class("shopMountsConvertCtrl", ClassList.UIBaseCtrl)

function shopMountsConvertCtrl:Create(param)
  return ClassList.shopMountsConvertCtrl.new(param)
end

function shopMountsConvertCtrl:Init(param)
  self.super:Init(param)
  self.selectList = {}
  self.convertNum = 0
  self.define.HorseFragmetType = {general = 10031, senior = 10032}
end

function shopMountsConvertCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(5100)
  self.view.root:makeFullScreen()
  self:LoadShopMounts()
  local param = self.model:GetIncomingParam()
  self.view:SetHorsePointText(param.type)
end

function shopMountsConvertCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  standReportEvent("22", "SHOP_FRAME_CONVERT", "-", "view")
  if param and param.type == 1 then
    standReportEvent("22", "SHOP_FRAME_CONVERT", "LowerConvert", "view")
  else
    standReportEvent("22", "SHOP_FRAME_CONVERT", "SeniorConvert", "view")
  end
end

function shopMountsConvertCtrl:Reset()
  self.super:Reset()
end

function shopMountsConvertCtrl:FGUIHandleEvent(eventName)
end

function shopMountsConvertCtrl:LoadShopMounts()
  local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
  local horseIdList = ShopMountsCtr and ShopMountsCtr.model:GetRideHorseIdList() or {}
  self.model:SetRideHorseIdList(horseIdList)
  self.model:SetAllFullhorseId()
  local fullIdList = self.model:GetAllFullhorseId()
  local param = self.model:GetIncomingParam()
  if param.itemId then
    for key, value in pairs(fullIdList) do
      if value.itemId == param.itemId then
        self.selectList[key] = value
      end
    end
    self:ShowConvertInfo()
  end
  local len = #fullIdList
  if 0 < len then
    self.view.widgets.fragmentList:setNumItems(len)
    self.view.widgets.buttonJump:setVisible(false)
  else
    self.view.widgets.buttonJump:setVisible(true)
  end
end

function shopMountsConvertCtrl:OkBtnClick()
  local param = self.model:GetIncomingParam()
  if param and param.type == 1 then
    standReportEvent("22", "SHOP_FRAME_CONVERT", "LowerConvert", "click")
  else
    standReportEvent("22", "SHOP_FRAME_CONVERT", "SeniorConvert", "click")
  end
  if self.convertNum <= 0 then
    ShowGameTips(GetS(30706))
    return
  end
  local itemIdList = {}
  for key, value in pairs(self.selectList) do
    table.insert(itemIdList, value.itemId)
  end
  local this = self
  threadpool:work(function()
    local code, result = AccountManager:getAccountData():notifyServerConvertHorse(itemIdList)
    if code == ErrorCode.OK then
      if AccountManager.data_update then
        AccountManager:data_update()
      end
      threadpool:wait(0.5)
      local param = this.model:GetIncomingParam()
      local itemId = param.type == 1 and self.define.HorseFragmetType.general or self.define.HorseFragmetType.senior
      SetGameRewardFrameInfo(GetS(30712), {
        {
          id = itemId,
          num = this.convertNum
        }
      }, "")
      if GetInst("UIManager"):GetCtrl("ShopMounts") then
        GetInst("UIManager"):GetCtrl("ShopMounts"):RefresCommonFragmentText()
      end
      GetInst("MiniUIManager"):CloseUI("shopMountsConvertAutoGen")
    else
      local errMsg = ""
      local errStringID = t_ErrorCodeToString[code]
      if errStringID then
        errMsg = GetS(errStringID)
      else
        errMsg = string.format("\229\143\145\231\148\159\228\186\134\230\156\170\231\159\165\233\148\153\232\175\175[%d]", code)
      end
      ShowGameTips(errMsg, 3)
    end
  end)
end

function shopMountsConvertCtrl:ButtonCloseClick()
  GetInst("MiniUIManager"):CloseUI("shopMountsConvertAutoGen")
end

function shopMountsConvertCtrl:ButtonHelpClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(4765),
    textContent = GetS(30713)
  })
  standReportEvent("22", "SHOP_FRAME_CONVERT", "ConvertRule", "click")
end

function shopMountsConvertCtrl:FragmentListItemRenderer(comp, idx, obj)
  local HorseIdList = self.model:GetAllFullhorseId()
  if not HorseIdList[idx + 1] or next(HorseIdList[idx + 1]) == nil then
    return
  end
  self.view:FragmentItemRenderer(obj, idx + 1, HorseIdList[idx + 1], self.selectList[idx + 1])
end

function shopMountsConvertCtrl:FragmentListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local fragmentList = self.view.widgets.fragmentList
  local gird_index = fragmentList:getChildIndex(item) + 1
  local itemIndex = fragmentList:childIndexToItemIndex(gird_index) or 1
  local item2 = tolua.cast(item, "miniui.GButton")
  local selIcon = item2:getChild("n27")
  selIcon:setVisible(not selIcon:isVisible())
  local HorseIdList = self.model:GetAllFullhorseId()
  if selIcon:isVisible() then
    self.selectList[itemIndex] = HorseIdList[itemIndex]
  else
    self.selectList[itemIndex] = nil
  end
  self:ShowConvertInfo()
end

function shopMountsConvertCtrl:ShowConvertInfo()
  local sum = 0
  local specialSum = 0
  local ratio = 1
  local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
  if not ShopMountsCtr then
    return
  end
  for key, value in pairs(self.selectList) do
    local canConvert, itemDef = ShopMountsCtr.model:GetConvertItemInfo(value.itemId)
    if value.itemId == self.define.HorseFragmetType.general then
      if canConvert then
        local cur = math.floor(value.itemNum / itemDef.ItemNum)
        sum = sum + cur
      end
    else
      specialSum = specialSum + value.itemNum
      ratio = itemDef.ItemNum
    end
  end
  self.convertNum = sum + math.floor(specialSum / ratio)
  if 0 < self.convertNum then
    self.view.widgets.convertNum:setVisible(true)
    self.view.widgets.convertNum:setText("X" .. self.convertNum)
  else
    self.view.widgets.convertNum:setVisible(false)
  end
end

function shopMountsConvertCtrl:ButtonJumpClick()
  GetInst("MiniUIManager"):CloseUI("shopMountsConvertAutoGen")
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.gashapon, nil, {
    subTabType = shoptabDta.mountsMall
  })
end
