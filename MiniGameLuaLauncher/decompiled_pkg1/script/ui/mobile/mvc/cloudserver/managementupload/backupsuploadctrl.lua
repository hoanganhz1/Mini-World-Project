local CloudServerBackupsUploadCtrl = Class("CloudServerBackupsUploadCtrl", ClassList.UIBaseCtrl)

function CloudServerBackupsUploadCtrl:Create(param)
  return ClassList.CloudServerBackupsUploadCtrl.new(param)
end

function CloudServerBackupsUploadCtrl:Init(param)
  self.define.listOffsetX = 0
  self.define.listOffsetY = 10
  self.define.serverHeight = 108
  self.define.listCount = 10
  self.selectIndex = 0
end

function CloudServerBackupsUploadCtrl:Start()
  print("CloudServerBackupsUploadCtrl:Start")
  self.selectIndex = 0
end

function CloudServerBackupsUploadCtrl:Refresh()
  print("CloudServerBackupsUploadCtrl:Refresh")
  self.model:UpdateBackupsInfo()
  self:ShowPanelData()
end

function CloudServerBackupsUploadCtrl:Reset()
end

function CloudServerBackupsUploadCtrl:ShowPanelData()
  local list = getglobal("CloudServerBackupsUploadList")
  local listWidth = list:GetRealWidth2()
  local listHeight = list:GetRealHeight2()
  list:initData(listWidth, listHeight, 5, 1)
end

function CloudServerBackupsUploadCtrl:UpdateBackupsView(index, name)
  local info = self.model:GetBackupsInfo()
  if info[index + 1] then
    print("CloudServerBackupsUploadCtrl:UpdateBackupsView", index, name, info[index + 1])
    self.view:UpdateBackupsArchiveInfo(name, info[index + 1].info)
  end
end

function CloudServerBackupsUploadCtrl:MapArchiveClicked()
  local index = this:GetClientID()
  print("CloudServerBackupsUploadCtrl:MapArchiveClicked", self.selectIndex)
  self.view:SetSelectedBackups(self.selectIndex, this:GetName())
  self.selectIndex = index
end

function CloudServerBackupsUploadList_tableCellAtIndex(tableview, idx)
  print("CloudServerBackupsUploadList_tableCellAtIndex")
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "BackupsBtn" .. uiidx, "CloudServerBackupsTemplate", "CloudServerBackupsUploadList")
  else
    cell:Show()
  end
  GetInst("UIManager"):GetCtrl("CloudServerBackupsUpload"):UpdateBackupsView(idx, cell:GetName())
  return cell
end

function CloudServerBackupsUploadList_numberOfCellsInTableView(tableview)
  local num = GetInst("UIManager"):GetCtrl("CloudServerBackupsUpload").model:GetBackupsNum()
  return num
end

function CloudServerBackupsUploadList_tableCellSizeForIndex(tableview, idx)
  return 8, 5, 620, 109
end

function CloudServerBackupsUploadList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end
