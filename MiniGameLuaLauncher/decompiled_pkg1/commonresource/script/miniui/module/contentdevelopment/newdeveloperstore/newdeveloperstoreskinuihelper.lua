local NewDeveloperStoreSkinUIHelper = Class("NewDeveloperStoreSkinUIHelper")
local instance

function NewDeveloperStoreSkinUIHelper:GetInst()
  if instance == nil then
    instance = ClassList.NewDeveloperStoreSkinUIHelper.instance()
  end
  return instance
end

function NewDeveloperStoreSkinUIHelper:Init()
  local path = "ui://NewDeveloperStore/Skin/img/"
  self.Acts_Icon = {
    {
      nameID = 12583,
      icon = path .. "icon_act_default"
    },
    {
      nameID = 12515,
      icon = path .. "icon_act_walk"
    },
    {
      nameID = 12516,
      icon = path .. "icon_act_run"
    },
    {
      nameID = 12517,
      icon = path .. "icon_act_lie"
    },
    {
      nameID = 12518,
      icon = path .. "icon_act_set"
    },
    {
      nameID = 12519,
      icon = path .. "icon_act_swim"
    },
    {
      nameID = 12520,
      icon = path .. "icon_act_atk"
    },
    {
      nameID = 12521,
      icon = path .. "icon_act_dead"
    },
    {
      nameID = 12522,
      icon = path .. "icon_act_strike"
    }
  }
  self.VIEW_RADIUS = 500
  self.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraPos = {
      x = 0,
      y = 100,
      z = -500
    },
    rotateDir = "",
    modelScale = 1,
    viewAngle = 0
  }
end

function NewDeveloperStoreSkinUIHelper:AddNewDevStorePkg()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_shop",
    "miniui/miniworld/c_ingame",
    "miniui/miniworld/NewDeveloperStore"
  })
end

function NewDeveloperStoreSkinUIHelper:OpenSkinItemSetFrame(modelInfo, itemData)
  self:AddNewDevStorePkg()
  GetInst("MiniUIManager"):OpenUI("SkinItemSetFrame", "miniui/miniworld/NewDeveloperStore", "SkinItemSetFrameAutoGen", {
    fullScreen = {Type = "Normal"},
    storeMode = 1,
    modelInfo = modelInfo,
    itemData = itemData
  })
end

function NewDeveloperStoreSkinUIHelper:OpenSkinItemDetailFrame(itemData)
  self:AddNewDevStorePkg()
  GetInst("MiniUIManager"):OpenUI("SkinItemDetailFrame", "miniui/miniworld/NewDeveloperStore", "SkinItemDetailFrameAutoGen", {
    fullScreen = {Type = "Normal"},
    storeMode = 1,
    itemData = itemData
  })
end

function NewDeveloperStoreSkinUIHelper:OpenSkinMainStashFrame()
  self:AddNewDevStorePkg()
  GetInst("MiniUIManager"):OpenUI("SkinMain", "miniui/miniworld/NewDeveloperStore", "SkinMainAutoGen", {
    fullScreen = {Type = "Normal"},
    isOpenStash = true
  })
end

function NewDeveloperStoreSkinUIHelper:OpenLibModelSelector(itemData)
  local tmparam = {
    resLibOnly = true,
    callback = function(modelID, modelScale, item)
      if not modelID or modelID == "" then
        return
      end
      local modelInfo = {modelID = modelID, modelScale = modelScale}
      if item and item.def then
        modelInfo.modelClass = item.def.class
        modelInfo.modeltype = item.def.modeltype
        modelInfo.modelfilename = item.def.modelfilename
      end
      self:OpenSkinItemSetFrame(modelInfo, itemData)
    end
  }
  GetInst("UIManager"):Open("AllModelSelector", tmparam)
end

