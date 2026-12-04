local main_postcardCtrl = Class("main_postcardCtrl", ClassList.UIBaseCtrl)

function main_postcardCtrl:Create(param)
  return ClassList.main_postcardCtrl.new(param)
end

function main_postcardCtrl:Init(param)
  self.super:Init(param)
end

function main_postcardCtrl:Start()
  self.super:Start()
end

function main_postcardCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("9912", "BACKFLOW", "-", "view")
  self:RegisterEvent("GIE_ENTER_WORLD")
  local param = self.model:GetIncomingParam()
  print("main_postcardCtrl Refresh param", param)
  if param then
    if param.zb_wid and param.zb_wid ~= "" and tonumber(param.zb_wid) > 0 then
      self:SetMapInfo(param.zb_wid)
    end
    if param.uin and param.uin ~= "" and 0 < tonumber(param.uin) then
      self:SetRoleInfo(param.uin)
    end
  end
  self.view:SetContent()
  if getglobal("MiniWorksFrame"):IsShown() then
    MiniWorksFrameCloseBtn_OnClick()
    GetInst("UIManager"):Close("ArchiveInfoFrameEx")
  end
end

function main_postcardCtrl:SetMapInfo(mapid)
  threadpool:work(function()
    ReqMapInfo({mapid}, function(maps)
      if maps and 0 < #maps then
        local map = maps[1]
        LoadSetMapThumbnail(map, self.view.widgets.mapIco)
      end
    end)
  end)
end

function main_postcardCtrl:SetRoleInfo(uin)
  ShowLoadLoopFrame(true, "main_postcard")
  ns_playercenter.func.WWW_get_player_profile(uin, function(result)
    print("main_postcardCtrl SetRoleInfo: ret is ", result)
    self.view:SetRoleInfo(result.profile, uin)
    ShowLoadLoopFrame(false, "main_postcard")
  end)
end

function main_postcardCtrl:Reset()
  self.super:Reset()
  self:UnRegisterEvent("GIE_ENTER_WORLD")
end

function main_postcardCtrl:FGUIHandleEvent(eventName)
  if arg1 == "GIE_ENTER_WORLD" then
    threadpool:delay(0.1, function()
      print("main_postcardCtrl FGUIHandleEvent arg1 == GIE_ENTER_WORLD")
      GetInst("MiniUIManager"):CloseUI("main_postcardAutoGen")
    end)
  end
end

function main_postcardCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_postcardAutoGen")
  standReportEvent("9912", "BACKFLOW", "Blackflowclosebutton", "click")
end

function main_postcardCtrl:Btn_startClick(obj, context)
  local t_scheme = self.model:GetIncomingParam()
  threadpool:work(function()
    if t_scheme.zb_wid and t_scheme.zb_wid ~= "" and CheckSupportAllCloud_IsSupport(t_scheme.zb_wid) then
      local ret, tips, failCode
      if t_scheme.csroomid and t_scheme.csroomid ~= "" and t_scheme.csroomid ~= "false" then
        ret, tips, failCode = GetInst("RoomService"):ReqJoinDesQuickupCSRoom(t_scheme.csroomid)
      else
        ret, tips, failCode = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(t_scheme.zb_wid)
      end
      if not ret then
        if failCode == 10 then
          ShowGameTips(GetS(140004))
        else
          ShowGameTips(GetS(140005))
        end
        if t_scheme.zb_wid and t_scheme.zb_wid ~= "" then
          ret, tips, failCode = GetInst("RoomService"):ReqJoinQuickupCSRoomByMap(t_scheme.zb_wid)
          if not ret then
            ShowGameTips(GetS(140006))
          end
        end
      end
    else
      ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, t_scheme.zb_wid)
    end
  end)
  standReportEvent("9912", "BACKFLOW", "Startgame", "click")
end

function main_postcardCtrl:Btn_detailClick(obj, context)
  local t_scheme = self.model:GetIncomingParam()
  if t_scheme.zb_wid and t_scheme.zb_wid ~= "" then
    ShowMiniWorksMapDetailByMapID(t_scheme.zb_wid)
    self.view.root:SetFrameStrata(FS_MEDIUM)
  end
  standReportEvent("9912", "BACKFLOW", "Detail", "click")
end
