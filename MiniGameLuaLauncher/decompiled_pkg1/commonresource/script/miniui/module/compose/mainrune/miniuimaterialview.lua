local MiniUIMaterialView = Class("MiniUIMaterialView", ClassList.MiniUICommonNodeClass)
local showMaterialFn

local function getRealMaterialId(num)
  if num < 100000 then
    return num
  end
  return num - 100000
end

local function getNewCustomData(num)
  return num + 100000
end

local function isNotHaveMaterial(num)
  return 100000 <= num
end

function MiniUIMaterialView:init(param)
  if not self.rootNode then
    return
  end
  self.param = param
  self.showMaterialFn = param.OnShowMaterialBoxFn
  self.curSelectPropsGridIndex = param.curSelectPropsGridIndex
  if self.curSelectPropsGridIndex ~= -1 and not self.selectItemDataList[self.curSelectPropsGridIndex] then
    self.selectItemDataList[self.curSelectPropsGridIndex] = {curSelectGridIndex = nil, lastSelectGridIndex = nil}
  end
  showMaterialFn = param.OnShowMaterialBoxFn
  self:UpdateMaterialList()
  self.oldId = nil
  if self.curSelectPropsGridIndex then
    local list = self.selectItemDataList[self.curSelectPropsGridIndex]
    if list and list.curSelectGridIndex then
      self.oldId = list.curSelectGridIndex
    end
  else
    self.oldId = nil
  end
  self.EventCount = nil
  self.EventHaveCount = nil
end

function MiniUIMaterialView:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:SetFrameLevel(11)
  self.titleNode = self.rootNode:getChild("n12")
  local title = self.titleNode:getChild("title")
  title:setText(GetS("2151"))
  self.closeBtn = self.titleNode:getChild("btn")
  self.selectBtn = self.rootNode:getChild("btn_activation")
  local activationText = self.selectBtn:getChild("n70")
  activationText:setText(GetS(2150))
  self.materialList = self.rootNode:getChild("list_props")
  self:registerEventCallbacks()
  self:InitData()
end

function MiniUIMaterialView:InitData()
  self.materialDataList = {}
  self.materialItemDataList = {}
  self.selectItemDataList = {}
end

function MiniUIMaterialView:UpdateMaterialList()
  if not RuneSubSystem then
    return
  end
  local t_material = {}
  local t_have = {}
  local bFind = false
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    if self.curSelectPropsGridIndex ~= -1 then
      if RuneSubSystem:CheckMaterialSuitProp(CurMainPlayer or nil, self.curSelectPropsGridIndex, grid_index) then
        table.insert(t_material, {index = grid_index, have = true})
        local itemid = ClientBackpack:getGridItem(grid_index)
        t_have[itemid] = true
        if not bFind and grid_index == self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex then
          bFind = true
        end
      end
    elseif RuneSubSystem:IsMaterial(CurMainPlayer or nil, grid_index) then
      table.insert(t_material, {index = grid_index, have = true})
      local itemid = ClientBackpack:getGridItem(grid_index)
      t_have[itemid] = true
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    if self.curSelectPropsGridIndex ~= -1 then
      if RuneSubSystem:CheckMaterialSuitProp(CurMainPlayer or nil, self.curSelectPropsGridIndex, grid_index) then
        table.insert(t_material, {index = grid_index, have = true})
        local itemid = ClientBackpack:getGridItem(grid_index)
        t_have[itemid] = true
        if not bFind and grid_index == self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex then
          bFind = true
        end
      end
    elseif RuneSubSystem:IsMaterial(CurMainPlayer or nil, grid_index) then
      table.insert(t_material, {index = grid_index, have = true})
      local itemid = ClientBackpack:getGridItem(grid_index)
      t_have[itemid] = true
    end
  end
  if self.curSelectPropsGridIndex ~= -1 then
    local itemid = ClientBackpack:getGridItem(self.curSelectPropsGridIndex)
    local itemDef = ToolDefCsv:get(itemid)
    if itemDef then
      local type = itemDef.Type
      local totalNum = DefMgr:getToolTypeNeedMaterialIdsNum(type)
      for i = 0, totalNum - 1 do
        local materialId = DefMgr:getToolTypeActiveIdByIndex(type, i)
        if 0 < materialId and not t_have[materialId] then
          table.insert(t_material, {id = materialId, have = false})
          t_have[materialId] = true
        end
      end
    end
  end
  if self.curSelectPropsGridIndex ~= -1 and not bFind then
    self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex = nil
    self.selectItemDataList[self.curSelectPropsGridIndex].lastSelectGridIndex = nil
  end
  self.materialDataList = t_material
  self:InitMaterial()
