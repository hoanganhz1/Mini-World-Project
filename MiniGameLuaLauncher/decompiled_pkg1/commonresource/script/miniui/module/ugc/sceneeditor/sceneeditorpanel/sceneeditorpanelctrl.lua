local SceneEditorPanelCtrl = Class("SceneEditorPanelCtrl", ClassList.UIBaseCtrl)

function SceneEditorPanelCtrl:Create(param)
  return ClassList.SceneEditorPanelCtrl.new(param)
end

function SceneEditorPanelCtrl:Init(param)
  self.super:Init(param)
end

function SceneEditorPanelCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function SceneEditorPanelCtrl:Refresh()
  self.super:Refresh()
  self.model:GetListData()
  self.view:SetNumItems(#self.define.listData)
end

function SceneEditorPanelCtrl:Reset()
  self.super:Reset()
end

function SceneEditorPanelCtrl:FGUIHandleEvent(eventName)
end

function SceneEditorPanelCtrl:N0CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):HideUI("SceneEditorPanelAutoGen")
end

function SceneEditorPanelCtrl:N0PicListClickItem(obj, context)
  print("SceneEditorPanelCtrl:N0PicListClickItem")
  local uitype = "miniui.GComponent"
  local item = tolua.cast(context:getData(), uitype)
  local maplist = tolua.cast(obj, "miniui.GList")
  local index = maplist:getChildIndex(item)
  local itemInfo = self.define.listData[index + 1]
  local switch = {
    [self.define.Empty] = function()
      return true
    end,
    [self.define.TiTle] = function()
      return true
    end,
    [self.define.Object] = function()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.tree_node.data_add_object_node, {
        objType = itemInfo.data.objType
      })
    end,
    [self.define.Component] = function()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.tree_node.data_add_component, {
        comParam = itemInfo.data.componentData
      })
    end,
    [self.define.Perf] = function()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.tree_node.data_add_pref, {
        prefParam = itemInfo.data.prefData
      })
    end
  }
  if itemInfo and itemInfo.type and switch[itemInfo.type] then
    if not switch[itemInfo.type]() then
      self:N0CloseBtnClick()
    end
  else
    assert("no mType")
  end
end

function SceneEditorPanelCtrl:N0PicListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    item:setCustomData(idx + 1)
    local itemInfo = self.define.listData[idx + 1]
    self.view:ListItemRenderer(item, itemInfo)
  end
end

function SceneEditorPanelCtrl:N0ButtonOKClick(obj, context)
  print("SceneEditorPanelCtrl:N0ButtonOKClick")
end
