local ItemProcessingFrameCtrl = ClassEx("ItemProcessingFrameCtrl", ClassList.UIBaseCtrl)

function ItemProcessingFrameCtrl:Create(param)
  return ClassList.ItemProcessingFrameCtrl.new(param)
end

function ItemProcessingFrameCtrl:Init(param)
  self.super:Init(param)
end

function ItemProcessingFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ItemProcessingFrameCtrl:Refresh()
end

function ItemProcessingFrameCtrl:Reset()
end

function ItemProcessingFrameCtrl:FGUIHandleEvent(eventName)
end

function ItemProcessingFrameCtrl:CheckItemCanMake()
  LuaCraftMgr:resetSavaData()
  local t_leftlist = {}
  self.CanMakeItem = nil
  ClientBackpack:updateProductContainer(PRODUCT_LIST_TWO_INDEX)
  self.ItemMakeData = LuaCraftMgr:getCurCraftList(false)
  for i = 1, #self.ItemMakeData do
    local testC = self.ItemMakeData[i].craftID
    local craftingDef = DefMgr:getCraftingDef(self.ItemMakeData[i].craftID)
    if craftingDef ~= nil then
      table.insert(t_leftlist, self.ItemMakeData[i])
    end
  end
  self.CanMakeItem = t_leftlist
end

function ItemProcessingFrameCtrl:InitView()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(501)
  self.view.widgets.mainTitle:setText(GetS(808))
  self.view.widgets.text_up:setText(GetS(3007))
  self.view.widgets.text_right:setText(GetS(1233))
  self.view.widgets.result_name:setText("")
  self.view.widgets.btn_title:setText(GetS(3084))
  self.view.widgets.inputtext:setText("1")
  for i = 1, 6 do
    local text_up = self.view.widgets.materialGrids[i]:getChild("text_up")
    local icon = self.view.widgets.materialGrids[i]:getChild("icon")
    local icon_text = icon:getChild("text")
    text_up:setText("")
    icon_text:setText("")
  end
  self.view.widgets.mainMainlist_01:setNumItems(100)
end

function ItemProcessingFrameCtrl:RenderMainlist(idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  if self.CanMakeItem == nil then
    return
  end
  local icon = obj:getChild("loader_item")
  local num = obj:getChild("text_up")
  local img_cover = obj:getChild("img_cover")
  local text_id = obj:getChild("text_id")
  local count = 0
  local itemid = 0
  if idx + 1 <= #self.CanMakeItem then
    itemid = self.CanMakeItem[idx + 1].resultID
    count = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, self.CanMakeItem[idx + 1].craftID)
    local crafDef = DefMgr:getCraftingDef(self.CanMakeItem[idx + 1].craftID, false, false)
    local itemNum = crafDef.ResultCount * count
    count = itemNum
  end
  if img_cover ~= nil then
    img_cover:setVisible(false)
  end
  if 0 < itemid then
    table.insert(self.ItemList, obj)
    text_id:setText(tostring(itemid))
    if icon then
      icon:setVisible(true)
      icon:setGrayed(false)
    end
    local tex = MiniuiGetModelIconParams(itemid)
    if tex then
      icon:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(itemid)
      if tex then
        icon:setTexture(tex)
      end
    end
    if 1 <= count then
      num:setVisible(true)
      num:setText(tostring(count))
    else
      num:setText("")
      icon:setGrayed(true)
    end
  else
    num:setText("")
    icon:setVisible(false)
    text_id:setText("0")
  end
  obj:setCustomData(idx)
end

