local WorkSpaceInterface = Class("WorkSpaceInterface")
local instance

function WorkSpaceInterface:GetInst()
  if instance == nil then
    instance = ClassList.WorkSpaceInterface.instance()
  end
  return instance
end

WORKSPACE_ENTRY_TYPE = {
  NO = 1,
  DETAIL_SELF = 2,
  DETAIL_WANT_JOIN = 3,
  DETAIL_VISITOR = 4,
  LOBBY = 5
}
WORKSPACE_DIALOGS_TYPE = {
  CONFIRM_JOIN = 1,
  CONFIRM_LEAVE = 2,
  CONFIRM_DELETE_MEMBER = 3,
  CONFIRM_CREATE = 4
}

function WorkSpaceInterface:Init()
  self.data = {}
  self.data.openList = {}
  self.data.curViewType = 1
  self.data.cellRecode = {}
  self.data.rememberList = {}
  self.DataMG = GetInst("WorkSpaceDataManager")
end

function WorkSpaceInterface:GetMyViewType()
  return self.data.curViewType
end

function WorkSpaceInterface:ShowWorkSpace_ex(viewType, workSpaceId)
  self.data.rememberList = {}
  self:ShowWorkSpace(viewType, workSpaceId)
end

function WorkSpaceInterface:ShowWorkSpace(viewType, workSpaceId)
  local selfId = self.DataMG:GetMyWorkSpaceID()
  workSpaceId = workSpaceId or selfId
  self:CloseWorkSpace()
  self:OpenMainPage(viewType, workSpaceId)
end

function WorkSpaceInterface:CloseWorkSpace()
  self:CloseOpenList(true)
end

function WorkSpaceInterface:OpenMainPage(viewType, workSpaceId)
  self.data.curViewType = viewType
  if viewType == 2 and not getglobal("PlayerExhibitionCenter"):IsShown() then
    print("\228\184\170\228\186\186\228\184\173\229\191\131\229\183\178\231\187\143\229\133\179\233\151\173\228\186\134")
    return
  end
  local nEntryType = self:calEntryType(workSpaceId)
  local param = {}
  param.nEntryType = nEntryType
  param.viewType = viewType
  param.workSpaceId = workSpaceId
  if nEntryType == WORKSPACE_ENTRY_TYPE.DETAIL_SELF then
    param.operations = self.DataMG:GetOperationsByJob()
  end
  if nEntryType == WORKSPACE_ENTRY_TYPE.DETAIL_SELF or nEntryType == WORKSPACE_ENTRY_TYPE.DETAIL_WANT_JOIN or nEntryType == WORKSPACE_ENTRY_TYPE.DETAIL_VISITOR then
    self:AppendOpenList("WorkSpaceDetail", param)
  else
    if nEntryType == WORKSPACE_ENTRY_TYPE.LOBBY then
      self:AppendOpenList("WorkSpaceLobby", param)
    else
    end
  end
end

function WorkSpaceInterface:ShowWorkSpaceLobby()
  local workSpaceId = self.DataMG:GetMyWorkSpaceID()
  local nEntryType = self:calEntryType(workSpaceId)
  local param = {}
  param.viewType = 2
  param.nEntryType = nEntryType
  self:AppendOpenList("WorkSpaceLobby", param)
end

function WorkSpaceInterface:OpenSearchLobby(param)
  self:AppendOpenList("WorkSpaceSearchLobby", param)
end

function WorkSpaceInterface:calEntryType(workSpaceId)
  local selfId = self.DataMG:GetMyWorkSpaceID()
  workSpaceId = workSpaceId or selfId
  if selfId == 0 then
    if workSpaceId == 0 then
      return WORKSPACE_ENTRY_TYPE.LOBBY
    else
      return WORKSPACE_ENTRY_TYPE.DETAIL_WANT_JOIN
    end
  elseif selfId == workSpaceId then
    return WORKSPACE_ENTRY_TYPE.DETAIL_SELF
  else
    return WORKSPACE_ENTRY_TYPE.DETAIL_VISITOR
  end
end

