local MiniUIFurnaceView = Class("MiniUIFurnaceView")

function MiniUIFurnaceView:onLoad()
  self.define = {}
  self.define.quality = {
    stone = 802,
    copper = 799,
    iron = 798
  }
  self.define.furnaceGridNum = 12
  self.define.MaterialGridNum = 36
  self.quality = self.define.quality.stone
  self.stoneItemList = {}
  self.copperItemList = {}
  self.ironItemList = {}
  self.stuffList = {}
  self.fuelList = {}
  self.stoneBarList = {}
  self.copperBarList = {}
  self.ironBarList = {}
  self.n0 = self.rootNode:getChild("n0")
  self.title = self.n0:getChild("title")
  self.btn_close = self.n0:getChild("btn")
  self.n2 = self.rootNode:getChild("n2")
  self.contentArea_left2 = self.n2:getChild("contentArea_left2")
  self.contentArea_left = self.n2:getChild("contentArea_left")
  self.contentArea_right = self.n2:getChild("contentArea_right")
  self.titleFuel = self.contentArea_left2:getChild("title")
  self.titleStuff = self.contentArea_left:getChild("title")
  self.titleRight = self.contentArea_right:getChild("title")
  self.titleFuel:setText(GetS(3031))
  self.titleStuff:setText(GetS(3030))
  self.titleRight:setText(GetS(489))
  self.qualityController = self.n2:getController("c1")
  self.fuelBox = tolua.cast(self.n2:getChild("list_materials_3"), "miniui.GList")
  self.stuffBox = tolua.cast(self.n2:getChild("list_props"), "miniui.GList")
  for i = 1, self.define.MaterialGridNum do
    local stuffItem = self.stuffBox:getChildAt(i - 1):getChild("item")
    local stuffItemIcon = stuffItem:getChild("icon")
    local stuffItemNum = stuffItem:getChild("text")
    local fuelItem = self.fuelBox:getChildAt(i - 1):getChild("item")
    local fuelItemIcon = fuelItem:getChild("icon")
    local fuelItemNum = fuelItem:getChild("text")
    local stuffTable = {}
    stuffTable.stuffItem = stuffItem
    stuffTable.stuffItemIcon = stuffItemIcon
    stuffTable.stuffItemNum = stuffItemNum
    self.stuffList[i] = stuffTable
    local fuelTable = {}
    fuelTable.fuelItem = fuelItem
    fuelTable.fuelItemIcon = fuelItemIcon
    fuelTable.fuelItemNum = fuelItemNum
    self.fuelList[i] = fuelTable
  end
  local barStuffTabel = {
    "1",
    "11",
    "12"
  }
  local barFuelTabel = {
    "2",
    "4",
    "5"
  }
  local stuffIndex = {
    9000,
    9010,
    9011
  }
  local fuelIndex = {
    9001,
    9003,
    9004
  }
  local resultIndex = {
    9002,
    9005,
    9006
  }
  self.furnace1 = self.n2:getChild("furnace1")
  self.furnace2 = self.n2:getChild("furnace2")
  self.furnace3 = self.n2:getChild("furnace3")
  self.furnaceFire1 = self.furnace1:getChild("n53")
  self.furnaceFire2 = self.furnace2:getChild("n60")
  self.furnaceFire3 = self.furnace3:getChild("n70")
  local furnaceStone = {
    {48},
    {50},
    {51}
  }
  for key, nodeList in pairs(furnaceStone) do
    for key_, value in pairs(nodeList) do
      local furnaceItem, icon, num, mask
      if key == 1 then
        self.furnace1:getChild("n" .. value):getChild("text_runestoneattr"):setText(GetS(2111))
        furnaceItem = self.furnace1:getChild("n" .. value):getChild("n41")
        icon = furnaceItem:getChild("icon")
        num = furnaceItem:getChild("text")
        self.stoneBarList[barFuelTabel[key_]] = {
          bar = self.furnace1:getChild("n" .. value):getChild("Progbar")
        }
        furnaceItem:setCustomData(fuelIndex[key_])
      elseif key == 2 then
        self.furnace1:getChild("n" .. value):getChild("text_runestoneattr"):setText(GetS(2112))
        furnaceItem = self.furnace1:getChild("n" .. value):getChild("n41")
        icon = furnaceItem:getChild("icon")
        num = furnaceItem:getChild("text")
        self.stoneBarList[barStuffTabel[key_]] = {
          bar = self.furnace1:getChild("n" .. value):getChild("Progbar")
        }
        furnaceItem:setCustomData(stuffIndex[key_])
      elseif key == 3 then
        furnaceItem = self.furnace1:getChild("n" .. value)
        icon = furnaceItem:getChild("icon")
        num = furnaceItem:getChild("text")
        mask = furnaceItem:getChild("mask")
        furnaceItem:setCustomData(resultIndex[key_])
      end
      if furnaceItem:getCustomData() then
        local table = {}
        table.furnaceItem = furnaceItem
        table.icon = icon
        table.num = num
        table.mask = mask
        self.stoneItemList[furnaceItem:getCustomData()] = table
      end
    end
  end
  local furnaceCopper = {
    {57, 52},
    {58, 53},
    {54, 56}
  }
  for key, nodeList in pairs(furnaceCopper) do
    for key_, value in pairs(nodeList) do
      local furnaceItem, icon, num, mask
      if key == 1 then
        self.furnace2:getChild("n" .. value):getChild("text_runestoneattr"):setText(GetS(2111))
        furnaceItem = self.furnace2:getChild("n" .. value):getChild("n41")
        icon = furnaceItem:getChild("icon")
        num = furnaceItem:getChild("text")
        self.copperBarList[barFuelTabel[key_]] = {
          bar = self.furnace2:getChild("n" .. value):getChild("Progbar")
        }
        furnaceItem:setCustomData(fuelIndex[key_])
      elseif key == 2 then
        self.furnace2:getChild("n" .. value):getChild("text_runestoneattr"):setText(GetS(2112))
        furnaceItem = self.furnace2:getChild("n" .. value):getChild("n41")
        icon = furnaceItem:getChild("icon")
        num = furnaceItem:getChild("text")
        self.copperBarList[barStuffTabel[key_]] = {
          bar = self.furnace2:getChild("n" .. value):getChild("Progbar")
        }
        furnaceItem:setCustomData(stuffIndex[key_])
      elseif key == 3 then
        furnaceItem = self.furnace2:getChild("n" .. value)
        icon = furnaceItem:getChild("icon")
        num = furnaceItem:getChild("text")
        mask = furnaceItem:getChild("mask")
        furnaceItem:setCustomData(resultIndex[key_])
      end
      if furnaceItem:getCustomData() then
        local table = {}
        table.furnaceItem = furnaceItem
        table.icon = icon
        table.num = num
        table.mask = mask
        self.copperItemList[furnaceItem:getCustomData()] = table
      end
    end
  end
  local furnaceIron = {
    {
      63,
      59,
      66
    },
    {
      64,
      60,
      67
    },
    {
      61,
      62,
      68
    }
  }
  for key, nodeList in pairs(furnaceIron) do
    for key_, value in pairs(nodeList) do
      local furnaceItem, icon, num, mask
      if key == 1 then
        self.furnace3:getChild("n" .. value):getChild("text_runestoneattr"):setText(GetS(2111))
        furnaceItem = self.furnace3:getChild("n" .. value):getChild("n41")
        icon = furnaceItem:getChild("icon")
        num = furnaceItem:getChild("text")
        self.ironBarList[barFuelTabel[key_]] = {
          bar = self.furnace3:getChild("n" .. value):getChild("Progbar")
        }
        furnaceItem:setCustomData(fuelIndex[key_])
      elseif key == 2 then
        self.furnace3:getChild("n" .. value):getChild("text_runestoneattr"):setText(GetS(2112))
        furnaceItem = self.furnace3:getChild("n" .. value):getChild("n41")
        icon = furnaceItem:getChild("icon")
        num = furnaceItem:getChild("text")
        self.ironBarList[barStuffTabel[key_]] = {
          bar = self.furnace3:getChild("n" .. value):getChild("Progbar")
        }
        furnaceItem:setCustomData(stuffIndex[key_])
      elseif key == 3 then
        furnaceItem = self.furnace3:getChild("n" .. value)
        icon = furnaceItem:getChild("icon")
        num = furnaceItem:getChild("text")
        mask = furnaceItem:getChild("mask")
        furnaceItem:setCustomData(resultIndex[key_])
      end
      if furnaceItem:getCustomData() then
        local table = {}
        table.furnaceItem = furnaceItem
        table.icon = icon
        table.num = num
        table.mask = mask
        self.ironItemList[furnaceItem:getCustomData()] = table
      end
    end
  end
