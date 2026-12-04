local ModsLibEditorItemPartMgr = Class("ModsLibEditorItemPartMgr")
local instance

function ModsLibEditorItemPartMgr:GetInst()
  if instance == nil then
    instance = ClassList.ModsLibEditorItemPartMgr.instance()
  end
  return instance
end

function ModsLibEditorItemPartMgr:Init(param)
  self.define = {}
  self.define.maxPartCount = 3
  self.define.SlotTypeCfg = {
    {
      txtName = GetS(33016),
      slottype = 8
    },
    {
      txtName = GetS(33017),
      slottype = 9
    },
    {
      txtName = GetS(33018),
      slottype = 10
    },
    {
      txtName = GetS(33019),
      slottype = 11
    },
    {
      txtName = GetS(33020),
      slottype = 16
    }
  }
  self.data = {}
  self.data.curEditItemDefID = 0
  self.data.m_CurrentEditDef = nil
  self.data.equipData = {
    nSlotType = 0,
    partCount = 0,
    partList = {},
    oldPartList = {}
  }
  self.data.OfficialEquipModels = nil
  self.data.ShowModelBtnState = true
  self.data.AvatorBtnInfo = {}
  self.data.AvatorBtnInfo.BtnState = true
  self.data.AvatorBtnInfo.curSeatID = 0
end

function ModsLibEditorItemPartMgr:OnInit(curEditItemDef)
  print("ModsLibEditorItemPartMgr:OnInit:")
  self:InitData(curEditItemDef)
  self.data.ShowModelBtnState = true
end

function ModsLibEditorItemPartMgr:InitData(curEditItemDef)
  self.data.equipData.nSlotType = 0
  self.data.equipData.partCount = 0
  self.data.equipData.partList = {}
  self.data.equipData.oldPartList = {}
  self.data.curEditItemDefID = curEditItemDef.ID
  self.data.m_CurrentEditDef = curEditItemDef
  for i = 1, self.define.maxPartCount do
    self.data.equipData.partList[i] = {}
    self.data.equipData.oldPartList[i] = {}
  end
  if self:IsCustomEquipTemplate(curEditItemDef.ID) then
    local tooldef = ToolDefCsv:get(curEditItemDef.ID)
    if tooldef then
      self.data.equipData.nSlotType = tooldef.Type
      for i = 1, self.define.maxPartCount do
        self.data.equipData.partList[i].RelevantID = 0
        self.data.equipData.partList[i].nAnchorID = 1105
        self.data.equipData.partList[i].x = 0
        self.data.equipData.partList[i].y = 0
        self.data.equipData.partList[i].z = 0
        self.data.equipData.partList[i].yaw = 0
        self.data.equipData.partList[i].pitch = 0
        self.data.equipData.partList[i].roll = 0
        self.data.equipData.partList[i].scaleX = 1
        self.data.equipData.partList[i].scaleY = 1
        self.data.equipData.partList[i].scaleZ = 1
        self.data.equipData.partList[i].Model = ""
        self.data.equipData.partList[i].MeshType = OMOD_GEN_MESH
        self.data.equipData.partList[i].resClass = RES_MODEL_CLASS
      end
      local TemplatePartList = GetInst("CustomEquipTemplateMgr"):GetPartListByItemID(curEditItemDef.ID)
      if TemplatePartList then
        for i = 1, #TemplatePartList do
          self.data.equipData.partList[i].Model = curEditItemDef.Model
          self.data.equipData.partList[i].MeshType = FULLY_CUSTOM_GEN_MESH
          self.data.equipData.partList[i].resClass = EQUIP_MODEL_CLASS
          self.data.equipData.partList[i].nAnchorID = TemplatePartList[i].nAnchorID
          self.data.equipData.partList[i].x = TemplatePartList[i].x
          self.data.equipData.partList[i].y = TemplatePartList[i].y
          self.data.equipData.partList[i].z = TemplatePartList[i].z
          self.data.equipData.partList[i].yaw = TemplatePartList[i].yaw
          self.data.equipData.partList[i].pitch = TemplatePartList[i].pitch
          self.data.equipData.partList[i].roll = TemplatePartList[i].roll
          self.data.equipData.partList[i].scaleX = TemplatePartList[i].scaleX
          self.data.equipData.partList[i].scaleY = TemplatePartList[i].scaleY
          self.data.equipData.partList[i].scaleZ = TemplatePartList[i].scaleZ
        end
      end
    end
  else
    local itemequipDef = ModEditorMgr:getItemEquipDefById(curEditItemDef.ID)
    if itemequipDef then
      self.data.equipData.nSlotType = itemequipDef.nSlotType
      for i = 1, self.define.maxPartCount do
        local partDef = itemequipDef.partDef[i - 1]
        if partDef then
          self.data.equipData.partCount = self.data.equipData.partCount + 1
          self:CopyPartData(self.data.equipData.partList[i], partDef)
        end
      end
    end
  end
  self:UpdateSlotTypeBtn(self.data.equipData.nSlotType)
  print("ModsLibEditorItemPartMgr:InitData:")
  print(self.data.equipData)
