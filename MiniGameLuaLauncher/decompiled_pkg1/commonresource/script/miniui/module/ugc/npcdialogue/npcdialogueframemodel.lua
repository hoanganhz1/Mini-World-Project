local npcDialogueFrameModel = ClassEx("npcDialogueFrameModel", ClassList.UIBaseModel)

function npcDialogueFrameModel:Create(param)
  return ClassList.npcDialogueFrameModel.new(param)
end

function npcDialogueFrameModel:Init(param)
  self.super:Init(param)
  self.clientStr = nil
end

function npcDialogueFrameModel:getString()
  return self.clientStr
end

function npcDialogueFrameModel:setString(str)
  self.clientStr = str
end
