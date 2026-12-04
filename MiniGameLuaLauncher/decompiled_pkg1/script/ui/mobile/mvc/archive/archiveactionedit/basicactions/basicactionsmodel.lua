local BasicActionsModel = Class("BasicActionsModel", ClassList.UIBaseModel)

function BasicActionsModel:Create(param)
  return ClassList.BasicActionsModel.new(param)
end

function BasicActionsModel:Init(param)
  self.data = {}
  self.define = param.define
  self.data.tabListData = {
    actionType = self.define.ActionType.actions,
    selectTabIndex = 1,
    types = {
      {
        index = 1,
        partType = 1,
        bHide = false,
        nameID = 15260,
        icon = "icon_act_walk.png"
      },
      {
        index = 2,
        partType = 2,
        bHide = false,
        nameID = 12516,
        icon = "icon_act_run.png"
      },
      {
        index = 3,
        partType = 3,
        bHide = false,
        nameID = 12518,
        icon = "icon_act_set.png"
      },
      {
        index = 4,
        partType = 4,
        bHide = false,
        nameID = 12517,
        icon = "icon_act_lie.png"
      },
      {
        index = 5,
        partType = 5,
        bHide = false,
        nameID = 12519,
        icon = "icon_act_swim.png"
      },
      {
        index = 6,
        partType = 6,
        bHide = false,
        nameID = 12520,
        icon = "icon_act_atk.png"
      },
      {
        index = 7,
        partType = 7,
        bHide = false,
        nameID = 12521,
        icon = "icon_act_dead.png"
      },
      {
        index = 8,
        partType = 8,
        bHide = false,
        nameID = 12522,
        icon = "icon_act_strike.png"
      }
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68
  }
  self.data.topTabListData = {
    actionType = self.define.ActionType.actions,
    selectTabIndex = 1,
    types = {
      {
        index = 1,
        partType = 1,
        bHide = false,
        nameID = 20455,
        icon = "icon_custom_all.png"
      },
      {
        index = 2,
        partType = 2,
        bHide = false,
        nameID = 20456,
        icon = "icon_animation_act.png"
      },
      {
        index = 3,
        partType = 3,
        bHide = false,
        nameID = 20458,
        icon = "icon_star_act.png"
      },
      {
        index = 4,
        partType = 4,
        bHide = false,
        nameID = 20457,
        icon = "icon_standard_act.png"
      }
    },
    offsetX = 27,
    offsetY = 10,
    tabHeight = 37,
    tabWidth = 37
  }
  self.data.expressionTabListData = self.define.expressionTabListData
  self.data.expressionTopTabListData = {
    actionType = self.define.ActionType.expression,
    selectTabIndex = 1,
    types = {
      {
        index = 1,
        partType = 1,
        bHide = false,
        nameID = 20455,
        icon = "icon_custom_all.png"
      },
      {
        index = 2,
        partType = 2,
        bHide = false,
        nameID = 20456,
        icon = "icon_animation_act.png"
      },
      {
        index = 3,
        partType = 3,
        bHide = false,
        nameID = 20458,
        icon = "icon_star_act.png"
      },
      {
        index = 4,
        partType = 4,
        bHide = false,
        nameID = 20457,
        icon = "icon_standard_act.png"
      }
    },
    offsetX = 27,
    offsetY = 10,
    tabHeight = 37,
    tabWidth = 37
  }
  self.data.actorViewParam = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      25,
      -320
    },
    actorScale = 1.2,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1.6,
    actorId = 6000,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    randomAnimId1 = 100163,
    randomAnimId2 = 100130,
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorCompareAngle = 360,
    actorOffsetPosX = 70,
    actorOffsetPosY = 350,
    partAnims = {
      100401,
      nil,
      nil,
      100402,
      100403,
      100404,
      nil,
      100405,
      nil
    }
  }
  self.data.actorRotateParam = {
    isDrag = false,
    isRotate = false,
    x = 0,
    y = 0,
    posX = 0,
    posY = 0,
    isVertical = false,
    firstClick = true,
    initModelViewAngle = nil
  }
  self.data.selectIndex = 0
  self.data.officialActions = {}
  self.data.skeleton = {}
  self.data.starFactory = {}
  self.data.totalData = {}
  self.saveData = {}
  self.motionTypeData = {
    stand = {},
    run = {},
    liedown = {},
    sit = {},
    swim = {},
    attack = {},
    die = {},
    behit = {}
  }
  self.data.curActionType = self.define.ActionType.actions
  self:ClearOfficial()
end

function BasicActionsModel:ClearData()
  self.data.starFactory = {}
  self.data.skeleton = {}
  self.data.totalData = {}
