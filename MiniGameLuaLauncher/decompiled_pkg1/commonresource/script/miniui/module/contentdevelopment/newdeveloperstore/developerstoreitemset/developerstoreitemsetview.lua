local DeveloperStoreItemSetView = Class("DeveloperStoreItemSetView", ClassList.UIBaseView)

function DeveloperStoreItemSetView:Create(param)
  return ClassList.DeveloperStoreItemSetView.new(param)
end

function DeveloperStoreItemSetView:Init(param)
  self.super:Init(param)
  self.root = param.root
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameLevel(1020)
  self.listRulesCells = {}
end

function DeveloperStoreItemSetView:InitView()
  self.ctrl = GetInst("MiniUIManager"):GetCtrl("DeveloperStoreItemSet")
  self.safety_check_tips = self.root:getChildByPath("n1.safety_check_tips")
  self:HideSafetyCheckTips()
end

function DeveloperStoreItemSetView:ShowSafetyCheckTips(content, pos)
  self.safety_check_tips:setVisible(true)
  local title = self.safety_check_tips:getChild("title")
  title:setText(content)
  local offset = {x = -8, y = 38}
  local localPos = self.root:getChild("n1"):localToGlobal({0, 0})
  self.safety_check_tips:setPosition(pos.x - localPos.x + offset.x, pos.y - localPos.y + offset.y)
end

function DeveloperStoreItemSetView:HideSafetyCheckTips()
  self.safety_check_tips:setVisible(false)
end

function DeveloperStoreItemSetView:RefreshCurSetItemView(itemData)
  local btn_add = self.root:getChildByPath("n1.btn_set_item_add")
  local icon_add = self.root:getChildByPath("n1.btn_set_item_add.icon_add")
  local icon = self.root:getChildByPath("n1.set_item_icon")
  local name = self.root:getChildByPath("n1.set_item_name")
  local desc = self.root:getChildByPath("n1.set_item_desc")
  local id = itemData.id
  desc:setTouchable(false)
  if id then
    local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
    if itemDef then
      icon_add:setVisible(false)
      icon:setVisible(true)
      name:setVisible(true)
      desc:setVisible(true)
      local maxWidth = 240
      local nameTxt = GenerateUBBStr(itemDef.Name)
      local adTxt = self:GetAdjustTxt(name, nameTxt, maxWidth)
      name:setText(adTxt)
      MiniuiSetItemIcon(id, icon)
      local descStr = ""
      if not itemDef.Desc or itemDef.Desc == "" then
        local txt = "#c646464" .. GetS(23184) .. "#n"
        descStr = GenerateUBBStr(txt)
      else
        descStr = GenerateUBBStr(ReplaceItemIdToItemName(itemDef.Desc))
      end
      if Utf8StringLen(descStr) > 80 then
        descStr = Utf8StringSub(descStr, 80) .. "..."
      end
      desc:setText(descStr)
    end
  else
    icon_add:setVisible(true)
    icon:setVisible(false)
    name:setVisible(false)
    desc:setVisible(false)
  end
  self.ctrl:RigisterClickEvent(btn_add, UIEventType_Click, function(obj, context)
    if self.ctrl and self.ctrl.OpenSelectedItemView then
      self.ctrl:OpenSelectedItemView()
    end
  end)
end

function DeveloperStoreItemSetView:GetAdjustTxt(obj, srcTxt, maxWidth)
  local mode = obj:getAutoSize()
  if mode ~= 1 then
    return srcTxt
  end
  obj:setText(srcTxt)
  local srcTxt_width = obj:getTextSize().width
  if srcTxt_width <= 0 or maxWidth >= srcTxt_width then
    return srcTxt
  end
  local finalLen = math.floor(maxWidth / srcTxt_width * Utf8StringLen(srcTxt))
  finalLen = finalLen - 3
  local str = Utf8StringSub(srcTxt, finalLen)
  str = str .. "..."
  return str
end