function WorkSpaceInterface:CloseOpenList(allClose)
  local openList = self.data.openList
  if not allClose then
    if #openList <= 1 then
      if #openList == 1 then
        GetInst("UIManager"):Close(openList[1])
        table.remove(openList, 1)
      end
      return false
    end
    GetInst("UIManager"):Close(openList[#openList])
    table.remove(openList, #openList)
    GetInst("UIManager"):Show(openList[#openList])
    return true
  else
    for index, value in ipairs(openList) do
      GetInst("UIManager"):Close(value)
    end
    self.data.openList = {}
  end
end

function WorkSpaceInterface:AppendOpenList(name, param)
  if #self.data.openList > 0 then
    GetInst("UIManager"):Hide(self.data.openList[#self.data.openList])
  end
  GetInst("UIManager"):Open(name, param)
  table.insert(self.data.openList, name)
end

function WorkSpaceInterface:OpenDialog(type, param)
  param = param or {}
  param.type = type
  GetInst("UIManager"):Open("WorkSpaceDialogs", param)
  return GetInst("UIManager"):GetCtrl("WorkSpaceDialogs"):WaitBack()
end

function WorkSpaceInterface:RememberOpenList()
  self.data.rememberList = {}
  local openNum = #self.data.openList
  for index = 1, openNum do
    local tmpName = self.data.openList[index]
    local theCtrl = GetInst("UIManager"):GetCtrl(tmpName)
    if theCtrl then
      local param = theCtrl.model:GetIncomingParam() or {}
      if tmpName == "WorkSpaceDetail" then
        param.oneLayerTouchIdx = theCtrl:GetCurOneLayerTab()
      end
      if theCtrl.GetMemberListCurOffset then
        param.curOffset = theCtrl:GetMemberListCurOffset()
      end
      print("\232\174\176\229\189\149\231\149\140\233\157\162:", tmpName, param)
      table.insert(self.data.rememberList, {name = tmpName, param = param})
    end
  end
  if #self.data.openList > 0 then
    local key = "WorkSpaceApplyList"
    if IsUIFrameShown(key) then
      local theCtrl = GetInst("UIManager"):GetCtrl(key)
      table.insert(self.data.rememberList, {
        name = key,
        param = theCtrl.model:GetIncomingParam()
      })
    end
  end
end

function WorkSpaceInterface:ReOpenList()
  threadpool:work(function()
    threadpool:wait(0.01)
    self:CloseWorkSpace()
    if self:GetMyViewType() == 2 and not getglobal("PlayerExhibitionCenter"):IsShown() then
      print("\228\184\170\228\186\186\228\184\173\229\191\131\229\183\178\231\187\143\229\133\179\233\151\173\228\186\134")
      return
    end
    for index = 1, #self.data.rememberList do
      local value = self.data.rememberList[index]
      print("\233\135\141\230\150\176\230\137\147\229\188\128\228\186\134\231\149\140\233\157\162", value.name, value.param)
      if value.name == "WorkSpaceApplyList" then
        GetInst("UIManager"):Open("WorkSpaceApplyList", value.param)
      else
        WorkSpaceInterface:AppendOpenList(value.name, value.param)
      end
    end
    self.data.rememberList = {}
  end)
end

function WorkSpaceInterface:ResetTime()
  for index = 1, #self.data.rememberList do
    local value = self.data.rememberList[index]
    if value.param and value.param.workSpaceId then
      GetInst("WorkSpaceDataManager"):ResetWorkSpaceInfoTime(value.param.workSpaceId)
    end
  end
end

function WorkSpaceInterface:RefreshMemberCell(param)
  local cell = param.cell
  local cellIdx = param.cellIdx
  local cellFrom = param.cellFrom
  local memberData = param.memberData
  local index = param.index
  local cellRecode = self.data.cellRecode
  print("[WorkSpaceInterface:RefreshMemberCell] cell", index)
  if not (cell and cellIdx and cellFrom) or not memberData then
    print("the param is error", gDebugTraceback())
  end
  cellRecode[cellFrom] = cellRecode[cellFrom] or {}
  local cellName = cell:GetName()
  local headIcon = getglobal(cellName .. "Icon")
  local headBtn = getglobal(cellName .. "Frame")
  local headFrame = getglobal(cellName .. "FrameTex")
  local flgBg = getglobal(cellName .. "FlgFlgBg")
  local flg = getglobal(cellName .. "FlgFlg")
  local name = getglobal(cellName .. "MemName")
  local memId = getglobal(cellName .. "MemId")
  local sex = getglobal(cellName .. "Sex")
  if cellFrom == "WorkSpaceMemberListView" then
    local delBtn = getglobal(cellName .. "DelBtn")
    local delBtnTxt = getglobal(delBtn:GetName() .. "Name")
    delBtnTxt:SetText(GetS(9310))
    delBtn:SetClientID(index)
    self:ShowHide(delBtn, table.num_pairs(memberData.operations) > 0)
  end
  if headBtn then
    headBtn:SetClientID(index)
  end
  memId:SetText(GetS(4714, memberData.uin .. ""))
  name:SetText(memberData.nameAndJob, 61, 69, 70)
  self:ShowHide(flgBg, memberData.jobIcon)
  self:ShowHide(flg, memberData.jobIcon)
  if memberData.jobIcon then
    flg:SetTexUV(memberData.jobIcon)
  end
  if memberData.gender == nil or memberData.gender == 0 then
    sex:SetSize(28, 10)
    sex:SetTexUV("icon_sex")
  elseif memberData.gender == 1 then
    sex:SetSize(25, 25)
    sex:SetTexUV("icon_male")
  elseif memberData.gender == 2 then
    sex:SetSize(25, 25)
    sex:SetTexUV("icon_female")
  end
  local url_ = memberData.head_url
  local headIndexFile = memberData.headIndexFile
  local frame_id = memberData.head_frame_id
  if url_ and 3 < #url_ then
    local function downloadPng_head_cb()
      if cellRecode[cellFrom][cellIdx] == headIndexFile then
        if headIndexFile and string.find(headIndexFile, "data/http/") then
          headIcon:SetTexture(headIndexFile)
          
          showPicNoStretch(headIcon:GetName())
        else
          HeadCtrl:SetPlayerHeadByUin(headIcon:GetName(), memberData.uin, memberData.Model, memberData.SkinID)
        end
      else
        print("[WorkSpaceInterface:RefreshMemberCell] has refresh new idx")
      end
    end
    
    ns_http.func.downloadPng(url_, headIndexFile, nil, nil, downloadPng_head_cb)
  elseif memberData.isMe then
    HeadCtrl:CurrentHeadIcon(headIcon:GetName())
  elseif headIndexFile and string.find(headIndexFile, "data/http/") then
    headIcon:SetTexture(headIndexFile)
    showPicNoStretch(headIcon:GetName())
  else
    HeadCtrl:SetPlayerHeadByUin(headIcon:GetName(), memberData.uin, memberData.Model, memberData.SkinID)
  end
  cellRecode[cellFrom][cellIdx] = headIndexFile
  local frameFile = PEC_GetHeadFrameName(frame_id)
  headFrame:SetTexture(frameFile)
end

function WorkSpaceInterface:ShowHide(obj, isShow)
  if not obj then
    print("obj is nil:", gDebugTraceback())
    return
  end
  if isShow then
    obj:Show()
  else
    obj:Hide()
  end
end

gTools_WorkSpaceHead = {
  handler = function(obj, method)
    return function(...)
      return method(obj, ...)
    end
  end,
  add_pic_callback = nil,
  pic_type = 0,
  md5_ = "",
  AddCoverPicture = function(self, callback)
    self.add_pic_callback = callback
    local head_path = g_photo_root .. "WorkSpaceHead.png"
    
    function gTools_WorkSpaceHead.upload_pic_callback(ret)
      if 0 ~= self.pic_type then
        if GetClientInfo():isPC() then
          local head_path_temp = g_photo_root .. "WorkSpaceHeadTemp.png"
          local ret = Snapshot:cutPicMaxSize(head_path, head_path_temp, 127, 128)
          if 0 == ret then
            head_path = head_path_temp
          else
          end
        end
        if not gFunc_isStdioFileExist(head_path) then
          ShowGameTips(GetS(25764))
          return
        end
        self.md5_ = gFunc_getBigFileMd5(head_path)
        if not self.md5_ or not (#self.md5_ > 10) then
          gFunc_deleteStdioFile(head_path)
          ShowGameTips("\232\167\163\230\158\144md5\229\164\177\232\180\165\239\188\129|")
          return
        end
        local cfg = self:ReadWorkSpaceHeadCfg()
        if cfg then
          local last_md5 = cfg.name
          if gFunc_isStdioFileExist(last_md5) then
            gFunc_deleteStdioFile(last_md5)
          end
        end
        local md5_name = g_photo_root .. tostring(self.md5_) .. ".png_"
        gFunc_renameStdioPath(head_path, md5_name)
        self:WriteWorkSpaceHeadCfg(md5_name, false)
        if nil ~= self.add_pic_callback then
          self.add_pic_callback(md5_name)
        end
      end
    end
    
    self.pic_type = GetClientInfo():showImagePicker(head_path, 1)
    if 0 ~= self.pic_type then
    else
      ShowGameTips(GetS(25764))
    end
  end,
  WriteWorkSpaceHeadCfg = function(self, md5_name, upload)
    local config_path = g_photo_root .. "WorkSpaceHead.data"
    local jsondata = {name = md5_name, bup = upload}
    local jsonFile = JSON:encode(jsondata)
    local length = string.len(jsonFile)
    gFunc_writeBinaryFile(config_path, jsonFile, length)
  end,
  ReadWorkSpaceHeadCfg = function(self)
    local config_path = g_photo_root .. "WorkSpaceHead.data"
    if gFunc_isStdioFileExist(config_path) then
      local length = 0
      local cfgstr = gFunc_readBinaryFile(config_path, length)
      cfgstr = cfgstr and JSON:decode(cfgstr)
      if nil ~= cfgstr then
        return cfgstr
      end
    end
    return nil
  end,
  RefreshHeadUI = function(self, headUI, path)
    headUI:ReleaseTexture(path)
    headUI:SetTexture(path)
  end,
  uploadpic_callback = nil,
  UploadHead = function(self, dest_file, callback)
    self.uploadpic_callback = callback
    self.md5_ = gFunc_getBigFileMd5(dest_file)
    local mapserver = g_http_root_map
    local url = mapserver .. "/miniw/map/?act=upload_pre&src_type=studio_head"
    url = UrlAddAuth(url)
    
    local function callback_(ret)
      if ret and string.find(ret, "ok") then
        local pos = string.find(ret, ":")
        local upload_url = string.sub(ret, pos + 1)
        upload_url = string.reverse(upload_url)
        upload_url = string.sub(upload_url, 2)
        upload_url = string.reverse(upload_url)
        self:ReqUploading(dest_file, upload_url)
      else
        print("[WorkSpaceSetCtrl:UploadHead] fail to get upload_url:", ret.msg)
      end
    end
    
    ns_http.func.rpc_string(url, callback_, nil, nil, true)
  end,
  ReqUploading = function(self, dest_file, upload_url)
    local function callback_up_(ret1_, ret2_)
      print("upload_md5_file, callback_up_=", ret1_, ret2_)
      
      if ret2_ == "progress" then
      elseif ret1_ == 200 then
        if type(ret2_) == "string" and string.sub(ret2_, 1, 3) == "ok:" then
          local token_ret = string.sub(ret2_, string.find(ret2_, ":") + 1)
          token_ret = string.reverse(token_ret)
          token_ret = string.sub(token_ret, 2)
          token_ret = string.reverse(token_ret)
          local pos = string.find(token_ret, "token")
          local pos2 = string.find(token_ret, "&")
          local tokenv = string.sub(token_ret, pos + 6, pos2 - pos)
          pos = string.find(token_ret, "node")
          pos2 = string.find(token_ret, "dir")
          local nodev = string.sub(token_ret, pos + 5, pos2 - 2)
          pos = string.find(token_ret, "dir")
          local dirv = string.sub(token_ret, pos + 4)
          local ret = {
            token = tokenv,
            node = nodev,
            dir = dirv,
            md5 = self.md5_,
            ext = "png"
          }
          if nil ~= self.uploadpic_callback then
            self.uploadpic_callback(ret)
          end
          self:WriteWorkSpaceHeadCfg(dest_file, true)
        end
      else
        Log("Upload Res:" .. dest_file .. " Failed!!!")
      end
    end
    
    ns_http.func.upload_md5_file(dest_file, upload_url, callback_up_)
  end
}
