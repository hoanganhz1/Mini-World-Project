local Specialty_mainView = Class("Specialty_mainView", ClassList.UIBaseView)

function Specialty_mainView:Create(param)
  return ClassList.Specialty_mainView.new(param)
end

function Specialty_mainView:Init(param)
  self.super:Init(param)
end

function Specialty_mainView:InitView()
  self.widgets.list_Specialty:setVirtual()
  self.widgets.list_Specialty:setNumItems(0)
end

function Specialty_mainView:ItemRenderer(obj, idx, itemData)
  local item = tolua.cast(obj, "miniui.GComponent")
  local c1 = item:getController("c1")
  local c2 = item:getController("c2")
  local geniusIcon = item:getChild("loader_specialty")
  local geniusName = item:getChild("title_info03")
  local lvBg = item:getChild("img_nobg")
  local lv = item:getChild("title_info01")
  local curLv = GetInst("GeniusMgr"):GetGeniusLvByType(itemData.GeniusType)
  local curGenius = GetInst("GeniusMgr"):GetCurGeniusType()
  item:setName(itemData.GeniusType)
  if itemData.GeniusType == curGenius then
    c1:setSelectedIndex(1)
    c2:setSelectedIndex(1)
    geniusIcon:setGrayed(false)
  else
    if curLv <= 0 then
      geniusIcon:setGrayed(true)
      c1:setSelectedIndex(2)
    else
      geniusIcon:setGrayed(false)
      c1:setSelectedIndex(0)
    end
    c2:setSelectedIndex(0)
  end
  local iconPath = GetInst("GeniusMgr"):GetGeniusIconByTypeAndLv(itemData.GeniusType, curLv)
  if iconPath then
    geniusIcon:setVisible(true)
    geniusIcon:setIcon(iconPath)
  else
    geniusIcon:setVisible(false)
  end
  geniusName:setText(itemData.GeniusName)
  if curLv <= 0 then
    lvBg:setVisible(false)
    lv:setVisible(false)
  else
    lvBg:setVisible(true)
    lv:setVisible(true)
    lv:setText("Lv" .. curLv)
  end
  if self.define.curOperateIdx == idx then
    self:UpdateSelectGeniusShow(item, idx, itemData)
  end
  local ani = item:getChild("n18")
  local canUpgrade = GetInst("GeniusMgr"):CheckGeniusCanUpgrade(itemData.GeniusType)
  if canUpgrade then
    ani:setVisible(true)
  else
    ani:setVisible(false)
  end
end

function Specialty_mainView:RefreshListShowAfterOp(opType, curOpGeniusData, lastOpGeniusData)
  local curGenius = GetInst("GeniusMgr"):GetCurGeniusType()
  local list = self.widgets.list_Specialty
  local allNum = list:numChildren()
  local opItem, opItemData
  for i = 1, allNum do
    local nodeItem = list:getChildAt(i - 1)
    if nodeItem then
      local gType = tonumber(nodeItem:getName())
      local itemData
      if curOpGeniusData and curOpGeniusData.GeniusType and curOpGeniusData.GeniusType >= 0 and gType == curOpGeniusData.GeniusType then
        itemData = curOpGeniusData
        opItemData = curOpGeniusData
        opItem = nodeItem
      elseif lastOpGeniusData and lastOpGeniusData.GeniusType and lastOpGeniusData.GeniusType >= 0 and gType == lastOpGeniusData.GeniusType then
        itemData = lastOpGeniusData
      end
      if itemData then
        local maxLv = GetInst("GeniusMgr"):GetGeniusMaxLvByType(itemData.GeniusType)
        local curLv = GetInst("GeniusMgr"):GetGeniusLvByType(itemData.GeniusType)
        local geniusIcon = nodeItem:getChild("loader_specialty")
        local lvBg = nodeItem:getChild("img_nobg")
        local lv = nodeItem:getChild("title_info01")
        local con1 = nodeItem:getController("c1")
        if itemData.GeniusType == curGenius then
          con1:setSelectedIndex(1)
          geniusIcon:setGrayed(false)
        elseif curLv <= 0 then
          geniusIcon:setGrayed(true)
          con1:setSelectedIndex(2)
        else
          geniusIcon:setGrayed(false)
          con1:setSelectedIndex(0)
        end
        local iconPath = GetInst("GeniusMgr"):GetGeniusIconByTypeAndLv(itemData.GeniusType, curLv)
        if iconPath then
          geniusIcon:setVisible(true)
          geniusIcon:setIcon(iconPath)
        else
          geniusIcon:setVisible(false)
        end
        if curLv <= 0 then
          lvBg:setVisible(false)
          lv:setVisible(false)
        else
          lvBg:setVisible(true)
          lv:setVisible(true)
          lv:setText("Lv" .. curLv)
        end
      end
      if opType == self.define.opTypeEnum.Upgrade then
        local ani = nodeItem:getChild("n18")
        local canUpgrade = GetInst("GeniusMgr"):CheckGeniusCanUpgrade(gType)
        if canUpgrade then
          ani:setVisible(true)
        else
          ani:setVisible(false)
        end
      end
    end
  end
  self:UpdateSelectGeniusShow(opItem, self.define.curOperateIdx, opItemData)
