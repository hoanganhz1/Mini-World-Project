local FullyCustomModelEditorModel = Class("FullyCustomModelEditorModel", ClassList.UIBaseModel)

function FullyCustomModelEditorModel:Create(param)
  return ClassList.FullyCustomModelEditorModel.new(param)
end

function FullyCustomModelEditorModel:Init()
  self.data.isLoop = true
  self.data.saveType = 1
  self.data.hasSaved = true
  self.data.actorChangeStatusList = {}
  self.data.modelKey = ""
  self:Refresh()
end

function FullyCustomModelEditorModel:Refresh()
  self.data.editType = 1
  self.data.curSelectBone = nil
  self.data.adjustType = 1
  self.data.isSorting = false
  self.data.moveToBone = nil
  self.data.needAdd = true
  self.data.bonesNum = 0
  self.data.needCreateActorBody = true
  self.data.actionIndex = 1
  self.data.parameterType = 1
  self.data.curSelectKeyFrame = nil
  self.data.tipsAlpha = 1
  self.data.tipsShow = false
  self.data.t_bones = {}
  self.data.m_bones = {}
  self.data.t_keyFrames = {}
  self.data.times = {}
  self.data.modelViewData = {
    viewType = self.define.TYPE_VIEW_FREE,
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    modelScale = 0.7,
    viewAngle = 0
  }
  self.data.action = {
    time = 0,
    tick = 1,
    id = self.define.actionConfig[1].id,
    pause = true,
    isPlaying = false
  }
  self.data.curTick = 1
  self.data.new = {
    type = 1,
    id = "",
    name = "",
    parent
  }
  self.data.classes = {}
  self.data.selectModel = {
    maxClassNum = 0,
    curSelectTab = 1,
    curSelectModelUIName = ""
  }
  self.data.copyName = ""
  self.data.copyTicks = {}
  self.data.clipBoard = {keyFrame = nil, action = nil}
  self.data.isstandard = false
  self:InitKeyFrameTable()
end

function FullyCustomModelEditorModel:GetBonesTree()
  return self.data.t_bones
end

function FullyCustomModelEditorModel:GetBonesMap()
  return self.data.m_bones
end

function FullyCustomModelEditorModel:GetKeyFrameTable()
  return self.data.t_keyFrames
end

function FullyCustomModelEditorModel:SetKeyFrameTable(keyFrames)
  self.data.t_keyFrames = keyFrames
end

function FullyCustomModelEditorModel:LoadModelClassInfo()
  local t = {}
  for i = 1, #self.define.classType do
    t[i] = {}
    local num = ResourceCenter:getResClassNum(self.define.classType[i])
    for j = 1, num do
      local classInfo = ResourceCenter:getClassInfo(self.define.classType[i], j - 1)
      if classInfo then
        local modelInfo = GetOneClassAllModel(self.define.classType[i], classInfo, {
          [BLOCK_MODEL] = true,
          [WEAPON_MODEL] = true,
          [GUN_MODEL] = true,
          [PROJECTILE_MODEL] = true,
          [BOW_MODEL] = true
        })
        table.insert(t[i], {
          classname = classInfo.classname,
          info = modelInfo
        })
      end
    end
  end
  self.model:SetByKey("classes", t)
end

function FullyCustomModelEditorModel:IsKeyFrame(tick)
  local tick = self.data.t_keyFrames[self.data.action.id][tick]
  if tick then
    for k, v in pairs(tick) do
      if k and v then
        return true
      end
    end
  end
  return false
end

function FullyCustomModelEditorModel:GetCurKeyFrame()
  return self:GetKeyFrameByTick(self:GetCurTick())
end

function FullyCustomModelEditorModel:GetKeyFrameByTick(tick)
  return self:GetAction()[tick]
end

function FullyCustomModelEditorModel:GetAction()
  return self:GetKeyFrameTable()[self:GetActionID()]
end

function FullyCustomModelEditorModel:GetKeyFrameNum()
  local t = self:GetKeyFrameTable()
  local num = 0
  t = t[self:GetActionID()]
  if t then
    for k, v in pairs(t) do
      num = num + 1
    end
  end
  return num
