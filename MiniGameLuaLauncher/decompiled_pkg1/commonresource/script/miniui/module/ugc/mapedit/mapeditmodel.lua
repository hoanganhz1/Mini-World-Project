local MapEditModel = Class("MapEditModel", ClassList.UIBaseModel)

function MapEditModel:Create(param)
  return ClassList.MapEditModel.new(param)
end

function MapEditModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function MapEditModel:InitData()
  self.brushFuncListData = {
    [1] = {
      icon = "ui://c_ingame/icon_coloring",
      key = "1",
      handleType = MAP_EDIT_HANDLE_TYPE_FILL,
      tipid = 25034
    },
    [2] = {
      icon = "ui://c_ingame/icon_delete_edit",
      key = "2",
      handleType = MAP_EDIT_HANDLE_TYPE_CLEAR,
      tipid = 25035
    },
    [3] = {
      icon = "ui://c_ingame/icon_swap_edit",
      key = "3",
      handleType = MAP_EDIT_HANDLE_TYPE_REPLACE,
      tipid = 25036
    },
    [4] = {
      icon = "ui://c_ingame/icon_smooth",
      key = "4",
      handleType = MAP_EDIT_HANDLE_TYPE_SMOOTH,
      tipid = 25037
    }
  }
  self.areaFuncListData = {
    [1] = {
      icon = "ui://c_ingame/icon_coloring",
      key = "1",
      handleType = MAP_EDIT_HANDLE_TYPE_FILL,
      tipid = 25038
    },
    [2] = {
      icon = "ui://c_ingame/icon_delete_edit",
      key = "2",
      handleType = MAP_EDIT_HANDLE_TYPE_CLEAR,
      tipid = 25039
    },
    [3] = {
      icon = "ui://c_ingame/icon_copy_edit",
      key = "3",
      handleType = MAP_EDIT_HANDLE_TYPE_COPY,
      tipid = 25040
    },
    [4] = {
      icon = "ui://c_ingame/icon_paste",
      key = "4",
      handleType = MAP_EDIT_HANDLE_TYPE_PASTE,
      tipid = 25041
    },
    [5] = {
      icon = "ui://c_ingame/icon_move_edit",
      key = "5",
      handleType = MAP_EDIT_HANDLE_TYPE_MOVE,
      tipid = 25042
    },
    [6] = {
      icon = "ui://c_ingame/icon_swap_edit",
      key = "6",
      handleType = MAP_EDIT_HANDLE_TYPE_REPLACE,
      tipid = 25043
    },
    [7] = {
      icon = "ui://c_ingame/icon_pile",
      key = "7",
      handleType = MAP_EDIT_HANDLE_TYPE_STACK,
      tipid = 25044
    }
  }
  self.brushModeSelectConfig = {
    maxNum = 7,
    barMaxNum = 4,
    btnMaxNum = 3,
    blockid = 104,
    type = {
      [1] = "cube",
      [2] = "cylinder",
      [3] = "sphere",
      [4] = "planeQuadrilateral",
      [5] = "planeCircle",
      [6] = "twoPointConnection",
      [7] = "twoPointContinuousPlane"
    },
    icon = {
      {
        name = "icon_brush_1",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_5",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_2",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_7",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_6",
        width = 41,
        height = 42
      },
      {
        name = "icon_brush_3",
        width = 45,
        height = 17
      },
      {
        name = "icon_brush_4",
        width = 41,
        height = 42
      }
    },
    defaultParam = {
      cube = {
        name = 25022,
        bar = {
          {
            nameid = 25001,
            minVal = 1,
            maxVal = 16,
            type = "length"
          },
          {
            nameid = 25002,
            minVal = 1,
            maxVal = 16,
            type = "width"
          },
          {
            nameid = 25003,
            minVal = 1,
            maxVal = 16,
            type = "height"
          }
        },
        switch = {nameid = 25009, type = "isSolid"}
      },
      cylinder = {
        name = 25023,
        bar = {
          {
            nameid = 25021,
            minVal = 2,
            maxVal = 16,
            type = "radius"
          },
          {
            nameid = 25003,
            minVal = 1,
            maxVal = 16,
            type = "height"
          }
        },
        switch = {nameid = 25009, type = "isSolid"}
      },
      sphere = {
        name = 25024,
        bar = {
          {
            nameid = 25021,
            minVal = 2,
            maxVal = 16,
            type = "radius"
          }
        },
        switch = {nameid = 25009, type = "isSolid"}
      },
      planeQuadrilateral = {
        name = 25025,
        bar = {
          {
            nameid = 25001,
            minVal = 1,
            maxVal = 16,
            type = "length"
          },
          {
            nameid = 25002,
            minVal = 1,
            maxVal = 16,
            type = "width"
          }
        }
      },
      planeCircle = {
        name = 25026,
        bar = {
          {
            nameid = 25021,
            minVal = 2,
            maxVal = 16,
            type = "radius"
          }
        }
      },
      twoPointConnection = {
        name = 25027,
        switch = {nameid = 25032, type = "isContinue"}
      },
      twoPointContinuousPlane = {
        name = 25028,
        switchList = {
          {
            nameid = 25029,
            type = "pointplaneDir"
          },
          {
            nameid = 25030,
            type = "pointplaneDir"
          },
          {
            nameid = 25031,
            type = "pointplaneDir"
          }
        }
      }
    }
  }
  self.adjustmentBarConfig = {
    distanceMax = 64,
    distanceMin = 5,
    adjustmentBarHeight = 243
  }
  self.preLimit = {
    twoPointConnection = {blockMaxNum = 100},
    twoPointConnectionPlane = {
      length = 64,
      width = 64,
      height = 64
    },
    selectArea = {
      length = 64,
      width = 64,
      height = 64
    },
    stackDistance = 100
  }
  self.area = {
    moveDefaultParam = {
      barMaxNum = 3,
      bar1 = {
        name = "x",
        minVal = -50,
        maxVal = 50,
        type = "offsetX"
      },
      bar2 = {
        name = "y",
        minVal = -50,
        maxVal = 50,
        type = "offsetY"
      },
      bar3 = {
        name = "z",
        minVal = -50,
        maxVal = 50,
        type = "offsetZ"
      }
    }
  }
  self.data.mapEditParam = {}
  self.data.brashPropInfo = {}
  self.data.curAreaMoveParamInfo = {}
  self.data.curfillerIdS = {}
