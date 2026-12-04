local FCMSelectCtrl = Class("FCMSelectCtrl", ClassList.UIBaseCtrl)

function FCMSelectCtrl:Create(param)
  return ClassList.FCMSelectCtrl.new(param)
end

function FCMSelectCtrl:Init(param)
  self.super:Init(param)
  self.param = param
  self.define.selectTypeNum = 3
  self.define.selectTypeEnum = {
    EXAMPLE = 1,
    CUSTOM = 2,
    STANDARD = 3
  }
  self.define.descStringID = {
    12553,
    12554,
    20390
  }
  self.define.TICK_MULTIPLY_DIFFERENCE = 100
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameUI()
end

function FCMSelectCtrl:Start()
  self.super:Start()
  self:RegisterEvents()
  self.view:InitView()
  self:SelectType(1)
end

function FCMSelectCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    for i = 1, self.define.selectTypeNum do
      miniUIEventDispatcher:addEventListener(self.view.typeBtn[i], UIEventType_Click, function(obj, context)
        self:TypeBtnClicked(i)
      end)
    end
    miniUIEventDispatcher:addEventListener(self.view.createBtn, UIEventType_Click, function(obj, context)
      self:CreateBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.importBtn, UIEventType_Click, function(obj, context)
      self:ImportBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
  end
end

function FCMSelectCtrl:RegisterEvents()
  self.eventData = self:GetEvents()
  self.msgHandler:regByEventTab(self.eventData)
end

function FCMSelectCtrl:UnRegisterEvents()
  self.msgHandler:unregByEventTab(self.eventData)
end

function FCMSelectCtrl:GetEvents()
  local events = {
    [UgcGameUIDef.common.create_fullycustom_model] = function(eventName, params)
      self:CreateBtnClicked(params)
    end
  }
  return events
end

function FCMSelectCtrl:Refresh()
  self.super:Refresh()
  self.openEditFrame = false
  if CurMainPlayer then
    CurMainPlayer:setAllKeyBindState(false)
  end
  self.model:Refresh()
  self.view:UpdateSelectType(self.model:GetByKey("selectType"))
end

function FCMSelectCtrl:Reset()
  self.super:Reset()
  if CurMainPlayer and not self.openEditFrame then
    CurMainPlayer:closeFullyCustomModelUI(NORMAL_CLOSE)
    CurMainPlayer:setAllKeyBindState(true)
  end
end

function FCMSelectCtrl:OnRemove()
  self:UnRegisterEvents()
end

function FCMSelectCtrl:FGUIHandleEvent(eventName)
end

function FCMSelectCtrl:TypeBtnClicked(index)
  self:SelectType(index)
end

function FCMSelectCtrl:SelectType(chooseType)
  self.model:SetByKey("selectType", chooseType)
  self.view:UpdateSelectType(chooseType)
end

function FCMSelectCtrl:CreateBtnClicked(param)
  local index = self.model:GetByKey("selectType")
  local key = param or ""
  local editType = NEW_NORMALE_FCM_MODEL
  local isstandard = false
  if index == self.define.selectTypeEnum.EXAMPLE and key == "" then
    self:OpenExampleFrame()
    self.msgHandler:dispatcher(UgcGameUIDef.common.update_example_model, {index = 1})
    return
  elseif index == self.define.selectTypeEnum.STANDARD and key == "" then
    if AccountManager:getMultiPlayer() > 0 then
      ShowGameTips(GetS(32105))
      return
    end
    editType = NEW_EXAMPLE_FCM_MODEL
    key = "ar_custom_standard_human"
    isstandard = true
    self.model:SetByKey("exampleName", key)
  elseif key ~= "" then
    editType = NEW_EXAMPLE_FCM_MODEL
  end
  if AR_DEMO and editType == NEW_NORMALE_FCM_MODEL then
    ShowLoadLoopFrame3(true, "file:FullyCustomModelSelectCtrl -- func:CreateBtnClicked")
    AbsAREngine:loadKeyFrames("data/ar_keyframes/arkeyframedata.txt")
  else
    FullyCustomModelMgr:setCurEditModel(key, editType)
    local worldType = 0
    local owid = 0
    if ClientCurGame:isInGame() then
      local desc = AccountManager:getCurWorldDesc()
      if desc then
        worldType = desc.worldtype
      end
      owid = CurWorld and CurWorld:getOWID() or 0
    end
    statisticsInGameToStr(30041, worldType, index, 0, owid)
    self:OpenEditorFrame({type = editType, isstandard = isstandard})
    GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
  end
end

function FCMSelectCtrl:ImportBtnClicked()
  local function callBack(data)
    data.filename = data.filename or ""
    
    data.modeltype = data.modeltype or 0
    local selectType = 2
    if data.classtype == ANIMATION_TYPE then
      FullyCustomModelMgr:setCurEditModel("ar_custom_standard_human", NEW_EXAMPLE_FCM_MODEL)
      LoadCustomMotion(data.filename)
      if ARMotionCapture:IsMotionGroupHaveOffce(data.filename) then
        ShowGameTips(GetS(20463))
      end
      self:OpenEditorFrame({isstandard = true})
      GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
      selectType = 3
    elseif data.modeltype <= BOW_MODEL then
      local t = {
        name = GetS(12616) or "",
        modelID = data.filename,
        parentName = ""
      }
      FullyCustomModelMgr:setCurEditModel("", NEW_NORMALE_FCM_MODEL)
      self:OpenEditorFrame(t)
      GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
    elseif data.modeltype == ACTOR_MODEL then
      ShowGameTips(GetS(12615))
      return
    elseif data.modeltype == FULLY_BLOCK_MODEL or data.modeltype == FULLY_ITEM_MODEL or data.modeltype == FULLY_ACTOR_MODEL then
      FullyCustomModelMgr:setCurEditModel(data.filename or "", NEW_COPY_FCM_MODEL)
      self:OpenEditorFrame({})
      GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
    elseif data.modeltype == FULLY_PACKING_CUSTOM_MODEL then
      FullyCustomModelMgr:setCurEditModel(data.filename or "", NEW_COPY_PACKING_FCM_MODEL)
      self:OpenEditorFrame({})
      GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
    end
    local type = 0
    if data.modeltype == BLOCK_MODEL then
      type = 1
    elseif data.modeltype >= WEAPON_MODEL and data.modeltype <= BOW_MODEL then
      type = 2
    elseif data.modeltype == ACTOR_MODEL then
      type = 3
    elseif data.modeltype == FULLY_BLOCK_MODEL or data.modeltype == FULLY_ITEM_MODEL or data.modeltype == FULLY_ACTOR_MODEL then
      type = 4
    elseif data.modeltype == FULLY_PACKING_CUSTOM_MODEL then
      type = 5
    end
    local worldType = 0
    local owid = 0
    if ClientCurGame:isInGame() then
      local desc = AccountManager:getCurWorldDesc()
      if desc then
        worldType = desc.worldtype
      end
      owid = CurWorld and CurWorld:getOWID() or 0
    end
    statisticsInGameToStr(30041, worldType, selectType, type, owid)
  end
  
  local param = {callBack = callBack}
  if AccountManager:getMultiPlayer() > 0 then
    param.importType = "model"
  end
  self:OpenImportFrame(param)
end

function FCMSelectCtrl:CloseBtnClicked()
  if CurMainPlayer then
    CurMainPlayer:closeFullyCustomModelUI(NORMAL_CLOSE)
    CurMainPlayer:setAllKeyBindState(true)
  end
  self.openEditFrame = true
  GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
end

function FCMSelectCtrl:OpenExampleFrame()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("FullyCustomModelSelectExample", "miniui/miniworld/ugc_fullyCustomModel", "FCMExampleAutoGen")
end

function FCMSelectCtrl:OpenImportFrame(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("FullyCustomModelSelectImport", "miniui/miniworld/ugc_fullyCustomModel", "FCMImportAutoGen", param)
end

function FCMSelectCtrl:OpenEditorFrame(param)
  self.openEditFrame = true
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_miniwork"
  })
  GetInst("MiniUIManager"):OpenUI("FullyCustomModelEditor", "miniui/miniworld/ugc_fullyCustomModel", "FCMEditorAutoGen", param)
end
