local BlockSetHonorFrameModel = Class("BlockSetHonorFrameModel", ClassList.UIBaseModel)

function BlockSetHonorFrameModel:Create(param)
  return ClassList.BlockSetHonorFrameModel.new(param)
end

function BlockSetHonorFrameModel:Init()
  self.data = {}
  self.data.CurAchieveId = 1
  self.data.SetCurShowAchieve = {}
end

function BlockSetHonorFrameModel:SetCurOpenAchieveId(id)
  self.data.CurOpenAchieveId = id
end

function BlockSetHonorFrameModel:GetCurOpenAchieveId()
  return self.data.CurOpenAchieveId
end

function BlockSetHonorFrameModel:SetCurSelectAchieve(id, level)
  self.data.SetCurShowAchieve = {id = id, level = level}
end

function BlockSetHonorFrameModel:GetCurSelectAchieve()
  return self.data.SetCurShowAchieve
end
