local SocialRoomMatchView = Class("SocialRoomMatchView", ClassList.UIBaseView)

function SocialRoomMatchView:Create(param)
  return ClassList[self.className].new(param)
end

function SocialRoomMatchView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChild("n3")
  widgets.listview = self.root:getChild("n4")
  widgets.animation = self.root:getChild("n9")
  self.controller = self.root:getController("c1")
end

function SocialRoomMatchView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function SocialRoomMatchView:OnShow()
end

function SocialRoomMatchView:RenderMapItem(mapData, listItem)
  local pic = listItem:getChild("n4")
  local mapTitle = listItem:getChild("n1")
  local light = listItem:getChild("n3")
  mapTitle:setText(mapData.name)
  print("SocialRoomMatchView:RefreshMap", listItem:getName())
  pic:setURL("ui://7uwrql3crdel2u")
  threadpool:work(function()
    local url_list = {}
    for j = 1, #mapservice.thumbnailServers do
      local server_url = mapservice.thumbnailServers[j]
      local url = ServerUrlReplaceNode(server_url, mapData.download_node) .. tostring(mapData.download_node) .. "/" .. mapData.download_dir .. "/" .. mapData.download_thumb_md5 .. ".png"
      table.insert(url_list, url)
    end
    local cache_file_path = mapservice.downloadThumbnailRoot .. mapData.download_thumb_md5 .. ".png_"
    local check_md5 = mapData.download_thumb_md5
    DownloadThumbnail(url_list, cache_file_path, nil, check_md5, nil, nil, function(errCode, file_path)
      if GetInst("MiniUIManager"):IsShown("SocialRoomMatchAutoGen") and not tolua.isnull(pic) then
        pic:setIcon(file_path)
      end
    end)
  end)
end

function SocialRoomMatchView:SetSelectController(idx)
  if idx then
    self.controller:setSelectedIndex(idx - 1)
  end
end