function ItemProcessingFrameCtrl:ReplaceItemIdToItemNameAndIcon(InputStr)
  if InputStr ~= nil and InputStr ~= "" then
    local desc = InputStr
    local _, count = desc:gsub("%@item%_", "")
    local resultDesc = desc
    if 0 < count then
      for i = 1, count do
        local _, resultCount = resultDesc:gsub("%@item%_", "")
        if 0 < resultCount then
          local itemIdString = resultDesc:match("%@item%_.-%#")
          if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
            local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
            local itemDef = ItemDefCsv:get(itemId)
            local num = i
            local repleaseName = itemDef and itemDef.Name or ""
            local str_tmp = string.format("<input type='button'  name='%s' width='30' height='30' />", "DescBtn_" .. itemId .. "_" .. num)
            table.insert(self.allBtnName, "DescBtn_" .. itemId .. "_" .. num)
            repleaseName = " " .. str_tmp .. "%#c0aba1d" .. "  " .. repleaseName .. "%#n"
            local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName, 1)
            resultDesc = repleaseDesc
          end
        end
      end
    end
    return resultDesc
  end
  return ""
end

function ItemProcessingFrameCtrl:refreshClickItemUp(itemid, idx)
  for i = 1, 6 do
    local iconMain = self.view.widgets.materialGrids[i]:getChild("icon")
    local text_up = self.view.widgets.materialGrids[i]:getChild("text_up")
    local icon = iconMain:getChild("icon")
    local num = iconMain:getChild("text")
    local text_id = self.view.widgets.materialGrids[i]:getChild("text_id")
    text_up:setText("")
    num:setText("")
    text_id:setText("0")
    icon:setVisible(false)
  end
  if itemid <= 0 and idx < 0 then
    return
  end
  for i = 1, #self.CanMakeItem[idx + 1].materials do
    local iconMain = self.view.widgets.materialGrids[i]:getChild("icon")
    local text_up = self.view.widgets.materialGrids[i]:getChild("text_up")
    local icon = iconMain:getChild("icon")
    local num = iconMain:getChild("text")
    local text_id = self.view.widgets.materialGrids[i]:getChild("text_id")
    local itemUpId = self.CanMakeItem[idx + 1].materials[i].id
    local needCount = self.CanMakeItem[idx + 1].materials[i].count
    local num_text = tonumber(self.view.widgets.inputtext:getText()) or 1
    needCount = needCount * num_text
    if 0 < itemUpId then
      text_id:setText(tostring(itemUpId))
      if 1 <= needCount then
        num:setVisible(true)
        local count = ClientBackpack:getItemCountInNormalPack(itemUpId)
        local enough = needCount <= count
        local replaceString = ""
        local isGroup = false
        local craftingId = self.CanMakeItem[idx + 1].craftID
        if 0 < craftingId then
          local def = DefMgr:getCraftingDef(craftingId)
          if def and def.IsGroup then
            isGroup = true
          end
        end
        if not enough then
          local start = 1
          local replaceItemID
          local itemDef = ItemDefCsv:get(itemUpId)
          if itemDef then
            local groupNum = LuaCraftMgr and LuaCraftMgr:getSameGroupItemNum(itemDef.ItemGroup) or CraftHelper:GetSameGroupItemNum(itemDef.ItemGroup)
            for i = start + 1, groupNum do
              local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
              count = ClientBackpack:getItemCountInNormalPack(tempId) + count
              if 0 < count then
                start = i
                replaceItemID = tempId
              end
            end
            if not replaceItemID then
              for i = 1, start do
                local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
                count = ClientBackpack:getItemCountInNormalPack(tempId) + count
                if 0 < count then
                  start = i
                  replaceItemID = tempId
                end
              end
            end
          end
          if replaceItemID then
            if needCount <= count then
              replaceString = "[color=#00BA1D]" .. count .. "[/color]/" .. needCount
            else
              replaceString = "[color=#FF3D2B]" .. count .. "[/color]/" .. needCount
              self.lackName = itemDef.Name
            end
          else
            replaceString = "[color=#FF3D2B]" .. count .. "[/color]/" .. needCount
            self.lackName = itemDef.Name
          end
        else
          replaceString = "[color=#00BA1D]" .. count .. "[/color]/" .. needCount
        end
        num:setText(GenerateUBBStr(replaceString))
      else
        num:setText("")
      end
      if icon then
        icon:setVisible(true)
      end
      local tex = MiniuiGetModelIconParams(itemUpId)
      if tex then
        icon:setTexture(tex)
      else
        tex = MiniuiGetItemIconTexture(itemUpId)
        if tex then
          icon:setTexture(tex)
        end
      end
      local itemDef = ItemDefCsv:get(itemUpId)
      if itemDef ~= nil then
        text_up:setVisible(true)
        text_up:setText(GenerateUBBStr(itemDef.Name))
      end
    else
      num:setText("")
      icon:setVisible(false)
    end
  end
