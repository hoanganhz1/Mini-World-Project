local CreateServer_noticeCtrl = Class("CreateServer_noticeCtrl", ClassList.UIBaseCtrl)

function CreateServer_noticeCtrl:Create(param)
  return ClassList.CreateServer_noticeCtrl.new(param)
end

function CreateServer_noticeCtrl:Init(param)
  self.super:Init(param)
  self.define.roomInfoType = {
    Notice = "notice",
    Notice_once = "notice_once"
  }
end

function CreateServer_noticeCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServer_noticeCtrl:Refresh()
  self.super:Refresh()
  local data = GetInst("CreateServerManager"):GetServerData()
  if data and data.notice then
    self.view:SetNotice(data.notice)
  end
end

function CreateServer_noticeCtrl:Reset()
  self.super:Reset()
end

function CreateServer_noticeCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("CreateServer_noticeAutoGen")
end

function CreateServer_noticeCtrl:Btn_publishClick()
  self:ReqPublishNotice()
end

function CreateServer_noticeCtrl:ReqPublishNotice()
  local notice = self.view:GetNotice()
  if DefMgr:checkFilterString(notice) or FilterMgr.GetFilterScore(notice) then
    ShowGameTipsWithoutFilter(GetS(121), 3)
    self.view:ClearNotice()
    return
  end
  local notice_once = self.view:GetNoticeOnce() and 1 or 0
  local param = {
    [self.define.roomInfoType.Notice] = notice,
    [self.define.roomInfoType.Notice_once] = notice_once
  }
  local newparam = deep_copy_table(param)
  for key, value in pairs(newparam) do
    if key == self.define.roomInfoType.Notice then
      newparam[key] = ns_http.func.url_encode(value)
    end
  end
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  ShowLoadLoopFrame2(true, "ReqPublishNotice")
  GetInst("CreateServer_Server"):ReqSettingRoom(roomId, newparam, function(ret)
    ShowLoadLoopFrame2(false)
    if ret and ret.ret == 0 then
      for k, v in pairs(param) do
        if k == self.define.roomInfoType.Notice then
          GetInst("CreateServerManager"):SetNotice(v)
          self.view:SetNotice(v)
          local incomingParam = self.model:GetIncomingParam()
          if incomingParam and incomingParam.refreshnotice_func then
            incomingParam.refreshnotice_func(v)
          end
        end
      end
      GetInst("MiniUIManager"):CloseUI("CreateServer_noticeAutoGen")
    else
    end
  end)
end