function NewDeveloperStoreSkinUIHelper:ShowSkinModel(modelview, modelInfo, index)
  local index = index or 0
  local body, actorId
  local clear = false
  local scale = modelInfo.modelScale
  local modelClass = modelInfo.modelClass
  local modeltype = modelInfo.modeltype
  local modelfilename = modelInfo.modelfilename
  local tmpBody = modelview:getActorBody(index)
  if tmpBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelview:detachActorBody(tmpBody, index)
    else
      tmpBody:detachUIModelView(modelview, index)
    end
  end
  if modeltype == FULLY_ACTOR_MODEL or modeltype == FULLY_PACKING_CUSTOM_MODEL then
    body = UIActorBodyManager:getCustomActorBody(modelfilename, modeltype, clear, modelClass)
  elseif modeltype == IMPORT_ACTOR_MODEL then
    actorId = 100100
    body = UIActorBodyManager:getCustomActorBody(modelfilename, IMPORT_ACTOR_MODEL, clear, modelClass)
  elseif modeltype == ACTOR_MODEL then
    body = UIActorBodyManager:getCustomActorBody(modelfilename, ACTOR_MODEL, clear)
  else
    body = UIActorBodyManager:getCustomActorBody(modelfilename, modeltype, clear)
  end
  if not GetInst("NewDeveloperStoreSkinUIHelper"):IsSkinResExist({modelInfo = modelInfo}) then
    return
  end
  if body then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelview:attachActorBody(body, index)
    else
      body:attachUIModelView(modelview, index)
    end
    body:setScale(scale)
    if actorId then
      body:playAnimBySeqId(actorId)
    end
  end
end

function NewDeveloperStoreSkinUIHelper:ChangeSkin(uin, modelID)
  if not ChangeModelManager then
    ShowGameTips("ChangeModelManager is nil")
    return
  end
  if modelID then
    ChangeModelManager:changeCustomModel(uin, modelID)
  else
    ChangeModelManager:recoverinitialModel(uin)
  end
end

function NewDeveloperStoreSkinUIHelper:RefreshUsingSkin(uin)
  local skinInfo = GetInst("NewDeveloperStoreSkinDataHelper"):GetUserUsingSkin(uin)
  if not skinInfo then
    self:ChangeSkin(uin)
    return
  end
  local itemData = skinInfo.itemData
  local modelID = itemData and itemData.modelInfo and itemData.modelInfo.modelID
  self:ChangeSkin(uin, modelID)
end

function NewDeveloperStoreSkinUIHelper:IsSkinResExist(itemData)
  if IsDeveloperStoreModeEdit() then
    return true
  end
  if itemData and itemData.modelInfo then
    local modelfilename = itemData.modelInfo.modelfilename
    local skinID = CustomModelMgr and CustomModelMgr:getCustomItemID(modelfilename)
    return skinID ~= -1
  end
  return false
end

function NewDeveloperStoreSkinUIHelper:ScaleMaxClick(actorView)
  local modelViewData = self.modelViewData or {}
  local modelActor = actorView:getActorBody()
  if modelActor then
    modelViewData.modelScale = modelViewData.modelScale + 0.2
    if modelViewData.modelScale >= 1.6 then
      modelViewData.modelScale = 1.6
    end
    modelActor:setScale(modelViewData.modelScale)
  end
end

function NewDeveloperStoreSkinUIHelper:ScaleMinClick(actorView)
  local modelViewData = self.modelViewData or {}
  local modelActor = actorView:getActorBody()
  if modelActor then
    modelViewData.modelScale = modelViewData.modelScale - 0.2
    if modelViewData.modelScale <= 0.4 then
      modelViewData.modelScale = 0.4
    end
    modelActor:setScale(modelViewData.modelScale)
  end
end

function NewDeveloperStoreSkinUIHelper:Model3DTouchBegin(context, actorView)
  if not actorView or tolua.isnull(actorView) then
    return
  end
  local modelViewData = self.modelViewData or {}
  modelViewData.yawAngle = actorView:getCameraYaw()
  modelViewData.pitchAngle = actorView:getCameraPitch()
  modelViewData.cameraPos = actorView:getCameraPosition()
  modelViewData.rotateDir = ""
  modelViewData.start_pos = context:getInput():getPosition()
  context:captureTouch()
  self.modelViewData = modelViewData
end

