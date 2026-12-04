local FullyCustomModelImportCtrl = Class("FullyCustomModelImportCtrl", ClassList.UIBaseCtrl)

function FullyCustomModelImportCtrl:Create(param)
  return ClassList.FullyCustomModelImportCtrl.new(param)
end

function FullyCustomModelImportCtrl:Init(param)
  self.define.classType = {
    {type = CUSTOM_MODEL_TYPE, class = MAP_MODEL_CLASS},
    {type = CUSTOM_MODEL_TYPE, class = RES_MODEL_CLASS},
    {type = ANIMATION_TYPE, class = MAP_MODEL_CLASS},
    {type = ANIMATION_TYPE, class = RES_MODEL_CLASS}
  }
  self.define.key = {
    "mapModelClass",
    "resModelClass"
  }
  self.define.defaultModelType = {
    BLOCK_MODEL,
    WEAPON_MODEL,
    GUN_MODEL,
    PROJECTILE_MODEL,
    BOW_MODEL,
    ACTOR_MODEL,
    "fcm"
  }
  self.define.DEBUG = true
end

function FullyCustomModelImportCtrl:Start()
end

function FullyCustomModelImportCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.model:Init()
  self.view:InitTabs(param)
  if not param then
    Log("[ERROR]lzl : FullyCustomModelImport get nil IncomingParam")
    return
  end
  if param.modelType then
    self.model:SetByKey("modelType", param.modelType)
  end
  if param.motionType then
    self.model:SetByKey("motionType", param.motionType)
  else
    self.model:SetByKey("motionType", nil)
  end
  if param.importType then
    self.model:SetByKey("importType", param.importType)
  else
    self.model:SetByKey("importType", "all")
  end
  if param.classes then
    self.model:SetByKey("classes", param.classes)
  else
    self:LoadModelClassInfo()
  end
  if param.callBack then
    self.model:SetByKey("callBack", param.callBack)
  else
    Log("[ERROR]lzl : FullyCustomModelImport get nil CallBack!")
  end
  if param.importType then
    if ClientCurGame and ClientCurGame:isInGame() then
      if param.importType == "model" then
        self:UpdateFrame(1)
      else
        self:UpdateFrame(3)
      end
    elseif param.importType == "model" then
      self:UpdateFrame(2)
    else
      self:UpdateFrame(4)
    end
  else
    self:UpdateFrame(1)
  end
end

function FullyCustomModelImportCtrl:Reset()
end

function FullyCustomModelImportCtrl:UpdateFrame(index)
  self.view:UpdateTabs(index)
  self.view:UpdateModelBox(index, self.model:GetByKey("classes")[index], self.model:GetByKey("curType"))
  self.model:SetByKey("curType", index)
end

function FullyCustomModelImportCtrl:LoadModelClassInfo()
  local t = {}
  local modelType = {}
  local keys = self.model:GetByKey("modelType") or self.define.defaultModelType
  for i = 1, #keys do
    modelType[keys[i]] = true
  end
  local motionType = self.model:GetByKey("motionType") or {
    [MotionDataType.SINGLE] = true,
    [MotionDataType.GROUP] = true
  }
  local importType = self.model:GetByKey("importType")
  if importType == "motion" then
    modelType = {}
  elseif importType == "model" then
    motionType = {}
  end
  for i = 1, #self.define.classType do
    t[i] = {}
    local num = ResourceCenter:getResClassNum(self.define.classType[i].class, self.define.classType[i].type)
    for j = 1, num do
      local classInfo = ResourceCenter:getClassInfo(self.define.classType[i].class, j - 1, self.define.classType[i].type)
      if classInfo then
        if self.define.classType[i].type == CUSTOM_MODEL_TYPE then
          local modelInfo = GetOneClassAllModel(self.define.classType[i].class, classInfo, modelType)
          table.insert(t[i], {
            classname = classInfo.classname,
            info = modelInfo,
            classtype = CUSTOM_MODEL_TYPE
          })
        elseif self.define.classType[i].type == ANIMATION_TYPE then
          local motionInfo = GetOndeClassAllMotion(classInfo, motionType)
          table.insert(t[i], {
            classname = classInfo.classname,
            info = motionInfo,
            classtype = ANIMATION_TYPE
          })
        end
      end
    end
  end
  self.model:SetByKey("classes", t)
