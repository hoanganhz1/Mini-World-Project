local SvrMapDetailCtrl = Class("SvrMapDetailCtrl", ClassList.UIBaseCtrl)

function SvrMapDetailCtrl:Create(param)
  return ClassList.SvrMapDetailCtrl.new(param)
end

function SvrMapDetailCtrl:Init(param)
  self.super:Init(param)
  g_SvrMapHelper:SetSvrInfo(param.svrID, param.hostUin)
end

function SvrMapDetailCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function SvrMapDetailCtrl:Refresh()
  self.super:Refresh()
  self:RegisterEvents()
  threadpool:work(function()
    g_SvrMapHelper:ReqSvrMapDetail(g_SvrMapHelper:GetSvrID())
  end)
  GetInst("ReportGameDataManager"):NewGameLoadParam("6605", "JOIN_SERVER_DETAIL", "JoinServer")
end

function SvrMapDetailCtrl:Reset()
  self.super:Reset()
  self:UnregisterEvents()
  MiniUI_SvrMapComment.CloseUI()
end

function SvrMapDetailCtrl:Remove()
  self.super:Reset()
  GetInst("MiniUIManager"):CloseUI("SvrMapCommentAutoGen")
  GetInst("MiniUIManager"):CloseUI("SvrMapCommentMainPageAutoGen")
  self:UnregisterEvents()
end

function SvrMapDetailCtrl:RegisterEvents()
  self.define.EVENT_NAME_LIST = {
    "MessageCenter_SvrDetail_OnGetSvrDetail"
  }
  self.eventHandlers = {}
  for k, eventName in pairs(self.define.EVENT_NAME_LIST) do
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData()
      if self[eventName] then
        return self[eventName](self, param)
      end
    end)
    self.eventHandlers[eventName] = handler
  end
end

function SvrMapDetailCtrl:UnregisterEvents()
  self.eventHandlers = self.eventHandlers or {}
  for eventName, handler in pairs(self.eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function SvrMapDetailCtrl:Btn_closeClick()
  MiniUI_SvrMapDetail.CloseUI()
  standReportEvent("6605", "JOIN_SERVER_DETAIL", "Close", "click")
  GetInst("MiniUIGuideMgr"):U1CheckGuide({
    SceneId = EGuideScene.MultiLobby
  })
end

function SvrMapDetailCtrl:Btn_openTemplateClick()
  ShowLoadLoopFrame2(true, "Btn_openTemplateClick")
  ShowMiniWorksMapDetailByMapID(g_SvrMapHelper:GetOWID())
  standReportEvent("6605", "JOIN_SERVER_DETAIL", "Template", "click", {
    standby1 = g_SvrMapHelper:GetSvrID()
  })
end

function SvrMapDetailCtrl:Btn_joinClick()
  print("Btn_joinSvrClick")
  threadpool:work(function()
    g_SvrMapHelper:ReqEnterCloudServerRoom()
  end)
  standReportEvent("6605", "JOIN_SERVER_DETAIL", "JoinServer", "click")
end

function SvrMapDetailCtrl:MessageCenter_SvrDetail_OnGetSvrDetail()
  self.view:Refresh()
end

_G.MiniUI_SvrMapDetail = {
  ShowUI = function(svrID, hostUin, extraParam)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork"
    })
    GetInst("MiniUIManager"):OpenUI("SvrMapDetail", "miniui/miniworld/svrMapDetail", "SvrMapDetailAutoGen", {
      hostUin = tonumber(hostUin),
      svrID = svrID,
      extraParam = extraParam,
      fullScreen = {Type = "IgnoreEdge"}
    })
  end,
  CloseUI = function(isClean)
    GetInst("MiniUIManager"):CloseUI("SvrMapDetailAutoGen", true)
  end,
  IsShown = function()
    return GetInst("MiniUIManager"):GetUI("SvrMapDetailAutoGen")
  end
}
return SvrMapDetailCtrl
