function GetMapThumbnail_Carousel(map, ui_obj_name, isnew, userdata, picIndex)
  Log("GetMapThumbnail() owid=" .. map.owid .. " thumb_md5=" .. tostring(map.download_thumb_md5) .. " node=" .. tostring(map.download_node) .. " dir=" .. tostring(map.download_dir) .. " ui_obj_name=" .. tostring(ui_obj_name))
  
  if BreakLawMapControl:VerifyMapID(map.owid) == 1 then
    getglobal(ui_obj_name .. "Explain"):SetText(GetS(20309))
    getglobal(ui_obj_name .. "Explain"):Show()
    getglobal(ui_obj_name):SetTexture("ui/snap_jubao.png")
    if isnew then
      getglobal(ui_obj_name):Show()
    end
    return
  elseif BreakLawMapControl:VerifyMapID(map.owid) == 2 then
    getglobal(ui_obj_name .. "Explain"):SetText(GetS(3635))
    getglobal(ui_obj_name .. "Explain"):Show()
    getglobal(ui_obj_name):SetTexture("ui/snap_jubao.png")
    if isnew then
      getglobal(ui_obj_name):Show()
    end
    return
  end
  getglobal(ui_obj_name .. "Explain"):Hide()
  local download_thumb_name = map.intropics[picIndex].name
  local download_thumb_md5 = map.intropics[picIndex].md5
  local download_thumb_name_ban = map.intropics[picIndex].name_ban
  if download_thumb_name == nil or download_thumb_name == "" then
    getglobal(ui_obj_name):SetTexture("ui/snap_jubao.png")
    getglobal(ui_obj_name .. "Explain"):SetText(GetS(25237))
    getglobal(ui_obj_name .. "Explain"):Show()
    return
  end
  local url_list = {}
  for i = 1, #mapservice.thumbnailServers do
    local server_url = mapservice.thumbnailServers[i]
    local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. download_thumb_name
    table.insert(url_list, url)
  end
  local cache_file_path = mapservice.downloadThumbnailRoot .. download_thumb_md5 .. ".png_"
  local check_md5 = download_thumb_md5
  if not isnew then
    getglobal(ui_obj_name):SetTexture(mapservice.thumbnailDefaultTexture)
  end
  DownloadThumbnail(url_list, cache_file_path, ui_obj_name, check_md5, nil, userdata)
end

function GetMapAuthorProducts(op_uin, call_back)
  if not op_uin then
    return
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=get_vmap_list&op_uin=" .. op_uin
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function GetMapWorkSpaceInfo(owid, call_back, userdata)
  if not owid then
    return
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=get_map_list_info&fn_list=" .. owid
  if ns_SRR and ns_SRR.cloud_mode == 1 then
    url = url .. "&cloud=1"
  end
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, call_back, userdata, nil, true)
end