end

function GetOndeClassAllMotion(classInfo, motionType)
  local t = {}
  local num = classInfo:getModelNum()
  local uin = AccountManager:getUin()
  for i = 1, num do
    local filename = classInfo:getModelName(i - 1)
    local motionData = ARMotionCapture:GetSingleMotionData(filename, uin)
    if motionData then
      local canchoose = false
      if motionType then
        canchoose = motionType[motionData.DataType]
      end
      if canchoose then
        local motionFrom = _G.g_enum_comm.ResCenter.MotionFrom.AR_CAPTURE
        for k, v in pairs(motionData.Motion) do
          if v.From then
            motionFrom = v.From
            break
          end
        end
        if not ARMotionCapture:MotionIsViolations(motionData) then
          table.insert(t, {
            filename = filename,
            motiontype = motionData.DataType,
            canchoose = canchoose,
            motionfrom = motionFrom
          })
        end
      end
    end
  end
  return t
end

function FullyCustomModelImportCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceShopModel")
  if ctrl then
    ctrl:CloseBtnClicked()
  end
end

function FullyCustomModelImportCtrl:ModelClassClicked(index)
  index = index or 1
  self.view:UpdateListFrame(index, self.model:GetByKey("classes")[self.model:GetByKey("curType")][index], self.model:GetByKey("curType"))
end

function FullyCustomModelImportCtrl:BackBtnClicked()
  self.view:BackToClassBox()
  self.model:SetByKey("curModel", nil)
end

function FullyCustomModelImportCtrl:GridBtnClicked(newIndex, fileName, classIndex)
  local t = self.model:GetByKey("classes")[self.model:GetByKey("curType")]
  self.view:UpdateModelGrid(newIndex)
  local curModel = {}
  if t[classIndex] and t[classIndex].info[newIndex] then
    curModel = t[classIndex].info[newIndex]
    if t[classIndex].classtype == ANIMATION_TYPE then
    elseif curModel.modelname and curModel.modelname ~= "" then
      UpdateTipsFrame(curModel.modelname, 0)
    else
      UpdateTipsFrame(GetS(12537), 0)
      curModel.modelname = ""
    end
    curModel.classtype = t[classIndex].classtype
  end
  if not curModel.filename then
    curModel.filename = fileName
  end
  self.model:SetByKey("curModel", curModel)
  local motionData = ARMotionCapture:GetSingleMotionData(curModel.filename)
  if motionData and motionData.DataType == MotionDataType.SINGLE then
    for _, value in pairs(motionData.Motion) do
      UpdateTipsFrame(value.Name or "", 0)
    end
  end
  local param = {}
  param.filename = curModel.filename
  param.restype = curModel.classtype
  param.current_menu = classIndex
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceShopModel", "uiCtrlOpenList")
  if ctrl then
    ctrl.model:SetIncomingParam(param)
    ctrl:Refresh()
  else
    GetInst("UIManager"):Open("ResourceShopModel", param)
  end
end

function FullyCustomModelImportCtrl:ConfirmBtnClicked()
  local callBack = self.model:GetByKey("callBack")
  local select = self.model:GetByKey("curModel")
  if not select then
    return
  end
  if callBack and type(callBack) == "function" then
    local isDownload = false
    if select.modeltype then
      if select.modeltype <= BOW_MODEL and CustomModelMgr:isDownloadCM(select.filename) then
        isDownload = true
      elseif select.modeltype >= FULLY_BLOCK_MODEL and select.modeltype <= FULLY_PACKING_CUSTOM_MODEL and FullyCustomModelMgr:isDownloadFCM(select.filename) then
        isDownload = true
      end
    end
    if select.classtype ~= ANIMATION_TYPE and isDownload then
      MessageBox(5, GetS(16130), function(btn)
        if btn == "left" then
          callBack(select, self.model:GetByKey("curType"))
          self:CloseBtnClicked()
        elseif btn == "right" then
        end
      end)
    else
      callBack(select, self.model:GetByKey("curType"))
      self:CloseBtnClicked()
    end
  end
end