end

function ModsLibEditorItemPartMgr:BindModelView(bShow)
  if nil == bShow then
    bShow = true
  end
  local sefMgr = GetInst("SingleEditorFrameManager")
  local modelview = sefMgr:getWidgets("singleEditorFrameBaseSetNewEditorModelView")
  local modelviewOri = modelview:getOrInitModelView()
  if modelview then
    local partSlot = 4
    if bShow then
      local rolemodelID = AccountManager:getRoleModel()
      local playerBody = UIActorBodyManager:getPlayerBody(rolemodelID, 0, 0, true, false, "")
      if playerBody then
        modelview:setVisible(true)
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          modelviewOri:attachActorBody(playerBody)
        else
          playerBody:attachUIModelView(modelviewOri)
        end
        playerBody:playAnimBySeqId(100108)
        modelviewOri:setRotateAngle(0)
        local partDef = playerBody:GetUIEquipmentPartDef()
        for i = 1, #self.data.equipData.partList do
          self:CopyPartData(partDef, self.data.equipData.partList[i])
          playerBody:putonCustomEquipPart(partDef, partSlot, i - 1)
        end
      end
    else
      local playerBody = modelviewOri:getActorBody()
      playerBody = tolua.cast(playerBody, "ActorBody")
      if playerBody then
        playerBody:takeoffCustomEquip(partSlot)
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          modelviewOri:detachActorBody(playerBody)
        else
          playerBody:detachUIModelView(modelviewOri)
        end
      end
    end
  end
end

function ModsLibEditorItemPartMgr:ShowModelBtnOnClick()
  if self.data.ShowModelBtnState then
    self:SetShowModelBtnState(false)
  else
    self:SetShowModelBtnState(true)
  end
end

function ModsLibEditorItemPartMgr:SetShowModelBtnState(bTick)
  self.data.ShowModelBtnState = bTick
  local sefMgr = GetInst("SingleEditorFrameManager")
  local tickbtnTick = sefMgr:getWidgets("singleEditorFrameBaseSetShowModelBtnTick")
  local itemIcon = sefMgr:getWidgets("singleEditorFrameBaseSetNewSingleEditorIcon")
  if bTick then
    tickbtnTick:setVisible(false)
    itemIcon:setVisible(false)
    self:BindModelView(false)
    self:BindModelView(true)
  else
    tickbtnTick:setVisible(true)
    self:BindModelView(false)
    if sefMgr:getWidgets("singleEditorFrameBaseSetCommonSelModelBtn1Icon"):isVisible() then
      itemIcon:setVisible(true)
    else
      itemIcon:setVisible(false)
    end
  end
end