end

function MiniUIFurnaceView:Refresh(quality, itemId)
  self.quality = quality or self.define.quality.stone
  self:SetForbidStatus(self.quality)
  local def = ItemDefCsv:get(itemId or 0)
  if def and def.Name then
    self.title:setText(def.Name)
  else
    self.title:setText(GetS(3501))
  end
end

function MiniUIFurnaceView:GetFurnaceStoneItemList()
  return self.stoneItemList
end

function MiniUIFurnaceView:GetFurnaceCopperItemList()
  return self.copperItemList
end

function MiniUIFurnaceView:GetFurnaceIronItemList()
  return self.ironItemList
end

function MiniUIFurnaceView:GetStuffList()
  return self.stuffList
end

function MiniUIFurnaceView:GetFuelList()
  return self.fuelList
end

function MiniUIFurnaceView:SetForbidStatus(quality)
  if quality == self.define.quality.copper then
    self.qualityController:setSelectedIndex(1)
  elseif quality == self.define.quality.iron then
    self.qualityController:setSelectedIndex(2)
  else
    self.qualityController:setSelectedIndex(0)
  end
end

function MiniUIFurnaceView:SetFireAlpha(quality, value)
  if quality == self.define.quality.copper then
    self.furnaceFire2:setAlpha(value)
  elseif quality == self.define.quality.iron then
    self.furnaceFire3:setAlpha(value)
  else
    self.furnaceFire1:setAlpha(value)
  end
