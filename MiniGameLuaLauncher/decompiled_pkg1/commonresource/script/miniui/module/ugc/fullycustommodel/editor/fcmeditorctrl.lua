local FCMEditorCtrl = Class("FCMEditorCtrl", ClassList.UIBaseCtrl)

function FCMEditorCtrl:Create(param)
  return ClassList.FCMEditorCtrl.new(param)
end

function FCMEditorCtrl:Init(param)
  self.super:Init(param)
  self.define.iconPathBase = "ui://common/"
  self.define.viewTypeEnum = {
    FREE_VIEW = 1,
    END_VIEW = 2,
    FRONT_VIEW = 3,
    VERTICAL_VIEW = 4
  }
  self.define.adjustEnum = {
    OFFSET = 1,
    ROTATE = 2,
    SCALE = 3
  }
  self.define.adjustKey = {
    "offset",
    "rotate",
    "scale"
  }
  self.define.viewBtnIconUVName = {
    "ico_model_free_white",
    "ico_model_right_white",
    "ico_model_front_white",
    "ico_model_top_white"
  }
  self.define.INDEX_ADJUST_BAR_X = 1
  self.define.INDEX_ADJUST_BAR_Y = 2
  self.define.INDEX_ADJUST_BAR_Z = 3
  self.define.INDEX_ADJUST_BAR_S = 4
  self.define.TYPE_VIEW_FREE = 1
  self.define.TYPE_VIEW_END = 2
  self.define.TYPE_VIEW_FRONT = 3
  self.define.TYPE_VIEW_VERTICAL = 4
  self.define.KEY_ADJUST = {
    {
      "x",
      "y",
      "z"
    },
    {
      "pitch",
      "yaw",
      "roll"
    }
  }
  self.define.EDIT_TYPE_MODEL = 1
  self.define.EDIT_TYPE_ACTION = 2
  self.define.PARAMETER_TYPE_BONE = 1
  self.define.PARAMETER_TYPE_MODEL = 2
  self.define.newFrameTypeEnum = {NEW = 1, MODIFY = 2}
  self.define.VIEW_RADIUS = 500
  self.define.MAX_MODEL_SCALE = 1.3
  self.define.MIN_MODEL_SCALE = 0.1
  self.define.SCALE_DIFFERENCE = 0.1
  self.define.BONE_BTN_SIZE = {X = 346, Y = 61}
  self.define.BONE_BTN_X_DIFFERENCE = 40
  self.define.BONE_BTN_Y_SPACING = 63
  self.define.BONE_BTN_START_Y = 8
  self.define.BONE_BTN_X_TO_PLANE = -8
  self.define.NAME_TO_EXPAND_BTN = 54
  self.define.defaultAdjustType = self.define.adjustEnum.OFFSET
  self.define.MAX_TIME = 300
  self.define.STANDARD_MAX_TIME = 100
  self.select_actor_group = false
  
  local function ACTION(str, id)
    local name
    if type(str) == "number" then
      name = GetS(str)
    elseif type(str) == "string" then
      name = str
    end
    return {name = name, id = id}
  end
  
  self.define.normalActionConfig = {
    ACTION(12583, 0),
    ACTION(12515, 100100),
    ACTION(12516, 100101),
    ACTION(12517, 100102),
    ACTION(12518, 100103),
    ACTION(12519, 100104),
    ACTION(12520, 100105),
    ACTION(12521, 100106),
    ACTION(12522, 100107),
    ACTION(15250, 100140),
    ACTION(15251, 100162),
    ACTION(15252, 100159),
    ACTION(15253, 100158),
    ACTION(15254, 100163),
    ACTION(15255, 100155),
    ACTION(15256, 100131),
    ACTION(15257, 100130),
    ACTION(15258, 100157),
    ACTION(15259, 100133)
  }
  self.define.standardActionConfig = {
    ACTION(12515, 100100),
    ACTION(12516, 100101),
    ACTION(12517, 100102),
    ACTION(12518, 100103),
    ACTION(12519, 100104),
    ACTION(12520, 100105),
    ACTION(12521, 100106),
    ACTION(12522, 100107),
    ACTION(15250, 100140),
    ACTION(15251, 100162),
    ACTION(15252, 100159),
    ACTION(15253, 100158),
    ACTION(15254, 100163),
    ACTION(15255, 100155),
    ACTION(15256, 100131),
    ACTION(15257, 100130),
    ACTION(15258, 100157),
    ACTION(15259, 100133),
    ACTION(12583, 0)
  }
  self.define.maxActionConfigNum = 19
  self.define.actionConfig = self.define.normalActionConfig
  self.define.TICK_MULTIPLY_DIFFERENCE = 100
  self.define.modelType = {
    BLOCK_MODEL,
    WEAPON_MODEL,
    GUN_MODEL,
    PROJECTILE_MODEL,
    BOW_MODEL
  }
  self.define.MAX_LEVEL = 7
  self.define.ADJUST_LIMIT = {
    {MIN = -300, MAX = 300},
    {MIN = -180, MAX = 180},
    {MIN = 0.1, MAX = 2}
  }
  self.define.defaultConfig = self:GetDefaultConfig()
  self.define.BAR_BTN_LEFT = 1
  self.define.BAR_BTN_RIGHT = 2
  self.define.MAX_BONE = 125
  self.define.DEFAULT_TIME = 31
  self.define.IsInitKeyFrameTable = false
  self.define.normal_body_table = {
    Head = {is_hide = false, str = "20419"},
    Neck = {is_hide = false, str = "20420"},
    Bip01 = {is_hide = true, str = "20424"},
    ["Bip01 Neck"] = {is_hide = true, str = "20425"},
    ["Bip01 Spine1"] = {is_hide = false, str = "20421"},
    ["Bip01 Spine"] = {is_hide = true, str = "20422"},
    ["Bip01 Pelvis"] = {is_hide = false, str = "20423"},
    ["Bip01 R Thigh"] = {is_hide = false, str = "20434"},
    ["Bip01 R Calf"] = {is_hide = false, str = "20435"},
    ["Bip01 R Foot"] = {is_hide = false, str = "20436"},
    ["Bip01 L Thigh"] = {is_hide = false, str = "20437"},
    ["Bip01 L Calf"] = {is_hide = false, str = "20438"},
    ["Bip01 L Foot"] = {is_hide = false, str = "20439"},
    ["Bip01 R Clavicle"] = {is_hide = true, str = "20426"},
    ["Bip01 R UpperArm"] = {is_hide = false, str = "20427"},
    ["Bip01 R Forearm"] = {is_hide = false, str = "20428"},
    ["Bip01 R Hand"] = {is_hide = false, str = "20429"},
    ["Bip01 L Clavicle"] = {is_hide = true, str = "20430"},
    ["Bip01 L UpperArm"] = {is_hide = false, str = "20431"},
    ["Bip01 L Forearm"] = {is_hide = false, str = "20432"},
    ["Bip01 L Hand"] = {is_hide = false, str = "20433"}
  }
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameUI()
end

function FCMEditorCtrl:Start()
  self.super:Start()
  self.view.ctrl = self
  self.view.model = self.model
  self:RegisterEvents()
  self.view:InitView()
  self.define.IsInitKeyFrameTable = false
  self.define.actionConfig = self.define.normalActionConfig
  self.model:SetByKey("hasSaved", false)
  self.adjust_change = false
  self.insertFrame_change = false
  self.pasteFrame_change = false
  self.deleteFrame_change = false
  self.select_actor_group = false
  self.touchCoordBegin = false
  local actorBody = self:MgrGetActorBody()
  if actorBody then
    self.view:InitModelView(actorBody)
    actorBody:setScale(self.model:GetModelViewDataModelScale())
  end
  self:CleanDataFromMgr()
  local param = self.model:GetIncomingParam()
  if param then
    if param.name then
      local bone = self.model:NewStructBone(param)
      self.model:AddBone(bone)
      self:MgrAddBone(bone)
      self.model:SetIncomingParam(nil)
    elseif param.type and param.type == NEW_EXAMPLE_FCM_MODEL then
      local map = self.model:GetBonesMap()
      local newMap = {}
      for k, v in pairs(map) do
        local newName = v.name
        if string.find(newName, "#") or string.find(newName, "%$") then
          newName = GetS(string.sub(newName, 2))
          FullyCustomModelMgr:changeCustomBoneName(v.name, newName)
          v.oldName = v.name
          v.name = newName
          if v.parentName ~= "" then
            v.parentName = GetS(string.sub(v.parentName, 2))
          end
        end
        newMap[v.name] = v
      end
      for k, v in pairs(newMap) do
        if v.oldName then
          map[v.oldName] = nil
        end
        map[v.name] = v
        v.oldName = nil
      end
      local keyFrames = self.model:GetKeyFrameTable()
      newMap = {}
      for k, action in pairs(keyFrames) do
        newMap[k] = {}
        for k2, tick in pairs(action) do
          newMap[k][k2] = {}
          for k3, keyFrame in pairs(tick) do
            local newName = keyFrame.name
            if string.find(newName, "#") or string.find(newName, "%$") then
              newName = GetS(string.sub(newName, 2))
              keyFrame.name = newName
            end
            newMap[k][k2][keyFrame.name] = keyFrame
          end
        end
      end
      self.model:SetKeyFrameTable(newMap)
    end
    self.model:SetIncomingParam(nil)
  end
  self:UpdateBoneBox()
  self.view:UpdateSelectActionBtn(1)
  if CurMainPlayer then
    CurMainPlayer:setAllKeyBindState(false)
  end
  self:EditTypeBtnClicked(self.define.EDIT_TYPE_MODEL)
  self.view:UpdateTextBonesNum(self.model:GetBonesNum())
  if self.model:GetByKey("isstandard") == true then
    self.model:SetParameterType(self.define.PARAMETER_TYPE_MODEL)
    self.view.typeFlag:setVisible(true)
  end
  self.view:UpdateParameterBtn(self.model:GetParameterType())
  self.view:SetViewBtnIcon(self.define.viewBtnIconUVName[self.model:GetModelViewDataViewType()])
  self.updateTimer = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
    self:Update()
  end, 0.1, -1, 0, false)
end

function FCMEditorCtrl:RegisterEvents()
  self.eventData = self:GetEvents()
  self.msgHandler:regByEventTab(self.eventData)
end

function FCMEditorCtrl:UnRegisterEvents()
  self.msgHandler:unregByEventTab(self.eventData)
end

function FCMEditorCtrl:GetEvents()
  local events = {
    [UgcGameUIDef.common.loading_save_timeout] = function(eventName, params)
      self:LoadingSaveTimeOut()
    end
  }
  return events
end

function FCMEditorCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.helpBtn, UIEventType_Click, function(obj, context)
      self:HelpBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.help.closeBtn, UIEventType_Click, function(obj, context)
      self:HelpCloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.modelBtn, UIEventType_Click, function(obj, context)
      self:EditTypeBtnClicked(self.define.EDIT_TYPE_MODEL)
    end)
    miniUIEventDispatcher:addEventListener(self.view.actionBtn, UIEventType_Click, function(obj, context)
      self:EditTypeBtnClicked(self.define.EDIT_TYPE_ACTION)
    end)
    miniUIEventDispatcher:addEventListener(self.view.parameterBtn[1], UIEventType_Click, function(obj, context)
      self:ParameterBtnClicked(self.define.PARAMETER_TYPE_BONE)
    end)
    miniUIEventDispatcher:addEventListener(self.view.parameterBtn[2], UIEventType_Click, function(obj, context)
      self:ParameterBtnClicked(self.define.PARAMETER_TYPE_MODEL)
    end)
    miniUIEventDispatcher:addEventListener(self.view.saveExampleBtn, UIEventType_Click, function(obj, context)
      self:SaveExampleBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.saveBtn, UIEventType_Click, function(obj, context)
      self:SaveBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.zoomInBtn, UIEventType_Click, function(obj, context)
      self:ZoomBtnClicked(1)
    end)
    miniUIEventDispatcher:addEventListener(self.view.ZoomOutBtn, UIEventType_Click, function(obj, context)
      self:ZoomBtnClicked(2)
    end)
    miniUIEventDispatcher:addEventListener(self.view.viewBtn, UIEventType_Click, function(obj, context)
      self:ViewBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.root:getChild("ModelView"), UIEventType_TouchBegin, function(obj, context)
      self.touchCoordBegin = self.view.modelView:OnCoordTouchBegin(context:getInput():getPosition(), true)
      self:RotateBtnClicked(obj, context)
    end)
    miniUIEventDispatcher:addEventListener(self.view.root:getChild("ModelView"), UIEventType_TouchMove, function(obj, context)
      self.view.modelView:OnCoordTouchMove(context:getInput():getPosition(), true)
      self:RotateViewMoved(obj, context)
    end)
    miniUIEventDispatcher:addEventListener(self.view.root:getChild("ModelView"), UIEventType_TouchEnd, function(obj, context)
      self.view.modelView:OnCoordTouchEnd(context:getInput():getPosition(), true)
    end)
    for i = 1, 4 do
      miniUIEventDispatcher:addEventListener(self.view.adjust.btn[i], UIEventType_Click, function(obj, context)
        self:AdjustBtnClicked(i)
      end)
      miniUIEventDispatcher:addEventListener(self.view.adjust.bar[i]:getChild("Bar"), UIEventType_Changed, function(obj, context)
        self:AdjustBarValueChanged(i)
        context:stopPropagation()
      end)
      miniUIEventDispatcher:addEventListener(self.view.adjust.bar[i]:getChild("LeftBtn"), UIEventType_Click, function(obj, context)
        self:AdjustBarBtnClicked(self.define.BAR_BTN_LEFT, i)
      end)
      miniUIEventDispatcher:addEventListener(self.view.adjust.bar[i]:getChild("RightBtn"), UIEventType_Click, function(obj, context)
        self:AdjustBarBtnClicked(self.define.BAR_BTN_RIGHT, i)
      end)
    end
    miniUIEventDispatcher:addEventListener(self.view.newBtn, UIEventType_Click, function(obj, context)
      self:NewBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.newFrame.closeBtn, UIEventType_Click, function(obj, context)
      self:NewFrameCloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.newFrame.modelBtn, UIEventType_Click, function(obj, context)
      self:NewFrameSelectModelBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.newFrame.confirmBtn, UIEventType_Click, function(obj, context)
      self:NewFrameConfirmBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.save.closeBtn, UIEventType_Click, function(obj, context)
      self:SaveFrameCloseBtnClicked()
    end)
    for i = 1, 3 do
      miniUIEventDispatcher:addEventListener(self.view.save.typeBtn[i], UIEventType_Click, function(obj, context)
        self:SaveFrameTypeBtnClicked(i)
      end)
    end
    miniUIEventDispatcher:addEventListener(self.view.save.confirmBtn, UIEventType_Click, function(obj, context)
      self:SaveFrameConfirmBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.save.groupBtn, UIEventType_Click, function(obj, context)
      self:SaveFrameActorGroupBtnFrameBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.save.tickBtn, UIEventType_Click, function(obj, context)
      self:SelectActorGroupBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.copyBtn, UIEventType_Click, function(obj, context)
      self:CopyBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.copy.closeBtn, UIEventType_Click, function(obj, context)
      self:CopyFrameCloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.copy.confirmBtn, UIEventType_Click, function(obj, context)
      self:CopyFrameConfirmBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.mask, UIEventType_Click, function(obj, context)
      self:MoreFrameClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.model.new, UIEventType_Click, function(obj, context)
      self:MoreFrameNewBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.model.modify, UIEventType_Click, function(obj, context)
      self:MoreFrameModifyBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.model.sort, UIEventType_Click, function(obj, context)
      self:MoreFrameSortBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.model.hide, UIEventType_Click, function(obj, context)
      self:MoreFrameHideBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.model.delete, UIEventType_Click, function(obj, context)
      self:MoreFrameDeleteBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.move.moveSame, UIEventType_Click, function(obj, context)
      self:MoreFrameMoveSameLevelBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.move.moveChild, UIEventType_Click, function(obj, context)
      self:MoreFrameMoveChildLevelBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.move.cancel, UIEventType_Click, function(obj, context)
      self:MoreFrameCancelBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.no.insert, UIEventType_Click, function(obj, context)
      self:ActionBoxAddBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.no.paste, UIEventType_Click, function(obj, context)
      self:MoreFramePasteKeyFrameBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.have.copy, UIEventType_Click, function(obj, context)
      self:MoreFrameCopyKeyFrameBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.have.paste, UIEventType_Click, function(obj, context)
      self:MoreFramePasteKeyFrameBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.have.delete, UIEventType_Click, function(obj, context)
      self:ActionBoxDeleteBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.action.copy, UIEventType_Click, function(obj, context)
      self:CopyActionBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.action.paste, UIEventType_Click, function(obj, context)
      self:PasteActionBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.action.clear, UIEventType_Click, function(obj, context)
      self:ClearActionBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.action.save, UIEventType_Click, function(obj, context)
      self:SaveActionBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.more.btns.action.load, UIEventType_Click, function(obj, context)
      self:LoadActionBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.setTime, UIEventType_Click, function(obj, context)
      self:SetTimeBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.setTime.closeBtn, UIEventType_Click, function(obj, context)
      self:SetTimeFrameCloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.setTime.confirmBtn, UIEventType_Click, function(obj, context)
      self:SetTimeFrameConfirmBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.control, UIEventType_Click, function(obj, context)
      self:ActionBoxControlBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.last, UIEventType_Click, function(obj, context)
      self:ActionBoxLastBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.next, UIEventType_Click, function(obj, context)
      self:ActionBoxNextBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.loop, UIEventType_Click, function(obj, context)
      self:ActionBoxLoopBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.forward, UIEventType_Click, function(obj, context)
      self:ActionBoxForwardBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.backward, UIEventType_Click, function(obj, context)
      self:ActionBoxBackwardBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.insertMore, UIEventType_Click, function(obj, context)
      self:ActionBoxMoreBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.deleteMore, UIEventType_Click, function(obj, context)
      self:ActionBoxMoreBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.dropdown, UIEventType_Click, function(obj, context)
      self:ActionBoxSelectActionBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.dropdown:getChildByPath("popup.closeBtn"), UIEventType_Click, function(obj, context)
      self:ActionBoxDropDownSelectFrameCloseClicked()
      context:stopPropagation()
    end)
    miniUIEventDispatcher:addEventListener(self.view.action.moreBtn, UIEventType_Click, function(obj, context)
      self:ActionMoreBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.deleteKeyFrame.leftBtn, UIEventType_Click, function(obj, context)
      self:DeleteKeyFrameFrameBtnClicked(1)
    end)
    miniUIEventDispatcher:addEventListener(self.view.deleteKeyFrame.rightBtn, UIEventType_Click, function(obj, context)
      self:DeleteKeyFrameFrameBtnClicked(2)
    end)
    miniUIEventDispatcher:addEventListener(self.view.saveActorFrame.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseSaveActorFrameBtnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.saveActorFrame.cancelBtn, UIEventType_Click, function(obj, context)
      self:CloseSaveActorFrameBtnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.saveActorFrame.confirmBtn, UIEventType_Click, function(obj, context)
      self:SaveActorFrameConfirmBtnClick()
    end)
  end
end

function FCMEditorCtrl:Refresh()
  self.super:Refresh()
end

function FCMEditorCtrl:Reset()
  self.super:Reset()
  if CurMainPlayer then
    CurMainPlayer:setAllKeyBindState(true)
  end
  local model = FullyCustomModelMgr:getCurEditFullyCustomModel()
  if model then
    self.model:SetActionPause(true)
    self.model:SetIsSorting(false)
    if CurMainPlayer then
      self:DetachModelviewActorbody()
      local name = ""
      local desc = ""
      name = model:getName()
      desc = model:getDesc()
      CurMainPlayer:closeFullyCustomModelUI(ONLY_SAVE, model:getName(), model:getDesc())
      self.model:SetByKey("hasSaved", true)
    else
      Log("CloseBtnClicked: CurMainPlayer is nil")
    end
  end
end

function FCMEditorCtrl:OnRemove()
  if self.updateTimer then
    GetInst("MiniUIScheduler"):unreg(self.updateTimer)
    self.updateTimer = nil
  end
  self:UnRegisterEvents()
end

function FCMEditorCtrl:FGUIHandleEvent(eventName)
end

function FCMEditorCtrl:GetDefaultConfig()
  local cfg = edit_fullycustommodel_config
  if cfg then
    return cfg
  end
  Log("error : edit_fullycustommodel_config is nil")
  return nil
end

function FCMEditorCtrl:LoadActorRefresh()
  local index = self.model:GetByKey("actionIndex") or 1
  self.model:SetByKey("hasSaved", false)
  self.model:Refresh()
  self.view:Refresh()
  self.adjust_change = true
  self.model:SetModelKeyActorChangeStatus(true)
  local actorBody = self:MgrGetActorBody()
  if actorBody then
    self.view:InitModelView(actorBody)
    actorBody:setScale(self.model:GetModelViewDataModelScale())
  end
  self:CleanDataFromMgr()
  self:UpdateBoneBox()
  if CurMainPlayer then
    CurMainPlayer:setAllKeyBindState(false)
  end
  self:EditTypeBtnClicked(self.define.EDIT_TYPE_ACTION)
  self.view:UpdateTextBonesNum(self.model:GetBonesNum())
  self.view:SetViewBtnIcon(self.define.viewBtnIconUVName[self.model:GetModelViewDataViewType()])
  self:DropDownSelectBtnClicked(index)
end

function FCMEditorCtrl:CleanDataFromMgr()
  local fullyCustomModel = FullyCustomModelMgr:getCurEditFullyCustomModel()
  if not fullyCustomModel then
    Log("FCMEditorCtrl:CleanDataFromMgr() return nil")
    return
  end
  local outermostBonesNum = fullyCustomModel:getBoneDataNum()
  self.model:SetByKey("modelKey", fullyCustomModel:getKey())
  local param = self.model:GetIncomingParam() or {}
  for i = 1, outermostBonesNum do
    local fullyCustomBoneData = fullyCustomModel:getBoneDataByIndex(i - 1)
    self:_CleanDataFromMgr(fullyCustomBoneData, param.isstandard or false)
  end
  self.view:CreateDropDownSelectBtn(self.define.maxActionConfigNum)
  local map = self.model:GetBonesMap()
  local bonesNum = 0
  for k, v in pairs(map) do
    bonesNum = bonesNum + 1
  end
  self.model:SetByKey("bonesNum", bonesNum)
end

function FCMEditorCtrl:_CleanDataFromMgr(fullyCustomBoneData, isStandard)
  local t_keyFrame = self.model:GetKeyFrameTable()
  local times = self.model:GetByKey("times")
  local bone = {}
  if isStandard == true and FullyCustomModelMgr.changeCustomBoneStandard then
    FullyCustomModelMgr:changeCustomBoneStandard(fullyCustomBoneData.name, true)
  end
  if fullyCustomBoneData.fathername == "" and fullyCustomBoneData.isstandard == true then
    FullyCustomModelMgr:changeCustomBoneName(fullyCustomBoneData.name, "Scene Root")
  end
  bone.name = fullyCustomBoneData.name
  bone.parentName = fullyCustomBoneData.fathername
  bone.modelID = fullyCustomBoneData.model
  bone.isstandard = fullyCustomBoneData.isstandard or false
  bone.show = fullyCustomBoneData.show
  bone.offsetPos = {
    x = 0,
    y = 0,
    z = 0
  }
  bone.offsetPos.x, bone.offsetPos.y, bone.offsetPos.z = fullyCustomBoneData:getOffsetPos(bone.offsetPos.x, bone.offsetPos.y, bone.offsetPos.z)
  bone.rotate = {
    pitch = 0,
    yaw = 0,
    roll = 0
  }
  bone.rotate.yaw, bone.rotate.pitch, bone.rotate.roll = fullyCustomBoneData:getRotate(bone.rotate.yaw, bone.rotate.pitch, bone.rotate.roll)
  bone.rotate.yaw = math.floor(bone.rotate.yaw + 0.5)
  bone.rotate.pitch = math.floor(bone.rotate.pitch + 0.5)
  bone.rotate.roll = math.floor(bone.rotate.roll + 0.5)
  bone.scale = tonumber(string.format("%.1f", fullyCustomBoneData.scale))
  bone.subModelPos = {
    x = 0,
    y = 0,
    z = 0
  }
  bone.subModelPos.x, bone.subModelPos.y, bone.subModelPos.z = fullyCustomBoneData:getSubModelPos(bone.subModelPos.x, bone.subModelPos.y, bone.subModelPos.z)
  bone.subModelRotate = {
    pitch = 0,
    yaw = 0,
    roll = 0
  }
  bone.subModelRotate.yaw, bone.subModelRotate.pitch, bone.subModelRotate.roll = fullyCustomBoneData:getSubModelRotate(bone.subModelRotate.yaw, bone.subModelRotate.pitch, bone.subModelRotate.roll)
  bone.subModelRotate.yaw = math.floor(bone.subModelRotate.yaw + 0.5)
  bone.subModelRotate.pitch = math.floor(bone.subModelRotate.pitch + 0.5)
  bone.subModelRotate.roll = math.floor(bone.subModelRotate.roll + 0.5)
  bone.subModelScale = tonumber(string.format("%.1f", fullyCustomBoneData.submodelscale))
  bone.isdownload = fullyCustomBoneData.isdownload
  self.model:AddBone(self.model:NewStructBone(bone))
  if self.model:GetByKey("isstandard") == true and not self.define.IsInitKeyFrameTable then
    self.define.actionConfig = self.define.standardActionConfig
    self.model:InitKeyFrameTable()
    self.define.IsInitKeyFrameTable = true
  end
  local childrenNum = fullyCustomBoneData:getChildBoneDataNum()
  for i = 1, childrenNum do
    self:_CleanDataFromMgr(fullyCustomBoneData:getChildBoneDat(i - 1), isStandard)
  end
  local frameNum = fullyCustomBoneData:getCustomMotionDataNum()
  for i = 1, frameNum do
    local action = fullyCustomBoneData:getCustomMotionData(i - 1)
    local t = self:TickToFrame(action.time)
    if t > times[action.id] then
      times[action.id] = t
    end
    if not t_keyFrame[action.id] then
      t_keyFrame[action.id] = {}
    end
    for j = 1, action:getFrameKeyNum() do
      local tick = action:getTick(j - 1)
      if -1 < tick then
        local frame = {
          name = bone.name,
          id = action.id,
          scale = 1,
          offsetPos = {
            x = 0,
            y = 0,
            z = 0
          },
          rotate = {
            pitch = 0,
            yaw = 0,
            roll = 0
          }
        }
        frame.tick = self:TickToFrame(tick)
        if frame.tick > times[action.id] then
          times[action.id] = frame.tick
        end
        if not t_keyFrame[action.id][frame.tick] then
          t_keyFrame[action.id][frame.tick] = {}
        end
        frame.offsetPos.x, frame.offsetPos.y, frame.offsetPos.z = action:getOffsetPos(j - 1, frame.offsetPos.x, frame.offsetPos.y, frame.offsetPos.z)
        frame.rotate.yaw, frame.rotate.pitch, frame.rotate.roll = action:getRotate(j - 1, frame.rotate.yaw, frame.rotate.pitch, frame.rotate.roll)
        frame.rotate.yaw = math.floor(frame.rotate.yaw + 0.5)
        frame.rotate.pitch = math.floor(frame.rotate.pitch + 0.5)
        frame.rotate.roll = math.floor(frame.rotate.roll + 0.5)
        frame.scale = action:getScale(j - 1)
        t_keyFrame[action.id][frame.tick][frame.name] = frame
      end
    end
  end
