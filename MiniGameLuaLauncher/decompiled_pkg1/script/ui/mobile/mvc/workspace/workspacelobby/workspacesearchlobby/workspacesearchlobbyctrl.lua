local WorkSpaceSearchLobbyCtrl = Class("WorkSpaceSearchLobbyCtrl", ClassList.UIBaseCtrl)

function WorkSpaceSearchLobbyCtrl:Create(param)
  return ClassList.WorkSpaceSearchLobbyCtrl.new(param)
end

function WorkSpaceSearchLobbyCtrl:Init(param)
end

function WorkSpaceSearchLobbyCtrl:Start()
  local param = self.model:GetIncomingParam() or {}
  self.curSearchStr = param.input
  self.view:Refresh(param.viewType)
  self.interface = GetInst("WorkSpaceInterface")
  self:SearchWorkSpaceList(self.curSearchStr)
  self.view:SetSearchEditText(self.curSearchStr)
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function WorkSpaceSearchLobbyCtrl:Refresh()
  local param = self.model:GetIncomingParam() or {}
  self.view:SetSearchEditText(param.input)
  self:DoSearch(param.input)
end

function WorkSpaceSearchLobbyCtrl:SearchWorkSpaceList(str)
  local finished = self.model:IsQueryfinished()
  if not finished then
    local cachedata = self.model:GetQueryCacheData()
    local pagesize = self.model:GetQueryPageSize()
    local nextpage = math.floor(#cachedata / pagesize) + 1
    local param = {}
    param.page = nextpage
    param.page_size = pagesize
    param.txt = str
    GetInst("WorkSpaceDataManager"):ReqSearchWorkSpaceList(param, handler(self, self.OnQueryCallback))
  else
    ShowGameTips(GetS(60084))
  end
end

function WorkSpaceSearchLobbyCtrl:OnQueryCallback(ret, data)
  if CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK and ret.data then
    local page_size = data.page_size
    local page = data.page
    if page_size > #ret.data.list then
      self.model:SetQueryfinished(true)
    end
    local datalist = self.model:GetQueryCacheData()
    local refreshdata = {}
    for k, v in ipairs(ret.data.list) do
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

function WorkSpaceSearchLobbyCtrl:MovieFinished()
  self:SearchWorkSpaceList()
end

function WorkSpaceSearchLobbyCtrl:WorkSpaceDetailBtn_OnClick(id)
  id = id or this:GetClientID()
  local datas = self.model:GetQueryCacheData() or {}
  local item = datas[tonumber(id)] or {}
  local workSpaceId = tonumber(item.studio_id)
  local param = self.model:GetIncomingParam() or {}
  if workSpaceId then
    GetInst("WorkSpaceInterface"):OpenMainPage(param.viewType or 2, workSpaceId)
  else
    ShowGameTips(GetS(60083))
  end
end

function WorkSpaceSearchLobbyCtrl:InputClearBtn_OnClick()
  self.view:ClearInputEdit()
end

function WorkSpaceSearchLobbyCtrl:InputSearchBtn_OnClick()
  local input = self.view:GetInputStr()
  if CheckFilterString(input) then
    ShowGameTips(GetS(121), 3)
    return
  end
  self:DoSearch(input)
end

function WorkSpaceSearchLobbyCtrl:DoSearch(str)
  if str == self.curSearchStr then
    return
  end
  self.curSearchStr = str
  self.view:HideAllSliderListItems()
  self.model:ResetQueryState()
  self:SearchWorkSpaceList(self.curSearchStr)
end

function WorkSpaceSearchLobbyCtrl:InputOnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:InputSearchBtn_OnClick()
end

function WorkSpaceSearchLobbyCtrl:OnFinishCharChanged()
  self.view:OnTextChangedShowInputClearBtn()
end

function WorkSpaceSearchLobbyCtrl:CloseBtnClicked()
  self.interface:CloseOpenList()
  GetInst("UIManager"):Close(self.define.uiName)
end
