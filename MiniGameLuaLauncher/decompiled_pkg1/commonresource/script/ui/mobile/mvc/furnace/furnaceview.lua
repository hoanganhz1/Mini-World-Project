local FurnaceView = Class("FurnaceView", ClassList.UIBaseView)

function FurnaceView:Create(param)
  return ClassList.FurnaceView.new(param)
end

function FurnaceView:Init()
  self.itemList = {}
  self.stuffList = {}
  self.fuelList = {}
  self.fuelList2 = {}
  self.barList = {}
  self.quality = self.define.quality.stone
  self:InitFurnaceFrame()
end

function FurnaceView:Refresh(quality, itemId)
  self.quality = quality or self.define.quality.stone
  self:SetForbidStatus(self.quality)
  self:ChangeFireSpriteRes(self.quality)
  for k, item in pairs(self.itemList) do
    if item then
      UpdateGridContent(item.icon, item.num, item.durbkg, item.durbar, item.furnaceItem:GetClientID() - 1)
    end
  end
  local def = ItemDefCsv:get(itemId or 0)
  if def and def.Name then
    self.title:SetText(def.Name)
  else
    self.title:SetText(GetS(3501))
  end
  self.fuelBox:resetOffsetPos()
  self.stuffBox:resetOffsetPos()
end

function FurnaceView:InitFurnaceFrame()
  local barTabel = {
    [1] = true,
    [2] = true,
    [4] = true,
    [5] = true
  }
  for i = 1, self.define.furnaceGridNum do
    local furnaceItem = getglobal("FurnaceItemGrid" .. i)
    local icon = getglobal(furnaceItem:GetName() .. "Icon")
    local num = getglobal(furnaceItem:GetName() .. "Count")
    local durbkg = getglobal(furnaceItem:GetName() .. "DurBkg")
    local durbar = getglobal(furnaceItem:GetName() .. "Duration")
    local lack = getglobal(furnaceItem:GetName() .. "Lack")
    local table = {}
    table.furnaceItem = furnaceItem
    table.icon = icon
    table.num = num
    table.durbkg = durbkg
    table.durbar = durbar
    table.lack = lack
    self.itemList[furnaceItem:GetClientID() - 1] = table
    if barTabel[i] then
      self.barList[i] = {
        bar = getglobal(furnaceItem:GetName() .. "Bar"),
        barBkg = getglobal(furnaceItem:GetName() .. "BarBkg")
      }
    end
  end
  for i = 1, self.define.MaterialGridNum do
    local j = (i - 1) % 4
    local stuffItem = getglobal("FurnaceStuffBoxItem" .. i)
    local stuffItemIcon = getglobal("FurnaceStuffBoxItem" .. i .. "Icon")
    local stuffItemNum = getglobal("FurnaceStuffBoxItem" .. i .. "Count")
    local stuffItemDurbkg = getglobal("FurnaceStuffBoxItem" .. i .. "DurBkg")
    local stuffItemDurbar = getglobal("FurnaceStuffBoxItem" .. i .. "Duration")
    local fuelItem = getglobal("FurnaceFuelBoxItem" .. i)
    local fuelItemIcon = getglobal("FurnaceFuelBoxItem" .. i .. "Icon")
    local fuelItemNum = getglobal("FurnaceFuelBoxItem" .. i .. "Count")
    local fuelItemDurbkg = getglobal("FurnaceFuelBoxItem" .. i .. "DurBkg")
    local fuelItemDurbar = getglobal("FurnaceFuelBoxItem" .. i .. "Duration")
    local fuelBoxTex = getglobal("FurnaceFuelBoxItem" .. i .. "BoxTexture")
    stuffItem:SetPoint("topleft", "FurnaceStuffBoxPlane", "topleft", j * 83, math.floor((i - 1) / 4) * 82)
    fuelItem:SetPoint("topleft", "FurnaceFuelBoxPlane", "topleft", j * 83, math.floor((i - 1) / 4) * 82)
    local stuffTable = {}
    stuffTable.stuffItem = stuffItem
    stuffTable.stuffItemIcon = stuffItemIcon
    stuffTable.stuffItemNum = stuffItemNum
    stuffTable.stuffItemDurbkg = stuffItemDurbkg
    stuffTable.stuffItemDurbar = stuffItemDurbar
    self.stuffList[i] = stuffTable
    local fuelTable = {}
    fuelTable.fuelItem = fuelItem
    fuelTable.fuelItemIcon = fuelItemIcon
    fuelTable.fuelItemNum = fuelItemNum
    fuelTable.fuelItemDurbkg = fuelItemDurbkg
    fuelTable.fuelItemDurbar = fuelItemDurbar
    fuelTable.fuelBoxTex = fuelBoxTex
    self.fuelList[i] = fuelTable
    self.fuelList2[fuelItem:GetName()] = fuelTable
  end
  self.forbid4 = getglobal("FurnaceItemGrid4Forbid")
  self.forbid5 = getglobal("FurnaceItemGrid5Forbid")
  self.fire = getglobal("FurnaceFire")
  self.fireBkg = getglobal("FurnaceFireBkg")
  self:SetFireAlpha(0)
  self.thermometer = getglobal("FurnaceThermometer")
  self.thermometerBtn = getglobal("FurnaceThermometerBtn")
  self.resultTxt1 = getglobal("FurnaceResultTxt1")
  self.resultTxt2 = getglobal("FurnaceResultTxt2")
  self.resultTxt3 = getglobal("FurnaceResultTxt3")
  self.arrow1 = getglobal("FurnaceArrow1")
  self.arrow2 = getglobal("FurnaceArrow2")
  self.arrow3 = getglobal("FurnaceArrow3")
  self.selectTmpBg = getglobal("FurnaceSelectTempBg")
  self.fuelBox = getglobal("FurnaceFuelBox")
  self.stuffBox = getglobal("FurnaceStuffBox")
  self.title = getglobal("FurnaceHeadTitle")
