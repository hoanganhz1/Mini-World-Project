if not class then
  return
end
class.define("TriggerGraphics", {
  constructor = function(self)
  end,
  makeGraphicsText = function(self, title, font, apha, itype, autoWrap)
    if not title then
      return nil
    end
    autoWrap = autoWrap and 1 or 0
    return GameVM.Graphics:makeGraphicsText(title, font, apha, itype, autoWrap)
  end,
  makeflotageText = function(self, title, font, itype)
    if not title then
      return nil
    end
    return GameVM.Graphics:makeflotageText(title, font, itype)
  end,
  makeGraphicsPro = function(self, v1, v2, color, itype)
    if not color then
      return nil
    end
    return GameVM.Graphics:makeGraphicsProgress(v1, v2, color, itype)
  end,
  makeGraphicsArrowToPos = function(self, pos, size, color, id)
    if not color then
      return nil
    end
    return GameVM.Graphics:makeGraphicsArrowToPos(pos.x, pos.y, pos.z, size, color, id)
  end,
  makeGraphicsSurfaceToPos = function(self, pos, size, color, id)
    if not color then
      return nil
    end
    return GameVM.Graphics:makeGraphicsSurfaceToPos(pos.x, pos.y, pos.z, size, color, id)
  end,
  makeGraphicsArrowToActor = function(self, objid, size, color, id)
    if not color then
      return nil
    end
    return GameVM.Graphics:makeGraphicsArrowToActor(objid, size, color, id)
  end,
  makeGraphicsLineToActor = function(self, objid, size, color, id)
    if not color then
      return nil
    end
    return GameVM.Graphics:makeGraphicsLineToActor(objid, size, color, id)
  end,
  makeGraphicsSurfaceToActor = function(self, objid, size, color, id)
    if not color then
      return nil
    end
    return GameVM.Graphics:makeGraphicsSurfaceToActor(objid, size, color, id)
  end,
  makeGraphicsLineToPos = function(self, pos, size, color, id)
    if not color then
      return nil
    end
    return GameVM.Graphics:makeGraphicsLineToPos(pos.x, pos.y, pos.z, size, color, id)
  end,
  makeGraphicsImage = function(self, imgid, scale, apha, id)
    if not imgid then
      return nil
    end
    return GameVM.Graphics:makeGraphicsImage(imgid, scale, apha, id)
  end,
  getRandomColor = function(self)
    local color1 = math.random(0, 255)
    local color2 = math.random(0, 255)
    local color3 = math.random(0, 255)
    local color4 = math.random(0, 255)
    local color = string.format("%02X%02X%02X%02X", color1, color2, color3, color4)
    return tonumber(color, 16)
  end,
  createGraphicsByPos = function(self, pos, GraphicInfo)
    if type(GraphicInfo) ~= "table" then
      return ErrorCode.FAILED
    end
    local x, y = 0, 0
    if GraphicInfo.Type == GRAPHICS.GRAPHICS_PROGRESS then
      return self:createProGressByPos(pos, GraphicInfo, x, y)
    elseif GraphicInfo.Type == GRAPHICS.GRAPHICS_SUSPENDBOOK then
      return self:createFlotageTxtByPos(pos, GraphicInfo, x, y)
    elseif GraphicInfo.Type == GRAPHICS.GRAPHICS_HORNBOOK then
      return self:createGraphicsTxtByPos(pos, GraphicInfo, x, y)
    elseif GraphicInfo.Type == GRAPHICS.GRAPHICS_ARROW_POS or GraphicInfo.Type == GRAPHICS.GRAPHICS_ARROW_ACTOR then
      if GraphicInfo.objid then
        return self:createGraphicsArrowByPosToActor(pos, GraphicInfo)
      elseif GraphicInfo.pos then
        return self:createGraphicsArrowByPosToPos(pos, GraphicInfo)
      end
    elseif GraphicInfo.Type == GRAPHICS.GRAPHICS_LINE_POS or GraphicInfo.Type == GRAPHICS.GRAPHICS_LINE_ACTOR then
      if GraphicInfo.objid then
        return self:createGraphicsLineByPosToActor(pos, GraphicInfo)
      elseif GraphicInfo.pos then
        return self:createGraphicsLineByPosToPos(pos, GraphicInfo)
      end
    elseif GraphicInfo.Type == GRAPHICS.GRAPHICS_SURFACE_POS or GraphicInfo.Type == GRAPHICS.GRAPHICS_SURFACE_ACTOR then
      if GraphicInfo.objid then
        return self:createGraphicsSurfaceByPosToActor(pos, GraphicInfo)
      elseif GraphicInfo.pos then
        return self:createGraphicsSurfaceByPosToPos(pos, GraphicInfo)
      end
    elseif GraphicInfo.Type == GRAPHICS.GRAPHICS_IMAGE then
      return self:createGraphicsImageByPos(pos, GraphicInfo)
    end
    return ErrorCode.FAILED
  end,
  createGraphicsByActor = function(self, objid, info, dir, offest)
    if type(info) ~= "table" then
      return ErrorCode.FAILED
    end
    local x, y = 0, 0
    if info.Type == GRAPHICS.GRAPHICS_PROGRESS then
      return self:createProGressByActor(objid, info, dir, offest, x, y)
    elseif info.Type == GRAPHICS.GRAPHICS_SUSPENDBOOK then
      return self:createFlotageTxtByActor(objid, info, dir, offest, x, y)
    elseif info.Type == GRAPHICS.GRAPHICS_HORNBOOK then
      return self:createGraphicsTxtByActor(objid, info, dir, offest, x, y)
    elseif info.Type == GRAPHICS.GRAPHICS_ARROW_POS or info.Type == GRAPHICS.GRAPHICS_ARROW_ACTOR then
      if info.objid then
        return self:createGraphicsArrowByActorToActor(objid, info, dir, offest)
      elseif info.pos then
        return self:createGraphicsArrowByActorToPos(objid, info, dir, offest)
      end
    elseif info.Type == GRAPHICS.GRAPHICS_LINE_POS or info.Type == GRAPHICS.GRAPHICS_LINE_ACTOR then
      if info.objid then
        return self:createGraphicsLineByActorToActor(objid, info, dir, offest)
      elseif info.pos then
        return self:createGraphicsLineByActorToPos(objid, info, dir, offest)
      end
    elseif info.Type == GRAPHICS.GRAPHICS_SURFACE_POS or info.Type == GRAPHICS.GRAPHICS_SURFACE_ACTOR then
      if info.objid then
        return self:createGraphicsSurfaceByActorToActor(objid, info, dir, offest)
      elseif info.pos then
        return self:createGraphicsSurfaceByActorToPos(objid, info, dir, offest)
      end
    elseif info.Type == GRAPHICS.GRAPHICS_IMAGE then
      return self:createGraphicsImageByActor(objid, info, dir, offest)
    end
    return ErrorCode.FAILED
  end,
  createGraphicsByPos2 = function(self, pos, GraphicInfo, x, y)
    if type(GraphicInfo) ~= "table" then
      return ErrorCode.FAILED
    end
    if GraphicInfo.Type == GRAPHICS.GRAPHICS_PROGRESS then
      return self:createProGressByPos(pos, GraphicInfo, x, y)
    elseif GraphicInfo.Type == GRAPHICS.GRAPHICS_SUSPENDBOOK then
      return self:createFlotageTxtByPos(pos, GraphicInfo, x, y)
    elseif GraphicInfo.Type == GRAPHICS.GRAPHICS_HORNBOOK then
      return self:createGraphicsTxtByPos(pos, GraphicInfo, x, y)
    elseif GraphicInfo.Type == GRAPHICS.GRAPHICS_IMAGE then
      return self:createGraphicsImageByPos(pos, GraphicInfo, x, y)
    end
    return ErrorCode.FAILED
  end,
  createGraphicsByActor2 = function(self, objid, info, x, y)
    if type(info) ~= "table" then
      return ErrorCode.FAILED
    end
    local dir = {
      x = 1,
      y = 1,
      z = 1
    }
    local offest = 0
    if info.Type == GRAPHICS.GRAPHICS_PROGRESS then
      return self:createProGressByActor(objid, info, dir, offest, x, y)
    elseif info.Type == GRAPHICS.GRAPHICS_SUSPENDBOOK then
      return self:createFlotageTxtByActor(objid, info, dir, offest, x, y)
    elseif info.Type == GRAPHICS.GRAPHICS_HORNBOOK then
      return self:createGraphicsTxtByActor(objid, info, dir, offest, x, y)
    elseif info.Type == GRAPHICS.GRAPHICS_IMAGE then
      return self:createGraphicsImageByActor(objid, info, dir, offest, x, y)
    end
    return ErrorCode.FAILED
  end,
  createGraphicsTxtByPos = function(self, pos, GraphicInfo, x, y)
    if not (pos ~= nil and pos.x and pos.y) or not pos.z then
      return ErrorCode.FAILED
    end
    return GameVM.Graphics:createGraphicsTxtByPos(pos.x, pos.y, pos.z, GraphicInfo, x, y)
  end,
  createGraphicsTxtByActor = function(self, objid, info, dir, offest, x, y)
    return GameVM.Graphics:createGraphicsTxtByActor(objid, info, dir, offest, x, y)
  end,
  createFlotageTxtByPos = function(self, pos, GraphicInfo, x, y)
    if not (pos ~= nil and pos.x and pos.y) or not pos.z then
      return ErrorCode.FAILED
    end
    return GameVM.Graphics:createflotageTextByPos(pos.x, pos.y, pos.z, GraphicInfo, x, y)
  end,
  createFlotageTxtByActor = function(self, objid, info, dir, offest, x, y)
    return GameVM.Graphics:createflotageTextByActor(objid, info, dir, offest, x, y)
  end,
  createProGressByPos = function(self, pos, info, x, y)
    if not (pos ~= nil and pos.x and pos.y) or not pos.z then
      return ErrorCode.FAILED
    end
    return GameVM.Graphics:createGraphicsProgressByPos(pos.x, pos.y, pos.z, info, x, y)
  end,
  createProGressByActor = function(self, objid, info, dir, offest, x, y)
    return GameVM.Graphics:createGraphicsProgressByActor(objid, info, dir, offest, x, y)
  end,
  removeGraphicsByPos = function(self, pos, itype, graphType)
    if not (pos ~= nil and pos.x and pos.y) or not pos.z then
      return ErrorCode.FAILED
    end
    return GameVM.Graphics:removeGraphicsByPos(pos.x, pos.y, pos.z, itype, graphType)
  end,
  removeGraphicsByObjID = function(self, objid, itype, graphType)
    return GameVM.Graphics:removeGraphicsByObjID(objid, itype, graphType)
  end,
  createGraphicsArrowByActorToPos = function(self, objid, info, dir, offest)
    return GameVM.Graphics:createGraphicsArrowByActorToPos(objid, info, dir, offest)
  end,
  createGraphicsArrowByActorToActor = function(self, objid, info, dir, offset)
    return GameVM.Graphics:createGraphicsArrowByActorToActor(objid, info, dir, offset)
  end,
  createGraphicsArrowByPosToPos = function(self, pos, info)
    return GameVM.Graphics:createGraphicsArrowByPosToPos(pos.x, pos.y, pos.z, info)
  end,
  createGraphicsArrowByPosToActor = function(self, pos, info)
    return GameVM.Graphics:createGraphicsArrowByPosToActor(pos.x, pos.y, pos.z, info)
  end,
  createGraphicsLineByActorToPos = function(self, objid, info, dir, offset)
    return GameVM.Graphics:createGraphicsLineByActorToPos(objid, info, dir, offset)
  end,
  createGraphicsLineByActorToActor = function(self, objid, info, dir, offset)
    return GameVM.Graphics:createGraphicsLineByActorToActor(objid, info, dir, offset)
  end,
  createGraphicsLineByPosToPos = function(self, pos, info)
    return GameVM.Graphics:createGraphicsLineByPosToPos(pos.x, pos.y, pos.z, info)
  end,
  createGraphicsLineByPosToActor = function(self, pos, info)
    return GameVM.Graphics:createGraphicsLineByPosToActor(pos.x, pos.y, pos.z, info)
  end,
  createGraphicsSurfaceByActorToActor = function(self, objid, info, dir, offset)
    return GameVM.Graphics:createGraphicsSurfaceByActorToActor(objid, info, dir, offset)
  end,
  createGraphicsSurfaceByActorToPos = function(self, objid, info, dir, offset)
    return GameVM.Graphics:createGraphicsSurfaceByActorToPos(objid, info, dir, offset)
  end,
  createGraphicsSurfaceByPosToPos = function(self, pos, info)
    return GameVM.Graphics:createGraphicsSurfaceByPosToPos(pos.x, pos.y, pos.z, info)
  end,
  createGraphicsSurfaceByPosToActor = function(self, pos, info)
    return GameVM.Graphics:createGraphicsSurfaceByPosToActor(pos.x, pos.y, pos.z, info)
  end,
  createGraphicsImageByPos = function(self, pos, GraphicInfo, x, y)
    if not (pos ~= nil and pos.x and pos.y) or not pos.z then
      return ErrorCode.FAILED
    end
    return GameVM.Graphics:createGraphicsImageByPos(pos.x, pos.y, pos.z, GraphicInfo, x, y)
  end,
  createGraphicsImageByActor = function(self, objid, info, dir, offest, x, y)
    return GameVM.Graphics:createGraphicsImageByActor(objid, info, dir, offest, x, y)
  end
}, class.Base)
