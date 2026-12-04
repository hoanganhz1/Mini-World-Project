local NoviceTaskModel = Class("NoviceTaskModel", ClassList.UIBaseModel)

function NoviceTaskModel:Create(param)
  return ClassList.NoviceTaskModel.new(param)
end

function NoviceTaskModel:Init()
end

function NoviceTaskModel:GetModelIDByAstringID(AstringID)
  if tonumber(AstringID) then
    return ItemUseSkinDef[tonumber(AstringID)]
  end
  return nil
end

function NoviceTaskModel:Refresh()
end

function NoviceTaskModel:ResetQueryState()
end
