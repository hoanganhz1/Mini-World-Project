local ResourceBagResourceSearchListCtrl = ClassEx("ResourceBagResourceSearchListCtrl")

function ResourceBagResourceSearchListCtrl:Create(param)
  return ClassList.ResourceBagResourceSearchListCtrl.new(param)
end

function ResourceBagResourceSearchListCtrl:Init(param)
  self.define = {}
end

function ResourceBagResourceSearchListCtrl:Start()
  if self.model and self.view then
    self.model:InitData()
    self.view:SetModel(self.model)
  end
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  self.msgHandler = GetInst("SceneEditorMsgHandler")
end

function ResourceBagResourceSearchListCtrl:Refresh()
end

function ResourceBagResourceSearchListCtrl:OnRefresh()
  if self.view then
    self.view:OnRefresh()
  end
end

function ResourceBagResourceSearchListCtrl:OnSearch()
  if self.model then
    self.model:SetIsShow(true)
  end
  if self.view then
    self.view:ShowSearch()
  end
end

function ResourceBagResourceSearchListCtrl:OnHideSearch()
  if self.model then
    self.model:SetIsShow(false)
  end
  if self.view then
    self.view:HideSearch()
  end
end

function ResourceBagResourceSearchListCtrl:OnRemove()
  if self.view then
    self.view:OnRemove()
  end
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function ResourceBagResourceSearchListCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.ResourceBagEvent.single_check_item_data] = function(eventName, param)
      if self.parent and self.parent:IsSearching() then
        for index = 1, self.model:GetItemDataNum() do
          local itemData = self.model:GetItemDataByIndex(index)
          if itemData and itemData.data.firstClassifyID ~= param.data.firstClassifyID or itemData.data.secondClassifyID ~= param.data.secondClassifyID or itemData.data.resourceID ~= param.data.resourceID then
            itemData.data.isSingleSelect = false
          end
        end
        if self.view then
          self.view:OnBagItemTouchEnd()
        end
        self.msgHandler:dispatcher(SceneEditorUIDef.ResourceBagEvent.single_check_item, {
          data = param.data,
          isSearch = true
        })
      end
    end,
    [SceneEditorUIDef.ResourceBagEvent.show_tips] = function(eventName, param)
      if self.view then
        self.view:ProcessOnShowTips()
      end
    end
  }
  return switch
end