function ModsLibEditorItemPartMgr:InitShowModelBtnState(isCustomEquip)
  local sefMgr = GetInst("SingleEditorFrameManager")
  local itemIcon = sefMgr:getWidgets("singleEditorFrameBaseSetNewSingleEditorIcon")
  local tickbtn = sefMgr:getWidgets("singleEditorFrameBaseSetShowModelBtn")
  local tickbtnName = sefMgr:getWidgets("singleEditorFrameBaseSetShowModelBtnName")
  if isCustomEquip then
    tickbtn:setVisible(true)
    itemIcon:setVisible(false)
    tickbtnName:setText(GetS(33012))
    self:SetShowModelBtnState(self.data.ShowModelBtnState)
  else
    tickbtn:setVisible(false)
  end
end

function ModsLibEditorItemPartMgr:InitAvatorBtnInfo(bEnterGame)
  print("InitAvatorBtnInfo:")
  self.data.AvatorBtnInfo.curSeatID = AccountManager:avatar_seat_current()
  if bEnterGame then
    print("gongnengframe_onshow:")
    self.data.AvatorBtnInfo.BtnState = true
  else
    print("roleframe_onshow:")
    local body = CurMainPlayer:getBody()
    self.data.AvatorBtnInfo.BtnState = false
    if body then
      local bodytype = body:getBodyType()
      if bodytype == 3 and self.data.AvatorBtnInfo.curSeatID > 0 then
        self.data.AvatorBtnInfo.BtnState = true
      end
    end
    if self.data.AvatorBtnInfo.curSeatID > 0 then
      if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
        if GetInst("MiniUIManager"):IsShown("RoleFrame") then
          GetInst("MiniUIManager"):GetCtrl("RoleFrame"):VisibleAvatorBtn(true)
        end
      else
        getglobal("RoleFrameAvatorBtn"):Show()
      end
      self:UpdateAvatorBtnState()
    elseif GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
      if GetInst("MiniUIManager"):IsShown("RoleFrame") then
        GetInst("MiniUIManager"):GetCtrl("RoleFrame"):VisibleAvatorBtn(false)
      end
    else
      getglobal("RoleFrameAvatorBtn"):Hide()
    end
  end
end

function ModsLibEditorItemPartMgr:UpdateAvatorBtnState(bNeedChangeModel)
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    if GetInst("MiniUIManager"):IsShown("RoleFrame") then
      GetInst("MiniUIManager"):GetCtrl("RoleFrame"):UpdateAvatorBtnState(bNeedChangeModel, self.data.AvatorBtnInfo)
    end
  else
    local worldSid
    local avatorBtn = getglobal("RoleFrameAvatorBtn")
    local normal = getglobal("RoleFrameAvatorBtnNormal")
    local pushed = getglobal("RoleFrameAvatorBtnPushedBG")
    local body = CurMainPlayer:getBody()
    local bodytype = body:getBodyType()
    local playerCustomModel = CurMainPlayer:getCustomModel()
    if playerCustomModel and string.len(playerCustomModel) > 0 then
      avatorBtn:Hide()
    elseif 0 < self.data.AvatorBtnInfo.curSeatID then
      avatorBtn:Show()
      if self.data.AvatorBtnInfo.BtnState then
        normal:SetGray(false)
        pushed:SetGray(false)
        worldSid = tostring(self.data.AvatorBtnInfo.curSeatID)
      else
        normal:SetGray(true)
        pushed:SetGray(true)
      end
      if ClientCurGame:isInGame() and bNeedChangeModel then
        local model = AccountManager:getRoleModel()
        local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), 0)
        local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
        if player then
          CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob(), worldSid)
        end
      end
    end
  end
end

function ModsLibEditorItemPartMgr:AvatorBtnOnClick()
  if self.data.AvatorBtnInfo.BtnState then
    self.data.AvatorBtnInfo.BtnState = false
    self:UpdateAvatorBtnState(true)
    ShowGameTips(GetS(33056), 3)
  else
    self.data.AvatorBtnInfo.BtnState = true
    self:UpdateAvatorBtnState(true)
    ShowGameTips(GetS(33055), 3)
  end
