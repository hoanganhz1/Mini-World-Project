local ResourceBagResourceListCtrl = ClassEx("ResourceBagResourceListCtrl")

function ResourceBagResourceListCtrl:Create(param)
  return ClassList.ResourceBagResourceListCtrl.new(param)
end

function ResourceBagResourceListCtrl:Init(param)
  self.define = {}
end

function ResourceBagResourceListCtrl:Start()
  if self.model and self.view then
    self.view:SetModel(self.model)
  end
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  self.msgHandler = GetInst("SceneEditorMsgHandler")
end

function ResourceBagResourceListCtrl:Refresh()
end

function ResourceBagResourceListCtrl:OnRefresh()
  if self.model then
    self.model:InitData()
  end
  if self.view then
    self.view:OnRefresh()
  end
end

function ResourceBagResourceListCtrl:OnRemove()
  if self.view then
    self.view:OnRemove()
  end
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function ResourceBagResourceListCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.ResourceBagEvent.single_check_item_data] = function(eventName, param)
      if self.parent and not self.parent:IsSearching() then
        for index = 1, self.model:GetItemDataNum() do
          local itemData = self.model:GetItemDataByIndex(index)
          if itemData and itemData.data.firstClassifyID ~= param.data.firstClassifyID or itemData.data.secondClassifyID ~= param.data.secondClassifyID or itemData.data.resourceID ~= param.data.resourceID then
            itemData.data.isSingleSelect = false
          end
        end
        self.view:UpdateSingleCheckList(param.data)
        self.msgHandler:dispatcher(SceneEditorUIDef.ResourceBagEvent.single_check_item, {
          data = param.data,
          isSearch = false
        })
      end
    end,
    [SceneEditorUIDef.ResourceBagEvent.clear_check_item] = function(eventName, param)
      if self.parent and self.parent:IsBagShown() then
        self.view:ClearCurCheckState()
      end
    end,
    [SceneEditorResourceDef.event.refresh_listview_red] = function(eventName, param)
      self.view:RefreshRedTag()
    end,
    [SceneEditorUIDef.common.update_resource_bag_item] = function(eventName, param)
      if param and param.modEdit or self.view.addBtnModEdit then
        self.view:RefreshTypeList(true)
      else
        self.view:RefreshTypeList(false)
      end
      self.view.addBtnModEdit = false
    end,
    [SceneEditorUIDef.objectOperate.obj_operate_edit] = function(eventName, param)
      if self.parent and self.parent:IsBagShown() then
        self.view.addBtnModEdit = false
      end
    end
  }
  return switch
end