end

function FullyCustomModelEditorModel:GetKeyFrameNumByName(name)
  local t = self:GetKeyFrameTable()
  local num = 0
  t = t[self:GetActionID()]
  if t then
    for k, v in pairs(t) do
      if v[name] then
        num = num + 1
      end
    end
  end
  return num
end

function FullyCustomModelEditorModel:FindFrame(id, tick, name)
  local tick = self.data.t_keyFrames[id][tick]
  if tick and tick[name] then
    return tick[name]
  else
    return nil
  end
end

function FullyCustomModelEditorModel:InitKeyFrameTable()
  for i = 1, #self.define.actionConfig do
    local action = self.define.actionConfig[i]
    self.data.t_keyFrames[action.id] = {}
    self.data.times[action.id] = 0
  end
end

function FullyCustomModelEditorModel:InsertKeyFrame(frame)
  if not self.data.t_keyFrames[frame.id][frame.tick] then
    self.data.t_keyFrames[frame.id][frame.tick] = {}
  end
  self.data.t_keyFrames[frame.id][frame.tick][frame.name] = frame
end

function FullyCustomModelEditorModel:GetAllKeyFrameNum()
  local table = self:GetKeyFrameTable()
  local num = 0
  for i = 1, #self.define.standardActionConfig do
    local action = self.define.standardActionConfig[i]
    if action.id ~= 0 then
      t = table[action.id]
      if t then
        for k, v in pairs(t) do
          num = num + 1
        end
      end
    end
  end
  return num
end

function FullyCustomModelEditorModel:GetBonesNumByLevel(level)
  local list = self.data.t_bones[level]
  local num = 0
  for k, v in pairs(list) do
    num = num + 1
  end
  return num
end

function FullyCustomModelEditorModel:FindBoneByID(id)
  local t = self.data.m_bones
  for k, v in pairs(t) do
    if v.id == id then
      return v
    end
  end
  return nil
end

function FullyCustomModelEditorModel:FindBoneByName(name)
  return self.data.m_bones[name]
end

function FullyCustomModelEditorModel:IsBonesParentExpand(bone)
  local cur = bone
  while cur.parent do
    cur = cur.parent
    if not cur.expand then
      return false
    end
  end
  return true
end

function FullyCustomModelEditorModel:CleanBonesData(srcData)
  local bonesNum = 0
  local curLevel = 1
  self.data.t_bones = {}
  local t = self.data.t_bones
  while bonesNum < #srcData do
    for i = 1, #srcData do
      local srcBone = srcData[i]
      local distBone = {}
      local legal = false
      if curLevel == 1 then
        if srcBone.parentName == "" then
          legal = true
        end
      elseif self:FindBoneByName(srcBone.parentName) then
        legal = true
      end
      if legal then
        local parent
        local parentLevel = curLevel - 1
        if 1 <= parentLevel then
          parent = self:FindBoneByName(srcBone.parentName)
        end
        distBone = self:NewStructBone(srcBone)
        if distBone then
          self:AddBone(distBone)
          bonesNum = bonesNum + 1
        else
          Log("CleanBonesData : distBone is nil")
          return
        end
      end
    end
    curLevel = curLevel + 1
  end
end

function FullyCustomModelEditorModel:ClearNewData()
  self.data.new = {}
end

function FullyCustomModelEditorModel:NotifyAncestors(bone, num)
  local cur = bone
  while cur.parent do
    cur = cur.parent
    cur.descendantsNum = cur.descendantsNum + num
  end
end

function FullyCustomModelEditorModel:AddChild(parent, child)
  if parent then
    table.insert(parent.children, child)
    child.parent = parent
    child.parentName = parent.name
    child.level = parent.level + 1
    self:NotifyAncestors(child, 1)
  else
    table.insert(self:GetBonesTree(), child)
    child.level = 1
    child.parent = nil
    child.parentName = ""
  end
end

