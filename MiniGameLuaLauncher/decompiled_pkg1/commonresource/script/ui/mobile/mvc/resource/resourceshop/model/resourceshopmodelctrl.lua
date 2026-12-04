local ResourceShopModelCtrl = Class("ResourceShopModelCtrl", ClassList.UIBaseCtrl)

function ResourceShopModelCtrl:Create(param)
  return ClassList.ResourceShopModelCtrl.new(param)
end

function ResourceShopModelCtrl:Init(param)
  self.data = {}
  self.define.menuTypes = {
    MAP_MODEL_CLASS,
    RES_MODEL_CLASS,
    EQUIP_MODEL_CLASS,
    PREVIEW_MODEL_CLASS
  }
  self.define.current_menu = 2
  self.define.current_folder = 1
  self.itemInfo = {}
  self.define.VIEW_RADIUS = 6000
  self.define.resourceMaxNum = 10
  self.define.detail_child_index = 1
  self.define.single_animation_cfg = {
    [g_enum_comm.MotionType.CUSTOM] = {
      nameID = 12583,
      icon = "icon_act_default"
    },
    [g_enum_comm.MotionType.STAND] = {
      nameID = 12515,
      icon = "icon_act_walk"
    },
    [g_enum_comm.MotionType.RUN] = {
      nameID = 12516,
      icon = "icon_act_run"
    },
    [g_enum_comm.MotionType.LIE_DOWN] = {
      nameID = 12517,
      icon = "icon_act_lie"
    },
    [g_enum_comm.MotionType.SIT_DOWN] = {
      nameID = 12518,
      icon = "icon_act_set"
    },
    [g_enum_comm.MotionType.SWIMMING] = {
      nameID = 12519,
      icon = "icon_act_swim"
    },
    [g_enum_comm.MotionType.ATTACK] = {
      nameID = 12520,
      icon = "icon_act_atk"
    },
    [g_enum_comm.MotionType.DIE] = {
      nameID = 12521,
      icon = "icon_act_dead"
    },
    [g_enum_comm.MotionType.BEAR_ATTACK] = {
      nameID = 12522,
      icon = "icon_act_strike"
    },
    [g_enum_comm.MotionType.SAY_HELLO] = {
      nameID = 15250,
      iconPath = "ui/animact/icon100140.png"
    },
    [g_enum_comm.MotionType.THINK_DOWN] = {
      nameID = 15251,
      iconPath = "ui/animact/icon100162.png"
    },
    [g_enum_comm.MotionType.WEEP] = {
      nameID = 15252,
      iconPath = "ui/animact/icon100159.png"
    },
    [g_enum_comm.MotionType.GET_ANGRY] = {
      nameID = 15253,
      iconPath = "ui/animact/icon100158.png"
    },
    [g_enum_comm.MotionType.STRETCH_ONESELF] = {
      nameID = 15254,
      iconPath = "ui/animact/icon100163.png"
    },
    [g_enum_comm.MotionType.VICTORY] = {
      nameID = 15255,
      iconPath = "ui/animact/icon100155.png"
    },
    [g_enum_comm.MotionType.THANKS] = {
      nameID = 15256,
      iconPath = "ui/animact/icon100131.png"
    },
    [g_enum_comm.MotionType.LEISURE_ACTION] = {
      nameID = 15257,
      iconPath = "ui/animact/icon100130.png"
    },
    [g_enum_comm.MotionType.FALL_GROUND] = {
      nameID = 15258,
      iconPath = "ui/animact/icon100157.png"
    },
    [g_enum_comm.MotionType.POSE] = {
      nameID = 15259,
      iconPath = "ui/animact/icon100133.png"
    }
  }
  self.define.group_animation_child_type = {
    g_enum_comm.MotionType.STAND,
    g_enum_comm.MotionType.RUN,
    g_enum_comm.MotionType.LIE_DOWN,
    g_enum_comm.MotionType.SIT_DOWN,
    g_enum_comm.MotionType.SWIMMING,
    g_enum_comm.MotionType.ATTACK,
    g_enum_comm.MotionType.DIE,
    g_enum_comm.MotionType.BEAR_ATTACK,
    g_enum_comm.MotionType.SAY_HELLO,
    g_enum_comm.MotionType.THINK_DOWN,
    g_enum_comm.MotionType.WEEP,
    g_enum_comm.MotionType.GET_ANGRY,
    g_enum_comm.MotionType.STRETCH_ONESELF,
    g_enum_comm.MotionType.VICTORY,
    g_enum_comm.MotionType.THANKS,
    g_enum_comm.MotionType.LEISURE_ACTION,
    g_enum_comm.MotionType.FALL_GROUND,
    g_enum_comm.MotionType.POSE
  }
  self.define.subIndexFoldState = false