end

function FCMEditorCtrl:TimeLineUpdate()
  this:setUpdateTime(0.1)
  if self.model:GetActionPause() then
  else
    local tick = self.model:GetCurTick()
    local time = self.model:GetActionTime()
    if tick >= time then
      self.model:SetActionPause(true)
      self.model:SetCurTick(time)
      self:PauseAtTick(time)
      if self.model:GetIsLoop() then
        tick = 1
        self:PauseAtTick(1)
        self.model:SetCurTick(1)
        self.view:UpdateTimePointer(1)
        self:MgrPauseMotion(false, self.model:GetCurTick())
        self.model:SetActionPause(false)
      else
        ShowGameTips(GetS(12591))
        self.view:UpdateActionBtn(tick)
        self.view:UpdateActionControlBtn(true)
      end
    else
      tick = tick + 1
    end
    self.view:UpdateTimePlane(tick)
    self.view:UpdateTimePointer(tick)
    self.model:SetCurTick(tick)
  end
end

function FCMEditorCtrl:Update()
  self:TimeLineUpdate()
end

function FCMEditorCtrl:Play()
  local actorBody = self:MgrGetActorBody()
  if actorBody then
    self:MgrPauseMotion(false, self.model:GetCurTick())
    self.model:SetActionPause(false)
  end
end

function FCMEditorCtrl:Stop()
  local actorBody = self:MgrGetActorBody()
  if actorBody then
    self:PauseAtTick(self.model:GetCurTick())
    self.model:SetActionPause(true)
    self.view:UpdateActionControlBtn(self.model:GetActionPause())
  end
end

function FCMEditorCtrl:SaveExampleBtnClicked()
  self.model:SetActionPause(true)
  if CurMainPlayer then
    self:DetachModelviewActorbody()
    local model = FullyCustomModelMgr:getCurEditFullyCustomModel()
    CurMainPlayer:closeFullyCustomModelUI(SAVE_EXAMPLE, model:getName(), model:getDesc())
  else
    Log("SaveExampleBtnClicked: CurMainPlayer is nil")
  end
end

function FCMEditorCtrl:AddBone(data)
  local bone = self.model:NewStructBone(data)
  self:MgrAddBone(bone)
  self.model:AddBone(bone)
end

function FCMEditorCtrl:CopyBone(data)
  local bone = self.model:GetCurSelectBone()
  local newBone = self.model:NewStructBone(bone)
  newBone.name = data.name
  self.model:SetByKey("copyName", data.name)
  self.model:SetByKey("copyTicks", data.tick)
  newBone.isCopying = true
  self:_CopyBone(newBone)
  newBone.isCopying = false
  self:PrintBonesTree()
end

function FCMEditorCtrl:_CopyBone(bone)
  local ticks = self.model:GetByKey("copyTicks")
  if not bone.isCopying then
    bone.name = self.model:GetByKey("copyName") .. "_" .. bone.name
  else
    for i = 1, 3 do
      if ticks[i] then
        bone.offsetPos[self.define.KEY_ADJUST[1][i]] = -bone.offsetPos[self.define.KEY_ADJUST[1][i]]
        bone.rotate[self.define.KEY_ADJUST[2][i]] = -bone.rotate[self.define.KEY_ADJUST[2][i]]
      end
    end
  end
  while self:IsNameExists(bone.name) do
    bone.name = bone.name .. "*"
  end
  bone = self.model:NewStructBone(bone)
  self.model:AddBone(bone)
  self:MgrAddBone(bone)
  self:MgrSetBone(bone)
  if not bone.show then
    self:MgrSetBoneShow(bone)
  end
  if ticks[4] then
    local newChildren = {}
    for i = 1, #bone.children do
      local child = bone.children[i]
      child = self.model:NewStructBone(child)
      child.parentName = bone.name
      table.insert(newChildren, child)
    end
    bone.children = {}
    bone.descendantsNum = 0
    for i = 1, #newChildren do
      self:_CopyBone(newChildren[i])
    end
  else
    bone.children = {}
    bone.descendantsNum = 0
  end
end

function FCMEditorCtrl:MoveBone(type, bone, newParent, moveToBone)
  newParent = newParent or {
    name = "",
    level = 0,
    children = {}
  }
  if self:IsDescendant(newParent, bone) then
    ShowGameTips(GetS(12580))
    return false
  elseif bone.parentName == newParent.name then
    if type == 1 then
      local moveIndex, moveToIndex
      for i = 1, #newParent.children do
        if newParent.children[i].name == bone.name then
          moveIndex = i
        end
      end
      if moveIndex then
        table.remove(newParent.children, moveIndex)
      end
      for i = 1, #newParent.children do
        if newParent.children[i].name == moveToBone.name then
          moveToIndex = i
        end
      end
      if moveToIndex then
        table.insert(newParent.children, moveToIndex + 1, bone)
      end
      return true
    elseif type == 2 then
      ShowGameTips(GetS(12579))
      return false
    end
  end
  if newParent.level and self:GetBonesDepth(bone) + newParent.level > self.define.MAX_LEVEL then
    ShowGameTips(GetS(12614))
    return false
  end
  local parent = bone.parent
  if parent then
    for i = 1, #parent.children do
      if parent.children[i].name == bone.name then
        table.remove(parent.children, i)
        self:NotifyAncestors(bone, -(bone.descendantsNum + 1))
        bone.parent = nil
        bone.parentName = ""
        break
      end
    end
  else
    local t = self.model:GetBonesTree()
    for i = 1, #t do
      if t[i].name == bone.name then
        table.remove(t, i)
        break
      end
    end
  end
  if newParent.name ~= "" then
    bone.parent = newParent
    bone.parentName = newParent.name
    table.insert(newParent.children, bone)
    self:NotifyAncestors(bone, bone.descendantsNum + 1)
  else
    bone.parent = nil
    bone.parentName = ""
    table.insert(self.model:GetBonesTree(), bone)
  end
  self:NotifyDescendants(bone)
  FullyCustomModelMgr:changeCustomBoneFather(bone.name, bone.parentName)
  local ox = 0
  local oy = 0
  local oz = 0
  local rp = 0
  local ry = 0
  local rr = 0
  local s = 0
  ox, oy, oz, ry, rp, rr, s = FullyCustomModelMgr:getBoneData(bone.name, ox, oy, oz, ry, rp, rr, s)
  s = tonumber(string.format("%.1f", s))
  bone.offsetPos = {
    x = ox,
    y = oy,
    z = oz
  }
  bone.rotate = {
    pitch = rp,
    yaw = ry,
    roll = rr
  }
  bone.scale = s
  self:MgrSetBone(bone)
  return true
end

function FCMEditorCtrl:_MoveBone(bone)
  self:MgrAddBone(bone)
  self:MgrSetBoneShow(bone)
  for i = 1, #bone.children do
    self:_MoveBone(bone.children[i])
  end
end

function FCMEditorCtrl:DeleteBone(bone)
  local parent = bone.parent
  if parent then
    for i = 1, #parent.children do
      if parent.children[i].name == bone.name then
        table.remove(parent.children, i)
        self:NotifyAncestors(bone, -(bone.descendantsNum + 1))
        bone.parent = nil
        bone.parentName = ""
        break
      end
    end
  else
    local t = self.model:GetBonesTree()
    for i = 1, #t do
      if t[i].name == bone.name then
        table.remove(t, i)
        break
      end
    end
  end
  self:_DeleteBone(bone)
  self:MgrDeleteBone(bone)
  self:UpdateBoneBox()
end

function FCMEditorCtrl:_DeleteBone(bone)
  self.model:GetBonesMap()[bone.name] = nil
  self.model:SetBonesNum(self.model:GetBonesNum() - 1)
  for i = 1, #bone.children do
    self:_DeleteBone(bone.children[i])
  end
end

function FCMEditorCtrl:TraversingTree(func, t)
  t = t or self.model:GetBonesTree()
  for i = 1, #t do
    self:_TraversingTree(t[i], func)
  end
end

function FCMEditorCtrl:_TraversingTree(node, func)
  if func then
    func(node)
  end
  for i = 1, #node.children do
    self:_TraversingTree(node.children[i], func)
  end
end

function FCMEditorCtrl:ExpandBtnClicked(index)
  local bone = self.model:FindBoneByID(index)
  bone.expand = not bone.expand
  self:UpdateBoneBox()
end

function FCMEditorCtrl:UpdateChildrenLevel(bone)
  local function func(node)
    node.level = node.parent.level + 1
  end
  
  self:TraversingTree(func, bone.children)
end

function FCMEditorCtrl:MoreBtnClicked(index)
  local old = self.model:GetCurSelectBone()
  local obj = self.model:FindBoneByID(index)
  if obj and obj.isstandard == true and obj.not_change == true and obj.parent == nil then
    ShowGameTips(GetS(20466))
    return
  end
  if old then
    self:MgrSetBoneHighlight(old, false)
  end
  self.model:SetCurSelectBone(obj)
  self:MgrSetBoneHighlight(obj, true)
  if self.model:GetEditType() == self.define.EDIT_TYPE_ACTION and self.model:GetKeyFrameNum() >= 1 then
    local frame = self.model:NewStructFrame(self.model:GetActionID(), self.model:GetCurTick(), obj)
    self:MgrGetCustomKeyFrame(frame)
    obj = frame
  end
  self.view:UpdateAdjustBox(self.model:GetAdjustType(), obj, self.model:GetParameterType())
  self.view:UpdateCurSelectBoneBtn(index)
  self.view:SetCopyBtnGray(false)
  if obj.show then
    self.view:SetMoreFrameHideBtnText(GetS(12572))
  else
    self.view:SetMoreFrameHideBtnText(GetS(12573))
  end
  self.view:OpenMoreFrame(1)
end

function FCMEditorCtrl:CloseBtnClicked(waitEvent)
  self.isClosing = true
  self.model:SetActionPause(true)
  self.model:SetIsSorting(false)
  if CurMainPlayer then
    self:DetachModelviewActorbody()
    self.model:SetByKey("hasSaved", true)
    if IsRoomClient() then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp"
      })
      GetInst("MiniUIManager"):OpenUI("FullyCustomLoading", "miniui/miniworld/ugc_fullyCustomModel", "FCMLoadingAutoGen", {type = 2})
      self.msgHandler:dispatcher(UgcGameUIDef.common.loading_run_progressbar)
    end
    if not waitEvent or not GetInst("MiniUIManager"):IsShown("FCMEditorAutoGen") then
      GetInst("MiniUIManager"):CloseUI("FCMEditorAutoGen")
      GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
      GetInst("MiniUIManager"):CloseUI("FCMLoadingAutoGen")
    else
      local model = FullyCustomModelMgr:getCurEditFullyCustomModel()
      local name = ""
      local desc = ""
      if model then
        name = model:getName()
        desc = model:getDesc()
        CurMainPlayer:closeFullyCustomModelUI(ONLY_SAVE, model:getName(), model:getDesc())
      end
    end
  else
    Log("CloseBtnClicked: CurMainPlayer is nil")
  end
end

function FCMEditorCtrl:HelpBtnClicked()
  self.view.help.frame:setVisible(true)
end

function FCMEditorCtrl:HelpCloseBtnClicked()
  self.view.help.frame:setVisible(false)
end

function FCMEditorCtrl:SaveBtnClicked()
  if self.model:GetBonesNum() == 0 then
    ShowGameTips(GetS(12624))
    return
  end
  self.select_actor_group = false
  self.view:OpenSaveFrame(self.model:GetByKey("isstandard"))
  self:SaveFrameTypeBtnClicked(self.model:GetByKey("saveType"))
  self.model:SetActionPause(true)
  reLoadBackPackDevDef = true
  OnChangeResourceData()
end

local start_pos = {x = 0, y = 0}
local view_radius = 5000

function FCMEditorCtrl:RotateBtnClicked(obj, context)
  local modelViewData = self.model:GetModelViewData()
  if modelViewData.viewType ~= self.define.viewTypeEnum.FREE_VIEW then
    modelViewData.viewType = self.define.viewTypeEnum.FREE_VIEW
    self.view:SetViewBtnIcon("ico_model_free_white")
    ShowGameTips(GetS(12527))
  end
  start_pos = context:getInput():getPosition()
  context:captureTouch()
  local viewUI = self.view.modelView
  modelViewData.yawAngle = viewUI:getCameraYaw()
  modelViewData.pitchAngle = viewUI:getCameraPitch()
  local pos = viewUI:getCameraPosition()
  modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ = pos.x, pos.y, pos.z
  modelViewData.rotateDir = ""
  self.model:SetModelViewData(modelViewData)