function DeveloperStoreItemSetView:RefreshListRule(listData)
  self.listRulesCells = {}
  local list = self.root:getChildByPath("n1.list_rule")
  local showTypeTbl = self.ctrl:GetShowTypeTbl()
  GetInst("MiniUIComponents"):clearCallback(list, "GList.itemRenderer")
  GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
    idx = idx + 1
    local data = listData[idx]
    local item = tolua.cast(obj, "miniui.GComponent")
    local controller = item:getController("type")
    local title = item:getChild("title")
    table.insert(self.listRulesCells, item)
    if data.title then
      title:setText(data.title)
      if data.title_callback then
        title:setText("  [color=#3D4546]<html><a href='EVENT_MSG_DETAIL'>" .. data.title .. "</a></html>[/color]")
        self.ctrl:RigisterClickEvent(title, UIEventType_ClickLink, function(obj, context)
          data.title_callback(obj, context)
        end)
      end
    end
    controller:setSelectedIndex(data.type)
    if data.type == showTypeTbl.normal then
      local btn_select = item:getChild("btn_select")
      btn_select:setTitle(data.btnTitle)
      local bg_normal_list = item:getChild("bg_normal_list")
      local list_normal_item = item:getChild("list_normal_item")
      self.ctrl:RigisterClickEvent(btn_select, UIEventType_Click, function(obj, context)
        if data.callback then
          data.callback(bg_normal_list, list_normal_item)
        end
      end)
      local listData = data.listData
      local defaultSelect = data.defaultSelect or 1
      GetInst("MiniUIComponents"):clearCallback(list_normal_item, "GList.itemRenderer")
      if listData and type(listData.itemData) == "table" and next(listData.itemData) then
        GetInst("MiniUIComponents"):setCallback(list_normal_item, "GList.itemRenderer", function(comp, idx, obj)
          local tidx = idx + 1
          local subData = listData.itemData[tidx]
          local subItem = tolua.cast(obj, "miniui.GButton")
          local title = subItem:getChild("title")
          title:setText(subData.title or "")
          subItem:setSelected(defaultSelect == tidx)
          if isAbroadEvn() and get_game_lang() ~= 0 and get_game_lang() ~= 2 then
            title:setFontSize(18)
          end
          self.ctrl:RigisterClickEvent(subItem, UIEventType_Click, function(obj, context)
            bg_normal_list:setVisible(false)
            list_normal_item:setVisible(false)
            btn_select:setTitle(subData.title)
            for i, v in ipairs(self.listRulesCells) do
              local v_bg_normal_list = v:getChild("bg_normal_list")
              local v_list_normal_item = v:getChild("list_normal_item")
              v_bg_normal_list:setVisible(false)
              v_list_normal_item:setVisible(false)
            end
            if subData.callback then
              subData.callback(obj, context, tidx, subData)
            end
          end)
        end)
        list_normal_item:setNumItems(#listData.itemData)
        list_normal_item:resizeToFit(list_normal_item:getNumItems())
      else
        bg_normal_list:setVisible(false)
        list_normal_item:setVisible(false)
      end
    elseif data.type == showTypeTbl.input_num or data.type == showTypeTbl.input_num_unit then
      local input_num = item:getChild("input_num")
      local input_unit_label = item:getChild("input_unit_label")
      
      local function setInputNumValue(value)
        value = math.ceil(tonumber(value) or 1)
        value = math.max(value, data.min)
        value = math.min(value, data.max)
        input_num:setText(value)
        input_unit_label:setText(data.unit or "")
      end
      
      setInputNumValue(data.default_value or 1)
      self.ctrl:RigisterClickEvent(input_num, UIEventType_LostFocus, function(obj, context)
        setInputNumValue(input_num:getText())
        if data.callback then
          data.callback(input_num, context)
        end
      end)
    elseif data.type == showTypeTbl.switch then
      local btn_switch = item:getChild("btn_switch")
      btn_switch:setSelected(data.default_open)
      self.ctrl:RigisterClickEvent(btn_switch, UIEventType_Click, function(obj, context)
        if data.callback then
          data.callback(obj, context)
        end
      end)
    elseif data.type == showTypeTbl.list then
      local listData = data.listData
      local subList = listData.itemData
      local defaultSelect = data.defaultSelect or 1
      local list_itemType = item:getChild("list_itemType")
      GetInst("MiniUIComponents"):clearCallback(list_itemType, "GList.itemRenderer")
      GetInst("MiniUIComponents"):setCallback(list_itemType, "GList.itemRenderer", function(comp, idx, obj)
        local tidx = idx + 1
        local subData = subList[tidx]
        local subItem = tolua.cast(obj, "miniui.GButton")
        local name = subItem:getChild("name")
        subItem:setSelected(defaultSelect == tidx)
        local subtitle = subData.title or ""
        local filterStr = DefMgr:filterString(subtitle, true)
        if filterStr ~= subtitle or FilterMgr.GetFilterScore(subtitle) then
          name:setText(filterStr)
        else
          name:setText(subtitle)
        end
        if isAbroadEvn() and get_game_lang() ~= 0 and get_game_lang() ~= 2 then
          name:setFontSize(14)
        end
        self.ctrl:RigisterClickEvent(subItem, UIEventType_Click, function(obj, context)
          if subData.callback then
            subData.callback(obj, context, tidx, subData)
          end
        end)
      end)
      list_itemType:setNumItems(#subList)
    elseif data.type == showTypeTbl.title then
      local subTitle = item:getChild("subTitle")
      subTitle:setText(data.title)
    elseif data.type == showTypeTbl.input_condition then
      local btn_check = item:getChild("btn_check")
      local btn_check_name = btn_check:getChild("name")
      local input_num_node_condition = item:getChild("input_num_node_condition")
      local input_num = item:getChild("input_num_condition")
      local input_unit_label = item:getChild("input_unit_label_condition")
      btn_check:setSelected(data.default_check)
      btn_check_name:setText(data.title_condition or "")
      input_num_node_condition:setVisible(btn_check:isSelected())
      
      local function setInputNumValue(value)
        value = math.ceil(tonumber(value) or 1)
        value = math.max(value, data.min)
        value = math.min(value, data.max)
        input_num:setText(value)
        input_unit_label:setText(data.unit or "")
      end
      
      setInputNumValue(data.default_value or 1)
      self.ctrl:RigisterClickEvent(input_num, UIEventType_LostFocus, function(obj, context)
        setInputNumValue(input_num:getText())
        if data.callback then
          data.callback(input_num, context)
        end
      end)
      self.ctrl:RigisterClickEvent(btn_check, UIEventType_Click, function(obj, context)
        if data.callback2 then
          data.callback2(obj, context, btn_check:isSelected(), input_num_node_condition)
        end
      end)
    end
  end)
  list:setNumItems(#listData)
end

function DeveloperStoreItemSetView:RefreshInputPropName(callback)
  self.ctrl:RigisterClickEvent(self.widgets.btn_ok_create_prop, UIEventType_Click, function(obj, context)
    if callback then
      callback(obj, context, self.widgets.input_create_prop)
    end
  end)
end

return DeveloperStoreItemSetView