end

function MiniUIMaterialView:InitMaterial()
  local len = #self.materialDataList
  if self.curSelectPropsGridIndex ~= -1 and len == 0 then
    self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex = nil
    self.selectItemDataList[self.curSelectPropsGridIndex].lastSelectGridIndex = nil
  end
  if len < 30 then
    len = 30
  elseif len % 6 ~= 0 then
    len = len + 6 - len % 6
  end
  self.materialItemDataList = {}
  self.materialList:setNumItems(len)
end

function MiniUIMaterialView:_RenderHaveMaterial(comp, idx, obj, info)
  local grid = info.index
  local box = tolua.cast(obj, "miniui.GButton")
  local item = box:getChild("item")
  local maskControl = item:getController("maskControl")
  maskControl:setSelectedIndex(0)
  local icon = tolua.cast(item:getChild("icon"), "miniui.GLoader")
  local text = item:getChild("text")
  local text_count = item:getChild("text_count")
  local showBanController = item:getController("isBan")
  local showSelectController = item:getController("isSelect")
  showBanController:setSelectedIndex(0)
  showSelectController:setSelectedIndex(0)
  obj:setCustomData(grid)
  obj:setTouchable(false)
  icon:setDraggable(false)
  icon:setVisible(false)
  text:setText("")
  text_count:setText("")
  if idx + 1 <= #self.materialDataList then
    obj:setTouchable(true)
    self.materialItemDataList[grid] = item
    if self.curSelectPropsGridIndex ~= -1 and self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex == grid then
      showSelectController:setSelectedIndex(1)
    end
    if self.EventHaveCount == nil then
      self.EventHaveCount = {}
    end
    if #self.EventHaveCount < idx + 1 then
      table.insert(self.EventHaveCount, idx + 1)
      GetInst("MiniUIEventDispatcher"):addEventListener(box, UIEventType_RollOver, function(obj, context)
        if obj then
          local o = context:getSender()
          if o then
            local grid = obj:getCustomData() or 0
            self.gridTmp = grid
            self.schId = GetInst("MiniUIScheduler"):regGloabel(function()
              if self.gridTmp ~= nil then
                local itemid = ClientBackpack:getGridItem(self.gridTmp)
                if itemid and 0 < itemid then
                  local param = {
                    id = itemid,
                    index = 0,
                    isOutSideCall = false,
                    mousePx = 0,
                    mousePy = 0
                  }
                  if not GetClientInfo():isPC() then
                    param.isOutSideCall = true
                  end
                  if self.schId then
                    SetNewTips(param)
                  end
                end
              end
            end, 0.5, 0)
          end
        end
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(box, UIEventType_RollOut, function(obj, context)
        if self.schId then
          GetInst("MiniUIScheduler"):unreg(self.schId)
          self.schId = nil
        end
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
          self.gridTmp = nil
        end
      end)
    end
    local itemid = ClientBackpack:getGridItem(grid)
    local itemDef = MiniuiGetItemDef(itemid)
    icon:setVisible(true)
    if itemDef == nil then
      icon:setIcon("items/unknown.png")
    else
      icon:setIcon("items/" .. itemDef.Icon .. ".png")
    end
    local count = ClientBackpack:getGridNum(grid)
    if 1 < count then
      text_count:setText(count)
    end
  end
end

function MiniUIMaterialView:_RenderNotHaveMaterialListItem(comp, idx, obj, info)
  local materialId = info.id
  local box = tolua.cast(obj, "miniui.GButton")
  local item = box:getChild("item")
  local maskControl = item:getController("maskControl")
  maskControl:setSelectedIndex(1)
  local icon = tolua.cast(item:getChild("icon"), "miniui.GLoader")
  local text = item:getChild("text")
  local text_count = item:getChild("text_count")
  local showBanController = item:getController("isBan")
  local showSelectController = item:getController("isSelect")
  showBanController:setSelectedIndex(0)
  showSelectController:setSelectedIndex(0)
  local newdata = getNewCustomData(materialId)
  obj:setCustomData(newdata)
  obj:setTouchable(false)
  icon:setDraggable(false)
  icon:setVisible(false)
  text:setText("")
  text_count:setText("")
  if idx + 1 <= #self.materialDataList then
    obj:setTouchable(true)
    self.materialItemDataList[newdata] = item
    if self.curSelectPropsGridIndex ~= -1 and self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex == newdata then
      showSelectController:setSelectedIndex(1)
    end
    if self.EventCount == nil then
      self.EventCount = {}
    end
    if #self.EventCount < idx + 1 then
      table.insert(self.EventCount, idx + 1)
      GetInst("MiniUIEventDispatcher"):addEventListener(box, UIEventType_RollOver, function(obj, context)
        if obj then
          local o = context:getSender()
          if o then
            local grid = obj:getCustomData() or 0
            self.gridTmp = grid
            self.schId_notHave = GetInst("MiniUIScheduler"):regGloabel(function()
              if self.gridTmp ~= nil then
                local itemid = getRealMaterialId(self.gridTmp)
                if itemid and 0 < itemid then
                  local param = {
                    id = itemid,
                    index = 0,
                    isOutSideCall = false,
                    mousePx = 0,
                    mousePy = 0
                  }
                  if not GetClientInfo():isPC() then
                    param.isOutSideCall = true
                  end
                  if self.schId_notHave then
                    SetNewTips(param)
                  end
                end
              end
            end, 0.5, 0)
          end
        end
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(box, UIEventType_RollOut, function(obj, context)
        if self.schId_notHave then
          GetInst("MiniUIScheduler"):unreg(self.schId_notHave)
          self.schId_notHave = nil
        end
        if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
          GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
          self.gridTmp = nil
        end
      end)
    end
    local itemid = materialId
    local itemDef = MiniuiGetItemDef(itemid)
    icon:setVisible(true)
    if itemDef == nil then
      icon:setIcon("items/unknown.png")
    else
      icon:setIcon("items/" .. itemDef.Icon .. ".png")
    end
  end
end

function MiniUIMaterialView:RenderMaterialListItem(comp, idx, obj)
  local info = self.materialDataList[idx + 1]
  if info then
    if info.have then
      self:_RenderHaveMaterial(comp, idx, obj, info)
    else
      self:_RenderNotHaveMaterialListItem(comp, idx, obj, info)
    end
  else
    local box = tolua.cast(obj, "miniui.GButton")
    local item = box:getChild("item")
    local icon = tolua.cast(item:getChild("icon"), "miniui.GLoader")
    local text = item:getChild("text")
    local text_count = item:getChild("text_count")
    local maskControl = item:getController("maskControl")
    maskControl:setSelectedIndex(0)
    local showBanController = item:getController("isBan")
    local showSelectController = item:getController("isSelect")
    showBanController:setSelectedIndex(0)
    showSelectController:setSelectedIndex(0)
    obj:setTouchable(false)
    icon:setDraggable(false)
    icon:setVisible(false)
    text:setText("")
    text_count:setText("")
  end
end

function MiniUIMaterialView:OnClickMaterialItem(content)
  if not RuneSubSystem then
    return
  end
  if self.curSelectPropsGridIndex == -1 then
    return
  end
  local obj = tolua.cast(content:getData(), "miniui.GObject")
  local grid = obj:getCustomData()
  local item = obj:getChild("item")
  local showSelectController = tolua.cast(item, "miniui.GButton"):getController("isSelect")
  if self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex == grid then
    self.selectItemDataList[self.curSelectPropsGridIndex].lastSelectGridIndex = self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex
    self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex = nil
    showSelectController:setSelectedIndex(0)
    return
  end
  showSelectController:setSelectedIndex(1)
  if isNotHaveMaterial(grid) then
    local id = getRealMaterialId(grid)
    if not GetClientInfo():isPC() then
      local param = {
        id = id,
        index = 0,
        isOutSideCall = true,
        mousePx = 0,
        mousePy = 0
      }
      SetNewTips(param)
    elseif GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    end
    self:ShowMaterialDataListItemInfo(obj, grid)
  else
    if 0 < ClientBackpack:getGridItem(grid) and not GetClientInfo():isPC() then
      local itemid = ClientBackpack:getGridItem(grid)
      local param = {
        id = itemid,
        index = 0,
        isOutSideCall = true,
        mousePx = 0,
        mousePy = 0
      }
      SetNewTips(param)
    elseif GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    end
    self:ShowMaterialDataListItemInfo(obj, grid)
  end
  self:ShowMaterialDataListItemInfo(obj, grid)
end

function MiniUIMaterialView:ShowMaterialDataListItemInfo(materialItem, grid_index)
  if self.curSelectPropsGridIndex == -1 then
    return
  end
  if self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex ~= grid_index then
    self.selectItemDataList[self.curSelectPropsGridIndex].lastSelectGridIndex = self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex
    self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex = grid_index
    local lastSelectMaterialItem = self.materialItemDataList[self.selectItemDataList[self.curSelectPropsGridIndex].lastSelectGridIndex]
    if lastSelectMaterialItem then
      local showSelectController = tolua.cast(lastSelectMaterialItem, "miniui.GButton"):getController("isSelect")
      showSelectController:setSelectedIndex(0)
    end
  end
end

function MiniUIMaterialView:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.materialList, UIEventType_ClickItem, function(obj, context)
    self:OnClickMaterialItem(context)
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  end)
  GetInst("MiniUIComponents"):setCallback(self.materialList, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderMaterialListItem(comp, idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.selectBtn, UIEventType_Click, function(obj, context)
    if not self.curSelectPropsGridIndex or not self.selectItemDataList[self.curSelectPropsGridIndex] then
    else
      local id = self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex
      if id and isNotHaveMaterial(id) then
        self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex = self.oldId
      end
    end
    GetInst("MiniUIManager"):HideUI("MiniUIMaterialView")
    if showMaterialFn then
      showMaterialFn(self.selectItemDataList)
    end
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.closeBtn, UIEventType_Click, function(obj, context)
    if not self.curSelectPropsGridIndex or not self.selectItemDataList[self.curSelectPropsGridIndex] then
    else
      local id = self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex
      if id and isNotHaveMaterial(id) then
        self.selectItemDataList[self.curSelectPropsGridIndex].curSelectGridIndex = self.oldId
      end
    end
    GetInst("MiniUIManager"):HideUI("MiniUIMaterialView")
    if showMaterialFn then
      showMaterialFn(self.selectItemDataList)
    end
    if self.schId then
      GetInst("MiniUIScheduler"):unreg(self.schId)
      self.schId = nil
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
      self.gridTmp = nil
    end
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  end)
end

function MiniUIMaterialView:UnRegistEvent()
  GetInst("MiniUIComponents"):clearCallback(self.materialList, "GList.itemRenderer", nil)
end

function MiniUIMaterialView:onRemove()
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  if self.schId_notHave then
    GetInst("MiniUIScheduler"):unreg(self.schId_notHave)
    self.schId_notHave = nil
  end
  self:UnRegistEvent()
end