end

function MapEditModel:ResetData()
  self.data.mapEditParam = {}
  self.data.brashPropInfo = {}
  self.data.curAreaMoveParamInfo = {}
  self.data.curfillerIdS = {}
end

function MapEditModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function MapEditModel:GetIncomingParam()
  return self.data.incomingParam
end

function MapEditModel:InitMapEditParam(param)
  self.data.mapEditParam = {}
  self.data.mapEditParam.editMode = param.editMode
  self.data.mapEditParam.shapeType = param.shapeType
  self.data.mapEditParam.handleType = param.handleType
  self.data.mapEditParam.extraParam = {}
  self.data.mapEditParam.extraParam.length = param.extraParam.length
  self.data.mapEditParam.extraParam.width = param.extraParam.width
  self.data.mapEditParam.extraParam.height = param.extraParam.height
  self.data.mapEditParam.extraParam.radius = param.extraParam.radius
  self.data.mapEditParam.extraParam.isSolid = param.extraParam.isSolid
  self.data.mapEditParam.extraParam.scale = param.extraParam.scale
  self.data.mapEditParam.extraParam.isContinue = param.extraParam.isContinue
  self.data.mapEditParam.extraParam.dir = param.extraParam.dir
  self.data.mapEditParam.extraParam.fillerId = param.extraParam.fillerId
  self.data.mapEditParam.extraParam.replaceId = param.extraParam.replaceId
  self.data.mapEditParam.extraParam.distance = param.extraParam.distance
  self.data.mapEditParam.extraParam.offsetX = param.extraParam.offsetX
  self.data.mapEditParam.extraParam.offsetY = param.extraParam.offsetY
  self.data.mapEditParam.extraParam.offsetZ = param.extraParam.offsetZ
  self.data.mapEditParam.extraParam.rotateAngle = param.extraParam.rotateAngle
  self.data.mapEditParam.extraParam.isOnlyFillAtmosphere = param.extraParam.isOnlyFillAtmosphere
  self.data.mapEditParam.extraParam.pointplaneDir = param.extraParam.pointplaneDir
end

