local CreateCloudArchiveModel = Class("CreateCloudArchiveModel", ClassList.UIBaseModel)

function CreateCloudArchiveModel:Create(param)
  return ClassList.CreateCloudArchiveModel.new(param)
end

function CreateCloudArchiveModel:Init()
  self.data.bottomCheckState = true
  self.data.playableCheckStateList = {false, false}
  self.data.destroyAndPlacedState = 1
  self.data.passwordCheckState = false
  self.data.descMaxInput = 30
  self.maxPlayerAmountList = {
    6,
    10,
    20,
    40
  }
end

function CreateCloudArchiveModel:ChangeBottomTickState()
  self.data.bottomCheckState = not self.data.bottomCheckState
end

function CreateCloudArchiveModel:GetBottomTickState()
  return self.data.bottomCheckState
end

function CreateCloudArchiveModel:SetBottomTickState(isTrue)
  self.data.bottomCheckState = isTrue
end

function CreateCloudArchiveModel:SetPasswordTickState(isTrue)
  self.data.passwordCheckState = isTrue
end

function CreateCloudArchiveModel:ChangePasswordTickState()
  self.data.passwordCheckState = not self.data.passwordCheckState
end

function CreateCloudArchiveModel:GetPasswordTickState()
  return self.data.passwordCheckState
end

function CreateCloudArchiveModel:SetPlayableTickState(index, isTrue)
  self.data.playableCheckStateList[index] = isTrue
end

function CreateCloudArchiveModel:ChangePlayableTickState(index)
  self.data.playableCheckStateList[index] = not self.data.playableCheckStateList[index]
end

function CreateCloudArchiveModel:GetPlayableCheckTickState(index)
  return self.data.playableCheckStateList[index]
end

function CreateCloudArchiveModel:ChangeDestroyTickState(index)
  self.data.destroyAndPlacedState = index
end

function CreateCloudArchiveModel:GetDestroyTickState()
  return self.data.destroyAndPlacedState
end

function CreateCloudArchiveModel:SetDescMaxInput(num)
  self.data.descMaxInput = num
end

function CreateCloudArchiveModel:GetDescMaxInput()
  return self.data.descMaxInput
end

function CreateCloudArchiveModel:ChangeMaxPlayersTickState(index)
  self.data.maxPlayersState = index
end

function CreateCloudArchiveModel:GetMaxPlayersTickState()
  return self.data.maxPlayersState
end

function CreateCloudArchiveModel:GetMaxPlayersNum()
  return self.maxPlayerAmountList[self.data.maxPlayersState] or 6
end

function CreateCloudArchiveModel:FindMaxPlayersNumIndex(num)
  if type(num) ~= "number" then
    return 1
  end
  for index, value in ipairs(self.maxPlayerAmountList) do
    if value == num then
      return index
    end
  end
  return 1
end
