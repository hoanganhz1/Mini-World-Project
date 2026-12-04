local CanvasMenuCtrl = Class("CanvasMenuCtrl", ClassList.UIBaseCtrl)

function CanvasMenuCtrl:Create(param)
  return ClassList.CanvasMenuCtrl.new(param)
end

function CanvasMenuCtrl:Init(param)
  self.super:Init(param)
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function CanvasMenuCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisterEvent()
  self.view:SetMenusPos(self.model.data.pos)
  self.view:UpdateSwitchStatus(self.model.data.switch)
  self.view:UpdateVisibleStatus(self.model.data.isEvent or AccountManager:getUin() >= 10000, self.model.data.visible)
  GetClientInfo():vibrate(20)
end

function CanvasMenuCtrl:Refresh()
  self.super:Refresh()
end

function CanvasMenuCtrl:Reset()
  self.super:Reset()
end

function CanvasMenuCtrl:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function CanvasMenuCtrl:FGUIHandleEvent(eventName)
end

function CanvasMenuCtrl:RenameClick()
  local blockId = self.model.data.blockId
  local vcCreater = GetInst("VisualCodeCreater")
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local paramCfg = MainWorkspace:GetBlockById(blockId)
  local param = {
    maxCharLen = 30,
    oldText = self.model.data.name,
    callBack = function(text)
      if self.model.data.isEvent then
        if paramCfg and paramCfg.blockType == VSBlockType.Function then
          if text ~= self.model.data.name and not GetInst("VCFunctionMgr"):CanUseFuntionName(text) then
            ShowGameTips(GetS(300188))
            return false
          end
          if text == self.model.data.name then
            return true
          end
          self._msgHandler:dispatcher(VisualCodeDef.msg.CHANGE_CUSTOM_BLOCK_NAME, {blockId = blockId, newName = text})
          return true
        end
        if text ~= self.model.data.name then
          MainWorkspace:SetBlockExtraParam(blockId, VisualCodeDef.ExtraParamKey.Name, text)
          if paramCfg and paramCfg.blockType == VSBlockType.TriggerBlock then
            local refCfg = MainWorkspace:GetTriggerRefers(blockId) or {}
            for i = 1, #refCfg do
              for j = 1, #refCfg[i].args do
                local block = vcCreater:GetLuaNode(refCfg[i].args[j])
                if block.RefreshData then
                  block:RefreshData()
                end
              end
            end
          end
          self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
        end
      elseif text ~= self.model.data.name then
        local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
        local workSpaceId = self.model.data.workSpaceId
        actor:SetWorkspaceName(workSpaceId, text)
        actor:Save()
        self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
      end
      return true
    end
  }
  if paramCfg and paramCfg.blockType == VSBlockType.Function then
    param.emptyTips = GetS(300189)
  end
  GetInst("UGCCommon"):InputTextView(param)
  self:Close()
end

