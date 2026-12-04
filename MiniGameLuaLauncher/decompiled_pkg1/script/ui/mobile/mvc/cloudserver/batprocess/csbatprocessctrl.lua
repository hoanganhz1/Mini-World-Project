local CSBatProcessCtrl = Class("CSBatProcessCtrl", ClassList.UIBaseCtrl)

function CSBatProcessCtrl:Create(param)
  return ClassList.CSBatProcessCtrl.new(param)
end

function CSBatProcessCtrl:Init(param)
  self.define.FilterBtnsConfig = {
    [2] = {
      {
        "Filter1",
        "Filter2",
        "Filter3",
        "Filter4"
      },
      {
        GetS(9817),
        GetS(9818),
        GetS(9819),
        GetS(9820)
      },
      {
        "open",
        "close",
        "reset",
        "update"
      }
    },
    [3] = {
      {"Filter1"},
      {
        GetS(9821)
      },
      {"upload"}
    }
  }
  self.define.FilterBtns = self.define.FilterBtnsConfig[2]
  self.define.FilterBtnsCount = 4
  self.define.roomInfoType = {
    Name = 1,
    Desc = 2,
    Password = 3,
    FriendPermit = 4,
    WhitelistPermit = 5,
    RoomState = 6,
    Maintain = 7,
    Notice = 8
  }
  self.define.roomInfoStr = {
    [1] = "room_name",
    [2] = "room_memo",
    [3] = "password",
    [4] = "auth_friend",
    [5] = "auth_white_list",
    [6] = "stat",
    [7] = "maintain",
    [8] = "notice"
  }
end

function CSBatProcessCtrl:Start()
end

function CSBatProcessCtrl:Refresh()
  local params = self.model:GetIncomingParam()
  self.view:InitListViewFrame(params.rooms)
  self.view:UpdateLeftText(params.total, params.open, params.close, params.expire)
  self.view:UpdateRightText(0)
  self.view:SetAllPickStr(GetS(3798))
  self.model:SetByKey("allPick", false)
  self.define.FilterBtns = self.define.FilterBtnsConfig[params.type]
  self.model:SetByKey("currFilterIndex", 0)
  self.view:InitCloudServerFilter(0)
end

function CSBatProcessCtrl:Reset()
  self.model:SetByKey("SelectedRoom", {})
  self.view:UpdateRightText(0)
  self.model:SetByKey("allPick", false)
  self.view:SetAllPickStr(GetS(3798))
end

function CSBatProcessCtrl:AllBtn_OnClick()
  local allPick = self.model:GetByKey("allPick")
  if allPick then
    self:Reset()
    local params = self.model:GetIncomingParam()
    for i, v in ipairs(params.rooms) do
      local cellIndex = i - 1
      local partCell = self.view:GetPartCellAtIndex(cellIndex)
      if partCell then
        local partCellName = partCell:GetName()
        self.view:UpdateRoomSelectTick_UI(nil, partCellName)
      end
    end
  else
    local params = self.model:GetIncomingParam()
    local selectRoomList = self.model:GetByKey("SelectedRoom")
    local count = 0
    for i, v in ipairs(params.rooms) do
      local _, roomid = getRoomUinAndRoomID(v.key)
      selectRoomList[roomid] = i
      local cellIndex = i - 1
      local partCell = self.view:GetPartCellAtIndex(cellIndex)
      if partCell then
        local partCellName = partCell:GetName()
        self.view:UpdateRoomSelectTick_UI(selectRoomList[roomid], partCellName)
      end
      count = count + 1
    end
    self.view:UpdateRightText(count)
    self.model:SetByKey("allPick", true)
    self.view:SetAllPickStr(GetS(9843))
  end
end

function CSBatProcessCtrl:batStartServer(room_list, callback)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=set_multi_room&stat=1&room_list=" .. room_list .. "&" .. http_getS1Map()
    
    local function callback_(ret, userdata)
      if callback then
        callback(ret, userdata)
      end
      getglobal("LoadLoopFrame2"):Hide()
    end
    
    ns_http.func.rpc(url, callback_, {room_list = room_list}, nil, true)
    getglobal("LoadLoopFrame2"):Show()
  end
end