end

function FCMEditorCtrl:RotateViewMoved(obj, context)
  if not self.touchCoordBegin then
    local viewData = self.model:GetModelViewData()
    if viewData.viewType ~= self.define.viewTypeEnum.FREE_VIEW then
      return
    end
    local cur_pos = context:getInput():getPosition()
    local deltaY = cur_pos.y - start_pos.y
    local deltaX = cur_pos.x - start_pos.x
    local viewUI = self.view.modelView
    local isVertical = true
    if viewData.rotateDir == "" then
      if math.abs(deltaY) > math.abs(deltaX) then
        viewData.rotateDir = "vertical"
      elseif math.abs(deltaY) < math.abs(deltaX) then
        viewData.rotateDir = "horizontal"
      end
    end
    if viewData.rotateDir == "vertical" then
      local angleY = viewData.pitchAngle + deltaY
      viewUI:setCameraAngle(viewData.yawAngle, angleY, 0)
      local r = self.define.VIEW_RADIUS
      local y = math.sin(math.rad(angleY)) * r
      local tmpR = math.cos(math.rad(angleY)) * r
      local z = math.cos(math.rad(viewData.yawAngle)) * tmpR
      local x = math.sin(math.rad(viewData.yawAngle)) * tmpR
      viewUI:setCameraPosition(-x, y + 100, -z)
    elseif viewData.rotateDir == "horizontal" then
      local angleX = viewData.yawAngle + deltaX
      viewUI:setCameraAngle(angleX, viewData.pitchAngle, 0)
      local r = self.define.VIEW_RADIUS
      local tmpR = math.cos(math.rad(viewData.pitchAngle)) * r
      local z = math.cos(math.rad(angleX)) * tmpR
      local x = math.sin(math.rad(angleX)) * tmpR
      viewUI:setCameraPosition(-x, viewData.cameraY, -z)
    end
  else
    self:AdjustByCoord()
  end
end

function FCMEditorCtrl:ZoomBtnClicked(index)
  local id = index or 0
  local scale = self.model:GetModelViewDataModelScale()
  if id == 1 then
    scale = scale + self.define.SCALE_DIFFERENCE
    if scale > self.define.MAX_MODEL_SCALE then
      scale = self.define.MAX_MODEL_SCALE
    end
  elseif id == 2 then
    scale = scale - self.define.SCALE_DIFFERENCE
    if scale < self.define.MIN_MODEL_SCALE then
      scale = self.define.MIN_MODEL_SCALE
    end
  end
  local per = string.format("%.1f", scale) + 0.3
  ShowGameTips(string.format("%d", per * 100) .. "%")
  local actorBody = self:MgrGetActorBody()
  if actorBody then
    actorBody:setScale(scale)
    self.model:SetModelViewDataModelScale(scale)
    self.view.modelView:resetScale()
  end
end

function FCMEditorCtrl:ViewBtnClicked(index)
  local t_uvName = self.define.viewBtnIconUVName
  local t_tips = {
    GetS(12527),
    GetS(12528),
    GetS(12529),
    GetS(12530)
  }
  local viewType = index or self.model:GetModelViewDataViewType()
  viewType = viewType + 1 > #t_uvName and 1 or viewType + 1
  self.view:SetViewBtnIcon(t_uvName[viewType])
  ShowGameTips(t_tips[viewType])
  self.model:SetModelViewDataViewType(viewType)
  local yaw, pitch
  if viewType == self.define.TYPE_VIEW_FRONT or viewType == self.define.TYPE_VIEW_FREE then
    yaw = 0
    pitch = 0
  elseif viewType == self.define.TYPE_VIEW_END then
    yaw = -90
    pitch = 0
  elseif viewType == self.define.TYPE_VIEW_VERTICAL then
    yaw = 0
    pitch = 90
  end
  self.view.modelView:setCameraAngle(yaw, pitch, 0)
  local r = self.define.VIEW_RADIUS
  local y = math.sin(math.rad(pitch)) * r
  local tmpR = math.cos(math.rad(pitch)) * r
  local z = math.cos(math.rad(yaw)) * tmpR
  local x = math.sin(math.rad(yaw)) * tmpR
  self.view.modelView:setCameraPosition(-x, y + 100, -z)
end

function FCMEditorCtrl:ParameterBtnClicked(index)
  local id = index or 0
  if id == self.define.PARAMETER_TYPE_MODEL and self.model:GetEditType() ~= self.define.EDIT_TYPE_MODEL then
    ShowGameTips(GetS(12590))
    return
  end
  local obj = self.model:GetCurSelectBone()
  if obj == nil then
    return
  end
  if obj and obj.isstandard == true and obj.not_change == true and id == self.define.PARAMETER_TYPE_BONE and self.model:GetEditType() ~= self.define.EDIT_TYPE_ACTION then
    ShowGameTips(GetS(20450))
    return
  end
  self.model:SetParameterType(id)
  self.view:UpdateParameterBtn(id)
  if self.model:GetEditType() == self.define.EDIT_TYPE_ACTION and self.model:GetKeyFrameNum() >= 1 and self.model:GetCurSelectKeyFrame() then
    obj = self.model:GetCurSelectKeyFrame()
  end
  self.view:UpdateAdjustBox(self.model:GetAdjustType(), obj, self.model:GetParameterType())
  self.view:UpdateCoordInteract(false)
  if self.model:GetActionPause() then
    local adjustType = self.model:GetAdjustType()
    local parameterType = self.model:GetParameterType()
    self.view:UpdateCoordInteract(true, obj.name, adjustType, parameterType, obj)
  end
end

function FCMEditorCtrl:IsNameExists(name)
  return self.model:FindBoneByName(name)
end

function FCMEditorCtrl:EditTypeBtnClicked(index)
  index = index or 0
  local old = self.model:GetEditType()
  self.model:SetEditType(index)
  self.view:ChangeEditType(index)
  if index == self.define.EDIT_TYPE_MODEL then
    self.model:SetActionPause(true)
    local actorBody = self:MgrGetActorBody()
    if actorBody then
      actorBody:stopAnimBySeqId(self.model:GetActionID() or 0)
      actorBody:resetBoneTM()
    end
    self.view:ShowNewBtn()
    self.view:ShowCopyBtn()
    self.view:ShowAllMoreBtn()
    self.view:UpdateRedDot()
    local bone = self.model:GetCurSelectBone()
    local not_change = false
    if bone then
      if bone.isstandard then
        not_change = bone.not_change
        if not_change and self.model:GetParameterType() == self.define.PARAMETER_TYPE_BONE then
          self.model:SetParameterType(self.define.PARAMETER_TYPE_MODEL)
          self:ParameterBtnClicked(self.define.PARAMETER_TYPE_MODEL)
        end
        if bone.parent == nil then
          self.model:SetCurSelectBone(nil)
          self.view:SetCopyBtnGray(true)
          self.view:UpdateCurSelectBoneBtn(0)
          self.view:CloseAdjustBox()
          self:MgrSetBonePoint("")
        end
      end
      self.view:UpdateAdjustBox(self.model:GetAdjustType(), self.model:GetCurSelectBone(), self.model:GetParameterType())
      self.view:UpdateCoordInteract(true, bone.name, self.model:GetAdjustType(), self.model:GetParameterType(), bone)
    end
    self.view:SetGrayModelParameterBtn(false, not_change)
  elseif index == self.define.EDIT_TYPE_ACTION then
    if self.model:GetParameterType() == self.define.PARAMETER_TYPE_MODEL then
      self.model:SetParameterType(self.define.PARAMETER_TYPE_BONE)
      local bone = self.model:GetCurSelectBone()
      if bone and bone.isstandard == true and bone.not_change == true then
        self.model:SetAdjustType(2)
      end
      self:ParameterBtnClicked(self.define.PARAMETER_TYPE_BONE)
    end
    if self.model:GetIsSorting() then
      self:MoreFrameCancelBtnClicked()
    end
    self:DropDownSelectBtnClicked(self.model:GetByKey("actionIndex"))
    self.view:SetGrayModelParameterBtn(true)
    self.view:HideNewBtn()
    self.view:HideCopyBtn()
    self.view:HideAllMoreBtn()
    self:UpdateTimeLineRedDot()
  end
  if self.model:GetBonesNum() == 0 then
    self.view:UpdateBoneBoxNoneTips(true, index)
  end
end

function FCMEditorCtrl:AdjustBtnClicked(index)
  index = index or 1
  local editType = self.model:GetEditType()
  local obj = self.model:GetCurSelectBone()
  if editType == self.define.EDIT_TYPE_ACTION then
    if obj.isstandard == true and obj.not_change == true then
      if obj.parent == nil and (index == 2 or index == 3) then
        ShowGameTips(GetS(20465))
        return
      elseif index == 1 or index == 3 then
        ShowGameTips(GetS(20441))
        return
      end
    end
    if self.model:GetCurSelectKeyFrame() then
      obj = self.model:GetCurSelectKeyFrame()
    end
  end
  self.view:UpdateAdjustBox(index, obj, self.model:GetParameterType())
  self.model:SetAdjustType(index)
  local obj = self.model:GetCurSelectBone()
  self.view:UpdateCoordInteract(false)
  if self.model:GetActionPause() then
    local parameterType = self.model:GetParameterType()
    self.view:UpdateCoordInteract(true, obj.name, index, parameterType, obj)
  end
end

function FCMEditorCtrl:SetAxisData(index)
end

function FCMEditorCtrl:BoneBtnClicked(index)
  if self.model:GetIsSorting() then
    local index = index or 0
    if index == self.model:GetCurSelectBone().id then
      return
    end
    local obj = self.model:FindBoneByID(index)
    if self.model:GetEditType() == self.define.EDIT_TYPE_MODEL and obj and obj.isstandard == true and obj.parent == nil then
      ShowGameTips(GetS(20466))
      return
    end
    self.view:ShowBoneBtnSelect(index)
    self.view:OpenMoreFrame(2)
    self.model:SetMoveToBone(obj)
  else
    local index = index or 0
    local old = self.model:GetCurSelectBone()
    local obj = self.model:FindBoneByID(index)
    if self.model:GetEditType() == self.define.EDIT_TYPE_MODEL and obj and obj.isstandard == true and obj.parent == nil then
      ShowGameTips(GetS(20466))
      return
    end
    if old then
      self:MgrSetBoneHighlight(old, false)
      self.view:UpdateCoordInteract(false)
      self.view:HideAllBoneBtnSelect()
      if old.name == obj.name then
        self.model:SetCurSelectBone(nil)
        self.view:SetCopyBtnGray(true)
        self.view:UpdateCurSelectBoneBtn(0)
        self.view:CloseAdjustBox()
        self:MgrSetBonePoint("")
        if self.model:GetEditType() == self.define.EDIT_TYPE_ACTION then
          self:UpdateTimeLineRedDot()
        end
        return
      end
    end
    if obj.isstandard == true and obj.not_change == true then
      if obj.parent == nil then
        self.model:SetAdjustType(1)
      else
        self.model:SetAdjustType(2)
      end
    end
    self.model:SetCurSelectBone(obj)
    self:MgrSetBoneHighlight(obj, true)
    self:MgrSetBonePoint(obj.name)
    self.view:ShowBoneBtnSelect(index)
    if self.model:GetEditType() == self.define.EDIT_TYPE_ACTION and 1 <= self.model:GetKeyFrameNumByName(obj.name) then
      local frame = self.model:NewStructFrame(self.model:GetActionID(), self.model:GetCurTick(), obj)
      self:MgrGetCustomKeyFrame(frame)
      obj = frame
    end
    if self.model:GetEditType() == self.define.EDIT_TYPE_ACTION then
      self.model:SetCurSelectKeyFrame(obj)
      self:UpdateTimeLineRedDot()
    end
    self.view:UpdateAdjustBox(self.model:GetAdjustType(), obj, self.model:GetParameterType())
    self.view:UpdateCurSelectBoneBtn(index)
    self.view:SetCopyBtnGray(false)
    if self.model:GetActionPause() then
      self.view:UpdateCoordInteract(true, obj.name, self.model:GetAdjustType(), self.model:GetParameterType(), obj)
    end
  end
end

function FCMEditorCtrl:AdjustBarValueChanged(index)
  index = index or 1
  local bar = self.view.adjust.bar[index]:getChild("Bar")
  local adjustType = self.model:GetAdjustType()
  local value = bar:getValue()
  local barValue = value
  if value <= self.define.ADJUST_LIMIT[adjustType].MIN then
    barValue = self.define.ADJUST_LIMIT[adjustType].MIN
  elseif value >= self.define.ADJUST_LIMIT[adjustType].MAX then
    barValue = self.define.ADJUST_LIMIT[adjustType].MAX
  end
  local ratio = (barValue - bar:getMin()) / (bar:getMax() - bar:getMin())
  if 1 < ratio then
    ratio = 1
  end
  if ratio < 0 then
    ratio = 0
  end
  local width = math.floor(171 * ratio)
  if index == 4 then
    value = tonumber(string.format("%.1f", value))
  else
    value = math.floor(value)
  end
  self.view:UpdateAdjustBar(index, width, value)
  self:Adjust(index, value)
  self.view.modelView:resetScale()
  self.adjust_change = true
  self.model:SetModelKeyActorChangeStatus(true)