end

function ItemProcessingFrameCtrl:refreshClickItemDown(itemid, idx)
  local icon = self.view.widgets.item_down:getChild("loader_item")
  local num = self.view.widgets.item_down:getChild("text_up")
  local text_id = self.view.widgets.item_down:getChild("text_id")
  local count = 0
  if itemid <= 0 and idx < 0 then
    num:setText("")
    icon:setVisible(false)
    text_id:setText("0")
    return
  end
  if 0 < idx + 1 and idx + 1 <= #self.CanMakeItem then
    local crafDef = DefMgr:getCraftingDef(self.CanMakeItem[idx + 1].craftID, false, false)
    count = crafDef.ResultCount
  end
  if 0 < itemid then
    text_id:setText(tostring(itemid))
    if 1 <= count then
      num:setVisible(true)
      num:setText(tostring(count))
    else
      num:setText("")
    end
    if icon then
      icon:setVisible(true)
    end
    local tex = MiniuiGetModelIconParams(itemid)
    if tex then
      icon:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(itemid)
      if tex then
        icon:setTexture(tex)
      end
    end
    local itemDef = ItemDefCsv:get(itemid)
    if itemDef ~= nil then
      self.view.widgets.result_name:setVisible(true)
      self.view.widgets.result_name:setText(GenerateUBBStr(itemDef.Name))
      self.allBtnName = {}
      local repleaseString = self:ReplaceItemIdToItemNameAndIcon(itemDef.Desc .. "\n" .. itemDef.GetWay)
      self.view.widgets.result_desc:setText(GenerateUBBStr(repleaseString))
      self:setAllIconBtn()
    end
  else
    num:setText("")
    icon:setVisible(false)
  end
end

function ItemProcessingFrameCtrl:setAllIconBtn()
  if #self.allBtnName >= 1 then
    for i = 1, #self.allBtnName do
      local btnName = self.allBtnName[i]
      local pos_beg = 1
      local pos_end = string.find(btnName, "_")
      local itemid = 0
      local num = 0
      if pos_end ~= nil then
        pos_beg = pos_end + 1
        pos_end = string.find(btnName, "_", pos_beg)
        itemid = tonumber(string.sub(btnName, pos_beg, pos_end - 1), 10)
        pos_beg = pos_end + 1
        num = tonumber(string.sub(btnName, pos_beg), 10)
      end
      local btnObj = self.view.widgets.result_desc:getHtmlUIObject(btnName)
      local tmpBottom = UIPackage:createObject("adventure", "newItemTipsFrame_itemBtn")
      btnObj:addChild(tmpBottom)
      btnObj:retain()
      local btn_info = btnObj:getChild("")
      GetInst("MiniUIEventDispatcher"):addEventListener(btn_info, UIEventType_Click, function(obj, context)
        local text_id_obj = obj:getChild("text_id")
        local itemid = tonumber(text_id_obj:getText())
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
        SetNewTips(param)
      end)
      local icon = btn_info:getChild("icon")
      local text_id = btn_info:getChild("text_id")
      text_id:setText(itemid)
      if icon ~= nil then
        local tex = MiniuiGetModelIconParams(itemid)
        if tex then
          icon:setTexture(tex)
        else
          tex = MiniuiGetItemIconTexture(itemid)
          if tex then
            icon:setTexture(tex)
          end
        end
        icon:setVisible(true)
      end
    end
  end
end

