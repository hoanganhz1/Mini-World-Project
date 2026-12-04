local GameSprayPaintCtrl = Class("GameSprayPaintCtrl", ClassList.UIBaseCtrl)

function GameSprayPaintCtrl:Create(param)
  return ClassList.GameSprayPaintCtrl.new(param)
end

function GameSprayPaintCtrl:Init(param)
  self.curPartType = 1
end

function GameSprayPaintCtrl:Start()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(500)
end

function GameSprayPaintCtrl:Refresh()
  self.view:UpdateView(self.model:GetIncomingParam())
  local paintData = GetInst("ShopPaintDataManager"):GetOwnedShopSprayPaintTbl()
  self.model:SetPaintData(paintData)
  local paintlist = self.view.root:getChild("list")
  paintlist:setVirtual()
  local data = self.model:GetPaintData()
  paintlist:setNumItems(#data)
  local historylist = self.view.root:getChild("history_list")
  local historyData = self:GetHistroyData()
  historylist:setVirtual()
  historylist:setNumItems(#historyData)
  if 0 < #data then
    self.view.root:getChild("sel_item"):setVisible(true)
    local spray_id = getglobal("PaintChangeFrame"):GetClientUserData(0)
    if spray_id and 0 < spray_id then
      for i, v in ipairs(data) do
        if v.spray_id == spray_id then
          self:SelIconByIndex(i)
          break
        end
      end
    else
      self:SelIconByIndex(2)
    end
  else
    self.view.root:getChild("sel_item"):setVisible(false)
  end
end

function GameSprayPaintCtrl:ListItemRenderer(comp, idx, obj)
  local data = self.model:GetPaintData()
  idx = idx + 1
  self.view:UpdatePaintItem(obj, data[idx], function()
    self:SelIconByIndex(idx)
  end)
end

function GameSprayPaintCtrl:History_listItemRenderer(comp, idx, obj)
  local historyData = self:GetHistroyData()
  idx = idx + 1
  local sel_item = tolua.cast(obj, "miniui.GButton")
  self.view:UpdatePaintItem(sel_item:getChild("item"), historyData[idx], function()
    self:SelIconByIndex(nil, idx)
  end)
end

function GameSprayPaintCtrl:GetDataKey()
  if CurWorld then
    return CurWorld:getOWID() .. "historyPaint"
  end
  return nil
end

function GameSprayPaintCtrl:SaveData(data)
  local historyData = self:ReadData()
  for i, spray_id in ipairs(historyData) do
    if spray_id == data.spray_id then
      table.remove(historyData, i)
      break
    end
  end
  table.insert(historyData, 1, data.spray_id)
  if 4 < #historyData then
    table.remove(historyData, #historyData)
  end
  local key = self:GetDataKey()
  if key then
    setkv(key, historyData)
  end
end

function GameSprayPaintCtrl:ReadData()
  local key = self:GetDataKey()
  if key then
    return getkv(key) or {}
  end
  return {}
end

function GameSprayPaintCtrl:GetHistroyData()
  local historyData = self:ReadData()
  local data = {}
  local ownedData = GetInst("ShopPaintDataManager"):GetOwnedShopSprayPaintTbl()
  for i, spray_id in ipairs(historyData) do
    for m, n in pairs(ownedData) do
      if spray_id == n.spray_id then
        data[#data + 1] = n
        break
      end
    end
  end
  return data
end

function GameSprayPaintCtrl:Reset()
end

function GameSprayPaintCtrl:FGUIHandleEvent(eventName)
end

function GameSprayPaintCtrl:TitleBgBtnClick()
  GetInst("MiniUIManager"):CloseUI("GameSprayPaintAutoGen")
end

function GameSprayPaintCtrl:InitPartSel()
  local partData = GetInst("ShopPaintDataManager"):GetSortPartTbl()
  local refreshPart
  
  local function updateItem(idx, obj)
    self.view:updatePartItem(obj, partData[idx], self.curPartType == idx, function()
      self.curPartType = idx
      refreshPart()
    end)
  end
  
  function refreshPart()
    self.view.root:getChild("partHead"):getChild("Text"):setText(partData[self.curPartType].name)
    self.view.root:getChild("part"):setVisible(false)
    local partList = self.view.root:getChild("part"):getChild("list")
    local items = partList:getChildren()
    for idx, obj in ipairs(items or {}) do
      updateItem(idx, obj)
    end
  end
  
  refreshPart()
  local partHeadBtn = self.view.root:getChild("partHead"):getChild("btn")
  GetInst("MiniUIEventDispatcher"):addEventListener(partHeadBtn, UIEventType_Click, function(obj, context)
    local part = self.view.root:getChild("part")
    if part:isVisible() then
      part:setVisible(false)
    else
      part:setVisible(true)
    end
  end)
  local partList = self.view.root:getChild("part"):getChild("list")
  GetInst("MiniUIComponents"):setCallback(partList, "GList.itemRenderer", function(comp, idx, obj)
    idx = idx + 1
    updateItem(idx, obj)
  end)
  partList:setVirtual()
  partList:setNumItems(#partData)
end

function GameSprayPaintCtrl:SelIconByIndex(idx, smallIdx)
  if idx == 1 then
    if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
      return
    end
    global_jump_ui(52)
    return
  end
  self.view:UpdateListItemCheck(idx and idx - 1 or nil, smallIdx)
  local itemdata
  if idx then
    local data = GetInst("ShopPaintDataManager"):GetOwnedShopSprayPaintTbl()
    itemdata = data[idx - 1]
  end
  if smallIdx then
    local data = self:GetHistroyData()
    itemdata = data[smallIdx]
  end
  self.view:UpdatePaintItem(self.view.root:getChild("sel_item"):getChild("item"), itemdata, nil, true)
  self.curSelItemdata = itemdata
end

function GameSprayPaintCtrl:OkBtnClick()
  if self.curSelItemdata then
    local curPaintItem = self.curSelItemdata
    self:SaveData(self.curSelItemdata)
    getglobal("PaintChangeFrame"):SetClientUserData(0, curPaintItem.spray_id)
    if UpdatePaintChangeBtn then
      UpdatePaintChangeBtn()
    end
  end
  self:TitleBgBtnClick()
end

return GameSprayPaintCtrl