end

function FCMEditorCtrl:AdjustBarBtnClicked(btnIndex, barIndex)
  local adjustType = self.model:GetAdjustType()
  local data = self.view:GetAdjustBarValueData(barIndex)
  if adjustType == 3 then
    data.value = tonumber(string.format("%.1f", data.value))
  else
    data.value = math.floor(data.value)
  end
  local value
  if barIndex == self.define.INDEX_ADJUST_BAR_S then
    data.value = tonumber(string.format("%.1f", data.value))
    data.step = tonumber(string.format("%.1f", data.step))
  end
  if btnIndex == self.define.BAR_BTN_LEFT then
    value = data.value - data.step
    if value < self.define.ADJUST_LIMIT[adjustType].MIN then
      return
    end
  elseif btnIndex == self.define.BAR_BTN_RIGHT then
    value = data.value + data.step
    if value > self.define.ADJUST_LIMIT[adjustType].MAX then
      return
    end
  end
  self.view:SetAdjustBarValue(barIndex, value)
  self:Adjust(barIndex, value)
  self.view.modelView:resetScale()
end

function FCMEditorCtrl:AdjustByCoord()
  local modelviewUI = self.view.modelView
  local editType = self.model:GetEditType()
  local adjustType = self.model:GetAdjustType()
  local parameterType = self.model:GetParameterType()
  local obj = self.model:GetCurSelectBone()
  if not obj then
    return
  end
  if editType == self.define.EDIT_TYPE_MODEL then
  elseif editType == self.define.EDIT_TYPE_ACTION then
    obj = self.model:FindFrame(self.model:GetActionID(), self.model:GetCurTick(), self.model:GetCurSelectBone().name)
    if not obj then
      local curTick = self.model:GetCurTick()
      local id = self.model:GetActionID()
      local bone = self.model:GetCurSelectBone()
      local frame = self.model:NewStructFrame(id, curTick, bone)
      local action = self.model:GetAction()
      for k, v in pairs(action) do
        if v[bone.name] then
          self:MgrGetCustomKeyFrame(frame)
          break
        end
      end
      self.view:CheckKeyFrame(curTick, true)
      self:InsertKeyFrame(frame)
      obj = self.model:FindFrame(id, curTick, bone.name)
      if curTick ~= 1 and self.model:GetKeyFrameNumByName(bone.name) == 1 then
        local keyFrames = self.model:GetKeyFrameTable()[self.model:GetActionID()]
        local i = curTick - 1
        while true do
          if not (1 < i) or keyFrames[i] then
            break
          end
          i = i - 1
        end
        local firstFrame = self.model:NewStructFrame(id, i, bone)
        self:InsertKeyFrame(firstFrame)
        self:PauseAtTick(curTick)
      end
      self.view:SelectKeyFrame(curTick)
      self:UpdateTimeLineRedDot()
    end
    self.view:UpdateRedDot(self.model:GetCurKeyFrame(), self.model:GetBonesMap())
  end
  if adjustType == self.define.adjustEnum.OFFSET then
    local key
    if parameterType == self.define.PARAMETER_TYPE_MODEL then
      local pos = modelviewUI:getCoordPosition()
      if pos then
        obj.subModelPos.x = pos.x
        obj.subModelPos.y = pos.y
        obj.subModelPos.z = pos.z
      end
      key = "subModelPos"
    else
      local pos = modelviewUI:getNewPosition(obj.offsetPos.x, obj.offsetPos.y, obj.offsetPos.z, obj.rotate.pitch, obj.rotate.yaw, obj.rotate.roll)
      if pos then
        obj.offsetPos.x = pos.x
        obj.offsetPos.y = pos.y
        obj.offsetPos.z = pos.z
      end
      key = "offsetPos"
    end
    if key then
      for k, v in pairs(obj[key]) do
        if v > self.define.ADJUST_LIMIT[adjustType].MAX then
          obj[key][k] = self.define.ADJUST_LIMIT[adjustType].MAX
        end
        if v < self.define.ADJUST_LIMIT[adjustType].MIN then
          obj[key][k] = self.define.ADJUST_LIMIT[adjustType].MIN
        end
      end
    end
  elseif adjustType == self.define.adjustEnum.ROTATE then
    local key
    if parameterType == self.define.PARAMETER_TYPE_MODEL then
      local rotation = modelviewUI:getCoordRotationEuler()
      obj.subModelRotate.pitch = rotation.x
      obj.subModelRotate.yaw = rotation.y
      obj.subModelRotate.roll = rotation.z
      key = "subModelRotate"
    else
      local rotation = modelviewUI:getNewRotationEuler(obj.rotate.pitch, obj.rotate.yaw, obj.rotate.roll)
      obj.rotate.pitch = rotation.x
      obj.rotate.yaw = rotation.y
      obj.rotate.roll = rotation.z
      key = "rotate"
    end
    if key then
      for k, v in pairs(obj[key]) do
        if v > self.define.ADJUST_LIMIT[adjustType].MAX then
          obj[key][k] = self.define.ADJUST_LIMIT[adjustType].MAX
        end
        if v < self.define.ADJUST_LIMIT[adjustType].MIN then
          obj[key][k] = self.define.ADJUST_LIMIT[adjustType].MIN
        end
      end
    end
  elseif adjustType == self.define.adjustEnum.SCALE then
    local scale = 1
    local coordScale = modelviewUI:getCoordScale()
    local curTran = modelviewUI:getCurTran()
    if curTran == 6 then
      scale = coordScale.x
    elseif curTran == 7 then
      scale = coordScale.y
    elseif curTran == 8 then
      scale = coordScale.z
    end
    local key
    if parameterType == self.define.PARAMETER_TYPE_MODEL then
      obj.subModelScale = scale
      key = "subModelScale"
    else
      obj.scale = obj.scale * scale
      key = "scale"
    end
    if key then
      if obj[key] > self.define.ADJUST_LIMIT[adjustType].MAX then
        obj[key] = self.define.ADJUST_LIMIT[adjustType].MAX
        self.view.modelView:setCoordScale(obj[key], obj[key], obj[key])
      end
      if obj[key] < self.define.ADJUST_LIMIT[adjustType].MIN then
        obj[key] = self.define.ADJUST_LIMIT[adjustType].MIN
        self.view.modelView:setCoordScale(obj[key], obj[key], obj[key])
      end
    end
  end
  if obj and editType == self.define.EDIT_TYPE_MODEL then
    self:MgrSetBone(obj)
  elseif editType == self.define.EDIT_TYPE_ACTION then
    self:MgrSetKeyFrame(obj)
  end
  if parameterType ~= self.define.PARAMETER_TYPE_MODEL then
    modelviewUI:resetCoord()
  end
  self.view:UpdateAdjustBox(adjustType, obj, self.model:GetParameterType())
end

function FCMEditorCtrl:Adjust(barIndex, value)
  local editType = self.model:GetEditType()
  local parameterType = self.model:GetParameterType()
  local adjustType = self.model:GetAdjustType()
  if editType == self.define.EDIT_TYPE_MODEL then
    local bone = self.model:GetCurSelectBone()
    local typeToShape = {
      {
        bone.offsetPos,
        bone.rotate
      },
      {
        bone.subModelPos,
        bone.subModelRotate
      }
    }
    local key = self.define.KEY_ADJUST[adjustType]
    if adjustType == self.define.adjustEnum.SCALE then
      if parameterType == self.define.PARAMETER_TYPE_BONE then
        bone.scale = value
      elseif parameterType == self.define.PARAMETER_TYPE_MODEL then
        bone.subModelScale = value
      else
        Log("lzl FCMEditorCtrl:Adjust : parameterType is illegal")
      end
    else
      typeToShape[parameterType][adjustType][key[barIndex]] = value
    end
    if parameterType == self.define.PARAMETER_TYPE_MODEL then
      if adjustType == self.define.adjustEnum.OFFSET then
        self.view.modelView:setCoordPosition(bone.subModelPos.x, bone.subModelPos.y, bone.subModelPos.z)
      elseif adjustType == self.define.adjustEnum.ROTATE then
        self.view.modelView:setCoordRotationEuler(bone.subModelRotate.pitch, bone.subModelRotate.yaw, bone.subModelRotate.roll)
      elseif adjustType == self.define.adjustEnum.SCALE then
        self.view.modelView:setCoordScale(bone.subModelScale, bone.subModelScale, bone.subModelScale)
      end
    end
    self:MgrSetBone(bone)
  elseif editType == self.define.EDIT_TYPE_ACTION then
    local frame = self.model:FindFrame(self.model:GetActionID(), self.model:GetCurTick(), self.model:GetCurSelectBone().name)
    if not frame then
      local curTick = self.model:GetCurTick()
      local id = self.model:GetActionID()
      local bone = self.model:GetCurSelectBone()
      frame = self.model:NewStructFrame(id, curTick, bone)
      local action = self.model:GetAction()
      for k, v in pairs(action) do
        if v[bone.name] then
          self:MgrGetCustomKeyFrame(frame)
          break
        end
      end
      self.view:CheckKeyFrame(curTick, true)
      self:InsertKeyFrame(frame)
      frame = self.model:FindFrame(id, curTick, bone.name)
      if curTick ~= 1 and self.model:GetKeyFrameNumByName(bone.name) == 1 then
        local keyFrames = self.model:GetKeyFrameTable()[self.model:GetActionID()]
        local i = curTick - 1
        while true do
          if not (1 < i) or keyFrames[i] then
            break
          end
          i = i - 1
        end
        local firstFrame = self.model:NewStructFrame(id, i, bone)
        self:InsertKeyFrame(firstFrame)
        self:PauseAtTick(curTick)
      end
      self.view:SelectKeyFrame(curTick)
      self:UpdateTimeLineRedDot()
    end
    local typeToShape = {
      frame.offsetPos,
      frame.rotate
    }
    if adjustType == self.define.adjustEnum.SCALE then
      frame.scale = value
    else
      local key = self.define.KEY_ADJUST[adjustType]
      typeToShape[adjustType][key[barIndex]] = value
    end
    self:MgrSetKeyFrame(frame)
    self.view:UpdateRedDot(self.model:GetCurKeyFrame(), self.model:GetBonesMap())
    self.view:UpdateAdjustBox(self.model:GetAdjustType(), frame, self.model:GetParameterType())
  end
end

function FCMEditorCtrl:UpdateBoneBox()
  local t = self.model:GetBonesTree()
  local num = self.model:GetBonesNum()
  self.view:CreateBoneBtn(num)
  local offsetY = self.define.BONE_BTN_START_Y
  local id = 1
  
  local function func(node)
    node.offsetY = offsetY
    node.id = id
    if node.is_hide == true then
      self.view:HideBoneBtn(id)
    elseif self.model:IsBonesParentExpand(node) then
      self.view:UpdateBoneBtn(id, node)
      self.view:ShowBoneBtn(id)
      offsetY = offsetY + self.define.BONE_BTN_Y_SPACING
    else
      self.view:HideBoneBtn(id)
    end
    id = id + 1
    for i = 1, #node.children do
      func(node.children[i])
    end
  end
  
  local t = self.model:GetBonesTree()
  for i = 1, #t do
    func(t[i])
  end
  self.view:HideExtraBoneBtn(num)
end

function FCMEditorCtrl:ActionBoxControlBtnClicked()
  if self.model:GetActionPause() then
    self.view:UpdateActionBtn(0)
    local time = self.model:GetActionTime()
    local tick = self.model:GetCurTick()
    self.view:UpdateScaleKey(tick, false)
    if self:IsKeyFrame(tick) then
      self.view:UpdateScaleChecked(tick, true)
    else
      self.view:UpdateScaleChecked(tick, false)
    end
    if time <= tick then
      self:PauseAtTick(1)
      self.model:SetCurTick(1)
      self.view:UpdateTimePointer(1)
      self:MgrPauseMotion(true, 1)
    end
    self:MgrPauseMotion(false, self.model:GetCurTick())
    self.model:SetActionPause(false)
    self.view:UpdateCoordInteract(false)
  else
    self:ScaleBtnClicked(self.model:GetCurTick())
  end
  self.view:UpdateActionControlBtn(self.model:GetActionPause())
end

function FCMEditorCtrl:ActionBoxLastBtnClicked()
  local tick = self.model:GetCurTick()
  tick = tick - 1
  if tick <= 0 then
    tick = 1
  end
  self:ScaleBtnClicked(tick)
end

function FCMEditorCtrl:ActionBoxNextBtnClicked()
  local tick = self.model:GetCurTick()
  tick = tick + 1
  if tick >= self.model:GetActionTime() then
    tick = self.model:GetActionTime()
  end
  self:ScaleBtnClicked(tick)
end

function FCMEditorCtrl:ActionBoxLoopBtnClicked()
  local isLoop = self.model:GetIsLoop()
  self.view:CheckLoopBtn(not isLoop)
  self.model:SetIsLoop(not isLoop)
end