end

function ResourceShopModelCtrl:Start()
  print("ResourceShopModelCtrl Start")
  self.view.root:setUpdateTime(0.05)
end

function ResourceShopModelCtrl:Reset()
  self.view:DetachModelActor()
end

function ResourceShopModelCtrl:Refresh()
  self.define.detail_child_index = 1
  self.define.current_menu = 2
  self.view:Refresh()
  self.model:UpdateParamInfo()
  self.model:UpdatePreViewType()
  self.view:EnterView()
  self.view:SelectModeID(self.model:GetCurModelResId())
  self.view:SelectModeFileName(self.model:GetCurModelFileName())
  self.view:SelectModeResType(self.model:GetCurModelResType())
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.current_menu then
    self.define.current_menu = incomingParam.current_menu
  end
  local tempname = self.view:GetResModelClassName()
  if tempname and tempname ~= "" then
    self:OrganizeData()
  else
    self.view:ShowLoadDing()
    local itemInfo = self.model:GetItemInfo()
    local resinfolist = GetInst("ResourceService"):GetSkuResourceInfo(itemInfo.uin .. "_" .. itemInfo.id)
    local resinfo = resinfolist[self.model:GetCurrentItemIndex()]
    if resinfo then
      resinfo.begintime = os.time()
      local transData = {
        menuType = 1,
        skuid = resinfo.skuid
      }
      
      local function callback(res_success, skuid, resId_)
        if res_success then
          local curResId = self.model:GetCurModelResId()
          local resinfo = GetInst("ResourceService"):GetPreviewResById(curResId)
          if resinfo and 0 < #resinfo then
            self.define.current_menu = 4
            self.model:UpdatePreViewType()
            self.view:SelectModeID(curResId)
            self:OrganizeData()
            print("ResourceShopModelCtrlResourceShopModelCtrl==" .. resId_ .. "===" .. self.model:GetCurModelResId())
          end
        else
          ShowGameTips(GetS(12605))
          local param = self.model:GetIncomingParam()
          if param._callback then
            param._callback(4)
          end
        end
      end
      
      GetInst("ResourceService"):reqPreviewRes(resinfo.url, resinfo.id, resinfo.type, transData, callback)
    end
  end
end

function ResourceShopModelCtrl:OrganizeData()
  self.view:UpdateModeInfo(self.model:IsPreViewType())
  self:SelectAnimationGroupChild()
end

function ResourceShopModelCtrl:ShopModelAmplifierBtn_OnClick()
  local modelViewData = self.model:GetModelViewData() or {}
  local modelActor = self.view:GetModelActorBody()
  if modelActor then
    modelViewData.modelScale = modelViewData.modelScale + 0.2
    if modelViewData.modelScale >= 1.6 then
      modelViewData.modelScale = 1.6
    end
    modelActor:setScale(modelViewData.modelScale)
  end
end

function ResourceShopModelCtrl:ShopModelReduceBtn_OnClick()
  local modelViewData = self.model:GetModelViewData() or {}
  local modelActor = self.view:GetModelActorBody()
  if modelActor then
    modelViewData.modelScale = modelViewData.modelScale - 0.2
    if modelViewData.modelScale <= 0.4 then
      modelViewData.modelScale = 0.4
    end
    modelActor:setScale(modelViewData.modelScale)
  end
end

function ResourceShopModelCtrl:RotateBtnMouseDown()
  local modelViewData = self.model:GetModelViewData() or {}
  local viewUI = self.view:GetSelectActorView()
  modelViewData.yawAngle = viewUI:getCameraYaw()
  modelViewData.pitchAngle = viewUI:getCameraPitch()
  modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ = viewUI:getCameraPosition(modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ)
  modelViewData.rotateDir = ""
  self.model:SetModelViewData(modelViewData)