end

function ModsLibEditorItemPartMgr:UpdateAvatorByState(btnState)
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    if GetInst("MiniUIManager"):IsShown("RoleFrame") then
    end
  else
    local avatorBtn = getglobal("RoleFrameAvatorBtn")
    local normal = getglobal("RoleFrameAvatorBtnNormal")
    local pushed = getglobal("RoleFrameAvatorBtnPushedBG")
    local body = CurMainPlayer and CurMainPlayer:getBody()
    self.data.AvatorBtnInfo.curSeatID = AccountManager:avatar_seat_current()
    if self.data.AvatorBtnInfo.curSeatID > 0 then
      avatorBtn:Show()
    else
      avatorBtn:Hide()
    end
    self.data.AvatorBtnInfo.BtnState = btnState
    if body then
      local bodytype = body:getBodyType()
      if bodytype == 3 and self.data.AvatorBtnInfo.curSeatID > 0 then
        self.data.AvatorBtnInfo.BtnState = true
      end
    end
    if self.data.AvatorBtnInfo.BtnState then
      normal:SetGray(false)
      pushed:SetGray(false)
    else
      normal:SetGray(true)
      pushed:SetGray(true)
    end
  end
end

function ModsLibEditorItemPartMgr:UpdateSlotTypeBtn(nSlotType)
  local btnname = GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetCommonSelectEquipSlotBtntitle")
  local txtName = self:GetCurSlotTypeBtnName(nSlotType)
  btnname:setText(txtName)
end

function ModsLibEditorItemPartMgr:getBtnState()
  return self.data.AvatorBtnInfo.BtnState
end

function ModsLibEditorItemPartMgr:SelectEquipSlotType()
  local function callbackOnClose(strType, index, str)
    print("SelectEquipSlotType:callbackOnClose:index = ", index)
    
    if strType == "ok" then
      local SlotTypeCfg = self.define.SlotTypeCfg[index]
      local txtName = SlotTypeCfg.txtName
      self.data.equipData.nSlotType = SlotTypeCfg.slottype
      self:UpdateSlotTypeBtn(SlotTypeCfg.slottype)
    end
  end
  
  local param = {}
  param.OnClose = callbackOnClose
  param.optionList = self.define.SlotTypeCfg
  param.txtTitle = GetS(33013)
  param.txtDesc = GetS(33022)
  GetInst("MiniUIManager"):OpenUI("OptionFrame", "miniui/miniworld/ugc_option", "OptionFrameAutoGen", param)
end

function ModsLibEditorItemPartMgr:GetCurSlotTypeBtnName(nSlotType)
  nSlotType = nSlotType or self.data.equipData.nSlotType
  for i = 1, #self.define.SlotTypeCfg do
    if self.define.SlotTypeCfg[i].slottype == nSlotType then
      return self.define.SlotTypeCfg[i].txtName
    end
  end
  return nil
end

function ModsLibEditorItemPartMgr:GetCurSlotType()
  return self.data.equipData.nSlotType
end