end

function BasicActionsModel:InsertTotalData(actionInfo, isInsHead)
  if isInsHead == true then
    table.insert(self.data.totalData, 1, actionInfo)
    return
  end
  table.insert(self.data.totalData, actionInfo)
end

function BasicActionsModel:GetTotalData()
  return self.data.totalData
end

function BasicActionsModel:GetMotionTypeData(actionType, type)
  local tableData = {}
  if actionType == self.define.ActionType.expression then
    type = type + self.define.expressionIndexBase
  end
  if type and 0 < type and type < 19 and self.data.totalData then
    for k, v in pairs(self.data.totalData) do
      if v.Type == type then
        table.insert(tableData, v)
      end
    end
  end
  return tableData
end

function BasicActionsModel:ClearOfficial()
  self.data.officialActions = {}
  self.motionTypeData = {
    stand = {},
    run = {},
    liedown = {},
    sit = {},
    swim = {},
    attack = {},
    die = {},
    behit = {}
  }
  for i = 1, #self.data.expressionTabListData.types do
    local config = self.data.expressionTabListData.types[i]
    self.motionTypeData[config.saveDataField] = {}
  end
end

function BasicActionsModel:SetTotalData(totalData_)
  self.data.totalData = totalData_
end

function BasicActionsModel:InsertOfficialActions(actionInfo)
  table.insert(self.data.officialActions, actionInfo)
end

function BasicActionsModel:GetOfficialActions()
  return self.data.officialActions
end

function BasicActionsModel:SortOfficialActions()
  table.sort(self.data.officialActions, function(t1, t2)
    return t1.ID > t2.ID
  end)
end

function BasicActionsModel:InsertStarFactory(actionInfo)
  table.insert(self.data.starFactory, actionInfo)
end

function BasicActionsModel:GetStarFactory()
  return self.data.starFactory
end

function BasicActionsModel:InsertSkeleton(actionInfo)
  table.insert(self.data.skeleton, actionInfo)
end

function BasicActionsModel:GetSkeleton()
  return self.data.skeleton
end

function BasicActionsModel:ClearSaveData()
  self.saveData = {}
end

function BasicActionsModel:InsetSaveData(type, info, actionType)
  if actionType == self.define.ActionType.expression then
    type = type + self.define.expressionIndexBase
  end
  if type == 1 then
    self.saveData.stand = info
  elseif type == 2 then
    self.saveData.run = info
  elseif type == 3 then
    self.saveData.liedown = info
  elseif type == 4 then
    self.saveData.sit = info
  elseif type == 5 then
    self.saveData.swim = info
  elseif type == 6 then
    self.saveData.attack = info
  elseif type == 7 then
    self.saveData.die = info
  elseif type == 8 then
    self.saveData.behit = info
  else
    local index = type - self.define.expressionIndexBase
    local config = self.data.expressionTabListData.types[index]
    if config and config.saveDataField then
      self.saveData[config.saveDataField] = info
    end
  end
end

function BasicActionsModel:GetMotionType(type)
  if type == 1 then
    return self.motionTypeData.stand
  elseif type == 2 then
    return self.motionTypeData.run
  elseif type == 3 then
    return self.motionTypeData.liedown
  elseif type == 4 then
    return self.motionTypeData.sit
  elseif type == 5 then
    return self.motionTypeData.swim
  elseif type == 6 then
    return self.motionTypeData.attack
  elseif type == 7 then
    return self.motionTypeData.die
  elseif type == 8 then
    return self.motionTypeData.behit
  else
    local index = type - self.define.expressionIndexBase
    local config = self.data.expressionTabListData.types[index]
    if config and config.saveDataField then
      return self.motionTypeData[config.saveDataField]
    end
  end
end

function BasicActionsModel:InsetMotionType(type, info)
  if type == 1 then
    table.insert(self.motionTypeData.stand, info)
  elseif type == 2 then
    table.insert(self.motionTypeData.run, info)
  elseif type == 3 then
    table.insert(self.motionTypeData.liedown, info)
  elseif type == 4 then
    table.insert(self.motionTypeData.sit, info)
  elseif type == 5 then
    table.insert(self.motionTypeData.swim, info)
  elseif type == 6 then
    table.insert(self.motionTypeData.attack, info)
  elseif type == 7 then
    table.insert(self.motionTypeData.die, info)
  elseif type == 8 then
    table.insert(self.motionTypeData.behit, info)
  else
    local index = type - self.define.expressionIndexBase
    local config = self.data.expressionTabListData.types[index]
    if config and config.saveDataField then
      table.insert(self.motionTypeData[config.saveDataField], info)
    end
  end
end