function FullyCustomModelEditorModel:RemoveChild(parent, child)
  if parent then
    for i = 1, #parent.children do
      if parent.children[i].name == child.name then
        table.remove(parent.children, i)
        parent.descendantsNum = parent.descendantsNum - 1
        child.parent = nil
        child.parentName = ""
        return
      end
    end
  else
    local t = self:GetBonesTree()
    for i = 1, #t do
      if t[i].name == child.name then
        table.remove(t, i)
        return
      end
    end
  end
end

function FullyCustomModelEditorModel:RemoveBone(bone)
  local m = self:GetBonesMap()
  m[bone.name] = nil
  self:RemoveChild(bone.parent, bone)
  self.data.bonesNum = self.data.bonesNum - 1
end

function FullyCustomModelEditorModel:NewStructBone(srcData)
  local bone = {}
  bone.name = srcData.name
  bone.modelID = srcData.modelID
  bone.parentName = srcData.parentName
  local parent
  if bone.parentName ~= "" then
    parent = self:FindBoneByName(bone.parentName)
  else
    parent = nil
  end
  if srcData.show == nil then
    bone.show = true
  else
    bone.show = srcData.show
  end
  bone.isstandard = srcData.isstandard
  if bone.isstandard == true then
    local nb_table = self.define.normal_body_table[bone.name]
    if nb_table then
      bone.not_change = true
      bone.is_hide = nb_table.is_hide or false
      bone.client_name = GetS(nb_table.str) or ""
    end
  end
  if parent then
    bone.parent = parent
    bone.s_level = parent.s_level + 1
    bone.level = parent.level + 1
    bone.num = #parent.children + 1
    if parent.is_hide == true then
      bone.s_level = parent.s_level
    end
  else
    bone.parent = nil
    bone.parentName = ""
    bone.level = 1
    bone.s_level = 1
    bone.num = #self:GetBonesTree() + 1
    if bone.isstandard == true then
      bone.is_hide = false
      self.data.isstandard = true
      bone.client_name = GetS(20464)
      bone.not_change = true
    end
  end
  bone.expand = srcData.expand or true
  bone.children = {}
  if srcData.children then
    for i = 1, #srcData.children do
      table.insert(bone.children, self:NewStructBone(srcData.children[i]))
    end
  end
  bone.descendantsNum = srcData.descendantsNum or 0
  bone.scale = srcData.scale or 1
  bone.subModelScale = srcData.subModelScale or 1
  if srcData.offsetPos then
    bone.offsetPos = {
      x = srcData.offsetPos.x,
      y = srcData.offsetPos.y,
      z = srcData.offsetPos.z
    }
  else
    bone.offsetPos = {
      x = 0,
      y = 0,
      z = 0
    }
  end
  if srcData.subModelPos then
    bone.subModelPos = {
      x = srcData.subModelPos.x,
      y = srcData.subModelPos.y,
      z = srcData.subModelPos.z
    }
  else
    bone.subModelPos = {
      x = 0,
      y = 0,
      z = 0
    }
  end
  if srcData.rotate then
    bone.rotate = {
      pitch = srcData.rotate.pitch,
      yaw = srcData.rotate.yaw,
      roll = srcData.rotate.roll
    }
  else
    bone.rotate = {
      pitch = 0,
      yaw = 0,
      roll = 0
    }
  end
  if srcData.subModelRotate then
    bone.subModelRotate = {
      pitch = srcData.subModelRotate.pitch,
      yaw = srcData.subModelRotate.yaw,
      roll = srcData.subModelRotate.roll
    }
  else
    bone.subModelRotate = {
      pitch = 0,
      yaw = 0,
      roll = 0
    }
  end
  if srcData.isdownload then
    bone.isdownload = true
  else
    bone.isdownload = false
  end
  return bone
end

function FullyCustomModelEditorModel:NewStructFrame(id, tick, bone)
  local frame = {}
  frame.id = id
  frame.tick = tick
  frame.name = bone.name
  frame.scale = bone.scale
  frame.offsetPos = {
    x = bone.offsetPos.x,
    y = bone.offsetPos.y,
    z = bone.offsetPos.z
  }
  frame.rotate = {
    pitch = bone.rotate.pitch,
    yaw = bone.rotate.yaw,
    roll = bone.rotate.roll
  }
  return frame