function NewDeveloperStoreSkinUIHelper:Model3DTouchMove(context, actorView)
  if not actorView or tolua.isnull(actorView) then
    return
  end
  local modelViewData = self.modelViewData
  local cur_pos = context:getInput():getPosition()
  local deltaX = cur_pos.x - modelViewData.start_pos.x
  local deltaY = cur_pos.y - modelViewData.start_pos.y
  if modelViewData.rotateDir == "" then
    if math.abs(deltaX) >= math.abs(deltaY) then
      modelViewData.rotateDir = "horizontal"
    else
      modelViewData.rotateDir = "vertical"
    end
  end
  local r = self.VIEW_RADIUS
  if modelViewData.rotateDir == "vertical" then
    local angleY = modelViewData.pitchAngle + deltaY
    actorView:setCameraAngle(modelViewData.yawAngle, angleY, 0)
    local y = math.sin(math.rad(angleY)) * r
    local tmpR = math.cos(math.rad(angleY)) * r
    local z = math.cos(math.rad(modelViewData.yawAngle)) * tmpR
    local x = math.sin(math.rad(modelViewData.yawAngle)) * tmpR
    actorView:setCameraPosition(-x, y + 100, -z)
  elseif modelViewData.rotateDir == "horizontal" then
    local angleX = modelViewData.yawAngle + deltaX
    actorView:setCameraAngle(angleX, modelViewData.pitchAngle, 0)
    local tmpR = math.cos(math.rad(modelViewData.pitchAngle)) * r
    local z = math.cos(math.rad(angleX)) * tmpR
    local x = math.sin(math.rad(angleX)) * tmpR
    actorView:setCameraPosition(-x, modelViewData.cameraPos.y, -z)
  end
end

function NewDeveloperStoreSkinUIHelper:UpdateActItem(item, index)
  if not item then
    return
  end
  local iconUrl = self.Acts_Icon[index].icon
  if not iconUrl then
    return
  end
  local loader = item:getChild("loader")
  loader:setURL(iconUrl)
  local img_act_bg = item:getChild("img_act_bg")
  img_act_bg:setVisible(true)
end

function NewDeveloperStoreSkinUIHelper:ClickActItem(listview, index, actorView, modelInfo)
  if not (listview and index and actorView and modelInfo) or tolua.isnull(listview) or tolua.isnull(actorView) then
    return
  end
  local len = listview:getNumItems()
  for i = 1, len do
    local item = listview:getChildAt(i - 1)
    if item then
      local img_act_bg = item:getChild("img_act_bg")
      if img_act_bg then
        img_act_bg:setVisible(index ~= i)
      end
    end
  end
  self:PlayAnimation(index, actorView, modelInfo)
end

function NewDeveloperStoreSkinUIHelper:PlayAnimation(index, actorView, modelInfo)
  if not (index and actorView and modelInfo) or tolua.isnull(actorView) then
    return
  end
  local curIndex = index
  local actor = actorView:getActorBody()
  local menuType = RES_MODEL_CLASS
  local filename = modelInfo.modelfilename
  self:StopAnimation(actorView)
  local resType = modelInfo.restype or CUSTOM_MODEL_TYPE
  if resType == ANIMATION_TYPE then
  elseif resType == CUSTOM_MODEL_TYPE then
    local ftype = modelInfo.modeltype
    if ftype == ACTOR_MODEL then
      local animId = 100100 + curIndex - 1
      actor:playAnimBySeqId(animId)
      self.rememberModelActionId = animId
    elseif ftype >= FULLY_BLOCK_MODEL and ftype <= FULLY_PACKING_CUSTOM_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX then
      local animId = 100100 + curIndex - 2
      if curIndex == 1 then
        animId = 0
      end
      actor:playAnimBySeqId(animId)
      self.rememberModelActionId = animId
    end
  end
end

function NewDeveloperStoreSkinUIHelper:StopAnimation(actorView)
  local actor = actorView:getActorBody()
  if self.rememberModelActionId and actor then
    actor:stopAnimBySeqId(self.rememberModelActionId)
    self.rememberModelActionId = nil
  end
end

NewDeveloperStoreSkinUIHelper:GetInst()
