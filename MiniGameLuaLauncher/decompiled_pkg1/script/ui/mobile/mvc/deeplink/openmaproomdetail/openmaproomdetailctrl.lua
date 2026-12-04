local OpenMapRoomDetailCtrl = Class("OpenMapRoomDetailCtrl", ClassList.UIBaseCtrl)

function OpenMapRoomDetailCtrl:Create(param)
  return ClassList.OpenMapRoomDetailCtrl.new(param)
end

function OpenMapRoomDetailCtrl:Refresh()
  self.view.confirmFrame:Hide()
  local param = self.model:GetIncomingParam()
  local owid = param and param.owid
  if owid == nil or owid == "" or owid == 0 then
    GetInst("UIManager"):Close(self.define.uiName)
    return
  end
  ReqMapInfo({owid}, function(maps, userdata)
    local map = maps[1]
    if map then
      GetMapThumbnail(map, "OpenMapRoomDetailPic")
      self.view:setTipText(map.name)
    else
      ShowGameTips("\233\157\158\229\184\184\230\138\177\230\173\137\239\188\140\229\189\147\229\137\141\229\156\176\229\155\190\230\154\130\230\151\182\230\151\160\230\179\149\229\177\149\231\164\186\239\188\140\230\141\162\228\184\170\229\156\176\229\155\190\231\156\139\231\156\139\229\144\167\227\128\130")
      GetInst("UIManager"):Close(self.define.uiName)
    end
  end)
end

function OpenMapRoomDetailCtrl:CloseBtnOnClick()
  standReportEvent("9912", "BACKFLOW", "Blackflowclosebutton", "view")
  GetInst("UIManager"):Close(self.define.uiName)
end

function OpenMapRoomDetailCtrl:FuncBtnClicked()
  local param = self.model:GetIncomingParam()
  local owid = param and param.owid
  JumpToMultiplayer()
  self:ShowMiniWorksMapDetailByMapID(owid or 0)
  standReportEvent("9912", "BACKFLOW", "Gotosee", "view")
  GetInst("UIManager"):Close(self.define.uiName)
end

function OpenMapRoomDetailCtrl:ShowMiniWorksMapDetailByMapID(owid)
  local function RespShowMiniWorksMapDetailByMapID(maps)
    Log("RespShowMiniWorksMapDetailByMapID:")
    
    if maps and 0 < #maps then
      Log("ByMapID: 111")
      local map = maps[1]
      if IsRoomFrameShown() then
        if map.open == 2 then
          ShowGameTips("\233\157\158\229\184\184\230\138\177\230\173\137\239\188\140\229\189\147\229\137\141\229\156\176\229\155\190\230\154\130\230\151\182\230\151\160\230\179\149\229\177\149\231\164\186\239\188\140\230\141\162\228\184\170\229\156\176\229\155\190\231\156\139\231\156\139\229\144\167\227\128\130")
        else
          ShowMiniWorksMapDetail(map, nil, nil, {standby1 = 4})
        end
      else
        ShowMiniWorksMapDetail(map, nil, nil, {standby1 = 4})
      end
    else
      ShowGameTips("\233\157\158\229\184\184\230\138\177\230\173\137\239\188\140\229\189\147\229\137\141\229\156\176\229\155\190\230\154\130\230\151\182\230\151\160\230\179\149\229\177\149\231\164\186\239\188\140\230\141\162\228\184\170\229\156\176\229\155\190\231\156\139\231\156\139\229\144\167\227\128\130")
    end
  end
  
  Log("ShowMiniWorksMapDetailByMapID")
  if owid then
    Log("ShowMiniWorksMapDetailByMapID: owid = " .. owid)
    ReqMapInfo({owid}, RespShowMiniWorksMapDetailByMapID)
  end
end
