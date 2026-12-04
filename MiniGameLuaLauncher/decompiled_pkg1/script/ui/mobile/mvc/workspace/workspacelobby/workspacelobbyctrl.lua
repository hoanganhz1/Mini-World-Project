local WorkSpaceLobbyCtrl = Class("WorkSpaceLobbyCtrl", ClassList.UIBaseCtrl)

function WorkSpaceLobbyCtrl:Create(param)
  return ClassList.WorkSpaceLobbyCtrl.new(param)
end

function WorkSpaceLobbyCtrl:Init(param)
  self.data = {}
  self.data.WorkSpaceCreateState = 0
  self.data.WorkSpaceCreateErrMsg = ""
end

function WorkSpaceLobbyCtrl:Start()
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function WorkSpaceLobbyCtrl:Refresh()
  local param = self.model:GetIncomingParam() or {}
  self.data.ShowType = param.nEntryType
  self.model:Refresh()
  self.view:Refresh(param.viewType)
  self.view:HideAllSliderListItems()
  if self.data.ShowType ~= 0 and self.data.ShowType ~= 5 then
    self.view:SetMyWorkSpaceFlag(true)
    self:InitMyWorkSpace()
  else
    self.view:SetMyWorkSpaceFlag(false)
    self:OnWorkSpaceInfoResp()
  end
  self:QueryMoreWorkSpaceList()
  self:WorkSpaceCreatePreCheck()
  
  local function callback(url)
    self:DownLoadPic(url)
  end
  
  GetInst("WorkSpaceDataManager"):ReqWorkSpaceBanner(callback)
end

function WorkSpaceLobbyCtrl:Reset()
end

function WorkSpaceLobbyCtrl:InitMyWorkSpace()
  GetInst("WorkSpaceDataManager"):ReqWorkSpaceInfo(GetInst("WorkSpaceDataManager"):GetMyWorkSpaceID(), handler(self, self.OnWorkSpaceInfoResp))
end

function WorkSpaceLobbyCtrl:OnWorkSpaceInfoResp(workData)
  self.view:RefreshMyWorkSpaceItems(workData)
end

function WorkSpaceLobbyCtrl:QueryMoreWorkSpaceList()
  local finished = self.model:IsQueryfinished()
  if not finished then
    local cachedata = self.model:GetQueryCacheData()
    local pagesize = self.model:GetQueryPageSize()
    local nextpage = math.floor(#cachedata / pagesize) + 1
    local param = {}
    param.page = nextpage
    param.page_size = pagesize
    GetInst("WorkSpaceDataManager"):ReqWorkSpaceList(param, handler(self, self.OnQueryCallback))
  else
    ShowGameTips(GetS(60084))
  end
end

function WorkSpaceLobbyCtrl:OnQueryCallback(ret, data)
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK and ret.data then
    local page_size = data.page_size
    local page = data.page
    if page_size > #ret.data then
      self.model:SetQueryfinished(true)
    end
    local datalist = self.model:GetQueryCacheData()
    local refreshdata = {}
    for k, v in ipairs(ret.data) do
      if k <= data.page_size then
        local absIndex = (page - 1) * page_size + k
        local tempdata = {}
        tempdata.name = v.name
        tempdata.head = v.head
        tempdata.studio_id = v.studio_id
        tempdata.leader_name = v.leader_name
        tempdata.member_count = v.member_count
        tempdata.map_download = v.map_download
        tempdata.map_count = v.map_count
        tempdata.vip = v.vip
        tempdata.level = v.level
        if v.head and v.head ~= "" then
          tempdata.cachePath = g_photo_root .. getHttpUrlLastPart(v.head) .. "_"
        end
        datalist[absIndex] = tempdata
        refreshdata[absIndex] = tempdata
      end
    end
    self.view:UpdateSliderListItems(refreshdata)
  else
    ShowGameTips(GetS(60085))
  end
end

function WorkSpaceLobbyCtrl:WorkSpaceCreatePreCheck()
  GetInst("WorkSpaceDataManager"):ReqPreRegisterStudio(handler(self, self.OnPreCheckCallback))
end

function WorkSpaceLobbyCtrl:OnPreCheckCallback(ret, data)
  if ret then
    if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
      self.data.WorkSpaceCreateState = 0
      self.data.WorkSpaceCreateErrMsg = ""
    else
      self.data.WorkSpaceCreateState = 1
      self.data.WorkSpaceCreateErrMsg = ret.msg
    end
  end
end

function WorkSpaceLobbyCtrl:WorkSpaceBannerClicked()
  GetInst("WorkSpaceDataManager"):ClickBannerToJump()
end

function WorkSpaceLobbyCtrl:WorkSpaceLobbyCreateBtn_OnClick()
  if self.data.WorkSpaceCreateState == 0 then
    local param = {}
    GetInst("UIManager"):Open("WorkSpaceCreate", {})
  else
    ShowGameTips(self.data.WorkSpaceCreateErrMsg)
  end
end

function WorkSpaceLobbyCtrl:WorkSpaceLobbySearchBtn_OnClick()
  GetInst("UIManager"):Open("WorkSpaceSearch", self.model:GetIncomingParam())
end

function WorkSpaceLobbyCtrl:MyWorkSpaceBtn_OnClick()
  local param = self.model:GetIncomingParam() or {}
  local workSpaceId = GetInst("WorkSpaceDataManager"):GetMyWorkSpaceID()
  if workSpaceId then
    GetInst("WorkSpaceInterface"):OpenMainPage(param.viewType or 1, workSpaceId)
  else
    ShowGameTips(GetS(60083))
  end
end

function WorkSpaceLobbyCtrl:WorkSpaceDetailBtn_OnClick(id)
  id = id or this:GetClientID()
  local datas = self.model:GetQueryCacheData() or {}
  local item = datas[tonumber(id)] or {}
  local workSpaceId = tonumber(item.studio_id)
  local param = self.model:GetIncomingParam() or {}
  if workSpaceId then
    GetInst("WorkSpaceInterface"):OpenMainPage(param.viewType or 1, workSpaceId)
  else
    ShowGameTips(GetS(60083))
  end
end

function WorkSpaceLobbyCtrl:MovieFinished()
  self:QueryMoreWorkSpaceList()
end

function WorkSpaceLobbyCtrl:WorkSpaceHeadBtn_OnClick()
end

function WorkSpaceLobbyCtrl:ExitWorkSpace()
  self.model:ExitWorkSpace()
end

function WorkSpaceLobbyCtrl:DownLoadPic(url)
  if url then
    local file_name = g_download_root .. gFunc_getmd5(url) .. ".png_"
    
    local function callback(status, errcode, filepath, userdata)
      if self.view.root:IsShown() and status == NewMiniWorksServiceDownloadStatus.downloadSucess then
        self.view:RefreshBanner(filepath)
      end
    end
    
    GetInst("NewMiniWorksService"):DownloadPng(url, file_name, nil, 0, {url = url}, callback)
  end
end

function WorkSpaceLobbyCtrl:CloseBtnClicked()
  self.view:HideAllSliderListItems()
  GetInst("WorkSpaceInterface"):CloseOpenList()
  GetInst("UIManager"):Close(self.define.uiName)
end
