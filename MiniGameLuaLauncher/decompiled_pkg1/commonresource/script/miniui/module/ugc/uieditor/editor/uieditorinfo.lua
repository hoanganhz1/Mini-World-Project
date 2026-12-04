local UIEditorInfo = Class("UIEditorInfo")
local instance

function UIEditorInfo:GetInst()
  if instance == nil then
    instance = ClassList.UIEditorInfo.instance()
  end
  return instance
end

function UIEditorInfo:Init()
  self.modelMG = GetInst("UIEditorModelManager")
  self.sideStatus = UIEditorDef.SIDE_STATUS.normal
  self.data = {}
  self.data.callBackList = {}
  self.data.chooseComponentType = {}
  self.data.editorMode = UIEditorDef.UIEDITOR_STATUS.normal
  self.data.isMoving = false
  self.data.isDraging = false
  self.data.isRotation = false
  self.data.snapShoot = {}
  self.data.editorCtrl = nil
  self.data.cmdManager = nil
  self.data.multNode = nil
  self.data.isMultSelected = false
  self.data.isMultCheck = false
  self.data.selector = {
    [UICOMPONENT_TEXTURE] = {firstType = nil, secondIndex = nil},
    [UICOMPONENT_BUTTON] = {firstType = nil, secondIndex = nil},
    records = {}
  }
end

function UIEditorInfo:setSideStatus(status)
  self.sideStatus = status
end

function UIEditorInfo:getSideStatus()
  return self.sideStatus
end

function UIEditorInfo:changeStatus()
  self.sideStatus = UIEditorDef.SIDE_STATUS.normal == self.sideStatus and UIEditorDef.SIDE_STATUS.switch or UIEditorDef.SIDE_STATUS.normal
  return self.sideStatus
end

function UIEditorInfo:toggleGameModel()
  self.data.callBackList = {}
  self.data.isDraging = false
  self.data.isMoving = false
  self.data.chooseComponentType = {}
end

function UIEditorInfo:clearUp()
  self.data.callBackList = {}
  self.data.isDraging = false
  self.data.isMoving = false
  self.data.editorCtrl = nil
  self.data.cmdManager = nil
  self.data.chooseComponentType = {}
  self.data.multNode = nil
  self.data.isMultSelected = false
  self.data.isMultCheck = false
  self:ResetSelectPage()
end

function UIEditorInfo:leaveEditor()
  self.data.editorMode = UIEditorDef.UIEDITOR_STATUS.normal
  self.data.isDraging = false
  self.data.isMoving = false
  self.data.chooseComponentType = {}
end

function UIEditorInfo:addCallBackTrace(callback, Ty)
  Ty = Ty or 1
  if callback then
    table.insert(self.data.callBackList, {ty = Ty, callback = callback})
  end
end

function UIEditorInfo:getCallBack()
  local len = #self.data.callBackList
  if 0 < len then
    local ret = self.data.callBackList[len]
    table.remove(self.data.callBackList, len)
    return ret
  end
end

function UIEditorInfo:changeEditorModel(status)
  self.data.editorMode = status
end

function UIEditorInfo:curEditorModel(status)
  return self.data.editorMode
end

function UIEditorInfo:setChooseType(param)
  local tmp = {}
  for index, uiType in ipairs(param or {}) do
    tmp[uiType .. ""] = 1
  end
  self.data.chooseComponentType = tmp
end

function UIEditorInfo:canChoose(uiType)
  return uiType and (table.num_pairs(self.data.chooseComponentType) == 0 or self.data.chooseComponentType[uiType .. ""])
end

function UIEditorInfo:isMovingNode()
  return self.data.isMoving
end

function UIEditorInfo:setMovingNodeStatus(isMoving)
  self.data.isMoving = isMoving
end

function UIEditorInfo:isDragingNode()
  return self.data.isDraging
end

function UIEditorInfo:setDragingNodeStatus(isDraging)
  self.data.isDraging = isDraging
end

function UIEditorInfo:isRotationNode()
  return self.data.isRotation
end

function UIEditorInfo:setRotationNode(val)
  self.data.isRotation = val