function ModsLibEditorItemPartMgr:OpenEquipEditFrame()
  print("OpenEquipEditFrame:")
  if self.data.ShowModelBtnState then
    self:BindModelView(false)
  end
  local thread_event = "equippartedit"
  local param = {}
  param.originalPartList = self.data.equipData.partList
  
  function param.OnClose(partList)
    local ret = {}
    ret.partList = partList
    threadpool:notify(thread_event, ErrorCode.OK, ret)
  end
  
  GetInst("MiniUIManager"):OpenUI("EditorItemPart", "miniui/miniworld/ugc_editorItemPart", "EditorItemPartAutoGen", param)
  local code, ret = threadpool:wait(thread_event, 10000000)
  if code == ErrorCode.OK and ret and ret.partList then
    self.data.equipData.oldPartList = {}
    for i = 1, self.define.maxPartCount do
      self.data.equipData.oldPartList[i] = {}
      if param.originalPartList[i] then
        self:CopyPartData(self.data.equipData.oldPartList[i], param.originalPartList[i])
      end
    end
    self.data.equipData.partList = {}
    for i = 1, self.define.maxPartCount do
      self.data.equipData.partList[i] = {}
      if ret.partList[i] then
        self:CopyPartData(self.data.equipData.partList[i], ret.partList[i])
      end
    end
    print("ModsLibEditorItemPartMgr:callbackOnSaveUIData:")
    print(self.data.equipData.partList)
  end
  if self.data.ShowModelBtnState then
    self:BindModelView(true)
  end
  return
end

function ModsLibEditorItemPartMgr:OnSave(editDef)
  print("ModsLibEditorItemPartMgr:OnSave:")
  print("ModsLibEditorItemPartMgr:OnSave:")
  print(self.data.equipData)
  local itemequipDef = ModEditorMgr:getItemEquipDefById(editDef.ID)
  if itemequipDef then
    itemequipDef.nSlotType = self.data.equipData.nSlotType
    for i = 1, self.define.maxPartCount do
      local partDef = itemequipDef.partDef[i - 1]
      if partDef then
        self:CopyPartData(partDef, self.data.equipData.partList[i])
      end
    end
  end
  local equipdef = {}
  equipdef.slottype = self.data.equipData.nSlotType
  equipdef.partdefs = {}
  for i = 1, self.define.maxPartCount do
    equipdef.partdefs[i] = {}
    equipdef.partdefs[i].relevantid = self.data.equipData.partList[i].RelevantID
    equipdef.partdefs[i].anchorid = self.data.equipData.partList[i].nAnchorID
    equipdef.partdefs[i].posx = self:FormatNumberByType(1, self.data.equipData.partList[i].x)
    equipdef.partdefs[i].posy = self:FormatNumberByType(1, self.data.equipData.partList[i].y)
    equipdef.partdefs[i].posz = self:FormatNumberByType(1, self.data.equipData.partList[i].z)
    equipdef.partdefs[i].yaw = self:FormatNumberByType(2, self.data.equipData.partList[i].yaw)
    equipdef.partdefs[i].pitch = self:FormatNumberByType(2, self.data.equipData.partList[i].pitch)
    equipdef.partdefs[i].roll = self:FormatNumberByType(2, self.data.equipData.partList[i].roll)
    equipdef.partdefs[i].scalex = self:FormatNumberByType(3, self.data.equipData.partList[i].scaleX)
    equipdef.partdefs[i].scaley = self:FormatNumberByType(3, self.data.equipData.partList[i].scaleY)
    equipdef.partdefs[i].scalez = self:FormatNumberByType(3, self.data.equipData.partList[i].scaleZ)
    equipdef.partdefs[i].custommodel = self.data.equipData.partList[i].Model
    equipdef.partdefs[i].meshtype = self.data.equipData.partList[i].MeshType
    equipdef.partdefs[i].resClass = self.data.equipData.partList[i].resClass
  end
  return equipdef
end

function ModsLibEditorItemPartMgr:CopyPartData(desc, src)
  if desc and src then
    desc.RelevantID = src.RelevantID
    desc.nAnchorID = src.nAnchorID
    desc.x = src.x
    desc.y = src.y
    desc.z = src.z
    desc.yaw = src.yaw
    desc.pitch = src.pitch
    desc.roll = src.roll
    desc.scaleX = self:FormatNumberByType(3, src.scaleX)
    desc.scaleY = self:FormatNumberByType(3, src.scaleY)
    desc.scaleZ = self:FormatNumberByType(3, src.scaleZ)
    desc.Model = src.Model
    desc.MeshType = src.MeshType
    desc.resClass = src.resClass
  end