function CSBatProcessCtrl:SureBtn_OnClick()
  local selectRoomList = self.model:GetByKey("SelectedRoom")
  local ret = false
  for roomid, index in pairs(selectRoomList) do
    if index then
      ret = true
      break
    end
  end
  if not ret then
    ShowGameTips(GetS(9822))
  end
  local params = self.model:GetIncomingParam()
  local rooms = params.rooms
  local op = self.view:GetCSBatOp(self.model:GetByKey("currFilterIndex"))
  if op == "open" then
    local key = ""
    for roomid, index in pairs(selectRoomList) do
      if index then
        local room = rooms[index]
        if room.state == 0 and room.wid and 0 < room.wid then
          if key == "" then
            key = key .. roomid
          else
            key = key .. "," .. roomid
          end
        end
      end
    end
    if key == "" then
      ShowGameTips(GetS(9823))
    else
      local function callback(ret, userdata)
        self:RespStat1(ret, userdata)
      end
      
      self:batStartServer(key, callback)
    end
  elseif op == "close" then
    local key = ""
    local count = 0
    for roomid, index in pairs(selectRoomList) do
      if index then
        local room = rooms[index]
        if room.state == 1 and room.wid and 0 < room.wid then
          if key == "" then
            key = key .. roomid
          else
            key = key .. "," .. roomid
          end
          count = count + 1
        end
      end
    end
    if key == "" then
      ShowGameTips(GetS(9824))
    else
      local text = GetS(9825, count)
      MessageBox(5, text, function(btn)
        if btn == "left" then
          local rent_server = GetRentServerByCountryCode()
          if rent_server then
            local function callback(ret, userdata)
              getglobal("LoadLoopFrame2"):Hide()
              
              self:RespStat0(ret, userdata)
            end
            
            local url = rent_server .. "/miniw/rent_server?act=set_multi_room&stat=0&room_list=" .. key .. "&" .. http_getS1Map()
            ns_http.func.rpc(url, callback, {room_list = key}, nil, true)
            getglobal("LoadLoopFrame2"):Show()
          end
        end
      end)
    end
  elseif op == "reset" then
    local key = ""
    local count = 0
    for roomid, index in pairs(selectRoomList) do
      if index then
        if key == "" then
          key = key .. roomid
        else
          key = key .. "," .. roomid
        end
        count = count + 1
      end
    end
    if key == "" then
      ShowGameTips(GetS(9826))
    else
      local text = GetS(9827, count)
      MessageBox(5, text, function(btn)
        if btn == "left" then
          local rent_server = GetRentServerByCountryCode()
          if rent_server then
            local function callback(ret, userdata)
              getglobal("LoadLoopFrame2"):Hide()
              
              self:RespReset(ret, userdata)
            end
            
            local url = rent_server .. "/miniw/rent_server?act=clean_multi_room&room_list=" .. key .. "&" .. http_getS1Map()
            ns_http.func.rpc(url, callback, {room_list = key}, nil, true)
            getglobal("LoadLoopFrame2"):Show()
          end
        end
      end)
    end
  elseif op == "upload" then
    local roomids = {}
    for roomid, index in pairs(selectRoomList) do
      if index then
        local room = rooms[index]
        if room.wid == nil or room.wid == 0 then
          table.insert(roomids, roomid)
        end
      end
    end
    if #roomids == 0 then
      ShowGameTips(GetS(9828))
    else
      local param = {roomids = roomids}
      GetInst("UIManager"):Open("CloudServerCreateRoom", param)
      setCurInRoomName("")
    end
  elseif op == "update" then
    local key = ""
    local count = 0
    for roomid, index in pairs(selectRoomList) do
      if index then
        local room = rooms[index]
        if room.wid and 0 < room.wid and 0 > CompareRoomVersion(room.ver, room.curmax_version, 2) then
          if key == "" then
            key = key .. roomid
          else
            key = key .. "," .. roomid
          end
          count = count + 1
        end
      end
    end
    if key == "" then
      ShowGameTips(GetS(9829))
    else
      local function callback(data, btn)
        if btn == "right" then
          local rent_server = GetRentServerByCountryCode()
          
          if rent_server then
            local function callback1(ret, userdata)
              getglobal("LoadLoopFrame2"):Hide()
              
              self:RespUpdate(ret, userdata)
            end
            
            local url = rent_server .. "/miniw/rent_server?act=multi_update_ver&list=" .. key .. "&" .. http_getS1Map()
            ns_http.func.rpc(url, callback1, {list = key}, nil, true)
            getglobal("LoadLoopFrame2"):Show()
          end
        end
      end
      
      local contentstr = GetS(9839, count, params.csmaxver)
      contentstr = contentstr .. "\n" .. GetS(9840)
      SetLongMsgboxFrame({
        title = GetS(9729),
        content = contentstr,
        leftname = GetS(4838),
        rightname = GetS(9838)
      }, callback, nil)
    end
  else
    ShowGameTips(GetS(9830))
  end
