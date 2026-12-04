local StrongPopupView = Class("StrongPopupView", ClassList.UIBaseView)
local ConstFlagImage = "ui/strong_popup_bg.png"

function StrongPopupView:Create(param)
  return ClassList.StrongPopupView.new(param)
end

function StrongPopupView:Init()
  self.Bg = self:GetChild("Bg", self.root)
  self.PictureBtn = self:GetChild("PictureBtn", self.root)
end

function StrongPopupView:RefreshPicture(path)
  MiniLog("RefreshPicture")
  if not self:checkLocalPicPathIsExist() then
    path = ConstFlagImage
  end
  path = path or self:getValidLocalPicPath()
  MiniLog("RefreshPicture end1")
  self.Bg:ReleaseTexture(path)
  self.Bg:SetTexture(path)
  local maxy = GetScreenHeight() - 100
  local maxx = GetScreenWidth() - 100
  local width, height = self.Bg:getRelWidth(), self.Bg:getRelHeight()
  if maxx < width then
    width = maxx
  end
  if maxy < height then
    height = maxy
  end
  if path == ConstFlagImage then
    self.Bg:SetWidth(500)
    self.Bg:SetHeight(385)
  else
    self.Bg:SetWidth(width)
    self.Bg:SetHeight(height)
  end
  self.PictureBtn:SetWidth(width)
  self.PictureBtn:SetHeight(height)
end

function StrongPopupView:checkLocalPicPathValid(path)
  local pic_url = CanViewNotice:GetImgUrl(self.define.popupInfo)
  local newUrl = g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. "_"
  if pic_url and path == newUrl then
    return true
  end
  return false
end

function StrongPopupView:checkLocalPicPathIsExist()
  local pic_url = CanViewNotice:GetImgUrl(self.define.popupInfo)
  if pic_url and pic_url and gFunc_isFileExist(g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. "_") then
    return true
  end
  return false
end

function StrongPopupView:getValidLocalPicPath()
  local pic_url = CanViewNotice:GetImgUrl(self.define.popupInfo)
  if pic_url then
    local localPath1 = g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. "_"
    if gFunc_isFileExist(localPath1) then
      return localPath1
    end
  end
  return ""
end

function StrongPopupView:GetTempPicPath()
  local pic_url = CanViewNotice:GetImgUrl(self.define.popupInfo)
  if pic_url then
    local path = g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. ".tmp"
    return path
  end
  return g_download_root .. "strongpopup.tmp"
end