function CanvasMenuCtrl:DeleteClick()
  if not self.model.data.isEvent and not self.model.data.authorUin and not self.model.data.visible then
    ShowGameTips(GetS(300351))
    return
  end
  if self.model.data.isEvent then
    local blockId = self.model.data.blockId
    local cmdMG = GetInst("VisualCodeCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(blockId))
    cmdList:AddAndExecteSubCmd(cmdMG:BeDelete(blockId))
    cmdList:Commit()
    self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
  else
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    if self.model.data.workSpaceId == MainWorkspace:GetId() then
      ShowGameTips(GetS(300255))
      self:Close()
      return
    end
    local param = {
      text = GetS(60063) .. self.model.data.name,
      callBack = function()
        self:DeleteWorkSpace()
      end
    }
    GetInst("VisualCodeInterface"):OpenConfirmTip(param)
  end
  self:Close()
end

function CanvasMenuCtrl:CopyClick()
  if not self.model.data.isEvent and not self.model.data.authorUin and not self.model.data.visible then
    ShowGameTips(GetS(300351))
    return
  end
  if self.model.data.isEvent then
    local blockId = self.model.data.blockId
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local blockData = MainWorkspace:GetBlockById(blockId)
    local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(blockId)
    if blockData and luaBlock then
      local pos = cc.pAdd(luaBlock:GetPosition(), {x = 100, y = 100})
      local gPos = luaBlock:GetParent():localToGlobal(pos)
      local cfg = blockData:ToTable(VCBlockToTableType.Copy)
      local param = {
        gPos = gPos,
        blockCfgTab = {cfg}
      }
      self._msgHandler:dispatcher(VisualCodeDef.msg.MENU_BTN_PASTE_BLOCK, param)
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_EVENT_LIST)
    end
  else
    local workSpaceId = self.model.data.workSpaceId
    local copyWorkSpaceId
    local cmdMG = GetInst("VisualCodeCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
    cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
      executeFunc = function()
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        if workSpaceId == MainWorkspace:GetId() then
          GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
        end
        copyWorkSpaceId = actor:CopyWorkspace(workSpaceId).id
        self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
        GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPOPERATION", "AddGroup", "click", {standby1 = "copy"})
        print("CopyWorkspace Ok!" .. copyWorkSpaceId)
      end,
      revokeFunc = function()
        if not actor:DeleteWorkspace(copyWorkSpaceId) then
          print("DeleteActorWorkSapce not ok!" .. copyWorkSpaceId)
        else
          print("DeleteActorWorkSapce ok!" .. copyWorkSpaceId)
        end
        self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
        GetInst("VCWorkSpaceMgr"):ClearWorkSpaceString(copyWorkSpaceId)
      end
    }))
    cmdList:Commit()
  end
  self:Close()
end

function CanvasMenuCtrl:DeleteWorkSpace()
  local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
  local workSpaceId = self.model.data.workSpaceId
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
    executeFunc = function()
      print("AddBranchCmd deleteworkspace", workSpaceId)
      if not actor:DeleteWorkspace(workSpaceId) then
        print("DeleteActorWorkSapce not ok!" .. workSpaceId)
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_FUNCTION_LIST)
      GetInst("VCWorkSpaceMgr"):ClearWorkSpaceString(workSpaceId)
      GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPOPERATION", "DeleteGroup", "click")
    end,
    revokeFunc = function()
      print("AddBranchCmd RevertDeleteWorkspace", workSpaceId)
      if not actor:RevertDeleteWorkspace(workSpaceId) then
        print("RevertDeleteWorkspace not ok!" .. workSpaceId)
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
      self._msgHandler:dispatcher(VisualCodeDef.msg.REFRESH_FUNCTION_LIST)
    end
  }))
  cmdList:Commit()
end

function CanvasMenuCtrl:SwidthClick()
  if self.model.data.isEvent then
    local blockId = self.model.data.blockId
    self._msgHandler:dispatcher(VisualCodeDef.msg.SWITCH_BLOCK, {blockId = blockId})
  else
    local workSpaceId = self.model.data.workSpaceId
    self._msgHandler:dispatcher(VisualCodeDef.msg.SWITCH_WORKSPACE, {workSpaceId = workSpaceId})
  end
  self:Close()
end

function CanvasMenuCtrl:VisibleClick()
  local workSpaceId = self.model.data.workSpaceId
  self._msgHandler:dispatcher(VisualCodeDef.msg.VISIBLE_WORKSPACE, {
    workSpaceId = workSpaceId,
    visible = self.model.data.visible
  })
  self:Close()
end

function CanvasMenuCtrl:RegisterEvent()
  FuiRegEventAutoRecycle(self.view.widgets.menusRename, UIEventType_Click, cc.handler(self, self.RenameClick), 101)
  FuiRegEventAutoRecycle(self.view.widgets.menusDelete, UIEventType_Click, cc.handler(self, self.DeleteClick), 101)
  FuiRegEventAutoRecycle(self.view.widgets.menusCopy, UIEventType_Click, cc.handler(self, self.CopyClick), 101)
  FuiRegEventAutoRecycle(self.view.widgets.switchBtn, UIEventType_Click, cc.handler(self, self.SwidthClick), 101)
  FuiRegEventAutoRecycle(self.view.widgets.menuVisible, UIEventType_Click, cc.handler(self, self.VisibleClick), 101)
end

function CanvasMenuCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("CanvasMenuAutoGen")
end

function CanvasMenuCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.CLICK_BEGIN] = function()
      self:Close()
    end
  }
  return switch
end
