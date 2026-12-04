local PackingCMCreateModel = Class("PackingCMCreateModel", ClassList.UIBaseModel)

function PackingCMCreateModel:Create(param)
  return ClassList.PackingCMCreateModel.new(param)
end

function PackingCMCreateModel:Init()
  print("PackingCMCreateModel:Init")
  self.data.createTime = -1
end

function PackingCMCreateModel:InitData()
  print("PackingCMCreateModel:InitData")
  self.data.createTime = -1
end

function PackingCMCreateModel:GetCreateTime()
  return self.data.createTime
end

function PackingCMCreateModel:SetCreateTime(time)
  self.data.createTime = time
end
