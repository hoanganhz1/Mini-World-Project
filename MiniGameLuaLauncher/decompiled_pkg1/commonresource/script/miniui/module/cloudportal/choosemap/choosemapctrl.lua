local ChooseMapCtrl = Class("ChooseMapCtrl", ClassList.UIBaseCtrl)

function ChooseMapCtrl:Create(param)
  return ClassList.ChooseMapCtrl.new(param)
end

function ChooseMapCtrl:Init(param)
  self.super:Init(param)
  self.define = self.define or {}
end

function ChooseMapCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ChooseMapCtrl:Refresh()
  self.super:Refresh()
  self.model:RefreshData(function()
    local mapsize = self.model:GetMapSize()
    self.view:SetNumItems(mapsize)
  end)
  standReportEvent(403, "SELECT_MAP_POPUP", "-", "view")
end

function ChooseMapCtrl:Reset()
  self.super:Reset()
  self.model:ResetData()
end

function ChooseMapCtrl:FGUIHandleEvent(eventName)
end

function ChooseMapCtrl:BackBtnClick()
  self.model:SetSelectedIndex(-1)
  GetInst("MiniUIManager"):CloseUI("ChooseMapAutoGen")
end

function ChooseMapCtrl:SaveBtnClick()
  local mapInfo = self.model:GetSelectedMap()
  if mapInfo then
    local mapId, mapName = mapInfo.owid, mapInfo.name
    GetInst("CloudPortalInterface"):UpdateEditInfo(mapId, mapName)
  else
    ShowGameTips(GetS(111718))
  end
  GetInst("MiniUIManager"):CloseUI("ChooseMapAutoGen")
  local reportObj = {
    cid = mapInfo and mapInfo.owid or 0
  }
  standReportEvent(403, "SELECT_MAP_POPUP", "Save", "click", reportObj)
end

function ChooseMapCtrl:MapListClickItem(obj, context)
  local uitype = "miniui.GComponent"
  local item = tolua.cast(context:getData(), uitype)
  local maplist = tolua.cast(obj, "miniui.GList")
  local curIndex = maplist:getChildIndex(item)
  local lastIndex = self.model:GetSelectedIndex()
  self.view:MapListClickItem(item, lastIndex)
  self.model:SetSelectedIndex(curIndex)
  standReportEvent(403, "SELECT_MAP_POPUP", "SelectMap", "click")
end

function ChooseMapCtrl:MapListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    item:setCustomData(idx + 1)
    local data = self.model:GetMapData(idx + 1)
    self.view:MapListItemRenderer(item, idx + 1, data)
  end
end
