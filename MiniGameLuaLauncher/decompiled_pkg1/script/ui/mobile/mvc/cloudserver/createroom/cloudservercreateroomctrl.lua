local CloudServerCreateRoomCtrl = Class("CloudServerCreateRoomCtrl", ClassList.UIBaseCtrl)

function CloudServerCreateRoomCtrl:Create(param)
  return ClassList.CloudServerCreateRoomCtrl.new(param)
end

function CloudServerCreateRoomCtrl:Init(param)
  self.define.Infos = GetInst("MapKindMgr"):GetMapKinds(3, 3)
  self.define.t_SurviveDescText = {
    106,
    107,
    108,
    109,
    110
  }
  self.define.t_CreateDescText = {
    111,
    112,
    113,
    114,
    115
  }
  self.define.markSpecialWorld = {notRecommend = 3}
end

function CloudServerCreateRoomCtrl:Start()
end

function CloudServerCreateRoomCtrl:Refresh()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("CloudServerCreateRoom"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  local myArchiveNum = AccountManager:getMyWorldList():getNumWorld()
  local myWorldList = {}
  local mapIndexList = {}
  for index = 1, myArchiveNum do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(index - 1)
    if worldInfo and not IsNewbieWorld(worldInfo.worldid) and worldInfo.worldtype ~= 2 and worldInfo.worldtype ~= 9 then
      table.insert(myWorldList, worldInfo)
      table.insert(mapIndexList, index)
    end
  end
  self.model:SetByKey("MyWorldList", myWorldList)
  self.model:SetByKey("MapIndexList", mapIndexList)
  local worldInfo = myWorldList[self.model:GetByKey("MapIndex")]
  self.view:InitView()
  self.view:UpdateMainTabBtn(self.model:GetByKey("TabType"))
  local oldRoomName, oldRoomDesc = self.view:UpdateMapSet(self.model:GetByKey("MapIndex"), worldInfo)
  self.model:SetByKey("OldRoomName", oldRoomName or "")
  self.model:SetByKey("OldRoomDesc", oldRoomDesc or "")
  if #myWorldList == 0 then
    return
  end
  if worldInfo then
    local labels = GetMapLabel(worldInfo)
    self.view:UpdateMainTabBtn(labels)
  end
  self.view:UpdateAllowSet("AllowFriends", self.model:GetByKey("AllowFriends"))
  self.view:UpdateAllowSet("AllowWhiteList", self.model:GetByKey("AllowWhiteList"))
  local info = self.model:GetIncomingParam()
  if info.roomids then
    self.view:SetTitleName(GetS(9809))
  else
    self.view:SetTitleName(GetS(9537))
  end
end

function CloudServerCreateRoomCtrl:Reset()
  print("CloudServerCreateRoomCtrl:Reset()")
  local param = {}
  GetInst("UIManager"):Open("CloudServerLobby", param)
  self.model:SetByKey("MapIndex", 1)
end

function CloudServerCreateRoomCtrl:MainTabTemplateBtn_OnClick()
  if this:GetClientID() == self.model:GetByKey("TabType") then
    return
  end
  self.model:SetByKey("TabType", this:GetClientID())
  self.model:SetByKey("MapIndex", 1)
  self.view:UpdateMainTabBtn(self.model:GetByKey("TabType"))
  local myWorldList = self.model:GetByKey("MyWorldList")
  local worldInfo = myWorldList[self.model:GetByKey("MapIndex")]
  local oldRoomName, oldRoomDesc = self.view:UpdateMapSet(self.model:GetByKey("MapIndex"), worldInfo)
  self.model:SetByKey("OldRoomName", oldRoomName or "")
  self.model:SetByKey("OldRoomDesc", oldRoomDesc or "")
end

function CloudServerCreateRoomCtrl:RoomMapTemplateBtn_OnClick()
  local clientID = this:GetClientID() + 1
  if clientID == self.model:GetByKey("MapIndex") then
    return
  end
  local myWorldList = self.model:GetByKey("MyWorldList")
  local worldInfo = myWorldList[clientID]
  if worldInfo then
    local mapid = worldInfo.worldid
    if worldInfo.fromowid and worldInfo.fromowid ~= 0 then
      mapid = worldInfo.fromowid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(mapid)
    if mapIsBreakLaw == 1 or mapIsBreakLaw == 2 then
      ShowGameTips(GetS(9807))
      return
    end
    local forbidden = 1
    if ns_version and ns_version.templated and ns_version.templated.forbidden then
      forbidden = ns_version.templated.forbidden
    end
    local templeteType = worldInfo.TempType
    if 0 < templeteType and forbidden == 1 then
      ShowGameTips(GetS(9808))
      return
    end
    local labels = GetMapLabel(worldInfo)
    self.view:UpdateMainTabBtn(labels)
  end
  self.model:SetByKey("MapIndex", clientID)
  local oldRoomName, oldRoomDesc = self.view:UpdateMapSet(self.model:GetByKey("MapIndex"), worldInfo)
  self.model:SetByKey("OldRoomName", oldRoomName or "")
  self.model:SetByKey("OldRoomDesc", oldRoomDesc or "")
end

function CloudServerCreateRoomCtrl:respCheckPassportInfo(ret, roomid, roomids, worldInfo)
  if ret == 0 then
    local loadmodflags = LuaInterface:band(LMF_Default, LuaInterface:bnot(LMF_ParseComponents))
    ModMgr:loadWorldMods(worldInfo.worldid, loadmodflags)
    for i = 0, ModMgr:getMapModCount() - 1 do
      local moddesc = ModMgr:getMapModDescByIndex(i)
      if moddesc.modtype == 1 then
        self.model:SetByKey("OpeningRoomMatModUuid", moddesc.uuid)
      end
    end
    ModMgr:unLoadCurMods(worldInfo.worldid, false)
    local passwordEdit = getglobal("CloudServerCreateRoomSetPasswordEdit")
    local password = passwordEdit:GetText()
    if passwordEdit.IsCoderEditMethod and passwordEdit:IsCoderEditMethod() then
      password = passwordEdit:GetPassWord()
    end
    local roomname = self.view:GetRoomNameText()
    local roomdesc = self.view:GetRoomDescText()
    local info = self.model:GetIncomingParam()
    local extradata = {
      btnName = info.btnName,
      btnIndex = info.btnIndex,
      createtype = info.createtype
    }
    print("respCheckPassportInfo", extradata)
    local mapIndex = self.model:GetByKey("MapIndexList")[self.model:GetByKey("MapIndex")]
    GetInst("UIManager"):GetCtrl("CloudServerLobby"):uploadRentMap(mapIndex, roomid, self.model:GetByKey("AllowFriends"), self.model:GetByKey("AllowWhiteList"), password, roomname, roomdesc, self.model:GetByKey("OpeningRoomMatModUuid"), extradata, roomids)
    GetInst("UIManager"):Close(self.define.uiName)
  elseif ret == 1 then
    ShowGameTips(GetS(21604), 3)
  else
    ShowGameTipsWithoutFilter(GetS(3893), 3)
  end
end

function CloudServerCreateRoomCtrl:CreateRoom(worldInfo, roomid, roomids)
  local function checkPassPortCallBack(ret)
    self:respCheckPassportInfo(ret, roomid, roomids, worldInfo)
  end
  
  threadpool:work(function()
    CheckPassPortInfo(worldInfo, checkPassPortCallBack)
  end)
end

function CloudServerCreateRoomCtrl:CloudServerCreateRoomInfoSetStartBtn_OnClick()
  local passwordEdit = getglobal("CloudServerCreateRoomSetPasswordEdit")
  local password = passwordEdit:GetText()
  if passwordEdit.IsCoderEditMethod and passwordEdit:IsCoderEditMethod() then
    password = passwordEdit:GetPassWord()
  end
  local roomname = self.view:GetRoomNameText()
  local roomdesc = self.view:GetRoomDescText()
  if CheckFilterString(roomname .. roomdesc, false) then
    return ShowGameTips(GetS(121), 3)
  end
  setCurInRoomName(roomname)
  local myWorldList = self.model:GetByKey("MyWorldList")
  local worldInfo = myWorldList[self.model:GetByKey("MapIndex")]
  local isDown = IsDownloadMap(worldInfo)
  if not CheckMapOpenOnline(worldInfo.worldid, worldInfo.open, isDown, worldInfo.worldid) then
    return
  end
  local oldRoomName = self.model:GetByKey("OldRoomName")
  local oldRoomDesc = self.model:GetByKey("OldRoomDesc")
  if roomname ~= oldRoomName or roomdesc ~= oldRoomDesc then
    ShowGameTips(GetS(9790))
  end
  
  local function createRoom(worldInfo, roomid, roomids)
    self:CreateRoom(worldInfo, roomid, roomids)
  end
  
  local info = self.model:GetIncomingParam()
  if worldInfo and info then
    if worldInfo.OpenSvr and worldInfo.OpenSvr == self.define.markSpecialWorld.notRecommend then
      MessageBox(31, GetS(10660), function(btn)
        if btn == "right" then
          createRoom(worldInfo, info.roomid, info.roomids)
        end
      end)
    else
      createRoom(worldInfo, info.roomid, info.roomids)
    end
  end
end

function CloudServerCreateRoomCtrl:CreateRoomSetFriendAllowOnClick()
  local state = self.model:GetByKey("AllowFriends")
  self.view:UpdateAllowSet("AllowFriends", not state)
  self.model:SetByKey("AllowFriends", not state)
end

function CloudServerCreateRoomCtrl:CreateRoomSetWhiteListAllowOnClick()
  local state = self.model:GetByKey("AllowWhiteList")
  self.view:UpdateAllowSet("AllowWhiteList", not state)
  self.model:SetByKey("AllowWhiteList", not state)
end

function CloudServerCreateRoomCtrl:CloudServerCreateRoomSetPasswordCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("CloudServerCreateRoomSetPasswordEdit"), getglobal("CloudServerCreateRoomSetPasswordCoderBtn"))
end

function CloudServerCreateRoomCtrl:CloudServerCreateRoomSetPasswordCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("CloudServerCreateRoomSetPasswordEdit"), getglobal("CloudServerCreateRoomSetPasswordCoderBtn"))
end

function CloudServerCreateRoomCtrl:UpdateCellInfo(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "CloudServerCreateRoomMapBoxBtn" .. uiidx, "CloudServerCreateRoomMapTemplate", "CloudServerCreateRoomMapBox")
  else
    cell:Show()
  end
  local index = idx + 1
  local myWorldList = self.model:GetByKey("MyWorldList")
  local worldInfo = myWorldList[index]
  self.view:UpdateOneMap(index, cell, worldInfo)
  return cell
end

function CloudServerCreateRoomCtrl:GetCellCount()
  local myWorldList = self.model:GetByKey("MyWorldList")
  return #myWorldList
end

function CloudServerCreateRoomCtrl:GetCellSize()
  return 0, 0, 460, 110
end

function CloudServerCreateRoomCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end