function MapEditModel:ClearExtraParam()
  self.data.mapEditParam = {}
  self.data.mapEditParam.editMode = 0
  self.data.mapEditParam.shapeType = 0
  self.data.mapEditParam.handleType = 0
  self.data.mapEditParam.extraParam = {}
  self.data.mapEditParam.extraParam.length = 0
  self.data.mapEditParam.extraParam.width = 0
  self.data.mapEditParam.extraParam.height = 0
  self.data.mapEditParam.extraParam.radius = 0
  self.data.mapEditParam.extraParam.isSolid = false
  self.data.mapEditParam.extraParam.scale = 0
  self.data.mapEditParam.extraParam.isContinue = false
  self.data.mapEditParam.extraParam.dir = 0
  self.data.mapEditParam.extraParam.fillerId = 0
  self.data.mapEditParam.extraParam.replaceId = 0
  self.data.mapEditParam.extraParam.distance = 0
  self.data.mapEditParam.extraParam.offsetX = 0
  self.data.mapEditParam.extraParam.offsetY = 0
  self.data.mapEditParam.extraParam.offsetZ = 0
  self.data.mapEditParam.extraParam.rotateAngle = 0
  self.data.mapEditParam.extraParam.isOnlyFillAtmosphere = false
  self.data.mapEditParam.extraParam.pointplaneDir = 0
  self.data.curfillerIdS = {}
end

function MapEditModel:OrganizeEditParam(param)
  if param then
    self.data.tmpMapEditParam = param
  else
    param = self.data.tmpMapEditParam
  end
  if param then
    param.editMode = self.data.mapEditParam.editMode
    param.shapeType = self.data.mapEditParam.shapeType
    param.handleType = self.data.mapEditParam.handleType
    if not param.extraParam then
      param.extraParam = {}
    end
    if param.editMode == MAP_EDIT_MODE_BRUSH then
      param.extraParam.length = self.data.mapEditParam.extraParam.length
      param.extraParam.width = self.data.mapEditParam.extraParam.width
      param.extraParam.height = self.data.mapEditParam.extraParam.height
    end
    param.extraParam.radius = self.data.mapEditParam.extraParam.radius
    param.extraParam.isSolid = self.data.mapEditParam.extraParam.isSolid
    param.extraParam.scale = self.data.mapEditParam.extraParam.scale
    param.extraParam.isContinue = self.data.mapEditParam.extraParam.isContinue
    param.extraParam.dir = self.data.mapEditParam.extraParam.dir
    param.extraParam.fillerId = self.data.mapEditParam.extraParam.fillerId
    param.extraParam.replaceId = self.data.mapEditParam.extraParam.replaceId
    param.extraParam.distance = self.data.mapEditParam.extraParam.distance
    param.extraParam.offsetX = self.data.mapEditParam.extraParam.offsetX
    param.extraParam.offsetY = self.data.mapEditParam.extraParam.offsetY
    param.extraParam.offsetZ = self.data.mapEditParam.extraParam.offsetZ
    param.extraParam.rotateAngle = self.data.mapEditParam.extraParam.rotateAngle
    param.extraParam.isOnlyFillAtmosphere = self.data.mapEditParam.extraParam.isOnlyFillAtmosphere
    param.extraParam.pointplaneDir = self.data.mapEditParam.extraParam.pointplaneDir
  end
end

function MapEditModel:SetDefaultParam()
  self:InitBrashPropInfo()
  local param = self:GetMapEditParam()
  param.editMode = MAP_EDIT_MODE_BRUSH
  param.extraParam.fillerId = self.brushModeSelectConfig.blockid
  param.extraParam.distance = self.adjustmentBarConfig.distanceMin
  param.extraParam.offsetX = 0
  param.extraParam.offsetY = 0
  param.extraParam.offsetZ = 0
  self:SetMapEditParam(param, false)
end

function MapEditModel:GetMapEditParam()
  if not self.data.mapEditParam or next(self.data.mapEditParam) == nil then
    local param = MapEditManager:GetCurEditParam()
    self:InitMapEditParam(param)
  end
  return self.data.mapEditParam
end

function MapEditModel:SetMapEditParam(param, isUpBPInfo)
  self.data.mapEditParam = param
  if isUpBPInfo ~= false and param.shapeType and self.data.brashPropInfo[param.shapeType] then
    local curType = self.brushModeSelectConfig.type[param.shapeType]
    for k, v in pairs(self.brushModeSelectConfig.defaultParam[curType]) do
      if k and type(v) == "table" then
        if v.type then
          local curTypeValue = v.type
          self.data.brashPropInfo[param.shapeType][curTypeValue] = param.extraParam[curTypeValue]
        else
          for key, value in pairs(v) do
            if type(value) == "table" and value.type then
              local curTypeValue = value.type
              self.data.brashPropInfo[param.shapeType][curTypeValue] = param.extraParam[curTypeValue]
            end
          end
        end
      end
    end
  end