function FCMEditorCtrl:ActionBoxDeleteBtnClicked()
  self.view:OpenDeleteKeyFrameFrame(self.model:GetCurSelectBone())
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:ActionBoxAddBtnClicked()
  local tick = self.model:GetCurTick()
  local id = self.model:GetActionID()
  local bone = self.model:GetCurSelectBone()
  if not bone then
    ShowGameTips(GetS(12589))
    return
  end
  local frame = self.model:NewStructFrame(id, tick, bone)
  local action = self.model:GetAction()
  for k, v in pairs(action) do
    if v[bone.name] then
      self:MgrGetCustomKeyFrame(frame)
      break
    end
  end
  self:InsertKeyFrame(frame)
  if self.model:GetKeyFrameNum() == 1 then
    self:PauseAtTick(tick)
  end
  if tick ~= 1 and self.model:GetKeyFrameNumByName(bone.name) == 1 then
    local keyFrames = self.model:GetKeyFrameTable()[self.model:GetActionID()]
    local i = tick - 1
    while true do
      if not (1 < i) or keyFrames[i] then
        break
      end
      i = i - 1
    end
    local firstFrame = self.model:NewStructFrame(id, i, bone)
    self:InsertKeyFrame(firstFrame)
  end
  self:ScaleBtnClicked(tick)
  self:UpdateTimeLineRedDot()
  self.view:CloseMoreFrame()
  self.insertFrame_change = true
  self.model:SetModelKeyActorChangeStatus(true)
end

function FCMEditorCtrl:ActionBoxMoreBtnClicked()
  local map = self.model:GetKeyFrameTable()
  if map[self.model:GetActionID()][self.model:GetCurTick()] then
    self.view:OpenMoreFrame(4, self.model:GetClipBoardKeyFrame())
  elseif self.model:GetClipBoardKeyFrame() then
    self.view:OpenMoreFrame(3, self.model:GetClipBoardKeyFrame())
  else
    self:ActionBoxAddBtnClicked()
  end
end

function FCMEditorCtrl:ActionBoxForwardBtnClicked()
  local tick = self.model:GetCurTick()
  tick = tick - 1
  if tick <= 0 then
    tick = 1
  end
  if tick == self.model:GetCurTick() then
    return
  end
  self:MoveKeyFrame(tick, self.model:GetCurTick())
end

function FCMEditorCtrl:ActionBoxBackwardBtnClicked()
  local tick = self.model:GetCurTick()
  tick = tick + 1
  if tick >= self.model:GetActionTime() then
    tick = self.model:GetActionTime()
  end
  if tick == self.model:GetCurTick() then
    return
  end
  self:MoveKeyFrame(tick, self.model:GetCurTick())
end

function FCMEditorCtrl:ActionBoxSelectActionBtnClicked()
  self.view:OpenDropDownSelectFrame()
end

function FCMEditorCtrl:ActionMoreBtnClicked()
  self.view:OpenMoreFrame(5, self.model:GetClipBoardAction(), self.model:GetByKey("isstandard"))
end

function FCMEditorCtrl:CopyActionBtnClicked()
  local t = {
    data = self.model:GetAction(),
    time = self.model:GetActionTime(),
    id = self.model:GetActionID()
  }
  self.model:SetClipBoardAction(t)
  ShowGameTips(GetS(12689))
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:PasteActionBtnClicked()
  local function func(re)
    if re == "left" then
      self:ClearAction()
      
      local clipBoard = self.model:GetClipBoardAction()
      self.model:SetActionTime(clipBoard.time)
      for tick, keyFrames in pairs(clipBoard.data) do
        for name, keyFrame in pairs(keyFrames) do
          local newKeyFrame = self.model:NewStructFrame(self.model:GetActionID(), tick, keyFrame)
          self:InsertKeyFrame(newKeyFrame)
        end
      end
      self:DropDownSelectBtnClicked(self.model:GetByKey("actionIndex"))
    else
    end
  end
  
  MessageBox(5, GetS(12690), func)
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:ClearActionBtnClicked()
  local function func(re)
    if re == "left" then
      self:ClearAction()
      
      self.view:HideAllTimeLineRedDot()
      self:DropDownSelectBtnClicked(self.model:GetByKey("actionIndex"))
    else
    end
  end
  
  MessageBox(5, GetS(12691), func)
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:SaveActionBtnClicked()
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(32105))
    return
  end
  self.view:OpenSaveActorFrame()
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:LoadActionBtnClicked()
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(32105))
    return
  end
  
  local function callBack(data, curType)
    data.filename = data.filename or ""
    local result = LoadCustomMotion(data.filename, self.model:GetActionID())
    if result then
      ShowGameTips(GetS(20452))
      if getglobal("FullyCustomModelEditor"):IsShown() then
        self:LoadActorRefresh()
      end
    else
      ShowGameTips(GetS(20453))
    end
  end
  
  local param = {
    callBack = callBack,
    importType = "motion",
    motionType = {
      [MotionDataType.SINGLE] = true,
      [MotionDataType.GROUP] = false
    }
  }
  GetInst("UIManager"):Open("FullyCustomModelImport", param)
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:DropDownSelectBtnClicked(index)
  local index = index or 0
  local actorBody = self:MgrGetActorBody()
  if actorBody then
    actorBody:stopAnimBySeqId(self.model:GetActionID() or 0)
    actorBody:resetBoneTM()
  end
  self.model:SetByKey("actionIndex", index)
  self.model:SetActionID(self.define.actionConfig[index].id)
  self.view:UpdateSelectActionBtn(index)
  self.view:UpdateTimeScaleBox(self.model:GetActionTime())
  self.view:UpdateTimeLine(self.model:GetAction())
  self.view:UpdateSetTimeBtn(self.model:GetActionTime() - 1)
  self.view:UpdateActionBtn(1)
  self.view:CheckLoopBtn(self.model:GetIsLoop())
  self.view:HideAllTimeLineRedDot()
  self:UpdateTimeLineRedDot()
  self:ScaleBtnClicked(1)
  self.view:UpdateTimePointer(1)
  self.view:CloseDropDownSelectFrame()
  if 0 < self.model:GetKeyFrameNum() then
    self:PauseAtTick(1)
  end
  self.view:UpdateActionControlBtn(self.model:GetActionPause())
end

function FCMEditorCtrl:ActionBoxDropDownSelectFrameCloseClicked()
  self.view:CloseDropDownSelectFrame()
end

function FCMEditorCtrl:ScaleBtnClicked(tick)
  local tick = tick or 0
  self.model:SetCurTick(tick)
  self.view:UpdateTimePointer(tick)
  self.view:UpdateActionBtn(tick, self.model:GetClipBoardKeyFrame())
  self.view:SelectKeyFrame(tick)
  self.view:UpdateRedDot(self.model:GetCurKeyFrame(), self.model:GetBonesMap())
  local bone = self.model:GetCurSelectBone()
  if bone then
    if 0 < self.model:GetKeyFrameNumByName(bone.name) then
      local frame = self.model:FindFrame(self.model:GetActionID(), self.model:GetCurTick(), self.model:GetCurSelectBone().name)
      if not frame then
        frame = self.model:NewStructFrame(self.model:GetActionID(), self.model:GetCurTick(), bone)
        self:MgrGetCustomKeyFrame(frame)
      end
      self.model:SetCurSelectKeyFrame(frame)
      self.view:UpdateAdjustBox(self.model:GetAdjustType(), frame, self.model:GetParameterType())
    else
      self.view:UpdateAdjustBox(self.model:GetAdjustType(), bone, self.model:GetParameterType())
    end
  else
    self.view:CloseAdjustBox()
  end
  self.view.modelView:resetScale()
  if not self.model:GetActionPause() and bone then
    self.view:UpdateCoordInteract(true, bone.name, self.model:GetAdjustType(), self.model:GetParameterType(), bone)
  end
  self:Stop()
end

function FCMEditorCtrl:SetTimeBtnClicked()
  self.view:OpenSetTimeFrame(self.model:GetActionTime() - 1, self.model:GetByKey("isstandard"))
end

function FCMEditorCtrl:SetTimeFrameCloseBtnClicked()
  self.view:CloseSetTimeFrame()
end

function FCMEditorCtrl:SetTimeFrameConfirmBtnClicked()
  local data = self.view:GetSetTimeFrameData()
  if data.name == "" then
    data.name = 30
  end
  local time = tonumber(data.name)
  local max_time = self.define.MAX_TIME
  if self.model:GetByKey("isstandard") then
    max_time = self.define.STANDARD_MAX_TIME
  end
  if time and 0 < time and time <= max_time then
    self.view:UpdateSetTimeBtn(time)
    self:MgrSetEndTick(time)
    time = time + 1
    local old_time = self.model:GetActionTime()
    if time < old_time then
      for i = time + 1, old_time do
        self:DeleteKeyFrameFrameBtnClicked(1, i)
      end
    end
    self.model:SetActionTime(time)
    self.view:UpdateTimeScaleBox(time)
    self.view:CloseSetTimeFrame()
  elseif max_time < time then
    ShowGameTips(GetS(12588))
  else
    ShowGameTips(GetS(12587))
  end
end

function FCMEditorCtrl:CopyBtnClicked()
  if not self.model:GetCurSelectBone() then
    ShowGameTips(GetS(12617))
    return
  end
  local bone = self.model:GetCurSelectBone()
  if bone.isstandard == true and bone.not_change == true then
    ShowGameTips(GetS(20441))
    return
  end
  self.view:SetCopyFrameModelIcon(bone.modelID, -1)
  self.view:OpenCopyFrame(bone)
end

function FCMEditorCtrl:CopyFrameCloseBtnClicked()
  self.view:CloseCopyFrame()
end

function FCMEditorCtrl:CopyFrameConfirmBtnClicked()
  local bone = self.model:GetCurSelectBone()
  if bone and bone.isstandard == true and bone.not_change == true then
    ShowGameTips(GetS(20441))
    return
  end
  local data = self.view:GetCopyFrameData()
  if self:IsNameExists(data.name) then
    ShowGameTips(GetS(12564))
    return
  end
  if self.model:GetBonesNum() + self:GetBonesBranchesNum(self.model:GetCurSelectBone()) > self.define.MAX_BONE then
    ShowGameTips(GetS(12534))
    self.view:CloseCopyFrame()
    return
  end
  if CheckFilterString(data.name) then
    return
  end
  self:CopyBone(data)
  self.view:UpdateTextBonesNum(self.model:GetBonesNum())
  self:CleanUpSelectedState()
  self:UpdateBoneBox()
  self.view:CloseCopyFrame()
end

function FCMEditorCtrl:CopyFrameTickBtnClicked()
  local index = 0
  self.view:CheckCopyFrameTickBtn(index)
end

function FCMEditorCtrl:NewFrameTickBtnClicked()
  self.view:CheckNewFrameTickBtn()
end

function FCMEditorCtrl:NewBtnClicked()
  local curBone = self.model:GetCurSelectBone()
  self.model:SetNewType(1)
  self.model:SetCurSelectModelName("")
  self.view:OpenNewFrame(curBone)
end

function FCMEditorCtrl:NewFrameCloseBtnClicked()
  self.view:CloseNewFrame()
end

function FCMEditorCtrl:NewFrameSelectModelBtnClicked()
  local function callBack(data, curType)
    data.filename = data.filename or ""
    
    if curType == 2 and CurWorld then
      CustomModelMgr:copyModelFileByMod(CurWorld:getOWID(), data.filename)
    end
    self.model:SetCurSelectModelName(data.filename)
    self.view:SetNewFrameModelIcon(data.filename, -1)
  end
  
  local param = {
    modelType = self.define.modelType,
    callBack = callBack,
    importType = "model"
  }
  self:OpenImportFrame(param)
end

function FCMEditorCtrl:OpenImportFrame(param)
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

function FCMEditorCtrl:NewFrameConfirmBtnClicked()
  local type = self.model:GetNewType()
  local m = self.model:GetBonesMap()
  local newData = self.view:GetNewFrameData()
  if newData.name == "" then
    ShowGameTips(GetS(12563))
    return
  end
  if type == self.define.newFrameTypeEnum.NEW then
    if self:IsNameExists(newData.name) then
      ShowGameTips(GetS(12564))
      return
    end
    if self.model:GetBonesNum() == self.define.MAX_BONE then
      ShowGameTips((GetS(12534)))
      return
    end
    if CheckFilterString(newData.name) then
      return
    end
    local parent = {name = ""}
    if newData.tick then
      local curBone = self.model:GetCurSelectBone()
      if curBone and curBone.level >= self.define.MAX_LEVEL then
        ShowGameTips(GetS(12625))
        return
      end
      parent = curBone
    else
      parent = {name = ""}
    end
    local modelID = self.model:GetCurSelectModelName() or ""
    local bone_data = {
      name = newData.name,
      modelID = modelID,
      parentName = parent.name
    }
    if self.model:GetByKey("isstandard") then
      bone_data.isstandard = true
      if parent.name == "" then
        bone_data.parentName = "Bip01"
      end
    end
    local bone = self.model:NewStructBone(bone_data)
    if self.define.defaultConfig then
      local default
      if parent.name ~= "" then
        default = self.define.defaultConfig.normal
      else
        default = self.define.defaultConfig.outermost
      end
      bone.scale = default.scale
      bone.offsetPos = {
        x = default.offset_x,
        y = default.offset_y,
        z = default.offset_z
      }
      bone.rotate = {
        pitch = default.pitch,
        yaw = default.yaw,
        roll = default.roll
      }
      bone.isdownload = false
    else
    end
    if bone.modelID ~= "" and CustomModelMgr:isDownloadCM(bone.modelID) then
      bone.isdownload = true
    else
      bone.isdownload = false
    end
    self.model:AddBone(bone)
    self:MgrAddBone(bone)
    self:MgrSetBone(bone)
    self.view:UpdateTextBonesNum(self.model:GetBonesNum())
    self:UpdateBoneBox()
    self:BoneBtnClicked(bone.id)
    if self.model:GetEditType() == self.define.EDIT_TYPE_ACTION then
      self.view:HideMoreBtn(bone.id)
    end
    self.view:CloseNewFrame()
    self.view:UpdateBoneBoxNoneTips(false)
  elseif type == self.define.newFrameTypeEnum.MODIFY then
    local bone = self.model:GetCurSelectBone()
    if bone.isstandard == true and bone.not_change == true and newData.name ~= bone.client_name then
      ShowGameTips(GetS(20441))
      return
    end
    if m[newData.name] and newData.name ~= bone.name then
      ShowGameTips(GetS(12564))
      return
    end
    local newName = newData.name
    if bone.isstandard and bone.not_change then
      newName = bone.name
    end
    bone.modelID = self.model:GetCurSelectModelName() or ""
    if bone.modelID ~= "" and CustomModelMgr:isDownloadCM(bone.modelID) then
      bone.isdownload = true
    else
      bone.isdownload = false
    end
    FullyCustomModelMgr:changeBindModel(bone.name, bone.modelID)
    FullyCustomModelMgr:changeCustomBoneName(bone.name, newName)
    local map = self.model:GetBonesMap()
    map[bone.name] = nil
    bone.name = newName
    map[bone.name] = bone
    self.view:UpdateBoneBtn(bone.id, bone)
    self.view:CloseNewFrame()
  end
  self.model:SetCurSelectModelName(nil)