end

function MiniUIFurnaceView:ChangeFireSpriteRes(quality, isFire, allProvideHeat)
  if not isFire then
    self.furnaceFire1:setURL("")
    self.furnaceFire2:setURL("")
    self.furnaceFire3:setURL("")
    return
  end
  local path = "ui://compose/animation/"
  if quality == self.define.quality.copper then
    if 0 < allProvideHeat and allProvideHeat <= 6 then
      path = path .. "medium_heat_xiao"
    elseif 6 < allProvideHeat and allProvideHeat <= 12 then
      path = path .. "medium_heat"
    elseif 12 < allProvideHeat then
      path = path .. "medium_heat_da"
    end
    self.furnaceFire2:setURL(path)
  elseif quality == self.define.quality.iron then
    if 0 < allProvideHeat and allProvideHeat <= 6 then
      path = path .. "high_heat_xiao"
    elseif 6 < allProvideHeat and allProvideHeat <= 12 then
      path = path .. "high_heat_zhong"
    elseif 12 < allProvideHeat then
      path = path .. "high_heat"
    end
    self.furnaceFire3:setURL(path)
  else
    if 0 < allProvideHeat and allProvideHeat <= 6 then
      path = path .. "low_heat"
    elseif 6 < allProvideHeat and allProvideHeat <= 12 then
      path = path .. "low_heat_zhong"
    elseif 12 < allProvideHeat then
      path = path .. "low_heat_da"
    end
    self.furnaceFire1:setURL(path)
  end
end

function MiniUIFurnaceView:UpdateBarStatus(quality, index, per, isShowFire)
  local barTabel
  local index_key = index .. ""
  if quality == self.define.quality.copper then
    barTabel = self.copperBarList[index_key]
  elseif quality == self.define.quality.iron then
    barTabel = self.ironBarList[index_key]
  else
    barTabel = self.stoneBarList[index_key]
  end
  if barTabel == nil then
    return
  end
  local num = ClientBackpack:getGridNum(FURNACE_START_INDEX + index - 1)
  if per <= 0 then
    if num < 1 then
      barTabel.bar:setVisible(false)
    end
    if not isShowFire then
      barTabel.bar:setVisible(false)
    end
  else
    barTabel.bar:setVisible(true)
    barTabel.bar:setValue(per * 100)
  end
end

function MiniUIFurnaceView:RefreshFuelSelectFlag()
  for i = 1, self.define.MaterialGridNum do
    local fuelItem = self.fuelBox:getChildAt(i - 1):getChild("item")
    if fuelItem then
      local selectcontroller = fuelItem:getController("isSelect")
      selectcontroller:setSelectedIndex(0)
    end
  end
end

function MiniUIFurnaceView:RefreshStuffSelectFlag()
  for i = 1, self.define.MaterialGridNum do
    local stuffItem = self.stuffBox:getChildAt(i - 1):getChild("item")
    if stuffItem then
      local selectcontroller = stuffItem:getController("isSelect")
      selectcontroller:setSelectedIndex(0)
    end
  end
end
