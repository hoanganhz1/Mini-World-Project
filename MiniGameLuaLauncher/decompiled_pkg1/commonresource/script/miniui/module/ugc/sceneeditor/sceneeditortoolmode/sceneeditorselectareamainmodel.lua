local SceneEditorSelectAreaMainModel = Class("SceneEditorSelectAreaMainModel", ClassList.UIBaseModel)

function SceneEditorSelectAreaMainModel:Create(param)
  return ClassList.SceneEditorSelectAreaMainModel.new(param)
end

function SceneEditorSelectAreaMainModel:Init(param)
  self.super:Init(param)
  self:ResetData()
end

function SceneEditorSelectAreaMainModel:ResetData()
  self.replaceableBlockIdList = nil
  self:ClearReplacingBlockInfo()
end

function SceneEditorSelectAreaMainModel:GetBlockIdInArea()
  local blockIds = ClientGameMgr:getCurGame():getBlockIdBySelectArea()
  if blockIds:size() <= 0 then
    self.replaceableBlockIdList = nil
    return
  end
  self.replaceableBlockIdList = blockIds
end

function SceneEditorSelectAreaMainModel:GetReplaceableBlockIdList()
  return self.replaceableBlockIdList
end

function SceneEditorSelectAreaMainModel:ClearReplacingBlockInfo()
  self.replacingBlockIdList = {}
end

function SceneEditorSelectAreaMainModel:SaveReplacingBlockInfo(index, isCheck)
  self.replacingBlockIdList[index] = isCheck
end

function SceneEditorSelectAreaMainModel:GetReplacingBlockInfo(index)
  if self.replacingBlockIdList[index] == nil then
    return false
  end
  if type(self.replacingBlockIdList[index]) == "boolean" then
    return self.replacingBlockIdList[index]
  end
  return false
end
