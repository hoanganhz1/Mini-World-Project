local npcDialogueFrameModel = ClassEx("npcDialogueFrameModel", ClassList.UIBaseModel)

function npcDialogueFrameModel:Create(param)
  return ClassList.npcDialogueFrameModel.new(param)
end

function npcDialogueFrameModel:Init(param)
  self.super:Init(param)
end
