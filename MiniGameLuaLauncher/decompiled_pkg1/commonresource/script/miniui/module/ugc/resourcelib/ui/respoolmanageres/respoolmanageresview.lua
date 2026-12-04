local ResPoolManageResView = Class("ResPoolManageResView", ClassList.UIBaseView)

function ResPoolManageResView:Create(param)
  return ClassList.ResPoolManageResView.new(param)
end

function ResPoolManageResView:Init(param)
  self.super:Init(param)
end

function ResPoolManageResView:InitView()
  self.widgets.title = self.root:getChildByPath("detail.title")
  self.widgets.tips = self.root:getChildByPath("detail.tips")
  self.widgets.Bottom = self.root:getChildByPath("detail.Bottom")
  self.widgets.rule = self.root:getChildByPath("detail.Bottom.rule.rule")
end

function ResPoolManageResView:RefreshUI(manageType, param)
  local pageName = "oneBtn"
  if manageType == SceneEditorResourceDef.manage.move then
    pageName = "oneBtn"
    self.widgets.tips:setText(GenerateUBBStr(GetS(3911, param.toFolderName)))
    self.widgets.title:setText(GetS(3910))
  elseif manageType == SceneEditorResourceDef.manage.upload then
    pageName = "rule"
    self.widgets.tips:setText(GenerateUBBStr(GetS(16121)))
    self.widgets.title:setText(GetS(16120))
    self.widgets.rule:setText(GenerateUBBStr(GetS(16122)))
    if param and param.data and param.data[1] and param.data[1].resourceType == 13 then
      self.widgets.tips:setText(GetS(15048))
    end
  elseif manageType == SceneEditorResourceDef.manage.UploadAttention then
    self.widgets.tips:setText(GenerateUBBStr(GetS(16124)))
    self.widgets.title:setText(GetS(16138))
  elseif manageType == SceneEditorResourceDef.manage.OldVersionFile then
    self.widgets.tips:setText(GenerateUBBStr(GetS(16150)))
    self.widgets.title:setText(GetS(16138))
  elseif manageType == SceneEditorResourceDef.manage.cancelUpload then
    self.widgets.tips:setText(GenerateUBBStr(GetS(16139)))
    self.widgets.title:setText(GetS(16118))
  elseif manageType == SceneEditorResourceDef.manage.cancelUploadAttention then
    self.widgets.tips:setText(GenerateUBBStr(GetS(16140)))
    self.widgets.title:setText(GetS(16138))
  elseif manageType == SceneEditorResourceDef.manage.delete then
    self.widgets.tips:setText(GenerateUBBStr(GetS(111811)))
    self.widgets.title:setText(GetS(16141))
    if param and param.data and param.data[1] and param.data[1].resourceType == 13 then
      self.widgets.tips:setText(GetS(15046))
    end
  elseif manageType == SceneEditorResourceDef.manage.deleteAttention then
    self.widgets.tips:setText(GenerateUBBStr(GetS(16143)))
    self.widgets.title:setText(GetS(16138))
  elseif manageType == SceneEditorResourceDef.manage.limitMove then
    self.widgets.tips:setText(GenerateUBBStr(GetS(34421)))
    self.widgets.title:setText(GetS(34185))
  end
  self.widgets.Bottom:getController("type"):setSelectedPage(pageName)
end

function ResPoolManageResView:RefreshCheckBtn(checkFlg)
  self.widgets.detailBottomCheckBtn:getController("checked"):setSelectedPage(checkFlg and "yes" or "no")
end

function ResPoolManageResView:RefreshList(iconFormat, listData)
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

function ResPoolManageResView:ListItemProvider(index, data)
  if data and data.iconFormat == 0 then
    return "ui://ugc_sceneeditor/ItemShortcut"
  elseif data and data.iconFormat == 1 then
    return "ui://ugc_sceneeditor/ItemThumbnail"
  end
  return "ui://ugc_sceneeditor/ItemShortcut"
end

function ResPoolManageResView:RefreshMidListItemShortcut(item, data)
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

function ResPoolManageResView:RefreshMidListItemThumb(item, data)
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

function ResPoolManageResView:ListItemRenderer(idx, item, data)
  local itemNode = tolua.cast(item, "miniui.GButton")
  if data and itemNode then
    if data.iconFormat == 0 then
      self:RefreshMidListItemShortcut(itemNode, data)
    elseif data.iconFormat == 1 then
      self:RefreshMidListItemThumb(itemNode, data)
    end
  end
end
