local PetSynthesisCtrl = Class("PetSynthesisCtrl", ClassList.UIBaseCtrl)

function PetSynthesisCtrl:Create(param)
  return ClassList.PetSynthesisCtrl.new(param)
end

function PetSynthesisCtrl:Init(param)
  self.define.Title = GetS(41351)
  self.define.PetGrowStage = param.petGrowStage
  self.define.PetQuality = param.petQuality
  self.define.PetProps = {}
  self.define.FragmentColor = {
    [1] = {
      239,
      45,
      45
    },
    [2] = {
      101,
      116,
      118
    }
  }
  self.curSelectItem = nil
end

function PetSynthesisCtrl:Start()
  self.define.PetProps = GetInst("HomeLandConfig"):GetPetCfg()
end

function PetSynthesisCtrl:Refresh()
  self:ShowUI()
end

function PetSynthesisCtrl:Reset()
  self:ResetData()
end

function PetSynthesisCtrl:ShowUI()
  local data = GetInst("HomeLandDataManager"):GetBackpackDataBySubTypeIdList({
    self.define.PetProps[4]
  })
  self.model:SetAllPetFragmentsData(data)
  self.view:RefreshList()
end

function PetSynthesisCtrl:ResetData()
  self.curSelectItem = nil
end

function PetSynthesisCtrl:RespSynthesisPet(data)
  ShowGameTipsWithoutFilter(GetS(41288), 3)
  GetInst("UIManager"):GetCtrl("PetNest"):AddPetDataToPetNest(data)
  self:SpawnPet(data)
  local curPetData = self.model:GetCurPetFragmentsData()
  local pet_id, pet_stage, pet_num, pet_quality = GetInst("PetPlayDataManager"):GetFunctionInfo(curPetData.item_id)
  GetInst("HomeLandDataManager"):DeletePlayBagItemData(curPetData.item_id, pet_num, curPetData.goods_id)
  if self.curSelectItem then
    local index = self.curSelectItem:GetClientID()
    self.view:ResetCellData(self.curSelectItem, curPetData, index)
  end
end

function PetSynthesisCtrl:SpawnPet(data)
  local homegarden = AccountManager:getHGWorld()
  if not homegarden then
    return
  end
  local petDef = DefMgr:getPetDef(data.pet_id, data.pet_state, data.pet_quality)
  if petDef then
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    if monsterDef then
      HomelandCallModuleScript("HomelandPetModule", "spawnPet", monsterDef.ID, data.pet_server_id, data.pet_name or monsterDef.Name, false, petDef.PetID, petDef.Stage, petDef.PetQuality)
    end
  end
end

function PetSynthesisCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function PetSynthesisCtrl:PetItemClick()
  local id = this:GetClientID()
  local index = id + 1
  self.model:SetCurPetFragmentsData(index)
  local curData = self.model:GetCurPetFragmentsData()
  if curData then
    local pet_id, pet_stage, pet_num, pet_quality = GetInst("PetPlayDataManager"):GetFunctionInfo(curData.item_id)
    if pet_num <= curData.goods_num then
      self.curSelectItem = this:GetParentFrame()
      local petName = ""
      local petDef = DefMgr:getPetDef(pet_id, pet_stage, pet_quality)
      if petDef then
        local monsterDef = MonsterCsv:get(petDef.MonsterID)
        if monsterDef then
          petName = monsterDef.Name
        end
      end
      MessageBox(5, GetS(41561, pet_num, petName), function(btn)
        if btn == "left" then
          local function petCallBack(petdata)
            self:RespSynthesisPet(petdata)
          end
          
          GetInst("HomeLandService"):ReqSynthesisPet(curData.goods_id, pet_num, petCallBack)
        end
      end)
    else
      ShowGameTipsWithoutFilter(GetS(41289))
    end
  end
end

function PetSynthesisCtrl:TableCellAtIndex(index)
  local petdata = self.model:GetAllPetFragmentsData()
  return self.view:TableCellAtIndex(petdata, index)
end

function PetSynthesisCtrl:NumberOfCellsInTableView()
  local count = self.model:GetAllPetFragmentsCount()
  return self.view:NumberOfCellsInTableView(count)
end

function PetSynthesisCtrl:TableCellSizeForIndex(index)
  return self.view:TableCellSizeForIndex(index)
end

function PetSynthesisCtrl:TableCellWillRecycle(cell)
  if cell then
    cell:Hide()
  end
end