end

function FurnaceView:GetFurnaceItemList()
  return self.itemList
end

function FurnaceView:GetStuffList()
  return self.stuffList
end

function FurnaceView:GetFuelList()
  return self.fuelList
end

function FurnaceView:GetFuelList2()
  return self.fuelList2
end

function FurnaceView:SetFireAlpha(value)
  self.fire:SetBlendAlpha(value)
end

function FurnaceView:UpdateBarStatus(index, per)
  local barTabel = self.barList[index]
  if barTabel == nil then
    return
  end
  if per == 0 then
    barTabel.bar:Hide()
    barTabel.barBkg:Hide()
  elseif 0 < per then
    if (index ~= 4 or not self.forbid4:IsShown()) and (index ~= 5 or not self.forbid5:IsShown()) then
      barTabel.bar:Show()
      barTabel.barBkg:Show()
    end
    local width = 83
    if 1 < index then
      width = 58
    end
    barTabel.bar:SetWidth(width * per)
  end
end

function FurnaceView:SetForbidStatus(quality)
  if quality == self.define.quality.copper then
    self.forbid4:Hide()
    self.forbid5:Show()
  elseif quality == self.define.quality.iron then
    self.forbid4:Hide()
    self.forbid5:Hide()
  else
    self.forbid4:Show()
    self.forbid5:Show()
  end
end

function FurnaceView:SetThermometerLevByLev(Lev)
  if Lev == 2 then
    self.thermometer:SetValue(0.77)
    self.thermometerBtn:SetValue(22)
    self.selectTmpBg:SetPoint("right", "FurnaceTempTxt2", "right", 1, 0)
  elseif Lev == 3 then
    self.thermometer:SetValue(1)
    self.thermometerBtn:SetValue(0)
    self.selectTmpBg:SetPoint("right", "FurnaceTempTxt3", "right", 1, 0)
  else
    self.thermometer:SetValue(0.45)
    self.thermometerBtn:SetValue(54)
    self.selectTmpBg:SetPoint("right", "FurnaceTempTxt1", "right", 1, 0)
  end
end

function FurnaceView:UpdateThermometerLevByLev(val)
  self.thermometer:SetValue(val / 100)
end

function FurnaceView:ChangeFireSpriteRes(quality)
  if quality == self.define.quality.copper then
    self.fire:SetTexture("ui/mobile/texture0/bigtex/img_stove_h_2.png", true)
    self.fireBkg:SetTexture("ui/mobile/texture2/bigtex/img_stove_2.png", true)
  elseif quality == self.define.quality.iron then
    self.fire:SetTexture("ui/mobile/texture0/bigtex/img_stove_h_3.png", true)
    self.fireBkg:SetTexture("ui/mobile/texture2/bigtex/img_stove_3.png", true)
  else
    self.fire:SetTexture("ui/mobile/texture0/bigtex/img_stove_h_1.png", true)
    self.fireBkg:SetTexture("ui/mobile/texture2/bigtex/img_stove_1.png", true)
  end
end

function FurnaceView:SetResultTxt(def)
  if def == nil then
    self.resultTxt1:SetText("")
    self.resultTxt2:SetText("")
    self.resultTxt3:SetText("")
    self.arrow1:Hide()
    self.arrow2:Hide()
    self.arrow3:Hide()
  else
    local name1 = GetS(2114)
    local name2 = GetS(2114)
    local name3 = GetS(2114)
    self.arrow1:Show()
    self.arrow2:Show()
    self.arrow3:Show()
    if def.Result ~= 0 then
      if ItemDefCsv:get(def.Result) then
        name1 = ItemDefCsv:get(def.Result).Name
      end
      self.resultTxt1:SetText(name1 .. "x" .. def.ResultNum)
    else
      self.resultTxt1:SetText(name1)
    end
    if def.Result2 ~= 0 then
      if ItemDefCsv:get(def.Result2) then
        name2 = ItemDefCsv:get(def.Result2).Name
      end
      self.resultTxt2:SetText(name2 .. "x" .. def.ResultNum2)
    else
      self.resultTxt2:SetText(name2)
    end
    if def.Result3 ~= 0 then
      if ItemDefCsv:get(def.Result3) then
        name3 = ItemDefCsv:get(def.Result3).Name
      end
      self.resultTxt3:SetText(name3 .. "x" .. def.ResultNum3)
    else
      self.resultTxt3:SetText(name3)
    end
  end
end