end

function Specialty_mainView:UpdateSelectGeniusShow(item, itemIdx, geniusData)
  if not item then
    return
  end
  local list = self.widgets.list_Specialty
  local allNum = list:numChildren()
  for i = 1, allNum do
    local nodeItem = list:getChildAt(i - 1)
    if nodeItem then
      local con = nodeItem:getController("c2")
      if con then
        if i == itemIdx then
          con:setSelectedIndex(1)
        else
          con:setSelectedIndex(0)
        end
      end
    end
  end
  local maxLv = GetInst("GeniusMgr"):GetGeniusMaxLvByType(geniusData.GeniusType)
  local curLv = GetInst("GeniusMgr"):GetGeniusLvByType(geniusData.GeniusType)
  local curData = GetInst("GeniusMgr"):GetOriginGeniusDefByTypeAndLv(geniusData.GeniusType, curLv)
  self.widgets.geniusName:setText(curData.GeniusName)
  local curDesc = "[color=#4D8483]" .. GetS(111323) .. ":[/color]" .. curData.GeniusDesc
  self.widgets.curLvDesc:setText(curDesc)
  local iconPath = GetInst("GeniusMgr"):GetGeniusIconByTypeAndLv(curData.GeniusType, curLv)
  if iconPath then
    self.widgets.geniusIcon:setVisible(true)
    self.widgets.geniusIcon:setIcon(iconPath)
  else
    self.widgets.geniusIcon:setVisible(false)
  end
  local costData = {}
  local nextLvData = GetInst("GeniusMgr"):GetOriginGeniusDefByTypeAndLv(curData.GeniusType, curLv + 1)
  if nextLvData then
    local nextDesc = "[color=#4D8483]" .. GetS(111324) .. ":[/color]" .. nextLvData.GeniusDesc
    self.widgets.nextLvDesc:setText(nextDesc)
    if 0 < nextLvData.ULConsume1ID and 0 < nextLvData.ULConsume1Num then
      local t = {}
      t.ID = nextLvData.ULConsume1ID
      t.Num = nextLvData.ULConsume1Num
      t.HasNum = GetInst("GeniusMgr"):GetCostItemHasNum(nextLvData.ULConsume1ID)
      table.insert(costData, t)
    end
    if 0 < nextLvData.ULConsume2ID and 0 < nextLvData.ULConsume2Num then
      local t = {}
      t.ID = nextLvData.ULConsume2ID
      t.Num = nextLvData.ULConsume2Num
      t.HasNum = GetInst("GeniusMgr"):GetCostItemHasNum(nextLvData.ULConsume2ID)
      table.insert(costData, t)
    end
  end
  local costIndex = #costData
  if curLv <= 0 then
    self.widgets.geniusIcon:setGrayed(true)
    self.widgets.geniusLv:setVisible(false)
    self.widgets.geniusController:setSelectedIndex(0)
  else
    if maxLv <= curLv then
      self.widgets.geniusIcon:setGrayed(false)
      self.widgets.geniusLv:setVisible(true)
      self.widgets.geniusController:setSelectedIndex(2)
      costIndex = 0
    else
      self.widgets.geniusIcon:setGrayed(false)
      self.widgets.geniusLv:setVisible(true)
      self.widgets.geniusController:setSelectedIndex(1)
    end
    local curGenius = GetInst("GeniusMgr"):GetCurGeniusType()
    local gType = geniusData.GeniusType
    if curGenius and 0 <= curGenius and gType and curGenius == gType then
      self.widgets.btn_OperateTitle:setText(GetS(111344))
    else
      self.widgets.btn_OperateTitle:setText(GetS(111343))
    end
  end
  self.widgets.geniusLv:setText("Lv" .. curLv)
  self.widgets.geniusCostController:setSelectedIndex(costIndex)
  self:UpdateCostShow(costData, curData.GeniusType, curLv)
