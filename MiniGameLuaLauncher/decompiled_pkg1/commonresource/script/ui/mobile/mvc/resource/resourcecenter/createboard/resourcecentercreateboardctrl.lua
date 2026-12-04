local ResourceCenterCreateBoardCtrl = Class("ResourceCenterCreateBoardCtrl", ClassList.UIBaseCtrl)

function ResourceCenterCreateBoardCtrl:Create(param)
  return ClassList.ResourceCenterCreateBoardCtrl.new(param)
end

function ResourceCenterCreateBoardCtrl:Init(param)
  self.define.current_show_resources = {}
  self.define.download_list = {}
end

function ResourceCenterCreateBoardCtrl:Start()
end

function ResourceCenterCreateBoardCtrl:Refresh()
  self.model:ReloadResources()
  self.view:ReloadResourceList()
  self.view:InitLayout()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  GetInst("ResourceService"):GetCreateBoardResourceList()
end

function ResourceCenterCreateBoardCtrl:Reset()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
  if ctrl then
    ctrl:RefreshResources()
  end
end

function ResourceCenterCreateBoardCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ResourceCenterCreateBoardCtrl:ConfirmBtnClicked(...)
  local needDown = false
  for index, value in ipairs(self.define.current_show_resources) do
    if not self:HasDownload(value) then
      self:AddDownTask(value)
      needDown = true
    end
  end
  if needDown then
    ShowGameTips(GetS(16552), 3)
  end
end

function ResourceCenterCreateBoardCtrl:OnGetCreateBoardResList(ret)
  self.model:ReloadResources(ret)
  self.view:ReloadResourceList()
end

function ResourceCenterCreateBoardCtrl:AddDownTask(data)
  if not self:IsInDownLoadList(data) then
    table.insert(self.define.download_list, data)
    self:StartDownloadTask()
  end
end

function ResourceCenterCreateBoardCtrl:IsInDownLoadList(data)
  for index, value in ipairs(self.define.download_list) do
    if value.url == data.url then
      return true
    end
  end
  return false
end

function ResourceCenterCreateBoardCtrl:HasDownload(data)
  local filename = GetInst("ResourceService"):GetCreateBoardResourceName(data)
  return ResourceCenter:checkUploadedResLocalStatus(RES_MODEL_CLASS, filename, CUSTOM_MODEL_TYPE)
end

function ResourceCenterCreateBoardCtrl:StartDownloadTask()
  if #self.define.download_list > 0 then
    if self.define.download_list[1].url == self.define.current_download_url then
      return
    end
    self.define.current_download_url = self.define.download_list[1].url
    GetInst("ResourceService"):reqDownLoadCreateBoardRes(self.define.download_list[1], function(ret, data)
      self:DownloadCallback(ret, data)
    end)
  end
end

function ResourceCenterCreateBoardCtrl:DownloadCallback(ret, data)
  if ret == 0 then
    threadpool:work(function()
      local filename = GetInst("ResourceService"):GetCreateBoardResourceName(data)
      local dir = "data/createboard_download_tmp/" .. filename .. "/"
      local local_file = dir .. "fileinfo.txt"
      local des_file = dir .. filename .. ".zip"
      local ret = CSOWorld:unzipFile2StdioDir(des_file, dir)
      if ret == 0 then
        gFunc_deleteStdioFile(des_file)
      end
      local ret_trans = CustomModelMgr:convertCMBySmallRoutine(filename, local_file)
      if ret_trans == 0 then
        print("convert success --------------- ", filename)
      end
      gFunc_deleteStdioDir(dir)
      self.view:ReloadResourceList()
    end)
  end
  table.remove(self.define.download_list, 1)
  self.define.current_download_url = nil
  threadpool:work(function()
    if #self.define.download_list < 1 then
      ShowGameTips(GetS(16553), 3)
    end
    threadpool:wait(1)
    self:StartDownloadTask()
  end)
end

function ResourceCenterCreateBoardCtrl:GridClicked()
  local tag = this:GetClientID() + 1
  if tag <= #self.define.current_show_resources then
    local data = self.define.current_show_resources[tag]
    if not self:HasDownload(data) then
      self:AddDownTask(data)
    end
  end
end

function ResourceCenterCreateBoardCtrl:ResourceListUpdateCellInfo(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "ResourceCenterCreateBoardResource" .. uiidx, "ResourceCenterCreateBoardGridTemplate", "ResourceCenterCreateBoardResourceBox")
    cell:Show()
  else
    cell:Show()
  end
  self.view:UpdateGrid(cell, index + 1)
  return cell
end

function ResourceCenterCreateBoardCtrl:ResourceListGetCellCount(tableView)
  local gridNum = #self.define.current_show_resources
  return gridNum
end

function ResourceCenterCreateBoardCtrl:ResourceListGetCellSize(tableView, index)
  local colidx = index % 9
  return 15 + colidx * 85, 7, 78, 78
end

function ResourceCenterCreateBoardCtrl:ResourceListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end
