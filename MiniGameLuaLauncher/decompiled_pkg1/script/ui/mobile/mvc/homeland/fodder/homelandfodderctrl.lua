local HomelandFodderCtrl = Class("HomelandFodderCtrl", ClassList.UIBaseCtrl)
F12_RELOAD("HomelandFodder")

function HomelandFodderCtrl:Create(param)
  return ClassList.HomelandFodderCtrl.new(param)
end

function HomelandFodderCtrl:Init(param)
  self.define.maxShortcutNum = 8
  self.define.GoodsGridColumn = 6
  self.define.typeMaxNum = 3
  self.define.subTypeMaxNum = 6
  self.define.maxTypeNum = 5
  self.define.maxMaterialType = 10
  self.define.moneyPath = {
    "ui/mobile/texture2/common_icon/minicoin.png",
    "ui/mobile/texture2/common_icon/icon10012.png",
    "ui/mobile/texture2/common_icon/minibean.png",
    "ui/mobile/texture2/common_icon/icon10009.png"
  }
  self.define.MineralType = 1
  self.define.CreateTypeInfo = {}
  self.define.CreateGoodsInfo = {}
  self.define.TabInfo = {}
  self.define.minListNum = 30
end

function HomelandFodderCtrl:Start()
  self:Register()
end

function HomelandFodderCtrl:InitTabData()
  self.define.CreateTypeInfo = {}
  self.define.CreateGoodsInfo = {}
  local param = self.model:GetIncomingParam()
  self:getInfo(param.id or GetInst("HomeLandConfig").define.interfaceIdCfg.Fodder)
end

