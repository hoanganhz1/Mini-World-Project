local PetSynthesisView = Class("PetSynthesisView", ClassList.UIBaseView)

function PetSynthesisView:Create(param)
  return ClassList.PetSynthesisView.new(param)
end

function PetSynthesisView:Init()
  self.title = getglobal("PetSynthesisTitleFrameTitle")
  self.title:SetText(self.define.Title)
  self.listview = getglobal("PetSynthesisListView")
  self.listWidth = self.listview:GetRealWidth2()
  self.listHeight = self.listview:GetRealHeight2()
end

function PetSynthesisView:ResetCellData(cell, data, index)
  local cellqualityTexture = self:GetChild("QualityIcon", cell)
  local cellqualityText = self:GetChild("Quality", cell)
  local cellicon = self:GetChild("PetIcon", cell)
  local cellname = self:GetChild("PetName", cell)
  local cellGroom = self:GetChild("Groom", cell)
  local cellfragmentIcon = self:GetChild("FragmentIcon", cell)
  local cellfragmentCount = self:GetChild("FragmentCount", cell)
  local SynthesisBtn = self:GetChild("SynthesisBtn", cell)
  SynthesisBtn:SetClientID(index)
  local qualityIndex = data.goods_quality + 1
  cellqualityTexture:SetTexUV(self.define.PetQuality[qualityIndex].uvName)
  cellqualityText:SetText(self.define.PetQuality[qualityIndex].name)
  local pet_id, pet_stage, pet_num, pet_quality = GetInst("PetPlayDataManager"):GetFunctionInfo(data.item_id)
  cellGroom:SetText(self.define.PetGrowStage[pet_stage].name)
  local petDef = DefMgr:getPetDef(pet_id, pet_stage, pet_quality)
  if petDef then
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    if monsterDef then
      cellname:SetText(ReplaceFilterString(monsterDef.Name))
      local count = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data.item_id)
      cellfragmentCount:SetText(count .. "/" .. pet_num)
      if pet_num > data.goods_num then
        cellfragmentCount:SetTextColor(self.define.FragmentColor[1][1], self.define.FragmentColor[1][2], self.define.FragmentColor[1][3])
      else
        cellfragmentCount:SetTextColor(self.define.FragmentColor[2][1], self.define.FragmentColor[2][2], self.define.FragmentColor[2][3])
      end
      local path = split(petDef.HeadIcon, ".")
      if path and 0 < #path and path[1] and path[2] then
        cellicon:SetTexture("ui/" .. path[1] .. "/" .. path[2] .. ".png")
        cellfragmentIcon:SetTexture("ui/" .. path[1] .. "/" .. path[2] .. ".png")
      end
    end
  end
end

function PetSynthesisView:TableCellAtIndex(data, index)
  local templateName = "PetSynthesisInfoTemplate"
  local tableViewName = "PetSynthesisListView"
  local typeName = "Frame"
  local cell, uiidx = self.listview:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      tableViewName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local t_index = index + 1
  self:ResetCellData(cell, data[t_index], index)
  return cell
end

function PetSynthesisView:NumberOfCellsInTableView(count)
  return count
end

function PetSynthesisView:TableCellSizeForIndex(index)
  local colidx = math.mod(index, 5)
  return 18 + 180 * colidx, 10, 172, 243
end

function PetSynthesisView:SetTitle(text)
  self.title:SetText(text)
end

function PetSynthesisView:RefreshList()
  self.listview:initData(self.listWidth, self.listHeight, 1, 5)
end
