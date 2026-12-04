local CreateServer_RenameCtrl = Class("CreateServer_RenameCtrl", ClassList.UIBaseCtrl)

function CreateServer_RenameCtrl:Create(param)
  return ClassList.CreateServer_RenameCtrl.new(param)
end

function CreateServer_RenameCtrl:Init(param)
  self.super:Init(param)
  self.define.optype = {createbackup = 0, rename = 1}
  self.define.name_length = 30
  self.define.op_control = "optype"
end

function CreateServer_RenameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServer_RenameCtrl:Refresh()
  self.super:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam.optype then
    self.view:SetTitle(incomingParam.optype)
  end
end

function CreateServer_RenameCtrl:Reset()
  self.super:Reset()
end

function CreateServer_RenameCtrl:InputName_TextChange(obj, context)
  local text = self.view.widgets.input_name:getText()
  local len = Utf8StringLen(text)
  if len > self.define.name_length then
    self.view.widgets.input_name:setText(Utf8StringSub(text, self.define.name_length))
  end
end

function CreateServer_RenameCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("CreateServer_RenameAutoGen")
end

function CreateServer_RenameCtrl:Btn_okClick(obj, context)
  local text = self.view.widgets.input_name:getText()
  if DefMgr:checkFilterString(text) or FilterMgr.GetFilterScore(text) then
    ShowGameTipsWithoutFilter(GetS(121), 3)
    self.view.widgets.input_name:setText("")
    return
  end
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.optype then
    if incomingParam.optype == self.define.optype.createbackup then
      self:ReqBackup()
    elseif incomingParam.optype == self.define.optype.rename then
      self:ReqModifyName()
    end
  end
end

function CreateServer_RenameCtrl:ReqBackup()
  local function callback(ret)
    ShowLoadLoopFrame2(false)
    
    if ret and ret.ret == 0 then
      local incomingParam = self.model:GetIncomingParam()
      local success_func = incomingParam.success_func
      if success_func then
        success_func()
      end
      ShowGameTips(GetS(4016))
      GetInst("MiniUIManager"):CloseUI("CreateServer_RenameAutoGen")
    elseif ret and ret.ret == 1 then
      ShowGameTips(GetS(500220))
      GetInst("MiniUIManager"):CloseUI("CreateServer_RenameAutoGen")
    else
      local incomingParam = self.model:GetIncomingParam()
      local fail_func = incomingParam.fail_func
      if fail_func then
        fail_func(ret.ret)
      end
      GetInst("MiniUIManager"):CloseUI("CreateServer_RenameAutoGen")
    end
  end
  
  ShowLoadLoopFrame2(true, "ReqBackup")
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  local text = self.view.widgets.input_name:getText()
  local param = {
    op = "save_backup",
    room_name = ns_http.func.url_encode(text)
  }
  GetInst("CreateServer_Server"):ReqCloudServerArchiveOperate(roomId, param, callback)
end

function CreateServer_RenameCtrl:ReqModifyName()
  ShowLoadLoopFrame2(true, "ReqModifyName")
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.fileid then
    local roomId = GetInst("CreateServerManager"):GetROOMID()
    local text = self.view.widgets.input_name:getText()
    local fileid = incomingParam.fileid or -1
    local param = {
      op = "change_backup_info",
      room_name = ns_http.func.url_encode(text),
      file_id = fileid
    }
    
    local function callback(ret)
      ShowLoadLoopFrame2(false)
      if ret and ret.ret == 0 then
        local incomingParam = self.model:GetIncomingParam()
        local success_func = incomingParam.success_func
        if success_func then
          success_func()
        end
        GetInst("MiniUIManager"):CloseUI("CreateServer_RenameAutoGen")
      else
        local incomingParam = self.model:GetIncomingParam()
        local fail_func = incomingParam.fail_func
        if fail_func then
          fail_func(ret.ret)
        end
        GetInst("MiniUIManager"):CloseUI("CreateServer_RenameAutoGen")
      end
    end
    
    GetInst("CreateServer_Server"):ReqCloudServerArchiveOperate(roomId, param, callback)
  end
end
