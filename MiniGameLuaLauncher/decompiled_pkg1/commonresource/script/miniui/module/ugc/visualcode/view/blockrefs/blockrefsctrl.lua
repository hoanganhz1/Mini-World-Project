local BlockRefsCtrl = Class("BlockRefsCtrl", ClassList.UIBaseCtrl)

function BlockRefsCtrl:Create(param)
  return ClassList.BlockRefsCtrl.new(param)
end

function BlockRefsCtrl:Init(param)
  self.super:Init(param)
end

function BlockRefsCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisetEvent()
end

function BlockRefsCtrl:Refresh()
  self.super:Refresh()
end

function BlockRefsCtrl:Reset()
  self.super:Reset()
end

function BlockRefsCtrl:RegisetEvent()
  UnFuiRegisterEvent(self.view.widgets.btnClose, UIEventType_Click)
  UnFuiRegisterEvent(self.view.widgets.btnLeft, UIEventType_Click)
  UnFuiRegisterEvent(self.view.widgets.btnRight, UIEventType_Click)
  FuiRegEventAutoRecycle(self.view.widgets.btnClose, UIEventType_Click, cc.handler(self, self.CloseClick))
  FuiRegEventAutoRecycle(self.view.widgets.btnLeft, UIEventType_Click, cc.handler(self, self.PageLeft))
  FuiRegEventAutoRecycle(self.view.widgets.btnRight, UIEventType_Click, cc.handler(self, self.PageRight))
end

function BlockRefsCtrl:PageLeft()
  local view = self.view
  local model = self.model
  model.pageIdx = model.pageIdx - 1
  if model.pageIdx <= 0 then
    model.pageIdx = model.pageMax
  end
  local pageTxt = model.pageIdx .. "/" .. model.pageMax
  local page = view.widgets.page
  page:setText(pageTxt)
  self:JumpToBlock(model.jumpArry[model.pageIdx])
end

function BlockRefsCtrl:PageRight()
  local view = self.view
  local model = self.model
  model.pageIdx = model.pageIdx + 1
  if model.pageIdx > model.pageMax then
    model.pageIdx = 1
  end
  local pageTxt = model.pageIdx .. "/" .. model.pageMax
  local page = view.widgets.page
  page:setText(pageTxt)
  self:JumpToBlock(model.jumpArry[model.pageIdx])
end

function BlockRefsCtrl:JumpToBlock(blockInfo)
  local msgHandler = GetInst("VisualCodeMsgHandler")
  local curWorkspaceId = GetInst("VCWorkSpaceMgr"):GetMainWorkspace():GetId()
  if curWorkspaceId == blockInfo.workspaceId then
    msgHandler:dispatcher(VisualCodeDef.msg.FORCE_BLOCK, {
      blockId = blockInfo.id,
      widthMoveAnimation = true
    })
  else
    local actor = GetInst("VCActorMgr"):GetCurActor()
    if actor:GetId() == blockInfo.actorId then
      local cmdMG = GetInst("VisualCodeCmdManager")
      local cmdList = cmdMG:NewCmdBranch()
      cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
        executeFunc = function()
          msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
          actor:SelectWorkspace(blockInfo.workspaceId)
          msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE, {
            forceBlockId = blockInfo.id
          })
          msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
        end,
        revokeFunc = function()
          msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
          actor:SelectWorkspace(curWorkspaceId)
          msgHandler:dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
          msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
        end
      }))
      cmdList:Commit()
    else
      msgHandler:dispatcher(VisualCodeDef.msg.SELECT_ACTOR, {
        actorId = blockInfo.actorId,
        workSpaceId = blockInfo.workspaceId
      })
      msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
      msgHandler:dispatcher(VisualCodeDef.msg.FORCE_BLOCK, {
        blockId = blockInfo.id,
        widthMoveAnimation = true
      })
      msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
    end
  end
end

function BlockRefsCtrl:CloseClick()
  self:Close()
end

function BlockRefsCtrl:FGUIHandleEvent(eventName)
end

function BlockRefsCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("BlockRefsAutoGen")
end
