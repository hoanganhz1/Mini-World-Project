local WorkSpaceDialogsCtrl = Class("WorkSpaceDialogsCtrl", ClassList.UIBaseCtrl)

function WorkSpaceDialogsCtrl:Create(param)
  return ClassList.WorkSpaceDialogsCtrl.new(param)
end

function WorkSpaceDialogsCtrl:Init(param)
  self.define.cfg = {
    [WORKSPACE_DIALOGS_TYPE.CONFIRM_JOIN] = {
      title = GetS(60060),
      center = {
        text = GetS(3010),
        iconName = nil
      },
      right = nil,
      left = nil
    },
    [WORKSPACE_DIALOGS_TYPE.CONFIRM_LEAVE] = {
      title = GetS(60019),
      left = {
        text = GetS(3010)
      },
      right = {
        text = GetS(3018)
      }
    },
    [WORKSPACE_DIALOGS_TYPE.CONFIRM_DELETE_MEMBER] = {
      title = GetS(60062),
      left = {
        text = GetS(60063)
      },
      right = {
        text = GetS(3018)
      }
    }
  }
  self.define.joinDesc1 = 60064
  self.define.joinDesc2 = GetS(60065) .. "\n" .. GetS(60066) .. "\n" .. GetS(60067) .. "\n"
  self.define.leaveDesc1 = 60068
  self.define.leaveDesc2 = GetS(60120)
  self.define.leaveDesc3 = GetS(60121)
  self.define.leaveDesc4 = GetS(60070) .. "%d/3"
  self.define.delDesc1 = 60071
  self.define.seq = nil
end

function WorkSpaceDialogsCtrl:Start()
  UITemplateBaseFuncMgr:registerFunc("WorkSpaceDialogsCloseBtn", function()
    self:CloseClick()
  end)
end

function WorkSpaceDialogsCtrl:Refresh()
  local t_type = self.model:GetType()
  local cfgInfo = self.define.cfg[t_type]
  local param = self.model:GetIncomingParam()
  if not cfgInfo then
    print("not cfgInfo", gDebugTraceback())
    return
  end
  if t_type == WORKSPACE_DIALOGS_TYPE.CONFIRM_JOIN then
    cfgInfo.desc1 = GetS(self.define.joinDesc1, param.workData.workName)
  elseif t_type == WORKSPACE_DIALOGS_TYPE.CONFIRM_DELETE_MEMBER then
    cfgInfo.desc1 = GetS(self.define.delDesc1, param.memberData.name or "", param.memberData.uin or "")
  elseif t_type == WORKSPACE_DIALOGS_TYPE.CONFIRM_LEAVE then
    cfgInfo.desc1 = GetS(self.define.leaveDesc1, param.workData.workName, param.workData.joinTime .. "")
    cfgInfo.desc2 = string.format(self.define.leaveDesc4, 3 - param.workData.requestQuitCount)
  end
  self.view:initBtnStatus(t_type, cfgInfo)
end

function WorkSpaceDialogsCtrl:WaitBack(timeOut)
  self.define.seq = gen_gid()
  local _timeout = timeOut or 99999999
  local code, ret = threadpool:wait(self.define.seq, _timeout)
  self:CloseView()
  return ret
end

function WorkSpaceDialogsCtrl:CloseView()
  GetInst("UIManager"):Close(self.define.uiName)
end

function WorkSpaceDialogsCtrl:CallBack(strType)
  print("WorkSpaceDialogsCtrl:CallBack: strType = ", strType)
  if self.define.seq and strType then
    threadpool:notify(self.define.seq, ErrorCode.OK, strType)
  end
  self.define.seq = nil
end

function WorkSpaceDialogsCtrl:CloseClick()
  self:CallBack("close")
end

function WorkSpaceDialogsCtrl:OnLeft()
  self:CallBack("ok")
end

function WorkSpaceDialogsCtrl:OnRight()
  self:CallBack("cancel")
end

function WorkSpaceDialogsCtrl:OnCenter()
  self:CallBack("ok")
end