end

function Specialty_mainView:SetCostNumString(uiNode, hasNum, costNum)
  if not uiNode then
    return
  end
  if costNum <= hasNum then
    uiNode:setText(hasNum .. "/" .. costNum)
  else
    uiNode:setText("[color=#ef2d2d]" .. hasNum .. "[/color]/" .. costNum)
  end
end

function Specialty_mainView:UpdateCostShow(costData, gType, gLv)
  if not costData then
    return
  end
  local num = #costData
  if num <= 0 then
    return
  end
  if num == 1 then
    local canExchange = GetInst("GeniusMgr"):CheckIsItemCanExchange(costData[1].ID)
    self.widgets.btn_exchange:setVisible(canExchange)
    self:SetCostNumString(self.widgets.costNum1, costData[1].HasNum, costData[1].Num)
    MiniuiSetItemIcon(costData[1].ID, self.widgets.costIcon1)
  else
    local canExchange = GetInst("GeniusMgr"):CheckIsItemCanExchange(costData[1].ID)
    self.widgets.btn_exchange2:setVisible(canExchange)
    self:SetCostNumString(self.widgets.costNum2_1, costData[1].HasNum, costData[1].Num)
    MiniuiSetItemIcon(costData[1].ID, self.widgets.costIcon2_1)
    self:SetCostNumString(self.widgets.costNum2_2, costData[2].HasNum, costData[2].Num)
    MiniuiSetItemIcon(costData[2].ID, self.widgets.costIcon2_2)
  end
  local title
  if gType and 0 < gType and gLv and gLv == 0 then
    title = GetS(111351)
  else
    title = GetS(111326)
  end
  self.widgets.costTitle:setText(title)
end

function Specialty_mainView:ShowGuide(guide, idx)
  if not guide then
    return
  end
  self.widgets.geniusGuideController:setSelectedIndex(idx)
end

function Specialty_mainView:UpdateShowAfterGainItem(costData, opGType, opGLv)
  local list = self.widgets.list_Specialty
  local allNum = list:numChildren()
  for i = 1, allNum do
    local nodeItem = list:getChildAt(i - 1)
    if nodeItem then
      local gType = tonumber(nodeItem:getName())
      local ani = nodeItem:getChild("n18")
      local canUpgrade = GetInst("GeniusMgr"):CheckGeniusCanUpgrade(gType)
      if canUpgrade then
        ani:setVisible(true)
      else
        ani:setVisible(false)
      end
    end
  end
  self:UpdateCostShow(costData, opGType, opGLv)
end
