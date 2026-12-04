local furnaceOxygenFrameCtrl = Class("furnaceOxygenFrameCtrl", ClassList.UIBaseCtrl)

function furnaceOxygenFrameCtrl:Create(param)
  return ClassList.furnaceOxygenFrameCtrl.new(param)
end

function furnaceOxygenFrameCtrl:Init(param)
  self.super:Init(param)
end

function furnaceOxygenFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function furnaceOxygenFrameCtrl:Refresh()
  self.super:Refresh()
end

function furnaceOxygenFrameCtrl:Reset()
  self.super:Reset()
end

function furnaceOxygenFrameCtrl:updateFurnaceOxyMaterial()
  local t_furnaceStuff = {}
  local t_furnaceFuel = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
    if furnaceDef ~= nil then
      if furnaceDef.Heat > 0 then
        table.insert(t_furnaceFuel, grid_index)
      end
      if 0 < furnaceDef.Type and 0 < furnaceDef.OxyValue then
        table.insert(t_furnaceStuff, grid_index)
      end
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
    if furnaceDef ~= nil then
      if furnaceDef.Heat > 0 then
        table.insert(t_furnaceFuel, grid_index)
      end
      if 0 < furnaceDef.Type and 0 < furnaceDef.OxyValue then
        table.insert(t_furnaceStuff, grid_index)
      end
    end
  end
  self.furnaceStuff = t_furnaceStuff
  self.furnaceFuel = t_furnaceFuel
end

function furnaceOxygenFrameCtrl:RenderList(idx, obj, isUp)
  obj = tolua.cast(obj, "miniui.GComponent")
  local item = obj
  local icon = item:getChild("icon")
  local num = item:getChild("text_count")
  local showActivateController = item:getController("isActivate")
  showActivateController:setSelectedIndex(0)
  local loader_icon = item:getChild("loader_icon")
  loader_icon:setIcon("ui/mobile/effect/juese_gezi05.png")
  local equip_dur = item:getChild("duration_bar")
  if isUp == true then
    if 0 < #self.furnaceStuff and self.furnaceStuff[idx + 1] then
      local num_box = ClientBackpack:getGridNum(self.furnaceStuff[idx + 1])
      local itemId = ClientBackpack:getGridItem(self.furnaceStuff[idx + 1])
      if 0 < itemId then
        if 1 < num_box then
          num:setVisible(true)
          num:setText(tostring(num_box))
        else
          num:setText("")
        end
        if icon then
          icon:setVisible(true)
        end
        local tex = MiniuiGetModelIconParams(itemId)
        if tex then
          icon:setTexture(tex)
        else
          tex = MiniuiGetItemIconTexture(itemId)
          if tex then
            icon:setTexture(tex)
          end
        end
        local runeCount = ClientBackpack:getRuneNum(self.furnaceStuff[idx + 1])
        if 0 < runeCount then
          showActivateController:setSelectedIndex(1)
        else
          showActivateController:setSelectedIndex(0)
        end
        local userdata_str = ClientBackpack:getGridUserdataStr(self.furnaceStuff[idx + 1]) or ""
        if IsDyeableBlockLua(itemId) and userdata_str ~= "" then
          local defaultid = GetDefaultBlockId(itemId)
          MiniuiSetItemIcon(defaultid, icon, userdata_str)
          local tempr = 255
          local tempg = 255
          local tempb = 255
          local color = GetColorFromBlockInfo(defaultid, userdata_str)
          if color ~= -1 or color ~= 0 then
            tempb = color % 256
            tempg = color / 256 % 256
            tempr = color / 65536 % 256
            icon:setColor({
              r = tempr,
              g = tempg,
              b = tempb
            })
          end
        else
          if itemId == ITEM_LETTERS and 0 < string.len(userdata_str) then
            itemId = ITEM_LETTERS_USED
          end
          MiniuiSetItemIcon(itemId, icon, userdata_str)
          icon:setColor({
            r = 255,
            g = 255,
            b = 255
          })
        end
      else
        num:setText("")
        icon:setVisible(false)
        equip_dur:setVisible(false)
      end
    else
      num:setText("")
      icon:setVisible(false)
      equip_dur:setVisible(false)
    end
  elseif isUp == false then
    if 0 < #self.furnaceFuel and self.furnaceFuel[idx + 1] then
      local num_box = ClientBackpack:getGridNum(self.furnaceFuel[idx + 1])
      local itemId = ClientBackpack:getGridItem(self.furnaceFuel[idx + 1])
      if 0 < itemId then
        if 1 < num_box then
          num:setVisible(true)
          num:setText(tostring(num_box))
        else
          num:setText("")
        end
        if icon then
          icon:setVisible(true)
        end
        local tex = MiniuiGetModelIconParams(itemId)
        if tex then
          icon:setTexture(tex)
        else
          tex = MiniuiGetItemIconTexture(itemId)
          if tex then
            icon:setTexture(tex)
          end
        end
        local runeCount = ClientBackpack:getRuneNum(self.furnaceFuel[idx + 1])
        if 0 < runeCount then
          showActivateController:setSelectedIndex(1)
        else
          showActivateController:setSelectedIndex(0)
        end
        local userdata_str = ClientBackpack:getGridUserdataStr(self.furnaceFuel[idx + 1]) or ""
        if IsDyeableBlockLua(itemId) and userdata_str ~= "" then
          local defaultid = GetDefaultBlockId(itemId)
          MiniuiSetItemIcon(defaultid, icon, userdata_str)
          local tempr = 255
          local tempg = 255
          local tempb = 255
          local color = GetColorFromBlockInfo(defaultid, userdata_str)
          if color ~= -1 or color ~= 0 then
            tempb = color % 256
            tempg = color / 256 % 256
            tempr = color / 65536 % 256
            icon:setColor({
              r = tempr,
              g = tempg,
              b = tempb
            })
          end
        else
          if itemId == ITEM_LETTERS and 0 < string.len(userdata_str) then
            itemId = ITEM_LETTERS_USED
          end
          MiniuiSetItemIcon(itemId, icon, userdata_str)
          icon:setColor({
            r = 255,
            g = 255,
            b = 255
          })
        end
      else
        num:setText("")
        icon:setVisible(false)
        equip_dur:setVisible(false)
      end
    else
      num:setText("")
      icon:setVisible(false)
      equip_dur:setVisible(false)
    end
  else
    num:setText("")
    icon:setVisible(false)
    equip_dur:setVisible(false)
  end
  obj:setCustomData(idx)
