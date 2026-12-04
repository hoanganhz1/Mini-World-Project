local ResPoolMoveFolderView = Class("ResPoolMoveFolderView", ClassList.UIBaseView)

function ResPoolMoveFolderView:Create(param)
  return ClassList.ResPoolMoveFolderView.new(param)
end

function ResPoolMoveFolderView:Init(param)
  self.super:Init(param)
end

function ResPoolMoveFolderView:InitView()
  self.widgets.libBtns = self.root:getChildByPath("detail.libBtns")
  self.widgets.noItem = self.root:getChildByPath("detail.noItem")
  self.widgets.noRes = self.root:getChildByPath("detail.noRes")
end

function ResPoolMoveFolderView:UpdateLibBtns(btnStatus)
  local controler = self.widgets.libBtns:getController("lib")
  if controler then
    local pageName = "oneLib"
    if btnStatus == 1 then
    elseif btnStatus == 2 then
      pageName = "selectFirst"
    else
      pageName = "selectSecond"
    end
    controler:setSelectedPage(pageName)
  end
end

function ResPoolMoveFolderView:RefreshLeftList(data)
  self.leftListItmes = {}
  self.widgets.detailLeftList:setNumItems(#data)
end

function ResPoolMoveFolderView:RefreshRightList(data)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorBackpackItem", true)
  self.widgets.detailRightList:setNumItems(#data)
  self.widgets.noItem:setVisible(#data == 0)
  self.widgets.noRes:setVisible(#data == 0)
  self.widgets.detailRightList:setVisible(0 < #data)
end

function ResPoolMoveFolderView:RefreshLeftListItemStatus(chooseIdx)
  for index, item in ipairs(self.leftListItmes) do
    local controler = item:getController("c1")
    controler:setSelectedPage(index == chooseIdx and "select" or "normal")
  end
end

function ResPoolMoveFolderView:LeftListItemRenderer(idx, obj, data)
  obj = tolua.cast(obj, "miniui.GButton")
  local itemNode = obj or tolua.cast(arg2, "miniui.GButton")
  if data and itemNode then
    itemNode:setTitle(data.classifyString)
    local controler = itemNode:getController("c1")
    if data.classifyID == 1000 then
      controler:setSelectedPage("create")
      itemNode:setTitle("+ " .. GetS(300022))
    else
      controler:setSelectedPage("normal")
      table.insert(self.leftListItmes, obj)
    end
  end
end

function ResPoolMoveFolderView:RightListItemRenderer(idx, item, data)
  item = tolua.cast(item, "miniui.GButton")
  local itemNode = item or tolua.cast(arg2, "miniui.GButton")
  if data and itemNode then
    local name = item:getChild("name")
    if name and data.resourceName then
      name:setText(data.resourceName)
    end
    local icon = item:getChild("icon_item")
    icon:setVisible(true)
    if icon and data.resourceID then
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.SceneEditorBackpackItem.new({
          node = item,
          parentNode = self.widgets.detailRightList
        })
        itemLuaScript = item.luaScript
      end
      item:setCustomData({
        itemId = data.resourceID
      })
      itemLuaScript:SetCustomData({itemData = data, justShow = true})
      itemLuaScript:Refresh(item)
    end
  end
end