function ItemProcessingFrameCtrl:mainListClickItem(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local obj = tolua.cast(context:getData(), "miniui.GComponent")
  local clickIndex = itemNode:getCustomData() or 0
  if clickIndex + 1 > #self.CanMakeItem then
    return
  end
  if self.ClickItemIdx ~= -1 and self.ItemList ~= nil and self.ItemList[self.ClickItemIdx + 1] ~= nil then
    local img_cover = self.ItemList[self.ClickItemIdx + 1]:getChild("img_cover")
    if img_cover ~= nil then
      img_cover:setVisible(false)
    end
  end
  self.ClickItemIdx = clickIndex
  local img_cover = obj:getChild("img_cover")
  if img_cover ~= nil then
    img_cover:setVisible(true)
  end
  local itemid = self.CanMakeItem[clickIndex + 1].resultID
  self.view.widgets.inputtext:setText("1")
  self:refreshClickItemDown(itemid, clickIndex)
  self:refreshClickItemUp(itemid, clickIndex)
end

function ItemProcessingFrameCtrl:CheckEnoughItem(item)
  if item.minNum <= 0 then
    if self.lackName then
      return false, self.lackName
    end
    local list = item.materials
    for index, value in ipairs(list) do
      local bagCount = ClientBackpack:getItemCountInNormalPack(value.id)
      if bagCount < value.count then
        local item = ItemDefCsv:get(value.id)
        local name = item.Name
        return false, name
      end
    end
  end
  return true
end

function ItemProcessingFrameCtrl:onMakeBtnClick(obj, context)
  if not self.ClickItemIdx or self.ClickItemIdx == -1 then
    return
  end
  if not self.CanMakeItem then
    return
  end
  local itemid = self.CanMakeItem[self.ClickItemIdx + 1].resultID
  local craftingId = self.CanMakeItem[self.ClickItemIdx + 1].craftID
  local crafDef = DefMgr:getCraftingDef(craftingId, false, false)
  if not crafDef then
    return
  end
  local isUnlock, _, strID = isItemUnlockByItemId(crafDef.ResultID, true)
  if not isUnlock then
    ShowGameTips(GetS(strID), 1)
    return
  end
  local canMake, lackItem = self:CheckEnoughItem(self.CanMakeItem[self.ClickItemIdx + 1])
  if not canMake then
    local text = GetS(61, lackItem)
    ShowGameTips(text, 2)
    GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
    return
  end
  local num = tonumber(self.view.widgets.inputtext:getText()) or 1
  self.makeNum = num
  CurMainPlayer:craftItem(craftingId, num)
  self:CheckItemCanMake()
  self.ClickItemIdx = -1
  self:refreshClickItemDown(-1, -1)
  self:refreshClickItemUp(-1, -1)
  self.view.widgets.result_desc:setText("")
  self.view.widgets.result_name:setText("")
  self.view.widgets.inputtext:setText("1")
  local item = ItemDefCsv:get(itemid)
  local itemName = item.Name
  local itemNum = crafDef.ResultCount * num
  local text = GetS(62, itemName, itemNum)
  ShowGameTips(text, 1)
  GetMusicManager():PlaySound2D("sounds/ui/info/crafting_success.ogg", 1)
  if self.MainListObj then
    for i = 1, #self.MainListObj do
      self:RenderMainlist(i - 1, self.MainListObj[i])
    end
  end
  for i = 1, #self.CanMakeItem do
    if itemid == self.CanMakeItem[i].resultID and self.ItemList[i] then
      self:refreshClickItemDown(itemid, i - 1)
      self:refreshClickItemUp(itemid, i - 1)
      self.ClickItemIdx = i - 1
      local img_cover = self.ItemList[i]:getChild("img_cover")
      if img_cover ~= nil then
        img_cover:setVisible(true)
      end
      break
    end
  end
  if IsKeyPropComposeItem and IsKeyPropComposeItem(itemid) then
    local param = {}
    local ret, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
    local tb = {}
    tb.standby1 = standby1
    tb.standby2 = standby2
    tb.standby3 = standby3
    tb.game_session_id = get_game_session_id()
    tb.cid = param.tureWorldId
    tb.ctype = param.ctype
    tb.extra_id_type = "prop"
    tb.extra_id = tostring(itemid)
    standReportEvent("1003", "SURVIVAL_MODE_INFO", "KeyPropCompose", "success", tb)
  end
end

function ItemProcessingFrameCtrl:onMakeNumClick(obj, context, type)
  if not self.ClickItemIdx or self.ClickItemIdx == -1 then
    return
  end
  local num = tonumber(self.view.widgets.inputtext:getText()) or 1
  local craftingId = self.CanMakeItem[self.ClickItemIdx + 1].craftID
  local crafDef = DefMgr:getCraftingDef(craftingId, false, false)
  local canMakeNum = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  self.makeNum = num
  if type == 0 then
    if 1 < num then
      num = num - 1
      self.view.widgets.inputtext:setText(tostring(num))
      self.makeNum = num
    end
  elseif type == 1 then
    local max = canMakeNum
    if self.ClickItemIdx > -1 and self.MainListObj then
      local text_up = self.MainListObj[self.ClickItemIdx + 1]:getChild("text_up")
      if text_up and num < max then
        num = num + 1
        self.view.widgets.inputtext:setText(tostring(num))
        self.makeNum = num
      end
    end
  elseif type == 2 then
    local max = canMakeNum
    if self.ClickItemIdx > -1 and self.MainListObj then
      local text_up = self.MainListObj[self.ClickItemIdx + 1]:getChild("text_up")
      if text_up then
        if max <= 0 then
          max = 1
        end
        self.view.widgets.inputtext:setText(tostring(max))
        self.makeNum = max
      end
    end
  end
  local text_up_num = self.view.widgets.item_down:getChild("text_up")
  if crafDef and text_up_num then
    text_up_num:setText(tostring(self.makeNum * crafDef.ResultCount))
  end
  self:refreshClickItemUp(craftingId, self.ClickItemIdx)
end

function ItemProcessingFrameCtrl:onInputTextExit(obj, context)
  if not self.ClickItemIdx or self.ClickItemIdx == -1 then
    return
  end
  local num = tonumber(self.view.widgets.inputtext:getText()) or 1
  local craftingId = self.CanMakeItem[self.ClickItemIdx + 1].craftID
  local canMakeNum = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  local crafDef = DefMgr:getCraftingDef(craftingId, false, false)
  if num < 1 then
    num = 1
  end
  if canMakeNum >= num then
    self.view.widgets.inputtext:setText(tostring(num))
    self.makeNum = num
  else
    self.view.widgets.inputtext:setText(tostring(canMakeNum))
    self.makeNum = canMakeNum
  end
  local text_up_num = self.view.widgets.item_down:getChild("text_up")
  if crafDef and text_up_num then
    text_up_num:setText(tostring(self.makeNum * crafDef.ResultCount))
  end
  self:refreshClickItemUp(craftingId, self.ClickItemIdx)
end

function ItemProcessingFrameCtrl:InitRoll()
  for i = 1, #self.MainListObj do
    local obj = tolua.cast(self.MainListObj[i], "miniui.GComponent")
    self:SetRoll(obj)
  end
  self:SetRoll(self.view.widgets.item_down)
  for i = 1, 6 do
    self:SetRoll(self.view.widgets.materialGrids[i])
  end
end

function ItemProcessingFrameCtrl:SetRoll(obj)
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOver, function(obj, context)
    self.schId = GetInst("MiniUIScheduler"):regGloabel(function()
      local text_id
      if not GetInst("MiniUIManager"):IsShown("ItemProcessingFrameAutoGen") then
        return
      end
      local obj_tmp = tolua.cast(obj, "miniui.GComponent")
      if not obj_tmp then
        return
      end
      if obj then
        text_id = obj:getChild("text_id")
      end
      if text_id then
        local itemid = tonumber(text_id:getText())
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
          SetNewTips(param)
        end
      end
    end, 0.5, 0)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RollOut, function(obj, context)
    if self.schId then
      GetInst("MiniUIScheduler"):unreg(self.schId)
      self.schId = nil
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown == false then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    end
  end)
end