end

function ModsLibEditorItemPartMgr:IsPartDataValid(partData)
  if partData then
    if partData.RelevantID > 0 then
      return true
    end
    if partData.Model and partData.Model ~= "" then
      return true
    end
  end
  return false
end

function ModsLibEditorItemPartMgr:FormatNumberByType(nFuncType, number)
  local retNumber = number
  if nFuncType == 1 or nFuncType == 2 then
    retNumber = math.floor(number)
  elseif nFuncType == 3 then
    local strFormat = string.format("%.1f", number)
    retNumber = tonumber(strFormat)
  end
  return retNumber
end

function ModsLibEditorItemPartMgr:IsCustomEquip(CopyID)
  if self:IsCustomEquipTemplate(CopyID) then
    return true
  end
  return false
end

function ModsLibEditorItemPartMgr:IsCustomEquipTemplate(itemId)
  local equipTemplateIDs = {
    12226,
    12227,
    12228,
    12229,
    12230,
    10114
  }
  for i = 1, #equipTemplateIDs do
    if itemId and itemId == equipTemplateIDs[i] then
      return true
    end
  end
  return false
end

function ModsLibEditorItemPartMgr:LoadOfficialEquipModelList()
  if nil == self.data.OfficialEquipModels then
    self.data.OfficialEquipModels = {}
    local num = FullyCustomModelMgr:getFullyCustomModelNum(EQUIP_MODEL_CLASS)
    for i = 1, num do
      local pModel = FullyCustomModelMgr:getFullyCustomModelByIndex(EQUIP_MODEL_CLASS, i - 1)
      if pModel then
        local node = {}
        node.model = "fullycustommodel"
        node.filename = pModel:getKey()
        node.modeltype = pModel:getModelType()
        node.name = pModel:getName()
        table.insert(self.data.OfficialEquipModels, node)
      end
    end
  end
  return self.data.OfficialEquipModels or {}
end

function ModsLibEditorItemPartMgr:GetOfficialEquipInfoByIndex(index)
  if self.data.OfficialEquipModels then
    return self.data.OfficialEquipModels[index] or nil
  end
  return nil
end

function ModsLibEditorItemPartMgr:CopyModelFile2Map(owid, itemID, fileName)
  local bIsModPkg = false
  local mod = ModEditorMgr:getCurrentEditMod()
  if mod then
    local dir = mod:getModDirTolua()
    local startPos = string.find(dir, "modpkg")
    if startPos then
      bIsModPkg = true
    end
  end
  local itemequipDef = ModEditorMgr:getItemEquipDefById(itemID)
  if itemequipDef then
    for i = 1, self.define.maxPartCount do
      local partDef = itemequipDef.partDef[i - 1]
      if bIsModPkg and self.data.equipData.oldPartList[i] and self.data.equipData.oldPartList[i].MeshType and self.data.equipData.oldPartList[i].MeshType >= CUSTOM_GEN_MESH and self.data.equipData.oldPartList[i].Model ~= "" and (not partDef or partDef.Model ~= self.data.equipData.oldPartList[i].Model) then
        mod:removeCustomModelByMod(fileName, self.data.equipData.oldPartList[i].Model)
      end
      if partDef and partDef.RelevantID == 0 and partDef.Model and partDef.Model ~= "" then
        if partDef.MeshType == FULLY_CUSTOM_GEN_MESH then
          CheckCopyCustomFileToMap(partDef.Model, FULLY_BLOCK_MODEL, fileName)
        elseif partDef.MeshType == IMPORT_MODEL_GEN_MESH then
          CheckCopyCustomFileToMap(partDef.Model, IMPORT_BLOCK_MODEL, fileName)
        else
          CheckCopyCustomFileToMap(partDef.Model, BLOCK_MODEL, fileName)
        end
      end
    end
  end
end
