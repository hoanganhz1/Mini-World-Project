local VisualCodeSavePreviewModel = ClassEx("VisualCodeSavePreviewModel")

function VisualCodeSavePreviewModel:Create(param)
  return ClassList.VisualCodeSavePreviewModel.new(param)
end

function VisualCodeSavePreviewModel:Init(param)
end

function VisualCodeSavePreviewModel:InitData()
end

function VisualCodeSavePreviewModel:CheckActor(filter)
  if filter then
    if filter == "999" then
      return true
    end
    local nums = string.split(filter, ",")
    local actorType = GetInst("VisualCodeUIHelper").actorType
    if nums and actorType ~= nil then
      for key, value in pairs(nums) do
        if actorType == tonumber(value) then
          return true
        end
      end
    end
  end
  return false
end

function VisualCodeSavePreviewModel:GetList()
  return self.data
end