function BasicActionsModel:GetAllSaveData()
  return self.saveData
end

function BasicActionsModel:GetSaveData(type, actionType)
  if actionType == self.define.ActionType.expression then
    type = type + self.define.expressionIndexBase
  end
  if type == 1 then
    if self.saveData.stand then
      return self.saveData.stand
    end
  elseif type == 2 then
    if self.saveData.run then
      return self.saveData.run
    end
  elseif type == 3 then
    if self.saveData.liedown then
      return self.saveData.liedown
    end
  elseif type == 4 then
    if self.saveData.sit then
      return self.saveData.sit
    end
  elseif type == 5 then
    if self.saveData.swim then
      return self.saveData.swim
    end
  elseif self.saveData.attack and type == 6 then
    return self.saveData.attack
  elseif self.saveData.die and type == 7 then
    return self.saveData.die
  elseif self.saveData.behit and type == 8 then
    return self.saveData.behit
  else
    local index = type - self.define.expressionIndexBase
    local config = self.data.expressionTabListData.types[index]
    if config and config.saveDataField and self.saveData[config.saveDataField] then
      return self.saveData[config.saveDataField]
    end
  end
  return nil
end

function BasicActionsModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function BasicActionsModel:GetIncomingParam()
  return self.data.incomingParam
end

function BasicActionsModel:Get()
  return self.data
end

function BasicActionsModel:GetTopTabListData(type)
  if type == self.define.ActionType.expression then
    return self:GetExpressionTopTabListData()
  end
  return self.data.topTabListData
end

function BasicActionsModel:GetTabListData(type)
  if type == self.define.ActionType.expression then
    return self:GetExpressionTabListData()
  end
  return self.data.tabListData
end

function BasicActionsModel:GetSelectTabIndex(type)
  if type == self.define.ActionType.expression then
    return self:GetExpressionSelectTabIndex()
  end
  return self.data.tabListData.selectTabIndex
end

function BasicActionsModel:SetSelectTabIndex(type, index)
  if type == self.define.ActionType.expression then
    self:SetExpressionSelectTabIndex(index)
  else
    self.data.tabListData.selectTabIndex = index
  end
end

function BasicActionsModel:GetTopTabSelectIndex(type)
  if type == self.define.ActionType.expression then
    return self:GetExpressionTopTabSelectIndex()
  end
  return self.data.topTabListData.selectTabIndex
end

function BasicActionsModel:SetTopTabSelectIndex(type, index)
  if type == self.define.ActionType.expression then
    self:SetExpressionTopTabSelectIndex(index)
  else
    self.data.topTabListData.selectTabIndex = index
  end
end

function BasicActionsModel:GetActorViewParam()
  return self.data.actorViewParam
end

function BasicActionsModel:SetActorRotateParamByKey(key, value)
  self.data.actorRotateParam[key] = value
end

function BasicActionsModel:GetActorRotateParamByKey(key)
  return self.data.actorRotateParam[key]
end

function BasicActionsModel:GetActorRotateParam()
  return self.data.actorRotateParam
end

function BasicActionsModel:GetByKey(key)
  return self.data[key]
end

function BasicActionsModel:SetByKey(key, data)
  self.data[key] = data
end

function BasicActionsModel:GetExpressionTabListData()
  return self.data.expressionTabListData
end

function BasicActionsModel:GetExpressionSelectTabIndex()
  return self.data.expressionTabListData.selectTabIndex
end

function BasicActionsModel:SetExpressionSelectTabIndex(index)
  self.data.expressionTabListData.selectTabIndex = index
end

function BasicActionsModel:GetExpressionTopTabListData()
  return self.data.expressionTopTabListData
end

function BasicActionsModel:GetExpressionTopTabSelectIndex()
  return self.data.expressionTopTabListData.selectTabIndex
end

function BasicActionsModel:SetExpressionTopTabSelectIndex(index)
  self.data.expressionTopTabListData.selectTabIndex = index
end

function BasicActionsModel:ChangeActionType(type)
  if type then
    self.data.curActionType = type
  end
end

function BasicActionsModel:GetCurActionType()
  return self.data.curActionType
end

function BasicActionsModel:IsHasBandResource()
  local curSeatData = ARMotionCapture:GetCurSeatData()
  if curSeatData and curSeatData[self.define.sep] and curSeatData[self.define.sep].Motion then
    for k, v in pairs(curSeatData[self.define.sep].Motion) do
      local fileData = ARMotionCapture:IDGetMotionFileData(v.ID)
      if fileData then
        local status = ARMotionCapture:MotionIsViolations(fileData)
        if status then
          return true
        end
      end
    end
  end
  return false
end