end

function UIEditorInfo:RecodeSnapshotTime(uiid)
  self.data.snapShoot[uiid] = os.time()
end

function UIEditorInfo:NeedSnapshot(uiid)
  return not self.data.snapShoot[uiid] or os.time() - self.data.snapShoot[uiid] > 60
end

function UIEditorInfo:SetEditorCtrl(ctrl)
  self.data.editorCtrl = ctrl
end

function UIEditorInfo:GetEditorCtrl(ctrl)
  return self.data.editorCtrl
end

function UIEditorInfo:SetCmdManager(mgr)
  self.data.cmdManager = mgr
end

function UIEditorInfo:GetCmdManager()
  return self.data.cmdManager
end

function UIEditorInfo:SetMultNode(multNode)
  self.data.multNode = multNode
end

function UIEditorInfo:GetMultNode()
  return self.data.multNode
end

function UIEditorInfo:SetIsMultSelected(flg)
  self.data.isMultSelected = flg
end

function UIEditorInfo:GetIsMultSelected()
  return self.data.isMultSelected
end

function UIEditorInfo:SetIsMultCheck(flg)
  self.data.isMultCheck = flg
end

function UIEditorInfo:GetIsMultCheck()
  return self.data.isMultCheck
end

function UIEditorInfo:SetSelectPage(fromType, firstType, secondIndex)
  if not self.data.selector then
    return
  end
  if fromType ~= UICOMPONENT_TEXTURE and fromType ~= UICOMPONENT_BUTTON then
    return
  end
  self.data.selector[fromType] = {firstType = firstType, secondIndex = secondIndex}
end

function UIEditorInfo:GetSecondIndex(fromType, firstType)
  if not self.data.selector then
    return -1
  end
  if not fromType or not firstType then
    return -1
  end
  if fromType ~= UICOMPONENT_TEXTURE and fromType ~= UICOMPONENT_BUTTON then
    return -1
  end
  return self.data.selector[fromType].secondIndex or -1
end

function UIEditorInfo:GetPageOffsetY(fromType, firstType, secondIndex)
  if not (fromType and firstType) or not secondIndex then
    return 0
  end
  if not self.data.selector then
    return 0
  end
  if not self.data.selector.records then
    self.data.selector.records = {}
  end
  local records = self.data.selector.records
  for _, record in ipairs(records) do
    if fromType == record.fromType and firstType == record.firstType and secondIndex == record.secondIndex then
      return record.offsetY
    end
  end
  return 0
end

function UIEditorInfo:SetPageOffsetY(fromType, firstType, secondIndex, offsetY)
  if not (fromType and firstType) or not secondIndex then
    return false
  end
  if not self.data.selector or not self.data.selector.records then
    return false
  end
  if not self.data.selector.records then
    self.data.selector.records = {}
  end
  local records = self.data.selector.records
  for _, record in ipairs(records) do
    if fromType == record.fromType and firstType == record.firstType and secondIndex == record.secondIndex then
      record.offsetY = offsetY
      return true
    end
  end
  table.insert(records, {
    fromType = fromType,
    firstType = firstType,
    secondIndex = secondIndex,
    offsetY = offsetY
  })
  return true
end

function UIEditorInfo:ResetSelectPage()
  self.data.selector = {
    [UICOMPONENT_TEXTURE] = {firstType = nil, secondIndex = nil},
    [UICOMPONENT_BUTTON] = {firstType = nil, secondIndex = nil},
    records = {}
  }
end

function UIEditorInfo:GetSelectorData(fromType)
  if not fromType then
    return
  end
  if fromType ~= UICOMPONENT_TEXTURE and fromType ~= UICOMPONENT_BUTTON then
    return
  end
  return self.data.selector[fromType]
end

function UIEditorInfo:SetCanvasScale(scale)
  self.scale = scale
end

function UIEditorInfo:GetCanvasScale()
  return self.scale
end

function UIEditorInfo:SetMaskPanelInfo(name)
  self.showPanelName = name
end

function UIEditorInfo:GetMaskPanelInfo()
  return self.showPanelName
end
