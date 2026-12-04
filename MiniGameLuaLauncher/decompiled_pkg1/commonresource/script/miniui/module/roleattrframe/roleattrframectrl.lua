local RoleAttrFrameCtrl = Class("RoleAttrFrameCtrl", ClassList.UIBaseCtrl)

function RoleAttrFrameCtrl:Create(param)
  return ClassList.RoleAttrFrameCtrl.new(param)
end

function RoleAttrFrameCtrl:Init(param)
  self.super:Init(param)
  self.define.BtnMaxNum = 4
  self.define.TypeIdxList = {
    Role = 1,
    Processing = 2,
    Task = 3,
    CookBook = 4
  }
end

function RoleAttrFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function RoleAttrFrameCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam() or {}
  local idx = param.idx or self.define.TypeIdxList.Role
  self:DoShow(idx)
end

function RoleAttrFrameCtrl:DoShow(idx)
  if ClientCurGame:isInGame() and ClientCurGame:getGameStage() == CGAME_STAGE_END then
    RoleAttrFrameCloseBtn_OnClick()
  end
  GetInst("RoleAttrManager"):SetRoleFrameNeedEndDrag(true)
  HideAllFrameMiniUI("RoleAttrFrameAutoGen", true)
  getglobal("PlayMainFrameBackpackRedTag"):Hide()
  self.view.widgets.btn_labelBtn1:setVisible(true)
  self.view.widgets.btn_labelBtn2:setVisible(true)
  self.view.widgets.btn_labelBtn3:setVisible(true)
  self.view.widgets.btn_labelBtn4:setVisible(true)
  self:DoLabelBtnClick(idx)
  if CurWorld:getOWID() == NewbieWorldId then
    self.view.widgets.btn_labelBtn2:setVisible(false)
  else
    self.view.widgets.btn_labelBtn2:setVisible(true)
  end
  if gIsSingleGame then
    self.view.widgets.btn_stashBtn:setVisible(false)
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    self.view.widgets.btn_labelBtn1:setVisible(false)
    self.view.widgets.btn_labelBtn2:setVisible(false)
    self.view.widgets.btn_stashBtn:setVisible(false)
  end
  if not CheckPlayerActionState(ENABLE_STORAGE) then
    self.view.widgets.btn_stashBtn:setVisible(false)
  end
  if not CheckPlayerActionState(ENABLE_BACKPACKCRAFT) then
    self.view.widgets.btn_labelBtn2:setVisible(false)
  end
  if isEducationalVersion then
    self.view.widgets.btn_stashBtn:setVisible(false)
  end
  if GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.frame.show, {
      name = "RoleAttrFrame"
    })
  end
  if WorldMgr and WorldMgr:isSurviveMode() then
    self.view.widgets.btn_labelBtn3:setVisible(true)
  else
    self.view.widgets.btn_labelBtn3:setVisible(false)
    self.view.widgets.btn_labelBtn4:setVisible(false)
  end
end

function RoleAttrFrameCtrl:Reset()
  self.super:Reset()
  self:DoReset()
end

function RoleAttrFrameCtrl:DoReset()
  GetInst("MiniUIManager"):CloseUI("RoleFrameAutoGen")
  if GetInst("RoleAttrManager"):GetRoleFrameNeedEndDrag() then
    UIEndDrag("MousePickItem")
  else
    GetInst("RoleAttrManager"):SetRoleFrameNeedEndDrag(true)
  end
  ShowMainFrame()
  if GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.frame.hide, {
      name = "RoleAttrFrame"
    })
  end
  GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
  GetInst("MiniUIManager"):CloseUI("TaskMainCtrl")
  GetInst("MiniUIManager"):CloseUI("TaskSelectCtrl")
  GetInst("MiniUIManager"):CloseUI("CookbookAutoGen")
end

function RoleAttrFrameCtrl:Remove()
  self:Reset()
end

function RoleAttrFrameCtrl:CloseSelf()
  GetInst("MiniUIManager"):CloseUI("RoleAttrFrameAutoGen")
end

function RoleAttrFrameCtrl:FGUIHandleEvent(eventName)
end

function RoleAttrFrameCtrl:Btn_labelBtnClick(obj, context, i)
  if i == self.model:GetCurSelectIdx() then
    return
  end
  self:DoLabelBtnClick(i)
end

function RoleAttrFrameCtrl:DoLabelBtnClick(itype)
  if not itype or itype < self.define.TypeIdxList.Role or itype > self.define.TypeIdxList.CookBook then
    itype = self.define.TypeIdxList.Role
  end
  self.model:SetCurSelectIdx(itype)
  self.view:UpdateBtnSelectStatus(itype)
  if itype == self.define.TypeIdxList.Role then
    GetInst("MiniUIManager"):CloseUI("TaskMainCtrl")
    GetInst("TaskSystemManager"):HideTaskSelectView()
    GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
    GetInst("MiniUIManager"):CloseUI("CookbookAutoGen")
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/RoleFrame"
    })
    GetInst("MiniUIManager"):OpenUI("RoleFrame", "miniui/miniworld/RoleAttrFrame", "RoleFrameAutoGen")
  elseif itype == self.define.TypeIdxList.Processing then
    GetInst("MiniUIManager"):CloseUI("TaskMainCtrl")
    GetInst("TaskSystemManager"):HideTaskSelectView()
    GetInst("MiniUIManager"):CloseUI("RoleFrameAutoGen")
    GetInst("MiniUIManager"):CloseUI("CookbookAutoGen")
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/adventure",
      "miniui/miniworld/compose"
    })
    GetInst("MiniUIManager"):OpenUI("ItemProcessingFrame", "miniui/miniworld/adventure", "ItemProcessingFrameAutoGen")
  elseif itype == self.define.TypeIdxList.Task then
    GetInst("MiniUIManager"):CloseUI("RoleFrameAutoGen")
    GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
    GetInst("MiniUIManager"):CloseUI("CookbookAutoGen")
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/ArchiveInfoDetail",
      "miniui/miniworld/common_universe"
    })
    GetInst("MiniUIManager"):OpenUI("task_main", "miniui/miniworld/newTaskSystem", "TaskMainCtrl", {tab = 1})
  elseif itype == self.define.TypeIdxList.CookBook then
    GetInst("MiniUIManager"):CloseUI("RoleFrameAutoGen")
    GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
    GetInst("MiniUIManager"):CloseUI("TaskMainCtrl")
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/Stove",
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):OpenUI("Cookbook", "miniui/miniworld/Stove/", "CookbookAutoGen")
  end
end

function RoleAttrFrameCtrl:Btn_stashBtnClick(obj, context)
  if IsStandAloneMode() then
    return
  end
  self:CloseSelf()
  ShopJumpTabView(8)
  standReportEvent("1003", "MINI_TOOL_BAR_BAG", "StorageButton", "click")
end

function RoleAttrFrameCtrl:GHelpClick(obj, context)
  if GetClientInfo():isPC() and GetInst("MiniUIManager"):IsShown("RoleFrame") then
    UIEndDrag("MousePickItem")
  end
end

return RoleAttrFrameCtrl
