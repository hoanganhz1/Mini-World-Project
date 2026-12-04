local CloudServerCopyView = Class("CloudServerCopyView", ClassList.UIBaseView)

function CloudServerCopyView:Create(param)
  return ClassList.CloudServerCopyView.new(param)
end

function CloudServerCopyView:Init()
  self.listPanel = getglobal("CloudServerCopyList")
end

function CloudServerCopyView:SetCopyListState(num)
  local ui_server
  local ui_plane = self:GetChild("Plane", self.listPanel)
  for i = 1, self.define.listCount do
    ui_server = self:GetChild("Btn" .. i, self.listPanel)
    if i <= num then
      ui_server:Show()
    else
      ui_server:Hide()
    end
    local offsetX = self.define.listOffsetX
    local offsetY = 2
    offsetY = (i - 1) * (self.define.listOffsetX + self.define.serverHeight)
    ui_server:SetPoint("top", ui_plane:GetName(), "top", offsetX, offsetY)
  end
  local height = num * (self.define.listOffsetX + self.define.serverHeight)
  height = 416 < height and height or 416
  ui_plane:SetHeight(height)
end

function CloudServerCopyView:SetServerInfo(id, data, selected, showCount)
  if id == nil or data == nil then
    return
  end
  local ui_server = self:GetChild("Btn" .. id, self.listPanel)
  local ui_name = self:GetChild("Name", ui_server)
  local ui_typeIcon = self:GetChild("Icon", ui_server)
  local ui_typeName = self:GetChild("Type", ui_server)
  local ui_Pic = self:GetChild("HeadIcon", ui_server)
  local ui_check = self:GetChild("Check", ui_server)
  local ui_Uin = self:GetChild("Uin", ui_server)
  if showCount == 0 then
    ui_server:Hide()
    return
  end
  ui_server:SetPoint("top", "CloudServerCopyListPlane", "top", 0, 111 * (showCount - 1))
  if selected then
    ui_check:Show()
  else
    ui_check:Hide()
  end
  ui_name:SetText(data.room_name)
  ui_Uin:SetText(data.key)
  local label = data.label == 0 and 1 or data.label
  SetRoomTag(ui_typeIcon, ui_typeName, label)
  ui_Pic:SetTexture(mapservice.thumbnailDefaultTexture)
  if data.thumbnail then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(data.thumbnail)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    ns_http.func.downloadPng(data.thumbnail, thumbnail_, nil, ui_Pic:GetName(), function(name)
      getglobal(name):SetTexture(thumbnail_)
    end)
  end
end

function CloudServerCopyView:ShowCopyPanel(selectIndex, param)
  self:SetCopyListState(#param)
  local showCount = 0
  for k, v in pairs(param) do
    local selected = false
    if k == selectIndex then
      selected = true
    end
    if v.room_name and 0 < string.len(v.room_name) then
      showCount = showCount + 1
      self:SetServerInfo(k, v, selected, showCount)
    else
      self:SetServerInfo(k, v, selected, 0)
    end
  end
end

function CloudServerCopyView:SetSelectedArchive(index)
  if index == nil then
    return
  end
  for i = 1, self.define.listCount do
    local ui_server = self:GetChild("Btn" .. i, self.listPanel)
    local ui_check = self:GetChild("Check", ui_server)
    if index == i then
      ui_check:Show()
    else
      ui_check:Hide()
    end
  end
end