end

function FullyCustomModelEditorModel:AddBone(bone)
  if self.data.m_bones[bone.name] then
    return
  end
  if bone.parentName == "" then
    table.insert(self.data.t_bones, bone)
  else
    local parent = self:FindBoneByName(bone.parentName)
    table.insert(parent.children, bone)
    self:NotifyAncestors(bone, 1)
  end
  self.data.m_bones[bone.name] = bone
  self.data.bonesNum = self.data.bonesNum + 1
end

function FullyCustomModelEditorModel:GetParameterType()
  return self.data.parameterType
end

function FullyCustomModelEditorModel:SetParameterType(parameterType)
  self.data.parameterType = parameterType
end

function FullyCustomModelEditorModel:GetEditType()
  return self.data.editType
end

function FullyCustomModelEditorModel:SetEditType(editType)
  self.data.editType = editType
end

function FullyCustomModelEditorModel:GetCurTick()
  return self:GetByKey("curTick")
end

function FullyCustomModelEditorModel:SetCurTick(tick)
  self:SetByKey("curTick", tick)
end

function FullyCustomModelEditorModel:GetActionPause()
  return self.data.action.pause
end

function FullyCustomModelEditorModel:SetActionPause(state)
  self.data.action.pause = state
end

function FullyCustomModelEditorModel:GetActionID()
  return self.data.action.id
end

function FullyCustomModelEditorModel:SetActionID(actionID)
  self.data.action.id = actionID
end

function FullyCustomModelEditorModel:GetActionTime()
  if self.data.times[self:GetActionID()] == 0 then
    self.data.times[self:GetActionID()] = self.define.DEFAULT_TIME
  end
  return self.data.times[self:GetActionID()]
end

function FullyCustomModelEditorModel:SetActionTime(time)
  self.data.times[self:GetActionID()] = time
end

function FullyCustomModelEditorModel:GetNewType()
  return self.data.new.type
end

function FullyCustomModelEditorModel:SetNewType(type)
  self.data.new.type = type
end

function FullyCustomModelEditorModel:GetAdjustType()
  return self.data.adjustType
end

function FullyCustomModelEditorModel:SetAdjustType(type)
  self.data.adjustType = type
end

function FullyCustomModelEditorModel:GetBonesNum()
  return self.data.bonesNum
end

function FullyCustomModelEditorModel:SetBonesNum(num)
  self.data.bonesNum = num
end

function FullyCustomModelEditorModel:GetModelViewData()
  return self.data.modelViewData
end

function FullyCustomModelEditorModel:SetModelViewData(viewData)
  self.data.modelViewData = viewData
end

function FullyCustomModelEditorModel:GetModelViewDataModelScale()
  return self.data.modelViewData.modelScale
end

function FullyCustomModelEditorModel:SetModelViewDataModelScale(modelScale)
  self.data.modelViewData.modelScale = modelScale
end

function FullyCustomModelEditorModel:GetModelViewDataViewType()
  return self.data.modelViewData.viewType
end

function FullyCustomModelEditorModel:SetModelViewDataViewType(viewType)
  self.data.modelViewData.viewType = viewType
end

function FullyCustomModelEditorModel:GetCurSelectBone()
  return self.data.curSelectBone
end

function FullyCustomModelEditorModel:SetCurSelectBone(bone)
  self.data.curSelectBone = bone
end

function FullyCustomModelEditorModel:GetCurSelectKeyFrame()
  return self.data.curSelectKeyFrame
end

function FullyCustomModelEditorModel:SetCurSelectKeyFrame(curSelectKeyFrame)
  self.data.curSelectKeyFrame = curSelectKeyFrame
end

function FullyCustomModelEditorModel:GetNewFrameData()
  return self.data.new
end

function FullyCustomModelEditorModel:SetNewData(data)
  self.data.new = data
end

function FullyCustomModelEditorModel:GetActorBody()
  return self.data.actorBody
end

function FullyCustomModelEditorModel:SetActorBody(actorBody)
  self.data.actorBody = actorBody
end

