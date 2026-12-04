local CSVersionUpgradeCtrl = Class("CSVersionUpgradeCtrl", ClassList.UIBaseCtrl)

function CSVersionUpgradeCtrl:Create(param)
  return ClassList.CSVersionUpgradeCtrl.new(param)
end

function CSVersionUpgradeCtrl:Init(param)
end

function CSVersionUpgradeCtrl:Start()
end

function CSVersionUpgradeCtrl:Refresh()
  local params = self.model:GetIncomingParam()
  self.view:InitListViewFrame(params.rooms)
  self.view:UpdateVersionText(params.csmaxver)
end

function CSVersionUpgradeCtrl:Reset()
  self.model:SetByKey("SelectedRoom", {})
end

function CSVersionUpgradeCtrl:VersionUpgradeAllBtn_OnClick()
  local params = self.model:GetIncomingParam()
  local selectRoomList = self.model:GetByKey("SelectedRoom")
  for i, v in ipairs(params.rooms) do
    local _, roomid = getRoomUinAndRoomID(v.key)
    print(roomid, i, v)
    if v.state == 0 and (v.op_stat == nil or v.op_stat == 0) then
      selectRoomList[roomid] = true
    else
      selectRoomList[roomid] = false
    end
    local cellIndex = i - 1
    local partCell = self.view:GetPartCellAtIndex(cellIndex)
    if partCell then
      local partCellName = partCell:GetName()
      self.view:UpdateRoomSelectTick_UI(selectRoomList[roomid], partCellName)
    end
  end
end

function CSVersionUpgradeCtrl:VersionUpgradeSureBtn_OnClick()
  local contentstr = GetS(9733)
  local params = self.model:GetIncomingParam()
  if CompareRoomVersion(params.csmaxver, GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()), 2) > 0 then
    contentstr = contentstr .. "\n" .. GetS(9734)
  end
  local key = ""
  local selectRoomList = self.model:GetByKey("SelectedRoom")
  for k, v in pairs(selectRoomList) do
    if v then
      if key == "" then
        key = key .. k
      else
        key = key .. "," .. k
      end
    end
  end
  if key == "" then
    ShowGameTips(GetS(9772))
    return
  end
  
  local function callback(data, btn)
    if btn == "right" then
      local rent_server = GetRentServerByCountryCode()
      if rent_server then
        local function callback1(ret, userdata)
          self:RespVersionUpgrade(ret, userdata)
        end
        
        local url = rent_server .. "/miniw/rent_server?act=update_ver&list=" .. key .. "&" .. http_getS1Map()
        ns_http.func.rpc(url, callback1, {list = key}, nil, true)
      end
    end
  end
  
  SetLongMsgboxFrame({
    title = GetS(9729),
    content = contentstr,
    leftname = GetS(4838),
    rightname = GetS(4059)
  }, callback, nil)
end

function CSVersionUpgradeCtrl:RespVersionUpgrade(ret, userdata)
  if ret and ret.ret == 0 then
    local function messagebox_callback(btn, roomlist)
      if btn == "right" then
        if roomlist then
          for _, v in ipairs(roomlist) do
            local rent_server = GetRentServerByCountryCode()
            
            if rent_server then
              local url = rent_server .. "/miniw/rent_server?act=setting_room&op=info&room_id=" .. v .. "&stat=1&start=1" .. "&" .. http_getS1Map()
              
              local function callback_(result)
                if result and result.ret == 0 then
                  local key = ""
                  if result.room_id then
                    key = AccountManager:getUin() .. "_" .. result.room_id
                  end
                  ShowGameTipsWithoutFilter(GetS(9762, key))
                  if GetInst("UIManager"):GetCtrl("CloudServerLobby") then
                    GetInst("UIManager"):GetCtrl("CloudServerLobby"):ShowCloudServer()
                  end
                end
              end
              
              ns_http.func.rpc(url, callback_, nil, nil, true)
            end
          end
        end
      elseif GetInst("UIManager"):GetCtrl("CloudServerLobby") then
        GetInst("UIManager"):GetCtrl("CloudServerLobby"):ShowCloudServer()
      end
    end
    
    local roomlist = ret.room_list
    if roomlist then
      local myuin = AccountManager:getUin()
      local str = ""
      if #roomlist <= 5 then
        for _, v in ipairs(roomlist) do
          str = str .. string.format("(%d_%d)", myuin, v)
        end
      end
      local tips = GetS(9761, str)
      GetInst("UIManager"):Close("CSVersionUpgrade")
      MessageBox(31, tips, messagebox_callback, roomlist)
    end
  else
    GetInst("UIManager"):Close("CSVersionUpgrade")
    ns_error_msg.show(ret, 3)
  end
end

function CSVersionUpgradeCtrl:OnSelectClicked(parent)
  local parentname = parent:GetName()
  local index = parent:GetClientID() + 1
  local roomid = parent:GetClientUserData(2)
  local selectRoomList = self.model:GetByKey("SelectedRoom")
  if selectRoomList[roomid] ~= nil and selectRoomList[roomid] then
    selectRoomList[roomid] = false
  elseif not (selectRoomList[roomid] == nil or selectRoomList[roomid]) or selectRoomList[roomid] == nil then
    local stat = parent:GetClientUserData(0)
    local op_stat = parent:GetClientUserData(1)
    if 0 < op_stat then
      return ShowGameTips(GetS(9749))
    end
    if stat == 1 then
      return ShowGameTips(GetS(9592))
    end
    if GetInst("UIManager"):GetCtrl("CloudServerManagement") then
      stat = GetInst("UIManager"):GetCtrl("CloudServerManagement"):GetCloudServerStat()
    end
    if stat == 2 then
      return ShowGameTips(GetS(9749))
    end
    selectRoomList[roomid] = true
  end
  self.model:SetByKey("SelectedRoom", selectRoomList)
  self.view:UpdateRoomSelectTick_UI(selectRoomList[roomid], parentname)
end

function CSVersionUpgradeCtrl:CSRoomSelectClicked()
  local parentname = this:GetParent()
  local parent = getglobal(parentname)
  self:OnSelectClicked(parent)
end

function CSVersionUpgradeCtrl:CSRoomBtnClicked()
  self:OnSelectClicked(this)
end

function CSVersionUpgradeCtrl:HelpBtnClicked()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(9758),
    textContent = GetS(9759)
  })
end

function CSVersionUpgradeCtrl:CSVersionUpgradeBox_tableCellAtIndex(tableView, index)
  local params = self.model:GetIncomingParam() or {}
  local data = (params.rooms or {})[index + 1] or {}
  local _, roomid = getRoomUinAndRoomID(data.key)
  local selectRoomList = self.model:GetByKey("SelectedRoom")
  return self.view:UpdatePartCell_UI(index, data, selectRoomList[roomid or ""])
end

function CSVersionUpgradeCtrl:CSVersionUpgradeBox_numberOfCellsInTableView(tableView)
  local params = self.model:GetIncomingParam() or {}
  return #(params.rooms or {})
end

function CSVersionUpgradeCtrl:CSVersionUpgradeBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 2)
  return 10 + colidx * 472, 5, 457, 135
end

function CSVersionUpgradeCtrl:CSVersionUpgradeBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