end

function FCMEditorCtrl:SaveFrameCloseBtnClicked()
  self.view:CloseSaveFrame()
end

function FCMEditorCtrl:SaveFrameTypeBtnClicked(index)
  local index = index or 1
  self.view:ChooseSaveFrameTypeBtn(index)
  self.model:SetByKey("saveType", index)
end

function FCMEditorCtrl:SaveFrameConfirmBtnClicked()
  local data = self.view:GetSaveFrameData()
  if CheckFilterString(data.name .. ", " .. data.desc) then
    return
  end
  if data.name == "" then
    data.name = GetS(12620)
  end
  if data.desc == "" then
    data.desc = GetS(12621)
  end
  if not data.type then
    ShowGameTips(GetS(12599))
    return
  end
  local editFcm = FullyCustomModelMgr:getCurEditFullyCustomModel()
  if editFcm and editFcm.isSecondaryCreation and editFcm:isSecondaryCreation() then
    MessageBox(5, GetS(16130), function(btn)
      if btn == "left" then
        self:CreateFullyCustomModel(data)
      elseif btn == "right" then
      end
    end)
  else
    self:CreateFullyCustomModel(data)
  end
end

function FCMEditorCtrl:CreateFullyCustomModel(data)
  local type = {
    SAVE_AND_CREATE_BLOCK,
    SAVE_AND_CREATE_ITEM,
    SAVE_AND_CREATE_ACTOR
  }
  if CurMainPlayer then
    if self.model:GetByKey("isstandard") and self:GetSelectActorGroup() then
      local groupId = FullyCustomModelMgr:saveCusMotion(-1, data.name)
      if groupId and groupId ~= "" then
        local worldType = 0
        local owid = 0
        if ClientCurGame:isInGame() then
          local desc = AccountManager:getCurWorldDesc()
          if desc then
            worldType = desc.worldtype
          end
          owid = CurWorld and CurWorld:getOWID() or 0
          if 0 <= worldType then
            local activeDays = 0
            if AccountManager.get_active_days then
              activeDays = AccountManager:get_active_days()
              if 15 <= activeDays then
                activeDays = 3
              elseif 8 <= activeDays then
                activeDays = 2
              elseif 2 <= activeDays then
                activeDays = 1
              else
                activeDays = 0
              end
            end
            local gameType = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
            local ownMap = 0
            local worldDesc = AccountManager:getCurWorldDesc()
            if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
              ownMap = 1
            end
            local motionIDListStr = ""
            local motionData = ARMotionCapture:GetSingleMotionData(groupId)
            local statisticsMotionID
            local maxMotionType = 18
            for i = 1, maxMotionType do
              statisticsMotionID = nil
              for _, motion in pairs(motionData.Motion) do
                if motion.FileName and motion.FileName ~= "" and i == _ then
                  statisticsMotionID = motion.MotionID
                  break
                end
              end
              local suffix = i == maxMotionType and "" or "_"
              if statisticsMotionID then
                motionIDListStr = motionIDListStr .. statisticsMotionID .. suffix
              else
                motionIDListStr = motionIDListStr .. "0" .. suffix
              end
            end
            statisticsGameEventNew(30043, ownMap, activeDays, worldType, gameType, 1, groupId, owid, motionIDListStr)
          end
        end
      end
    end
    self:DetachModelviewActorbody()
    CurMainPlayer:closeFullyCustomModelUI(type[data.type], data.name, data.desc)
    self.model:SetByKey("hasSaved", true)
    local ids = -1
    local keyFrames = self.model:GetKeyFrameTable()
    for k, v in pairs(keyFrames) do
      if next(v) then
        if ids == -1 then
          ids = k
        else
          ids = ids .. "_" .. k
        end
      end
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
    statisticsInGameToStr(30042, worldType, data.type, ids, owid)
    if IsRoomClient() then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp"
      })
      GetInst("MiniUIManager"):OpenUI("FullyCustomLoading", "miniui/miniworld/ugc_fullyCustomModel", "FCMLoadingAutoGen", {type = 2})
      self.msgHandler:dispatcher(UgcGameUIDef.common.loading_run_progressbar)
    end
  else
    Log("SaveFrameConfirmBtnClicked: CurMainPlayer is nil")
  end
end

function FCMEditorCtrl:MoreFrameNewBtnClicked()
  self:NewBtnClicked()
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:MoreFrameModifyBtnClicked()
  local bone = self.model:GetCurSelectBone()
  self.model:SetNewType(2)
  self.model:SetCurSelectModelName(bone.modelID)
  self.view:SetNewFrameModelIcon(bone.modelID, -1)
  self.view:OpenModifyFrame(bone)
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:MoreFrameSortBtnClicked()
  local bone = self.model:GetCurSelectBone()
  if bone == nil then
    return
  end
  if bone.isstandard == true and bone.not_change == true then
    ShowGameTips(GetS(20441))
    return
  end
  local index = bone.id
  self.view:ShowAllSortIcon(index)
  self.view:DisableMoreBtn(index)
  self.view:CloseMoreFrame()
  self.model:SetIsSorting(true)
  self.view:ShowTips()
end

function FCMEditorCtrl:MoreFrameHideBtnClicked()
  local bone = self.model:GetCurSelectBone()
  bone.show = not bone.show
  self:MgrSetBoneShow(bone)
  self.view:ReverseBoneBtn(bone.id)
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:MoreFrameDeleteBtnClicked()
  local bone = self.model:GetCurSelectBone()
  if bone == nil then
    return
  end
  if bone.isstandard == true and bone.not_change == true then
    ShowGameTips(GetS(20441))
    return
  end
  
  local function func(re)
    if re == "left" then
      self:PrintBonesTree()
      self:DeleteBone(bone)
      self.view:UpdateTextBonesNum(self.model:GetBonesNum())
      self:CleanUpSelectedState()
      self:UpdateBoneBox()
      self:PrintBonesTree()
      if self.model:GetBonesNum() == 0 then
        self.view:UpdateBoneBoxNoneTips(true, self.model:GetEditType())
      else
      end
    end
  end
  
  MessageBox(5, GetS(12576), func)
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:MoreFrameMoveSameLevelBtnClicked()
  local curBone = self.model:GetCurSelectBone()
  local moveToBone = self.model:GetMoveToBone()
  if self:IsDescendant(moveToBone, curBone) then
    ShowGameTips(GetS(12580))
    return
  end
  if self:MoveBone(1, curBone, moveToBone.parent, moveToBone) then
    self.model:SetIsSorting(false)
    self.view:EnableMoreBtn(curBone.id)
    self:CleanUpSelectedState()
    self:UpdateBoneBox()
    self.view:CloseSortFrame()
  end
end

function FCMEditorCtrl:MoreFrameMoveChildLevelBtnClicked()
  local curBone = self.model:GetCurSelectBone()
  local moveToBone = self.model:GetMoveToBone()
  if curBone.parentName == moveToBone.name then
    ShowGameTipsWithoutFilter(GetS(12613))
    return
  end
  if self:IsDescendant(moveToBone, curBone) then
    ShowGameTipsWithoutFilter(GetS(12581))
    return
  end
  if self:MoveBone(2, curBone, moveToBone) then
    self.model:SetIsSorting(false)
    self.view:EnableMoreBtn(curBone.id)
    self:CleanUpSelectedState()
    self:UpdateBoneBox()
    self.view:CloseSortFrame()
  end
end

function FCMEditorCtrl:MoreFrameCancelBtnClicked()
  local curBone = self.model:GetCurSelectBone()
  self.model:SetIsSorting(false)
  self.view:EnableMoreBtn(curBone.id)
  self.view:CloseSortFrame()
end

function FCMEditorCtrl:MoreFrameCopyKeyFrameBtnClicked()
  local keyFrame = self.model:GetKeyFrameTable()[self.model:GetActionID()][self.model:GetCurTick()]
  self.model:SetClipBoardKeyFrame(keyFrame)
  ShowGameTips(GetS(12633))
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:MoreFramePasteKeyFrameBtnClicked()
  local function func(re)
    if re == "left" then
      local t = self.model:GetClipBoardKeyFrame()
      
      local id = self.model:GetActionID()
      local tick = self.model:GetCurTick()
      for k, v in pairs(t) do
        local frame = self.model:NewStructFrame(id, tick, v)
        self:InsertKeyFrame(frame)
      end
      self:ScaleBtnClicked(self.model:GetCurTick())
      self.pasteFrame_change = true
      self.model:SetModelKeyActorChangeStatus(true)
    else
    end
  end
  
  if self.model:GetKeyFrameTable()[self.model:GetActionID()][self.model:GetCurTick()] then
    MessageBox(5, GetS(12634), func)
  else
    func("left")
  end
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:MoreFrameClicked()
  self.view:CloseMoreFrame()
end

function FCMEditorCtrl:DeleteKeyFrameFrameBtnClicked(index, tickId)
  local id = index or 2
  if id == 1 then
    local id = self.model:GetActionID()
    local tick = tickId or self.model:GetCurTick()
    local keyFrames = self.model:GetKeyFrameTable()
    local data = self.view:GetDeleteKeyFrameFrameData()
    if data.tick or not data.hasTick then
      self.view:UpdateScaleKey(tick, false)
      self.view:UpdateActionBtn(tick)
      if keyFrames[id][tick] then
        self:MgrDeleteKeyFrame(keyFrames[id][tick])
      end
      keyFrames[id][tick] = nil
    else
      local bone = self.model:GetCurSelectBone()
      self:MgrDeleteKeyFrame({
        keyFrames[id][tick][bone.name]
      })
      keyFrames[id][tick][bone.name] = nil
      if not next(keyFrames[id][tick]) then
        keyFrames[id][tick] = nil
      end
    end
    if not keyFrames[id][tick] or not next(keyFrames[id][tick]) then
      self.view:CheckKeyFrame(tick, false)
    end
    self.view:CloseAdjustBox()
    self:ScaleBtnClicked(tick)
    self.view:UpdateScalesRedDot(tick, false)
    self.deleteFrame_change = true
    self.model:SetModelKeyActorChangeStatus(true)
  elseif id == 2 then
    self.view:CloseDeleteKeyFrameFrame()
  end
  self.view:CloseDeleteKeyFrameFrame()
end

function FCMEditorCtrl:DeleteKeyFrameFrameTickBtnClicked()
  self.view:CheckDeleteKeyFrameTickBtn()
end

function FCMEditorCtrl:CleanUpSelectedState()
  local cur = self.model:GetCurSelectBone()
  if cur then
    self:MgrSetBoneHighlight(cur, false)
    self.model:SetCurSelectBone(nil)
    self.view:SetCopyBtnGray(true)
  end
  self.view:UpdateCurSelectBoneBtn(0)
  self.view:UpdateCoordInteract(false)
  self:MgrSetBonePoint("")
  self.view:CloseAdjustBox()
end

function FCMEditorCtrl:NotifyDescendants(bone)
  if bone.parent then
    bone.level = bone.parent.level + 1
    bone.s_level = bone.parent.s_level + 1
    if bone.parent.is_hide == true then
      bone.s_level = bone.parent.s_level
    end
  else
    bone.level = 1
  end
  for i = 1, #bone.children do
    self:NotifyDescendants(bone.children[i])
  end
end

function FCMEditorCtrl:NotifyAncestors(bone, num)
  local cur = bone
  while cur.parent do
    cur = cur.parent
    cur.descendantsNum = cur.descendantsNum + num
  end
end

function FCMEditorCtrl:IsKeyFrame(tick)
  local tick = self.model:GetKeyFrameTable()[self.model:GetActionID()][tick]
  if tick then
    for k, v in pairs(tick) do
      if k and v then
        return true
      end
    end
  end
  return false
end

function FCMEditorCtrl:IsDescendant(child, parent)
  local cur = child
  while cur and cur.parent do
    cur = cur.parent
    if cur.name == parent.name then
      return true
    end
  end
  return false
end

