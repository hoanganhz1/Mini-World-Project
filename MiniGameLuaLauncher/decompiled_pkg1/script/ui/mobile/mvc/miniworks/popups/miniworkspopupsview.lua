local MiniWorksPopupsView = Class("MiniWorksPopupsView", ClassList.UIBaseView)

function MiniWorksPopupsView:Create(param)
  return ClassList.MiniWorksPopupsView.new(param)
end

function MiniWorksPopupsView:Init(param)
end

function MiniWorksPopupsView:InitTips(config)
  if not config or config == {} then
    return
  end
  for i = 1, self.define.picCount do
    local picurl = "pic" .. i .. "_url"
    local picbtn = getglobal("MiniWorksPopupsTip" .. i .. "MainBtn")
    local bkgname = "MiniWorksPopupsTip" .. i .. "MainBtnBkg"
    local bkg = getglobal(bkgname)
    local viewBtn = getglobal("MiniWorksPopupsTip" .. i .. "ViewBtn")
    local loadingBkg = getglobal("MiniWorksPopupsTip" .. i .. "Bkg")
    local loadingText = getglobal("MiniWorksPopupsTip" .. i .. "Defult")
    if config[picurl] then
      loadingText:SetText(GetS(30009) .. "...")
      local picPath = "data/http/thumbs/" .. GetCacheFileNameFromUrl(config[picurl])
      
      local function callback(url, bkgname)
        self:DownLoadPic(url, bkgname)
      end
      
      threadpool:work(callback, config[picurl], bkgname)
      viewBtn:Show()
      local eventTb = {}
      eventTb.standby1 = "GALLERY_POP_UP"
      eventTb.standby2 = config[picurl]
      eventTb.slot = i
      standReportEvent("52", "GALLERY_POP_UP", "Pic", "view", eventTb)
      standReportEvent("52", "GALLERY_POP_UP", "Button", "view", eventTb)
    else
      loadingText:SetText(GetS(3153))
      bkg:Hide()
      viewBtn:Hide()
    end
  end
end

function MiniWorksPopupsView:RefreshPicture(url, bkgname)
  local file_name = self:GetLocalPicPath(url)
  if self.define.downloading then
    return
  end
  if not gFunc_isFileExist(file_name) then
    self:DownLoadPic(url, bkgname)
    return
  end
  getglobal(bkgname):ReleaseTexture(file_name)
  getglobal(bkgname):SetTexture(file_name)
  getglobal(bkgname):Show()
end

function MiniWorksPopupsView:DownLoadPic(pic_url, bkgname)
  local tmp_file_name = self:GetTempPicPath(pic_url)
  local file_name = self:GetLocalPicPath(pic_url)
  if not self.define.downloading and gFunc_isFileExist(tmp_file_name) then
    gFunc_deleteStdioFile(tmp_file_name)
  end
  
  local function downloadPng_cb()
    gFunc_renameStdioPath(tmp_file_name, file_name)
    self.define.downloading = false
    self:RefreshPicture(pic_url, bkgname)
  end
  
  self.define.downloading = true
  ns_http.func.downloadPng(pic_url, tmp_file_name, nil, bkgname, downloadPng_cb)
end

function MiniWorksPopupsView:GetLocalPicPath(pic_url)
  local path = g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. "_"
  return path
end

function MiniWorksPopupsView:GetTempPicPath(pic_url)
  local path = g_download_root .. ns_advert.func.trimUrlFile(pic_url) .. ".tmp"
  return path
end