end

function CSBatProcessCtrl:OnSelectClicked(parent)
  local parentname = parent:GetName()
  local index = parent:GetClientID() + 1
  local roomid = parent:GetClientUserData(2)
  local num = 0
  local selectRoomList = self.model:GetByKey("SelectedRoom")
  if selectRoomList[roomid] then
    selectRoomList[roomid] = nil
    num = self.view:AddRightText(-1)
  elseif not selectRoomList[roomid] then
    selectRoomList[roomid] = index
    num = self.view:AddRightText(1)
  end
  self.model:SetByKey("SelectedRoom", selectRoomList)
  self.view:UpdateRoomSelectTick_UI(selectRoomList[roomid], parentname)
  local params = self.model:GetIncomingParam()
  if #params.rooms == num then
    self.model:SetByKey("allPick", true)
    self.view:SetAllPickStr(GetS(9843))
  else
    self.model:SetByKey("allPick", false)
    self.view:SetAllPickStr(GetS(3798))
  end
end

function CSBatProcessCtrl:CSRoomSelectClicked()
  local parentname = this:GetParent()
  local parent = getglobal(parentname)
  self:OnSelectClicked(parent)
end

function CSBatProcessCtrl:CSRoomBtnClicked()
  self:OnSelectClicked(this)
end

function CSBatProcessCtrl:HelpBtnClicked()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(9758),
    textContent = GetS(9759)
  })
end

function CSBatProcessCtrl:CloseBtnClicked()
  if self.model:GetIncomingParam().onClose then
    self.model:GetIncomingParam().onClose()
  end
  GetInst("UIManager"):Close("CSBatProcess")
end

function CSBatProcessCtrl:CSBatProcessBox_tableCellAtIndex(tableView, index)
  local params = self.model:GetIncomingParam() or {}
  local data = (params.rooms or {})[index + 1] or {}
  local _, roomid = getRoomUinAndRoomID(data.key)
  local selectRoomList = self.model:GetByKey("SelectedRoom")
  return self.view:UpdatePartCell_UI(index, data, selectRoomList[roomid or ""])
end

function CSBatProcessCtrl:CSBatProcessBox_numberOfCellsInTableView(tableView)
  local params = self.model:GetIncomingParam() or {}
  return #(params.rooms or {})
end

function CSBatProcessCtrl:CSBatProcessBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 2)
  return 10 + colidx * 472, 5, 457, 135
end

function CSBatProcessCtrl:CSBatProcessBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function CSBatProcessCtrl:Filter_OnClick()
  local show = self.model:GetByKey("showFilterBtns")
  show = not show
  self.view:ShowFilterBtns(show)
  self.model:SetByKey("showFilterBtns", show)
end

function CSBatProcessCtrl:FilterCloseBtn_OnClick()
  local show = self.model:GetByKey("showFilterBtns")
  if show == true then
    self.view:ShowFilterBtns(false)
    self.model:SetByKey("showFilterBtns", false)
  end
end

function CSBatProcessCtrl:FilterBtn_OnClick()
  local tabindex = this:GetClientID()
  if tabindex == self.model:GetByKey("currFilterIndex") then
    return
  end
  self.model:SetByKey("currFilterIndex", tabindex)
  self.view:OnClickFilter(tabindex)
  self:FilterCloseBtn_OnClick()
end

function CSBatProcessCtrl:FlashBtn_Onclick()
  if self.define.fastClick then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  GetInst("UIManager"):GetCtrl("CloudServerLobby"):ReqCloudServerRoom(1, 0, true)
  self.define.fastClick = true
  threadpool:wait(2)
  self.define.fastClick = false