function FullyCustomModelEditorModel:GetIsSorting()
  return self.data.isSorting
end

function FullyCustomModelEditorModel:SetIsSorting(isSorting)
  self.data.isSorting = isSorting
end

function FullyCustomModelEditorModel:GetMoveToBone()
  return self.data.moveToBone
end

function FullyCustomModelEditorModel:SetMoveToBone(moveToBone)
  self.data.moveToBone = moveToBone
end

function FullyCustomModelEditorModel:GetActionIsPlaying()
  return self.data.action.isPlaying
end

function FullyCustomModelEditorModel:SetActionIsPlaying(isPlaying)
  self.data.action.isPlaying = isPlaying
end

function FullyCustomModelEditorModel:GetNeedCreateActorBody()
  return self.data.needCreateActorBody
end

function FullyCustomModelEditorModel:SetNeedCreateActorBody(needCreateActorBody)
  self.data.needCreateActorBody = needCreateActorBody
end

function FullyCustomModelEditorModel:GetCurSelectModelName()
  return self.data.selectModel.curSelectModelUIName
end

function FullyCustomModelEditorModel:SetCurSelectModelName(curSelectModelUIName)
  self.data.selectModel.curSelectModelUIName = curSelectModelUIName
end

function FullyCustomModelEditorModel:GetNeedAdd()
  return self.data.needAdd
end

function FullyCustomModelEditorModel:SetNeedAdd(needAdd)
  self.data.needAdd = needAdd
end

function FullyCustomModelEditorModel:GetIsLoop()
  return self.data.isLoop
end

function FullyCustomModelEditorModel:SetIsLoop(isLoop)
  self.data.isLoop = isLoop
end

function FullyCustomModelEditorModel:GetClipBoardKeyFrame()
  return self.data.clipBoard.keyFrame
end

function FullyCustomModelEditorModel:SetClipBoardKeyFrame(clipBoard)
  self.data.clipBoard.keyFrame = clipBoard
end

function FullyCustomModelEditorModel:GetClipBoardAction()
  return self.data.clipBoard.action
end

function FullyCustomModelEditorModel:SetClipBoardAction(clipBoard)
  self.data.clipBoard.action = clipBoard
end

function FullyCustomModelEditorModel:SetModelKeyActorChangeStatus(status, key, id)
  local fullyCustomModel = FullyCustomModelMgr:getCurEditFullyCustomModel()
  if fullyCustomModel then
    if self.data.modelKey == "" and fullyCustomModel:getKey() ~= "" then
      self.data.modelKey = fullyCustomModel:getKey()
    end
    key = key or self.data.modelKey
    local owid = CurWorld and CurWorld:getOWID() or 0
    if self.data.actorChangeStatusList and key ~= nil and key ~= "" and owid ~= 0 then
      status = status or false
      id = id or self:GetActionID()
      if self.data.actorChangeStatusList[owid] == nil then
        self.data.actorChangeStatusList[owid] = {}
      end
      if self.data.actorChangeStatusList[owid][key] == nil then
        self.data.actorChangeStatusList[owid][key] = {}
      end
      self.data.actorChangeStatusList[owid][key][id] = status
    end
  end
end

function FullyCustomModelEditorModel:GetModelKeyActorChangeStatus(key, id)
  local fullyCustomModel = FullyCustomModelMgr:getCurEditFullyCustomModel()
  if fullyCustomModel then
    if self.data.modelKey == "" and fullyCustomModel:getKey() ~= "" then
      self.data.modelKey = fullyCustomModel:getKey()
    end
    key = key or self.data.modelKey
    id = id or self:GetActionID()
    local owid = CurWorld and CurWorld:getOWID() or 0
    if self.data.actorChangeStatusList and key ~= nil and key ~= "" and owid ~= 0 then
      if self.data.actorChangeStatusList[owid] == nil then
        self.data.actorChangeStatusList[owid] = {}
      end
      if self.data.actorChangeStatusList[owid][key] == nil then
        self.data.actorChangeStatusList[owid][key] = {}
      end
      return self.data.actorChangeStatusList[owid][key][id] or false
    end
  end
  return false
end
