local CanvasMenuModel = Class("CanvasMenuModel", ClassList.UIBaseModel)

function CanvasMenuModel:Create(param)
  return ClassList.CanvasMenuModel.new(param)
end

function CanvasMenuModel:Init(param)
  self.super:Init(param)
end

function CanvasMenuModel:SetIncomingParam(param)
  self.data.pos = param.pos
  self.data.name = param.name
  self.data.switch = param.switch
  self.data.isEvent = param.isEvent
  self.data.blockId = param.blockId
  self.data.workSpaceId = param.workSpaceId
  self.data.visible = param.visible
  self.data.authorUin = param.authorUin
end

function CanvasMenuModel:SetCanvasVisible(visible)
  self.data.visible = visible
end
