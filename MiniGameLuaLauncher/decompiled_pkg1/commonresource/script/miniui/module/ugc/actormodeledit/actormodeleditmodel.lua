local ActorModelEditModel = Class("ActorModelEditModel", ClassList.UIBaseModel)

function ActorModelEditModel:Create(param)
  return ClassList.ActorModelEditModel.new(param)
end

function ActorModelEditModel:Init()
  self.data = {
    boneNumMax = 16,
    avatarBindBoneMax = 80,
    avatarBindSumMax = 80,
    motionMax = 8,
    curSelectBoneIdx = 0,
    curSelectAvatarIdx = 0,
    curSelectOpetateType = "add",
    curSelectMotionIdx = 0,
    t_actorModelData = {},
    t_MapModelClass = {},
    t_ResModelClass = {},
    curSelectTapsIndex = 0,
    curYawAngle = 0,
    curPitchAngle = 0,
    curCamera = {
      x = 0,
      y = 0,
      z = 0
    },
    cuRotateDir = "",
    VIEW_RADIUS = 500,
    coordModelScale = 1,
    subModelSkinDisplay = true,
    ViewTypeENUM = {
      FREE_VIEW = 1,
      END_VIEW = 2,
      FRONT_VIEW = 3,
      VERTICAL_VIEW = 4
    },
    curViewType,
    curModelScale = 0.7,
    CloseTypeENUM = {
      NO_CLOSE = -2,
      NORMAL_CLOSE = -1,
      EDIE_CLOSE = 0,
      SAVE_CLOSE = 1
    },
    curCloseType,
    editableActorModelMax = 144,
    t_EditableActorModel = {},
    curSelEditableType = "map",
    curSelEditableModelIdx = 0,
    curEditModelTemplateType = HUMAN_MODEL,
    curEditModelType = HUMAN_MODEL,
    symmetryOperate = false,
    curCoordType = 0,
    modelViewUI = nil,
    t_avatarRelevance = {
      [HUMAN_MODEL] = {
        Arm_left1 = {
          boneNames = {
            [8] = "Arm_right1"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Arm_right1 = {
          boneNames = {
            [5] = "Arm_left1"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Arm_left2 = {
          boneNames = {
            [9] = "Arm_right2"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Arm_right2 = {
          boneNames = {
            [6] = "Arm_left2"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Arm_left3 = {
          boneNames = {
            [10] = "Arm_right3"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Arm_right3 = {
          boneNames = {
            [7] = "Arm_left3"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Leg_left1 = {
          boneNames = {
            [14] = "Leg_right1"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Leg_right1 = {
          boneNames = {
            [11] = "Leg_left1"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Leg_left2 = {
          boneNames = {
            [15] = "Leg_right2"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Leg_right2 = {
          boneNames = {
            [12] = "Leg_left2"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Leg_left3 = {
          boneNames = {
            [16] = "Leg_right3"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        },
        Leg_right3 = {
          boneNames = {
            [13] = "Leg_left3"
          },
          ReverseX = true,
          ReverseRoll = true,
          ReverseYaw = true
        }
      },
      [QUADRUPED_MODEL] = {
        Arm_left1 = {
          boneNames = {
            [8] = "Arm_right1",
            [11] = "Leg_left1",
            [14] = "Leg_right1"
          }
        },
        Arm_right1 = {
          boneNames = {
            [5] = "Arm_left1",
            [11] = "Leg_left1",
            [14] = "Leg_right1"
          }
        },
        Arm_left2 = {
          boneNames = {
            [9] = "Arm_right2",
            [12] = "Leg_left2",
            [15] = "Leg_right2"
          }
        },
        Arm_right2 = {
          boneNames = {
            [6] = "Arm_left2",
            [12] = "Leg_left2",
            [15] = "Leg_right2"
          }
        },
        Arm_left3 = {
          boneNames = {
            [10] = "Arm_right3",
            [13] = "Leg_left3",
            [16] = "Leg_right3"
          }
        },
        Arm_right3 = {
          boneNames = {
            [7] = "Arm_left3",
            [13] = "Leg_left3",
            [16] = "Leg_right3"
          }
        },
        Leg_left1 = {
          boneNames = {
            [8] = "Arm_right1",
            [5] = "Arm_left1",
            [14] = "Leg_right1"
          }
        },
        Leg_right1 = {
          boneNames = {
            [8] = "Arm_right1",
            [5] = "Arm_left1",
            [11] = "Leg_left1"
          }
        },
        Leg_left2 = {
          boneNames = {
            [6] = "Arm_left2",
            [9] = "Arm_right2",
            [15] = "Leg_right2"
          }
        },
        Leg_right2 = {
          boneNames = {
            [6] = "Arm_left2",
            [9] = "Arm_right2",
            [12] = "Leg_left2"
          }
        },
        Leg_left3 = {
          boneNames = {
            [7] = "Arm_left3",
            [10] = "Arm_right3",
            [16] = "Leg_right3"
          }
        },
        Leg_right3 = {
          boneNames = {
            [7] = "Arm_left3",
            [10] = "Arm_right3",
            [13] = "Leg_left3"
          }
        }
      }
    }
  }
end

function ActorModelEditModel:LoadEditableActorModel()
  self.data.t_EditableActorModel = {
    map = {},
    res = {}
  }
  local num = CustomModelMgr:getCustomActorModelNum(MAP_MODEL_CLASS)
  for i = 1, num do
    local data = CustomModelMgr:getCustomActorModelData(MAP_MODEL_CLASS, i - 1)
    if data and not data.leaveworlddel and CustomModelMgr:getCustomItem(data.modelmark) then
      table.insert(self.data.t_EditableActorModel.map, {
        modelmark = data.modelmark,
        modelname = data.modelname
      })
    end
  end
  num = CustomModelMgr:getCustomActorModelNum(RES_MODEL_CLASS)
  for i = 1, num do
    local data = CustomModelMgr:getCustomActorModelData(RES_MODEL_CLASS, i - 1)
    if data then
      table.insert(self.data.t_EditableActorModel.res, {
        modelmark = data.modelmark,
        modelname = data.modelname
      })
    end
  end
end

function ActorModelEditModel:InitDataForEditFrame()
  self.data.curSelectBoneIdx = 0
  self.data.curSelectAvatarIdx = 0
  self.data.curSelectOpetateType = "add"
  self.data.curSelectMotionIdx = 0
  self.data.curYawAngle = 0
  self.data.curPitchAngle = 0
  self.data.curCamera = {
    x = 0,
    y = 0,
    z = 0
  }
  self.data.cuRotateDir = ""
  self.data.curViewType = self.data.ViewTypeENUM.FREE_VIEW
  self.data.curModelScale = 0.7
  self.data.curCloseType = self.data.CloseTypeENUM.NORMAL_CLOSE
  self.data.curCoordType = 0
  self:InitActorModelData()
  self:LoadModelClass()
  self.data.subModelSkinDisplay = CustomModelMgr:getCurEditActorSkinDisplay()
  self.data.symmetryOperate = false
end

function ActorModelEditModel:InitActorModelData()
  self.data.curEditModelType = CustomModelMgr:getCurEditActorModelType()
  if self.data.curEditModelType == SINGLE_BONE_MODEL then
    self.data.avatarBindBoneMax = 80
  else
    self.data.avatarBindBoneMax = 30
  end
  if self.data.curEditModelType == SINGLE_BONE_MODEL then
    self.data.t_actorModelData = {
      {
        boneName = "Body1",
        data = {},
        nameStr = GetS(12507)
      }
    }
  else
    self.data.t_actorModelData = {
      {
        boneName = "Head",
        data = {},
        nameStr = GetS(12506)
      },
      {
        boneName = "Body1",
        data = {},
        nameStr = GetS(12507) .. 1
      },
      {
        boneName = "Body2",
        data = {},
        nameStr = GetS(12507) .. 2
      },
      {
        boneName = "Body3",
        data = {},
        nameStr = GetS(12507) .. 3
      },
      {
        boneName = "Arm_left1",
        data = {},
        nameStr = GetS(12509) .. 1
      },
      {
        boneName = "Arm_left2",
        data = {},
        nameStr = GetS(12509) .. 2
      },
      {
        boneName = "Arm_left3",
        data = {},
        nameStr = GetS(12509) .. 3
      },
      {
        boneName = "Arm_right1",
        data = {},
        nameStr = GetS(12508) .. 1
      },
      {
        boneName = "Arm_right2",
        data = {},
        nameStr = GetS(12508) .. 2
      },
      {
        boneName = "Arm_right3",
        data = {},
        nameStr = GetS(12508) .. 3
      },
      {
        boneName = "Leg_left1",
        data = {},
        nameStr = GetS(12511) .. 1
      },
      {
        boneName = "Leg_left2",
        data = {},
        nameStr = GetS(12511) .. 2
      },
      {
        boneName = "Leg_left3",
        data = {},
        nameStr = GetS(12511) .. 3
      },
      {
        boneName = "Leg_right1",
        data = {},
        nameStr = GetS(12510) .. 1
      },
      {
        boneName = "Leg_right2",
        data = {},
        nameStr = GetS(12510) .. 2
      },
      {
        boneName = "Leg_right3",
        data = {},
        nameStr = GetS(12510) .. 3
      }
    }
  end
  for i = 1, self.data.boneNumMax do
    if i <= #self.data.t_actorModelData then
      for j = 1, self.data.avatarBindBoneMax do
        local data = CustomModelMgr:getCustomAvatarModelData(self.data.t_actorModelData[i].boneName, j - 1)
        if data == nil then
          break
        end
        local t = {
          modelfilename = data.modelfilename,
          scale = data.scale,
          yaw = data.yaw,
          pitch = data.pitch,
          roll = data.roll,
          x = data.offset_x,
          y = data.offset_y,
          z = data.offset_z
        }
        table.insert(self.data.t_actorModelData[i].data, t)
      end
    end
  end
end

function ActorModelEditModel:LoadModelClass()
  self.data.t_MapModelClass = {}
  self.data.t_ResModelClass = {}
  local num = ResourceCenter:getResClassNum(MAP_LIB)
  for i = 1, num do
    local classInfo = ResourceCenter:getClassInfo(PUBLIC_LIB, i - 1)
    if classInfo then
      local t = GetOneClassAllModel(RES_MODEL_CLASS, classInfo, {
        [BLOCK_MODEL] = true,
        [WEAPON_MODEL] = true,
        [GUN_MODEL] = true,
        [PROJECTILE_MODEL] = true,
        [BOW_MODEL] = true
      })
      table.insert(self.data.t_ResModelClass, {
        classname = classInfo.classname,
        info = t
      })
    end
  end
  num = ResourceCenter:getResClassNum(MAP_LIB)
  for i = 1, num do
    local classInfo = ResourceCenter:getClassInfo(MAP_LIB, i - 1)
    if classInfo then
      local t = GetOneClassAllModel(MAP_MODEL_CLASS, classInfo, {
        [BLOCK_MODEL] = true,
        [WEAPON_MODEL] = true,
        [GUN_MODEL] = true,
        [PROJECTILE_MODEL] = true,
        [BOW_MODEL] = true
      })
      table.insert(self.data.t_MapModelClass, {
        classname = classInfo.classname,
        info = t
      })
    end
  end
end

function ActorModelEditModel:GetEditModelAvatarSum()
  local sum = 0
  for i = 1, #self.data.t_actorModelData do
    sum = sum + #self.data.t_actorModelData[i].data
  end
  return sum
end

function ActorModelEditModel:getBindDefaultCfg(fileName, boneName)
  local t = {
    [HUMAN_MODEL] = "human_" .. boneName,
    [QUADRUPED_MODEL] = "quadruped_" .. boneName,
    [SINGLE_BONE_MODEL] = "single_" .. boneName
  }
  local cfg = edit_actormodel_config[t[self.data.curEditModelType]]
  if cfg then
    return {
      modelfilename = fileName,
      scale = cfg.scale,
      yaw = cfg.yaw,
      pitch = cfg.pitch,
      roll = cfg.roll,
      x = cfg.offset_y,
      y = cfg.offset_x,
      z = cfg.offset_z
    }
  end
  return nil
end

function ActorModelEditModel:ActorBindRelevance(boneName, fileName)
  local t_relbone = self.data.t_avatarRelevance[self.data.curEditModelType][boneName]
  for k, v in pairs(t_relbone.boneNames) do
    if #self.data.t_actorModelData[k].data == 0 and CustomModelMgr:bindCustomAvatar(v, fileName) then
      local t = self:getBindDefaultCfg(fileName, v)
      if t then
        table.insert(self.data.t_actorModelData[k].data, t)
      end
    end
  end
end
