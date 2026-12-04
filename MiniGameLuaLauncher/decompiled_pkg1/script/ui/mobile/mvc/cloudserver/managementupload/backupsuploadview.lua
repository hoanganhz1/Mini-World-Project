local CloudServerBackupsUploadView = Class("CloudServerBackupsUploadView", ClassList.UIBaseView)

function CloudServerBackupsUploadView:Create(param)
  return ClassList.CloudServerBackupsUploadView.new(param)
end

function CloudServerBackupsUploadView:Init()
end

function CloudServerBackupsUploadView:UpdateBackupsArchiveInfo(uiname, info)
  print("CloudServerBackupsUploadView:UpdateBackupsArchiveInfo", uiname, info.worldname)
  local name = getglobal(uiname .. "Name")
  local tagIcon = getglobal(uiname .. "Icon")
  local tag = getglobal(uiname .. "Type")
  local headIcon = getglobal(uiname .. "HeadIcon")
  name:SetText(info.worldname)
  SetRoomTag(tagIcon, tag, gameLabel)
  if info.owneruin == info.realowneruin then
    if info.worldtype == 4 then
      tag:SetText(GetS(3807))
    elseif info.worldtype == 5 then
      tag:SetText(GetS(3806))
    end
  end
  local huires = Snapshot:getSnapshotTexture(info.worldid)
  headIcon:SetTextureHuires(huires)
end

function CloudServerBackupsUploadView:SetSelectedBackups(index, btnName)
  if index == nil then
    return
  end
  local listview = getglobal("CloudServerBackupsUploadList")
  local cell = listview:cellAtIndex(index)
  if cell then
    local heightlightBkg = getglobal(cell:GetName() .. "Check")
    if heightlightBkg then
      heightlightBkg:Hide()
    end
  end
  getglobal(btnName .. "Check"):Show()
end