end

function furnaceOxygenFrameCtrl:UpdateFurnanceContent(grid_index, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local item = obj
  local icon = item:getChild("icon")
  local num = item:getChild("text_count")
  local showActivateController = item:getController("isActivate")
  showActivateController:setSelectedIndex(0)
  local loader_icon = item:getChild("loader_icon")
  loader_icon:setIcon("ui/mobile/effect/juese_gezi05.png")
  local equip_dur = item:getChild("duration_bar")
  local num_box = ClientBackpack:getGridNum(grid_index)
  local itemId = ClientBackpack:getGridItem(grid_index)
  if 0 < itemId then
    if 1 < num_box then
      num:setVisible(true)
      num:setText(tostring(num_box))
    else
      num:setText("")
    end
    if icon then
      icon:setVisible(true)
    end
    local tex = MiniuiGetModelIconParams(itemId)
    if tex then
      icon:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(itemId)
      if tex then
        icon:setTexture(tex)
      end
    end
    local runeCount = ClientBackpack:getRuneNum(grid_index)
    if 0 < runeCount then
      showActivateController:setSelectedIndex(1)
    else
      showActivateController:setSelectedIndex(0)
    end
    local userdata_str = ClientBackpack:getGridUserdataStr(grid_index) or ""
    if IsDyeableBlockLua(itemId) and userdata_str ~= "" then
      local defaultid = GetDefaultBlockId(itemId)
      MiniuiSetItemIcon(defaultid, icon, userdata_str)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local color = GetColorFromBlockInfo(defaultid, userdata_str)
      if color ~= -1 or color ~= 0 then
        tempb = color % 256
        tempg = color / 256 % 256
        tempr = color / 65536 % 256
        icon:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      end
    else
      if itemId == ITEM_LETTERS and 0 < string.len(userdata_str) then
        itemId = ITEM_LETTERS_USED
      end
      MiniuiSetItemIcon(itemId, icon, userdata_str)
      icon:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
  else
    num:setText("")
    icon:setVisible(false)
    equip_dur:setVisible(false)
  end
  obj:setCustomData(grid_index)
end

function furnaceOxygenFrameCtrl:RenderBox()
  self:UpdateFurnanceContent(FURNACE_OXY_START_INDEX, self.view.widgets.item_box_up)
  self:UpdateFurnanceContent(FURNACE_OXY_START_INDEX + 1, self.view.widgets.item_box_down)
end

function furnaceOxygenFrameCtrl:updateAllBox()
  if self.UpObj then
    for i = 1, #self.UpObj do
      self:RenderList(i - 1, self.UpObj[i], true)
    end
  end
  if self.DownObj then
    for i = 1, #self.DownObj do
      self:RenderList(i - 1, self.DownObj[i], false)
    end
  end
  self:RenderBox()
end

function furnaceOxygenFrameCtrl:putItemIntoBackPack(item_index)
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if itemId == 0 then
      CurMainPlayer:swapItem(grid_index, item_index)
      return true
    end
  end
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if itemId == 0 then
      CurMainPlayer:swapItem(grid_index, item_index)
      return true
    end
  end
  return false
end

function furnaceOxygenFrameCtrl:BoxOnClick(obj, isUp)
  local grid_index = FURNACE_OXY_START_INDEX
  if isUp == true then
    grid_index = FURNACE_OXY_START_INDEX
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
      local havePlace = self:putItemIntoBackPack(grid_index) or false
      if havePlace == false then
        CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
      end
    end
  elseif isUp == false then
    grid_index = FURNACE_OXY_START_INDEX + 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
      local havePlace = self:putItemIntoBackPack(grid_index) or false
      if havePlace == false then
        CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
      end
    end
  end
  self:onGameEvent()
end

function furnaceOxygenFrameCtrl:ListOnClick(obj, context, isUp)
  local obj = tolua.cast(context:getData(), "miniui.GComponent")
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local clickIndex = itemNode:getCustomData() or 0
  local grid_index = 0
  if isUp == true then
    grid_index = self.furnaceStuff[clickIndex + 1]
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
      CurMainPlayer:swapItem(grid_index, FURNACE_OXY_START_INDEX)
    end
  elseif isUp == false then
    grid_index = self.furnaceFuel[clickIndex + 1]
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
      CurMainPlayer:swapItem(grid_index, FURNACE_OXY_START_INDEX + 1)
    end
  end
  self:onGameEvent()
end

function furnaceOxygenFrameCtrl:onClose()
  self.UpObj = {}
  self.DownObj = {}
  if self.BackPackAttribChangeEvent then
    UnsubscribeGameEvent(nil, GameEventType.BackPackAttribChange, self.BackPackAttribChangeEvent)
  end
  if self.BackPackChangeEvent then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.BackPackChangeEvent)
  end
  ShowMainFrame()
  GetInst("MiniUIManager"):CloseUI("furnaceOxygenFrameAutoGen")
end

function furnaceOxygenFrameCtrl:onGameEvent(arg1)
  if self.view ~= nil and self.view.widgets ~= nil and OpenContainer ~= nil then
    if self.view.widgets.icon_fire_up then
      self.view.widgets.icon_fire_up:setFillAmount(OpenContainer:getAttrib(0))
      self.view.widgets.img_arrow_orange:setFillAmount(OpenContainer:getAttrib(1))
      local oxyValue = OpenContainer:getAttrib(2)
      local valueTxt = "" .. oxyValue .. "/300"
      local OxyDegree = OpenContainer:getAttrib(3)
      self.view.widgets.text_oxy_num:setText(valueTxt)
      self.view.widgets.bkg_blue_bar:setHeight(oxyValue)
    end
    local bIsExisted = OpenContainer:getAttrib(4)
  end
  self:updateFurnaceOxyMaterial()
  self:updateAllBox()
end

function furnaceOxygenFrameCtrl:Remove()
  self.super:Reset()
end

function furnaceOxygenFrameCtrl:FGUIHandleEvent(eventName)
end