function FCMEditorCtrl:PauseAtTick(tick)
  local actorBody = self:MgrGetActorBody()
  if actorBody then
    actorBody:stopAnimBySeqId(self.model:GetActionID())
    actorBody:playAnimBySeqId(self.model:GetActionID())
  end
  self:MgrPauseMotion(true, tick)
end

function FCMEditorCtrl:InsertKeyFrame(frame)
  local keyFrames = self.model:GetKeyFrameTable()
  if not keyFrames[frame.id][frame.tick] then
    keyFrames[frame.id][frame.tick] = {}
  end
  if not keyFrames[frame.id][frame.tick][frame.name] then
    keyFrames[frame.id][frame.tick][frame.name] = frame
    self.view:UpdateScaleKey(frame.tick, true)
    self.view:UpdateActionBtn(frame.tick)
    self.view:UpdateAdjustBox(self.model:GetAdjustType(), frame, self.model:GetParameterType())
    self.model:InsertKeyFrame(frame)
    self:MgrInsertKeyFrame(frame)
    self:MgrSetEndTick(self.model:GetActionTime() - 1)
  else
  end
end

function FCMEditorCtrl:MoveKeyFrame(moveIn, moveOut)
  local t = self.model:GetKeyFrameTable()[self.model:GetActionID()]
  if t[moveIn] then
    ShowGameTips(GetS(12626))
    return false
  end
  t[moveIn] = t[moveOut]
  self:MgrDeleteKeyFrame(t[moveOut])
  for k, v in pairs(t[moveIn]) do
    if k ~= "time" then
      v.tick = moveIn
      self:MgrInsertKeyFrame(v)
    end
  end
  t[moveOut] = nil
  self.view:CheckKeyFrame(moveIn, true)
  self.view:CheckKeyFrame(moveOut, false)
  self.view:UpdateScalesRedDot(moveOut, false)
  self.view:SelectKeyFrame(moveIn)
  self:ScaleBtnClicked(moveIn)
  self:UpdateTimeLineRedDot()
end

function FCMEditorCtrl:ClearAction()
  local action = self.model:GetAction()
  for k, tick in pairs(action) do
    self:MgrDeleteKeyFrame(tick)
  end
  local map = self.model:GetKeyFrameTable()
  map[self.model:GetActionID()] = {}
end

function FCMEditorCtrl:FrameToTick(frame)
  return (frame - 1) * self.define.TICK_MULTIPLY_DIFFERENCE
end

function FCMEditorCtrl:TickToFrame(tick)
  local tick = math.floor(tick / self.define.TICK_MULTIPLY_DIFFERENCE)
  return tick + 1
end

function FCMEditorCtrl:GetBonesDepth(bone)
  local max = 0
  
  local function _GetBonesDepth(bone, depth)
    depth = depth + 1
    for i = 1, #bone.children do
      _GetBonesDepth(bone.children[i], depth)
    end
    if depth > max then
      max = depth
    end
  end
  
  _GetBonesDepth(bone, max)
  return max
end

function FCMEditorCtrl:GetBonesBranchesNum(bone)
  local num = 0
  
  local function _GetNumBonesAndChildren(bone)
    num = num + 1
    for i = 1, #bone.children do
      _GetNumBonesAndChildren(bone.children[i])
    end
  end
  
  _GetNumBonesAndChildren(bone)
  return num
end

function FCMEditorCtrl:UpdateKeyFrameWhileBonesChange(bone)
  local function _UpdateKeyFrameWhileBonesChange(bone)
    local fullyCustomModel = FullyCustomModelMgr:getCurEditFullyCustomModel()
    
    local fullyCustomBoneData = fullyCustomModel:findFullyCustomBoneData(bone.name)
    local childrenNum = fullyCustomBoneData:getChildBoneDataNum()
    for i = 1, childrenNum do
      _UpdateKeyFrameWhileBonesChange(fullyCustomBoneData:getChildBoneDat(i - 1))
    end
    local t_keyFrame = self.model:GetKeyFrameTable()
    local frameNum = fullyCustomBoneData:getCustomMotionDataNum()
    for i = 1, frameNum do
      local action = fullyCustomBoneData:getCustomMotionData(i - 1)
      if t_keyFrame[action.id] then
        for j = 1, action:getFrameKeyNum() do
          local tick = action:getTick(j - 1)
          if -1 < tick then
            local frame = t_keyFrame[action.id][self:TickToFrame(tick)][bone.name]
            frame.offsetPos.x, frame.offsetPos.y, frame.offsetPos.z = action:getOffsetPos(j - 1, frame.offsetPos.x, frame.offsetPos.y, frame.offsetPos.z)
            frame.rotate.yaw, frame.rotate.pitch, frame.rotate.roll = action:getRotate(j - 1, frame.rotate.yaw, frame.rotate.pitch, frame.rotate.roll)
            frame.rotate.pitch = tonumber(string.format("%.1f", frame.rotate.pitch))
            frame.rotate.yaw = tonumber(string.format("%.1f", frame.rotate.yaw))
            frame.rotate.roll = tonumber(string.format("%.1f", frame.rotate.roll))
            frame.scale = action:getScale(j - 1)
            frame.scale = tonumber(string.format("%.1f", frame.scale))
          end
        end
      end
    end
  end
  
  _UpdateKeyFrameWhileBonesChange(bone)
end

function FCMEditorCtrl:UpdateTimeLineRedDot()
  local bone = self.model:GetCurSelectBone()
  bone = bone or {name = ""}
  local action = self.model:GetKeyFrameTable()[self.model:GetActionID()]
  for k, v in pairs(action) do
    if v[bone.name] then
      self.view:UpdateScalesRedDot(k, true)
    else
      self.view:UpdateScalesRedDot(k, false)
    end
  end
end

function FCMEditorCtrl:MgrAddBone(bone)
  FullyCustomModelMgr:addCustomBone(bone.name, bone.parentName, bone.modelID)
end

function FCMEditorCtrl:MgrSetBone(bone)
  FullyCustomModelMgr:setCustomBone(bone.name, bone.scale, bone.offsetPos.x, bone.offsetPos.y, bone.offsetPos.z, bone.rotate.yaw, bone.rotate.pitch, bone.rotate.roll)
  FullyCustomModelMgr:setBindModelOffset(bone.name, bone.subModelPos.x, bone.subModelPos.y, bone.subModelPos.z)
  FullyCustomModelMgr:setBindModelRotate(bone.name, bone.subModelRotate.yaw, bone.subModelRotate.pitch, bone.subModelRotate.roll)
  FullyCustomModelMgr:setBindModelScale(bone.name, bone.subModelScale)
end

function FCMEditorCtrl:MgrSetBindModelOffset(bone)
  FullyCustomModelMgr:setBindModelOffset(bone.name, bone.subModelPos.x, bone.subModelPos.y, bone.subModelPos.z)
end

function FCMEditorCtrl:MgrSetBoneHighlight(bone, state)
  FullyCustomModelMgr:setModelOverlayColor(bone.name, state)
end

function FCMEditorCtrl:MgrSetBonePoint(name)
  FullyCustomModelMgr:setCurSelectBoneEffect(name)
end

function FCMEditorCtrl:MgrDeleteBone(bone)
  FullyCustomModelMgr:delCustomBone(bone.name)
end

function FCMEditorCtrl:MgrSetBoneShow(bone)
  FullyCustomModelMgr:setModelShow(bone.name, bone.show)
end

function FCMEditorCtrl:MgrSetEndTick(tick)
  FullyCustomModelMgr:setCustomSequenceEndtime(self.model:GetActionID(), tick * self.define.TICK_MULTIPLY_DIFFERENCE)
end

function FCMEditorCtrl:MgrInsertKeyFrame(frame)
  local tick = self:FrameToTick(frame.tick)
  FullyCustomModelMgr:insertCustomKeyFrame(frame.id, frame.name, tick, frame.offsetPos.x, frame.offsetPos.y, frame.offsetPos.z, frame.rotate.yaw, frame.rotate.pitch, frame.rotate.roll, frame.scale)
end

function FCMEditorCtrl:MgrSetKeyFrame(frame)
  local tick = self:FrameToTick(frame.tick)
  FullyCustomModelMgr:setCustomKeyFrame(frame.id, frame.name, tick, frame.offsetPos.x, frame.offsetPos.y, frame.offsetPos.z, frame.rotate.yaw, frame.rotate.pitch, frame.rotate.roll, frame.scale)
  self.model:SetCurSelectKeyFrame(frame)
end

function FCMEditorCtrl:MgrDeleteKeyFrame(keyFrame)
  if keyFrame == nil then
    return
  end
  for k, v in pairs(keyFrame) do
    if k ~= "time" then
      FullyCustomModelMgr:delCustomKeyFrame(v.id, v.name, self:FrameToTick(v.tick))
    end
  end
end

function FCMEditorCtrl:MgrPauseMotion(pause, tick)
  FullyCustomModelMgr:pauseMotion(pause, self:FrameToTick(tick))
end

function FCMEditorCtrl:MgrGetCustomKeyFrame(frame)
  local tick = self:FrameToTick(frame.tick)
  frame.offsetPos.x, frame.offsetPos.y, frame.offsetPos.z, frame.rotate.yaw, frame.rotate.pitch, frame.rotate.roll, frame.scale = FullyCustomModelMgr:getCustomKeyFrame(frame.id, frame.name, tick, frame.offsetPos.x, frame.offsetPos.y, frame.offsetPos.z, frame.rotate.yaw, frame.rotate.pitch, frame.rotate.roll, frame.scale)
  frame.rotate.pitch = tonumber(string.format("%.1f", frame.rotate.pitch))
  frame.rotate.yaw = tonumber(string.format("%.1f", frame.rotate.yaw))
  frame.rotate.roll = tonumber(string.format("%.1f", frame.rotate.roll))
  frame.scale = tonumber(string.format("%.1f", frame.scale))
end

function FCMEditorCtrl:MgrGetActorBody()
  local actorBody = FullyCustomModelMgr:getCurEditActorBody(self.model:GetNeedCreateActorBody())
  if self.model:GetNeedCreateActorBody() then
    self.model:SetNeedCreateActorBody(false)
  end
  return actorBody
end

function FCMEditorCtrl:PrintBonesTree()
  if not self.model:GetByKey("DEBUG") then
    return
  end
  local t = self.model:GetBonesTree()
  
  local function func(node)
  end
  
  self:TraversingTree(func, t)
  local m = self.model:GetBonesMap()
  for k, v in pairs(m) do
  end
end

function FCMEditorCtrl:ShowGameTips(str)
  if not self.model:GetByKey("DEBUG") then
    return
  end
  ShowGameTips(str)
end

function FCMEditorCtrl:SaveFrameActorGroupBtnFrameBtnClicked()
  if self.view then
    self.view:ShowActorGroupTips()
  end
end

function FCMEditorCtrl:SelectActorGroupBtnClicked()
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(32105))
    return
  end
  if self.model:GetAllKeyFrameNum() < 1 then
    ShowGameTips(GetS(20460))
    return
  end
  if self.select_actor_group == nil or self.select_actor_group == false then
    self.select_actor_group = true
    if self.view then
      self.view:ChangeActorGroupTickBtn(true)
    end
  elseif self.select_actor_group == true then
    self.select_actor_group = false
    if self.view then
      self.view:ChangeActorGroupTickBtn(false)
    end
  end
end

function FCMEditorCtrl:GetSelectActorGroup()
  return self.select_actor_group or false
end

function FCMEditorCtrl:CloseSaveActorFrameBtnClick()
  self.view:CloseSaveActorFrame()
end

function FCMEditorCtrl:SaveActorFrameConfirmBtnClick()
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(32105))
    return
  end
  if not self.model:GetModelKeyActorChangeStatus() and not self:IsChangedModelData() then
    ShowGameTips(GetS(20451))
    self.view:CloseSaveActorFrame()
    return
  end
  self.model:SetModelKeyActorChangeStatus(false)
  local data = self.view:GetSaveActorFrameData()
  if data.name == "" then
    data.name = GetS(20449)
  end
  local id = self.model:GetActionID()
  local actorId = FullyCustomModelMgr:saveCusMotion(id, data.name)
  if actorId and actorId ~= "" then
    ShowGameTips(GetS(3940))
    local worldType = 0
    local owid = 0
    if ClientCurGame:isInGame() then
      local desc = AccountManager:getCurWorldDesc()
      if desc then
        worldType = desc.worldtype
      end
      owid = CurWorld and CurWorld:getOWID() or 0
      local actorType = ARMotionCapture:GetMotionIDToMotionType(id)
      statisticsInGameToStr(30044, worldType, actorType, actorId, owid)
    end
  else
    ShowGameTips(GetS(3941))
  end
  self.view:CloseSaveActorFrame()
end

function FCMEditorCtrl:IsChangedModelData()
  return self.adjust_change or self.insertFrame_change or self.pasteFrame_change or self.deleteFrame_change
end

function FCMEditorCtrl:DetachModelviewActorbody()
  local udOldActorBody = self:MgrGetActorBody()
  print("SaveBtnClicked 2222", udOldActorBody)
  if udOldActorBody then
    self.view:DetachModelviewActorbody(udOldActorBody)
  end
end

function FCMEditorCtrl:SetModelKeyActorChangeStatus(isChanged)
  self.model:SetModelKeyActorChangeStatus(isChanged)
end

function FCMEditorCtrl:LoadingSaveTimeOut()
  if self.view.save.frame:isVisible() then
    self:SaveFrameConfirmBtnClicked()
  else
    self:CloseBtnClicked()
  end
end