function HomelandFodderCtrl:getInfo(type)
  local info = GetInst("HomeLandConfig"):GetHomeItemTab(type)
  self.define.CreateTypeInfo = {}
  local ret = {}
  for k, v in ipairs(info) do
    for m, n in ipairs(v.subTab) do
      ret[#ret + 1] = n
    end
  end
  for key, value in ipairs(ret) do
    local t = {
      name = GetS(value.nameid),
      id = value.id
    }
    self.define.CreateTypeInfo[#self.define.CreateTypeInfo + 1] = t
  end
  for k, v in ipairs(self.define.CreateTypeInfo) do
    self:getInfoByType(v)
  end
  self.view:setViewTitle(info[1].firstTabName)
  if type == GetInst("HomeLandConfig").define.interfaceIdCfg.Fodder then
    self.view:setContentTitle(GetS(40088))
    self.view:setBubbleDesText(GetS(43016))
  else
    self.view:setContentTitle(GetS(40085))
    self.view:setBubbleDesText(GetS(43007))
  end
  local def = MonsterCsv:get(OpenDialogueByItemID)
  if def and def.Icon then
    self.view:updateIcon(def.Icon)
  end
end

function HomelandFodderCtrl:getInfoByType(t, index)
  local createGoodsData = GetInst("HomeLandConfig"):GetHomeProducerItemDef(t.id)
  if index then
    self.define.CreateGoodsInfo[index] = createGoodsData
  else
    self.define.CreateGoodsInfo[#self.define.CreateGoodsInfo + 1] = createGoodsData
  end
end

function HomelandFodderCtrl:Refresh()
  self:initAllTabTypeInfo()
  self.model:Reset()
  self.view:Refresh()
  self:InitTabData()
  self:ViewBuringPoint()
  self:onHandleTypeChange(1)
end

function HomelandFodderCtrl:ViewBuringPoint()
  local homeCoin = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
  local miniCoin = AccountManager:getAccountData():getMiniCoin()
  local param = self.model:GetIncomingParam()
  if param.id == GetInst("HomeLandConfig").define.interfaceIdCfg.Fodder then
    standReportEvent(630, "MINI_MY_HOMELAND_FODDER_TOP", "-", "view")
    standReportEvent(630, "MINI_MY_HOMELAND_FODDER_TOP", "MiniCoin", "view", {standby1 = miniCoin})
    standReportEvent(630, "MINI_MY_HOMELAND_FODDER_TOP", "HomelandCoin", "view", {standby1 = homeCoin})
    standReportEvent(630, "MINI_MY_HOMELAND_FODDER_TOP", "Close", "view")
    standReportEvent(630, "MINI_MY_HOMELAND_FODDER_MAKING", "-", "view")
  else
    standReportEvent(629, "MINI_MY_HOMELAND_MANURE_TOP", "-", "view")
    standReportEvent(629, "MINI_MY_HOMELAND_MANURE_TOP", "MiniCoin", "view", {standby1 = miniCoin})
    standReportEvent(629, "MINI_MY_HOMELAND_MANURE_TOP", "HomelandCoin", "view", {standby1 = homeCoin})
    standReportEvent(629, "MINI_MY_HOMELAND_MANURE_TOP", "Close", "view")
    standReportEvent(629, "MINI_MY_HOMELAND_MANURE_MAKING", "-", "view")
  end
end

function HomelandFodderCtrl:Reset()
  UIEndDrag("MousePickItem")
end

function HomelandFodderCtrl:HandleEvent()
end

function HomelandFodderCtrl:OnHide()
  UIEndDrag("MousePickItem")
end

function HomelandFodderCtrl:OnClick()
end

function HomelandFodderCtrl:HomelandFodderCloseBtn_OnClick()
  GetInst("UIManager"):Close("HomelandFodder")
  local param = self.model:GetIncomingParam()
  if param.id == GetInst("HomeLandConfig").define.interfaceIdCfg.Fodder then
    standReportEvent(630, "MINI_MY_HOMELAND_FODDER_TOP", "Close", "click")
  else
    standReportEvent(629, "MINI_MY_HOMELAND_MANURE_TOP", "Close", "click")
  end
end

function HomelandFodderCtrl:initAllTabTypeInfo()
  local ret = {}
  local num = DefMgr:getHomeTabDefNum()
  for i = 1, num do
    local def = DefMgr:getHomeTabDefByIndex(i - 1)
    if def then
      local param = {}
      param.firstTab = def.FirstTab_ID
      param.firstTabIcon = def.FirstTab_Icon
      param.firstTabName = def.FirstTab_Name or 0
      param.secondTabType = def.SecondTabType or 0
      param.subTab = {}
      for j = 1, 5 do
        if 0 < def["SecondTab" .. j .. "_TypeID"] then
          table.insert(param.subTab, {
            id = def["SecondTab" .. j .. "_TypeID"],
            icon = def["SecondTab" .. j .. "_Icon"],
            nameid = def["SecondTab" .. j .. "_Name"] or 0
          })
        end
      end
      table.insert(ret, param)
    end
  end
  self.define.TabInfo = ret
end

function HomelandFodderCtrl:sortGoods(idx)
  local retCan = {}
  local retNot = {}
  local retLock = {}
  local newRet = {}
  for k, v in ipairs(self.define.CreateGoodsInfo[idx] or {}) do
    if v.UnlockType ~= 2 or v.lock == 0 then
      newRet[#newRet + 1] = v
    end
  end
  self.define.CreateGoodsInfo[idx] = newRet
  for k, v in ipairs(self.define.CreateGoodsInfo[idx] or {}) do
    local state = 0
    if self.view:IsItemUnLock(v) then
      for i = 1, self.define.maxMaterialType do
        local IDKey = "Material" .. i .. "_ID"
        local numKey = "Material" .. i .. "_NUM"
        if v[IDKey] and 0 < v[IDKey] and v[numKey] and 0 < v[numKey] then
          local nowNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(v[IDKey])
          if nowNum < v[numKey] then
            state = 1
            break
          end
        end
      end
    else
      state = 2
    end
    v.state = state
    if state == 0 then
      retCan[#retCan + 1] = v
    elseif state == 1 then
      retNot[#retNot + 1] = v
    elseif state == 2 then
      retLock[#retLock + 1] = v
    end
  end
  self.define.CreateGoodsInfo[idx] = {}
  for k, v in ipairs(retCan) do
    self.define.CreateGoodsInfo[idx][#self.define.CreateGoodsInfo[idx] + 1] = v
  end
  for k, v in ipairs(retNot) do
    self.define.CreateGoodsInfo[idx][#self.define.CreateGoodsInfo[idx] + 1] = v
  end
  for k, v in ipairs(retLock) do
    self.define.CreateGoodsInfo[idx][#self.define.CreateGoodsInfo[idx] + 1] = v
  end
  local num = #self.define.CreateGoodsInfo[idx]
  if 0 < num and num < self.define.minListNum then
    for i = num + 1, self.define.minListNum do
      self.define.CreateGoodsInfo[idx][#self.define.CreateGoodsInfo[idx] + 1] = {}
    end
  end
  for k, v in ipairs(self.define.CreateGoodsInfo) do
    for key, value in ipairs(v) do
      value.createNum = self:canCreate(v, key)
    end
  end
end

function HomelandFodderCtrl:GoodsType_OnClick()
  local typeIndex = this:GetClientID()
  print("HomelandFodderCtrl:GoodsType_OnClick() typeIndex = " .. typeIndex .. "   curSelectType = " .. self.model:GetByKey("curSelectType"))
  if typeIndex == self.model:GetByKey("curSelectType") then
    return
  end
  UIEndDrag("MousePickItem")
  self:onHandleTypeChange(typeIndex)
end

function HomelandFodderCtrl:onHandleTypeChange(idx)
  self.view:resetGoodsList()
  self.model:SetByKey("batchNum", 1)
  self.view:updateBatchNum(1)
  self.model:SetByKey("curSelectType", idx)
  self.model:SetByKey("curSelectItemIdx", 1)
  self.view:updateTypeBtnState(idx)
  if self.model:isGetLockStatus(idx) then
    self:ShowGoodsList()
  else
    self:getGoodsUnlockData()
  end
end

function HomelandFodderCtrl:ShowGoodsList()
  local idx = self.model:GetByKey("curSelectType")
  local data = self.model:getSelectGoodsData()
  self.view:updateGoodsGrid(data)
  if data and next(data) then
    self:onHandleGridClick(1, true)
  else
    self:onHandleGridClick(0, true)
  end
end

function HomelandFodderCtrl:HomelandNormalGridButton_OnClick()
  local itemIdx = this:GetClientID()
  self:onHandleGridClick(itemIdx + 1)
end

function HomelandFodderCtrl:onHandleGridClick(id, ignoreSame)
  local oldItemIdx = self.model:GetByKey("curSelectIndex")
  local curShowData = self.model:getSelectGoodsData()
  local data = curShowData[id] or {}
  if data and data.createNum == -1 then
    return
  end
  if oldItemIdx == id and not ignoreSame then
    return
  elseif oldItemIdx ~= id then
    self.model:SetByKey("batchNum", 1)
    self.view:updateBatchNum(1)
  end
  if data then
    self.model:SetByKey("curSelectIndex", id)
    self.view:showSelectGoods(data, id, oldItemIdx, self.model:GetByKey("batchNum"))
    self.view:UpdateOwnNum(data.ItemID)
  end
end

function HomelandFodderCtrl:HomelandFodderGrid_tableCellAtIndex(tableView, index)
  local showData = self.model:getSelectGoodsData() or {}
  local data = showData[index + 1]
  local itemIdx = self.model:GetByKey("curSelectIndex")
  local cell = self.view:UpdateGoodsGridCell_UI(index, itemIdx, data)
  return cell
end

function HomelandFodderCtrl:HomelandFodderGrid_numberOfCellsInTableView(tableView)
  return #(self.model:getSelectGoodsData() or {})
end

function HomelandFodderCtrl:HomelandFodderGrid_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, self.define.GoodsGridColumn)
  return colidx * 84, 5, 78, 78
end

function HomelandFodderCtrl:HomelandFodderGrid_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomelandFodderCtrl:HomelandNormalGridButtonTemplate_OnClick(btnObj)
  if btnObj then
    this = btnObj
  end
  local itemIdx = this:GetClientID()
  self:onHandleGridClick(itemIdx + 1)
end

function HomelandFodderCtrl:HomelandNormalGridButtonTemplate_OnMouseDown_PC()
  UIEndDrag("MousePickItem")
end

function HomelandFodderCtrl:HomelandNormalGridButtonTemplate_OnMouseDown()
end

function HomelandFodderCtrl:HomelandNormalGridButtonTemplate_OnMouseUp()
end

function HomelandFodderCtrl:HomelandNormalGridButtonTemplate_OnMouseDownUpdate()
end

function HomelandFodderCtrl:HomelandNormalGridButtonTemplate_OnMouseUp_PC()
end

function HomelandFodderCtrl:HomelandNormalGridButtonTemplate_OnMouseEnter_PC()
end

function HomelandFodderCtrl:HomelandNormalGridButtonTemplate_OnMouseLeave_PC()
end

function HomelandFodderCtrl:OnCreateBtnClick()
  local t = self.model:GetByKey("curSelectType")
  local data = self.model:getSelectGoodsData()
  local idx = self.model:GetByKey("curSelectIndex")
  local batchNum = self.model:GetByKey("batchNum")
  if batchNum <= self:canCreate(data, idx) then
    local data = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data[idx].ItemID)
    if data == nil then
      return
    end
    local costNum = data.CostNum * batchNum
    local costType = data.CostType
    local isSatisfy = false
    local hasNum = 0
    local str = ""
    if costType == 0 then
    elseif costType == 1 then
      hasNum = AccountManager:getAccountData():getMiniCoin()
      str = GetS(41011)
    elseif costType == 2 then
      hasNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
      str = GetS(41012)
    elseif costType == 3 then
      hasNum = AccountManager:getAccountData():getMiniBean()
      str = GetS(41013)
    elseif costType == 4 then
      hasNum = AccountManager:getAccountData():getADPoint()
      str = GetS(41014)
    end
    if costType ~= 0 then
      if costNum <= hasNum then
        isSatisfy = true
      else
        ShowGameTipsWithoutFilter(str, 3)
        return
      end
    else
      isSatisfy = true
    end
    if isSatisfy then
      local items = self:getMaterialData(data, batchNum)
      local costitems_list = ""
      local removeItems = {}
      for k, v in pairs(items) do
        local ok, list = GetInst("HomeLandDataManager"):GetBackpackCostList(v.id, v.num)
        if 0 < #list then
          local backpackType = GetInst("HomeLandDataManager"):GetBackpackTypeInByItemId(v.id)
          for k, v in pairs(list or {}) do
            if backpackType == GetInst("HomeLandDataManager").define.backpackType.CreateType then
              table.insert(removeItems, {
                id = v.itemid,
                num = v.num,
                sid = v.sid
              })
            else
              table.insert(removeItems, {
                item_id = v.itemid,
                goods_num = v.num,
                goods_id = v.sid
              })
            end
            if costitems_list == "" then
              costitems_list = v.sid .. "," .. v.itemid .. "," .. v.num
            else
              costitems_list = costitems_list .. "," .. v.sid .. "," .. v.itemid .. "," .. v.num
            end
          end
        end
      end
      resetLogIdAndSceneId()
      local param = self.model:GetIncomingParam()
      if param.id == GetInst("HomeLandConfig").define.interfaceIdCfg.Fodder then
        standReportEvent(630, "MINI_MY_HOMELAND_FODDER_MAKING", "FodderMaking", "click", {
          standby1 = data.ItemID,
          standby2 = batchNum
        })
      else
        standReportEvent(629, "MINI_MY_HOMELAND_MANURE_MAKING", "ManureMaking", "click", {
          standby1 = data.ItemID,
          standby2 = batchNum
        })
      end
      GetInst("HomeLandService"):ReqProducerAsk(data.ItemID, costitems_list, removeItems, "fodder", costType, costNum, batchNum)
    end
  else
    local data = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data[idx].ItemID)
    if data == nil then
      return
    end
    ShowGameTipsWithoutFilter(GetS(41058))
  end
end

function HomelandFodderCtrl:canCreate(data, idx)
  local createNum = -1
  if data and idx and data[idx] then
    data = data[idx]
    for i = 1, self.define.maxMaterialType do
      local IDKey = "Material" .. i .. "_ID"
      local numKey = "Material" .. i .. "_NUM"
      if data[IDKey] and 0 < data[IDKey] and data[numKey] and 0 < data[numKey] then
        local nowNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data[IDKey])
        local num = math.floor(nowNum / data[numKey])
        if createNum > num or createNum == -1 then
          createNum = num
        end
      end
    end
  end
  return createNum
end

function HomelandFodderCtrl:getMaterialData(data, batchNum)
  local ret = {}
  for i = 1, self.define.maxMaterialType do
    local IDKey = "Material" .. i .. "_ID"
    local numKey = "Material" .. i .. "_NUM"
    if data[IDKey] and 0 < data[IDKey] and data[numKey] and 0 < data[numKey] then
      ret[#ret + 1] = {
        id = data[IDKey],
        num = data[numKey] * batchNum
      }
    end
  end
  return ret
end

function HomelandFodderCtrl:OnNotifyProducerSucceed(data, userdata)
  local t_GetItems = {}
  for k, v in pairs(data.building_bag_items) do
    table.insert(t_GetItems, {
      id = v.id,
      num = v.num
    })
  end
  for k, v in pairs(data.playing_bag_items) do
    table.insert(t_GetItems, {
      id = v.item_id,
      num = v.goods_num
    })
  end
  local succ = "0"
  if 0 < #t_GetItems then
    succ = "1"
    for k, v in ipairs(t_GetItems) do
      local itemDef = ItemDefCsv:get(v.id)
      if itemDef then
        ShowGameTipsWithoutFilter(GetS(41057, itemDef.Name, data.exp or 0), 3)
      end
    end
  end
  local t = self.model:GetByKey("curSelectType")
  self:UpdateManorCoin()
  for i = 1, #self.define.CreateTypeInfo do
    self:sortGoods(i)
  end
  local data = self.model:getSelectGoodsData()
  local idx = self.model:GetByKey("curSelectIndex")
  if data and data[idx] then
    self.view:updateGoodsGrid(data)
    self:onHandleGridClick(idx, true)
  end
end

function HomelandFodderCtrl:getGoodsUnlockData()
  local data = self.model:getSelectGoodsData()
  local idx = self.define.CreateTypeInfo and self.define.CreateTypeInfo[self.model:GetByKey("curSelectType")]
  if 0 < #data and idx then
    GetInst("HomeLandService"):ReqProducerInfo(idx.id, "fodder")
  else
    self:sortGoods(idx)
    self:ShowGoodsList()
  end
end

function HomelandFodderCtrl:OnNotifyUnlockDataComplete(data, userdata)
  if not data or not userdata.subType then
    return
  end
  local idx = -1
  for k, v in ipairs(self.define.CreateTypeInfo) do
    if v.id == userdata.subType then
      idx = k
      break
    end
  end
  if 0 < idx then
    self.model:setGetLockStatus(idx)
    for m, n in ipairs(self.define.CreateGoodsInfo[idx] or {}) do
      if n.UnlockType == 2 then
        local isFind = false
        for x, y in ipairs(data[userdata.subType] or {}) do
          if n.ItemID == y then
            isFind = true
            break
          end
        end
        if isFind then
          n.lock = 0
        else
          n.lock = 1
        end
      else
        n.lock = 0
      end
    end
    self:sortGoods(idx)
    self:ShowGoodsList()
  end
end

function HomelandFodderCtrl:HomelandFodderMaterial_OnMouseDown()
  local data = self.model:getSelectGoodsData()
  local idx = self.model:GetByKey("curSelectIndex")
  if data and data[idx] then
    local id = this:GetClientID()
    local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data[idx].ItemID)
    local materialID = producerDef["Material" .. id .. "_ID"]
    SetMTipsInfo(-1, this:GetName(), true, materialID)
  end
end

function HomelandFodderCtrl:HomelandFodderMaterial_OnMouseUp()
  local data = self.model:getSelectGoodsData()
  if data then
    HideMTipsInfo()
  end
end

function HomelandFodderCtrl:HomelandFodderMaterial_OnMouseEnter_PC()
  local data = self.model:getSelectGoodsData()
  local idx = self.model:GetByKey("curSelectIndex")
  if data and data[idx] then
    local id = this:GetClientID()
    local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data[idx].ItemID)
    local materialID = producerDef["Material" .. id .. "_ID"]
    SetMTipsInfo(-1, this:GetName(), true, materialID)
  end
end

function HomelandFodderCtrl:HomelandFodderMaterial_OnMouseLeave_PC()
  local data = self.model:getSelectGoodsData()
  if data then
    HideMTipsInfo()
  end
end

function HomelandFodderCtrl:HomelandFodderMaterial_OnClick_PC()
end

function HomelandFodderCtrl:Register()
  self:AddGameEvent()
end

function HomelandFodderCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
end

function HomelandFodderCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GIE_MINICOIN_CHANGE" then
    self.view:ShowMiniCoinAnim()
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  end
end

function HomelandFodderCtrl:UpdateManorCoin()
  self.view:ShowManorCoinAnim()
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
end

function HomelandFodderCtrl:OnSubNumClick()
  local nowNum = self.model:GetByKey("batchNum")
  if 1 < nowNum then
    nowNum = nowNum - 1
    self.model:SetByKey("batchNum", nowNum)
    self.view:updateBatchNum(nowNum)
    local oldItemIdx = self.model:GetByKey("curSelectIndex")
    self:onHandleGridClick(oldItemIdx, true)
  end
end

function HomelandFodderCtrl:OnAddNumClick()
  local nowNum = self.model:GetByKey("batchNum")
  nowNum = nowNum + 1
  self.model:SetByKey("batchNum", nowNum)
  self.view:updateBatchNum(nowNum)
  local oldItemIdx = self.model:GetByKey("curSelectIndex")
  self:onHandleGridClick(oldItemIdx, true)
end

function HomelandFodderCtrl:Edit_OnFocusLost()
  local nowNum = self.view:UpdateEdit()
  self.model:SetByKey("batchNum", nowNum)
  local oldItemIdx = self.model:GetByKey("curSelectIndex")
  self:onHandleGridClick(oldItemIdx, true)
end

function HomelandFodderCtrl:OnMaxBtnClick()
  local curShowData = self.model:getSelectGoodsData()
  local id = self.model:GetByKey("curSelectIndex")
  local data = curShowData[id] or {}
  if data then
    local maxNum = data.createNum
    if not maxNum or maxNum < 1 then
      maxNum = 1
    end
    self.model:SetByKey("batchNum", maxNum)
    self.view:updateBatchNum(maxNum)
    self:onHandleGridClick(id, true)
  end
end

function HomelandFodderCtrl:OwnNumLayer_OnClick()
  local oldItemIdx = self.model:GetByKey("curSelectIndex")
  local curShowData = self.model:getSelectGoodsData()
  local data = curShowData[oldItemIdx] or {}
  if data then
    local itemDef = ItemDefCsv:get(data.ItemID)
    local ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data.ItemID)
    if itemDef then
      ShowGameTipsWithoutFilter(GetS(41574, itemDef.Name, ownNum))
    end
  end
end

function HomelandFodderCtrl:getMaterialTypeStr(itemID)
  if type(itemID) == "number" and 0 < itemID then
    local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemID)
    if homeItemDef then
      local materialType = homeItemDef.ItemType or 0
      for _, v in ipairs(self.define.TabInfo) do
        for _, value in ipairs(v.subTab or {}) do
          if value.id and value.id == materialType then
            return GetS(value.nameid or 0) or ""
          end
        end
      end
    end
  end
  return ""
end

function HomelandFodderCtrl:MiniCoinBtnClicked()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge)
  local miniCoin = AccountManager:getAccountData():getMiniCoin()
  local param = self.model:GetIncomingParam()
  if param.id == GetInst("HomeLandConfig").define.interfaceIdCfg.Fodder then
    standReportEvent(630, "MINI_MY_HOMELAND_FODDER_TOP", "MiniCoin", "click", {standby1 = miniCoin})
  else
    standReportEvent(629, "MINI_MY_HOMELAND_MANURE_TOP", "MiniCoin", "click", {standby1 = miniCoin})
  end
end