end

function ResourceShopModelCtrl:RotateBtnMouseMove()
  local viewUI = self.view:GetSelectActorView()
  if not viewUI then
    return
  end
  if arg5 == 0 then
    local viewData = self.model:GetModelViewData()
    if viewData.rotateDir == "" then
      if math.abs(arg4 - arg2) > math.abs(arg3 - arg1) then
        viewData.rotateDir = "vertical"
      elseif math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
        viewData.rotateDir = "horizontal"
      end
    end
    if viewData.rotateDir == "vertical" then
      local angleY = viewData.pitchAngle + (arg4 - arg2) / 4
      viewUI:setCameraAngle(viewData.yawAngle, angleY, 0)
      local r = self.define.VIEW_RADIUS
      local y = math.sin(math.rad(angleY)) * r
      local tmpR = math.cos(math.rad(angleY)) * r
      local z = math.cos(math.rad(viewData.yawAngle)) * tmpR
      local x = math.sin(math.rad(viewData.yawAngle)) * tmpR
      viewUI:setCameraPosition(-x, y + 1000, -z)
    elseif viewData.rotateDir == "horizontal" then
      local angleX = viewData.yawAngle + (arg3 - arg1) / 4
      viewUI:setCameraAngle(angleX, viewData.pitchAngle, 0)
      local r = self.define.VIEW_RADIUS
      local tmpR = math.cos(math.rad(viewData.pitchAngle)) * r
      local z = math.cos(math.rad(angleX)) * tmpR
      local x = math.sin(math.rad(angleX)) * tmpR
      viewUI:setCameraPosition(-x, viewData.cameraY, -z)
    end
  end
end

function ResourceShopModelCtrl:ModelFrameTemplateLeftBtn_OnClick()
  local menuType = self.define.menuTypes[self.define.current_menu]
  self.define.detail_child_index = self.define.detail_child_index - 1
  if self.define.detail_child_index <= 1 then
    self.define.detail_child_index = 1
  end
  local tempname = self.view:GetCurModelName()
  local ftype = ResourceCenterGetModelType(menuType, tempname)
  if ftype == ACTOR_MODEL or ftype >= FULLY_BLOCK_MODEL and ftype <= FULLY_ACTOR_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX then
    self:SelectAnimationGroupChild()
  end
end

function ResourceShopModelCtrl:ModelFrameTemplateRightBtn_OnClick()
  local menuType = self.define.menuTypes[self.define.current_menu]
  self.define.detail_child_index = self.define.detail_child_index + 1
  local count = #self.define.group_animation_child_type
  if count <= self.define.detail_child_index then
    self.define.detail_child_index = count
  end
  local tempname = self.view:GetCurModelName()
  local ftype = ResourceCenterGetModelType(menuType, tempname)
  if ftype == ACTOR_MODEL or ftype >= FULLY_BLOCK_MODEL and ftype <= FULLY_ACTOR_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX then
    self:SelectAnimationGroupChild()
  end
end

function ResourceShopModelCtrl:SelectAnimationGroupChild()
  self.view:UpdateAnimationIndexSelect()
end

function ResourceShopModelCtrl:ResourceCenterSubIndexFoldClick()
  if self.define.subIndexFoldState then
    self.view:FoldAnimationIndex()
  else
    self.view:UnfoldAnimationIndex()
  end
  self.define.subIndexFoldState = not self.define.subIndexFoldState
end

function ResourceShopModelCtrl:ResourceShopModelSubAnimationClicked()
  local index = this:GetClientID()
  self.view:SelectActionByIndex(index)
end

function ResourceShopModelCtrl:ShopModel_OnUpdate()
  self.view:UpdateUI_WaterMark_UI()
end

function ResourceShopModelCtrl:CloseBtnClicked()
  local isFromLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
  if not isFromLobby and ClientCurGame and ClientCurGame.isOperateUI and not ClientCurGame:isOperateUI() then
    ClientCurGame:setOperateUI(true)
  end
  GetInst("UIManager"):Close(self.define.uiName)
end
