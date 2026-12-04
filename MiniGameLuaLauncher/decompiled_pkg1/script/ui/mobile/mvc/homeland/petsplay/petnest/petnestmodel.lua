local PetNestModel = Class("PetNestModel", ClassList.UIBaseModel)

function PetNestModel:Create(param)
  return ClassList.PetNestModel.new(param)
end

function PetNestModel:Init(param)
  self.data = {}
  self.data.preTrain = {
    tag = 0,
    parma_1 = 0,
    parma_2 = 0,
    parma_3 = 0,
    parma_4 = 0
  }
end

function PetNestModel:isClientOpenHost()
  if self.data.incomingParam and self.data.incomingParam.isClientOpenHost then
    return true
  end
  return false
end

function PetNestModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function PetNestModel:setPreTrain(isPreTrain)
  self.data.preTrain.tag = isPreTrain
end

function PetNestModel:isPreTrain()
  return self.data.preTrain.tag ~= 2
end

function PetNestModel:setPreTrainData(data)
  if not data then
    self.data.preTrain.tag = 0
    self.data.preTrain.parma_1 = 0
    self.data.preTrain.parma_2 = 0
    self.data.preTrain.parma_3 = 0
    self.data.preTrain.parma_4 = 0
    self.data.preTrain.parma_5 = 0
    self.data.preTrain.parma_6 = 0
    self.data.preTrain.parma_7 = 0
    return
  end
  local isPreTrain = data.action ~= 2
  GetInst("HomeLandDataManager"):UpdateCurTrainPetData(data)
  self.data.preTrain.tag = data.action
  local parm_1, parm_2, parm_3, parm_4, parm_5, parm_6, parm_7 = 0, 0, 0, 0
  if isPreTrain then
    local curPetData = GetInst("HomeLandDataManager"):GetCurPetData()
    local curTrainPetData = GetInst("HomeLandDataManager"):getCurTrainPetData()
    if curPetData and curTrainPetData and curPetData.pet_power and curTrainPetData.pet_power then
      parm_1 = curTrainPetData.pet_power - curPetData.pet_power
      parm_2 = curTrainPetData.pet_bear_load - curPetData.pet_bear_load
      parm_3 = curTrainPetData.pet_speed - curPetData.pet_speed
      parm_4 = curTrainPetData.pet_stamina - curPetData.pet_stamina
    end
  end
  self.data.preTrain.parma_1 = parm_1
  self.data.preTrain.parma_2 = parm_2
  self.data.preTrain.parma_3 = parm_3
  self.data.preTrain.parma_4 = parm_4
end

function PetNestModel:getPreTrainData()
  print("my_print:getPreTrainData:", TableToStr(self.data.preTrain))
  return self.data.preTrain
end
