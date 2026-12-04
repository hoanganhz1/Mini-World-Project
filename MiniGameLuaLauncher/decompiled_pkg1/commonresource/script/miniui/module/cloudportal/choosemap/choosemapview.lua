local ChooseMapView = Class("ChooseMapView", ClassList.UIBaseView)

function ChooseMapView:Create(param)
  return ClassList.ChooseMapView.new(param)
end

function ChooseMapView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  local currRootNode = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.root:addRelation(currRootNode, Size_RelationType)
end

function ChooseMapView:InitView()
  self.widgets.mapList:setNumItems(0)
end

function ChooseMapView:SetNumItems(count)
  self.widgets.mapList:setNumItems(count)
end

function ChooseMapView:MapListClickItem(item, lastIdx)
  if 0 <= lastIdx then
    local lastItem = self.widgets.mapList:getChildAt(lastIdx)
    if lastItem then
      local lastSelImg = lastItem:getChild("selectImg")
      if lastSelImg then
        lastSelImg:setVisible(false)
      end
    end
  end
  local selectImg = item:getChild("selectImg")
  if selectImg then
    selectImg:setVisible(true)
  end
end

function ChooseMapView:GetRealIndex(index)
  index = tonumber(index)
  if index == nil then
    return
  end
  if index <= 0 or index > #self.define.mapType then
    if 100 < index then
      index = index - 100
      if index > #self.define.mapType then
        return
      end
    else
      return
    end
  end
  return index
end

function ChooseMapView:MapListItemRenderer(item, index, data)
  function setNodeText(node, text)
    if node and node.setText then
      node:setText(text)
    end
  end
  
  local nodeName = item:getChild("mapName")
  setNodeText(nodeName, data.name or "")
  local sizeStr = GetInst("lobbyInterface"):GetMbString(data.size)
  local sizeText = item:getChild("sizeText")
  setNodeText(sizeText, sizeStr)
  GetInst("MapKindMgr"):ShowKind(data.label, 1, 1, data.worldtype, item:getChild("typeText"), item:getChild("typeIcon"), nil)
  local selectImg = item:getChild("selectImg")
  if selectImg then
    selectImg:setVisible(false)
  end
  local mapImage = item:getChild("pic")
  if mapImage then
    local function callback(status, errcode, filepath, userdata)
      if GetInst("MiniUIManager"):GetUI("ChooseMapAutoGen") then
        if status == NewMiniWorksServiceDownloadStatus.breakLaw or status == NewMiniWorksServiceDownloadStatus.ban then
          mapImage:setURL("ui/mobile/texture2/bigtex/img_noroom.png")
        elseif status == NewMiniWorksServiceDownloadStatus.downloadSucess then
          mapImage:setURL(filepath)
        end
      end
    end
    
    GetInst("NewMiniWorksService"):GetMapThumbnail(data, nil, callback)
  end
end