end

function MapEditModel:GetValueByEnum(curType)
  return self.brushModeSelectConfig.type[curType] or self.brushModeSelectConfig.type[1]
end

function MapEditModel:GetEnumByValue(curTypeStr)
  local switch = {
    cube = MAP_EDIT_SHAPE_TYPE_CUBE,
    cylinder = MAP_EDIT_SHAPE_TYPE_CYLINDER,
    sphere = MAP_EDIT_SHAPE_TYPE_SPHERE,
    planeQuadrilateral = MAP_EDIT_SHAPE_TYPE_QUADRANGLE,
    planeCircle = MAP_EDIT_SHAPE_TYPE_CIRCULAR,
    twoPointConnection = MAP_EDIT_SHAPE_TYPE_POINTLINE,
    twoPointContinuousPlane = MAP_EDIT_SHAPE_TYPE_POINTPLANE
  }
  return switch[curTypeStr] or switch[1]
end

function MapEditModel:InitBrashPropInfo()
  print("MapEditModel:InitBrashPropInfo")
  local default = self.brushModeSelectConfig.defaultParam
  self.data.brashPropInfo = {
    [MAP_EDIT_SHAPE_TYPE_CUBE] = {
      length = default.cube.bar[1].minVal,
      width = default.cube.bar[2].minVal,
      height = default.cube.bar[3].minVal,
      isSolid = false
    },
    [MAP_EDIT_SHAPE_TYPE_CYLINDER] = {
      radius = default.cylinder.bar[1].minVal,
      width = 0,
      height = default.cylinder.bar[2].minVal,
      isSolid = false
    },
    [MAP_EDIT_SHAPE_TYPE_SPHERE] = {
      radius = default.sphere.bar[1].minVal,
      width = 0,
      height = 0,
      isSolid = false
    },
    [MAP_EDIT_SHAPE_TYPE_QUADRANGLE] = {
      length = default.planeQuadrilateral.bar[1].minVal,
      width = default.planeQuadrilateral.bar[2].minVal,
      height = 0
    },
    [MAP_EDIT_SHAPE_TYPE_CIRCULAR] = {
      radius = default.planeCircle.bar[1].minVal,
      width = 0,
      height = 0
    },
    [MAP_EDIT_SHAPE_TYPE_POINTLINE] = {
      length = default.planeCircle.bar[1].minVal,
      width = 0,
      height = 0,
      isContinue = false
    },
    [MAP_EDIT_SHAPE_TYPE_POINTPLANE] = {pointplaneDir = MAP_EDIT_DIR_X}
  }
end

function MapEditModel:GetBrashPropInfo(ptype)
  if #self.data.brashPropInfo <= 0 then
    self:InitBrashPropInfo()
  end
  local curType = self:GetEnumByValue(ptype)
  return self.data.brashPropInfo[curType]
end

function MapEditModel:PropInfoConversionMapEditParam(brashPropInfo)
  if brashPropInfo then
    local mapParam = self:GetMapEditParam()
    for k, v in pairs(brashPropInfo) do
      mapParam.extraParam[k] = v
    end
    self:SetMapEditParam(mapParam, false)
  end
end

function MapEditModel:GetCurParamValue(curType, key, index)
  local curTypeStr = self:GetValueByEnum(curType)
  local paramInfo = self.brushModeSelectConfig.defaultParam[curTypeStr]
  if type(paramInfo) == "table" and paramInfo[key] then
    if type(paramInfo[key]) == "table" and index and paramInfo[key][index].type then
      return paramInfo[key][index].type
    end
    if paramInfo[key].type then
      return paramInfo[key].type
    end
  end
  return nil
end

function MapEditModel:SetCurFillerId(blockid, mode)
  if blockid and mode then
    self.data.curfillerIdS[mode] = blockid
  end
end

function MapEditModel:GetCurFillerId(mode)
  if mode and self.data.curfillerIdS[mode] then
    return self.data.curfillerIdS[mode]
  end
  return self.brushModeSelectConfig.blockid
end