end

function CSBatProcessCtrl:RespStat1(ret, userdata)
  if type(ret) ~= "table" or ret.ret == 1 then
    self:checkBatProgress(userdata, "multi_set_rent_progress")
    return
  end
  local success, failed = 0, 0
  for i, data in pairs(ret) do
    if data.ret == 0 then
      success = success + 1
    else
      failed = failed + 1
    end
  end
  print("CSBatProcessCtrl:RespStat1 success:" .. success .. " failed:" .. failed)
  if 0 < success then
    ShowGameTips(GetS(9831))
    GetInst("UIManager"):GetCtrl("CloudServerLobby"):ReqCloudServerRoom(1, 0, true)
  end
end

function CSBatProcessCtrl:RespStat0(ret, userdata)
  if type(ret) ~= "table" or ret.ret == 1 then
    self:checkBatProgress(userdata, "multi_set_rent_progress")
    return
  end
  local success, failed = 0, 0
  for i, data in pairs(ret) do
    if data.ret == 0 then
      success = success + 1
    else
      failed = failed + 1
    end
  end
  print("CSBatProcessCtrl:RespStat0 success:" .. success .. " failed:" .. failed)
  if 0 < success then
    ShowGameTips(GetS(9832))
    GetInst("UIManager"):GetCtrl("CloudServerLobby"):ReqCloudServerRoom(1, 0, true)
  end
end

function CSBatProcessCtrl:RespReset(ret, userdata)
  if type(ret) ~= "table" or ret.ret == 1 then
    self:checkBatProgress(userdata, "multi_clean_rent_progress")
    return
  end
  local success, failed = 0, 0
  for i, data in pairs(ret) do
    if data.ret == 0 then
      success = success + 1
    else
      failed = failed + 1
    end
  end
  print("CSBatProcessCtrl:RespReset ret:", ret)
  print("CSBatProcessCtrl:RespReset success:" .. success .. " failed:" .. failed)
  if 0 < success then
    ShowGameTips(GetS(9833))
    GetInst("UIManager"):GetCtrl("CloudServerLobby"):ReqCloudServerRoom(1, 0, true)
  end
end

function CSBatProcessCtrl:RespUpdate(ret, userdata)
  if type(ret) ~= "table" or ret.ret == 1 then
    self:checkBatProgress(userdata, "multi_update_ver_rent_progress")
    return
  end
  local success, failed = 0, 0
  for i, data in pairs(ret) do
    if data.ret == 0 then
      success = success + 1
    else
      failed = failed + 1
    end
  end
  print("CSBatProcessCtrl:RespUpdate ret:", ret)
  print("CSBatProcessCtrl:RespUpdate success:" .. success .. " failed:" .. failed)
  if 0 < success then
    ShowGameTips(GetS(9834))
    GetInst("UIManager"):GetCtrl("CloudServerLobby"):ReqCloudServerRoom(1, 0, true)
  end
end

function CSBatProcessCtrl:checkBatProgress(userdata_, action)
  getglobal("LoadLoopFrame2"):Show()
  threadpool:work(function()
    local success = false
    local cur = 0
    local max = 10000
    while cur < max do
      threadpool:wait(1)
      local rent_server = GetRentServerByCountryCode()
      if rent_server then
        local url = rent_server .. "/miniw/rent_server?act=" .. action .. "&" .. http_getS1Map()
        
        local function call_back_(ret)
          print("checkBatProgress ret:", ret)
          if not ret then
            return
          end
          if ret.ret == 0 and ret.msg == "finished" then
            max = cur
            if success == false then
              success = true
              GetInst("UIManager"):GetCtrl("CloudServerLobby"):ReqCloudServerRoom(1, 0, true)
            end
            return
          elseif ret.ret == 0 and ret.progress then
            cur = ret.progress.cur
            max = ret.progress.max
          else
            max = cur
            return
          end
        end
        
        ns_http.func.rpc(url, call_back_, nil, nil, true)
      else
        break
      end
    end
    getglobal("LoadLoopFrame2"):Hide()
  end)
end

function CSBatProcessCtrl:RoomMapAppealBtn_OnClick()
end
