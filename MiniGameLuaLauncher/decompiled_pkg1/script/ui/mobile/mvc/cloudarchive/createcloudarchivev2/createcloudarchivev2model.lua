local CreateCloudArchiveV2Model = Class("CreateCloudArchiveV2Model", ClassList.UIBaseModel)

function CreateCloudArchiveV2Model:Create(param)
  return ClassList.CreateCloudArchiveV2Model.new(param)
end

function CreateCloudArchiveV2Model:Init()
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
  self.PlayableTickBtnCfg = {
    {
      txtName = GetS(55162)
    },
    {
      txtName = GetS(55163)
    }
  }
  self.DestroyTickBtnCfg = {
    {
      txtName = GetS(55165)
    },
    {
      txtName = GetS(55166)
    }
  }
end

function CreateCloudArchiveV2Model:GetDestroyTickBtnCfg(index)
  return self.DestroyTickBtnCfg[index] and self.DestroyTickBtnCfg[index].txtName
end

function CreateCloudArchiveV2Model:GetPlayableTickBtnCfg(index)
  return self.PlayableTickBtnCfg[index] and self.PlayableTickBtnCfg[index].txtName
end

function CreateCloudArchiveV2Model:ChangeBottomTickState()
  self.data.bottomCheckState = not self.data.bottomCheckState
end

function CreateCloudArchiveV2Model:GetBottomTickState()
  return self.data.bottomCheckState
end

function CreateCloudArchiveV2Model:SetBottomTickState(isTrue)
  self.data.bottomCheckState = isTrue
end

function CreateCloudArchiveV2Model:SetPasswordTickState(isTrue)
  self.data.passwordCheckState = isTrue
end

function CreateCloudArchiveV2Model:ChangePasswordTickState()
  self.data.passwordCheckState = not self.data.passwordCheckState
end

function CreateCloudArchiveV2Model:GetPasswordTickState()
  return self.data.passwordCheckState
end

function CreateCloudArchiveV2Model:SetPlayableTickState(index, isTrue)
  self.data.playableCheckStateList[index] = isTrue
end

function CreateCloudArchiveV2Model:ChangePlayableTickState(index)
  self.data.playableCheckStateList[index] = not self.data.playableCheckStateList[index]
end

function CreateCloudArchiveV2Model:GetPlayableCheckTickState(index)
  return self.data.playableCheckStateList[index]
end

function CreateCloudArchiveV2Model:ChangeDestroyTickState(index)
  self.data.destroyAndPlacedState = index
end

function CreateCloudArchiveV2Model:GetDestroyTickState()
  return self.data.destroyAndPlacedState
end

function CreateCloudArchiveV2Model:SetDescMaxInput(num)
  self.data.descMaxInput = num
end

function CreateCloudArchiveV2Model:GetDescMaxInput()
  return self.data.descMaxInput
end

function CreateCloudArchiveV2Model:ChangeMaxPlayersTickState(index)
  self.data.maxPlayersState = index
end

function CreateCloudArchiveV2Model:GetMaxPlayersTickState()
  return self.data.maxPlayersState
end

function CreateCloudArchiveV2Model:GetMaxPlayersNum()
  return self.maxPlayerAmountList[self.data.maxPlayersState] or 6
end

function CreateCloudArchiveV2Model:FindMaxPlayersNumIndex(num)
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

function CreateCloudArchiveV2Model:SetPassWordIsCoder(isCoder)
  self.passwardIsCoder = isCoder
end

function CreateCloudArchiveV2Model:GetPassWordIsCoder()
  return self.passwardIsCoder == true
end
