local ResPoolSyncResView = Class("ResPoolSyncResView", ClassList.UIBaseView)

function ResPoolSyncResView:Create(param)
  return ClassList.ResPoolSyncResView.new(param)
end

function ResPoolSyncResView:Init(param)
  self.super:Init(param)
end

function ResPoolSyncResView:InitView()
  self.widgets.title = self.root:getChildByPath("detail.title")
  self.widgets.tips = self.root:getChildByPath("detail.tips")
  self.widgets.Bottom = self.root:getChildByPath("detail.bottom")
end

function ResPoolSyncResView:RefreshUI(manageType, param)
  local pageName = "twoBtn"
  if manageType == SceneEditorResourceDef.manage.sync then
    self.widgets.title:setText(GetS(33180))
    if param.resType == PLUGIN_PACKAGE_TYPE then
      self.widgets.tips:setText(GenerateUBBStr(GetS(33181)))
    else
      self.widgets.tips:setText(GenerateUBBStr(GetS(101005)))
    end
    if param and param.data and param.data[1] and param.data[1].resourceType == 13 then
      self.widgets.tips:setText(GenerateUBBStr(GetS(15045)))
    end
    self.widgets.detailBottomBtnOne:setText(GetS(33180))
    self.widgets.detailBottomBtnThree:setText(GetS(970))
  elseif manageType == SceneEditorResourceDef.manage.syncUploadAttention then
    pageName = "threeBtn"
    self.widgets.title:setText(GetS(33180))
    self.widgets.tips:setText(GenerateUBBStr(GetS(33183)))
    self.widgets.detailBottomBtnOne:setText(GetS(33185))
    self.widgets.detailBottomBtnTwo:setText(GetS(33184))
    self.widgets.detailBottomBtnThree:setText(GetS(970))
  elseif manageType == SceneEditorResourceDef.manage.import then
    self.widgets.title:setText(GetS(33143))
    if param.resType == PLUGIN_PACKAGE_TYPE then
      self.widgets.tips:setText(GenerateUBBStr(GetS(300058)))
    else
      self.widgets.tips:setText(GenerateUBBStr(GetS(300057)))
    end
    self.widgets.detailBottomBtnOne:setText(GetS(969))
    self.widgets.detailBottomBtnThree:setText(GetS(970))
  elseif manageType == SceneEditorResourceDef.manage.importCoverAttention then
    self.widgets.title:setText(GetS(33143))
    if param.resType == PLUGIN_PACKAGE_TYPE then
      self.widgets.tips:setText(GenerateUBBStr(GetS(33156)))
    else
      self.widgets.tips:setText(GenerateUBBStr(GetS(101006)))
    end
    if param and param.data and param.data[1] and param.data[1].resourceType == 13 then
      self.widgets.tips:setText(GenerateUBBStr(GetS(15047)))
    end
    self.widgets.detailBottomBtnOne:setText(GetS(33166))
    self.widgets.detailBottomBtnThree:setText(GetS(970))
  end
  self.widgets.Bottom:getController("c1"):setSelectedPage(pageName)
end

function ResPoolSyncResView:RefreshList(iconFormat, listData)
  local colNum = 7
  if iconFormat == 0 then
    colNum = 7
  elseif iconFormat == 1 then
    colNum = 3
  end
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorBackpackItem", true)
  self.widgets.detailList:setColumnGap(4)
  self.widgets.detailList:setColumnCount(colNum)
  self.widgets.detailList:setNumItems(#listData)
end

function ResPoolSyncResView:ListItemProvider(index, data)
  if data and data.iconFormat == 0 then
    return "ui://ugc_sceneeditor/ItemShortcut"
  elseif data and data.iconFormat == 1 then
    return "ui://ugc_sceneeditor/ItemThumbnail"
  end
  return "ui://ugc_sceneeditor/ItemShortcut"
end

function ResPoolSyncResView:RefreshMidListItemShortcut(item, data)
  if data then
    item:setVisible(true)
    local icon = item:getChild("icon_item")
    icon:setVisible(true)
    if icon and data.resourceID then
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.SceneEditorBackpackItem.new({
          node = item,
          parentNode = self.widgets.detailList
        })
        itemLuaScript = item.luaScript
      end
      item:setCustomData({
        itemId = data.resourceID
      })
      itemLuaScript:SetCustomData({
        itemData = data,
        libID = self.curLibrary,
        justShow = true
      })
      itemLuaScript:Refresh(item)
    end
  end
end

function ResPoolSyncResView:RefreshMidListItemThumb(item, data)
  if data then
    item:setVisible(true)
    if data.resourceID then
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.SceneEditorBackpackItem.new({
          node = item,
          parentNode = self.widgets.detailList
        })
        itemLuaScript = item.luaScript
      end
      item:setCustomData({
        itemId = data.resourceID
      })
      itemLuaScript:SetCustomData({
        itemData = data,
        libID = self.curLibrary,
        justShow = true
      })
      itemLuaScript:Refresh(item)
    end
  end
end

function ResPoolSyncResView:ListItemRenderer(idx, item, data)
  local itemNode = tolua.cast(item, "miniui.GButton")
  if data and itemNode then
    if data.iconFormat == 0 then
      self:RefreshMidListItemShortcut(itemNode, data)
    elseif data.iconFormat == 1 then
      self:RefreshMidListItemThumb(itemNode, data)
    end
  end
end
